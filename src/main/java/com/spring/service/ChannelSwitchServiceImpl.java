package com.spring.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.dto.ChannelMini;
import com.spring.entity.UserEntity;
import com.spring.repository.ChannelRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class ChannelSwitchServiceImpl implements ChannelSwitchService {

    private final ChannelRepository channelRepo;

    @Override
    @Transactional(readOnly = true)
    public boolean isOwnedChannel(UserEntity loginUser, Integer channelId) {

        if (loginUser == null || loginUser.getId() == null || channelId == null) return false;

        ChannelMini owned = channelRepo.findMiniByIdAndUserId(channelId, loginUser.getId());
        return owned != null;
    }
}
