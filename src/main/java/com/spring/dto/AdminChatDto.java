package com.spring.dto;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter @Setter
@NoArgsConstructor @AllArgsConstructor
public class AdminChatDto {

    private Integer otherUserId;
    private String otherUserName;

    // optional context (complaint about a specific video)
    private Integer videoId;
    private String videoTitle;

    private String lastMessage;
    private LocalDateTime lastAt;
    private int unreadCount;

    /** UI helper for JSP: dd/MM/yy hh:mm AM/PM */
    public String getLastAtFmt() {
        if (lastAt == null) return "";
        DateTimeFormatter f = DateTimeFormatter.ofPattern("dd/MM/yy hh:mm a", Locale.ENGLISH);
        return lastAt.format(f);
    }
}
