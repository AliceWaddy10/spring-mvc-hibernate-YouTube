package com.spring.controller;

import java.util.List;

import javax.servlet.http.HttpSession;

import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import com.spring.dto.NotificationChannelView;
import com.spring.dto.NotificationDto;
import com.spring.entity.UserEntity;
import com.spring.service.NotificationService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
public class NotificationController {

    private final NotificationService notificationService;

    private static final int HEADER_LIMIT = 8;
    private static final int STUDIO_HEADER_LIMIT = 10;

    // ===================== USER NOTIFICATIONS =====================

    @GetMapping("/notifications")
    public String notificationsPage(HttpSession session, Model model) {
        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null) return "redirect:/login";

        int userId = loginUser.getId();

        addHeaderNotifications(model, userId);

        List<NotificationDto> notifications = notificationService.listUserNotifications(userId);
        model.addAttribute("notifications", notifications);

        model.addAttribute("activeSection", "notifications");
        return "notifications";
    }

    @PostMapping("/notifications/mark-read")
    @ResponseBody
    public ResponseEntity<Void> markAllRead(HttpSession session) {
        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null) return ResponseEntity.status(401).build();

        notificationService.markAllReadUser(loginUser.getId());
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/notifications/hide")
    @ResponseBody
    public ResponseEntity<Void> hideOne(HttpSession session,
                                       @RequestParam("id") Integer id) {

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null) return ResponseEntity.status(401).build();
        if (id == null) return ResponseEntity.badRequest().build();

        notificationService.hideUserNotification(loginUser.getId(), id);
        return ResponseEntity.noContent().build();
    }

    /**
     * Turn off notifications for a channel (MUTE):
     * POST /notifications/turn-off?channelId=77
     */
    @PostMapping("/notifications/turn-off")
    @ResponseBody
    public ResponseEntity<Void> turnOff(HttpSession session,
                                        @RequestParam("channelId") Integer channelId) {

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null) return ResponseEntity.status(401).build();
        if (channelId == null) return ResponseEntity.badRequest().build();

        notificationService.turnOffChannelNotifications(loginUser.getId(), channelId);
        return ResponseEntity.noContent().build();
    }

    // ===================== CHANNEL / STUDIO NOTIFICATIONS =====================

    @GetMapping("/channel/notifications")
    public String channelNotificationsPage(HttpSession session, Model model) {
        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null) return "redirect:/login";

        Integer currentChannelId = (Integer) session.getAttribute("currentChannelId");
        if (currentChannelId == null) return "redirect:/channel/my";

        addHeaderNotificationsIfUser(model, loginUser.getId());

        int unread = notificationService.countUnreadChannel(currentChannelId);

        List<NotificationChannelView> list =
                notificationService.listChannelNotifications(currentChannelId, 200);

        model.addAttribute("unreadNotificationCount", unread);
        model.addAttribute("notifications", list);

        return "channel-notifications";
    }

    @PostMapping("/channel/notifications/mark-read")
    @ResponseBody
    public ResponseEntity<Void> markChannelAllRead(HttpSession session) {
        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null) return ResponseEntity.status(401).build();

        Integer currentChannelId = (Integer) session.getAttribute("currentChannelId");
        if (currentChannelId == null) return ResponseEntity.badRequest().build();

        notificationService.markAllReadChannel(currentChannelId);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/channel/notification-read")
    @ResponseBody
    public ResponseEntity<Void> markOneChannelRead(HttpSession session,
                                                  @RequestParam("id") Integer id) {

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null) return ResponseEntity.status(401).build();

        Integer currentChannelId = (Integer) session.getAttribute("currentChannelId");
        if (currentChannelId == null) return ResponseEntity.badRequest().build();
        if (id == null) return ResponseEntity.badRequest().build();

        notificationService.markChannelNotificationRead(currentChannelId, id);
        return ResponseEntity.noContent().build();
    }

    // ===================== OPTIONAL: AJAX dropdown endpoint =====================

    @GetMapping("/notifications/header")
    @ResponseBody
    public ResponseEntity<?> headerData(HttpSession session) {
        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null) return ResponseEntity.status(401).build();

        int userId = loginUser.getId();
        int unread = notificationService.countUnreadUser(userId);

        // ✅ fast
        List<NotificationDto> top = notificationService.listUserNotifications(userId, HEADER_LIMIT);

        return ResponseEntity.ok(new HeaderNotifResponse(unread, top));
    }

    // ===================== HELPERS =====================

    private void addHeaderNotifications(Model model, int userId) {
        int unread = notificationService.countUnreadUser(userId);

        // ✅ fast (no stream limit from full list)
        List<NotificationDto> top = notificationService.listUserNotifications(userId, HEADER_LIMIT);

        model.addAttribute("unreadCount", unread);
        model.addAttribute("headerNotifications", top);
    }

    private void addHeaderNotificationsIfUser(Model model, Integer userId) {
        if (userId == null) return;
        addHeaderNotifications(model, userId);
    }

    public static class HeaderNotifResponse {
        public int unreadCount;
        public List<NotificationDto> notifications;

        public HeaderNotifResponse(int unreadCount, List<NotificationDto> notifications) {
            this.unreadCount = unreadCount;
            this.notifications = notifications;
        }
    }
}
