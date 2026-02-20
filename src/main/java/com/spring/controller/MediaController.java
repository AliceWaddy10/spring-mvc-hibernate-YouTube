package com.spring.controller;

import com.spring.util.StorageUtil;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.*;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

import javax.servlet.http.HttpServletRequest;
import java.io.InputStream;
import java.io.RandomAccessFile;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

@Controller
public class MediaController {

    /**
     * Serve files from StorageUtil.ROOT_DIR via /media/**.
     *
     * Example:
     *  /OJT20_hibernate_Youtube/media/videos/abc.mp4
     *  /OJT20_hibernate_Youtube/media/thumbnails/xyz.jpg
     */
    @GetMapping("/media/**")
    public ResponseEntity<Resource> media(HttpServletRequest request) throws Exception {

        // ✅ Use getRequestURI (includes context path) but strip it safely
        String uri = request.getRequestURI();                 // /OJT20_hibernate_Youtube/media/videos/x.mp4
        String ctx = request.getContextPath();                // /OJT20_hibernate_Youtube (or "")

        // remove context path
        if (ctx != null && !ctx.isEmpty() && uri.startsWith(ctx)) {
            uri = uri.substring(ctx.length());                // /media/videos/x.mp4
        }

        int idx = uri.indexOf("/media/");
        if (idx < 0) return ResponseEntity.notFound().build();

        String rel = uri.substring(idx + "/media/".length()); // videos/x.mp4
        if (rel.isBlank()) return ResponseEntity.notFound().build();

        // ✅ decode URL (%20 etc.)
        rel = URLDecoder.decode(rel, StandardCharsets.UTF_8);

        // ✅ resolve from your safe StorageUtil.resolve (blocks traversal)
        Path file = StorageUtil.resolve(rel);

        if (!Files.exists(file) || !Files.isReadable(file)) {
            return ResponseEntity.notFound().build();
        }

        long fileLength = Files.size(file);

        // ✅ Detect mime
        String contentType = request.getServletContext().getMimeType(file.toString());
        if (contentType == null) contentType = StorageUtil.guessContentType(rel);

        // ✅ Support video streaming Range requests
        String rangeHeader = request.getHeader(HttpHeaders.RANGE);
        if (rangeHeader != null && rangeHeader.startsWith("bytes=")) {
            // Example: "bytes=0-"
            String[] parts = rangeHeader.substring("bytes=".length()).split("-");
            long start = parts[0].isBlank() ? 0 : Long.parseLong(parts[0]);
            long end = (parts.length > 1 && !parts[1].isBlank()) ? Long.parseLong(parts[1]) : (fileLength - 1);

            if (start >= fileLength) {
                return ResponseEntity.status(HttpStatus.REQUESTED_RANGE_NOT_SATISFIABLE)
                        .header(HttpHeaders.CONTENT_RANGE, "bytes */" + fileLength)
                        .build();
            }

            end = Math.min(end, fileLength - 1);
            long contentLength = end - start + 1;

            // Create a resource that reads only requested bytes
            Resource partial = new UrlResource(file.toUri()) {
                @Override
                public InputStream getInputStream() throws java.io.IOException {
                    RandomAccessFile raf = new RandomAccessFile(file.toFile(), "r");
                    raf.seek(start);
                    return new InputStream() {
                        long remaining = contentLength;

                        @Override
                        public int read() throws java.io.IOException {
                            if (remaining <= 0) {
                                raf.close();
                                return -1;
                            }
                            remaining--;
                            return raf.read();
                        }

                        @Override
                        public int read(byte[] b, int off, int len) throws java.io.IOException {
                            if (remaining <= 0) {
                                raf.close();
                                return -1;
                            }
                            int toRead = (int) Math.min(len, remaining);
                            int r = raf.read(b, off, toRead);
                            if (r == -1) {
                                raf.close();
                                return -1;
                            }
                            remaining -= r;
                            if (remaining <= 0) raf.close();
                            return r;
                        }

                        @Override
                        public void close() throws java.io.IOException {
                            raf.close();
                        }
                    };
                }
            };

            return ResponseEntity.status(HttpStatus.PARTIAL_CONTENT)
                    .contentType(MediaType.parseMediaType(contentType))
                    .header(HttpHeaders.ACCEPT_RANGES, "bytes")
                    .header(HttpHeaders.CONTENT_RANGE, "bytes " + start + "-" + end + "/" + fileLength)
                    .contentLength(contentLength)
                    .cacheControl(CacheControl.maxAge(365, java.util.concurrent.TimeUnit.DAYS).cachePublic())
                    .body(partial);
        }

        // ✅ Normal full-file response
        Resource resource = new UrlResource(file.toUri());

        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(contentType))
                .contentLength(fileLength)
                .cacheControl(CacheControl.maxAge(365, java.util.concurrent.TimeUnit.DAYS).cachePublic())
                .header(HttpHeaders.ACCEPT_RANGES, "bytes")
                .body(resource);
    }
}
