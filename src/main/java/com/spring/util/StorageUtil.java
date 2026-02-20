package com.spring.util;

import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.*;
import java.util.UUID;

public class StorageUtil {

    // ✅ Your storage root folder
    public static final String ROOT_DIR = "D:/youtube_video_mvc";

    private static Path root() {
        return Paths.get(ROOT_DIR).toAbsolutePath().normalize();
    }

    /** Ensure a directory exists under ROOT_DIR and return it */
    public static Path ensureDir(String subDir) throws IOException {
        Path dir = root().resolve(subDir).normalize();
        Files.createDirectories(dir);

        // prevent "subDir=../../" tricks
        if (!dir.startsWith(root())) {
            throw new SecurityException("Invalid directory");
        }
        return dir;
    }

    /** Returns folder path under ROOT_DIR (does not create) */
    public static Path dir(String subDir) {
        Path dir = root().resolve(subDir).normalize();
        if (!dir.startsWith(root())) throw new SecurityException("Invalid directory");
        return dir;
    }

    /**
     * ✅ NEW: Save Multipart with fixed base name (overwrite) and chosen extension
     * Example:
     * saveMultipart(file, "uploads/user", "avatar_12", "png")
     * -> returns "uploads/user/avatar_12.png"
     */
    public static String saveMultipart(MultipartFile file, String subDir, String baseName, String ext) throws Exception {
        if (file == null || file.isEmpty()) return null;

        String cleanBase = (baseName == null || baseName.isBlank())
                ? UUID.randomUUID().toString()
                : baseName.trim();

        String cleanExt = (ext == null) ? "" : ext.trim();
        if (cleanExt.startsWith(".")) cleanExt = cleanExt.substring(1);
        if (cleanExt.isBlank()) {
            // try from original filename
            String original = file.getOriginalFilename();
            String guess = (original != null) ? getExtWithoutDot(original) : "";
            cleanExt = (guess.isBlank() ? "png" : guess);
        }

        // ✅ final filename (stable, overwrite)
        String filename = cleanBase + "." + cleanExt;

        Path dir = ensureDir(subDir);
        Path target = dir.resolve(filename).normalize();

        // Prevent path traversal
        if (!target.startsWith(dir)) {
            throw new SecurityException("Invalid path");
        }

        // ✅ IMPORTANT: close input stream (Windows temp file unlock)
        try (InputStream in = file.getInputStream()) {
            Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
        }

        return subDir + "/" + filename; // store in DB
    }

    /** helper: get extension without dot from filename */
    private static String getExtWithoutDot(String filename) {
        if (filename == null) return "";
        int dot = filename.lastIndexOf('.');
        if (dot < 0 || dot == filename.length() - 1) return "";
        return filename.substring(dot + 1);
    }

    /** Save uploaded file to ROOT_DIR/subDir with random name and keep extension */
    public static String save(MultipartFile file, String subDir) throws Exception {
        if (file == null || file.isEmpty()) return null;

        String original = file.getOriginalFilename();
        String ext = "";
        if (original != null) {
            int dot = original.lastIndexOf('.');
            if (dot >= 0) ext = original.substring(dot);
        }

        String filename = UUID.randomUUID() + ext;

        Path dir = ensureDir(subDir);
        Path target = dir.resolve(filename).normalize();

        // Prevent path traversal
        if (!target.startsWith(dir)) {
            throw new SecurityException("Invalid path");
        }

        // ✅ IMPORTANT: close input stream (Windows temp file unlock)
        try (InputStream in = file.getInputStream()) {
            Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
        }

        return subDir + "/" + filename; // store in DB
    }

    /** Save bytes (useful for auto-generated thumbnails) */
    public static String saveBytes(byte[] bytes, String subDir, String extensionWithDot) throws Exception {
        if (bytes == null || bytes.length == 0) return null;

        String ext = (extensionWithDot == null) ? "" : extensionWithDot.trim();
        if (!ext.isEmpty() && !ext.startsWith(".")) ext = "." + ext;

        String filename = UUID.randomUUID() + ext;

        Path dir = ensureDir(subDir);
        Path target = dir.resolve(filename).normalize();

        if (!target.startsWith(dir)) {
            throw new SecurityException("Invalid path");
        }

        Files.write(target, bytes, StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING);
        return subDir + "/" + filename;
    }

    /** Resolve a stored relative path (e.g. "videos/abc.mp4") to disk path */
    public static Path resolve(String relativePath) {
        if (relativePath == null) return null;

        // normalize slashes
        String clean = relativePath.replace("\\", "/");

        // block absolute paths
        if (clean.startsWith("/") || clean.matches("^[A-Za-z]:.*")) {
            throw new SecurityException("Absolute path not allowed");
        }

        Path p = root().resolve(clean).normalize();

        // prevent path traversal outside root
        if (!p.startsWith(root())) {
            throw new SecurityException("Invalid path");
        }
        return p;
    }

    public static boolean delete(String relativePath) {
        try {
            if (relativePath == null || relativePath.isBlank()) return false;
            Path p = resolve(relativePath);
            return p != null && Files.deleteIfExists(p);
        } catch (Exception e) {
            return false;
        }
    }

    /** Optional helper: detect file mime type by extension */
    public static String guessContentType(String relativePath) {
        if (relativePath == null) return "application/octet-stream";
        String p = relativePath.toLowerCase();

        if (p.endsWith(".jpg") || p.endsWith(".jpeg")) return "image/jpeg";
        if (p.endsWith(".png")) return "image/png";
        if (p.endsWith(".webp")) return "image/webp";

        if (p.endsWith(".mp4")) return "video/mp4";
        if (p.endsWith(".webm")) return "video/webm";
        if (p.endsWith(".mov")) return "video/quicktime";

        return "application/octet-stream";
    }
}
