package com.spring.entity;

import java.time.LocalDateTime;

import javax.persistence.*;

import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "notification_channel")
@Getter
@Setter
public class NotificationChannelEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    // receiver channel (owner)
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "channel_id", nullable = false)
    private ChannelEntity channel;

    @Column(name = "type", nullable = false, length = 30)
    private String type;

    @Column(name = "is_read")
    private Boolean read = false;

    // ✅ actor info (who did action)
    @Column(name = "actor_channel_id")
    private Integer actorChannelId;

    // ✅ IMPORTANT: needed for fallback to actor's channel/profile
    @Column(name = "actor_user_id")
    private Integer actorUserId;

    // target info
    @Column(name = "video_id")
    private Integer videoId;

    @Column(name = "comment_id")
    private Integer commentId;

    // ✅ optional message (e.g. admin ban reason)
    @Column(name = "message", length = 500)
    private String message;

    @Column(name = "created_at")
    private LocalDateTime createdAt;
}
