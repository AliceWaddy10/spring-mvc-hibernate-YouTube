package com.spring.dto;

import java.time.LocalDateTime;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class NotificationDto {

    private Integer id;
    private Integer videoId;
    private String videoTitle;

    private Integer channelId;
    private String channelName;

    private String thumbnailPath;

    private LocalDateTime createdAt;
    private boolean read;

    private String targetUrl;

    private String timeAgo;

    /**
     * ✅ Used by HQL: `select new com.spring.dto.NotificationDto(...)`
     * Must match the exact argument list used in NotificationRepositoryImpl.
     */
    public NotificationDto(Integer id,
                           Integer videoId,
                           String videoTitle,
                           Integer channelId,
                           String channelName,
                           String thumbnailPath,
                           LocalDateTime createdAt,
                           Boolean read,
                           String targetUrl) {

        this.id = id;
        this.videoId = videoId;
        this.videoTitle = videoTitle;
        this.channelId = channelId;
        this.channelName = channelName;
        this.thumbnailPath = thumbnailPath;
        this.createdAt = createdAt;
        this.read = (read != null && read);
        this.targetUrl = targetUrl;
        this.timeAgo = null;
    }
}
