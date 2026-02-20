package com.spring.controller;

import com.spring.entity.UserEntity;
import com.spring.service.SubscriptionService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpSession;

@Controller
@RequiredArgsConstructor
@RequestMapping("/user")
public class UserSubscriptionController {

    private final SubscriptionService subscriptionService;

    private UserEntity loginUser(HttpSession session) {
        return (UserEntity) session.getAttribute("loginUser");
    }

    @GetMapping("/subscriptions")
    public String action(
            HttpSession session,
            @RequestParam("channelId") Integer channelId,
            @RequestParam("action") String action,
            @RequestParam(value = "returnUrl", required = false) String returnUrl
    ) {
        UserEntity u = loginUser(session);
        if (u == null) return "redirect:/login";
        if (channelId == null) return "redirect:/home";

        Integer actorChannelId = (Integer) session.getAttribute("currentChannelId");

        if ("add".equalsIgnoreCase(action)) {
            subscriptionService.subscribe(u.getId(), channelId, actorChannelId);
        } else if ("delete".equalsIgnoreCase(action)) {
            subscriptionService.unsubscribe(u.getId(), channelId);
        } else if ("toggle".equalsIgnoreCase(action)) {
            subscriptionService.toggle(u.getId(), channelId, actorChannelId);
        }

        return "redirect:/home";
    }
}
