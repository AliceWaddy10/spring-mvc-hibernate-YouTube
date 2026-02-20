package com.spring.config;

import java.util.Collections;
import java.util.List;
import java.util.stream.Collectors;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.servlet.HandlerInterceptor;

import com.spring.dto.ChannelMini;
import com.spring.dto.NotificationChannelView;
import com.spring.dto.NotificationDto;
import com.spring.entity.UserEntity;
import com.spring.service.CurrentChannelService;
import com.spring.service.MessageService;
import com.spring.service.NotificationService;

public class CurrentChannelInterceptor implements HandlerInterceptor {

    private static final int HEADER_NOTIFICATION_LIMIT = 8;

    @Autowired
    private CurrentChannelService currentChannelService;

    @Autowired
    private NotificationService notificationService;

    @Autowired
    private MessageService messageService;

    @Override
    public boolean preHandle(HttpServletRequest request,
                             HttpServletResponse response,
                             Object handler) {

        HttpSession session = request.getSession(false);

        // defaults for header include (avoid JSP null errors)
        request.setAttribute("currentChannel", null);
        request.setAttribute("myChannels", Collections.emptyList());

        // user notif
        request.setAttribute("unreadCount", 0);
        request.setAttribute("headerNotifications", Collections.emptyList());

        // channel notif (studio)
        request.setAttribute("channelUnreadCount", 0);
        request.setAttribute("headerChannelNotifications", Collections.emptyList());

        // ✅ messages (admin inbox)
        request.setAttribute("unreadMsgCount", 0);

        if (session == null) return true;

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null || loginUser.getId() == null) return true;

        Integer currentChannelId = (Integer) session.getAttribute("currentChannelId");

        // ===== Current channel resolve =====
        ChannelMini current = currentChannelService.resolveCurrentChannel(loginUser, currentChannelId);
        if (current != null && (currentChannelId == null || !current.getId().equals(currentChannelId))) {
            session.setAttribute("currentChannelId", current.getId());
        }
        request.setAttribute("currentChannel", current);

        // ===== My channels list =====
        List<ChannelMini> myChannels = currentChannelService.myChannelsMini(loginUser);
        request.setAttribute("myChannels", myChannels);

        // ===== USER notifications =====
        try {
            int unread = notificationService.countUnreadUser(loginUser.getId());

            List<NotificationDto> top = notificationService.listUserNotifications(loginUser.getId())
                    .stream()
                    .limit(HEADER_NOTIFICATION_LIMIT)
                    .collect(Collectors.toList());

            request.setAttribute("unreadCount", unread);
            request.setAttribute("headerNotifications", top);
        } catch (Exception e) {
            // keep defaults
        }

        // ===== MESSAGES (Admin inbox) =====
        try {
            int msgUnread = messageService.unreadCount(loginUser.getId());
            request.setAttribute("unreadMsgCount", msgUnread);
        } catch (Exception e) {
            // keep defaults
        }

        // ===== CHANNEL notifications =====
        try {
            if (current != null && current.getId() != null) {

                int chUnread = notificationService.countUnreadChannel(current.getId());

                List<NotificationChannelView> chTop =
                        notificationService.listChannelNotifications(current.getId(), HEADER_NOTIFICATION_LIMIT);

                request.setAttribute("channelUnreadCount", chUnread);
                request.setAttribute("headerChannelNotifications", chTop);
            }
        } catch (Exception e) {
            // keep defaults
        }

        return true;
    }
}
