package com.spring.controller;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;
import com.spring.service.CategoryService;
import com.spring.service.ChannelService;
import com.spring.service.VideoReactionService;
import com.spring.service.VideoService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
public class HomeController {

    private final VideoService videoService;
    private final CategoryService categoryService;
    private final VideoReactionService videoReactionService;
    private final ChannelService channelService;

    @GetMapping({"/home"})
    public String home(Model model, HttpSession session) {

       
        List<VideoEntity> publicVideos = videoService.findAllPublic();
       
        Integer currentChannelId = (Integer) session.getAttribute("currentChannelId");
        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");

        List<VideoEntity> myChannelVideos = null;

        if (loginUser != null && loginUser.getId() != null && currentChannelId != null) {

            // load channel to check owner + active status
            var ch = channelService.findById(currentChannelId);

            boolean isOwner =
                    (ch != null
                    && ch.getUser() != null
                    && ch.getUser().getId() != null
                    && ch.getUser().getId().equals(loginUser.getId()));

            boolean channelActive =
                    (ch != null
                    && !Boolean.TRUE.equals(ch.getIsBan())
                    && !Boolean.TRUE.equals(ch.getIsDeactivate()));

            if (isOwner && channelActive) {
                
                myChannelVideos = videoService.findMyVideosByChannel(currentChannelId);
            }
        }

        
        Map<Integer, VideoEntity> merged = new LinkedHashMap<>();

        if (myChannelVideos != null) {
            for (VideoEntity v : myChannelVideos) {
                if (v != null && v.getId() != null) merged.put(v.getId(), v);
            }
        }

        if (publicVideos != null) {
            for (VideoEntity v : publicVideos) {
                if (v != null && v.getId() != null) merged.putIfAbsent(v.getId(), v);
            }
        }

        List<VideoEntity> videos = new ArrayList<>(merged.values());
        model.addAttribute("videos", videos);

        // 2️⃣ Load categories
        model.addAttribute("categories", categoryService.findAll());

        // 3️⃣ ✅ Build LIKE count map (KEY = Integer videoId)
        Map<Integer, Long> likeCountMap = new HashMap<>();
        for (VideoEntity v : videos) {
            if (v != null && v.getId() != null) {
                long likes = videoReactionService.countLikes(v.getId());
                likeCountMap.put(v.getId(), likes);
            }
        }

        // 4️⃣ Send map to JSP
        model.addAttribute("likeCountMap", likeCountMap);

        return "home";
    }
}
