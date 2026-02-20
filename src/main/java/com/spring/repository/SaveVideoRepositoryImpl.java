package com.spring.repository;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.springframework.stereotype.Repository;

import com.spring.entity.SaveVideoEntity;
import com.spring.entity.SaveVideoId;
import com.spring.entity.VideoEntity;

@Repository
public class SaveVideoRepositoryImpl implements SaveVideoRepository {

    @PersistenceContext
    private EntityManager em;

    @Override
    public boolean exists(int userId, int videoId) {
        Long count = em.createQuery(
                "select count(s) from SaveVideoEntity s " +
                "where s.id.userId = :uid and s.id.videoId = :vid",
                Long.class)
            .setParameter("uid", userId)
            .setParameter("vid", videoId)
            .getSingleResult();
        return count != null && count > 0;
    }

    @Override
    public void save(SaveVideoEntity entity) {
        em.merge(entity);
    }

    @Override
    public void deleteById(SaveVideoId id) {
        SaveVideoEntity found = em.find(SaveVideoEntity.class, id);
        if (found != null) em.remove(found);
    }

    /**
     * ✅ Saved videos (subscriber)
     * - Hide if channel deactivated / banned
     * - Auto show again when channel active
     */
    @Override
    public List<VideoEntity> findSavedVideosByUser(int userId) {
        return em.createQuery(
                "select v from SaveVideoEntity s " +
                "join s.video v " +
                "join v.channel c " +
                "where s.id.userId = :uid " +
                "and v.status = true " +
                "and (v.isDelete is null or v.isDelete = false) " +
                "and (v.isBanned is null or v.isBanned = false) " +
                "and (c.isBan is null or c.isBan = false) " +
                "and (c.isDeactivate is null or c.isDeactivate = false) " +
                "order by s.createdAt desc",
                VideoEntity.class
        ).setParameter("uid", userId)
         .getResultList();
    }
}
