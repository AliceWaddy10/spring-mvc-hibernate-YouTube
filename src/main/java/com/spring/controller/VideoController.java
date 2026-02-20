package com.spring.controller;

import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.nio.file.Path;
import java.nio.file.Files;
import java.nio.charset.StandardCharsets;

import javax.servlet.http.HttpSession;

import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.core.io.support.ResourceRegion;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpRange;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import com.spring.dto.CommentDto;
import com.spring.entity.UserEntity;
import com.spring.entity.VideoEntity;
import com.spring.service.CategoryService;
import com.spring.service.CommentService;
import com.spring.service.HistoryService;
import com.spring.service.SavedVideoService;
import com.spring.service.SubscriptionService;
import com.spring.service.VideoReactionService;
import com.spring.service.VideoService;
import com.spring.util.StorageUtil;

import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/video")
public class VideoController {

    private static final long CHUNK_SIZE = 1024 * 1024; // 1MB

    // ✅ Session key for view dedupe
    private static final String SESSION_VIEWED_VIDEO_IDS = "VIEWED_VIDEO_IDS";

    private final VideoService videoService;
    private final CategoryService categoryService;
    private final SubscriptionService subscriptionService;
    private final VideoReactionService videoReactionService;
    private final HistoryService historyService;
    private final SavedVideoService savedVideoService; // ✅ Save/Unsave status for watch page
    private final CommentService commentService;       // ✅ comments

    private UserEntity loginUser(HttpSession session) {
        return (UserEntity) session.getAttribute("loginUser");
    }

    private Integer currentChannelId(HttpSession session) {
        return (Integer) session.getAttribute("currentChannelId");
    }

    // ✅ FIX: allow /video/saved-videos (sidebar wrong link) -> redirect to real page
    @GetMapping("/saved-videos")
    public String savedVideosRedirect() {
        return "redirect:/saved-videos";
    }

    // Upload page
    @GetMapping("/new")
    public String uploadPage(HttpSession session, Model model) {
        if (loginUser(session) == null) return "redirect:/login";

        Integer cid = currentChannelId(session);
        if (cid == null) {
            return "redirect:/channel/my?selectChannelFirst=true";
        }

        model.addAttribute("channelId", cid);
        model.addAttribute("categories", categoryService.findAll());
        return "video-form";
    }

    // Upload submit
    @PostMapping("/new")
    public String uploadSubmit(
            HttpSession session,
            @RequestParam("title") String title,
            @RequestParam(value = "description", required = false) String description,
            @RequestParam(value = "categoryId", required = false) Integer categoryId,
            @RequestParam(value = "status", required = false) String statusValue,
            @RequestParam("videoFile") MultipartFile videoFile,
            @RequestParam(value = "thumbnail", required = false) MultipartFile thumbnail,
            @RequestParam(value = "durationSeconds", required = false) Integer durationSeconds,
            Model model
    ) {
    	// 200MB limit in code (optional, good for custom message)
        long MAX = 200L * 1024 * 1024;

        if (videoFile == null || videoFile.isEmpty()) {
            model.addAttribute("error", "Please choose a video file.");
            return "video-form";
        }

        if (videoFile.getSize() > MAX) {
            model.addAttribute("error", "Video is too large. Max allowed is 200MB.");
            return "video-form";
        }
        try {
            boolean status = (statusValue != null);

            Integer newId = videoService.upload(
                    loginUser(session),
                    currentChannelId(session),
                    title,
                    description,
                    categoryId,
                    status,
                    videoFile,
                    thumbnail,
                    durationSeconds
            );

            return "redirect:/video/watch?id=" + newId;

        } catch (Exception e) {
            model.addAttribute("msg", e.getMessage());
            model.addAttribute("categories", categoryService.findAll());
            model.addAttribute("channelId", currentChannelId(session));
            return "video-form";
        }
    }
    

