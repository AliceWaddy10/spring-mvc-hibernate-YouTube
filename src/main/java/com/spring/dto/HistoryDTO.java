package com.spring.dto;

import java.time.LocalDateTime;
import lombok.*;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
public class HistoryDTO {
    private Integer historyId;

    private Integer videoId;
    private String videoTitle;

    private Integer channelId;
    private String channelName;

    private Integer lastPositionSeconds;
    private LocalDateTime watchedAt;

    private String timeAgo; // for UI
}
