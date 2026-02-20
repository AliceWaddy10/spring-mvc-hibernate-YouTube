package com.spring.controller;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;
import com.spring.service.SavedVideoService;

@Controller
public class SavedVideoController {

    @Autowired
    private SavedVideoService savedVideoService;

    // POST /saved/toggle?videoId=123
    @PostMapping(value = "/saved/toggle", produces = MediaType.APPLICATION_JSON_VALUE)
    @ResponseBody
    public ResponseEntity<Map<String, Object>> toggleSaved(HttpSession session,
                                                          @RequestParam("videoId") Integer videoId) {

        Map<String, Object> res = new HashMap<>();

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null) {
            res.put("status", "unauthorized");
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(res);
        }

        boolean saved = savedVideoService.toggleSaved(loginUser, videoId);

        res.put("status", "ok");
        res.put("saved", saved);
        return ResponseEntity.ok(res);
    }

    // GET /saved-videos
    @GetMapping("/saved-videos")
    public String savedVideosPage(HttpSession session, Model model) {

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null) return "redirect:/login";

        List<VideoEntity> videos = savedVideoService.findSavedVideosByUser(loginUser.getId());
        model.addAttribute("videos", videos);

        model.addAttribute("activeSection", "saved-videos");
        return "saved-video"; // saved-video.jsp
    }
}
