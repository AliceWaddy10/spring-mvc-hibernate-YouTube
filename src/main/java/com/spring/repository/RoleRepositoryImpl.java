package com.spring.repository;

import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;

import com.spring.entity.RoleEntity;

import lombok.RequiredArgsConstructor;

@RequiredArgsConstructor
@Repository
public class RoleRepositoryImpl implements RoleRepository {

    private final SessionFactory sessionFactory;

    public Session getSession() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    public List<RoleEntity> getAllRoles() {
        return getSession()
                .createQuery("select r from RoleEntity r", RoleEntity.class)
                .list();
    }

    @Override
    public RoleEntity getRoleById(Integer id) {
        return getSession().get(RoleEntity.class, id);
    }

    // ✅ UPDATED: case-insensitive + trim
    @Override
    public RoleEntity getRoleByName(String name) {
        if (name == null) return null;
        String n = name.trim().toLowerCase();

        return getSession()
                .createQuery("select r from RoleEntity r where lower(r.name) = :name", RoleEntity.class)
                .setParameter("name", n)
                .uniqueResult();
    }
}
