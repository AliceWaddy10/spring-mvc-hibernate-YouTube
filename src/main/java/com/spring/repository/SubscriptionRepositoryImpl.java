package com.spring.repository;

import java.util.Collections;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.spring.dto.ChannelMini;
import com.spring.dto.SubscriptionChannelDto;
import com.spring.entity.SubscriptionEntity;

@Repository
@Transactional
public class SubscriptionRepositoryImpl implements SubscriptionRepository {

    @Autowired
    private SessionFactory sessionFactory;

    private Session s() {
        return sessionFactory.getCurrentSession();
    }

    private String normalizeLevel(String level) {
        if (level == null) return "ALL";
        String v = level.trim().toUpperCase();
        if (!"ALL".equals(v) && !"PERSONALIZED".equals(v) && !"NONE".equals(v)) {
            return "ALL";
        }
        return v;
    }

    @Override
    @Transactional(readOnly = true)
    public SubscriptionEntity findByUserAndChannel(int userId, int channelId) {
        return s().createQuery(
            "from SubscriptionEntity sub " +
            "where sub.user.id = :uid and sub.channel.id = :cid",
            SubscriptionEntity.class
        )
        .setParameter("uid", userId)
        .setParameter("cid", channelId)
        .uniqueResult();
    }

    @Override
    @Transactional(readOnly = true)
    public boolean existsByUserAndChannel(int userId, int channelId) {
        Long c = s().createQuery(
            "select count(sub.id) from SubscriptionEntity sub " +
            "where sub.user.id = :uid and sub.channel.id = :cid",
            Long.class
        )
        .setParameter("uid", userId)
        .setParameter("cid", channelId)
        .uniqueResult();

        return c != null && c > 0;
    }

    @Override
    public void save(SubscriptionEntity sub) {
        s().saveOrUpdate(sub);
    }

    @Override
    public void delete(SubscriptionEntity sub) {
        s().delete(sub);
    }

    @Override
    public void deleteByUserAndChannel(int userId, int channelId) {
        SubscriptionEntity sub = findByUserAndChannel(userId, channelId);
        if (sub != null) {
            delete(sub);
        }
    }

    @Override
    @Transactional(readOnly = true)
    public long countByUser(int userId) {
        Long c = s().createQuery(
            "select count(sub.id) from SubscriptionEntity sub where sub.user.id = :uid",
            Long.class
        )
        .setParameter("uid", userId)
        .uniqueResult();

        return c == null ? 0 : c;
    }

    // ======================================================
    // ✅ Sidebar subscribed channels (HIDE deactivated user/channel)
    // ======================================================

