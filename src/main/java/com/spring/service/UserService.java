package com.spring.service;

import com.spring.entity.UserEntity;

public interface UserService {
    Integer register(UserEntity user);

    UserEntity login(String usernameOrEmail, String password);
    
    int update(UserEntity user);
    
    int deactivateAccount(Integer userId, boolean deactivate);

    UserEntity updateProfile(Integer userId, com.spring.dto.ProfileUpdateForm form, String newAvatarPath);
    UserEntity findById(Integer userId);

    
}
