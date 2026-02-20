package com.spring.service;

import java.util.List;

import com.spring.dto.ChannelMini;
import com.spring.entity.UserEntity;

public interface CurrentChannelService {

    ChannelMini resolveCurrentChannel(UserEntity loginUser, Integer currentChannelId);

    List<ChannelMini> myChannelsMini(UserEntity loginUser);
}
