package com.spring.service;

import com.spring.dto.ChannelMini;
import com.spring.dto.NotificationChannelDto;
import com.spring.dto.SubscriptionChannelDto;
import com.spring.entity.ChannelEntity;
import com.spring.entity.SubscriptionEntity;
import com.spring.entity.UserEntity;
import com.spring.repository.SubscriptionRepository;

import lombok.RequiredArgsConstructor;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collections;
import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class SubscriptionServiceImpl implements SubscriptionService {

    private final SessionFactory sessionFactory;

    private final NotificationService notificationService;
    private final SubscriptionRepository subscriptionRepository;

    private Session ss() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    public boolean isSubscribed(int userId, int channelId) {
        Long cnt = (Long) ss().createQuery(
                "select count(s.id) from SubscriptionEntity s " +
                "where s.user.id=:u and s.channel.id=:c"
        )
        .setParameter("u", userId)
        .setParameter("c", channelId)
        .uniqueResult();

        return cnt != null && cnt > 0;
    }

    @Override
    public boolean toggle(int userId, int channelId) {
        return toggle(userId, channelId, null);
    }

    @Override
    public boolean toggle(int userId, int channelId, Integer actorChannelId) {
        if (isOwner(userId, channelId)) return false;

        if (isSubscribed(userId, channelId)) {
            unsubscribe(userId, channelId);
            return false;
        } else {
            subscribe(userId, channelId, actorChannelId);
            return true;
        }
    }

    @Override
    public void subscribe(int userId, int channelId) {
        subscribe(userId, channelId, null);
    }

    @Override
    public void subscribe(int userId, int channelId, Integer actorChannelId) {
        if (isOwner(userId, channelId)) return;
        if (isSubscribed(userId, channelId)) return;

        UserEntity user = ss().get(UserEntity.class, userId);
        ChannelEntity channel = ss().get(ChannelEntity.class, channelId);
        if (user == null || channel == null) return;

        SubscriptionEntity s = new SubscriptionEntity();
        s.setUser(user);
        s.setChannel(channel);
        ss().save(s);

        NotificationChannelDto dto = new NotificationChannelDto();
        dto.setChannelId(channelId);
        dto.setType("SUBSCRIBE");
        dto.setActorUserId(userId);
        dto.setActorChannelId(actorChannelId);
        dto.setVideoId(null);
        dto.setCommentId(null);

        notificationService.pushChannelNotification(dto);
    }

    @Override
    public void unsubscribe(int userId, int channelId) {
        ss().createQuery(
            "delete from SubscriptionEntity s where s.user.id=:u and s.channel.id=:c"
        )
        .setParameter("u", userId)
        .setParameter("c", channelId)
        .executeUpdate();
    }
    
    @Override
    public long countSubscriptions(int userId) {
        Long cnt = (Long) ss().createQuery(
                "select count(s.id) from SubscriptionEntity s where s.user.id=:u"
        )
        .setParameter("u", userId)
        .uniqueResult();

        return cnt == null ? 0L : cnt;
    }

    @Override
    public List<ChannelMini> listSubscribedChannels(int userId) {
        return listSubscribedChannelsLimit(userId, 0);
    }

    @Override
    public List<ChannelMini> listSubscribedChannelsLimit(int userId, int limit) {
        if (userId <= 0) return Collections.emptyList();

        String hql =
            "select new com.spring.dto.ChannelMini(" +
            " c.id, c.name, " +
            " (case when c.profilePath is not null and c.profilePath<>'' then true else false end), " +
            " c.isDeactivate, c.createdAt, c.description " +
            ") " +
            "from SubscriptionEntity s " +
            "join s.channel c " +
            "where s.user.id=:u " +
            "order by s.createdAt desc";

        var q = ss().createQuery(hql, ChannelMini.class)
                .setParameter("u", userId);

        if (limit > 0) q.setMaxResults(limit);

        return q.getResultList();
    }

    private boolean isOwner(int userId, int channelId) {
        ChannelEntity channel = ss().get(ChannelEntity.class, channelId);
        if (channel == null || channel.getUser() == null) return false;
        return channel.getUser().getId() != null && channel.getUser().getId() == userId;
    }

    // ✅ ONLY THIS method for "All subscriptions" page (with sorting)
    @Override
    @Transactional(readOnly = true)
    public List<SubscriptionChannelDto> listSubscribedChannelsFull(int userId, String sort) {
        return subscriptionRepository.findSubscribedChannelsFull(userId, sort);
    }
    @Override
    public void updateNotificationLevel(Integer userId,
                                        Integer channelId,
                                        String level) {
        subscriptionRepository.updateNotificationLevel(userId, channelId, level);
    }
    @Override
    public int countSubscribersByChannel(int channelId) {
        return subscriptionRepository.countSubscribersByChannel(channelId);
    }

    

}
