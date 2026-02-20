package com.spring.service;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.dto.AdminChatDto;
import com.spring.dto.MessageDto;
import com.spring.entity.MessageEntity;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;
import com.spring.repository.ChatThreadRepository;
import com.spring.repository.MessageRepository;
import com.spring.repository.UserRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
@Transactional
public class MessageServiceImpl implements MessageService {

    private final SessionFactory sessionFactory;
    private final MessageRepository messageRepository;
    private final UserRepository userRepository;

    private Session ss() { return sessionFactory.getCurrentSession(); }

    private final ChatThreadRepository chatThreadRepository;

    private int videoKey(Integer videoId) { return (videoId == null) ? 0 : videoId.intValue(); }
    private int userA(int u1, int u2) { return Math.min(u1, u2); }
    private int userB(int u1, int u2) { return Math.max(u1, u2); }

    @Override
    @Transactional(readOnly = true)
    public boolean isThreadClosed(int userId, int otherUserId, Integer videoId) {
        int a = userA(userId, otherUserId);
        int b = userB(userId, otherUserId);
        return chatThreadRepository.isClosed(a, b, videoKey(videoId));
    }

    @Override
    public void closeThread(int adminId, int otherUserId, Integer videoId) {
        int a = userA(adminId, otherUserId);
        int b = userB(adminId, otherUserId);
        chatThreadRepository.close(a, b, videoKey(videoId), adminId);
    }
    
    @Override
    public void send(int senderId, int receiverId, Integer videoId, String subject, String body) {

        UserEntity sender = userRepository.findById(senderId);
        UserEntity receiver = userRepository.findById(receiverId);

        if (sender == null || receiver == null) {
            throw new IllegalStateException("Cannot send message.");
        }

        boolean senderBanned = Boolean.TRUE.equals(sender.getIsBan()) || Boolean.TRUE.equals(sender.getIsDeactivate());

        // role.id=1 is Admin (same as your contact-admin query)
        boolean receiverIsAdmin = receiver.getRole() != null && receiver.getRole().getId() == 1;

        // ✅ banned user can message ONLY admin
        if (senderBanned && !receiverIsAdmin) {
            throw new IllegalStateException("Cannot send message.");
        }

        // ✅ if admin clicked Finish => thread is closed
        boolean threadClosed = isThreadClosed(senderId, receiverId, videoId);
        if (threadClosed) {
            // allow only admin to send after finish (user cannot reply)
            boolean senderIsAdmin = sender.getRole() != null && sender.getRole().getId() == 1;
            if (!senderIsAdmin) {
                throw new IllegalStateException("Cannot send message.");
            }
        }

        // ✅ SAVE message
        MessageEntity m = new MessageEntity();
        m.setSender(sender);
        m.setReceiver(receiver);
        m.setSubject(subject);
        m.setBody(body);
        m.setRead(false);

        if (videoId != null) {
            VideoEntity v = ss().get(VideoEntity.class, videoId);
            m.setVideo(v);
        }

        messageRepository.save(m);
    }



    @Override
    public List<MessageDto> inbox(int userId) {
        return messageRepository.inbox(userId, 80);
    }

    @Override
    @Transactional(readOnly = true)
    public List<AdminChatDto> conversations(int userId) {
        // Recent messages (both directions) -> group by (otherUserId + videoId)
        List<MessageDto> recent = messageRepository.recentRelated(userId, 400);

        // keep order by latest message (recent is desc)
        Map<String, AdminChatDto> grouped = new LinkedHashMap<>();

        for (MessageDto m : recent) {
            if (m == null) continue;

            Integer otherId;
            String otherName;

            if (Objects.equals(m.getSenderId(), userId)) {
                otherId = m.getReceiverId();
                otherName = m.getReceiverName();
            } else {
                otherId = m.getSenderId();
                otherName = m.getSenderName();
            }
            if (otherId == null) continue;

            Integer vid = m.getVideoId();
            String key = otherId + "::" + (vid == null ? "null" : vid.toString());

            if (!grouped.containsKey(key)) {
                AdminChatDto c = new AdminChatDto();
                c.setOtherUserId(otherId);
                c.setOtherUserName(cleanName(otherName));
                c.setVideoId(vid);
                c.setVideoTitle(m.getVideoTitle());
                c.setLastMessage(trimOneLine(m.getBody()));
                c.setLastAt(m.getCreatedAt());

                // unread count only counts messages SENT TO ME
                int unread = messageRepository.countUnreadThread(userId, otherId, vid);
                c.setUnreadCount(unread);

                grouped.put(key, c);
            }
        }

        return new ArrayList<>(grouped.values());
    }

    private String cleanName(String n) {
        if (n == null) return "User";
        String x = n.trim().replaceAll("\\s+", " ");
        return x.isEmpty() ? "User" : x;
    }

    private String trimOneLine(String s) {
        if (s == null) return "";
        String x = s.replace("\r", " ").replace("\n", " ").trim();
        x = x.replaceAll("\\s+", " ");
        return x.length() > 60 ? x.substring(0, 60) + "…" : x;
    }

    @Override
    public List<MessageDto> thread(int userId, int otherUserId, Integer videoId) {
        return messageRepository.thread(userId, otherUserId, videoId);
    }

    @Override
    public int unreadCount(int userId) {
        return messageRepository.countUnread(userId);
    }

    @Override
    public void markThreadRead(int userId, int otherUserId, Integer videoId) {
        messageRepository.markThreadRead(userId, otherUserId, videoId);
    }
    @Override
    public int clearInbox(int userId) {
        return messageRepository.deleteInbox(userId);
    }

   

}
