package com.spring.util;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;

import java.nio.file.*;
import java.util.UUID;

@Component
public class StorageService {

    private final Path root;

    public StorageService(@Value("${storage.root}") String rootDir) {
        this.root = Paths.get(rootDir).toAbsolutePath().normalize();
    }

    public String save(MultipartFile file, String subDir) throws Exception {
        if (file == null || file.isEmpty()) return null;

        String original = file.getOriginalFilename();
        String ext = "";
        if (original != null) {
            int dot = original.lastIndexOf('.');
            if (dot >= 0) ext = original.substring(dot);
        }

        String filename = UUID.randomUUID() + ext;

        Path dir = root.resolve(subDir).normalize();
        Files.createDirectories(dir);

        Path target = dir.resolve(filename).normalize();
        if (!target.startsWith(dir)) throw new SecurityException("Invalid path");

        Files.copy(file.getInputStream(), target, StandardCopyOption.REPLACE_EXISTING);
        return subDir + "/" + filename;
    }

    public Path resolve(String relativePath) {
        return root.resolve(relativePath).normalize();
    }
}
