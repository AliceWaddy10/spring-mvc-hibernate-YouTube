package com.spring.controller;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.spring.dto.ProfileUpdateForm;
import com.spring.entity.UserEntity;
import com.spring.service.UserService;
import com.spring.util.StorageUtil;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/profile")
public class UserProfileController {

    private final UserService userService;

    // ✅ GET /profile/edit
    @GetMapping("/edit")
    public String edit(Model model, HttpSession session) {
        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null) return "redirect:/auth/login";

        Integer uid = (loginUser.getId() != null) ? loginUser.getId() : loginUser.getId();
        if (uid == null) return "redirect:/auth/login";

        // refresh latest user from DB
        UserEntity u = userService.findById(uid);
        if (u == null) return "redirect:/auth/login";

        ProfileUpdateForm f = new ProfileUpdateForm();
        f.setFirstName(u.getFirstName());
        f.setLastName(u.getLastName());
        f.setUsername(u.getUsername());
        f.setEmail(u.getEmail());

        model.addAttribute("form", f);
        model.addAttribute("user", u);
        return "profile-edit";
    }

    /**
     * ✅ POST /profile/edit
     * Used by:
     * - profile-edit.jsp page
     * - header.jsp modal (multipart)
     *
     * Support redirect back to previous page:
     * - pass ?redirect=/home  (recommended from modal)
     * - or use HTTP Referer automatically
     */
    @PostMapping("/edit")
    public String update(
            @ModelAttribute("form") ProfileUpdateForm form,
            @RequestParam(value = "avatar", required = false) MultipartFile avatar,
            @RequestParam(value = "redirect", required = false) String redirect,
            HttpServletRequest request,
            HttpSession session,
            RedirectAttributes ra
    ) {
        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null) return "redirect:/auth/login";

        Integer uid = (loginUser.getId() != null) ? loginUser.getId() : loginUser.getId();
        if (uid == null) return "redirect:/auth/login";

        // ✅ basic validation (avoid empty username)
        if (form == null) form = new ProfileUpdateForm();
        if (!StringUtils.hasText(form.getUsername())) {
            ra.addFlashAttribute("err", "Username is required.");
            return "redirect:" + safeRedirect(redirect, request, "/profile/edit");
        }

        try {
            // Handle avatar upload (optional)
            String newAvatarPath = null;

            if (avatar != null && !avatar.isEmpty()) {
                String original = avatar.getOriginalFilename();
                String ext = StringUtils.getFilenameExtension(original);

                // ✅ default ext if missing
                if (!StringUtils.hasText(ext)) ext = "png";

                // store under /uploads/user/
                newAvatarPath = StorageUtil.saveMultipart(
                        avatar,
                        "uploads/user",
                        "avatar_" + uid,
                        ext
                );
            }

            // ✅ Let service decide: if newAvatarPath null => keep old one
            UserEntity updated = userService.updateProfile(uid, form, newAvatarPath);

            // keep session fresh
            session.setAttribute("loginUser", updated);

            ra.addFlashAttribute("ok", "Profile updated successfully.");
            return "redirect:" + safeRedirect(redirect, request, "/profile/edit");

        } catch (IllegalArgumentException ex) {
            ra.addFlashAttribute("err", ex.getMessage());
            return "redirect:" + safeRedirect(redirect, request, "/profile/edit");
        } catch (Exception ex) {
            ra.addFlashAttribute("err", "Update failed. Please try again.");
            return "redirect:" + safeRedirect(redirect, request, "/profile/edit");
        }
    }

    // ✅ allow redirect back to current page from header modal
    private String safeRedirect(String redirect, HttpServletRequest request, String fallback) {
        // 1) explicit redirect param (best)
        if (StringUtils.hasText(redirect) && redirect.startsWith("/")) {
            return redirect;
        }

        // 2) referer
        String ref = request.getHeader("Referer");
        if (StringUtils.hasText(ref)) {
            // remove domain, keep path only
            // ex: http://localhost:8080/app/home => /app/home
            try {
                String ctx = request.getContextPath();
                int idx = ref.indexOf(ctx);
                if (idx >= 0) {
                    return ref.substring(idx + ctx.length()); // => /home...
                }
            } catch (Exception ignore) {}
        }

        // 3) fallback
        return fallback;
    }
}
