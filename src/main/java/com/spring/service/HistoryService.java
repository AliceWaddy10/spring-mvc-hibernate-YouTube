package com.spring.service;

import java.util.List;
import com.spring.dto.HistoryDTO;

public interface HistoryService {

    void addOrUpdateWatch(int userId, int videoId, Integer lastPositionSeconds);

    List<HistoryDTO> getHistory(int userId);

    void clearHistory(int userId);

    void removeItem(int userId, int videoId);

    Integer getLastPositionSeconds(int userId, int videoId);
}
