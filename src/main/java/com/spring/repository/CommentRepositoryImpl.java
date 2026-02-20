package com.spring.repository;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.spring.entity.CommentEntity;

import lombok.RequiredArgsConstructor;

@Repository
@RequiredArgsConstructor
@Transactional
public class CommentRepositoryImpl implements CommentRepository {

    private final SessionFactory sessionFactory;

    private Session s() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    public Integer save(CommentEntity entity) {
        return (Integer) s().save(entity);
    }

    @Override
    public void update(CommentEntity entity) {
        s().update(entity);
    }

    @Override
    @Transactional(readOnly = true)
    public CommentEntity findById(Integer id) {
        return s().get(CommentEntity.class, id);
    }

    @Override
    public void deleteByIdAndChannel(Integer commentId, Integer channelId) {
        deleteReplies(commentId);

        s().createQuery(
            "delete from CommentEntity c where c.id = :id and c.channel.id = :cid"
        ).setParameter("id", commentId)
         .setParameter("cid", channelId)
         .executeUpdate();
    }

    @Override
    public void deleteReplies(Integer parentCommentId) {
        s().createQuery(
            "delete from CommentEntity c where c.parent.id = :pid"
        ).setParameter("pid", parentCommentId)
         .executeUpdate();
    }

    @Override
    @Transactional(readOnly = true)
    public List<CommentEntity> findByVideoId(Integer videoId) {
        return s().createQuery(
            "select distinct c from CommentEntity c " +
            "join fetch c.channel ch " +
            "left join fetch ch.user u " +
            "where c.video.id = :vid " +
            "order by c.id asc",
            CommentEntity.class
        ).setParameter("vid", videoId)
         .getResultList();
    }

    @Override
    @Transactional(readOnly = true)
    public Map<Integer, Object[]> reactionSummaryByVideo(Integer videoId, Integer currentChannelId) {

        // CommentReactionEntity.reaction: false=like, true=dislike
        List<Object[]> rows = s().createQuery(
            "select cr.comment.id, " +
            "sum(case when cr.reaction = false then 1 else 0 end), " +
            "sum(case when cr.reaction = true then 1 else 0 end), " +
            "max(case when (:cid is not null and cr.channel.id = :cid and cr.reaction = false) then 1 else 0 end), " +
            "max(case when (:cid is not null and cr.channel.id = :cid and cr.reaction = true) then 1 else 0 end) " +
            "from CommentReactionEntity cr " +
            "where cr.comment.video.id = :vid " +
            "group by cr.comment.id",
            Object[].class
        ).setParameter("vid", videoId)
         .setParameter("cid", currentChannelId)
         .getResultList();

        Map<Integer, Object[]> map = new HashMap<>();
        for (Object[] r : rows) {
            Integer cid = (Integer) r[0];
            map.put(cid, r);
        }
        return map;
    }
}
