package com.spring.controller;

import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.spring.entity.UserEntity;
import com.spring.service.ChannelSwitchService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
public class SwitchChannelController {

    private final ChannelSwitchService channelSwitchService;

    @PostMapping("/switch-channel")
    public String switchChannel(@RequestParam("channelId") Integer channelId, HttpSession session) {

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null || loginUser.getId() == null) return "redirect:/login";

        // ✅ DB check inside transactional service
        if (!channelSwitchService.isOwnedChannel(loginUser, channelId)) {
            return "redirect:/home";
        }

        session.setAttribute("currentChannelId", channelId);
        return "redirect:/home";
    }
}
