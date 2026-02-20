package com.spring.service;

public interface CommentReactionService {

    /**
     * action: "like", "dislike", "remove"
     */
    void react(Integer commentId, Integer currentChannelId, String action);
}
