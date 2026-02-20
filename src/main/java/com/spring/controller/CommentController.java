package com.spring.controller;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import lombok.RequiredArgsConstructor;

import com.spring.entity.UserEntity;
import com.spring.service.CommentService;

@Controller
@RequiredArgsConstructor
@RequestMapping("/comment")
public class CommentController {

    private final CommentService commentService;

    private UserEntity loginUser(HttpSession session) {
        // compatible with both names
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

        String ctx = request.getContextPath(); // e.g. /OJT20_hibernate_Youtube
        if (ctx != null && !ctx.isEmpty() && returnUrl.startsWith(ctx)) {
            returnUrl = returnUrl.substring(ctx.length());
        }

        if (!returnUrl.startsWith("/")) {
            returnUrl = "/" + returnUrl;
        }

        return "redirect:" + returnUrl;
    }

    @PostMapping("/add")
    public String add(
            HttpServletRequest request,
            HttpSession session,
            @RequestParam("videoId") Integer videoId,
            @RequestParam("comment") String comment,
            @RequestParam(value = "parentId", required = false) Integer parentId,
            @RequestParam(value = "returnUrl", required = false) String returnUrl
    ) {
        UserEntity user = loginUser(session);
        if (user == null) return "redirect:/login";

        Integer cid = currentChannelId(session);
        if (cid == null) return "redirect:/channel/my?selectChannelFirst=true";

        commentService.addComment(videoId, cid, comment, parentId);
        return safeRedirect(request, returnUrl, videoId);
    }

    @PostMapping("/update")
    public String update(
            HttpServletRequest request,
            HttpSession session,
            @RequestParam("commentId") Integer commentId,
            @RequestParam("videoId") Integer videoId,
            @RequestParam("comment") String comment,
            @RequestParam(value = "returnUrl", required = false) String returnUrl
    ) {
        UserEntity user = loginUser(session);
        if (user == null) return "redirect:/login";

        Integer cid = currentChannelId(session);
        if (cid == null) return "redirect:/channel/my?selectChannelFirst=true";

        commentService.updateComment(commentId, cid, comment);
        return safeRedirect(request, returnUrl, videoId);
    }

    @PostMapping("/delete")
    public String delete(
            HttpServletRequest request,
            HttpSession session,
            @RequestParam("commentId") Integer commentId,
            @RequestParam("videoId") Integer videoId,
            @RequestParam(value = "returnUrl", required = false) String returnUrl
    ) {
        UserEntity user = loginUser(session);
        if (user == null) return "redirect:/login";

        Integer cid = currentChannelId(session);
        if (cid == null) return "redirect:/channel/my?selectChannelFirst=true";

        commentService.deleteComment(commentId, cid);
        return safeRedirect(request, returnUrl, videoId);
    }
}
