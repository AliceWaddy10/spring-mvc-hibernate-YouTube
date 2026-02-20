package com.spring.repository;

import java.util.List;

import com.spring.entity.ReportEntity;

public interface ReportRepository {
    void save(ReportEntity report);
    ReportEntity findById(Integer id);
    void deleteById(Integer id);
    long countUnread();
    List<ReportEntity> findTopUnread(int limit);
    List<ReportEntity> findAllLatest(int limit);

    void markRead(Integer id);
    void markAllRead();

    void updateStatus(Integer id, ReportEntity.Status status);
}
