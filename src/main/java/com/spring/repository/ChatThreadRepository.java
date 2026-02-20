package com.spring.repository;

import com.spring.entity.ChatThreadEntity;

public interface ChatThreadRepository {

    ChatThreadEntity find(int userAId, int userBId, int videoKey);

    boolean isClosed(int userAId, int userBId, int videoKey);

    void close(int userAId, int userBId, int videoKey, int closedById);
    
    void open(int userAId, int userBId, int videoKey);

}
