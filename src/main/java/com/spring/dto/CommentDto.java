package com.spring.dto;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CommentDto {

    private Integer id;

    private Integer videoId;

    private Integer channelId;
    private String channelName;
    private String channelProfilePath;

    private Integer parentId;

    private String comment;

    private LocalDateTime createdAt;
    private LocalDateTime editedAt;

    private String timeAgo;
    private String editedTimeAgo;

    private long likeCount;
    private long dislikeCount;

    private boolean likedByMe;
    private boolean dislikedByMe;
    private int replyCount;
    public int getReplyCount() { return replyCount; }
    public void setReplyCount(int replyCount) { this.replyCount = replyCount; }

    private int totalReplyCount;

    private List<CommentDto> replies = new ArrayList<>();

    public int calculateTotalReplyCount() {
        int total = 0;
        for (CommentDto r : replies) {
            total += 1 + r.calculateTotalReplyCount();
        }
        return total;
    }
}
