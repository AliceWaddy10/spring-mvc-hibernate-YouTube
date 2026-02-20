package com.spring.controller;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import com.spring.dto.NotificationChannelDto;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;
import com.spring.service.AdminService;
import com.spring.service.MessageService;
import com.spring.service.NotificationService;
import com.spring.service.ReportService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/admin/reports")
public class AdminReportController {

    private final AdminService adminService;
    private final ReportService reportService;
    private final MessageService messageService;
    private final NotificationService notificationService;

    private boolean isAdmin(UserEntity u) {
        if (u == null || u.getRole() == null || u.getRole().getName() == null) return false;
        return "admin".equalsIgnoreCase(u.getRole().getName().trim());
    }

    private UserEntity requireAdmin(HttpSession session) {
        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null || loginUser.getId() == null) return null;

        UserEntity fresh = adminService.getUserById(loginUser.getId());
        return isAdmin(fresh) ? fresh : null;
    }


    @ModelAttribute
    public void addReportHeader(Model model, HttpSession session) {
        UserEntity admin = requireAdmin(session);
        if (admin == null) {
            model.addAttribute("adminUnreadReportCount", 0);
            model.addAttribute("adminTopReports", new ArrayList<>());
            return;
        }
        model.addAttribute("adminUnreadReportCount", reportService.countUnread());
        model.addAttribute("adminTopReports", reportService.topUnread(8));
    }

    @GetMapping("")
    public String reports(HttpSession session, Model model) {
        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/login";

        // load latest reports
        var list = reportService.latest(200);

        // ✅ sort: VIDEO first, newest first inside each group
        list.sort((a, b) -> {
            int av = "VIDEO".equalsIgnoreCase(a.getTargetType()) ? 0 : 1;
            int bv = "VIDEO".equalsIgnoreCase(b.getTargetType()) ? 0 : 1;
            if (av != bv) return Integer.compare(av, bv);

            if (a.getCreatedAt() == null && b.getCreatedAt() == null) return 0;
            if (a.getCreatedAt() == null) return 1;
            if (b.getCreatedAt() == null) return -1;
            return b.getCreatedAt().compareTo(a.getCreatedAt());
        });

        // ✅ build "Most reported videos" ranking
        java.util.Map<Integer, Integer> cntByVideo = new java.util.HashMap<>();
        java.util.Map<Integer, String> titleByVideo = new java.util.HashMap<>();

        for (var r : list) {
            if (!"VIDEO".equalsIgnoreCase(r.getTargetType())) continue;
            if (r.getTargetId() == null) continue;

            int vid = r.getTargetId();
            cntByVideo.put(vid, cntByVideo.getOrDefault(vid, 0) + 1);

            if (!titleByVideo.containsKey(vid)) {
                titleByVideo.put(vid, r.getTargetTitle());
            }
        }

        // sort by count desc and keep TOP 10
        java.util.List<java.util.Map<String, Object>> topVideoReports = new java.util.ArrayList<>();
        cntByVideo.entrySet().stream()
            .sorted((e1, e2) -> Integer.compare(e2.getValue(), e1.getValue()))
            .limit(10)
            .forEach(e -> {
                java.util.Map<String, Object> row = new java.util.HashMap<>();
                row.put("videoId", e.getKey());
                row.put("title", titleByVideo.getOrDefault(e.getKey(), "Video"));
                row.put("count", e.getValue());
                topVideoReports.add(row);
            });

        // calculate max (for progress bar width)
        int maxCount = 0;
        for (var row : topVideoReports) {
            int c = (Integer) row.get("count");
            if (c > maxCount) maxCount = c;
        }

        model.addAttribute("reports", list);
        model.addAttribute("topVideoReports", topVideoReports);
        model.addAttribute("topVideoMax", maxCount);

        return "admin-reports";
    }


    @PostMapping("/mark-read")
    @ResponseBody
    public Map<String, Object> markRead(HttpSession session, @RequestParam("id") Integer id) {
        Map<String, Object> m = new HashMap<>();
        if (requireAdmin(session) == null) {
            m.put("ok", false);
            m.put("message", "Unauthorized");
            return m;
        }

        reportService.markRead(id);
        m.put("ok", true);
        return m;
    }

    @PostMapping("/mark-all-read")
    @ResponseBody
    public Map<String, Object> markAllRead(HttpSession session) {
        Map<String, Object> m = new HashMap<>();
        if (requireAdmin(session) == null) {
            m.put("ok", false);
            m.put("message", "Unauthorized");
            return m;
        }

        reportService.markAllRead();
        m.put("ok", true);
        return m;
    }

    @PostMapping("/status")
    @ResponseBody
    public Map<String, Object> updateStatus(HttpSession session,
                                            @RequestParam("id") Integer id,
                                            @RequestParam("status") String status) {
        Map<String, Object> m = new HashMap<>();
        if (requireAdmin(session) == null) {
            m.put("ok", false);
            m.put("message", "Unauthorized");
            return m;
        }

        try {
            reportService.updateStatus(id, com.spring.entity.ReportEntity.Status.valueOf(status));
            m.put("ok", true);
        } catch (Exception e) {
            m.put("ok", false);
            m.put("message", "Invalid status: " + status);
        }
        return m;
    }

    // ✅ POST /admin/reports/ban-video
    // - ban/unban
    // - sends message to channel owner (reason)
    // - ALSO pushes channel bell notification (header + channel notifications)
    @PostMapping("/ban-video")
    @ResponseBody
    public Map<String, Object> banVideo(HttpSession session,
                                        @RequestParam("videoId") Integer videoId,
                                        @RequestParam("ban") boolean ban,
                                        @RequestParam(value = "reason", required = false) String reason) {

        Map<String, Object> m = new HashMap<>();
        UserEntity admin = requireAdmin(session);

        if (admin == null) {
            m.put("ok", false);
            m.put("message", "Unauthorized");
            return m;
        }

        adminService.toggleVideoBan(videoId, ban);

        VideoEntity video = adminService.getVideoById(videoId);
        if (video == null) {
            m.put("ok", false);
            m.put("message", "Video not found");
            return m;
        }

        if (video.getChannel() != null && video.getChannel().getUser() != null) {
            UserEntity owner = video.getChannel().getUser();

            String cleanReason = (reason == null || reason.trim().isEmpty())
                    ? "(No reason provided)"
                    : reason.trim();

            // ✅ push CHANNEL bell notification so it appears in header dropdown
            if (video.getChannel().getId() != null) {
                NotificationChannelDto n = new NotificationChannelDto();
                n.setChannelId(video.getChannel().getId());

                // actor = admin user (admin may not have a channel)
                n.setActorUserId(admin.getId());
                n.setActorChannelId(null);

                n.setType(ban ? "ADMIN_VIDEO_BAN" : "ADMIN_VIDEO_UNBAN");
                n.setVideoId(video.getId());
                n.setMessage(cleanReason);

                notificationService.pushChannelNotification(n);
            }

            String subject = ban
                    ? "Your video was banned by Admin"
                    : "Your video was unbanned by Admin";

            String body =
                "Video title: " + safe(video.getTitle()) + "\n\n" +
                "Action: " + (ban ? "BANNED" : "UNBANNED") + "\n\n" +
                "Reason:\n" +
                cleanReason +
                "\n\nYou can reply to this message to contact Admin.";

            messageService.send(
                    admin.getId(),
                    owner.getId(),
                    video.getId(),
                    subject,
                    body
            );
        }

        m.put("ok", true);
        return m;
    }

    private String safe(String s) {
        return s == null ? "" : s;
    }
    
    // ✅ POST /admin/reports/delete
    // Hard delete a report record (admin only)
    @PostMapping("/delete")
    @ResponseBody
    public Map<String, Object> deleteReport(HttpSession session,
                                           @RequestParam("id") Integer id) {
        Map<String, Object> m = new HashMap<>();
        if (requireAdmin(session) == null) {
            m.put("ok", false);
            m.put("message", "Unauthorized");
            return m;
        }

        reportService.delete(id);
        m.put("ok", true);
        return m;
    }

}
