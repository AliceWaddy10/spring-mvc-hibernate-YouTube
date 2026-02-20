package com.spring.entity;

import java.time.LocalDateTime;
import javax.persistence.*;
import lombok.*;

@Entity
@Table(name = "savevideo")
@Getter @Setter
@NoArgsConstructor
public class SaveVideoEntity {

    @EmbeddedId
    private SaveVideoId id;

    @MapsId("userId")
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    private UserEntity user;

    @MapsId("videoId")
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "video_id", nullable = false)
    private VideoEntity video;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @PrePersist
    public void prePersist() {
        if (createdAt == null) createdAt = LocalDateTime.now();

        // ✅ CRITICAL FIX: ensure embedded id is set
        if (id == null && user != null && video != null) {
            id = new SaveVideoId(user.getId(), video.getId());
        }
    }

    // ✅ helper constructor (recommended)
    public SaveVideoEntity(UserEntity user, VideoEntity video) {
        this.user = user;
        this.video = video;
        this.id = new SaveVideoId(user.getId(), video.getId());
        this.createdAt = LocalDateTime.now();
    }
    
}
