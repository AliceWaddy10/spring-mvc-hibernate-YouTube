package com.spring.repository;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.spring.entity.ChannelEntity;
import com.spring.entity.CommentEntity;
import com.spring.entity.CommentReactionEntity;
import com.spring.entity.CommentReactionId;

import lombok.RequiredArgsConstructor;

@Repository
@RequiredArgsConstructor
@Transactional
public class CommentReactionRepositoryImpl implements CommentReactionRepository {

    private final SessionFactory sessionFactory;

    private Session s() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    public void setReaction(Integer commentId, Integer channelId, boolean dislike) {
        if (commentId == null || channelId == null) return;

        // ✅ verify parent exists (prevents FK error)
        CommentEntity comment = s().get(CommentEntity.class, commentId);
        if (comment == null) {
            // comment id doesn't exist in comments table
            return;
        }

        ChannelEntity channel = s().get(ChannelEntity.class, channelId);
        if (channel == null) {
            return;
        }

        CommentReactionId id = new CommentReactionId(commentId, channelId);

        CommentReactionEntity entity = s().get(CommentReactionEntity.class, id);
        if (entity == null) {
            entity = new CommentReactionEntity();
            entity.setId(id);
            entity.setComment(comment);
            entity.setChannel(channel);
        }

        entity.setReaction(dislike); // false=like, true=dislike
        s().saveOrUpdate(entity);
    }


    @Override
    public void removeReaction(Integer commentId, Integer channelId) {
        if (commentId == null || channelId == null) return;

        CommentReactionEntity existing =
                s().get(CommentReactionEntity.class, new CommentReactionId(commentId, channelId));

        if (existing != null) {
            s().delete(existing);
        }
    }
}
