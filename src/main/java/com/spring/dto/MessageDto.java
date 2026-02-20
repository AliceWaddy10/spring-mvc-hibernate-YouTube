package com.spring.dto;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

import lombok.*;

@Getter @Setter
@NoArgsConstructor @AllArgsConstructor
public class MessageDto {
    private Integer id;
    private Integer senderId;
    private String senderName;
    private Integer receiverId;
    private String receiverName;
    private Integer videoId;
    private String videoTitle;
    private String subject;
    private String body;
    private boolean read;
    private LocalDateTime createdAt;

    /**
     * UI helper for JSP
     * Format: dd/MM/yy hh:mm AM/PM
     */
    public String getCreatedAtFmt() {
        if (createdAt == null) return "";
        DateTimeFormatter f = DateTimeFormatter.ofPattern("dd/MM/yy hh:mm a", Locale.ENGLISH);
        return createdAt.format(f);
    }
}
