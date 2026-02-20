package com.spring.service;

import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.nio.file.Path;
import java.time.LocalDateTime;
import java.util.*;

import javax.imageio.ImageIO;

import org.jcodec.api.FrameGrab;
import org.jcodec.common.io.NIOUtils;
import org.jcodec.common.io.SeekableByteChannel;
import org.jcodec.common.model.Picture;
import org.jcodec.scale.AWTUtil;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import com.spring.entity.CategoryEntity;
import com.spring.entity.ChannelEntity;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;
import com.spring.repository.CategoryRepository;
import com.spring.repository.ChannelRepository;
import com.spring.repository.VideoRepository;
import com.spring.util.StorageUtil;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
@Transactional
public class VideoServiceImpl implements VideoService {

    private final VideoRepository videoRepository;
    private final ChannelRepository channelRepository;
    private final CategoryRepository categoryRepository;

    // ✅ NEW: notification service
    private final NotificationService notificationService;
    private static final int RECYCLE_DAYS = 30;
    @Override
    public Integer upload(UserEntity loginUser,
                          Integer currentChannelId,
                          String title,
                          String description,
                          Integer categoryId,
                          boolean status,
                          MultipartFile videoFile,
                          MultipartFile thumbnailFile,
                          Integer durationSeconds) throws Exception {

        if (loginUser == null || loginUser.getId() == null) throw new RuntimeException("Please login.");
        if (currentChannelId == null) throw new RuntimeException("Please select a channel first.");
        if (videoFile == null || videoFile.isEmpty()) throw new RuntimeException("Video file is required.");
        if (title == null || title.isBlank()) throw new RuntimeException("Title is required.");

        if (!isLikelyVideo(videoFile)) {
            throw new RuntimeException("Please upload a valid video file (mp4/webm/mov).");
        }

        if (thumbnailFile != null && !thumbnailFile.isEmpty() && !isLikelyImage(thumbnailFile)) {
            throw new RuntimeException("Thumbnail must be an image file (jpg/png/webp).");
        }

        ChannelEntity channel = channelRepository.findById(currentChannelId);
        if (channel == null) throw new RuntimeException("Channel not found.");
        if (channel.getUser() == null || !channel.getUser().getId().equals(loginUser.getId())) {
            throw new RuntimeException("You don't own this channel.");
        }

        String videoPath = null;
        String thumbnailPath = null;

        try {
            // 1) Save video first
            videoPath = StorageUtil.save(videoFile, "videos");

            // 2) Thumbnail: upload OR auto generate
            if (thumbnailFile != null && !thumbnailFile.isEmpty()) {
                thumbnailPath = StorageUtil.save(thumbnailFile, "thumbnails");
            } else {
                thumbnailPath = generateThumbnailFromSavedVideo(videoPath); // ✅ now uses StorageUtil.saveBytes
            }

            VideoEntity v = new VideoEntity();
            v.setChannel(channel);
            v.setTitle(title);
            v.setDescription(description);
            v.setVideoPath(videoPath);
            v.setThumbnailPath(thumbnailPath); // ✅ may be null if unsupported codec

            v.setCreatedAt(LocalDateTime.now());
            v.setDurationSeconds(durationSeconds != null ? durationSeconds : 0);
            v.setView(0);
            v.setStatus(status);
            v.setIsDelete(false);
            v.setDeletedAt(null);

            if (categoryId != null && categoryId != 0) {
                CategoryEntity cat = categoryRepository.findById(categoryId);
                v.setCategory(cat);
            } else {
                v.setCategory(null);
            }

            Integer id = videoRepository.save(v);

            // ✅ IMPORTANT FIX:
            // When channel uploads PUBLIC video -> notify all subscribers (user bell)
            if (id != null && status) {
                notificationService.createForNewVideo(channel.getId(), id);
            }

            // ✅ DEBUG (remove later)
            System.out.println("UPLOAD OK -> videoPath=" + videoPath + ", thumbnailPath=" + thumbnailPath);

            return id;

        } catch (Exception e) {
            StorageUtil.delete(videoPath);
            StorageUtil.delete(thumbnailPath);
            throw e;
        }
    }

    
    private String generateThumbnailFromSavedVideo(String videoRelativePath) {

        if (videoRelativePath == null || videoRelativePath.isBlank()) return null;

        try {
            Path videoPath = StorageUtil.resolve(videoRelativePath);
            File videoFile = videoPath.toFile();
            if (!videoFile.exists()) return null;

            try (SeekableByteChannel ch = NIOUtils.readableChannel(videoFile)) {

                FrameGrab grab = FrameGrab.createFrameGrab(ch);

                // ✅ Try multiple frames to avoid "black first frame" or "no track"
                for (int i = 0; i < 5; i++) {
                    Picture pic;
                    try {
                        pic = grab.getNativeFrame();
                    } catch (Throwable t) {
                        // some codecs throw at first frame
                        System.err.println("Thumbnail frame grab error: " + t.getMessage());
                        return null;
                    }

                    if (pic == null) continue;

                    BufferedImage img = AWTUtil.toBufferedImage(pic);
                    if (img == null) continue;

                    // write to bytes then save via StorageUtil
                    ByteArrayOutputStream baos = new ByteArrayOutputStream();
                    ImageIO.write(img, "jpg", baos);
                    byte[] bytes = baos.toByteArray();

                    if (bytes.length > 0) {
                        return StorageUtil.saveBytes(bytes, "thumbnails", ".jpg");
                    }
                }

                return null;
            }

        } catch (Throwable e) {
            // ✅ IMPORTANT: don’t break upload; log and return null
            System.err.println("Auto thumbnail failed: " + e.getClass().getSimpleName() + " - " + e.getMessage());
            return null;
        }
    }

