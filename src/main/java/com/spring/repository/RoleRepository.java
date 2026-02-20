package com.spring.repository;

import java.util.List;
import com.spring.entity.RoleEntity;

public interface RoleRepository {

    List<RoleEntity> getAllRoles();
    RoleEntity getRoleById(Integer id);
    RoleEntity getRoleByName(String name);
}
