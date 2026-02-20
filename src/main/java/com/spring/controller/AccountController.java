package com.spring.controller;

import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import com.spring.entity.UserEntity;
import com.spring.service.UserService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/account")
public class AccountController {

    private final UserService userService;

    private UserEntity loginUser(HttpSession session) {
        return (session == null) ? null : (UserEntity) session.getAttribute("loginUser");
    }

    // ✅ Account settings page
    @GetMapping("/settings")
    public String settings(HttpSession session, Model model) {
        UserEntity me = loginUser(session);
        if (me == null) return "redirect:/login";

        // reload latest flags
        UserEntity fresh = userService.findById(me.getId());
        model.addAttribute("user", fresh);

        return "account-settings";
    }

    // ✅ Deactivate account (logs out)
    @PostMapping("/deactivate")
    public String deactivate(HttpSession session,
                             @RequestParam(value = "deactivate", defaultValue = "true") boolean deactivate) {

        UserEntity me = loginUser(session);
        if (me == null) return "redirect:/login";

        userService.deactivateAccount(me.getId(), deactivate);

        // if deactivated -> logout
        if (deactivate) {
            session.invalidate();
            return "redirect:/login?error=Your+account+has+been+deactivated";
        }

        // (optional) if you allow re-enable while logged in:
        return "redirect:/account/settings";
    }
}
