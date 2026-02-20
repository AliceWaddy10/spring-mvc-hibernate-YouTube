package com.spring.service;

import java.util.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.spring.util.TimeAgoUtil;

import com.spring.dto.CommentDto;
import com.spring.dto.NotificationChannelDto;
import com.spring.entity.ChannelEntity;
import com.spring.entity.CommentEntity;
import com.spring.entity.VideoEntity;
import com.spring.repository.ChannelRepository;
import com.spring.repository.CommentRepository;
import com.spring.repository.VideoRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
@Transactional
public class CommentServiceImpl implements CommentService {

    private final CommentRepository commentRepo;
    private final VideoRepository videoRepo;
    private final ChannelRepository channelRepo;

    // ✅ notifications
    private final NotificationService notificationService;

    @Override
    @Transactional(readOnly = true)
    public List<CommentDto> getCommentsByVideo(Integer videoId, Integer currentChannelId) {
        if (videoId == null) return Collections.emptyList();

        List<CommentEntity> list = commentRepo.findByVideoId(videoId);
        if (list == null || list.isEmpty()) return Collections.emptyList();

        Map<Integer, Object[]> reactions =
                commentRepo.reactionSummaryByVideo(videoId, currentChannelId);

        // build dto map
        Map<Integer, CommentDto> map = new LinkedHashMap<>();
        for (CommentEntity e : list) {
            CommentDto d = toDtoBase(e);

            Object[] r = reactions.get(d.getId());
            if (r != null) {
                d.setLikeCount(toLong(r[1]));
                d.setDislikeCount(toLong(r[2]));
                d.setLikedByMe(toInt(r[3]) == 1);
                d.setDislikedByMe(toInt(r[4]) == 1);
            } else {
                d.setLikeCount(0);
                d.setDislikeCount(0);
                d.setLikedByMe(false);
                d.setDislikedByMe(false);
            }

            map.put(d.getId(), d);
        }

        // build tree
        List<CommentDto> roots = new ArrayList<>();
        for (CommentDto d : map.values()) {
            Integer parentId = d.getParentId();
            if (parentId == null) {
                roots.add(d);
            } else {
                CommentDto parent = map.get(parentId);
                if (parent != null) parent.getReplies().add(d);
                else roots.add(d); // orphan fallback
            }
        }

        for (CommentDto root : roots) populateReplyCount(root);
        return roots;
    }

    @Override
    public void addComment(Integer videoId, Integer channelId, String text, Integer parentId) {
        if (videoId == null || channelId == null) return;

        String cleaned = cleanText(text);
        if (cleaned == null) return;

        VideoEntity video = videoRepo.findById(videoId);
        if (video == null) return;

        ChannelEntity actorChannel = channelRepo.findById(channelId);
        if (actorChannel == null) return;

        // build comment entity
        CommentEntity entity = new CommentEntity();
        entity.setVideo(video);
        entity.setChannel(actorChannel);
        entity.setComment(cleaned);

        // parent validation (must belong to same video)
        CommentEntity parent = null;
        if (parentId != null) {
            parent = commentRepo.findById(parentId);
            if (parent != null && parent.getVideo() != null
                    && Objects.equals(parent.getVideo().getId(), videoId)) {
                entity.setParent(parent);
            } else {
                parent = null; // invalid parent => treat as root comment
            }
        }

        Integer newCommentId = commentRepo.save(entity);

        // ✅ Notifications (studio bell)
        if (newCommentId == null) return;

        // actor channel id (from the comment)
        Integer actorChId = actorChannel.getId();
        Integer actorUserId = actorChannel.getUser() != null ? actorChannel.getUser().getId() : null;

        if (parent == null) {
            // ===== root comment =====
            Integer ownerChannelId = (video.getChannel() != null ? video.getChannel().getId() : null);

            // notify only if video has owner channel and actor is not owner
            if (ownerChannelId != null && !Objects.equals(ownerChannelId, actorChId)) {
                NotificationChannelDto dto = new NotificationChannelDto();
                dto.setChannelId(ownerChannelId); // receiver = video owner channel
                dto.setType("COMMENT");
                dto.setActorChannelId(actorChId);
                dto.setActorUserId(actorUserId);
                dto.setVideoId(videoId);
                dto.setCommentId(newCommentId);

                notificationService.pushChannelNotification(dto);
            }
        } else {
            // ===== reply =====
            Integer parentOwnerChannelId = (parent.getChannel() != null ? parent.getChannel().getId() : null);

            // notify only if parent comment belongs to some channel and actor is not same channel
            if (parentOwnerChannelId != null && !Objects.equals(parentOwnerChannelId, actorChId)) {
                NotificationChannelDto dto = new NotificationChannelDto();
                dto.setChannelId(parentOwnerChannelId); // receiver = parent comment owner channel
                dto.setType("REPLY");
                dto.setActorChannelId(actorChId);
                dto.setActorUserId(actorUserId);
                dto.setVideoId(videoId);
                dto.setCommentId(newCommentId);

                notificationService.pushChannelNotification(dto);
            }
        }
    }