    // ✅ Watch page (VIEW COUNT PER SESSION + LIKE/DISLIKE + SAVE + COMMENTS)
    @GetMapping("/watch")
    public String watch(@RequestParam("id") Integer id, Model model, HttpSession session) {

        if (id == null) return "redirect:/home";

        VideoEntity v = videoService.findById(id);
        if (v == null) return "redirect:/home";

        // ✅ VIEW COUNT PER SESSION (only once per session per video)
        @SuppressWarnings("unchecked")
        Set<Integer> viewed = (Set<Integer>) session.getAttribute(SESSION_VIEWED_VIDEO_IDS);

        if (viewed == null) {
            viewed = new HashSet<>();
            session.setAttribute(SESSION_VIEWED_VIDEO_IDS, viewed);
        }

        if (!viewed.contains(id)) {
            videoService.incrementView(id);
            viewed.add(id);

            Integer cur = (v.getView() == null ? 0 : v.getView());
            v.setView(cur + 1);
        }

        // ✅ VIDEO
        model.addAttribute("video", v);

        // ✅ RELATED
        List<VideoEntity> related = videoService.findRelatedVideos(id, 20);
        model.addAttribute("relatedVideos", related);

        // ✅ channelId for subscribe button
        Integer channelId = (v.getChannel() != null) ? v.getChannel().getId() : null;
        model.addAttribute("channelId", channelId);

        // ✅ logged-in user for JSP
        UserEntity user = loginUser(session);
        UserEntity viewer = (UserEntity) session.getAttribute("loginUser");
        model.addAttribute("loginuser", user);

        // ✅ isChannelOwner + isSubscribed
        boolean isChannelOwner = false;
        boolean isSubscribed = false;
        boolean blocked =
                (v.getChannel() != null && Boolean.TRUE.equals(v.getChannel().getIsBan()))
             || (v.getChannel() != null && Boolean.TRUE.equals(v.getChannel().getIsDeactivate()))
             || (v.getChannel() != null && v.getChannel().getUser() != null && Boolean.TRUE.equals(v.getChannel().getUser().getIsDeactivate()))
             || (v.getChannel() != null && v.getChannel().getUser() != null && Boolean.TRUE.equals(v.getChannel().getUser().getIsBan()));

        boolean isOwner = false;
        if (viewer != null && v.getChannel() != null && v.getChannel().getUser() != null) {
            Integer ownerId = v.getChannel().getUser().getId();
            if (ownerId != null && ownerId.equals(viewer.getId())) isOwner = true;
        }

        if (blocked && !isOwner) {
            return "redirect:/home";
        }

        if (user != null) {
            historyService.addOrUpdateWatch(user.getId(), id, null);
        }

        if (user != null && channelId != null) {

            Integer ownerUserId = null;
            if (v.getChannel() != null && v.getChannel().getUser() != null) {
                ownerUserId = v.getChannel().getUser().getId();
            }

            if (ownerUserId != null) {
                isChannelOwner = ownerUserId.equals(user.getId());
            }

            if (!isChannelOwner) {
                isSubscribed = subscriptionService.isSubscribed(user.getId(), channelId);
            }
        }

        model.addAttribute("isChannelOwner", isChannelOwner);
        model.addAttribute("isSubscribed", isSubscribed);

        // ✅ LIKE / DISLIKE
        long likeCount = videoReactionService.countLikes(id);
        long dislikeCount = videoReactionService.countDislikes(id);
        Boolean myReaction = (user == null) ? null : videoReactionService.getUserReaction(user.getId(), id);

        model.addAttribute("likeCount", likeCount);
        model.addAttribute("dislikeCount", dislikeCount);
        model.addAttribute("myReaction", myReaction);

        // ✅ SAVE status
        boolean saved = false;
        if (user != null) {
            saved = savedVideoService.isSaved(user.getId(), id);
        }
        model.addAttribute("saved", saved);

        // ✅ COMMENTS (Spring MVC)
        Integer curChannelId = currentChannelId(session);
        List<CommentDto> comments = commentService.getCommentsByVideo(id, curChannelId);
        model.addAttribute("comments", comments);

        return "video-watch";
        
    }

