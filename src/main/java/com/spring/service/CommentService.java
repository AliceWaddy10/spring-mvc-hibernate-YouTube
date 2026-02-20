package com.spring.service;

import java.util.List;
import com.spring.dto.CommentDto;

public interface CommentService {

    List<CommentDto> getCommentsByVideo(Integer videoId, Integer currentChannelId);

    void addComment(Integer videoId, Integer channelId, String text, Integer parentId);

    boolean updateComment(Integer commentId, Integer currentChannelId, String newText);

    boolean deleteComment(Integer commentId, Integer currentChannelId);
}