    private boolean isLikelyVideo(MultipartFile f) {
        if (f == null) return false;
        String ct = f.getContentType();
        if (ct != null && ct.toLowerCase().startsWith("video/")) return true;

        String name = f.getOriginalFilename();
        if (name == null) return false;

        String lower = name.toLowerCase(Locale.ROOT);
        return lower.endsWith(".mp4")
                || lower.endsWith(".webm")
                || lower.endsWith(".mov")
                || lower.endsWith(".mkv")
                || lower.endsWith(".avi");
    }

    private boolean isLikelyImage(MultipartFile f) {
        if (f == null) return false;
        String ct = f.getContentType();
        if (ct != null && ct.toLowerCase().startsWith("image/")) return true;

        String name = f.getOriginalFilename();
        if (name == null) return false;

        String lower = name.toLowerCase(Locale.ROOT);
        return lower.endsWith(".jpg")
                || lower.endsWith(".jpeg")
                || lower.endsWith(".png")
                || lower.endsWith(".webp");
    }

    @Override
    @Transactional(readOnly = true)
    public VideoEntity findById(Integer id) {
        VideoEntity v = videoRepository.findByIdWithChannel(id);
        if (v == null) return null;
        if (Boolean.TRUE.equals(v.getIsDelete())) return null;
        return v;
    }

    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findAllPublic() {
        return videoRepository.findAllPublic();
    }

    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findRelatedVideos(Integer currentVideoId, int limit) {

        VideoEntity current = findById(currentVideoId);
        if (current == null) return new ArrayList<>();

        Map<Integer, VideoEntity> pick = new LinkedHashMap<>();

        if (current.getCategory() != null && current.getCategory().getId() != null) {
            List<VideoEntity> sameCat = videoRepository.findRelatedByCategoryPublic(
                    currentVideoId,
                    current.getCategory().getId(),
                    limit
            );
            for (VideoEntity v : sameCat) {
                if (v != null && v.getId() != null) pick.put(v.getId(), v);
                if (pick.size() >= limit) break;
            }
        }

        if (pick.size() < limit) {
            List<VideoEntity> latest = videoRepository.findLatestPublicExclude(currentVideoId, limit * 2);
            for (VideoEntity v : latest) {
                if (v == null || v.getId() == null) continue;
                pick.putIfAbsent(v.getId(), v);
                if (pick.size() >= limit) break;
            }
        }

        return new ArrayList<>(pick.values());
    }

