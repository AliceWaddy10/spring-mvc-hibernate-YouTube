package com.spring.dto;

import lombok.*;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
public class LikedVideoDTO {
    private Integer id;
    private String title;

    private Integer channelId;
    private String channelName;

    private Integer view;
    private Integer durationSeconds;

    // optional for UI
    private String timeAgo;
}
