package com.spring.repository;

import java.util.List;
import com.spring.dto.NotificationDto;

public interface NotificationRepository {

    // create notifications for subscribers (skip muted)
    int addNotificationsForNewVideo(int channelId, int videoId);

    // full page list
    List<NotificationDto> findByUser(int userId);

    // header top list (fast)
    List<NotificationDto> findByUserLimit(int userId, int limit);

    int countUnread(int userId);

    void markAllRead(int userId);

    void hide(int notificationId, int userId);

    void deleteByChannel(int userId, int channelId);
}
