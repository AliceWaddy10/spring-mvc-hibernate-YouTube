package com.spring.controller;

import java.util.List;

import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import com.spring.dto.AdminChatDto;
import com.spring.dto.MessageDto;
import com.spring.entity.UserEntity;
import com.spring.service.AdminService;
import com.spring.service.MessageService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/admin/messages")
public class AdminMessageController {

    private final MessageService messageService;
    private final AdminService adminService;

    private boolean isAdmin(UserEntity u) {
        if (u == null || u.getRole() == null || u.getRole().getName() == null) return false;
        return "admin".equalsIgnoreCase(u.getRole().getName().trim());
    }

    private UserEntity requireAdmin(HttpSession session) {
        UserEntity u = (UserEntity) session.getAttribute("loginUser");
        if (u == null || u.getId() == null) return null;

        UserEntity fresh = adminService.getUserById(u.getId());
        return isAdmin(fresh) ? fresh : null;
    }

    // Telegram-like Messages UI (left: chat list, right: conversation)
    // /admin/messages?otherUserId=5&videoId=10
    @GetMapping("")
    public String inbox(HttpSession session,
                        @RequestParam(value = "otherUserId", required = false) Integer otherUserId,
                        @RequestParam(value = "videoId", required = false) Integer videoId,
                        Model model) {

        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/access-denied";

        // ✅ IMPORTANT: always provide default so JSP can read it
        model.addAttribute("threadClosed", false);

        List<AdminChatDto> conversations = messageService.conversations(admin.getId());
        model.addAttribute("conversations", conversations);

        // If no selected conversation, auto-open the first one
        if (otherUserId == null && conversations != null && !conversations.isEmpty()) {
            otherUserId = conversations.get(0).getOtherUserId();
            videoId = conversations.get(0).getVideoId();
        }

        if (otherUserId != null) {
            List<MessageDto> thread = messageService.thread(admin.getId(), otherUserId, videoId);
            model.addAttribute("thread", thread);
            messageService.markThreadRead(admin.getId(), otherUserId, videoId);

            boolean threadClosed = messageService.isThreadClosed(admin.getId(), otherUserId, videoId);
            model.addAttribute("threadClosed", threadClosed);
        }

        model.addAttribute("selectedOtherUserId", otherUserId);
        model.addAttribute("selectedVideoId", videoId);

        return "admin-message-telegram";
    }

    // ✅ Finish/Close conversation (admin only)
    @PostMapping("/finish")
    public String finish(HttpSession session,
                         @RequestParam("otherUserId") int otherUserId,
                         @RequestParam(value = "videoId", required = false) Integer videoId) {

        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/access-denied";

        messageService.closeThread(admin.getId(), otherUserId, videoId);

        if (videoId != null) return "redirect:/admin/messages?otherUserId=" + otherUserId + "&videoId=" + videoId;
        return "redirect:/admin/messages?otherUserId=" + otherUserId;
    }

    // Backward compatible URL: /admin/messages/5?videoId=10
    @GetMapping("/{otherUserId}")
    public String view(@PathVariable int otherUserId,
                       @RequestParam(value = "videoId", required = false) Integer videoId) {
        if (videoId != null) return "redirect:/admin/messages?otherUserId=" + otherUserId + "&videoId=" + videoId;
        return "redirect:/admin/messages?otherUserId=" + otherUserId;
    }

    // ✉️ Reply
    @PostMapping("/reply")
    public String reply(HttpSession session,
                        @RequestParam int toUserId,
                        @RequestParam(required = false) Integer videoId,
                        @RequestParam String body) {

        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/access-denied";

        // If admin already closed this conversation, do not allow sending.
        if (messageService.isThreadClosed(admin.getId(), toUserId, videoId)) {
            if (videoId != null) return "redirect:/admin/messages?otherUserId=" + toUserId + "&videoId=" + videoId;
            return "redirect:/admin/messages?otherUserId=" + toUserId;
        }

        String msg = (body == null) ? "" : body.trim();
        if (msg.isEmpty()) {
            return "redirect:/admin/messages?otherUserId=" + toUserId +
                    (videoId != null ? ("&videoId=" + videoId) : "");
        }

        messageService.send(
                admin.getId(),
                toUserId,
                videoId,
                "Admin reply",
                msg
        );

        if (videoId != null) return "redirect:/admin/messages?otherUserId=" + toUserId + "&videoId=" + videoId;
        return "redirect:/admin/messages?otherUserId=" + toUserId;
    }

    @GetMapping("/unread-count")
    @ResponseBody
    public java.util.Map<String, Object> unreadCount(HttpSession session) {
        UserEntity admin = requireAdmin(session);
        int unread = (admin == null) ? 0 : messageService.unreadCount(admin.getId());
        java.util.Map<String, Object> map = new java.util.HashMap<>();
        map.put("unread", unread);
        return map;
    }
}
