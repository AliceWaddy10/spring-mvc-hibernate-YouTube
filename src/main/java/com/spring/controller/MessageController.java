package com.spring.controller;

import java.util.HashMap;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import com.spring.entity.UserEntity;
import com.spring.service.MessageService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/messages")
public class MessageController {

    private final SessionFactory sessionFactory;
    private final MessageService messageService;

    private Session ss() {
        return sessionFactory.getCurrentSession();
    }

    private UserEntity requireLogin(HttpSession session) {
        UserEntity u = (UserEntity) session.getAttribute("loginUser");
        if (u == null || u.getId() == null) return null;
        return ss().get(UserEntity.class, u.getId());
    }

    /**
     * GET /messages
     */
    @GetMapping("")
    public String inbox(HttpSession session, Model model) {
        UserEntity me = requireLogin(session);
        if (me == null) return "redirect:/login";

        model.addAttribute("unreadMsgCount", messageService.unreadCount(me.getId()));
        model.addAttribute("inbox", messageService.inbox(me.getId()));
        return "messages-inbox";
    }

    /**
     * GET /messages/thread?otherId=1&videoId=10
     */
    @GetMapping("/thread")
    public String thread(HttpSession session,
                         Model model,
                         @RequestParam("otherId") Integer otherId,
                         @RequestParam(value = "videoId", required = false) Integer videoId) {

        UserEntity me = requireLogin(session);
        if (me == null) return "redirect:/login";
        if (otherId == null) return "redirect:/messages";

        // ✅ Left sidebar list (messages-thread.jsp uses "conversations")
        model.addAttribute("conversations", messageService.conversations(me.getId()));

        // ✅ Selected ids (messages-thread.jsp uses selectedOtherUserId / selectedVideoId)
        model.addAttribute("selectedOtherUserId", otherId);
        model.addAttribute("selectedVideoId", videoId);

        // ✅ Also keep your old names if other code still uses them
        model.addAttribute("otherId", otherId);
        model.addAttribute("videoId", videoId);

        // ✅ Closed status (messages-thread.jsp uses threadClosed)
        boolean threadClosed = messageService.isThreadClosed(me.getId(), otherId, videoId);
        model.addAttribute("threadClosed", threadClosed);

        // mark messages from other as read
        messageService.markThreadRead(me.getId(), otherId, videoId);

        model.addAttribute("unreadMsgCount", messageService.unreadCount(me.getId()));
        model.addAttribute("thread", messageService.thread(me.getId(), otherId, videoId));

        return "messages-thread";
    }

    /**
     * POST /messages/send
     * body: receiverId, videoId?, body
     */
    @PostMapping("/send")
    @ResponseBody
    public ResponseEntity<Map<String, Object>> send(HttpSession session,
                                                    @RequestParam("receiverId") Integer receiverId,
                                                    @RequestParam(value = "videoId", required = false) Integer videoId,
                                                    @RequestParam("body") String body) {

        Map<String, Object> res = new HashMap<>();
        UserEntity me = requireLogin(session);
        if (me == null) {
            res.put("ok", false);
            res.put("message", "Unauthorized");
            return ResponseEntity.status(401).body(res);
        }

        if (receiverId == null || body == null || body.trim().isEmpty()) {
            res.put("ok", false);
            res.put("message", "Missing data");
            return ResponseEntity.badRequest().body(res);
        }

        messageService.send(me.getId(), receiverId, videoId, null, body.trim());

        res.put("ok", true);
        return ResponseEntity.ok(res);
    }

    /**
     * Convenience link for notifications:
     * GET /messages/contact-admin?videoId=123
     * Finds the first admin user (role.id=1) and redirects to the correct thread.
     */
    @GetMapping("/contact-admin")
    public String contactAdmin(HttpSession session,
                               @RequestParam(value = "videoId", required = false) Integer videoId) {

        UserEntity me = requireLogin(session);
        if (me == null) return "redirect:/login";

        Integer adminId = ss().createQuery(
                "select u.id from UserEntity u where u.role.id=1 order by u.id asc",
                Integer.class
        ).setMaxResults(1).uniqueResult();

        if (adminId == null) {
            return "redirect:/messages";
        }

        String url = "redirect:/messages/thread?otherId=" + adminId;
        if (videoId != null) url += "&videoId=" + videoId;
        return url;
    }

    @PostMapping("/clear")
    @ResponseBody
    public java.util.Map<String, Object> clearInbox(HttpSession session) {

        UserEntity u = (UserEntity) session.getAttribute("loginUser");
        int userId = (u == null || u.getId() == null) ? 0 : u.getId();

        java.util.Map<String, Object> res = new java.util.HashMap<>();
        if (userId == 0) {
            res.put("ok", false);
            res.put("message", "Not logged in");
            return res;
        }

        int deleted = messageService.clearInbox(userId);
        res.put("ok", true);
        res.put("deleted", deleted);
        return res;
    }

}
