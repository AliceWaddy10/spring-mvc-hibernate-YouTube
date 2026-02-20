package com.spring.controller;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

import javax.servlet.http.HttpSession;

import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import com.spring.entity.ChannelEntity;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;
import com.spring.service.ChannelService;
import com.spring.service.SubscriptionService;
import com.spring.service.VideoService;
import com.spring.util.StorageUtil;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/channel")
public class ChannelController {

    private final ChannelService channelService;
    private final VideoService videoService;
    private final SubscriptionService subscriptionService;

    private UserEntity loginUser(HttpSession session) {
        return (UserEntity) session.getAttribute("loginUser");
    }

    // =========================================================
    // ✅ PUBLIC CHANNEL VIEW (Fix: accept id OR channelId OR session)
    // =========================================================
    @GetMapping("")
    public String channelView(
            @RequestParam(value = "id", required = false) Integer id,
            @RequestParam(value = "channelId", required = false) Integer channelId,
            HttpSession session,
            Model model) {

        Integer cid = (id != null) ? id : channelId;

        // fallback to currentChannelId (only if user logged in)
        if (cid == null) {
            UserEntity me = loginUser(session);
            if (me != null) cid = (Integer) session.getAttribute("currentChannelId");
        }

        if (cid == null) return "redirect:/home";

        ChannelEntity channel = channelService.findById(cid);
        if (channel == null) return "redirect:/home";

        UserEntity me = loginUser(session);

        boolean isOwner = false;
        boolean isSubscribed = false;

        Integer channelOwnerId = (channel.getUser() != null) ? channel.getUser().getId() : null;
        Integer myId = (me != null) ? me.getId() : null;

        if (myId != null && channelOwnerId != null) {
            isOwner = myId.equals(channelOwnerId);
        }

        if (myId != null && !isOwner) {
            isSubscribed = subscriptionService.isSubscribed(myId, cid);
        }

        List<VideoEntity> videos;
        if (isOwner) {
            videos = videoService.findByChannel(cid);          // owner sees all
        } else {
            videos = videoService.findPublicByChannel(cid);    // visitors see public only
        }

        model.addAttribute("channel", channel);
        model.addAttribute("videos", videos);
        model.addAttribute("isOwner", isOwner);
        model.addAttribute("isChannelOwner", isOwner);
        model.addAttribute("isSubscribed", isSubscribed);

        return "channel-view";
    }

    // =========================
    // ✅ CHANNEL PROFILE IMAGE
    // =========================
    @GetMapping("/profile")
    public ResponseEntity<Resource> channelProfile(@RequestParam("id") Integer id) throws Exception {
        String profilePath = channelService.getProfilePath(id);
        if (profilePath == null || profilePath.isBlank()) return ResponseEntity.notFound().build();

        Path file = StorageUtil.resolve(profilePath);
        if (file == null || !Files.exists(file)) return ResponseEntity.notFound().build();

        Resource resource = new UrlResource(file.toUri());
        if (!resource.exists() || !resource.isReadable()) return ResponseEntity.notFound().build();

        String ct = Files.probeContentType(file);
        MediaType type = MediaType.APPLICATION_OCTET_STREAM;
        if (ct != null) {
            try { type = MediaType.parseMediaType(ct); } catch (Exception ignored) {}
        }

        return ResponseEntity.ok()
                .contentType(type)
                .header(HttpHeaders.CACHE_CONTROL, CacheControl.noCache().getHeaderValue())
                .body(resource);
    }

    // =========================
    // ✅ MY CHANNELS  (FIXED)
    // =========================
    @GetMapping("/my")
    public String myChannels(HttpSession session, Model model) {
        UserEntity u = loginUser(session);
        if (u == null) return "redirect:/login";

        List<ChannelEntity> list = channelService.myChannels(u);

        // ✅ IMPORTANT: your JSP + header.jsp use requestScope.myChannels
        model.addAttribute("myChannels", list);

        // ✅ keep this also (safe) for any old JSP still using ${channels}
        model.addAttribute("channels", list);

        return "channel-my";
    }

    @GetMapping("/new")
    public String newChannelPage(HttpSession session, Model model) {
        if (loginUser(session) == null) return "redirect:/login";
        model.addAttribute("channel", new ChannelEntity());
        return "channel-form";
    }

