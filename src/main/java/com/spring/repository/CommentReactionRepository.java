package com.spring.repository;

public interface CommentReactionRepository {

    void setReaction(Integer commentId, Integer channelId, boolean dislike);

    void removeReaction(Integer commentId, Integer channelId);
}
