package com.spring.repository;

import java.util.List;
import com.spring.entity.CategoryEntity;

public interface CategoryRepository {
    List<CategoryEntity> findAll();
    CategoryEntity findById(Integer id);
    CategoryEntity findByName(String name);
    Integer save(CategoryEntity category);
}
