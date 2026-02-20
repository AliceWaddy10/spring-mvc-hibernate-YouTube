package com.spring.dto;

import java.time.LocalDateTime;

import com.spring.entity.ReportEntity;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class ReportDto {
    private Integer id;

    private Integer reporterUserId;
    private String reporterName;

    private String targetType; // VIDEO/CHANNEL/USER
    private Integer targetId;   // videoId or channelId or userId

    private String reason;
    private String details;

    private String status; // OPEN/REVIEWED/RESOLVED
    private boolean read;
    private LocalDateTime createdAt;

    // for admin display links
    private String targetTitle; // video title or channel name or user name

    // only for VIDEO reports (used by admin ban/unban switch)
    private boolean videoBanned;

    public static ReportDto from(ReportEntity r) {
        ReportDto d = new ReportDto();
        d.setId(r.getId());
        if (r.getReporter() != null) {
            d.setReporterUserId(r.getReporter().getId());
            d.setReporterName(
                r.getReporter().getUsername() != null ? r.getReporter().getUsername()
                : (r.getReporter().getEmail() != null ? r.getReporter().getEmail() : "User")
            );
        }
        d.setTargetType(r.getTargetType().name());
        d.setReason(r.getReason());
        d.setDetails(r.getDetails());
        d.setStatus(r.getStatus().name());
        d.setRead(r.isRead());
        d.setCreatedAt(r.getCreatedAt());

        if (r.getVideo() != null) {
            d.setTargetId(r.getVideo().getId());
            d.setTargetTitle(r.getVideo().getTitle());

            Boolean b = r.getVideo().getIsBanned();
            d.setVideoBanned(b != null && b);
        } else if (r.getChannel() != null) {
            d.setTargetId(r.getChannel().getId());
            d.setTargetTitle(r.getChannel().getName());
        } else if (r.getTargetUser() != null) {
            d.setTargetId(r.getTargetUser().getId());
            d.setTargetTitle(r.getTargetUser().getUsername());
        }
        return d;
    }
}