    @Override
    @Transactional(readOnly = true)
    public VideoEntity findForEdit(UserEntity loginUser, Integer currentChannelId, Integer videoId) {
        if (loginUser == null || loginUser.getId() == null) return null;

        VideoEntity v = videoRepository.findByIdWithChannel(videoId);
        if (v == null) return null;

        if (Boolean.TRUE.equals(v.getIsDelete())) return null;

        if (v.getChannel() == null || v.getChannel().getId() == null) return null;
        if (!v.getChannel().getId().equals(currentChannelId)) return null;

        if (v.getChannel().getUser() == null || v.getChannel().getUser().getId() == null) return null;
        if (!v.getChannel().getUser().getId().equals(loginUser.getId())) return null;

        return v;
    }

    @Override
    public void updateVideo(UserEntity loginUser,
                            Integer currentChannelId,
                            Integer videoId,
                            String title,
                            String description,
                            Integer categoryId,
                            boolean status,
                            MultipartFile videoFile,
                            MultipartFile thumbnailFile,
                            Integer durationSeconds) throws Exception {

        VideoEntity v = findForEdit(loginUser, currentChannelId, videoId);
        if (v == null) throw new RuntimeException("Video not found or no permission.");

        // ✅ store old status so we can detect PRIVATE -> PUBLIC
        boolean oldStatus = Boolean.TRUE.equals(v.getStatus());

        if (title == null || title.isBlank()) throw new RuntimeException("Title is required.");

        if (videoFile != null && !videoFile.isEmpty() && !isLikelyVideo(videoFile)) {
            throw new RuntimeException("Please upload a valid video file (mp4/webm/mov).");
        }

        if (thumbnailFile != null && !thumbnailFile.isEmpty() && !isLikelyImage(thumbnailFile)) {
            throw new RuntimeException("Thumbnail must be an image file (jpg/png/webp).");
        }

        v.setTitle(title);
        v.setDescription(description);
        v.setStatus(status);

        if (durationSeconds != null) v.setDurationSeconds(durationSeconds);

        if (categoryId != null && categoryId != 0) {
            CategoryEntity cat = categoryRepository.findById(categoryId);
            v.setCategory(cat);
        } else {
            v.setCategory(null);
        }

        // ✅ Replace video
        if (videoFile != null && !videoFile.isEmpty()) {
            String oldVideoPath = v.getVideoPath();
            String newVideoPath = StorageUtil.save(videoFile, "videos");
            v.setVideoPath(newVideoPath);
            StorageUtil.delete(oldVideoPath);

            // if no uploaded thumbnail, regenerate
            if (thumbnailFile == null || thumbnailFile.isEmpty()) {
                String oldThumb = v.getThumbnailPath();
                String genThumb = generateThumbnailFromSavedVideo(newVideoPath);
                if (genThumb != null) {
                    v.setThumbnailPath(genThumb);
                    StorageUtil.delete(oldThumb);
                }
            }
        }

        // ✅ Replace thumbnail
        if (thumbnailFile != null && !thumbnailFile.isEmpty()) {
            String oldThumb = v.getThumbnailPath();
            String newThumb = StorageUtil.save(thumbnailFile, "thumbnails");
            v.setThumbnailPath(newThumb);
            StorageUtil.delete(oldThumb);
        }

        videoRepository.update(v);

        // ✅ IMPORTANT FIX:
        // If video was PRIVATE and now becomes PUBLIC -> notify subscribers
        // (avoid duplicate notifications when it was already public)
        if (!oldStatus && status) {
            if (v.getChannel() != null && v.getChannel().getId() != null && v.getId() != null) {
                notificationService.createForNewVideo(v.getChannel().getId(), v.getId());
            }
        }
    }

    @Override
    public List<VideoEntity> findByChannel(Integer channelId) {
        return videoRepository.findByChannel(channelId);
    }

    @Override
    public List<VideoEntity> findPublicByChannel(Integer channelId) {
        return videoRepository.findPublicByChannel(channelId);
    }

