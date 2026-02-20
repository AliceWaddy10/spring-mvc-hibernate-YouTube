package com.spring.service;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.dto.HistoryDTO;
import com.spring.entity.HistoryEntity;
import com.spring.entity.VideoEntity;
import com.spring.repository.HistoryRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
@Transactional
public class HistoryServiceImpl implements HistoryService {

    private final HistoryRepository historyRepository;

    @Override
    public void addOrUpdateWatch(int userId, int videoId, Integer lastPositionSeconds) {
        historyRepository.addOrUpdateWatch(userId, videoId, lastPositionSeconds);
    }

    @Override
    @Transactional(readOnly = true)
    public List<HistoryDTO> getHistory(int userId) {

        List<HistoryEntity> rows = historyRepository.findLatestByUser(userId, 10);
        List<HistoryDTO> out = new ArrayList<>();

        for (HistoryEntity h : rows) {
            VideoEntity v = h.getVideo();

            Integer channelId = (v != null && v.getChannel() != null) ? v.getChannel().getId() : null;
            String channelName = (v != null && v.getChannel() != null) ? v.getChannel().getName() : null;

            out.add(new HistoryDTO(
                h.getHistoryId(),
                v != null ? v.getId() : null,
                v != null ? v.getTitle() : null,
                channelId,
                channelName,
                h.getLastPositionSeconds(),
                h.getWatchedAt(),
                timeAgo(h.getWatchedAt())
            ));
        }

        return out;
    }

    @Override
    public void clearHistory(int userId) {
        historyRepository.clearByUser(userId);
    }

    @Override
    public void removeItem(int userId, int videoId) {
        historyRepository.removeByUserAndVideo(userId, videoId);
    }

    @Override
    @Transactional(readOnly = true)
    public Integer getLastPositionSeconds(int userId, int videoId) {
        return historyRepository.getLastPositionSeconds(userId, videoId);
    }

    // same simple helper you already use in liked videos service
    private String timeAgo(LocalDateTime t) {
        if (t == null) return "";
        Duration d = Duration.between(t, LocalDateTime.now());
        long minutes = d.toMinutes();
        if (minutes < 1) return "just now";
        if (minutes < 60) return minutes + " minutes ago";
        long hours = d.toHours();
        if (hours < 24) return hours + " hours ago";
        long days = d.toDays();
        return days + " days ago";
    }
}
