package com.spring.repository;

import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;

import com.spring.dto.MessageDto;
import com.spring.entity.MessageEntity;

import lombok.RequiredArgsConstructor;

@Repository
@RequiredArgsConstructor
public class MessageRepositoryImpl implements MessageRepository {

    private final SessionFactory sessionFactory;

    private Session ss() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    public void save(MessageEntity m) {
        ss().save(m);
    }

    @Override
    public List<MessageDto> inbox(int userId, int limit) {
        String hql =
            "select new com.spring.dto.MessageDto(" +
            " m.id, s.id, concat(coalesce(s.firstName,''),' ',coalesce(s.lastName,''))," +
            " r.id, concat(coalesce(r.firstName,''),' ',coalesce(r.lastName,''))," +
            " v.id, v.title, m.subject, m.body, m.isRead, m.createdAt" +
            ") " +
            "from MessageEntity m " +
            "join m.sender s " +
            "join m.receiver r " +
            "left join m.video v " +
            "where r.id = :uid " +
            "order by m.createdAt desc";

        return ss().createQuery(hql, MessageDto.class)
                .setParameter("uid", userId)
                .setMaxResults(limit)
                .list();
    }

    @Override
    public List<MessageDto> recentRelated(int userId, int limit) {
        String hql =
            "select new com.spring.dto.MessageDto(" +
            " m.id, s.id, concat(coalesce(s.firstName,''),' ',coalesce(s.lastName,''))," +
            " r.id, concat(coalesce(r.firstName,''),' ',coalesce(r.lastName,''))," +
            " v.id, v.title, m.subject, m.body, m.isRead, m.createdAt" +
            ") " +
            "from MessageEntity m " +
            "join m.sender s " +
            "join m.receiver r " +
            "left join m.video v " +
            "where (s.id=:uid or r.id=:uid) " +
            "order by m.createdAt desc";

        return ss().createQuery(hql, MessageDto.class)
                .setParameter("uid", userId)
                .setMaxResults(limit)
                .list();
    }

    @Override
    public List<MessageDto> thread(int userId, int otherUserId, Integer videoId) {
        String base =
            "select new com.spring.dto.MessageDto(" +
            " m.id, s.id, concat(coalesce(s.firstName,''),' ',coalesce(s.lastName,''))," +
            " r.id, concat(coalesce(r.firstName,''),' ',coalesce(r.lastName,''))," +
            " v.id, v.title, m.subject, m.body, m.isRead, m.createdAt" +
            ") " +
            "from MessageEntity m " +
            "join m.sender s " +
            "join m.receiver r " +
            "left join m.video v " +
            "where ( (s.id=:me and r.id=:other) or (s.id=:other and r.id=:me) ) ";

        if (videoId != null) {
            base += " and v.id = :vid ";
        }

        base += " order by m.createdAt asc";

        var q = ss().createQuery(base, MessageDto.class)
                .setParameter("me", userId)
                .setParameter("other", otherUserId);

        if (videoId != null) q.setParameter("vid", videoId);

        return q.list();
    }

    @Override
    public int countUnread(int userId) {
        Long cnt = ss().createQuery(
                "select count(m.id) from MessageEntity m " +
                "where m.receiver.id=:uid and m.isRead=false",
                Long.class
        ).setParameter("uid", userId).uniqueResult();

        return cnt == null ? 0 : cnt.intValue();
    }

    @Override
    public int countUnreadThread(int userId, int otherUserId, Integer videoId) {
        String hql =
            "select count(m.id) from MessageEntity m " +
            "where m.receiver.id=:me and m.sender.id=:other and m.isRead=false";

        if (videoId != null) {
            hql += " and m.video.id=:vid";
        } else {
            hql += " and m.video is null";
        }

        var q = ss().createQuery(hql, Long.class)
                .setParameter("me", userId)
                .setParameter("other", otherUserId);

        if (videoId != null) q.setParameter("vid", videoId);

        Long cnt = q.uniqueResult();
        return cnt == null ? 0 : cnt.intValue();
    }

    @Override
    public void markThreadRead(int userId, int otherUserId, Integer videoId) {
        String hql =
            "update MessageEntity m set m.isRead=true " +
            "where m.receiver.id=:me and m.sender.id=:other ";

        if (videoId != null) hql += " and m.video.id=:vid ";

        var q = ss().createQuery(hql)
                .setParameter("me", userId)
                .setParameter("other", otherUserId);

        if (videoId != null) q.setParameter("vid", videoId);

        q.executeUpdate();
    }
    
    @Override
    public int deleteInbox(int userId) {
        return ss().createQuery(
                "delete from MessageEntity m where m.receiver.id = :uid"
        ).setParameter("uid", userId)
         .executeUpdate();
    }

}