    @Override
    public void incrementView(Integer videoId) {
        if (videoId == null) return;
        videoRepository.incrementView(videoId);
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findSubscriptionFeed(int userId, int page, int size) {
        int safeSize = (size <= 0) ? 24 : Math.min(size, 60);
        int safePage = (page <= 0) ? 1 : page;
        int offset = (safePage - 1) * safeSize;
        return videoRepository.findSubscriptionFeed(userId, offset, safeSize);
    }

    @Override
    @Transactional(readOnly = true)
    public long countSubscriptionFeed(int userId) {
        return videoRepository.countSubscriptionFeed(userId);
    }
    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findMyVideosByChannel(Integer channelId) {
        if (channelId == null) return new ArrayList<>();
        return videoRepository.findByChannelForOwner(channelId);
    }

    private void purgeExpiredDeletedVideosInternal() {
        // delete videos with deletedAt < now - 30 days (DB + files)
        var cutoff = LocalDateTime.now().minusDays(RECYCLE_DAYS);

        List<VideoEntity> expired = videoRepository.findExpiredDeleted(cutoff);
        if (expired == null || expired.isEmpty()) return;

        // delete files first
        for (VideoEntity v : expired) {
            if (v == null) continue;
            try { StorageUtil.delete(v.getVideoPath()); } catch (Exception ignore) {}
            try { StorageUtil.delete(v.getThumbnailPath()); } catch (Exception ignore) {}
        }

        List<Integer> ids = new ArrayList<>();
        for (VideoEntity v : expired) {
            if (v != null && v.getId() != null) ids.add(v.getId());
        }
        videoRepository.hardDeleteByIds(ids);
    }

    @Override
    public void softDeleteVideo(UserEntity loginUser, Integer currentChannelId, Integer videoId) {

        if (loginUser == null || loginUser.getId() == null) throw new RuntimeException("Please login.");
        if (currentChannelId == null) throw new RuntimeException("Please select a channel first.");
        if (videoId == null) throw new RuntimeException("Invalid video.");

        purgeExpiredDeletedVideosInternal();

        VideoEntity v = videoRepository.findByIdWithChannel(videoId);
        if (v == null) throw new RuntimeException("Video not found.");

        // must be owner
        if (v.getChannel() == null || v.getChannel().getId() == null
                || !v.getChannel().getId().equals(currentChannelId)) {
            throw new RuntimeException("You cannot delete this video.");
        }
        if (v.getChannel().getUser() == null || v.getChannel().getUser().getId() == null
                || !v.getChannel().getUser().getId().equals(loginUser.getId())) {
            throw new RuntimeException("You cannot delete this video.");
        }

        videoRepository.softDelete(videoId);
    }

    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> getRecentlyDeleted(UserEntity loginUser, Integer currentChannelId) {

        if (loginUser == null || loginUser.getId() == null) throw new RuntimeException("Please login.");
        if (currentChannelId == null) throw new RuntimeException("Please select a channel first.");

        // NOTE: purge needs write transaction; call outside read-only:
        // If you want, remove readOnly=true on this method.
        // For now, just skip purge here OR call purge from controller before calling this.
        var cutoff = LocalDateTime.now().minusDays(RECYCLE_DAYS);
        return videoRepository.findRecentlyDeletedByChannel(currentChannelId, cutoff);
    }

    @Override
    public boolean restoreVideo(UserEntity loginUser, Integer currentChannelId, Integer videoId) {

        if (loginUser == null || loginUser.getId() == null) throw new RuntimeException("Please login.");
        if (currentChannelId == null) throw new RuntimeException("Please select a channel first.");
        if (videoId == null) return false;

        purgeExpiredDeletedVideosInternal();

        VideoEntity v = videoRepository.findByIdWithChannel(videoId);
        if (v == null) return false;

        // must be owner
        if (v.getChannel() == null || v.getChannel().getId() == null
                || !v.getChannel().getId().equals(currentChannelId)) {
            return false;
        }
        if (v.getChannel().getUser() == null || v.getChannel().getUser().getId() == null
                || !v.getChannel().getUser().getId().equals(loginUser.getId())) {
            return false;
        }

        var cutoff = LocalDateTime.now().minusDays(RECYCLE_DAYS);
        int updated = videoRepository.restoreIfWithin(videoId, cutoff);
        return updated > 0;
    }
    
    @Override
    @Transactional(readOnly = true)
    public List<VideoEntity> findTrendingPublic(int minViews, int limit) {
        return videoRepository.findTrendingPublic(minViews, limit);
    }
    
    @Override
    public List<VideoEntity> searchPublic(String keyword) {
        return videoRepository.searchPublic(keyword);
    }


}
