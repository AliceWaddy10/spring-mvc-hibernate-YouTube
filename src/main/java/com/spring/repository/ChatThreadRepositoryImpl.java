package com.spring.repository;

import java.time.LocalDateTime;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;

import com.spring.entity.ChatThreadEntity;

import lombok.RequiredArgsConstructor;

@Repository
@RequiredArgsConstructor
public class ChatThreadRepositoryImpl implements ChatThreadRepository {

    private final SessionFactory sessionFactory;

    private Session ss() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    public ChatThreadEntity find(int userAId, int userBId, int videoKey) {
        String hql =
            "from ChatThreadEntity t " +
            "where t.userAId=:a and t.userBId=:b and t.videoKey=:vk";

        return ss().createQuery(hql, ChatThreadEntity.class)
                .setParameter("a", userAId)
                .setParameter("b", userBId)
                .setParameter("vk", videoKey)
                .setMaxResults(1)
                .uniqueResult();
    }

    @Override
    public boolean isClosed(int userAId, int userBId, int videoKey) {
        ChatThreadEntity t = find(userAId, userBId, videoKey);
        return t != null && t.isClosed();
    }

    @Override
    public void close(int userAId, int userBId, int videoKey, int closedById) {
        ChatThreadEntity t = find(userAId, userBId, videoKey);

        if (t == null) {
            t = new ChatThreadEntity();
            t.setUserAId(userAId);
            t.setUserBId(userBId);
            t.setVideoKey(videoKey);
        }

        t.setClosed(true);
        t.setClosedByI       d(closedById);
        t.setClosedAt(LocalDateTime.now());

        ss().saveOrUpdate(t);
    }
    
    @Override
    public void open(int userAId, int userBId, int videoKey) {
        ChatThreadEntity t = find(userAId, userBId, videoKey);
        if (t == null) return;

        t.setClosed(false);
        t.setClosedById(null);
        t.setClosedAt(null);
        ss().saveOrUpdate(t);
    }

}
