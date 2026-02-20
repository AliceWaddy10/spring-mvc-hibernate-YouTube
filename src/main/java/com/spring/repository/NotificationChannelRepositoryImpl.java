package com.spring.repository;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.springframework.stereotype.Repository;

import com.spring.dto.NotificationChannelDto;
import com.spring.dto.NotificationChannelView;
import com.spring.entity.ChannelEntity;
import com.spring.entity.NotificationChannelEntity;

@Repository
public class NotificationChannelRepositoryImpl implements NotificationChannelRepository {

    @PersistenceContext
    private EntityManager em;

    @Override
    public void add(NotificationChannelDto dto) {
        if (dto == null) return;
        if (dto.getChannelId() == null) return;
        if (dto.getType() == null || dto.getType().trim().isEmpty()) return;

        ChannelEntity receiver = em.find(ChannelEntity.class, dto.getChannelId());
        if (receiver == null) return;

        NotificationChannelEntity n = new NotificationChannelEntity();
        n.setChannel(receiver);

        n.setType(dto.getType().trim());
        n.setRead(false);

        // ✅ actor info (this is why avatar can show)
        n.setActorUserId(dto.getActorUserId());
        n.setActorChannelId(dto.getActorChannelId());

        // target info
        n.setVideoId(dto.getVideoId());
        n.setCommentId(dto.getCommentId());

        // optional message
        n.setMessage(dto.getMessage());

        LocalDateTime created = dto.getCreatedAt() != null ? dto.getCreatedAt() : LocalDateTime.now();
        n.setCreatedAt(created);

        em.persist(n);
    }

    @Override
    public List<NotificationChannelDto> findByChannel(int channelId) {
        String hql =
            "select n.id, n.type, n.read, n.actorUserId, n.actorChannelId, " +
            "       n.videoId, n.commentId, n.message, n.createdAt " +
            "from NotificationChannelEntity n " +
            "where n.channel.id = :cid " +
            "order by n.createdAt desc";

        @SuppressWarnings("unchecked")
        List<Object[]> rows = em.createQuery(hql)
                .setParameter("cid", channelId)
                .setMaxResults(30)
                .getResultList();

        List<NotificationChannelDto> out = new ArrayList<>();
        for (Object[] r : rows) {
            NotificationChannelDto d = new NotificationChannelDto();
            d.setId((Integer) r[0]);
            d.setType((String) r[1]);

            Boolean read = (Boolean) r[2];
            d.setRead(read != null && read);

            d.setActorUserId((Integer) r[3]);
            d.setActorChannelId((Integer) r[4]);

            d.setVideoId((Integer) r[5]);
            d.setCommentId((Integer) r[6]);

            d.setMessage((String) r[7]);
            d.setCreatedAt((LocalDateTime) r[8]);
            out.add(d);
        }
        return out;
    }

    @Override
    public List<NotificationChannelView> findViewByChannel(int channelId, int limit) {
        if (limit <= 0) limit = 10;

        // ✅ FIX: fallback actor channel by actorUserId if actorChannelId is null
        // actorChannel = coalesce(ac.id, ac2.id)
        // actorName    = coalesce(ac.name, ac2.name, 'Admin')
        // profilePath  = coalesce(ac.profilePath, ac2.profilePath)
        String hql =
            "select n.id, n.type, n.read, " +
            "       coalesce(ac.id, ac2.id), " +
            "       coalesce(ac.name, ac2.name, 'Admin'), " +
            "       coalesce(ac.profilePath, ac2.profilePath), " +
            "       n.videoId, v.title, n.commentId, n.message, n.createdAt " +
            "from NotificationChannelEntity n " +
            "left join ChannelEntity ac on ac.id = n.actorChannelId " +
            "left join ChannelEntity ac2 on ac2.user.id = n.actorUserId " +
            "left join VideoEntity v on v.id = n.videoId " +
            "where n.channel.id = :cid " +
            "order by n.createdAt desc";

        @SuppressWarnings("unchecked")
        List<Object[]> rows = em.createQuery(hql)
                .setParameter("cid", channelId)
                .setMaxResults(limit)
                .getResultList();

        List<NotificationChannelView> out = new ArrayList<>();
        for (Object[] r : rows) {
            NotificationChannelView x = new NotificationChannelView();

            x.setId((Integer) r[0]);
            x.setType((String) r[1]);

            Boolean read = (Boolean) r[2];
            x.setRead(read != null && read);

            x.setActorChannelId((Integer) r[3]);
            x.setActorName((String) r[4]);
            x.setActorProfilePath((String) r[5]);

            x.setVideoId((Integer) r[6]);
            x.setVideoTitle((String) r[7]);

            x.setCommentId((Integer) r[8]);
            x.setMessage((String) r[9]);
            x.setCreatedAt((LocalDateTime) r[10]);

            out.add(x);
        }

        return out;
    }

    @Override
    public int countUnreadByChannel(int channelId) {
        Long cnt = (Long) em.createQuery(
                "select count(n.id) from NotificationChannelEntity n " +
                "where n.channel.id = :cid and (n.read = false or n.read is null)"
        )
        .setParameter("cid", channelId)
        .getSingleResult();

        return cnt == null ? 0 : cnt.intValue();
    }

    @Override
    public void markAllAsRead(int channelId) {
        em.createQuery(
                "update NotificationChannelEntity n set n.read = true where n.channel.id = :cid"
        )
        .setParameter("cid", channelId)
        .executeUpdate();
    }

    @Override
    public int markOneAsRead(int channelId, int notificationId) {
        return em.createQuery(
                "update NotificationChannelEntity n set n.read = true " +
                "where n.channel.id = :cid and n.id = :id"
        )
        .setParameter("cid", channelId)
        .setParameter("id", notificationId)
        .executeUpdate();
    }
}
