package com.spring.dto;

import java.time.LocalDateTime;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class NotificationChannelDto {
    private Integer id;
    private Integer channelId;
    private Integer actorUserId;
    private Integer actorChannelId;
    private String actorName;
    private String type;
    private Integer videoId;
    private String videoTitle;
    private Integer commentId;
    private String message;
    private boolean read;
    private LocalDateTime createdAt;
    private String timeAgo;
}
