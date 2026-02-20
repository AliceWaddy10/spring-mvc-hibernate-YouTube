package com.spring.controller;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import com.spring.dto.HistoryDTO;
import com.spring.entity.UserEntity;
import com.spring.service.HistoryService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
public class HistoryController {

    private final HistoryService historyService;

    private UserEntity loginUser(HttpSession session) {
        return (UserEntity) session.getAttribute("loginUser");
    }

    // ✅ sidebar link -> /watch/history
    @GetMapping("/watch/history")
    public String historyPage(HttpSession session, Model model) {

        UserEntity user = loginUser(session);
        if (user == null) return "redirect:/login";

        List<HistoryDTO> history = historyService.getHistory(user.getId());
        model.addAttribute("history", history);

        model.addAttribute("activeSection", "history");
        return "history"; // /WEB-INF/views/history.jsp
    }

    // ✅ JS uses POST action=clear/remove
    @PostMapping(value = "/watch/history", produces = MediaType.APPLICATION_JSON_VALUE)
    @ResponseBody
    public ResponseEntity<Map<String, Object>> historyActions(HttpSession session,
            @RequestParam("action") String action,
            @RequestParam(value = "videoId", required = false) Integer videoId) {

        Map<String, Object> res = new HashMap<>();

        UserEntity user = loginUser(session);
        if (user == null) {
            res.put("status", "unauthorized");
            return ResponseEntity.status(401).body(res);
        }

        if ("clear".equalsIgnoreCase(action)) {
            historyService.clearHistory(user.getId());
            res.put("status", "ok");
            return ResponseEntity.ok(res);
        }

        if ("remove".equalsIgnoreCase(action)) {
            if (videoId == null) {
                res.put("status", "bad_request");
                return ResponseEntity.badRequest().body(res);
            }
            historyService.removeItem(user.getId(), videoId);
            res.put("status", "ok");
            return ResponseEntity.ok(res);
        }

        res.put("status", "unknown_action");
        return ResponseEntity.badRequest().body(res);
    }
}
