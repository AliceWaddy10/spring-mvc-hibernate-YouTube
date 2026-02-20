package com.spring.controller;

import java.util.List;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.spring.entity.VideoEntity;
import com.spring.service.VideoService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
public class SearchController {

    private final VideoService videoService;

    @GetMapping("/search")
    public String search(@RequestParam(value = "q", required = false) String q,
                         Model model) {

        String keyword = (q == null) ? "" : q.trim();

        List<VideoEntity> results = keyword.isEmpty()
                ? List.of()
                : videoService.searchPublic(keyword);

        model.addAttribute("q", keyword);
        model.addAttribute("videos", results);
        model.addAttribute("pageTitle", "Search");

        return "home"; // -> /WEB-INF/views/search.jsp
    }
}
