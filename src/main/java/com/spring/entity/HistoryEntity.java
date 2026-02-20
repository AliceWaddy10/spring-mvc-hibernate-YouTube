package com.spring.entity;

import java.time.LocalDateTime;
import javax.persistence.*;
import lombok.*;

@Entity
@Table(name = "history")
@Getter @Setter
public class HistoryEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "history_id")
    private Integer historyId;

    // history.user_id -> users.id
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    @ToString.Exclude
    private UserEntity user;

    // history.video_id -> video.id
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "video_id", nullable = false)
    @ToString.Exclude
    private VideoEntity video;

    @Column(name = "last_position_seconds")
    private Integer lastPositionSeconds;

    @Column(name = "watched_at")
    private LocalDateTime watchedAt;
}
