package com.spring.entity;

import java.time.LocalDateTime;
import java.util.List;

// ✅ add these imports
import java.sql.Timestamp;
import java.util.Date;

import javax.persistence.*;

import lombok.*;

@Entity
@Table(name = "video")
@Getter
@Setter
public class VideoEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "channel_id", nullable = false)
    @ToString.Exclude
    private ChannelEntity channel;

    @Column(length = 45, nullable = false)
    private String title;

    @Column(length = 1000)
    private String description;

    @Column(name = "video_path", length = 500)
    private String videoPath;

    @Column(name = "thumbnail_path", length = 500)
    private String thumbnailPath;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "duration_seconds")
    private Integer durationSeconds;

    @Column(name = "view")
    private Integer view;

    @Column(name = "status")
    private Boolean status;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id")
    @ToString.Exclude
    private CategoryEntity category;

    @Column(name = "is_delete")
    private Boolean isDelete;

    @Column(name = "deleted_at")
    private LocalDateTime deletedAt;

    // ✅ Admin Ban (Reported Video)
    @Column(name = "is_banned")
    private Boolean isBanned;

    @Column(name = "banned_at")
    private LocalDateTime bannedAt;

    @OneToMany(mappedBy = "video", fetch = FetchType.LAZY)
    @ToString.Exclude
    private List<CommentEntity> comments;

    // ✅ IMPORTANT: for JSP fmt:formatDate (LocalDateTime -> Date)
    @Transient
    public Date getCreatedAtDate() {
        return createdAt == null ? null : Timestamp.valueOf(createdAt);
    }
 // ✅ IMPORTANT: for JSP fmt:formatDate (LocalDateTime -> Date)
    @Transient
    public Date getDeletedAtDate() {
        return deletedAt == null ? null : Timestamp.valueOf(deletedAt);
    }


    @PrePersist
    public void prePersist() {
        if (createdAt == null) createdAt = LocalDateTime.now();
        if (view == null) view = 0;
        if (status == null) status = true;

        // ✅ default for ban
        if (isBanned == null) isBanned = false;

        // keep null allowed, but your query supports null OR false
        // if you prefer: if (isDelete == null) isDelete = false;
    }
    public String getCreatedAtFormatted() {
        if (createdAt == null) return "";
        return createdAt.format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy (hh:mm a)"));
    }

}