    @PostMapping("/new")
    public String createChannel(HttpSession session,
                                @RequestParam("name") String name,
                                @RequestParam(value = "description", required = false) String description,
                                @RequestParam(value = "profileFile", required = false) MultipartFile profileFile,
                                Model model) {

        try {
            UserEntity me = loginUser(session);
            if (me == null) return "redirect:/login";

            String n = (name == null) ? "" : name.trim();
            if (n.isEmpty()) throw new RuntimeException("Channel name is required.");

            String profilePath = null;
            if (profileFile != null && !profileFile.isEmpty()) {
                String ct = profileFile.getContentType();
                if (ct != null && !ct.startsWith("image/")) throw new RuntimeException("Please upload an image file.");
                if (profileFile.getSize() > 2 * 1024 * 1024) throw new RuntimeException("Profile image must be <= 2MB.");
                profilePath = StorageUtil.save(profileFile, "profiles");
            }

            Integer newId = channelService.createChannel(me, n, description, profilePath);
            session.setAttribute("currentChannelId", newId);

            return "redirect:/channel?id=" + newId;

        } catch (Exception e) {
            model.addAttribute("error", e.getMessage());
            model.addAttribute("channel", new ChannelEntity());
            return "channel-form";
        }
    }

    // =========================
    // ✅ EDIT CHANNEL
    // =========================
    @GetMapping("/edit")
    public String editPage(@RequestParam("id") Integer id, HttpSession session, Model model) {

        UserEntity me = loginUser(session);
        if (me == null) return "redirect:/login";

        ChannelEntity channel = channelService.findById(id);
        if (channel == null) return "redirect:/channel/my";

        if (channel.getUser() == null || channel.getUser().getId() == null
                || !channel.getUser().getId().equals(me.getId())) {
            return "redirect:/access-denied";
        }

        model.addAttribute("channel", channel);
        return "channel-edit";
    }

    @PostMapping("/edit")
    public String editSubmit(@RequestParam("id") Integer id,
                             @RequestParam("name") String name,
                             @RequestParam(value = "description", required = false) String description,
                             @RequestParam(value = "profileFile", required = false) MultipartFile profileFile,
                             @RequestParam(value = "existingProfilePath", required = false) String existingProfilePath,
                             HttpSession session,
                             Model model) {

        try {
            UserEntity me = loginUser(session);
            if (me == null) return "redirect:/login";

            ChannelEntity channel = channelService.findById(id);
            if (channel == null) return "redirect:/channel/my";

            if (channel.getUser() == null || channel.getUser().getId() == null
                    || !channel.getUser().getId().equals(me.getId())) {
                return "redirect:/access-denied";
            }

            String n = (name == null) ? "" : name.trim();
            if (n.isEmpty()) throw new RuntimeException("Channel name is required.");

            String profilePath = (existingProfilePath != null && !existingProfilePath.isBlank())
                    ? existingProfilePath.trim()
                    : null;

            if (profileFile != null && !profileFile.isEmpty()) {
                String ct = profileFile.getContentType();
                if (ct != null && !ct.startsWith("image/")) throw new RuntimeException("Please upload an image file.");
                if (profileFile.getSize() > 2 * 1024 * 1024) throw new RuntimeException("Profile image must be <= 2MB.");
                profilePath = StorageUtil.save(profileFile, "profiles");
            }

            channelService.updateChannel(me, id, n, description, profilePath);
            return "redirect:/channel?id=" + id;

        } catch (Exception e) {
            ChannelEntity ch = channelService.findById(id);
            model.addAttribute("channel", ch);
            model.addAttribute("error", e.getMessage());
            return "channel-edit";
        }
    }

    // =========================
    // ✅ DELETE CHANNEL
    // =========================
    @PostMapping("/delete")
    public String delete(@RequestParam("id") Integer id, HttpSession session) {

        UserEntity me = loginUser(session);
        if (me == null) return "redirect:/login";

        channelService.deleteChannel(me, id);

        Integer currentId = (Integer) session.getAttribute("currentChannelId");
        if (currentId != null && currentId.equals(id)) {
            session.removeAttribute("currentChannelId");
        }

        return "redirect:/channel/my";
    }

