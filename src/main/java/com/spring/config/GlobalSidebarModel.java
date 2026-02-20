package com.spring.config;

import com.spring.dto.ChannelMini;
import com.spring.entity.UserEntity;
import com.spring.service.SubscriptionService;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.util.Collections;
import java.util.List;

@ControllerAdvice
public class GlobalSidebarModel {

    private final SubscriptionService subscriptionService;

    public GlobalSidebarModel(SubscriptionService subscriptionService) {
        this.subscriptionService = subscriptionService;
    }

    // ✅ Decide which pages should NOT get sidebar model
    private boolean skipSidebar(HttpServletRequest req) {
        String uri = req.getRequestURI();              // /OJT20_hibernate_Youtube/login
        String ctx = req.getContextPath();             // /OJT20_hibernate_Youtube
        String path = (ctx != null && !ctx.isEmpty()) ? uri.substring(ctx.length()) : uri; // /login

        // pages without sidebar
        return path.equals("/login")
                || path.equals("/register")
                || path.equals("/logout")
                || path.startsWith("/admin")
                || path.startsWith("/auth");
    }

    // ✅ first 7 items for sidebar initial render
    @ModelAttribute("subscriptionsSidebar")
    public List<ChannelMini> subscriptionsSidebar(HttpSession session, HttpServletRequest req) {
        if (skipSidebar(req)) return Collections.emptyList();

        UserEntity u = (UserEntity) session.getAttribute("loginUser");
        if (u == null || u.getId() == null) return Collections.emptyList();

        List<ChannelMini> all = subscriptionService.listSubscribedChannels(u.getId());
        return all.size() <= 7 ? all : all.subList(0, 7);
    }

    // ✅ show "Show more" button if > 7
    @ModelAttribute("subscriptionsHasMore")
    public boolean subscriptionsHasMore(HttpSession session, HttpServletRequest req) {
        if (skipSidebar(req)) return false;

        UserEntity u = (UserEntity) session.getAttribute("loginUser");
        if (u == null || u.getId() == null) return false;

        return subscriptionService.listSubscribedChannels(u.getId()).size() > 7;
    }
}
