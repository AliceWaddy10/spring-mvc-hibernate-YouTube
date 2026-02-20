package com.spring.entity;

import java.time.LocalDateTime;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.PrePersist;
import javax.persistence.Table;
import javax.persistence.UniqueConstraint;

import lombok.Getter;
import lombok.Setter;

@Entity
@Table(
    name = "chat_threads",
    uniqueConstraints = @UniqueConstraint(columnNames = {"user_a_id", "user_b_id", "video_key"})
)
@Getter
@Setter
public class ChatThreadEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    // store normalized pair (min/max) so direction does not matter
    @Column(name = "user_a_id", nullable = false)
    private Integer userAId;

    @Column(name = "user_b_id", nullable = false)
    private Integer userBId;

    /**
     * We don't reference VideoEntity here.
     * Use 0 when videoId is null.
     */
    @Column(name = "video_key", nullable = false)
    private Integer videoKey;

    @Column(name = "is_closed", nullable = false)
    private boolean closed;

    @Column(name = "closed_by_id")
    private Integer closedById;

    @Column(name = "closed_at")
    private LocalDateTime closedAt;

    @PrePersist
    protected void onCreate() {
        if (videoKey == null) videoKey = 0;
    }
}
