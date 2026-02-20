package com.spring.service;

import java.util.List;

import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;

public interface SavedVideoService {
    boolean isSaved(int userId, int videoId);
    boolean toggleSaved(UserEntity loginUser, int videoId);
    List<VideoEntity> findSavedVideosByUser(int userId);
}
