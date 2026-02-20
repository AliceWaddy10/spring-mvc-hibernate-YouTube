package com.spring.controller;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;

import com.spring.entity.CategoryEntity;
import com.spring.entity.VideoEntity;
import com.spring.service.CategoryService;
import com.spring.service.VideoReactionService;
import com.spring.service.VideoService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/category")
public class CategoryController {

    private final VideoService videoService;
    private final CategoryService categoryService;
    private final VideoReactionService videoReactionService;

    @GetMapping("/{slug}")
    public String byCategory(@PathVariable("slug") String slug, Model model) {

        // slug examples: music, gaming, ui-design
        String normalized = (slug == null ? "" : slug.trim())
                .replace('-', ' ')
                .replace('_', ' ');

        String normalizedLower = normalized.toLowerCase(Locale.ROOT);

        // Find category by name (case-insensitive)
        CategoryEntity matched = null;
        List<CategoryEntity> allCats = categoryService.findAll();
        if (allCats != null) {
            for (CategoryEntity c : allCats) {
                if (c == null || c.getName() == null) continue;
                if (c.getName().trim().toLowerCase(Locale.ROOT).equals(normalizedLower)) {
                    matched = c;
                    break;
                }
            }
        }

        // Filter videos (public only)
        List<VideoEntity> publicVideos = videoService.findAllPublic();
        List<VideoEntity> filtered = new ArrayList<>();

        if (publicVideos != null) {
            for (VideoEntity v : publicVideos) {
                if (v == null) continue;

                // Treat "uncategorized" specially
                if ("uncategorized".equals(normalizedLower)) {
                    if (v.getCategory() == null || v.getCategory().getName() == null) {
                        filtered.add(v);
                    }
                    continue;
                }

                if (matched != null && v.getCategory() != null && v.getCategory().getId() != null) {
                    if (v.getCategory().getId().equals(matched.getId())) {
                        filtered.add(v);
                    }
                } else {
                    // fallback: compare by category name
                    String vCat = (v.getCategory() != null && v.getCategory().getName() != null)
                            ? v.getCategory().getName().trim().toLowerCase(Locale.ROOT)
                            : "";
                    if (vCat.equals(normalizedLower)) filtered.add(v);
                }
            }
        }

        // Display name (for chips/title)
        String displayName = (matched != null && matched.getName() != null && !matched.getName().trim().isEmpty())
                ? matched.getName().trim()
                : (normalized.isBlank() ? "Category" : normalized);

        // Like count map (same logic as HomeController)
        Map<Integer, Long> likeCountMap = new HashMap<>();
        for (VideoEntity v : filtered) {
            if (v != null && v.getId() != null) {
                likeCountMap.put(v.getId(), videoReactionService.countLikes(v.getId()));
            }
        }

        // ✅ IMPORTANT FIX:
        // home.jsp renders ${videos}, not ${groupedVideos}
        model.addAttribute("videos", filtered);

        model.addAttribute("categories", allCats);
        model.addAttribute("likeCountMap", likeCountMap);
        model.addAttribute("pageTitle", displayName);
        model.addAttribute("activeSection", normalizedLower); // for sidebar highlight

        return "home";
    }
}
