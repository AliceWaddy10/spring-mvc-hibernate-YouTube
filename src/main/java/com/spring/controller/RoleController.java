package com.spring.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import com.spring.entity.RoleEntity;
import com.spring.service.RoleService;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/role")
public class RoleController {

    private final RoleService roleService;

    // 👉 find by id
    @GetMapping("/id/{id}")
    public String findById(@PathVariable Integer id, Model model) {

        RoleEntity role = roleService.findById(id);
        model.addAttribute("role", role);

        return "role-detail"; // JSP name
    }

    // 👉 find by name
    @GetMapping("/name")
    public String findByName(@RequestParam String name, Model model) {

        RoleEntity role = roleService.findByName(name);
        model.addAttribute("role", role);

        return "role-detail"; // same JSP
    }
}
