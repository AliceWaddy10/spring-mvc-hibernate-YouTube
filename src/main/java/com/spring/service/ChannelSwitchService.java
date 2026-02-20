package com.spring.service;

import com.spring.entity.UserEntity;

public interface ChannelSwitchService {
    boolean isOwnedChannel(UserEntity loginUser, Integer channelId);
}
