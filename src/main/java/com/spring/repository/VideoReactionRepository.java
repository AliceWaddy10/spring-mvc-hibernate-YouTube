package com.spring.repository;

import java.util.List;
import com.spring.entity.VideoEntity;

public interface VideoReactionRepository {
    List<VideoEntity> findLikedVideosByUser(int userId);
    void deleteReaction(int userId, int videoId); // unlike
}
