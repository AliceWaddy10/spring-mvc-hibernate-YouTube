package com.spring.service;

import java.util.List;

import com.spring.dto.NotificationChannelDto;
import com.spring.dto.NotificationChannelView;
import com.spring.dto.NotificationDto;

public interface NotificationService {

    void createForNewVideo(int channelId, int videoId);

    List<NotificationDto> listUserNotifications(int userId);

    // ✅ header fast list
    List<NotificationDto> listUserNotifications(int userId, int limit);

    int countUnreadUser(int userId);

    void markAllReadUser(int userId);

    void hideUserNotification(int userId, int notificationId);

    // ✅ means mute channel (not unsubscribe)
    void turnOffChannelNotifications(int userId, int channelId);

    List<NotificationChannelView> listChannelNotifications(int channelId, int limit);

    default List<NotificationChannelView> listChannelNotifications(int channelId) {
        return listChannelNotifications(channelId, 10);
    }

    int countUnreadChannel(int channelId);

    void markAllReadChannel(int channelId);

    boolean markChannelNotificationRead(int channelId, int notificationId);

    void pushChannelNotification(NotificationChannelDto dto);
}
