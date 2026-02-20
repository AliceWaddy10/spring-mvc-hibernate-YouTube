package com.spring.service;

import java.util.List;
import java.util.stream.Collectors;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.dto.ReportDto;
import com.spring.entity.ChannelEntity;
import com.spring.entity.ReportEntity;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;
import com.spring.repository.ChannelRepository;
import com.spring.repository.ReportRepository;
import com.spring.repository.UserRepository;
import com.spring.repository.VideoRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
@Transactional
public class ReportServiceImpl implements ReportService {

    private final ReportRepository reportRepository;
    private final UserRepository userRepository;
    private final VideoRepository videoRepository;
    private final ChannelRepository channelRepository;

    @Override
    public void createReport(Integer reporterUserId, ReportEntity.TargetType targetType, Integer targetId,
                             String reason, String details) {

        if (reporterUserId == null) throw new RuntimeException("Login required");
        if (reason == null || reason.trim().isEmpty()) throw new RuntimeException("Reason required");

        UserEntity reporter = userRepository.findById(reporterUserId);
        if (reporter == null) throw new RuntimeException("Reporter not found");

        ReportEntity r = new ReportEntity();
        r.setReporter(reporter);
        r.setTargetType(targetType);
        r.setReason(reason.trim());
        r.setDetails(details != null ? details.trim() : null);
        r.setStatus(ReportEntity.Status.OPEN);
        r.setRead(false);

        if (targetType == ReportEntity.TargetType.VIDEO) {
            VideoEntity v = videoRepository.findById(targetId);
            if (v == null) throw new RuntimeException("Video not found");
            r.setVideo(v);
        } else if (targetType == ReportEntity.TargetType.CHANNEL) {
            ChannelEntity c = channelRepository.findById(targetId);
            if (c == null) throw new RuntimeException("Channel not found");
            r.setChannel(c);
        } else if (targetType == ReportEntity.TargetType.USER) {
            UserEntity u = userRepository.findById(targetId);
            if (u == null) throw new RuntimeException("User not found");
            r.setTargetUser(u);
        } else {
            throw new RuntimeException("Invalid target type");
        }

        reportRepository.save(r);
    }

    @Override
    public long countUnread() {
        return reportRepository.countUnread();
    }

    @Override
    public List<ReportDto> topUnread(int limit) {
        return reportRepository.findTopUnread(limit).stream()
                .map(ReportDto::from)
                .collect(Collectors.toList());
    }

    @Override
    public List<ReportDto> latest(int limit) {
        return reportRepository.findAllLatest(limit).stream()
                .map(ReportDto::from)
                .collect(Collectors.toList());
    }

    @Override
    public void markRead(Integer id) {
        reportRepository.markRead(id);
    }

    @Override
    public void markAllRead() {
        reportRepository.markAllRead();
    }

    @Override
    public void updateStatus(Integer id, ReportEntity.Status status) {
        reportRepository.updateStatus(id, status);
    }
    @Override
    public void delete(Integer id) {
        reportRepository.deleteById(id);
    }

}
