package com.spring.service;

import java.util.List;

import com.spring.entity.ChannelEntity;
import com.spring.entity.UserEntity;

public interface ChannelService {

    ChannelEntity findById(Integer channelId);

    List<ChannelEntity> myChannels(UserEntity loginUser);

    Integer createChannel(UserEntity loginUser, String name, String description, String profilePath);

    void updateChannel(UserEntity loginUser, Integer channelId, String name, String description, String profilePath);

    void deleteChannel(UserEntity loginUser, Integer channelId);

    String getProfilePath(Integer channelId);

    int deactivateChannel(UserEntity loginUser, Integer channelId, boolean deactivate);
}
