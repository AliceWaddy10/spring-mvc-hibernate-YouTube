package com.spring.service;

import java.util.List;

import org.springframework.web.multipart.MultipartFile;

import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;

public interface VideoService {

    Integer upload(
            UserEntity loginUser,
            Integer currentChannelId,
            String title,
            String description,
            Integer categoryId,
            boolean status,
            MultipartFile videoFile,
            MultipartFile thumbnailFile,
            Integer durationSeconds
    ) throws Exception;

    VideoEntity findById(Integer id);
    List<VideoEntity> findAllPublic();
    List<VideoEntity> findRelatedVideos(Integer currentVideoId, int limit);

    VideoEntity findForEdit(UserEntity loginUser, Integer currentChannelId, Integer videoId);

    void updateVideo(
            UserEntity loginUser,
            Integer currentChannelId,
            Integer videoId,
            String title,
            String description,
            Integer categoryId,
            boolean status,
            MultipartFile videoFile,
            MultipartFile thumbnailFile,
            Integer durationSeconds
    ) throws Exception;

    List<VideoEntity> findByChannel(Integer channelId);
    List<VideoEntity> findPublicByChannel(Integer channelId);
    List<VideoEntity> findMyVideosByChannel(Integer channelId);

    void incrementView(Integer videoId);

    List<VideoEntity> findSubscriptionFeed(int userId, int page, int size);
    long countSubscriptionFeed(int userId);

    void softDeleteVideo(UserEntity loginUser, Integer currentChannelId, Integer videoId);

    List<VideoEntity> getRecentlyDeleted(UserEntity loginUser, Integer currentChannelId);

    boolean restoreVideo(UserEntity loginUser, Integer currentChannelId, Integer videoId);
    
    List<VideoEntity> findTrendingPublic(int minViews, int limit);

    default List<VideoEntity> findTrendingPublic() {
        return findTrendingPublic(20, 50);
    }
    
    List<VideoEntity> searchPublic(String keyword);

}
