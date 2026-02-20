package com.spring.repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

import com.spring.entity.CategoryEntity;
import com.spring.entity.ChannelEntity;
import com.spring.entity.RoleEntity;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;

public interface AdminRepository {

    // ---- auth / session reload ----
    UserEntity getUserById(Integer id); // join fetch role

    // ---- dashboard lists ----
    List<UserEntity> getAllUsers();
    List<ChannelEntity> getAllChannels();
    List<VideoEntity> getAllVideos();
    VideoEntity getVideoById(Integer id);
    List<CategoryEntity> getAllCategories();

    // ---- user actions ----
    void updateUserBan(Integer userId, boolean ban);
    void updateUserDeactivate(Integer userId, boolean deactivate);
    void updateUserProfile(UserEntity user); // merge
    void updateVideoBan(Integer videoId, boolean ban);

    // ---- channel actions ----
    void updateChannelBan(Integer channelId, boolean ban);
    void updateChannelDeactivate(Integer channelId, boolean deactivate);

    // ---- category actions ----
    Integer createCategory(CategoryEntity c);
    void updateCategory(CategoryEntity c);
    void deleteCategory(Integer categoryId);

    // ---- 28-day chart counts (date -> count) ----
    Map<LocalDate, Long> countUsersByDay(LocalDate from, LocalDate to);
    Map<LocalDate, Long> countChannelsByDay(LocalDate from, LocalDate to);
    Map<LocalDate, Long> countVideosByDay(LocalDate from, LocalDate to);

	RoleEntity getRoleByName(String name);
}
