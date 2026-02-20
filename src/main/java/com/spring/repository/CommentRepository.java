package com.spring.repository;

import java.util.List;
import java.util.Map;

import com.spring.entity.CommentEntity;

public interface CommentRepository {

    Integer save(CommentEntity entity);

    void update(CommentEntity entity);

    CommentEntity findById(Integer id);

    void deleteByIdAndChannel(Integer commentId, Integer channelId);

    void deleteReplies(Integer parentCommentId);

    List<CommentEntity> findByVideoId(Integer videoId);

    Map<Integer, Object[]> reactionSummaryByVideo(Integer videoId, Integer currentChannelId);
}
