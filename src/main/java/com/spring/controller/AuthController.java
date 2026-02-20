package com.spring.controller;

import java.util.List;

import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import com.spring.entity.ChannelEntity;
import com.spring.entity.UserEntity;
import com.spring.service.ChannelService;
import com.spring.service.UserService;
import com.spring.util.StorageUtil;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
public class AuthController {

    private final UserService userService;
    private final ChannelService channelService;

    private boolean isAdmin(UserEntity u) {
        if (u == null || u.getRole() == null || u.getRole().getName() == null) return false;
        return "admin".equalsIgnoreCase(u.getRole().getName().trim());
    }

    @GetMapping("/")
    public String root() {
        return "redirect:/home";
    }

    @GetMapping("/register")
    public String registerPage(Model model) {
        model.addAttribute("user", new UserEntity());
        return "register";
    }

    @PostMapping("/register")
    public String registerSubmit(
            @ModelAttribute("user") UserEntity user,
            @RequestParam(value = "profileFile", required = false) MultipartFile profileFile,
            Model model) {

        try {
        	if (user.getPassword() == null || !user.getPassword().equals(user.getConfirmPassword())) {
        	    model.addAttribute("error", "Password and Confirm Password do not match.");
        	    return "register";
        	}

            if (profileFile != null && !profileFile.isEmpty()) {

                if (profileFile.getSize() > 5 * 1024 * 1024) {
                    throw new RuntimeException("Profile image must be <= 5MB");
                }

                String ct = profileFile.getContentType();
                if (ct != null && !ct.startsWith("image/")) {
                    throw new RuntimeException("Please upload an image file");
                }

                String profilePath = StorageUtil.save(profileFile, "profiles");
                user.setProfilePath(profilePath);
            }

            userService.register(user);
            return "redirect:/login";

        } catch (Exception e) {
            model.addAttribute("error", e.getMessage());
            return "register";
        }
    }

    @GetMapping("/login")
    public String loginPage(
            @RequestParam(value = "error", required = false) String error,
            Model model) {

        if (error != null) model.addAttribute("error", error);
        return "login";
    }

    @PostMapping("/login")
    public String loginSubmit(
            @RequestParam("usernameOrEmail") String usernameOrEmail,
            @RequestParam("password") String password,
            HttpSession session,
            Model model) {

        try {
            UserEntity loginUser = userService.login(usernameOrEmail, password);
        
            if (loginUser.getIsDeactivate() != null && loginUser.getIsDeactivate()) {
                loginUser.setIsDeactivate(false);
                loginUser.setIsBan(false); 
                userService.update(loginUser); 
            }


            session.setAttribute("loginUser", loginUser);
            session.setMaxInactiveInterval(60 * 60);
            
            List<ChannelEntity> channels = channelService.myChannels(loginUser);
            if (channels != null && !channels.isEmpty()) {
                session.setAttribute("currentChannelId", channels.get(0).getId());
            } else {
                session.removeAttribute("currentChannelId");
            }

            // ✅ FIX: redirect admin by role NAME (not id)
            if (isAdmin(loginUser)) {
                return "redirect:/admin";
            }

            return "redirect:/home";

        } catch (Exception e) {
            model.addAttribute("error", e.getMessage());
            return "login";
        }
        
    }

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/login";
    }
    
}
