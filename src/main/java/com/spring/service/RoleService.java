package com.spring.service;

import com.spring.entity.RoleEntity;

public interface RoleService {

    RoleEntity findById(Integer id);
    RoleEntity findByName(String name);
}
