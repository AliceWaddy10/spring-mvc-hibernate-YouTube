<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>
        <c:choose>
            <c:when test="${not empty video}">Edit Video</c:when>
            <c:otherwise>Upload Video</c:otherwise>
        </c:choose>
    </title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">

    <style>
        :root {
            --yt-red: #ff0000;
            --yt-blue: #065fd4;
            --yt-bg: #f1f1f1;
            --yt-white: #ffffff;
            --yt-border: #dadce0;
            --yt-text: #030303;
            --yt-text-secondary: #606060;
            --yt-hover: #f8f8f8;
            --yt-focus: rgba(6, 95, 212, 0.1);
        }

        * { margin:0; padding:0; box-sizing:border-box; }

        body {
            background-color: var(--yt-bg);
            color: var(--yt-text);
            font-family: 'Roboto', 'Arial', sans-serif;
            min-height: 100vh;
        }

        /* Main Layout */
        .upload-container {
            max-width: 1440px;
            margin: 0 auto;
            padding: 32px 24px;
            display: grid;
            grid-template-columns: 1fr 400px;
            gap: 24px;
            align-items: start;
        }

        /* Left Column - Form */
        .form-section {
            background-color: var(--yt-white);
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.08);
        }

        .section-header {
            margin-bottom: 24px;
            padding-bottom: 16px;
            border-bottom: 1px solid var(--yt-border);
        }

        .section-title {
            font-size: 18px;
            font-weight: 500;
            color: var(--yt-text);
            margin-bottom: 4px;
        }

        .section-subtitle {
            font-size: 13px;
            color: var(--yt-text-secondary);
        }

        /* Right Column - Preview */
        .preview-section {
            position: sticky;
            top: 88px;
            background-color: var(--yt-white);
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 1px 3px rgba(0,0,0,0.08);
        }

        .preview-title {
            font-size: 16px;
            font-weight: 500;
            margin-bottom: 16px;
            color: var(--yt-text);
        }

        .video-preview-card {
            border: 1px solid var(--yt-border);
            border-radius: 8px;
            overflow: hidden;
            margin-bottom: 16px;
        }

        .preview-thumbnail {
            width: 100%;
            aspect-ratio: 16/9;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 48px;
            cursor: pointer; /* clickable preview */
        }

        .preview-thumbnail img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .preview-info { padding: 12px; }

        .preview-video-title {
            font-size: 14px;
            font-weight: 500;
            color: var(--yt-text);
            margin-bottom: 8px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        .preview-meta {
            font-size: 12px;
            color: var(--yt-text-secondary);
        }

        .visibility-card {
            padding: 16px;
            background-color: var(--yt-bg);
            border-radius: 8px;
            margin-bottom: 16px;
        }

        .visibility-label {
            font-size: 12px;
            color: var(--yt-text-secondary);
            margin-bottom: 8px;
            text-transform: uppercase;
            font-weight: 500;
        }

        .visibility-status {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 14px;
            font-weight: 500;
            color: var(--yt-text);
        }

        .status-icon {
            width: 20px;
            height: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        /* Alert */
        .alert-box {
            background-color: #fef7e0;
            border-left: 4px solid #f9ab00;
            padding: 16px;
            border-radius: 4px;
            margin-bottom: 24px;
            display: flex;
            gap: 12px;
        }

        .alert-icon {
            color: #f9ab00;
            font-size: 20px;
            flex-shrink: 0;
        }

        .alert-content { flex: 1; }

        .alert-title {
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 4px;
        }

        .alert-text {
            font-size: 13px;
            color: var(--yt-text-secondary);
        }

        /* Form Elements */
        .form-field { margin-bottom: 24px; }

        .field-label {
            display: block;
            font-size: 14px;
            font-weight: 500;
            color: var(--yt-text);
            margin-bottom: 8px;
        }

        .required-mark { color: var(--yt-red); margin-left: 4px; }

        .field-input {
            width: 100%;
            padding: 12px 16px;
            font-size: 14px;
            border: 1px solid var(--yt-border);
            border-radius: 8px;
            background-color: var(--yt-white);
            transition: all 0.2s;
            font-family: inherit;
        }

        .field-input:focus {
            outline: none;
            border-color: var(--yt-blue);
            box-shadow: 0 0 0 4px var(--yt-focus);
        }

        textarea.field-input {
            resize: vertical;
            min-height: 120px;
            line-height: 1.5;
        }

        select.field-input {
            cursor: pointer;
            appearance: none;
            background-image: url("data:image/svg+xml,%3Csvg width='14' height='8' viewBox='0 0 14 8' fill='none' xmlns='http://www.w3.org/2000/svg'%3E%3Cpath d='M1 1L7 7L13 1' stroke='%23606060' stroke-width='2' stroke-linecap='round'/%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: right 16px center;
            padding-right: 48px;
        }

        .field-help {
            font-size: 12px;
            color: var(--yt-text-secondary);
            margin-top: 6px;
            line-height: 1.4;
        }

        /* File Upload */
        .file-upload-area {
            border: 2px dashed var(--yt-border);
            border-radius: 12px;
            padding: 32px;
            text-align: center;
            background-color: var(--yt-bg);
            transition: all 0.2s;
            cursor: pointer;
        }

        .file-upload-area:hover {
            border-color: var(--yt-blue);
            background-color: var(--yt-focus);
        }

        .file-upload-area.has-file {
            border-style: solid;
            border-color: var(--yt-blue);
            background-color: var(--yt-focus);
        }

        .upload-icon {
            width: 64px;
            height: 64px;
            margin: 0 auto 16px;
            border-radius: 50%;
            background-color: var(--yt-white);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 28px;
            color: var(--yt-blue);
        }

        .upload-text-primary {
            font-size: 16px;
            font-weight: 500;
            color: var(--yt-text);
            margin-bottom: 8px;
        }

        .upload-text-secondary {
            font-size: 13px;
            color: var(--yt-text-secondary);
        }

        .file-name-badge {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 16px;
            background-color: var(--yt-white);
            border-radius: 20px;
            font-size: 13px;
            margin-top: 12px;
            font-weight: 500;
        }

        .hidden-file-input { display: none; }

        /* Checkbox */
        .checkbox-field {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            padding: 16px;
            background-color: var(--yt-bg);
            border-radius: 8px;
            cursor: pointer;
            transition: background-color 0.2s;
        }

        .checkbox-field:hover { background-color: #e8e8e8; }

        .checkbox-input {
            width: 20px;
            height: 20px;
            cursor: pointer;
            accent-color: var(--yt-blue);
            flex-shrink: 0;
            margin-top: 2px;
        }

        .checkbox-content { flex: 1; }

        .checkbox-label {
            font-size: 14px;
            font-weight: 500;
            color: var(--yt-text);
            margin-bottom: 4px;
        }

        .checkbox-description {
            font-size: 12px;
            color: var(--yt-text-secondary);
        }

        /* Buttons */
        .btn {
            padding: 10px 24px;
            border-radius: 24px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.2s;
            border: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
        }

        .btn-primary { background-color: var(--yt-blue); color: white; }
        .btn-primary:hover { background-color: #0556c4; color: white; }

        .btn-secondary {
            background-color: transparent;
            color: var(--yt-blue);
            border: 1px solid var(--yt-border);
        }
        .btn-secondary:hover { background-color: var(--yt-hover); color: var(--yt-blue); }

        .form-actions {
            display: flex;
            gap: 12px;
            padding-top: 24px;
            border-top: 1px solid var(--yt-border);
            margin-top: 24px;
        }

        @media (max-width: 1024px) {
            .upload-container { grid-template-columns: 1fr; }
            .preview-section { position: relative; top: 0; }
        }

        @media (max-width: 768px) {
            .upload-container { padding: 16px; }
            .form-section, .preview-section { padding: 16px; }
            .form-actions { flex-direction: column; }
            .btn { width: 100%; justify-content: center; }
        }
    </style>
</head>

<body>

    <!-- ✅ Use your existing header -->
    <jsp:include page="include/header.jsp"/>

    <!-- Main Container -->
    <div class="upload-container">

        <!-- Left Column -->
        <div class="form-section">

            <!-- Error Alert -->
            <c:if test="${not empty msg}">
                <div class="alert-box" style="background-color: #fce8e6; border-left-color: #d93025;">
                    <i class="bi bi-exclamation-triangle-fill alert-icon" style="color: #d93025;"></i>
                    <div class="alert-content">
                        <div class="alert-title" style="color: #d93025;">Error</div>
                        <div class="alert-text">${msg}</div>
                    </div>
                </div>
            </c:if>

            <!-- Info Alert -->
            <div class="alert-box">
                <i class="bi bi-info-circle-fill alert-icon"></i>
                <div class="alert-content">
                    <div class="alert-title">Upload Guidelines</div>
                    <div class="alert-text">
                        Fill in all required fields. If you don't upload a thumbnail, it will be auto-generated from your video.
                    </div>
                </div>
            </div>

            <!-- ✅ IMPORTANT: Spring endpoint -->
            <form action="${pageContext.request.contextPath}/video/new"
                  method="post"
                  enctype="multipart/form-data"
                  id="videoForm">

                <!-- duration filled by JS -->
                <input type="hidden" id="durationSeconds" name="durationSeconds" value=""/>

                <!-- Details Section -->
                <div class="section-header">
                    <h2 class="section-title">Details</h2>
                    <p class="section-subtitle">Add information about your video</p>
                </div>

                <!-- Title -->
                <div class="form-field">
                    <label class="field-label">
                        Title<span class="required-mark">*</span>
                    </label>
                    <input type="text"
                           name="title"
                           class="field-input"
                           value="${not empty video ? video.title : ''}"
                           placeholder="Add a title that describes your video"
                           maxlength="100"
                           required>
                    <div class="field-help">Choose a title that accurately represents your content</div>
                </div>

                <!-- Description -->
                <div class="form-field">
                    <label class="field-label">Description</label>
                    <textarea name="description"
                              class="field-input"
                              placeholder="Tell viewers about your video">${not empty video ? video.description : ''}</textarea>
                    <div class="field-help">Add a description to help viewers understand what your video is about</div>
                </div>

                <!-- Category -->
                <div class="form-field">
                    <label class="field-label">
                        Category<span class="required-mark">*</span>
                    </label>
                    <select name="categoryId" class="field-input" required>
                        <option value="0">Select a category</option>
                        <c:forEach var="c" items="${categories}">
                            <option value="${c.id}">${c.name}</option>
                        </c:forEach>
                    </select>
                    <div class="field-help">Choose the category that best fits your content</div>
                </div>

                <!-- Upload Section -->
                <div class="section-header" style="margin-top: 32px;">
                    <h2 class="section-title">Media Files</h2>
                    <p class="section-subtitle">Upload your video and thumbnail</p>
                </div>

                <!-- Video File -->
                <div class="form-field">
                    <label class="field-label">
                        Video File<span class="required-mark">*</span>
                    </label>
                    <label for="videoFileInput" class="file-upload-area" id="videoUploadArea">
                        <div class="upload-icon">
                            <i class="bi bi-cloud-arrow-up"></i>
                        </div>
                        <div class="upload-text-primary">Click to upload video</div>
                        <div class="upload-text-secondary">MP4 recommended (large files may take time)</div>
                        <div id="videoFileNameDisplay"></div>
                    </label>
                    <input type="file"
                           name="videoFile"
                           id="videoFileInput"
                           class="hidden-file-input"
                           accept="video/*"
                           required>
                </div>

                <!-- Thumbnail (✅ optional now) -->
                <div class="form-field">
                    <label class="field-label">
                        Thumbnail <span class="text-secondary" style="font-weight:400;">(optional)</span>
                    </label>
                    <label for="thumbnailInput" class="file-upload-area" id="thumbnailUploadArea">
                        <div class="upload-icon">
                            <i class="bi bi-image"></i>
                        </div>
                        <div class="upload-text-primary">Click to upload thumbnail</div>
                        <div class="upload-text-secondary">If empty, it will auto-generate from video</div>
                        <div id="thumbnailFileNameDisplay"></div>
                    </label>
                    <input type="file"
                           name="thumbnail"
                           id="thumbnailInput"
                           class="hidden-file-input"
                           accept="image/*">
                </div>

                <!-- Visibility -->
                <div class="section-header" style="margin-top: 32px;">
                    <h2 class="section-title">Visibility</h2>
                    <p class="section-subtitle">Choose who can see your video</p>
                </div>

                <div class="form-field">
                    <label class="checkbox-field" for="statusCheckbox">
                        <input type="checkbox"
                               name="status"
                               id="statusCheckbox"
                               class="checkbox-input">
                        <div class="checkbox-content">
                            <div class="checkbox-label">Make video public</div>
                            <div class="checkbox-description">
                                When enabled, your video will be visible to everyone. Leave unchecked to keep it private.
                            </div>
                        </div>
                    </label>
                </div>

                <!-- Actions -->
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">
                        <i class="bi bi-check-circle"></i> Publish
                    </button>
                    <a href="${pageContext.request.contextPath}/home" class="btn btn-secondary">
                        Cancel
                    </a>
                </div>

            </form>
        </div>

        <!-- Right Column -->
        <div class="preview-section">
            <h3 class="preview-title">Preview</h3>

            <div class="video-preview-card">
                <div class="preview-thumbnail" id="thumbnailPreview">
                    <i class="bi bi-play-circle"></i>
                </div>
                <div class="preview-info">
                    <div class="preview-video-title" id="titlePreview">
                        Your video title will appear here
                    </div>
                    <div class="preview-meta">Current channel • 0 views • Just now</div>
                </div>
            </div>

            <div class="visibility-card">
                <div class="visibility-label">Visibility</div>
                <div class="visibility-status" id="visibilityPreview">
                    <span class="status-icon">
                        <i class="bi bi-lock-fill" style="color: var(--yt-text-secondary);"></i>
                    </span>
                    <span>Private</span>
                </div>
            </div>

            <div style="padding: 16px; background-color: var(--yt-bg); border-radius: 8px; font-size: 12px; color: var(--yt-text-secondary);">
                <i class="bi bi-info-circle"></i>
                If you do not upload a thumbnail, it will be generated automatically from the video.
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {

            // Video file upload + duration
            var videoFileInput = document.getElementById('videoFileInput');
            var videoUploadArea = document.getElementById('videoUploadArea');
            var videoFileNameDisplay = document.getElementById('videoFileNameDisplay');
            var durationField = document.getElementById('durationSeconds');

            if (videoFileInput) {
                videoFileInput.addEventListener('change', function() {
                    var file = this.files && this.files[0];
                    if (file) {
                        videoUploadArea.classList.add('has-file');
                        videoFileNameDisplay.innerHTML =
                            '<span class="file-name-badge">' +
                                '<i class="bi bi-check-circle-fill" style="color: var(--yt-blue);"></i>' +
                                file.name +
                            '</span>';

                        // Calculate duration
                        var url = URL.createObjectURL(file);
                        var vid = document.createElement('video');
                        vid.preload = 'metadata';
                        vid.onloadedmetadata = function() {
                            window.URL.revokeObjectURL(url);
                            var seconds = Math.floor(vid.duration);
                            if (!isNaN(seconds) && durationField) {
                                durationField.value = seconds;
                            }
                        };
                        vid.src = url;
                    }
                });
            }

            // Thumbnail upload + preview
            var thumbnailInput = document.getElementById('thumbnailInput');
            var thumbnailUploadArea = document.getElementById('thumbnailUploadArea');
            var thumbnailFileNameDisplay = document.getElementById('thumbnailFileNameDisplay');
            var thumbnailPreview = document.getElementById('thumbnailPreview');

            if (thumbnailInput) {

                // Click on preview opens file chooser
                if (thumbnailPreview) {
                    thumbnailPreview.addEventListener('click', function () {
                        thumbnailInput.click();
                    });
                }

                thumbnailInput.addEventListener('change', function() {
                    var file = this.files && this.files[0];
                    if (file) {
                        thumbnailUploadArea.classList.add('has-file');
                        thumbnailFileNameDisplay.innerHTML =
                            '<span class="file-name-badge">' +
                                '<i class="bi bi-check-circle-fill" style="color: var(--yt-blue);"></i>' +
                                file.name +
                            '</span>';

                        // Preview thumbnail
                        var reader = new FileReader();
                        reader.onload = function(e) {
                            thumbnailPreview.innerHTML = '';
                            var img = document.createElement('img');
                            img.src = e.target.result;
                            img.alt = 'Preview';
                            img.style.width = '100%';
                            img.style.height = '100%';
                            img.style.objectFit = 'cover';
                            thumbnailPreview.appendChild(img);
                        };
                        reader.readAsDataURL(file);
                    }
                });
            }

            // Title preview
            var titleInput = document.querySelector('input[name="title"]');
            var titlePreview = document.getElementById('titlePreview');
            if (titleInput && titlePreview) {
                titleInput.addEventListener('input', function() {
                    titlePreview.textContent = this.value || 'Your video title will appear here';
                });
            }

            // Visibility preview
            var statusCheckbox = document.getElementById('statusCheckbox');
            var visibilityPreview = document.getElementById('visibilityPreview');
            if (statusCheckbox && visibilityPreview) {
                statusCheckbox.addEventListener('change', function() {
                    if (this.checked) {
                        visibilityPreview.innerHTML =
                            '<span class="status-icon">' +
                                '<i class="bi bi-globe2" style="color: var(--yt-blue);"></i>' +
                            '</span>' +
                            '<span>Public</span>';
                    } else {
                        visibilityPreview.innerHTML =
                            '<span class="status-icon">' +
                                '<i class="bi bi-lock-fill" style="color: var(--yt-text-secondary);"></i>' +
                            '</span>' +
                            '<span>Private</span>';
                    }
                });
            }
        });
    </script>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
