package com.spring.dto;

import lombok.*;
import java.time.LocalDateTime;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@ToString
public class ChannelMini {
    private Integer id;
    private String name;
    private boolean hasProfile;

    // keep as Boolean or boolean — either works
    private Boolean deactivate;
    private LocalDateTime createdAt;
    private String description;
    
    // needed by findMiniByIdAndUserId (3 params)
    public ChannelMini(Integer id, String name, boolean hasProfile) {
        this.id = id;
        this.name = name;
        this.hasProfile = hasProfile;
    }
}
