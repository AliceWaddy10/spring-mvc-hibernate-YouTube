package com.spring.service;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.entity.CategoryEntity;
import com.spring.repository.CategoryRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
@Transactional
public class CategoryServiceImpl implements CategoryService {

    private final CategoryRepository categoryRepository;

    @Override
    @Transactional(readOnly = true)
    public List<CategoryEntity> findAll() {
        return categoryRepository.findAll();
    }

    @Override
    @Transactional(readOnly = true)
    public CategoryEntity findById(Integer id) {
        return categoryRepository.findById(id);
    }

    @Override
    public Integer create(String name) {
        if (name == null || name.trim().isEmpty()) {
            throw new RuntimeException("Category name is required.");
        }

        String clean = name.trim();

        CategoryEntity existing = categoryRepository.findByName(clean);
        if (existing != null) return existing.getId();

        CategoryEntity c = new CategoryEntity();
        c.setName(clean);

        return categoryRepository.save(c);
    }
}
