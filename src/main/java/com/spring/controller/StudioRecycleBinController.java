package com.spring.controller;

import java.time.LocalDateTime;
import java.util.List;

import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import com.spring.entity.ChannelEntity;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;
import com.spring.service.ChannelService;
import com.spring.service.VideoService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
public class StudioRecycleBinController {

    private final VideoService videoService;
    private final ChannelService channelService;

    private UserEntity loginUser(HttpSession session) {
        return (UserEntity) session.getAttribute("loginUser");
    }

    private Integer currentChannelId(HttpSession session) {
        return (Integer) session.getAttribute("currentChannelId");
    }

    // =========================
    // ✅ SOFT DELETE (from Content page)
    // URL: /video-delete?id=123
    // =========================
    @GetMapping("/video-delete")
    public String softDelete(@RequestParam("id") Integer videoId,
                             HttpSession session) {

        UserEntity me = loginUser(session);
        if (me == null) return "redirect:/login";

        Integer cid = currentChannelId(session);
        if (cid == null) return "redirect:/channel/my?selectChannelFirst=true";

        videoService.softDeleteVideo(me, cid, videoId);

        // go back to content page
        return "redirect:/channel/content?channelId=" + cid;
    }

    // =========================
    // ✅ RECENTLY DELETED LIST
    // URL: /channel/recently-deleted?channelId=2
    // =========================
    @GetMapping("/channel/recently-deleted")
    public String recentlyDeleted(@RequestParam("channelId") Integer channelId,
                                  HttpSession session,
                                  Model model) {

        UserEntity me = loginUser(session);
        if (me == null) return "redirect:/login";

        Integer cid = currentChannelId(session);
        if (cid == null || !cid.equals(channelId)) {
            return "redirect:/channel/my?selectChannelFirst=true";
        }

        ChannelEntity channel = channelService.findById(channelId);
        if (channel == null) return "redirect:/channel/my";

        // owner-only
        if (channel.getUser() == null || channel.getUser().getId() == null
                || !channel.getUser().getId().equals(me.getId())) {
            return "redirect:/access-denied";
        }

        List<VideoEntity> deletedVideos = videoService.getRecentlyDeleted(me, cid);

        model.addAttribute("channel", channel);
        model.addAttribute("deletedVideos", deletedVideos);
        model.addAttribute("now", LocalDateTime.now());

        // JSP: /WEB-INF/views/recently-delete-video.jsp
        return "recently-deleted-video";
    }

    // =========================
    // ✅ RESTORE
    // URL: /video-restore?id=123
    // =========================
    @GetMapping("/video-restore")
    public String restore(@RequestParam("id") Integer videoId,
                          HttpSession session) {

        UserEntity me = loginUser(session);
        if (me == null) return "redirect:/login";

        Integer cid = currentChannelId(session);
        if (cid == null) return "redirect:/channel/my?selectChannelFirst=true";

        videoService.restoreVideo(me, cid, videoId);

        return "redirect:/channel/recently-deleted?channelId=" + cid;
    }
}
