package com.spring.service;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.entity.ChannelEntity;
import com.spring.entity.UserEntity;
import com.spring.repository.ChannelRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class ChannelServiceImpl implements ChannelService {

    private static final int ROLE_USER_ID = 2;
    private static final int CHANNEL_LIMIT = 2;

    private final ChannelRepository channelRepo;

    private void requireLogin(UserEntity user) {
        if (user == null || user.getId() == null) {
            throw new RuntimeException("Please login first.");
        }
    }

    private void requireRoleUser(UserEntity user) {
        if (user.getRole() == null || user.getRole().getId() == null || user.getRole().getId() != ROLE_USER_ID) {
            throw new RuntimeException("Only normal users (role=2) can create channels.");
        }
    }

    @Override
    @Transactional(readOnly = true)
    public ChannelEntity findById(Integer channelId) {
        if (channelId == null) return null;
        return channelRepo.findById(channelId);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ChannelEntity> myChannels(UserEntity loginUser) {
        requireLogin(loginUser);
        return channelRepo.findByUserId(loginUser.getId());
    }

    @Override
    @Transactional
    public Integer createChannel(UserEntity loginUser, String name, String description, String profilePath) {
        requireLogin(loginUser);
        requireRoleUser(loginUser);

        if (name == null || name.trim().isEmpty()) {
            throw new RuntimeException("Channel name is required");
        }

        long count = channelRepo.countByUserId(loginUser.getId());
        if (count >= CHANNEL_LIMIT) {
            throw new RuntimeException("Channel limit reached. You can create only " + CHANNEL_LIMIT + " channels.");
        }

        ChannelEntity ch = new ChannelEntity();
        ch.setUser(loginUser);
        ch.setName(name.trim());
        ch.setDescription(description != null ? description.trim() : null);
        ch.setProfilePath((profilePath != null && !profilePath.trim().isEmpty()) ? profilePath.trim() : null);

        return channelRepo.create(ch);
    }

    @Override
    @Transactional
    public void updateChannel(UserEntity loginUser, Integer channelId, String name, String description, String profilePath) {
        requireLogin(loginUser);

        ChannelEntity ch = channelRepo.findByIdAndUserId(channelId, loginUser.getId());
        if (ch == null) throw new RuntimeException("Channel not found or you are not owner.");

        if (name != null && !name.trim().isEmpty()) ch.setName(name.trim());
        ch.setDescription(description != null ? description.trim() : null);

        if (profilePath != null && !profilePath.trim().isEmpty()) {
            ch.setProfilePath(profilePath.trim());
        }

        channelRepo.update(ch);
    }

    @Override
    @Transactional
    public void deleteChannel(UserEntity loginUser, Integer channelId) {
        requireLogin(loginUser);

        ChannelEntity ch = channelRepo.findByIdAndUserId(channelId, loginUser.getId());
        if (ch == null) throw new RuntimeException("Channel not found or you are not owner.");

        channelRepo.delete(ch);
    }

    @Override
    @Transactional(readOnly = true)
    public String getProfilePath(Integer channelId) {
        if (channelId == null) return null;
        ChannelEntity ch = channelRepo.findById(channelId);
        return ch == null ? null : ch.getProfilePath();
    }

    // ✅ NEW
    @Override
    @Transactional
    public int deactivateChannel(UserEntity loginUser, Integer channelId, boolean deactivate) {
        requireLogin(loginUser);

        // owner only
        int row = channelRepo.updateDeactivateByOwner(channelId, loginUser.getId(), deactivate);
        if (row <= 0) throw new RuntimeException("Permission denied or channel not found.");
        return row;
    }
}
