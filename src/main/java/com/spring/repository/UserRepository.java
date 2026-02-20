package com.spring.repository;

import com.spring.entity.UserEntity;

public interface UserRepository {
    Integer createUser(UserEntity user);

    UserEntity getByEmail(String email);
    UserEntity getByUsername(String username);
    UserEntity findById(Integer id);    
    UserEntity findByUsernameOrEmail(String usernameOrEmail);
    int update(UserEntity user);
    int updateDeactivate(Integer userId, boolean deactivate);
}
