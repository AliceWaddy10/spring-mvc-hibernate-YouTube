package com.spring.entity;

import java.time.LocalDateTime;
import java.sql.Timestamp;
import java.util.Date;

import javax.persistence.*;

import lombok.Getter;
import lombok.Setter;

@Entity
@Setter
@Getter
@Table(name = "users")
public class UserEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "role_id", nullable = false)
    private RoleEntity role;

    // ✅ VARCHAR path
    @Column(name = "profile_path", length = 500)
    private String profilePath;

    @Column(length = 45, nullable = false, unique = true)
    private String username;

    @Column(length = 45, nullable = false, unique = true)
    private String email;

    @Column(length = 45, nullable = false)
    private String password;

    @Transient
    private String confirmPassword;
    
    @Column(name = "first_name", length = 45)
    private String firstName;

    @Column(name = "last_name", length = 45)
    private String lastName;

    @Column(name = "create_at")
    private LocalDateTime createAt;

    @Column(name = "is_ban")
    private Boolean isBan;

    @Column(name = "is_deactivate")
    private Boolean isDeactivate;

    // ✅ helper for JSP <fmt:formatDate> (needs java.util.Date)
    @Transient
    public Date getCreateAtDate() {
        return createAt == null ? null : Timestamp.valueOf(createAt);
    }

    @PrePersist
    protected void onCreate() {
        if (createAt == null) createAt = LocalDateTime.now();
        if (isBan == null) isBan = false;
        if (isDeactivate == null) isDeactivate = false;
    }
    
    
}
