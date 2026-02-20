package com.spring.service;

import java.util.List;
import com.spring.entity.CategoryEntity;

public interface CategoryService {
    List<CategoryEntity> findAll();
    CategoryEntity findById(Integer id);
    Integer create(String name);
}
