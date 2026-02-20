package com.spring.controller;

import java.util.List;

import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import com.spring.dto.LikedVideoDTO;
import com.spring.entity.UserEntity;
import com.spring.service.LikedVideoService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/video")
public class LikedVideoController {

    private final LikedVideoService likedVideoService;

    private UserEntity loginUser(HttpSession session) {
        return (UserEntity) session.getAttribute("loginUser");
    }

    @GetMapping("/liked")
    public String likedPage(HttpSession session, Model model) {
        UserEntity user = loginUser(session);
        if (user == null) return "redirect:/login";

        List<LikedVideoDTO> likedVideos = likedVideoService.getLikedVideos(user.getId());
        model.addAttribute("likedVideos", likedVideos);

        return "liked-videos"; // ✅ liked-like.jsp
    }

    @PostMapping("/liked")
    public String unlike(HttpSession session,
                         @RequestParam("action") String action,
                         @RequestParam("videoId") Integer videoId) {

        UserEntity user = loginUser(session);
        if (user == null) return "redirect:/login";

        if ("unlike".equalsIgnoreCase(action) && videoId != null) {
            likedVideoService.unlike(user.getId(), videoId);
        }

        return "redirect:/video/liked";
    }
}
