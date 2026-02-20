package com.spring.dto;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class ProfileUpdateForm {
    private String firstName;
    private String lastName;
    private String username;
    private String email;

    // password update (optional)
    private String currentPassword;
    private String newPassword;
    private String confirmPassword;
}