    // ✅ LIKE / DISLIKE TOGGLE (AJAX JSON)
    @PostMapping(value = "/reaction/toggle-json", produces = "application/json")
    @ResponseBody
    public Map<String, Object> toggleReactionJson(
            HttpSession session,
            @RequestParam("videoId") Integer videoId,
            @RequestParam("reaction") String reaction
    ) {
        Map<String, Object> res = new HashMap<>();

        UserEntity user = loginUser(session);
        if (user == null) {
            res.put("status", "login");
            return res;
        }

        if (videoId == null || videoId <= 0) {
            res.put("status", "bad_request");
            return res;
        }

        boolean like;
        if ("like".equalsIgnoreCase(reaction)) {
            like = true;
        } else if ("dislike".equalsIgnoreCase(reaction)) {
            like = false;
        } else {
            res.put("status", "bad_request");
            return res;
        }

        VideoReactionService.ReactionResult rr =
                videoReactionService.toggleReaction(user.getId(), videoId, like);

        res.put("status", "ok");
        res.put("likeCount", rr.likeCount);
        res.put("dislikeCount", rr.dislikeCount);
        res.put("myReaction", rr.myReaction);
        return res;
    }

    // ✅ STREAM VIDEO
    @GetMapping("/stream")
    public ResponseEntity<ResourceRegion> stream(@RequestParam("id") Integer id,
                                                 @RequestHeader HttpHeaders headers) throws Exception {

        VideoEntity v = videoService.findById(id);
        if (v == null || v.getVideoPath() == null) {
            return ResponseEntity.notFound().build();
        }

        Resource resource = new UrlResource(StorageUtil.resolve(v.getVideoPath()).toUri());
        if (!resource.exists() || !resource.isReadable()) {
            return ResponseEntity.notFound().build();
        }

        long contentLength = resource.contentLength();
        ResourceRegion region;

        List<HttpRange> ranges = headers.getRange();
        if (ranges == null || ranges.isEmpty()) {
            long count = Math.min(CHUNK_SIZE, contentLength);
            region = new ResourceRegion(resource, 0, count);
        } else {
            HttpRange range = ranges.get(0);
            long start = range.getRangeStart(contentLength);
            long end = range.getRangeEnd(contentLength);
            long rangeLength = Math.min(CHUNK_SIZE, end - start + 1);
            region = new ResourceRegion(resource, start, rangeLength);
        }

        return ResponseEntity.status(HttpStatus.PARTIAL_CONTENT)
                .contentType(MediaType.valueOf("video/mp4"))
                .header(HttpHeaders.ACCEPT_RANGES, "bytes")
                .body(region);
    }
    
