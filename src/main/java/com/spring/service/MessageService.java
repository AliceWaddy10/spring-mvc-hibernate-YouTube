package com.spring.service;

import java.util.List;

import com.spring.dto.AdminChatDto;
import com.spring.dto.MessageDto;

public interface MessageService {

    void send(int senderId, int receiverId, Integer videoId, String subject, String body);

    /** Thread is identified by (two users + videoId). videoId null => general chat (videoKey=0). */
    boolean isThreadClosed(int userId, int otherUserId, Integer videoId);

    /** Close a thread so both sides can no longer send messages. */
    void closeThread(int adminId, int otherUserId, Integer videoId);

    List<MessageDto> inbox(int userId);

    /** Telegram-like list of conversations for left sidebar. */
    List<AdminChatDto> conversations(int userId);

    List<MessageDto> thread(int userId, int otherUserId, Integer videoId);

    int unreadCount(int userId);

    void markThreadRead(int userId, int otherUserId, Integer videoId);

    int clearInbox(int userId);
}
