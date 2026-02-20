package com.spring.service;

import java.util.Collections;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.dto.ChannelMini;
import com.spring.entity.UserEntity;
import com.spring.repository.ChannelRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class CurrentChannelServiceImpl implements CurrentChannelService {

    private final ChannelRepository channelRepo;

    @Override
    @Transactional(readOnly = true)
    public ChannelMini resolveCurrentChannel(UserEntity loginUser, Integer currentChannelId) {

        if (loginUser == null || loginUser.getId() == null) return null;

        ChannelMini current = null;

        if (currentChannelId != null) {
            current = channelRepo.findMiniByIdAndUserId(currentChannelId, loginUser.getId());

        }

        if (current == null) {
            List<ChannelMini> list = channelRepo.findMiniByUserId(loginUser.getId());
            if (list != null && !list.isEmpty()) {

                ChannelMini firstActive = null;
                for (ChannelMini c : list) {
                    if (c != null && !Boolean.TRUE.equals(c.getDeactivate())) {
                        firstActive = c;
                        break;
                    }
                }

                current = (firstActive != null) ? firstActive : list.get(0);
            }
        }

        return current;
    }


    @Override
    @Transactional(readOnly = true)
    public List<ChannelMini> myChannelsMini(UserEntity loginUser) {
        if (loginUser == null || loginUser.getId() == null) return Collections.emptyList();
        return channelRepo.findMiniByUserId(loginUser.getId());
    }
}
