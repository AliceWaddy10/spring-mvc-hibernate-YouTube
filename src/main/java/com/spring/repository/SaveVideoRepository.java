package com.spring.repository;

import java.util.List;
import com.spring.entity.SaveVideoEntity;
import com.spring.entity.SaveVideoId;
import com.spring.entity.VideoEntity;

public interface SaveVideoRepository {
    boolean exists(int userId, int videoId);
    void save(SaveVideoEntity entity);
    void deleteById(SaveVideoId id);
    List<VideoEntity> findSavedVideosByUser(int userId);
}
