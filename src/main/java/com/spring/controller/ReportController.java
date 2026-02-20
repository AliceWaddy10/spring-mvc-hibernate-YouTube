package com.spring.controller;

import java.util.HashMap;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

import com.spring.entity.ReportEntity;
import com.spring.entity.UserEntity;
import com.spring.service.ReportService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/report")
public class ReportController {

    private final ReportService reportService;

    @PostMapping("/create")
    @ResponseBody
    public ResponseEntity<?> create(
            @RequestParam("targetType") String targetType,
            @RequestParam("targetId") Integer targetId,
            @RequestParam("reason") String reason,
            @RequestParam(value = "details", required = false) String details,
            HttpSession session
    ) {
        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        Map<String, Object> res = new HashMap<>();

        if (loginUser == null || loginUser.getId() == null) {
            res.put("ok", false);
            res.put("message", "Please login first");
            return ResponseEntity.status(401).body(res);
        }

        ReportEntity.TargetType tt;
        try {
            tt = ReportEntity.TargetType.valueOf(targetType.toUpperCase());
        } catch (Exception e) {
            res.put("ok", false);
            res.put("message", "Invalid targetType");
            return ResponseEntity.badRequest().body(res);
        }

        try {
            reportService.createReport(loginUser.getId(), tt, targetId, reason, details);
            res.put("ok", true);
            res.put("message", "Reported successfully");
            return ResponseEntity.ok(res);
        } catch (Exception ex) {
            res.put("ok", false);
            res.put("message", ex.getMessage());
            return ResponseEntity.badRequest().body(res);
        }
    }
    
    
}
