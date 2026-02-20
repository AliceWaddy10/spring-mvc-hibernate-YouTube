package com.spring.service;

import java.util.List;
import com.spring.dto.ChannelMini;
import com.spring.dto.SubscriptionChannelDto;

public interface SubscriptionService {

    boolean isSubscribed(int userId, int channelId);

  
    boolean toggle(int userId, int channelId);

    //(for channel notification: SUBSCRIBE)
    boolean toggle(int userId, int channelId, Integer actorChannelId);

 
    void subscribe(int userId, int channelId);

    // (for channel notification: SUBSCRIBE)
    void subscribe(int userId, int channelId, Integer actorChannelId);

    void unsubscribe(int userId, int channelId);

    long countSubscriptions(int userId);
    int countSubscribersByChannel(int channelId);

    List<ChannelMini> listSubscribedChannels(int userId);

    List<ChannelMini> listSubscribedChannelsLimit(int userId, int limit);
    List<SubscriptionChannelDto> listSubscribedChannelsFull(int userId, String sort);
    void updateNotificationLevel(Integer userId, Integer channelId, String level);

}
