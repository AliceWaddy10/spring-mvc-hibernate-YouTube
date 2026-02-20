package com.spring.dto;

import java.time.LocalDateTime;
import lombok.Data;

@Data
public class NotificationChannelView {
    private Integer id;
    private String type;
    private Boolean read;

    private Integer actorChannelId;
    private String actorName;
    private String actorProfilePath;

    private Integer videoId;
    private String videoTitle;

    private Integer commentId;

    // optional message (e.g. admin ban reason)
    private String message;

    private LocalDateTime createdAt;

    private String targetUrl;

    private String timeAgo;
}
