package com.spring.service;

import java.util.List;

import com.spring.dto.ReportDto;
import com.spring.entity.ReportEntity;

public interface ReportService {

    void createReport(Integer reporterUserId, ReportEntity.TargetType targetType, Integer targetId,
                      String reason, String details);

    long countUnread();
    List<ReportDto> topUnread(int limit);
    List<ReportDto> latest(int limit);
    void delete(Integer id);
    void markRead(Integer id);
    void markAllRead();
    void updateStatus(Integer id, ReportEntity.Status status);
}
