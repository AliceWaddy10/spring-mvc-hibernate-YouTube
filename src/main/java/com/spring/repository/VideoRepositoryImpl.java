package com.spring.repository;

import java.time.LocalDateTime;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.spring.entity.VideoEntity;

import lombok.RequiredArgsConstructor;

@Repository
@RequiredArgsConstructor
@Transactional
public class VideoRepositoryImpl implements VideoRepository {

    private final SessionFactory sessionFactory;

    private Session s() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    public Integer save(VideoEntity video) {
        return (Integer) s().save(video);
    }

    @Override
    public void update(VideoEntity video) {
        s().update(video);
    }

    @Override
    @Transactional(readOnly = true)
    public VideoEntity findById(Integer id) {
        return s().get(VideoEntity.class, id);
    }

    @Override
    @Transactional(readOnly = true)
    public VideoEntity findByIdWithChannel(Integer id) {
        List<VideoEntity> list = s().createQuery(
            "select v from VideoEntity v " +
            "join fetch v.channel ch " +
            "left join fetch v.category cat " +
            "where v.id = :id",
            VideoEntity.class
        ).setParameter("id", id).getResultList();

        return list.isEmpty() ? null : list.get(0);
    }

    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findByChannelId(Integer channelId) {
        return s().createQuery(
            "select v from VideoEntity v " +
            "where v.channel.id = :cid and (v.isDelete is null or v.isDelete = false) " +
            "order by v.createdAt desc",
            VideoEntity.class
        ).setParameter("cid", channelId).getResultList();
    }

