package com.spring.service;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

import com.spring.entity.CategoryEntity;
import com.spring.entity.ChannelEntity;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;

public interface AdminService {

    UserEntity getUserById(Integer id);

    List<UserEntity> getAllUsers();
    List<ChannelEntity> getAllChannels();
    List<VideoEntity> getAllVideos();
    List<CategoryEntity> getAllCategories();

    void toggleUserBan(Integer userId, boolean ban);
    void toggleUserDeactivate(Integer userId, boolean deactivate);

    void toggleChannelBan(Integer channelId, boolean ban);
    void toggleChannelDeactivate(Integer channelId, boolean deactivate);

    Integer createCategory(String name);
    void updateCategory(Integer id, String name);
    void deleteCategory(Integer id);

    void updateAdminProfile(UserEntity updated);

    Map<LocalDate, Long> usersCountByDay(LocalDate from, LocalDate to);
    Map<LocalDate, Long> channelsCountByDay(LocalDate from, LocalDate to);
    Map<LocalDate, Long> videosCountByDay(LocalDate from, LocalDate to);

    void toggleVideoBan(Integer videoId, boolean ban);

    /** Load a video for admin actions (join-fetch channel + owner) */
    VideoEntity getVideoById(Integer videoId);
}
