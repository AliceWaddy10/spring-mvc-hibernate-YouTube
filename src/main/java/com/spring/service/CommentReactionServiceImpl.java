package com.spring.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.dto.NotificationChannelDto;
import com.spring.entity.ChannelEntity;
import com.spring.entity.CommentEntity;
import com.spring.repository.ChannelRepository;
import com.spring.repository.CommentReactionRepository;
import com.spring.repository.CommentRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
@Transactional
public class CommentReactionServiceImpl implements CommentReactionService {

    private final CommentReactionRepository reactionRepo;

    // ✅ NEW
    private final CommentRepository commentRepo;
    private final ChannelRepository channelRepo;
    private final NotificationService notificationService;

    @Override
    public void react(Integer commentId, Integer currentChannelId, String action) {
        if (commentId == null || currentChannelId == null) return;

        if ("remove".equalsIgnoreCase(action)) {
            reactionRepo.removeReaction(commentId, currentChannelId);
            return;
        }

        // dislike / unlike -> store dislike (no notification)
        if ("dislike".equalsIgnoreCase(action) || "unlike".equalsIgnoreCase(action)) {
            reactionRepo.setReaction(commentId, currentChannelId, true); // true = dislike
            return;
        }

        // default: like -> store like and notify comment owner
        reactionRepo.setReaction(commentId, currentChannelId, false); // false = like

        CommentEntity comment = commentRepo.findById(commentId);
        if (comment == null || comment.getChannel() == null || comment.getChannel().getId() == null) return;

        if (comment.getChannel().getId().equals(currentChannelId)) return; // don't notify self

        ChannelEntity actorChannel = channelRepo.findById(currentChannelId);

        NotificationChannelDto dto = new NotificationChannelDto();
        dto.setChannelId(comment.getChannel().getId()); // receiver = comment owner channel
        dto.setType("COMMENT_LIKE");
        dto.setActorChannelId(currentChannelId);
        dto.setActorUserId(actorChannel != null && actorChannel.getUser() != null ? actorChannel.getUser().getId() : null);
        dto.setVideoId(comment.getVideo() != null ? comment.getVideo().getId() : null);
        dto.setCommentId(commentId);

        notificationService.pushChannelNotification(dto);
    }
}