    @Override
    public void softDelete(Integer id) {
        VideoEntity v = s().get(VideoEntity.class, id);
        if (v == null) return;

        v.setIsDelete(true);
        v.setDeletedAt(LocalDateTime.now());
        s().update(v);
    }

    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findAllPublic() {
        return s().createQuery(
            "select distinct v from VideoEntity v " +
            "join fetch v.channel ch " +
            "join fetch ch.user u " +
            "left join fetch v.category cat " +
            "where (v.isDelete is null or v.isDelete = false) " +
            "and v.status = true " +
            "and (v.isBanned is null or v.isBanned = false) " +
            "and (ch.isBan is null or ch.isBan = false) " +
            "and (ch.isDeactivate is null or ch.isDeactivate = false) " +
            "and (u.isBan is null or u.isBan = false) " +
            "and (u.isDeactivate is null or u.isDeactivate = false) " +
            "order by v.createdAt desc",
            VideoEntity.class
        ).getResultList();
    }


    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findRelatedByCategoryPublic(Integer currentId, Integer categoryId, int limit) {
        return s().createQuery(
            "select distinct v from VideoEntity v " +
            "join fetch v.channel ch " +
            "left join fetch v.category cat " +
            "where v.id <> :currentId " +
            "and (v.isDelete is null or v.isDelete = false) " +
            "and v.status = true " +
            "and (v.isBanned is null or v.isBanned = false) " +
            "and cat.id = :categoryId " +
            "order by v.createdAt desc",
            VideoEntity.class
        )
        .setParameter("currentId", currentId)
        .setParameter("categoryId", categoryId)
        .setMaxResults(limit)
        .getResultList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findLatestPublicExclude(Integer currentId, int limit) {
        return s().createQuery(
            "select distinct v from VideoEntity v " +
            "join fetch v.channel ch " +
            "left join fetch v.category cat " +
            "where v.id <> :currentId " +
            "and (v.isDelete is null or v.isDelete = false) " +
            "and v.status = true " +
            "and (v.isBanned is null or v.isBanned = false) " +
            "order by v.createdAt desc",
            VideoEntity.class
        )
        .setParameter("currentId", currentId)
        .setMaxResults(limit)
        .getResultList();
    }

    @Override
    public List<VideoEntity> findByChannel(Integer channelId) {
        return s().createQuery(
            "select v from VideoEntity v " +
            "where v.channel.id = :cid " +
            "and (v.isDelete is null or v.isDelete = false) " +
            "order by v.createdAt desc",
            VideoEntity.class
        ).setParameter("cid", channelId).getResultList();
    }

    @Override
    public List<VideoEntity> findByChannelForOwner(Integer channelId) {
        return s().createQuery(
            "select v from VideoEntity v " +
            "where v.channel.id = :cid " +
            "and (v.isDelete is null or v.isDelete = false) " +
            "order by v.createdAt desc",
            VideoEntity.class
        ).setParameter("cid", channelId).getResultList();
    }

    @Override
    public List<VideoEntity> findPublicByChannel(Integer channelId) {
        return s().createQuery(
            "select v from VideoEntity v " +
            "join v.channel ch " +
            "join ch.user u " +
            "where v.channel.id = :cid " +
            "and (v.isDelete is null or v.isDelete = false) " +
            "and v.status = true " +
            "and (v.isBanned is null or v.isBanned = false) " +
            "and (ch.isBan is null or ch.isBan = false) " +
            "and (ch.isDeactivate is null or ch.isDeactivate = false) " +
            "and (u.isBan is null or u.isBan = false) " +
            "and (u.isDeactivate is null or u.isDeactivate = false) " +
            "order by v.createdAt desc",
            VideoEntity.class
        ).setParameter("cid", channelId).getResultList();
    }


    @Override
    public void incrementView(Integer videoId) {
        s().createQuery(
            "update VideoEntity v set v.view = coalesce(v.view, 0) + 1 where v.id = :id"
        ).setParameter("id", videoId).executeUpdate();
    }

    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findSubscriptionFeed(int userId, int offset, int limit) {

        String hql =
            "select distinct v from VideoEntity v " +
            "join fetch v.channel ch " +
            "join fetch ch.user owner " +
            "left join fetch v.category cat " +
            "where (v.isDelete is null or v.isDelete = false) " +
            "and v.status = true " +
            "and (v.isBanned is null or v.isBanned = false) " +
            "and (ch.isBan is null or ch.isBan = false) " +
            "and (ch.isDeactivate is null or ch.isDeactivate = false) " +
            "and (owner.isBan is null or owner.isBan = false) " +
            "and (owner.isDeactivate is null or owner.isDeactivate = false) " +
            "and exists ( " +
            "   select 1 from SubscriptionEntity s " +
            "   where s.user.id = :uid and s.channel.id = ch.id " +
            ") " +
            "order by v.createdAt desc";

        return s().createQuery(hql, VideoEntity.class)
                .setParameter("uid", userId)
                .setFirstResult(Math.max(0, offset))
                .setMaxResults(Math.max(1, limit))
                .getResultList();
    }


    @Override
    @Transactional(readOnly = true)
    public long countSubscriptionFeed(int userId) {

        String hql =
            "select count(v.id) from VideoEntity v " +
            "join v.channel ch " +
            "join ch.user owner " +
            "where (v.isDelete is null or v.isDelete = false) " +
            "and v.status = true " +
            "and (v.isBanned is null or v.isBanned = false) " +
            "and (ch.isBan is null or ch.isBan = false) " +
            "and (ch.isDeactivate is null or ch.isDeactivate = false) " +
            "and (owner.isBan is null or owner.isBan = false) " +
            "and (owner.isDeactivate is null or owner.isDeactivate = false) " +
            "and exists ( " +
            "   select 1 from SubscriptionEntity s " +
            "   where s.user.id = :uid and s.channel.id = v.channel.id " +
            ")";

        Long c = s().createQuery(hql, Long.class)
                .setParameter("uid", userId)
                .uniqueResult();

        return c == null ? 0 : c;
    }



    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findRecentlyDeletedByChannel(Integer channelId, LocalDateTime cutoff) {
        return s().createQuery(
            "select v from VideoEntity v " +
            "where v.channel.id = :cid " +
            "and v.isDelete = true " +
            "and v.deletedAt is not null " +
            "and v.deletedAt >= :cutoff " +
            "order by v.deletedAt desc",
            VideoEntity.class
        )
        .setParameter("cid", channelId)
        .setParameter("cutoff", cutoff)
        .getResultList();
    }

    @Override
    public int restoreIfWithin(Integer videoId, LocalDateTime cutoff) {
        return s().createQuery(
            "update VideoEntity v set v.isDelete = false, v.deletedAt = null " +
            "where v.id = :id and v.isDelete = true and v.deletedAt >= :cutoff"
        )
        .setParameter("id", videoId)
        .setParameter("cutoff", cutoff)
        .executeUpdate();
    }

    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findExpiredDeleted(LocalDateTime cutoff) {
        return s().createQuery(
            "select v from VideoEntity v " +
            "where v.isDelete = true " +
            "and v.deletedAt is not null " +
            "and v.deletedAt < :cutoff",
            VideoEntity.class
        )
        .setParameter("cutoff", cutoff)
        .getResultList();
    }

    @Override
    public int hardDeleteByIds(List<Integer> ids) {
        if (ids == null || ids.isEmpty()) return 0;

        return s().createQuery(
            "delete from VideoEntity v where v.id in (:ids)"
        )
        .setParameterList("ids", ids)
        .executeUpdate();
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findTrendingPublic(int minViews, int limit) {

        String hql =
            "select distinct v from VideoEntity v " +
            "join fetch v.channel ch " +
            "join fetch ch.user u " +
            "left join fetch v.category cat " +
            "where (v.isDelete is null or v.isDelete = false) " +
            "and v.status = true " +
            "and coalesce(v.view, 0) >= :minViews " +
            "and (v.isBanned is null or v.isBanned = false) " +
            "and (ch.isBan is null or ch.isBan = false) " +
            "and (ch.isDeactivate is null or ch.isDeactivate = false) " +
            "and (u.isBan is null or u.isBan = false) " +
            "and (u.isDeactivate is null or u.isDeactivate = false) " +
            "order by coalesce(v.view, 0) desc, v.createdAt desc";

        return s().createQuery(hql, VideoEntity.class)
                .setParameter("minViews", Math.max(0, minViews))
                .setMaxResults(Math.max(1, limit))
                .getResultList();
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> searchPublic(String keyword) {

        String k = "%" + keyword.toLowerCase() + "%";

        return s().createQuery(
            "select distinct v from VideoEntity v " +
            "join fetch v.channel ch " +
            "join fetch ch.user u " +
            "left join fetch v.category cat " +
            "where (v.isDelete is null or v.isDelete = false) " +
            "and v.status = true " +
            "and (v.isBanned is null or v.isBanned = false) " +
            "and (ch.isBan is null or ch.isBan = false) " +
            "and (ch.isDeactivate is null or ch.isDeactivate = false) " +
            "and (u.isBan is null or u.isBan = false) " +
            "and (u.isDeactivate is null or u.isDeactivate = false) " +
            "and ( " +
            "     lower(v.title) like :k " +
            "  or lower(v.description) like :k " +
            "  or lower(ch.name) like :k " +
            "  or lower(cat.name) like :k " +
            ") " +
            "order by v.createdAt desc",
            VideoEntity.class
        )
        .setParameter("k", k)
        .setMaxResults(80)
        .getResultList();
    }

}
