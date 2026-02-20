package com.spring.dto;

import java.time.LocalDateTime;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class SubscriptionChannelDto {

    private Integer channelId;
    private String channelName;
    private String username;
    private String description;
    private String profilePath;

    private Long subscriberCount;
    private LocalDateTime lastVideoAt;

    // ✅ NEW
    private String notificationLevel; // ALL / PERSONALIZED / NONE

    /* =====================================================
       Existing constructors (KEEP – backward compatible)
       ===================================================== */

    // relevant / az (OLD)
    public SubscriptionChannelDto(Integer channelId,
                                  String channelName,
                                  String username,
                                  String description,
                                  String profilePath,
                                  Long subscriberCount) {
        this.channelId = channelId;
        this.channelName = channelName;
        this.username = username;
        this.description = description;
        this.profilePath = profilePath;
        this.subscriberCount = subscriberCount;
        this.notificationLevel = "ALL";
    }

    // activity (OLD)
    public SubscriptionChannelDto(Integer channelId,
                                  String channelName,
                                  String username,
                                  String description,
                                  String profilePath,
                                  Long subscriberCount,
                                  LocalDateTime lastVideoAt) {
        this(channelId, channelName, username, description, profilePath, subscriberCount);
        this.lastVideoAt = lastVideoAt;
    }

    /* =====================================================
       ✅ NEW constructors (MATCH your updated HQL)
       ===================================================== */

    // relevant / az (NEW with notification level)
    public SubscriptionChannelDto(Integer channelId,
                                  String channelName,
                                  String username,
                                  String description,
                                  String profilePath,
                                  Long subscriberCount,
                                  String notificationLevel) {
        this.channelId = channelId;
        this.channelName = channelName;
        this.username = username;
        this.description = description;
        this.profilePath = profilePath;
        this.subscriberCount = subscriberCount;
        this.notificationLevel =
                (notificationLevel == null || notificationLevel.isBlank())
                        ? "ALL"
                        : notificationLevel;
    }

    // activity (NEW with notification level)
    public SubscriptionChannelDto(Integer channelId,
                                  String channelName,
                                  String username,
                                  String description,
                                  String profilePath,
                                  Long subscriberCount,
                                  LocalDateTime lastVideoAt,
                                  String notificationLevel) {
        this(channelId, channelName, username, description, profilePath, subscriberCount, notificationLevel);
        this.lastVideoAt = lastVideoAt;
    }
}
