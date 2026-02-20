package com.spring.entity;

import java.io.Serializable;
import javax.persistence.*;
import lombok.*;

@Embeddable
@Getter @Setter
@NoArgsConstructor 
@AllArgsConstructor
@EqualsAndHashCode
public class VideoReactionId implements Serializable {
    private Integer userUserId; // matches ERD column: user_user_id
    private Integer videoId;
}
