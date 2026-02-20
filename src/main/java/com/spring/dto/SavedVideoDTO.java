package com.spring.dto;

import lombok.*;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
public class SavedVideoDTO {
    private Integer id;
    private String title;

    private Integer channelId;
    private String channelName;

    private Integer view;
    private Integer durationSeconds;

    private String timeAgo;

    // ✅ used in JSP: ${v.durationLabel}
    public String getDurationLabel() {
        if (durationSeconds == null) return null;
        int s = durationSeconds;
        int h = s / 3600; s %= 3600;
        int m = s / 60;   s %= 60;

        if (h > 0) return String.format("%d:%02d:%02d", h, m, s);
        return String.format("%d:%02d", m, s);
    }
}
