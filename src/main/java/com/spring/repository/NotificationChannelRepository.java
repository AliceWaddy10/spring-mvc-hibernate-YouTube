package com.spring.repository;

import java.util.List;

import com.spring.dto.NotificationChannelDto;
import com.spring.dto.NotificationChannelView;

public interface NotificationChannelRepository {

    
    void add(NotificationChannelDto dto);

    List<NotificationChannelDto> findByChannel(int channelId);

    List<NotificationChannelView> findViewByChannel(int channelId, int limit);

    int countUnreadByChannel(int channelId);

    void markAllAsRead(int channelId);

    int markOneAsRead(int channelId, int notificationId);
}
