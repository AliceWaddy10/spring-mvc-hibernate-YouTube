package com.spring.entity;

import java.time.LocalDateTime;
import java.util.List;
import javax.persistence.*;
import java.time.format.DateTimeFormatter;

import lombok.Getter;
import lombok.Setter;
import lombok.ToString;

@Entity
@Table(name = "channel")
@Getter
@Setter
public class ChannelEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    @ToString.Exclude
    private UserEntity user;

    @Column(length = 45, nullable = false)
    private String name;

    @Column(length = 1000)
    private String description;

    // ✅ VARCHAR path
    @Column(name = "profile_path", length = 500)
    private String profilePath;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @Column(name = "is_ban")
    private Boolean isBan;

    @Column(name = "is_deactivate")
    private Boolean isDeactivate;

    @PrePersist
    public void prePersist() {
        if (createdAt == null) createdAt = LocalDateTime.now();
        if (isBan == null) isBan = false;
        if (isDeactivate == null) isDeactivate = false;
    }

    @OneToMany(mappedBy = "channel", fetch = FetchType.LAZY)
    @ToString.Exclude
    private List<VideoEntity> videos;

    // ==========================
    // ✅ FIX for JSP EL:
    // JSP uses ${channel.ban} and ${channel.deactivate}
    // Lombok generates getIsBan(), getIsDeactivate()
    // so we add aliases getBan(), getDeactivate()
    // ==========================
    public Boolean getBan() {
        return Boolean.TRUE.equals(isBan);
    }

    public void setBan(Boolean ban) {
        this.isBan = ban;
    }

    public Boolean getDeactivate() {
        return Boolean.TRUE.equals(isDeactivate);
    }

    public void setDeactivate(Boolean deactivate) {
        this.isDeactivate = deactivate;
    }
    public String getCreatedAtFormatted() {
        if (createdAt == null) return "";
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy (hh:mm a)");
        return createdAt.format(fmt);
    }
    @Transient
    public boolean getHasProfile() {
        return profilePath != null && !profilePath.trim().isEmpty();
    }


}
