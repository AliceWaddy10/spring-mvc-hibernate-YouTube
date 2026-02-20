package com.spring.repository;

import java.time.LocalDateTime;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;

import com.spring.dto.NotificationDto;

import lombok.RequiredArgsConstructor;

@Repository
@RequiredArgsConstructor
public class NotificationRepositoryImpl implements NotificationRepository {

    private final SessionFactory sessionFactory;

    private Session ss() {
        return sessionFactory.getCurrentSession();
    }

    // HQL INSERT-SELECT (fast, 1 query)
    @Override
    public int addNotificationsForNewVideo(int channelId, int videoId) {
        String hql =
            "insert into NotificationEntity (user, video, createdAt, isRead) " +
            "select s.user, v, :now, false " +
            "from SubscriptionEntity s, VideoEntity v " +
            "where s.channel.id = :cid and v.id = :vid " +
            // ✅ skip muted subscribers
            "and (s.notificationLevel is null or upper(s.notificationLevel) <> 'NONE')";

        return ss().createQuery(hql)
                .setParameter("cid", channelId)
                .setParameter("vid", videoId)
                .setParameter("now", LocalDateTime.now())
                .executeUpdate();
    }

    @Override
    public List<NotificationDto> findByUser(int userId) {
        String hql =
            "select new com.spring.dto.NotificationDto(" +
            " n.id, v.id, v.title, c.id, c.name, v.thumbnailPath, n.createdAt, n.isRead, " +
            // ✅ build link to watch page (ctx will be provided by caller)
            " concat(:ctx, '/video/watch?id=', v.id) " +
            ") " +
            "from NotificationEntity n " +
            "join n.video v " +
            "join v.channel c " +
            "where n.user.id = :uid " +
            "order by n.createdAt desc";

        return ss().createQuery(hql, NotificationDto.class)
                .setParameter("uid", userId)
                .setParameter("ctx", "") // keep empty by default; controller can pass real ctx if needed
                .list();
    }

    @Override
    public List<NotificationDto> findByUserLimit(int userId, int limit) {
        String hql =
            "select new com.spring.dto.NotificationDto(" +
            " n.id, v.id, v.title, c.id, c.name, v.thumbnailPath, n.createdAt, n.isRead, " +
            // ✅ build link to watch page
            " concat(:ctx, '/video/watch?id=', v.id) " +
            ") " +
            "from NotificationEntity n " +
            "join n.video v " +
            "join v.channel c " +
            "where n.user.id = :uid " +
            "order by n.createdAt desc";

        return ss().createQuery(hql, NotificationDto.class)
                .setParameter("uid", userId)
                .setParameter("ctx", "") // keep empty by default
                .setMaxResults(limit <= 0 ? 8 : limit)
                .list();
    }

    @Override
    public int countUnread(int userId) {
        Long c = ss().createQuery(
                "select count(n.id) from NotificationEntity n " +
                "where n.user.id = :uid and n.isRead = false", Long.class)
            .setParameter("uid", userId)
            .uniqueResult();

        return c == null ? 0 : c.intValue();
    }

    @Override
    public void markAllRead(int userId) {
        ss().createQuery(
            "update NotificationEntity n set n.isRead = true " +
            "where n.user.id = :uid and n.isRead = false"
        )
        .setParameter("uid", userId)
        .executeUpdate();
    }

    @Override
    public void hide(int notificationId, int userId) {
        ss().createQuery(
            "delete from NotificationEntity n where n.id = :id and n.user.id = :uid"
        )
        .setParameter("id", notificationId)
        .setParameter("uid", userId)
        .executeUpdate();
    }

    @Override
    public void deleteByChannel(int userId, int channelId) {
        ss().createQuery(
            "delete from NotificationEntity n " +
            "where n.user.id = :uid and n.video.id in (" +
            "   select v.id from VideoEntity v where v.channel.id = :cid" +
            ")"
        )
        .setParameter("uid", userId)
        .setParameter("cid", channelId)
        .executeUpdate();
    }
}
