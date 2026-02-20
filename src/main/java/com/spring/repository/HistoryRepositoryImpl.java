package com.spring.repository;

import java.time.LocalDateTime;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.spring.entity.HistoryEntity;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;

import lombok.RequiredArgsConstructor;

@Repository
@RequiredArgsConstructor
@Transactional
public class HistoryRepositoryImpl implements HistoryRepository {

    private final SessionFactory sessionFactory;

    private Session s() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    public void addOrUpdateWatch(int userId, int videoId, Integer lastPositionSeconds) {

        HistoryEntity existing = s().createQuery(
                "select h from HistoryEntity h " +
                "where h.user.id = :uid and h.video.id = :vid",
                HistoryEntity.class
        ).setParameter("uid", userId)
         .setParameter("vid", videoId)
         .uniqueResult();

        if (existing != null) {
            existing.setWatchedAt(LocalDateTime.now());
            existing.setLastPositionSeconds(lastPositionSeconds);
            s().update(existing);
        } else {
            HistoryEntity h = new HistoryEntity();
            h.setUser(s().get(UserEntity.class, userId));
            h.setVideo(s().get(VideoEntity.class, videoId));
            h.setWatchedAt(LocalDateTime.now());
            h.setLastPositionSeconds(lastPositionSeconds);
            s().save(h);
        }

        limitTo(userId, 10);
    }

    /**
     * ✅ Subscriber history
     * - Hide videos if channel is deactivated / banned
     * - Show again automatically when channel active
     */
    @Override
    @Transactional(readOnly = true)
    public List<HistoryEntity> findLatestByUser(int userId, int limit) {
        return s().createQuery(
                "select h from HistoryEntity h " +
                "join fetch h.video v " +
                "join fetch v.channel c " +
                "where h.user.id = :uid " +
                "and v.status = true " +
                "and (v.isDelete is null or v.isDelete = false) " +
                "and (v.isBanned is null or v.isBanned = false) " +
                "and (c.isBan is null or c.isBan = false) " +
                "and (c.isDeactivate is null or c.isDeactivate = false) " +
                "order by h.watchedAt desc",
                HistoryEntity.class
        ).setParameter("uid", userId)
         .setMaxResults(limit)
         .list();
    }

    @Override
    public void clearByUser(int userId) {
        s().createQuery("delete from HistoryEntity h where h.user.id = :uid")
         .setParameter("uid", userId)
         .executeUpdate();
    }

    @Override
    public void removeByUserAndVideo(int userId, int videoId) {
        s().createQuery(
                "delete from HistoryEntity h where h.user.id = :uid and h.video.id = :vid"
        ).setParameter("uid", userId)
         .setParameter("vid", videoId)
         .executeUpdate();
    }

    @Override
    @Transactional(readOnly = true)
    public Integer getLastPositionSeconds(int userId, int videoId) {
        return s().createQuery(
                "select h.lastPositionSeconds from HistoryEntity h " +
                "where h.user.id = :uid and h.video.id = :vid",
                Integer.class
        ).setParameter("uid", userId)
         .setParameter("vid", videoId)
         .uniqueResult();
    }

    @Override
    public void limitTo(int userId, int limit) {
        List<Integer> extraIds = s().createQuery(
                "select h.historyId from HistoryEntity h " +
                "where h.user.id = :uid " +
                "order by h.watchedAt desc",
                Integer.class
        ).setParameter("uid", userId)
         .setFirstResult(limit)
         .list();

        if (extraIds == null || extraIds.isEmpty()) return;

        s().createQuery("delete from HistoryEntity h where h.historyId in (:ids)")
         .setParameterList("ids", extraIds)
         .executeUpdate();
    }
}
