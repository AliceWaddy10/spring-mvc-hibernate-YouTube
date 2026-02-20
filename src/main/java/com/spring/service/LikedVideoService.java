package com.spring.service;

import java.util.List;
import com.spring.dto.LikedVideoDTO;

public interface LikedVideoService {
    List<LikedVideoDTO> getLikedVideos(int userId);
    void unlike(int userId, int videoId);
}
