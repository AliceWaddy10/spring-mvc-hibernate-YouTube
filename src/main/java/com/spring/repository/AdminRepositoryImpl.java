package com.spring.repository;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;

import com.spring.entity.CategoryEntity;
import com.spring.entity.ChannelEntity;
import com.spring.entity.RoleEntity;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;

import lombok.RequiredArgsConstructor;

@Repository
@RequiredArgsConstructor
public class AdminRepositoryImpl implements AdminRepository {

    private final SessionFactory sessionFactory;

    private Session currentSession() {
        return sessionFactory.getCurrentSession();
    }

    // --------------------------
    // User actions
    // --------------------------
    @Override
    public UserEntity getUserById(Integer id) {
        return currentSession().get(UserEntity.class, id);
    }

    @Override
    public List<UserEntity> getAllUsers() {
        return currentSession()
                .createQuery("from UserEntity u order by u.id desc", UserEntity.class)
                .list();
    }

    @Override
    public void updateUserBan(Integer userId, boolean ban) {
        currentSession()
                .createQuery("update UserEntity u set u.isBan = :ban where u.id = :id")
                .setParameter("ban", ban)
                .setParameter("id", userId)
                .executeUpdate();
    }

    @Override
    public void updateUserDeactivate(Integer userId, boolean deactivate) {
        currentSession()
                .createQuery("update UserEntity u set u.isDeactivate = :d where u.id = :id")
                .setParameter("d", deactivate)
                .setParameter("id", userId)
                .executeUpdate();
    }

    @Override
    public void updateUserProfile(UserEntity u) {
        currentSession().merge(u);
    }

    // --------------------------
    // Channel actions
    // --------------------------
    @Override
    public List<ChannelEntity> getAllChannels() {
        return currentSession()
                .createQuery("from ChannelEntity c order by c.id desc", ChannelEntity.class)
                .list();
    }

    @Override
    public void updateChannelBan(Integer channelId, boolean ban) {
        currentSession()
                .createQuery("update ChannelEntity c set c.isBan = :ban where c.id = :id")
                .setParameter("ban", ban)
                .setParameter("id", channelId)
                .executeUpdate();
    }

    @Override
    public void updateChannelDeactivate(Integer channelId, boolean deactivate) {
        currentSession()
                .createQuery("update ChannelEntity c set c.isDeactivate = :d where c.id = :id")
                .setParameter("d", deactivate)
                .setParameter("id", channelId)
                .executeUpdate();
    }

    // ✅ FIXED: always updates DB reliably for ban/unban
    @Override
    public void updateVideoBan(Integer videoId, boolean ban) {
        // Bulk HQL updates bypass Hibernate 1st-level cache.
        // Update entity + flush = guaranteed DB update + consistent reads.
        var ss = currentSession();
        var v = ss.get(VideoEntity.class, videoId);
        if (v == null) return;

        v.setIsBanned(ban);
        v.setBannedAt(ban ? LocalDateTime.now() : null);

        ss.merge(v);
        ss.flush();
    }

    // --------------------------
    // Video actions
    // --------------------------
    @Override
    public List<VideoEntity> getAllVideos() {
        return currentSession()
                .createQuery("from VideoEntity v order by v.id desc", VideoEntity.class)
                .list();
    }

    @Override
    public VideoEntity getVideoById(Integer videoId) {
        return currentSession().get(VideoEntity.class, videoId);
    }

    // --------------------------
    // Category actions
    // --------------------------
    @Override
    public List<CategoryEntity> getAllCategories() {
        return currentSession()
                .createQuery("from CategoryEntity c order by c.id desc", CategoryEntity.class)
                .list();
    }

    @Override
    public Integer createCategory(CategoryEntity c) {
        return (Integer) currentSession().save(c);
    }

    @Override
    public void updateCategory(CategoryEntity c) {
        currentSession().merge(c);
    }

    @Override
    public void deleteCategory(Integer categoryId) {
        CategoryEntity found = currentSession().get(CategoryEntity.class, categoryId);
        if (found != null) currentSession().delete(found);
    }

    // --------------------------
    // Roles (if needed)
    // --------------------------
    @Override
    public RoleEntity getRoleByName(String name) {
        return currentSession()
                .createQuery("from RoleEntity r where lower(r.name)=:n", RoleEntity.class)
                .setParameter("n", name == null ? "" : name.toLowerCase())
                .uniqueResult();
    }

    // --------------------------
    // Day-count helpers
    // --------------------------
    @Override
    public Map<LocalDate, Long> countUsersByDay(LocalDate from, LocalDate to) {

        List<Object[]> rows = currentSession()
                .createQuery(
                        "select function('date', u.createAt), count(u.id) " +
                        "from UserEntity u " +
                        "where u.createAt >= :fromDt and u.createAt < :toDt " +
                        "group by function('date', u.createAt) " +
                        "order by function('date', u.createAt) asc",
                        Object[].class
                )
                .setParameter("fromDt", from.atStartOfDay())
                .setParameter("toDt", to.plusDays(1).atStartOfDay())
                .getResultList();

        Map<LocalDate, Long> map = new LinkedHashMap<>();
        for (Object[] r : rows) {
            Object d0 = r[0];
            LocalDate d;

            // MySQL function('date', ...) often returns java.sql.Date
            if (d0 instanceof java.sql.Date) {
                d = ((java.sql.Date) d0).toLocalDate();
            } else if (d0 instanceof LocalDate) {
                d = (LocalDate) d0;
            } else {
                // fallback: string date
                d = LocalDate.parse(String.valueOf(d0));
            }

            Long cnt = (Long) r[1];
            map.put(d, cnt == null ? 0L : cnt);
        }
        return map;
    }


    @Override
    public Map<LocalDate, Long> countChannelsByDay(LocalDate from, LocalDate to) {
        String hql =
                "select function('date', c.createdAt), count(c.id) " +
                "from ChannelEntity c " +
                "where c.createdAt >= :f and c.createdAt < :t " +
                "group by function('date', c.createdAt) " +
                "order by function('date', c.createdAt) asc";

        List<Object[]> rows = currentSession().createQuery(hql, Object[].class)
                .setParameter("f", from.atStartOfDay())
                .setParameter("t", to.plusDays(1).atStartOfDay())
                .list();

        Map<LocalDate, Long> map = new LinkedHashMap<>();
        for (Object[] r : rows) {
            if (r[0] == null) continue;
            LocalDate d = ((java.sql.Date) r[0]).toLocalDate();
            Long c = (Long) r[1];
            map.put(d, c == null ? 0L : c);
        }
        return map;
    }

    @Override
    public Map<LocalDate, Long> countVideosByDay(LocalDate from, LocalDate to) {
        String hql =
                "select function('date', v.createdAt), count(v.id) " +
                "from VideoEntity v " +
                "where v.createdAt >= :f and v.createdAt < :t " +
                "group by function('date', v.createdAt) " +
                "order by function('date', v.createdAt) asc";

        List<Object[]> rows = currentSession().createQuery(hql, Object[].class)
                .setParameter("f", from.atStartOfDay())
                .setParameter("t", to.plusDays(1).atStartOfDay())
                .list();

        Map<LocalDate, Long> map = new LinkedHashMap<>();
        for (Object[] r : rows) {
            if (r[0] == null) continue;
            LocalDate d = ((java.sql.Date) r[0]).toLocalDate();
            Long c = (Long) r[1];
            map.put(d, c == null ? 0L : c);
        }
        return map;
    }
}
