package com.spring.repository;

import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;

import com.spring.dto.ChannelMini;
import com.spring.entity.ChannelEntity;

import lombok.RequiredArgsConstructor;

@Repository
@RequiredArgsConstructor
public class ChannelRepositoryImpl implements ChannelRepository {

    private final SessionFactory sessionFactory;

    private Session s() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    public Integer create(ChannelEntity channel) {
        return (Integer) s().save(channel);
    }

    @Override
    public void update(ChannelEntity channel) {
        s().update(channel);
    }

    @Override
    public void delete(ChannelEntity channel) {
        s().delete(channel);
    }

    @Override
    public ChannelEntity findById(Integer id) {
        if (id == null) return null;
        return s().get(ChannelEntity.class, id);
    }

    @Override
    public List<ChannelEntity> findByUserId(Integer userId) {
        return s().createQuery(
                "select c from ChannelEntity c " +
                "where c.user.id = :uid " +
                "order by c.createdAt desc",
                ChannelEntity.class
        ).setParameter("uid", userId).list();
    }

    @Override
    public long countByUserId(Integer userId) {
        Long count = s().createQuery(
                "select count(c.id) from ChannelEntity c where c.user.id = :uid",
                Long.class
        ).setParameter("uid", userId).uniqueResult();
        return count == null ? 0 : count;
    }

    @Override
    public ChannelEntity findByIdAndUserId(Integer channelId, Integer userId) {
        if (channelId == null || userId == null) return null;

        return s().createQuery(
                "select c from ChannelEntity c " +
                "where c.id = :cid and c.user.id = :uid",
                ChannelEntity.class
        ).setParameter("cid", channelId)
         .setParameter("uid", userId)
         .uniqueResult();
    }

    @Override
    public ChannelMini findMiniByIdAndUserId(Integer channelId, Integer userId) {
        if (channelId == null || userId == null) return null;

        Object[] row = s().createQuery(
                "select c.id, c.name, " +
                "case when c.profilePath is not null and c.profilePath <> '' then true else false end, " +
                "c.isDeactivate " +
                "from ChannelEntity c " +
                "where c.id = :cid and c.user.id = :uid",
                Object[].class
        ).setParameter("cid", channelId)
         .setParameter("uid", userId)
         .uniqueResult();

        if (row == null) return null;

        ChannelMini mini = new ChannelMini();
        mini.setId((Integer) row[0]);
        mini.setName((String) row[1]);
        mini.setHasProfile(row[2] != null && (Boolean) row[2]);
        mini.setDeactivate((Boolean) row[3]);
        return mini;
    }

    @Override
    public List<ChannelMini> findMiniByUserId(Integer userId) {
        return s().createQuery(
                "select new com.spring.dto.ChannelMini(" +
                    "c.id, " +
                    "c.name, " +
                    "case when c.profilePath is not null and c.profilePath <> '' then true else false end, " +
                    "c.isDeactivate, " +
                    "c.createdAt, " +
                    "c.description" +
                ") " +
                "from ChannelEntity c " +
                "where c.user.id = :uid " +
                "order by c.createdAt desc",
                ChannelMini.class
        ).setParameter("uid", userId)
         .list();
    }

    // ✅ NEW
    @Override
    public int updateDeactivateByOwner(Integer channelId, Integer ownerUserId, boolean deactivate) {
        if (channelId == null || ownerUserId == null) return 0;

        return s().createQuery(
                "update ChannelEntity c set c.isDeactivate = :d " +
                "where c.id = :cid and c.user.id = :uid"
        )
        .setParameter("d", deactivate)
        .setParameter("cid", channelId)
        .setParameter("uid", ownerUserId)
        .executeUpdate();
    }

    @Override
    public int activateAllByUser(Integer ownerUserId) {
        if (ownerUserId == null) return 0;

        return s()
            .createQuery("update ChannelEntity c set c.isDeactivate = false where c.user.id = :uid")
            .setParameter("uid", ownerUserId)
            .executeUpdate();
    }

}
