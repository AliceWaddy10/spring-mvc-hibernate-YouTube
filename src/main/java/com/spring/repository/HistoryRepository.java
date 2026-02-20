package com.spring.repository;

import java.util.List;

import com.spring.entity.HistoryEntity;

public interface HistoryRepository {

    void addOrUpdateWatch(int userId, int videoId, Integer lastPositionSeconds);

    List<HistoryEntity> findLatestByUser(int userId, int limit);

    void clearByUser(int userId);

    void removeByUserAndVideo(int userId, int videoId);

    Integer getLastPositionSeconds(int userId, int videoId);

    void limitTo(int userId, int limit);
}