 // ✅ DOWNLOAD VIDEO (force browser download)
    @GetMapping("/download")
    public ResponseEntity<Resource> download(@RequestParam("id") Integer id) throws Exception {

        VideoEntity v = videoService.findById(id);
        if (v == null || v.getVideoPath() == null || v.getVideoPath().isBlank()) {
            return ResponseEntity.notFound().build();
        }

        Resource resource = new UrlResource(StorageUtil.resolve(v.getVideoPath()).toUri());
        if (!resource.exists() || !resource.isReadable()) {
            return ResponseEntity.notFound().build();
        }

        // force download
        String filename = "video-" + id + ".mp4";

        return ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + filename + "\"")
                .contentLength(resource.contentLength())
                .body(resource);
    }



    // ✅ THUMBNAIL
    @GetMapping("/thumbnail")
    public ResponseEntity<Resource> thumbnail(@RequestParam("id") Integer id) throws Exception {
        VideoEntity v = videoService.findById(id);
        if (v == null || v.getThumbnailPath() == null || v.getThumbnailPath().isBlank()) {
            return ResponseEntity.notFound().build();
        }

        Resource resource = new UrlResource(StorageUtil.resolve(v.getThumbnailPath()).toUri());
        if (!resource.exists() || !resource.isReadable()) {
            return ResponseEntity.notFound().build();
        }

        String ct = StorageUtil.guessContentType(v.getThumbnailPath()); // image/png, image/webp, image/jpeg...
        MediaType mediaType = MediaType.APPLICATION_OCTET_STREAM;
        try {
            mediaType = MediaType.parseMediaType(ct);
        } catch (Exception ignore) { }

        return ResponseEntity.ok()
                .contentType(mediaType)
                .header(HttpHeaders.CACHE_CONTROL, "max-age=86400") // optional cache
                .body(resource);
    }

    // Edit page
    @GetMapping("/edit")
    public String editPage(@RequestParam("id") Integer id, HttpSession session, Model model) {
        if (loginUser(session) == null) return "redirect:/login";

        Integer cid = currentChannelId(session);
        if (cid == null) return "redirect:/channel/my?selectChannelFirst=true";

        VideoEntity v = videoService.findForEdit(loginUser(session), cid, id);
        if (v == null) return "redirect:/home";

        model.addAttribute("video", v);
        model.addAttribute("categories", categoryService.findAll());
        return "video-edit";
    }

    // Edit submit
    @PostMapping("/edit")
    public String editSubmit(
            HttpSession session,
            @RequestParam("id") Integer id,
            @RequestParam("title") String title,
            @RequestParam(value = "description", required = false) String description,
            @RequestParam(value = "categoryId", required = false) Integer categoryId,
            @RequestParam(value = "status", required = false) String statusValue,
            @RequestParam(value = "videoFile", required = false) MultipartFile videoFile,
            @RequestParam(value = "thumbnail", required = false) MultipartFile thumbnail,
            @RequestParam(value = "durationSeconds", required = false) Integer durationSeconds,
            Model model
    ) {
        try {
            if (loginUser(session) == null) return "redirect:/login";
            Integer cid = currentChannelId(session);
            if (cid == null) return "redirect:/channel/my?selectChannelFirst=true";

            boolean status = (statusValue != null);

            videoService.updateVideo(
                    loginUser(session),
                    cid,
                    id,
                    title,
                    description,
                    categoryId,
                    status,
                    videoFile,
                    thumbnail,
                    durationSeconds
            );

            return "redirect:/video/watch?id=" + id;

        } catch (Exception e) {
            model.addAttribute("msg", e.getMessage());
            model.addAttribute("categories", categoryService.findAll());

            VideoEntity v = videoService.findForEdit(loginUser(session), currentChannelId(session), id);
            model.addAttribute("video", v);

            return "video-edit";
        }
    }
    
    @GetMapping("/my")
    public String myVideos(HttpSession session,
                           @RequestParam("channelId") Integer channelId,
                           Model model) {

        UserEntity user = loginUser(session);
        if (user == null) return "redirect:/login";

        Integer cid = currentChannelId(session);
        if (cid == null || !cid.equals(channelId)) {
            return "redirect:/channel/my?selectChannelFirst=true";
        }

        List<VideoEntity> videos = videoService.findMyVideosByChannel(channelId);

        model.addAttribute("channelId", channelId);
        model.addAttribute("videos", videos);

        return "channel-dashboard";
    }

    @GetMapping("/trending")
    public String trending(Model model, HttpSession session,
                           @RequestParam(value = "minViews", required = false) Integer minViewsParam) {

        UserEntity loginUser = (UserEntity) session.getAttribute("loginUser");
        if (loginUser == null || loginUser.getId() == null) {
            return "redirect:/login";
        }

        model.addAttribute("activeSection", "trending");

        model.addAttribute("categories", categoryService.findAll());

        // ✅ FIX: allow low views while testing
        int minViews = (minViewsParam == null) ? 0 : Math.max(0, minViewsParam);
        int maxResults = 50;

        List<VideoEntity> videos = videoService.findTrendingPublic(minViews, maxResults);
        model.addAttribute("videos", videos);

        Map<Integer, Long> likeCountMap = new HashMap<>();
        if (videos != null) {
            for (VideoEntity v : videos) {
                if (v != null && v.getId() != null) {
                    long likes = videoReactionService.countLikes(v.getId());
                    likeCountMap.put(v.getId(), likes);
                }
            }
        }
        model.addAttribute("likeCountMap", likeCountMap);

        model.addAttribute("pageTitle", "Trending");
        model.addAttribute("minViews", minViews);

        return "trending";
    }

 // ✅ RESTORE deleted video (from "Recently deleted" page)
    @GetMapping("/restore")
    public String restoreDeletedVideo(@RequestParam("id") Integer id,
                                      HttpSession session) {

        UserEntity user = loginUser(session);
        if (user == null) return "redirect:/login";

        Integer cid = currentChannelId(session);
        if (cid == null) return "redirect:/channel/my?selectChannelFirst=true";

        // ✅ must implement this in service (see below)
        videoService.restoreVideo(user, cid, id);

        // go back to channel dashboard (or change redirect to your deleted list page)
        return "redirect:/video/my?channelId=" + cid;
    }


}