    @Override
    public boolean updateComment(Integer commentId, Integer currentChannelId, String newText) {
        if (commentId == null || currentChannelId == null) return false;

        String cleaned = cleanText(newText);
        if (cleaned == null) return false;

        CommentEntity existing = commentRepo.findById(commentId);
        if (existing == null || existing.getChannel() == null) return false;

        if (!Objects.equals(existing.getChannel().getId(), currentChannelId)) return false;

        existing.setComment(cleaned);
        commentRepo.update(existing);
        return true;
    }

    @Override
    public boolean deleteComment(Integer commentId, Integer currentChannelId) {
        if (commentId == null || currentChannelId == null) return false;

        CommentEntity existing = commentRepo.findById(commentId);
        if (existing == null || existing.getChannel() == null) return false;

        if (!Objects.equals(existing.getChannel().getId(), currentChannelId)) return false;

        commentRepo.deleteByIdAndChannel(commentId, currentChannelId);
        return true;
    }

    // ========= helpers =========

    private CommentDto toDtoBase(CommentEntity e) {
        CommentDto d = new CommentDto();
        d.setId(e.getId());
        d.setVideoId(e.getVideo() != null ? e.getVideo().getId() : null);

        d.setChannelId(e.getChannel() != null ? e.getChannel().getId() : null);
        d.setChannelName(e.getChannel() != null ? e.getChannel().getName() : "");
        d.setChannelProfilePath(e.getChannel() != null ? e.getChannel().getProfilePath() : null);

        d.setComment(e.getComment());

        d.setCreatedAt(e.getCreatedAt());
        d.setEditedAt(e.getEditedAt());

        // ✅ time ago (created)
        d.setTimeAgo(TimeAgoUtil.timeAgo(e.getCreatedAt()));

        // ✅ time ago (edited)
        if (e.getEditedAt() != null) {
            d.setEditedTimeAgo(TimeAgoUtil.timeAgo(e.getEditedAt()));
        }

        d.setParentId(e.getParent() != null ? e.getParent().getId() : null);
        d.setReplies(new ArrayList<>());
        return d;
    }


    private void populateReplyCount(CommentDto root) {
        if (root.getReplies() == null) return;
        root.setReplyCount(root.getReplies().size());
        for (CommentDto r : root.getReplies()) populateReplyCount(r);
    }

    private String cleanText(String t) {
        if (t == null) return null;
        String s = t.trim();
        if (s.isBlank()) return null;
        if (s.length() > 2000) s = s.substring(0, 2000);
        return s;
    }

    private long toLong(Object o) {
        if (o == null) return 0L;
        if (o instanceof Number) return ((Number) o).longValue();
        try { return Long.parseLong(String.valueOf(o)); } catch (Exception e) { return 0L; }
    }

    private int toInt(Object o) {
        if (o == null) return 0;
        if (o instanceof Number) return ((Number) o).intValue();
        try { return Integer.parseInt(String.valueOf(o)); } catch (Exception e) { return 0; }
    }
}