    @Override
    @Transactional(readOnly = true)
    public List<ChannelMini> findSubscribedChannelMini(int userId) {

        String hql =
            "select new com.spring.dto.ChannelMini(" +
            " c.id, c.name, " +
            " case when c.profilePath is not null and c.profilePath <> '' then true else false end" +
            ") " +
            "from SubscriptionEntity sub " +
            "join sub.channel c " +
            "join c.user u " +
            "where sub.user.id = :uid " +
            "and (c.isBan is null or c.isBan = false) " +
            "and (c.isDeactivate is null or c.isDeactivate = false) " +
            "and (u.isBan is null or u.isBan = false) " +
            "and (u.isDeactivate is null or u.isDeactivate = false) " +
            "order by sub.createdAt desc";

        return s().createQuery(hql, ChannelMini.class)
                .setParameter("uid", userId)
                .getResultList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<ChannelMini> findSubscribedChannelMiniLimit(int userId, int limit) {

        String hql =
            "select new com.spring.dto.ChannelMini(" +
            " c.id, c.name, " +
            " case when c.profilePath is not null and c.profilePath <> '' then true else false end" +
            ") " +
            "from SubscriptionEntity sub " +
            "join sub.channel c " +
            "join c.user u " +
            "where sub.user.id = :uid " +
            "and (c.isBan is null or c.isBan = false) " +
            "and (c.isDeactivate is null or c.isDeactivate = false) " +
            "and (u.isBan is null or u.isBan = false) " +
            "and (u.isDeactivate is null or u.isDeactivate = false) " +
            "order by sub.createdAt desc";

        return s().createQuery(hql, ChannelMini.class)
                .setParameter("uid", userId)
                .setMaxResults(limit)
                .getResultList();
    }

    // ======================================================
    // ✅ Subscriptions page list (HIDE deactivated user/channel)
    // ======================================================

    @Override
    @Transactional(readOnly = true)
    public List<SubscriptionChannelDto> findSubscribedChannelsFull(int userId, String sort) {

        if (userId <= 0) return Collections.emptyList();

        String srt = (sort == null ? "relevant" : sort.trim().toLowerCase());

        // relevant / az
        if ("az".equals(srt) || "relevant".equals(srt)) {

            String orderBy = "az".equals(srt)
                    ? " order by lower(c.name) asc"
                    : " order by sub.createdAt desc";

            String hql =
                "select new com.spring.dto.SubscriptionChannelDto(" +
                " c.id, c.name, coalesce(u.username, ''), c.description, c.profilePath, " +
                " (select count(s2.id) from SubscriptionEntity s2 where s2.channel.id = c.id), " +
                " coalesce(sub.notificationLevel, 'ALL')" +
                ") " +
                "from SubscriptionEntity sub " +
                "join sub.channel c " +
                "join c.user u " +
                "where sub.user.id = :uid " +
                "and (c.isBan is null or c.isBan = false) " +
                "and (c.isDeactivate is null or c.isDeactivate = false) " +
                "and (u.isBan is null or u.isBan = false) " +
                "and (u.isDeactivate is null or u.isDeactivate = false) " +
                orderBy;

            return s().createQuery(hql, SubscriptionChannelDto.class)
                    .setParameter("uid", userId)
                    .getResultList();
        }

        // activity
        String hql =
            "select new com.spring.dto.SubscriptionChannelDto(" +
            " c.id, c.name, coalesce(u.username, ''), c.description, c.profilePath, " +
            " (select count(s2.id) from SubscriptionEntity s2 where s2.channel.id = c.id), " +
            " max(v.createdAt), " +
            " coalesce(sub.notificationLevel, 'ALL')" +
            ") " +
            "from SubscriptionEntity sub " +
            "join sub.channel c " +
            "join c.user u " +
            "left join c.videos v with v.status = true and (v.isDelete is null or v.isDelete = false) " +
            "where sub.user.id = :uid " +
            "and (c.isBan is null or c.isBan = false) " +
            "and (c.isDeactivate is null or c.isDeactivate = false) " +
            "and (u.isBan is null or u.isBan = false) " +
            "and (u.isDeactivate is null or u.isDeactivate = false) " +
            "group by c.id, c.name, u.username, c.description, c.profilePath, sub.createdAt, sub.notificationLevel " +
            "order by max(v.createdAt) desc, sub.createdAt desc";

        return s().createQuery(hql, SubscriptionChannelDto.class)
                .setParameter("uid", userId)
                .getResultList();
    }

    // ======================================================
    // ✅ Notification Level (ALL / PERSONALIZED / NONE)
    // ======================================================

    @Override
    public void updateNotificationLevel(int userId, int channelId, String level) {
        String lv = normalizeLevel(level);

        s().createQuery(
            "update SubscriptionEntity sub " +
            "set sub.notificationLevel = :lv " +
            "where sub.user.id = :uid and sub.channel.id = :cid"
        )
        .setParameter("lv", lv)
        .setParameter("uid", userId)
        .setParameter("cid", channelId)
        .executeUpdate();
    }

    @Override
    @Transactional(readOnly = true)
    public String findNotificationLevel(int userId, int channelId) {

        String lv = s().createQuery(
            "select sub.notificationLevel " +
            "from SubscriptionEntity sub " +
            "where sub.user.id = :uid and sub.channel.id = :cid",
            String.class
        )
        .setParameter("uid", userId)
        .setParameter("cid", channelId)
        .uniqueResult();

        return (lv == null || lv.trim().isEmpty()) ? "ALL" : lv;
    }

    @Override
    @Transactional(readOnly = true)
    public List<SubscriptionEntity> findSubscribersForNotify(int channelId) {

        String hql =
            "from SubscriptionEntity sub " +
            "where sub.channel.id = :cid " +
            "and (sub.notificationLevel is null or upper(sub.notificationLevel) <> 'NONE') " +
            "and (sub.user.isBan is null or sub.user.isBan = false) " +
            "and (sub.user.isDeactivate is null or sub.user.isDeactivate = false)";

        return s().createQuery(hql, SubscriptionEntity.class)
                .setParameter("cid", channelId)
                .getResultList();
    }

    @Override
    @Transactional(readOnly = true)
    public int countSubscribersByChannel(int channelId) {

        Long c = s().createQuery(
            "select count(sub.id) from SubscriptionEntity sub where sub.channel.id = :cid",
            Long.class
        )
        .setParameter("cid", channelId)
        .uniqueResult();

        return c == null ? 0 : c.intValue();
    }
}
