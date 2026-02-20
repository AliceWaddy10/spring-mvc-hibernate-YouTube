package com.spring.service;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.dto.NotificationChannelDto;
import com.spring.dto.NotificationChannelView;
import com.spring.dto.NotificationDto;
import com.spring.repository.NotificationChannelRepository;
import com.spring.repository.NotificationRepository;
import com.spring.repository.SubscriptionRepository;
import com.spring.util.TimeAgoUtil;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
@Transactional
public class NotificationServiceImpl implements NotificationService {

    private final NotificationRepository notificationRepository;
    private final NotificationChannelRepository notificationChannelRepository;
    private final SubscriptionRepository subscriptionRepository;

    // ========== USER NOTIFICATIONS ==========

    @Override
    public void createForNewVideo(int channelId, int videoId) {
        // ✅ creates notifications only for NOT muted subscribers (repo handles filtering)
        notificationRepository.addNotificationsForNewVideo(channelId, videoId);
    }

    @Override
    public List<NotificationDto> listUserNotifications(int userId) {
        List<NotificationDto> list = notificationRepository.findByUser(userId);
        decorate(list);
        return list;
    }

    @Override
    public List<NotificationDto> listUserNotifications(int userId, int limit) {
        List<NotificationDto> list = notificationRepository.findByUserLimit(userId, limit);
        decorate(list);
        return list;
    }

    private void decorate(List<NotificationDto> list) {
        for (NotificationDto d : list) {
            d.setTimeAgo(TimeAgoUtil.toTimeAgo(d.getCreatedAt()));

            if (d.getVideoId() != null) {
                d.setTargetUrl("/video/watch?id=" + d.getVideoId());
            } else {
                d.setTargetUrl("/notifications");
            }
        }
    }

    @Override
    public int countUnreadUser(int userId) {
        return notificationRepository.countUnread(userId);
    }

    @Override
    public void markAllReadUser(int userId) {
        notificationRepository.markAllRead(userId);
    }

    @Override
    public void hideUserNotification(int userId, int notificationId) {
        notificationRepository.hide(notificationId, userId);
    }

    @Override
    public void turnOffChannelNotifications(int userId, int channelId) {
        // ✅ IMPORTANT:
        // "Turn off notifications" should NOT delete subscription.
        // It should MUTE the subscription.
        subscriptionRepository.updateNotificationLevel(userId, channelId, "NONE");

        // optional: delete old notifs from this channel (your previous behavior)
        notificationRepository.deleteByChannel(userId, channelId);
    }

    // ========== CHANNEL / STUDIO NOTIFICATIONS ==========

    @Override
    public List<NotificationChannelView> listChannelNotifications(int channelId, int limit) {
        List<NotificationChannelView> list =
                notificationChannelRepository.findViewByChannel(channelId, limit);

        for (NotificationChannelView n : list) {
            n.setTimeAgo(TimeAgoUtil.toTimeAgo(n.getCreatedAt()));

            String type = (n.getType() == null) ? "" : n.getType();

            switch (type) {
                case "SUBSCRIBE":
                    if (n.getActorChannelId() != null) {
                        n.setTargetUrl("/channel?id=" + n.getActorChannelId());
                    } else {
                        n.setTargetUrl("/channel/notifications");
                    }
                    break;

                case "VIDEO_LIKE":
                    if (n.getVideoId() != null) {
                        n.setTargetUrl("/video/watch?id=" + n.getVideoId());
                    } else {
                        n.setTargetUrl("/channel/notifications");
                    }
                    break;

                case "ADMIN_VIDEO_BAN":
                case "ADMIN_VIDEO_UNBAN":
                    if (n.getVideoId() != null) {
                        n.setTargetUrl("/video/watch?id=" + n.getVideoId());
                    } else {
                        n.setTargetUrl("/channel/notifications");
                    }
                    break;

                case "COMMENT":
                case "REPLY":
                case "COMMENT_LIKE":
                    if (n.getVideoId() != null) {
                        String base = "/video/watch?id=" + n.getVideoId();
                        if (n.getCommentId() != null) {
                            n.setTargetUrl(base + "#comment-" + n.getCommentId());
                        } else {
                            n.setTargetUrl(base);
                        }
                    } else {
                        n.setTargetUrl("/channel/notifications");
                    }
                    break;

                default:
                    n.setTargetUrl("/channel/notifications");
            }
        }
        return list;
    }

    @Override
    public int countUnreadChannel(int channelId) {
        return notificationChannelRepository.countUnreadByChannel(channelId);
    }

    @Override
    public void markAllReadChannel(int channelId) {
        notificationChannelRepository.markAllAsRead(channelId);
    }

    @Override
    public boolean markChannelNotificationRead(int channelId, int notificationId) {
        return notificationChannelRepository.markOneAsRead(channelId, notificationId) > 0;
    }

    @Override
    public void pushChannelNotification(NotificationChannelDto dto) {
        notificationChannelRepository.add(dto);
    }
}
