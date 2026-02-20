package com.spring.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.entity.RoleEntity;
import com.spring.repository.RoleRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class RoleServiceImpl implements RoleService {

    private final RoleRepository roleRepo;

    @Override
    @Transactional(readOnly = true)
    public RoleEntity findById(Integer id) {
        return roleRepo.getRoleById(id);
    }

    @Override
    @Transactional(readOnly = true)
    public RoleEntity findByName(String name) {
        return roleRepo.getRoleByName(name);
    }
}