    // =========================================================
    // ✅ DASHBOARD (Studio)
    // =========================================================
    @GetMapping("/dashboard")
    public String dashboard(
            @RequestParam(value = "channelId", required = false) Integer channelId,
            @RequestParam(value = "id", required = false) Integer id,
            @RequestParam(value = "channelIdd", required = false) Integer channelIdd,
            HttpSession session,
            Model model) {

        UserEntity me = loginUser(session);
        if (me == null) return "redirect:/login";

        Integer cid = (channelId != null) ? channelId : (id != null ? id : channelIdd);

        if (cid == null) cid = (Integer) session.getAttribute("currentChannelId");
        if (cid == null) return "redirect:/channel/my?selectChannelFirst=true";

        ChannelEntity channel = channelService.findById(cid);
        if (channel == null) return "redirect:/home";

        boolean isOwner = channel.getUser() != null
                && channel.getUser().getId() != null
                && me.getId() != null
                && me.getId().equals(channel.getUser().getId());

        if (!isOwner) return "redirect:/channel?id=" + cid;

        boolean channelBanned = Boolean.TRUE.equals(channel.getIsBan());
        boolean channelDeactivated = Boolean.TRUE.equals(channel.getIsDeactivate());
     
        if (channelBanned || channelDeactivated) {
            // send user back to their channels page (no dashboard)
            return "redirect:/channel/my?blockedStudio=true&channelId=" + cid;
        }

        List<VideoEntity> myVideos = videoService.findMyVideosByChannel(cid);

        int videoCount = 0;
        int publicVideos = 0;
        int privateVideos = 0;
        long totalViews = 0;

        if (myVideos != null) {
            videoCount = myVideos.size();
            for (VideoEntity v : myVideos) {
                if (v == null) continue;
                if (Boolean.TRUE.equals(v.getStatus())) publicVideos++;
                else privateVideos++;
                if (v.getView() != null) totalViews += v.getView();
            }
        }

        int subscriberCount = 0;

        model.addAttribute("channel", channel);
        model.addAttribute("channelBanned", channelBanned);
        model.addAttribute("channelDeactivated", channelDeactivated);

        model.addAttribute("subscriberCount", subscriberCount);
        model.addAttribute("videoCount", videoCount);
        model.addAttribute("publicVideos", publicVideos);
        model.addAttribute("privateVideos", privateVideos);
        model.addAttribute("totalViews", totalViews);

        model.addAttribute("chartSubscribers", subscriberCount);
        model.addAttribute("chartVideos", videoCount);
        model.addAttribute("chartViews", totalViews);

        return "channel-dashboard";
    }

    // =========================
    // ✅ SUBSCRIPTION CHANNELS LIST
    // =========================
    @GetMapping("/channels")
    public String subscriptionsChannels(Model model,
                                        HttpSession session,
                                        @RequestParam(value = "sort", required = false, defaultValue = "relevant") String sort) {

        UserEntity loginUser = loginUser(session);
        if (loginUser == null) return "redirect:/login";

        model.addAttribute("subs", subscriptionService.listSubscribedChannelsFull(loginUser.getId(), sort));
        model.addAttribute("sort", sort);

        return "subscription-list";
    }

    // =========================
    // ✅ STUDIO CONTENT
    // =========================
    @GetMapping("/content")
    public String studioContent(HttpSession session,
                                @RequestParam("channelId") Integer channelId,
                                Model model) {

        UserEntity user = (UserEntity) session.getAttribute("loginUser");
        if (user == null) return "redirect:/login";

        ChannelEntity channel = channelService.findById(channelId);
        if (channel == null) return "redirect:/channel/my";

        // ✅ owner check
        boolean isOwner = channel.getUser() != null
                && channel.getUser().getId() != null
                && user.getId() != null
                && user.getId().equals(channel.getUser().getId());

        if (!isOwner) return "redirect:/channel?id=" + channelId;

        // ✅ block studio when banned/deactivated
        boolean channelBanned = Boolean.TRUE.equals(channel.getIsBan());
        boolean channelDeactivated = Boolean.TRUE.equals(channel.getIsDeactivate());
        if (channelBanned || channelDeactivated) {
            return "redirect:/channel/my?blockedStudio=true&channelId=" + channelId;
        }

        // ✅ only set currentChannelId AFTER passing checks
        session.setAttribute("currentChannelId", channelId);

        List<VideoEntity> videos = videoService.findByChannel(channelId);

        int bannedVideoCount = 0;
        if (videos != null) {
            for (VideoEntity v : videos) {
                if (v != null && Boolean.TRUE.equals(v.getIsBanned())) {
                    bannedVideoCount++;
                }
            }
        }

        model.addAttribute("bannedVideoCount", bannedVideoCount);
        model.addAttribute("channel", channel);
        model.addAttribute("videos", videos);

        return "channel-detail";
    }


    @PostMapping("/deactivate")
    public String deactivateChannel(@RequestParam("channelId") Integer channelId,
                                    @RequestParam(value = "deactivate", defaultValue = "true") boolean deactivate,
                                    HttpSession session) {

        UserEntity me = loginUser(session);
        if (me == null) return "redirect:/login";

        channelService.deactivateChannel(me, channelId, deactivate);

        return "redirect:/channel/my";

    }
}
