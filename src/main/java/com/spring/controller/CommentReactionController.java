package com.spring.controller;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

import com.spring.entity.UserEntity;
import com.spring.service.CommentReactionService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/comment")
public class CommentReactionController {

    private final CommentReactionService reactionService;

    private UserEntity loginUser(HttpSession session) {
        UserEntity u = (UserEntity) session.getAttribute("loginUser");
        if (u == null) u = (UserEntity) session.getAttribute("loginuser");
        return u;
    }

    private Integer currentChannelId(HttpSession session) {
        return (Integer) session.getAttribute("currentChannelId");
    }

    // ✅ Avoid double context path redirect (/app/app/...)
    private String safeRedirect(HttpServletRequest request, String returnUrl, Integer videoId) {

        if (returnUrl == null || returnUrl.isBlank()) {
            returnUrl = "/video/watch?id=" + videoId;
        }

        String ctx = request.getContextPath();
        if (ctx != null && !ctx.isEmpty() && returnUrl.startsWith(ctx)) {
            returnUrl = returnUrl.substring(ctx.length());
        }

        if (!returnUrl.startsWith("/")) {
            returnUrl = "/" + returnUrl;
        }

        return "redirect:" + returnUrl;
    }

    /**
     * POST /comment/reaction
     * params: commentId, videoId, action(like|dislike|remove), returnUrl(optional)
     */
    @PostMapping("/reaction")
    public String react(
            HttpServletRequest request,
            HttpSession session,
            @RequestParam("commentId") Integer commentId,
            @RequestParam("videoId") Integer videoId,
            @RequestParam(value = "action", required = false) String action,
            @RequestParam(value = "returnUrl", required = false) String returnUrl
    ) {
        UserEntity user = loginUser(session);
        if (user == null) return "redirect:/login";

        Integer cid = currentChannelId(session);
        if (cid == null) return "redirect:/channel/my?selectChannelFirst=true";

        reactionService.react(commentId, cid, action);

        return safeRedirect(request, returnUrl, videoId);
    }
}
