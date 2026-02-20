package com.spring.service;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.dto.LikedVideoDTO;
import com.spring.entity.VideoEntity;
import com.spring.repository.VideoReactionRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
@Transactional
public class LikedVideoServiceImpl implements LikedVideoService {

    private final VideoReactionRepository videoReactionRepository;

    @Override
    @Transactional(readOnly = true)
    public List<LikedVideoDTO> getLikedVideos(int userId) {
        List<VideoEntity> videos = videoReactionRepository.findLikedVideosByUser(userId);
        List<LikedVideoDTO> out = new ArrayList<>();

        for (VideoEntity v : videos) {
            Integer channelId = (v.getChannel() != null ? v.getChannel().getId() : null);
            String channelName = (v.getChannel() != null ? v.getChannel().getName() : null);

            out.add(new LikedVideoDTO(
                v.getId(),
                v.getTitle(),
                channelId,
                channelName,
                v.getView(),
                v.getDurationSeconds(),
                timeAgo(v.getCreatedAt())
            ));
        }
        return out;
    }

    @Override
    public void unlike(int userId, int videoId) {
        videoReactionRepository.deleteReaction(userId, videoId);
    }

    // simple helper (you can replace with your own util)
    private String timeAgo(LocalDateTime createdAt) {
        if (createdAt == null) return null;
        Duration d = Duration.between(createdAt, LocalDateTime.now());
        long minutes = d.toMinutes();
        if (minutes < 60) return minutes + " minutes ago";
        long hours = d.toHours();
        if (hours < 24) return hours + " hours ago";
        long days = d.toDays();
        return days + " days ago";
    }
}
