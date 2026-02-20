package com.spring.entity;

import java.io.Serializable;

import javax.persistence.Embeddable;

import lombok.*;

@Embeddable
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode
public class CommentReactionId implements Serializable {

    private static final long serialVersionUID = 1L;

    private Integer commentId;
    private Integer channelId;
}
