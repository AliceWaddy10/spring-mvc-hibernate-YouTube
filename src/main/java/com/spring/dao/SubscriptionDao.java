package com.spring.dao;

import com.spring.dto.ChannelMini;
import com.spring.entity.SubscriptionEntity;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;

import javax.transaction.Transactional;
import java.util.List;

@Repository
@Transactional
public class SubscriptionDao {

    private final SessionFactory sf;

    public SubscriptionDao(SessionFactory sf) {
        this.sf = sf;
    }

    public boolean exists(Integer userId, Integer channelId) {
        Long cnt = (Long) sf.getCurrentSession()
                .createQuery("select count(s.id) from SubscriptionEntity s where s.user.id=:u and s.channel.id=:c")
                .setParameter("u", userId)
                .setParameter("c", channelId)
                .uniqueResult();
        return cnt != null && cnt > 0;
    }

    public void add(Integer userId, Integer channelId) {
        // prevent duplicates
        if (exists(userId, channelId)) return;

        SubscriptionEntity s = new SubscriptionEntity();
        s.setUser(sf.getCurrentSession().get(com.spring.entity.UserEntity.class, userId));
        s.setChannel(sf.getCurrentSession().get(com.spring.entity.ChannelEntity.class, channelId));
        sf.getCurrentSession().save(s);
    }

    public void delete(Integer userId, Integer channelId) {
        sf.getCurrentSession()
          .createQuery("delete from SubscriptionEntity s where s.user.id=:u and s.channel.id=:c")
          .setParameter("u", userId)
          .setParameter("c", channelId)
          .executeUpdate();
    }

    public List<ChannelMini> findSubscribedChannelsMini(Integer userId) {
        return sf.getCurrentSession()
                .createQuery(
                    "select new com.spring.dto.ChannelMini(" +
                    " c.id, c.name, " +
                    " (case when c.profilePath is not null and c.profilePath<>'' then true else false end), " +
                    " c.isDeactivate, c.createdAt, c.description " +
                    ") " +
                    "from SubscriptionEntity s " +
                    "join s.channel c " +
                    "where s.user.id=:u " +
                    "order by s.createdAt desc",
                    ChannelMini.class
                )
                .setParameter("u", userId)
                .getResultList();
    }
}
