package com.spring.repository;

import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.spring.entity.CategoryEntity;

import lombok.RequiredArgsConstructor;

@Repository
@RequiredArgsConstructor
@Transactional
public class CategoryRepositoryImpl implements CategoryRepository {

    private final SessionFactory sessionFactory;

    private Session s() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    @Transactional(readOnly = true)
    public List<CategoryEntity> findAll() {
        return s().createQuery(
                "select c from CategoryEntity c order by c.name asc",
                CategoryEntity.class
        ).getResultList();
    }

    @Override
    @Transactional(readOnly = true)
    public CategoryEntity findById(Integer id) {
        if (id == null) return null;
        return s().get(CategoryEntity.class, id);
    }

    @Override
    @Transactional(readOnly = true)
    public CategoryEntity findByName(String name) {
        if (name == null || name.trim().isEmpty()) return null;

        List<CategoryEntity> list = s().createQuery(
                        "select c from CategoryEntity c where lower(c.name)=:n",
                        CategoryEntity.class)
                .setParameter("n", name.trim().toLowerCase())
                .setMaxResults(1)
                .getResultList();

        return list.isEmpty() ? null : list.get(0);
    }

    @Override
    public Integer save(CategoryEntity category) {
        return (Integer) s().save(category);
    }
}
