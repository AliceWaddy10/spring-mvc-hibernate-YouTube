package com.spring.repository;

import java.util.List;

import com.spring.dto.ChannelMini;
import com.spring.dto.SubscriptionChannelDto;
import com.spring.entity.SubscriptionEntity;

public interface SubscriptionRepository {

	SubscriptionEntity findByUserAndChannel(int userId, int channelId);

    boolean existsByUserAndChannel(int userId, int channelId);

    void save(SubscriptionEntity sub);

    void delete(SubscriptionEntity sub);

    void deleteByUserAndChannel(int userId, int channelId);

    long countByUser(int userId);
    
    int countSubscribersByChannel(int channelId);

    List<ChannelMini> findSubscribedChannelMini(int userId);

    List<ChannelMini> findSubscribedChannelMiniLimit(int userId, int limit);

    List<SubscriptionChannelDto> findSubscribedChannelsFull(int userId, String sort);

    void updateNotificationLevel(int userId, int channelId, String level);

    String findNotificationLevel(int userId, int channelId);

    List<SubscriptionEntity> findSubscribersForNotify(int channelId);
    
}
