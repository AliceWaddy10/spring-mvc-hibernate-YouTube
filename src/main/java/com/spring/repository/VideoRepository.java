package com.spring.repository;

import java.time.LocalDateTime;
import java.util.List;

import com.spring.entity.VideoEntity;

public interface VideoRepository {

    Integer save(VideoEntity video);
    void update(VideoEntity video);

    VideoEntity findById(Integer id);
    VideoEntity findByIdWithChannel(Integer id);

    List<VideoEntity> findByChannelId(Integer channelId);
    List<VideoEntity> findAllPublic();

    void softDelete(Integer id);

    // related
    List<VideoEntity> findRelatedByCategoryPublic(Integer currentId, Integer categoryId, int limit);
    List<VideoEntity> findLatestPublicExclude(Integer currentId, int limit);

    // channel lists
    List<VideoEntity> findByChannel(Integer channelId);
    List<VideoEntity> findPublicByChannel(Integer channelId);
    List<VideoEntity> findByChannelForOwner(Integer channelId);

    void incrementView(Integer videoId);

    List<VideoEntity> findSubscriptionFeed(int userId, int offset, int limit);
    long countSubscriptionFeed(int userId);

    List<VideoEntity> findRecentlyDeletedByChannel(Integer channelId, LocalDateTime cutoff);

    // restore only if within 30 days
    int restoreIfWithin(Integer videoId, LocalDateTime cutoff);

    // purge (hard delete) expired deleted videos
    List<VideoEntity> findExpiredDeleted(LocalDateTime cutoff);
    int hardDeleteByIds(List<Integer> ids);
    List<VideoEntity> findTrendingPublic(int minViews, int limit);
    List<VideoEntity> searchPublic(String keyword);

}
