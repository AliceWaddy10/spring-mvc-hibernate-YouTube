package com.spring.controller;

import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import com.spring.dto.ChannelMini;
import com.spring.dto.SubscriptionChannelDto;
import com.spring.entity.ChannelEntity;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;
import com.spring.service.ChannelService;
import com.spring.service.SubscriptionService;
import com.spring.service.VideoService;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

@Controller
@RequestMapping("/subscription")
public class SubscriptionController {

    @Autowired
    private SubscriptionService subscriptionService;

    @Autowired
    private ChannelService channelService;

    @Autowired
    private VideoService videoService;

    // ✅ SUBSCRIPTION FEED PAGE
    // /subscription?page=1
    @GetMapping("")
    public String subscriptionFeed(Model model,
                                   HttpSession session,
                                   @RequestParam(value = "page", required = false, defaultValue = "1") int page) {

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null || loginUser.getId() == null) return "redirect:/login";

        int size = 24;
        long total = videoService.countSubscriptionFeed(loginUser.getId());
        int totalPages = (int) Math.ceil(total / (double) size);

        if (page < 1) page = 1;
        if (totalPages > 0 && page > totalPages) page = totalPages;

        List<VideoEntity> videos = videoService.findSubscriptionFeed(loginUser.getId(), page, size);

        // ✅ timeAgo per video
        Map<Integer, String> timeAgoMap = new HashMap<>();
        for (VideoEntity v : videos) {
            timeAgoMap.put(v.getId(), com.spring.util.TimeAgoUtil.timeAgo(v.getCreatedAt()));
        }

        model.addAttribute("videos", videos);
        model.addAttribute("timeAgoMap", timeAgoMap);

        model.addAttribute("page", page);
        model.addAttribute("totalPages", totalPages);
        model.addAttribute("total", total);

        return "subscription-feed";
    }

    // ✅ All subscriptions list page (with sorting)
    // /subscription/channels?sort=relevant|az|activity
    @GetMapping("/channels")
    public String subscriptionsChannels(Model model,
                                        HttpSession session,
                                        @RequestParam(value = "sort", required = false, defaultValue = "relevant") String sort) {

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null || loginUser.getId() == null) return "redirect:/login";

        String normalizedSort = normalizeSort(sort);

        List<SubscriptionChannelDto> list =
                subscriptionService.listSubscribedChannelsFull(loginUser.getId(), normalizedSort);

        model.addAttribute("subs", list);
        model.addAttribute("subscribedChannels", list);

        model.addAttribute("sort", normalizedSort);
        model.addAttribute("subsCount", list == null ? 0 : list.size());

        return "subscription-list";
    }

    // ✅ toggle (redirect version for normal form)
    @PostMapping("/toggle")
    public String toggle(@RequestParam("channelId") int channelId,
                         @RequestParam(value = "redirect", required = false) String redirect,
                         HttpSession session,
                         HttpServletRequest req) {

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null || loginUser.getId() == null) return "redirect:/login";

        ChannelEntity channel = channelService.findById(channelId);
        if (channel == null) return "redirect:" + safeRedirect(redirect, req);

        // block owner subscribing own channel
        if (channel.getUser() != null && channel.getUser().getId() != null
                && channel.getUser().getId().equals(loginUser.getId())) {
            return "redirect:" + safeRedirect(redirect, req);
        }

        Integer actorChannelId = (Integer) session.getAttribute("currentChannelId");
        subscriptionService.toggle(loginUser.getId(), channelId, actorChannelId);

        return "redirect:" + safeRedirect(redirect, req);
    }

    // ✅ AJAX toggle (JSON)
    @PostMapping(value = "/toggle-json", produces = MediaType.APPLICATION_JSON_VALUE)
    @ResponseBody
    public ResponseEntity<Map<String, Object>> toggleJson(@RequestParam("channelId") int channelId,
                                                         HttpSession session) {

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        Map<String, Object> res = new HashMap<>();

        if (loginUser == null || loginUser.getId() == null) {
            res.put("status", "login");
            res.put("subscribed", false);
            return ResponseEntity.ok(res);
        }

        ChannelEntity channel = channelService.findById(channelId);
        if (channel == null) {
            res.put("status", "not_found");
            res.put("subscribed", false);
            return ResponseEntity.ok(res);
        }

        // block owner
        if (channel.getUser() != null && channel.getUser().getId() != null
                && channel.getUser().getId().equals(loginUser.getId())) {
            res.put("status", "owner");
            res.put("subscribed", true);
            return ResponseEntity.ok(res);
        }

        Integer actorChannelId = (Integer) session.getAttribute("currentChannelId");
        subscriptionService.toggle(loginUser.getId(), channelId, actorChannelId);

        boolean after = subscriptionService.isSubscribed(loginUser.getId(), channelId);
        res.put("status", "ok");
        res.put("subscribed", after);

        return ResponseEntity.ok(res);
    }

    // ✅ used by sidebar "Show more" / refresh
    @GetMapping(value = "/sidebar", produces = MediaType.APPLICATION_JSON_VALUE)
    @ResponseBody
    public ResponseEntity<List<ChannelMini>> sidebarAll(HttpSession session) {

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null || loginUser.getId() == null) return ResponseEntity.ok(Collections.emptyList());

        List<ChannelMini> list = subscriptionService.listSubscribedChannels(loginUser.getId());
        return ResponseEntity.ok(list);
    }

    // ✅ Notification level update (ALL / PERSONALIZED / NONE)
    @PostMapping("/notification")
    public String updateNotificationLevel(@RequestParam Integer channelId,
                                          @RequestParam String level,
                                          HttpSession session,
                                          HttpServletRequest request) {

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null || loginUser.getId() == null) {
            return "redirect:/login";
        }

        subscriptionService.updateNotificationLevel(loginUser.getId(), channelId, level);

        String ref = request.getHeader("Referer");
        return "redirect:" + (ref != null ? ref : (request.getContextPath() + "/subscription/channels"));
    }

    // ✅ ✅ ✅ NEW: unsubscribe endpoint (fix 404)
    @PostMapping("/unsubscribe")
    public String unsubscribe(@RequestParam("channelId") int channelId,
                              @RequestParam(value = "redirect", required = false) String redirect,
                              HttpSession session,
                              HttpServletRequest req) {

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null || loginUser.getId() == null) return "redirect:/login";

        // (optional) validate channel exists
        ChannelEntity channel = channelService.findById(channelId);
        if (channel == null) return "redirect:" + safeRedirect(redirect, req);

        // ✅ use your existing service method
        subscriptionService.unsubscribe(loginUser.getId(), channelId);

        return "redirect:" + safeRedirect(redirect, req);
    }

    // ✅ Normalize dropdown values to repository accepted values
    private String normalizeSort(String sort) {
        if (sort == null) return "relevant";

        String s = sort.trim().toLowerCase();

        if (s.equals("relevant") || s.contains("relevant") || s.contains("most")) return "relevant";
        if (s.equals("az") || s.contains("a-z") || s.contains("a z")) return "az";
        if (s.equals("activity") || s.contains("activity") || s.contains("new")) return "activity";

        return "relevant";
    }

    private String safeRedirect(String redirect, HttpServletRequest req) {
        if (redirect != null && !redirect.trim().isEmpty()) return redirect;

        String ref = req.getHeader("Referer");
        if (ref != null && !ref.trim().isEmpty()) return ref;

        return req.getContextPath() + "/home";
    }
}
