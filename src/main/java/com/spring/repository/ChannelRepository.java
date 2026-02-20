package com.spring.repository;

import java.util.List;
import com.spring.dto.ChannelMini;
import com.spring.entity.ChannelEntity;

public interface ChannelRepository {
    Integer create(ChannelEntity channel);
    void update(ChannelEntity channel);
    void delete(ChannelEntity channel);

    ChannelEntity findById(Integer id);

    List<ChannelEntity> findByUserId(Integer userId);
    long countByUserId(Integer userId);
    ChannelEntity findByIdAndUserId(Integer channelId, Integer userId);

    ChannelMini findMiniByIdAndUserId(Integer channelId, Integer userId);
    List<ChannelMini> findMiniByUserId(Integer userId);

    int updateDeactivateByOwner(Integer channelId, Integer ownerUserId, boolean deactivate);

    int activateAllByUser(Integer ownerUserId);
}
