package com.spring.service;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.entity.SaveVideoEntity;
import com.spring.entity.SaveVideoId;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;
import com.spring.repository.SaveVideoRepository;

@Service
public class SavedVideoServiceImpl implements SavedVideoService {

    @Autowired
    private SaveVideoRepository repo;

    @PersistenceContext
    private EntityManager em;

    @Override
    @Transactional(readOnly = true)
    public boolean isSaved(int userId, int videoId) {
        return repo.exists(userId, videoId);
    }

    @Override
    @Transactional
    public boolean toggleSaved(UserEntity user, int videoId) {

        if (user == null || user.getId() == null) {
            throw new IllegalStateException("User not logged in");
        }

        int userId = user.getId();

        // already saved -> remove
        if (repo.exists(userId, videoId)) {
            repo.deleteById(new SaveVideoId(userId, videoId));
            return false;
        }

        // ✅ IMPORTANT: use MANAGED references (avoid detached entity error)
        UserEntity managedUser = em.getReference(UserEntity.class, userId);
        VideoEntity managedVideo = em.getReference(VideoEntity.class, videoId);

        SaveVideoEntity e = new SaveVideoEntity();
        e.setId(new SaveVideoId(userId, videoId));
        e.setUser(managedUser);
        e.setVideo(managedVideo);

        repo.save(e);
        return true;
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findSavedVideosByUser(int userId) {
        return repo.findSavedVideosByUser(userId);
    }
}
