package com.spring.controller;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import com.spring.entity.CategoryEntity;
import com.spring.entity.ChannelEntity;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;
import com.spring.service.AdminService;
import com.spring.service.MessageService;
import com.spring.service.ReportService;
import com.spring.util.StorageUtil;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/admin")
public class AdminController {

    private final AdminService adminService;
    private final ReportService reportService;

    // ✅ for user ↔ admin contact
    private final MessageService messageService;

    // -----------------------
    // helper: ensure admin
    // -----------------------
    private boolean isAdmin(UserEntity u) {
        if (u == null || u.getRole() == null || u.getRole().getName() == null) return false;
        return "admin".equalsIgnoreCase(u.getRole().getName().trim());
    }

    private UserEntity requireAdmin(HttpSession session) {
        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null || loginUser.getId() == null) return null;

        UserEntity fresh = adminService.getUserById(loginUser.getId());
        if (fresh == null) return null;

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
    public String dashboard(HttpSession session, Model model) {

        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/login";

        List<UserEntity> users = adminService.getAllUsers();
        List<ChannelEntity> channels = adminService.getAllChannels();
        List<VideoEntity> videos = adminService.getAllVideos();
        List<CategoryEntity> categories = adminService.getAllCategories();

        model.addAttribute("users", users);
        model.addAttribute("channels", channels);
        model.addAttribute("videos", videos);
        model.addAttribute("categories", categories);

        int days = 28;
        LocalDate today = LocalDate.now();
        LocalDate from = today.minusDays(days - 1);

        Map<LocalDate, Long> userMap = adminService.usersCountByDay(from, today);
        Map<LocalDate, Long> chanMap = adminService.channelsCountByDay(from, today);
        Map<LocalDate, Long> vidMap  = adminService.videosCountByDay(from, today);

        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("MMM d");

        List<String> labels = new ArrayList<>();
        List<Long> userCounts = new ArrayList<>();
        List<Long> channelCounts = new ArrayList<>();
        List<Long> videoCounts = new ArrayList<>();

        for (int i = days - 1; i >= 0; i--) {
            LocalDate d = today.minusDays(i);
            labels.add("\"" + d.format(fmt) + "\"");
            userCounts.add(userMap.getOrDefault(d, 0L));
            channelCounts.add(chanMap.getOrDefault(d, 0L));
            videoCounts.add(vidMap.getOrDefault(d, 0L));
        }

        model.addAttribute("chartLabels28", String.join(", ", labels));
        model.addAttribute("userCounts28", joinLongs(userCounts));
        model.addAttribute("channelCounts28", joinLongs(channelCounts));
        model.addAttribute("videoCounts28", joinLongs(videoCounts));

        Object msg = session.getAttribute("msg");
        if (msg != null) {
            model.addAttribute("msg", msg.toString());
            session.removeAttribute("msg");
        }

        return "admin-dashboard";
    }

