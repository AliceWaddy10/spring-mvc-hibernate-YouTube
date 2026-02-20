package com.spring.entity;

import javax.persistence.*;

import lombok.*;

@Entity
@Table(name = "comment_reaction")
@Getter
@Setter
public class CommentReactionEntity {

    @EmbeddedId
    private CommentReactionId id;

    // comment_reaction.comment_id -> comment.id
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @MapsId("commentId")
    @JoinColumn(name = "comment_id", nullable = false)
    @ToString.Exclude
    private CommentEntity comment;

    // comment_reaction.channel_id -> channel.id
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @MapsId("channelId")
    @JoinColumn(name = "channel_id", nullable = false)
    @ToString.Exclude
    private ChannelEntity channel;

    // false = like, true = dislike
    @Column(name = "reaction", nullable = false)
    private Boolean reaction;
}
