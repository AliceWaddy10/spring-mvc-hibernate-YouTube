package com.spring.service;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.entity.CategoryEntity;
import com.spring.entity.VideoEntity;
import com.spring.entity.UserEntity;
import com.spring.repository.AdminRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
@Transactional
public class AdminServiceImpl implements AdminService {

    private final AdminRepository adminRepo;

    @Override
    @Transactional(readOnly = true)
    public UserEntity getUserById(Integer id) {
        return adminRepo.getUserById(id);
    }

    @Override
    @Transactional(readOnly = true)
    public List<UserEntity> getAllUsers() {
        return adminRepo.getAllUsers();
    }

    @Override
    @Transactional(readOnly = true)
    public List<com.spring.entity.ChannelEntity> getAllChannels() {
        return adminRepo.getAllChannels();
    }

    @Override
    @Transactional(readOnly = true)
    public List<com.spring.entity.VideoEntity> getAllVideos() {
        return adminRepo.getAllVideos();
    }

    @Override
    @Transactional(readOnly = true)
    public List<CategoryEntity> getAllCategories() {
        return adminRepo.getAllCategories();
    }

    @Override
    public void toggleUserBan(Integer userId, boolean ban) {
        adminRepo.updateUserBan(userId, ban);
    }

    @Override
    public void toggleUserDeactivate(Integer userId, boolean deactivate) {
        adminRepo.updateUserDeactivate(userId, deactivate);
    }

    @Override
    public void toggleChannelBan(Integer channelId, boolean ban) {
        adminRepo.updateChannelBan(channelId, ban);
    }

    @Override
    public void toggleChannelDeactivate(Integer channelId, boolean deactivate) {
        adminRepo.updateChannelDeactivate(channelId, deactivate);
    }

    @Override
    public Integer createCategory(String name) {
        CategoryEntity c = new CategoryEntity();
        c.setName(name);
        return adminRepo.createCategory(c);
    }

    @Override
    public void updateCategory(Integer id, String name) {
        CategoryEntity c = new CategoryEntity();
        c.setId(id);
        c.setName(name);
        adminRepo.updateCategory(c);
    }

    @Override
    public void deleteCategory(Integer id) {
        adminRepo.deleteCategory(id);
    }

    @Override
    public void updateAdminProfile(UserEntity updated) {
        adminRepo.updateUserProfile(updated);
    }

    @Override
    @Transactional(readOnly = true)
    public Map<LocalDate, Long> usersCountByDay(LocalDate from, LocalDate to) {
        return adminRepo.countUsersByDay(from, to);
    }

    @Override
    @Transactional(readOnly = true)
    public Map<LocalDate, Long> channelsCountByDay(LocalDate from, LocalDate to) {
        return adminRepo.countChannelsByDay(from, to);
    }

    @Override
    @Transactional(readOnly = true)
    public Map<LocalDate, Long> videosCountByDay(LocalDate from, LocalDate to) {
        return adminRepo.countVideosByDay(from, to);
    }

    @Override
    public void toggleVideoBan(Integer videoId, boolean ban) {
        adminRepo.updateVideoBan(videoId, ban);
    }

    @Override
    @Transactional(readOnly = true)
    public VideoEntity getVideoById(Integer videoId) {
        return adminRepo.getVideoById(videoId);
    }
}
