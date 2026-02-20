package com.spring.controller;

import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.multipart.MaxUploadSizeExceededException;
import org.springframework.web.multipart.MultipartException;

@ControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(MaxUploadSizeExceededException.class)
    public String handleMaxSize(MaxUploadSizeExceededException ex, Model model) {
        model.addAttribute("error", "Upload failed: video is too large (max 200MB).");
        return "video-form";
    }

    @ExceptionHandler(MultipartException.class)
    public String handleMultipart(MultipartException ex, Model model) {
        // some servers throw MultipartException instead
        model.addAttribute("error", "Upload failed. The file may be too large.");
        return "video-form";
    }
}
