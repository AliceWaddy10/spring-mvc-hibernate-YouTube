package com.spring.service;

import java.time.LocalDateTime;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Service;

import com.spring.dto.NotificationChannelDto;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;
import com.spring.entity.VideoReactionEntity;
import com.spring.entity.VideoReactionId;

import lombok.RequiredArgsConstructor;

import javax.transaction.Transactional;

@Service
@RequiredArgsConstructor
@Transactional
public class VideoReactionServiceImpl implements VideoReactionService {

    private final SessionFactory sessionFactory;

    // ✅ NEW
    private final NotificationService notificationService;

    private Session ss() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    public long countLikes(int videoId) {
        Long cnt = (Long) ss().createQuery(
                "select count(r) from VideoReactionEntity r " +
                "where r.video.id = :v and r.reaction = true"
        )
        .setParameter("v", videoId)
        .uniqueResult();

        return cnt == null ? 0L : cnt;
    }

    @Override
    public long countDislikes(int videoId) {
        Long cnt = (Long) ss().createQuery(
                "select count(r) from VideoReactionEntity r " +
                "where r.video.id = :v and r.reaction = false"
        )
        .setParameter("v", videoId)
        .uniqueResult();

        return cnt == null ? 0L : cnt;
    }

    @Override
    public Boolean getUserReaction(int userId, int videoId) {
        if (userId <= 0 || videoId <= 0) return null;

        VideoReactionEntity r = ss().get(VideoReactionEntity.class, new VideoReactionId(userId, videoId));
        return (r == null ? null : r.getReaction());
    }

    @Override
    public ReactionResult toggleReaction(int userId, int videoId, boolean reaction) {
        if (userId <= 0 || videoId <= 0) {
            return new ReactionResult(0, 0, "none");
        }

        UserEntity user = ss().get(UserEntity.class, userId);
        VideoEntity video = ss().get(VideoEntity.class, videoId);
        if (user == null || video == null) {
            return new ReactionResult(0, 0, "none");
        }

        VideoReactionId rid = new VideoReactionId(userId, videoId);
        VideoReactionEntity existing = ss().get(VideoReactionEntity.class, rid);

        if (existing == null) {
            VideoReactionEntity nr = new VideoReactionEntity();
            nr.setId(rid);
            nr.setUser(user);
            nr.setVideo(video);
            nr.setReaction(reaction);
            nr.setCreateAt(LocalDateTime.now());
            ss().save(nr);
        } else {
            Boolean cur = existing.getReaction();
            if (cur != null && cur.booleanValue() == reaction) {
                ss().delete(existing);
            } else {
                existing.setReaction(reaction);
                existing.setCreateAt(LocalDateTime.now());
                ss().update(existing);
            }
        }

        long likes = countLikes(videoId);
        long dislikes = countDislikes(videoId);
        Boolean mine = getUserReaction(userId, videoId);
        String my = (mine == null) ? "none" : (mine ? "like" : "dislike");

        // ✅ IMPORTANT FIX: when user ends with "like" -> notify channel owner (studio)
        if ("like".equals(my) && video.getChannel() != null && video.getChannel().getId() != null) {
            Integer receiverChannelId = video.getChannel().getId();

            // don't notify if owner liked own video
            if (video.getChannel().getUser() == null || video.getChannel().getUser().getId() == null
                    || video.getChannel().getUser().getId().intValue() != userId) {

                NotificationChannelDto dto = new NotificationChannelDto();
                dto.setChannelId(receiverChannelId);
                dto.setType("VIDEO_LIKE");
                dto.setActorUserId(userId);
                dto.setActorChannelId(null);
                dto.setVideoId(videoId);
                dto.setCommentId(null);

                notificationService.pushChannelNotification(dto);
            }
        }

        return new ReactionResult(likes, dislikes, my);
    }
}
