package com.spring.entity;

import java.time.LocalDateTime;
import javax.persistence.*;
import lombok.*;

@Entity
@Table(name = "videoreaction")
@Getter @Setter
public class VideoReactionEntity {

    @EmbeddedId
    private VideoReactionId id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @MapsId("userUserId")
    @JoinColumn(name = "user_user_id", nullable = false)
    @ToString.Exclude
    private UserEntity user;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @MapsId("videoId")
    @JoinColumn(name = "video_id", nullable = false)
    @ToString.Exclude
    private VideoEntity video;

    @Column(name = "reaction")
    private Boolean reaction;

    @Column(name = "create_at")
    private LocalDateTime createAt;
}
