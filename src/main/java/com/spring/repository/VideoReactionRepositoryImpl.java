package com.spring.repository;

import java.util.ArrayList;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.spring.entity.VideoEntity;
import com.spring.entity.VideoReactionEntity;
import com.spring.entity.VideoReactionId;

import lombok.RequiredArgsConstructor;

@Repository
@RequiredArgsConstructor
@Transactional
public class VideoReactionRepositoryImpl implements VideoReactionRepository {

    private final SessionFactory sessionFactory;

    private Session s() {
        return sessionFactory.getCurrentSession();
    }

    /**
     * ✅ Liked videos
     * - Hide if channel deactivated / banned
     * - Auto show again when channel active
     */
    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findLikedVideosByUser(int userId) {

        List<VideoReactionEntity> reactions = s().createQuery(
            "select r from VideoReactionEntity r " +
            "join fetch r.video v " +
            "join fetch v.channel c " +
            "left join fetch v.category cat " +
            "where r.user.id = :uid " +
            "and r.reaction = true " +
            "and v.status = true " +
            "and (v.isDelete is null or v.isDelete = false) " +
            "and (v.isBanned is null or v.isBanned = false) " +
            "and (c.isBan is null or c.isBan = false) " +
            "and (c.isDeactivate is null or c.isDeactivate = false) " +
            "order by r.createAt desc",
            VideoReactionEntity.class
        )
        .setParameter("uid", userId)
        .getResultList();

        List<VideoEntity> out = new ArrayList<>();
        for (VideoReactionEntity r : reactions) {
            if (r != null && r.getVideo() != null) {
                out.add(r.getVideo());
            }
        }
        return out;
    }

    @Override
    public void deleteReaction(int userId, int videoId) {
        if (userId <= 0 || videoId <= 0) return;

        VideoReactionEntity r =
            s().get(VideoReactionEntity.class, new VideoReactionId(userId, videoId));

        if (r != null) {
            s().delete(r);
        }
    }
}