    private String joinLongs(List<Long> list) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) sb.append(", ");
            sb.append(list.get(i));
        }
        return sb.toString();
    }

    @GetMapping("/users")
    public String users(HttpSession session, Model model) {
        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/login";

        model.addAttribute("users", adminService.getAllUsers());

        Object msg = session.getAttribute("msg");
        if (msg != null) {
            model.addAttribute("msg", msg.toString());
            session.removeAttribute("msg");
        }
        return "admin-user-list";
    }

    @PostMapping("/users/toggleBan")
    public String toggleUserBan(HttpSession session,
                                @RequestParam("userId") Integer userId,
                                @RequestParam("ban") boolean ban) {

        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/login";

        adminService.toggleUserBan(userId, ban);
        session.setAttribute("msg", ban ? "User has been banned." : "User has been unbanned.");
        return "redirect:/admin/users";
    }

    @GetMapping("/channels")
    public String channels(HttpSession session, Model model) {
        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/login";

        model.addAttribute("channels", adminService.getAllChannels());

        Object msg = session.getAttribute("msg");
        if (msg != null) {
            model.addAttribute("msg", msg.toString());
            session.removeAttribute("msg");
        }
        return "admin-channel-list";
    }

    @PostMapping("/channels/toggleBan")
    public String toggleChannelBan(HttpSession session,
                                   @RequestParam("channelId") Integer channelId,
                                   @RequestParam("ban") boolean ban) {

        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/login";

        adminService.toggleChannelBan(channelId, ban);
        session.setAttribute("msg", ban ? "Channel has been banned." : "Channel has been unbanned.");
        return "redirect:/admin/channels";
    }

    @GetMapping("/videos")
    public String videos(HttpSession session, Model model) {
        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/login";

        model.addAttribute("videos", adminService.getAllVideos());

        Object msg = session.getAttribute("msg");
        if (msg != null) {
            model.addAttribute("msg", msg.toString());
            session.removeAttribute("msg");
        }
        return "admin-video-list";
    }

    // ✅ UPDATED: ban/unban + send message to owner
    @PostMapping("/videos/ban-video")
    @ResponseBody
    public Map<String, Object> banVideoFromVideosPage(HttpSession session,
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

        // send message to owner
        VideoEntity video = adminService.getVideoById(videoId);
        if (video != null && video.getChannel() != null && video.getChannel().getUser() != null) {
            UserEntity owner = video.getChannel().getUser();

            String cleanReason = (reason == null || reason.trim().isEmpty())
                    ? "(No reason provided)"
                    : reason.trim();

            String subject = ban ? "Your video was banned by Admin" : "Your video was unbanned by Admin";

            String body =
                "Video title: " + safe(video.getTitle()) + "\n\n" +
                "Action: " + (ban ? "BANNED" : "UNBANNED") + "\n\n" +
                "Reason:\n" + cleanReason + "\n\n" +
                "You can reply to this message to contact Admin.";

            messageService.send(admin.getId(), owner.getId(), video.getId(), subject, body);
        }

        m.put("ok", true);
        return m;
    }

    private String safe(String s) { return s == null ? "" : s; }

    @GetMapping("/categories")
    public String categories(HttpSession session, Model model) {
        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/login";

        model.addAttribute("categories", adminService.getAllCategories());

        Object msg = session.getAttribute("msg");
        if (msg != null) {
            model.addAttribute("msg", msg.toString());
            session.removeAttribute("msg");
        }
        return "admin-categories";
    }

    @PostMapping("/categories/create")
    public String createCategory(HttpSession session,
                                 @RequestParam("name") String name) {

        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/login";

        adminService.createCategory(name.trim());
        session.setAttribute("msg", "Category created successfully.");
        return "redirect:/admin/categories";
    }

    @PostMapping("/categories/update")
    public String updateCategory(HttpSession session,
                                 @RequestParam("id") Integer id,
                                 @RequestParam("name") String name) {

        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/login";

        adminService.updateCategory(id, name.trim());
        session.setAttribute("msg", "Category updated successfully.");
        return "redirect:/admin/categories";
    }

    @PostMapping("/categories/delete")
    public String deleteCategory(HttpSession session,
                                 @RequestParam("id") Integer id) {

        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/login";

        adminService.deleteCategory(id);
        session.setAttribute("msg", "Category deleted successfully.");
        return "redirect:/admin/categories";
    }

    @GetMapping("/profile")
    public String profile(HttpSession session, Model model) {
        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/login";

        model.addAttribute("adminUser", admin);

        Object msg = session.getAttribute("msg");
        if (msg != null) {
            model.addAttribute("msg", msg.toString());
            session.removeAttribute("msg");
        }
        return "admin-profile";
    }

    @PostMapping("/profile")
    public String updateProfile(HttpSession session,
                                @RequestParam("firstName") String firstName,
                                @RequestParam("lastName") String lastName,
                                @RequestParam("username") String username,
                                @RequestParam("email") String email,
                                @RequestParam(value = "password", required = false) String password,
                                @RequestParam(value = "confirmPassword", required = false) String confirm,
                                @RequestParam(value = "profileFile", required = false) MultipartFile profileFile) {

        UserEntity admin = requireAdmin(session);
        if (admin == null) return "redirect:/login";

        firstName = firstName == null ? "" : firstName.trim();
        lastName  = lastName == null ? "" : lastName.trim();
        username  = username == null ? "" : username.trim();
        email     = email == null ? "" : email.trim();

        if (firstName.isEmpty() || lastName.isEmpty() || username.isEmpty() || email.isEmpty()) {
            session.setAttribute("msg", "First name, last name, username and email are required.");
            return "redirect:/admin/profile";
        }

        if (!email.contains("@")) {
            session.setAttribute("msg", "Invalid email format.");
            return "redirect:/admin/profile";
        }

        String fullUsername = username.startsWith("@") ? username : ("@" + username);

        String finalPassword = admin.getPassword();
        if (password != null && !password.trim().isEmpty()) {
            password = password.trim();
            confirm = confirm == null ? "" : confirm.trim();

            if (!password.equals(confirm)) {
                session.setAttribute("msg", "Password and confirmation do not match.");
                return "redirect:/admin/profile";
            }
            if (password.length() < 8) {
                session.setAttribute("msg", "Password must be at least 8 characters.");
                return "redirect:/admin/profile";
            }
            finalPassword = password;
        }

        String profilePath = admin.getProfilePath();
        try {
            if (profileFile != null && !profileFile.isEmpty()) {
                if (profileFile.getSize() > 5 * 1024 * 1024) {
                    session.setAttribute("msg", "Profile image must be <= 5MB");
                    return "redirect:/admin/profile";
                }
                String ct = profileFile.getContentType();
                if (ct != null && !ct.startsWith("image/")) {
                    session.setAttribute("msg", "Please upload an image file");
                    return "redirect:/admin/profile";
                }
                profilePath = StorageUtil.save(profileFile, "profiles");
            }
        } catch (Exception e) {
            session.setAttribute("msg", "Upload failed: " + e.getMessage());
            return "redirect:/admin/profile";
        }

        UserEntity updated = adminService.getUserById(admin.getId());
        updated.setFirstName(firstName);
        updated.setLastName(lastName);
        updated.setUsername(fullUsername);
        updated.setEmail(email);
        updated.setPassword(finalPassword);
        updated.setProfilePath(profilePath);

        adminService.updateAdminProfile(updated);

        session.setAttribute("loginUser", updated);
        session.setAttribute("msg", "Profile updated successfully.");
        return "redirect:/admin";
    }
}
