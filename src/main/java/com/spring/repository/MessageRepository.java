package com.spring.repository;

import java.util.List;
import com.spring.dto.MessageDto;
import com.spring.entity.MessageEntity;

public interface MessageRepository {
    void save(MessageEntity m);

    List<MessageDto> inbox(int userId, int limit);

    /**
     * Recent messages where userId is either sender or receiver.
     * Used to build grouped conversation list in Java.
     */
    List<MessageDto> recentRelated(int userId, int limit);

    List<MessageDto> thread(int userId, int otherUserId, Integer videoId);

    int countUnread(int userId);

    /** Unread count for a specific thread (other user + optional video). */
    int countUnreadThread(int userId, int otherUserId, Integer videoId);

    void markThreadRead(int userId, int otherUserId, Integer videoId);
    int deleteInbox(int userId);

}
