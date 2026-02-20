<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Edit Video</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
  <link href="${ctx}/resources/css/style.css" rel="stylesheet" />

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

    .yt-main { width: 100%; }

    .upload-container {
      max-width: 1440px;
      margin: 0 auto;
      padding: 32px 24px;
      display: grid;
      grid-template-columns: 1fr 400px;
      gap: 24px;
      align-items: start;
    }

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
      display:flex;
      align-items:flex-start;
      justify-content:space-between;
      gap: 12px;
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
      margin: 0;
    }

    .header-actions { display:flex; gap: 10px; align-items:center; flex-wrap:wrap; }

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
      cursor: pointer;
      position: relative;
    }

    .preview-thumbnail img {
      width: 100%;
      height: 100%;
      object-fit: cover;
      display:block;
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
    .alert-title { font-size: 14px; font-weight: 500; margin-bottom: 4px; }
    .alert-text { font-size: 13px; color: var(--yt-text-secondary); }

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

    .file-upload-area {
      border: 2px dashed var(--yt-border);
      border-radius: 12px;
      padding: 32px;
      text-align: center;
      background-color: var(--yt-bg);
      transition: all 0.2s;
      cursor: pointer;
      user-select:none;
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
      max-width: 100%;
    }

    .file-name-badge span{
      display:inline-block;
      max-width: 260px;
      overflow:hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
      vertical-align: bottom;
    }

    .hidden-file-input { display: none; }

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
    .checkbox-label { font-size: 14px; font-weight: 500; color: var(--yt-text); margin-bottom: 4px; }
    .checkbox-description { font-size: 12px; color: var(--yt-text-secondary); }

    .btn-primary { background-color: var(--yt-blue); color: white; border: none; }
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
      flex-wrap: wrap;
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

    body.yt-sidebar-collapsed .yt-layout {
      grid-template-columns: 72px 1fr;
    }
  </style>
</head>

<body class="yt-body">

  <jsp:include page="include/header.jsp"/>

  <div class="yt-layout">
    <jsp:include page="include/sidebar.jsp"/>

    <main class="yt-main">
      <div class="upload-container">

        <!-- Left Column -->
        <div class="form-section">

          <div class="section-header">
            <div>
              <h2 class="section-title">Edit Video</h2>
              <p class="section-subtitle">Update your video details and media files</p>
            </div>

            <div class="header-actions">
              <a class="btn btn-secondary"
                 href="${ctx}/video/watch?id=${video.id}">
                <i class="bi bi-arrow-left"></i> Back
              </a>
            </div>
          </div>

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
              <div class="alert-title">Edit Guidelines</div>
              <div class="alert-text">
                You can update title/description/category/visibility anytime. Upload new files only if you want to replace the current ones.
              </div>
            </div>
          </div>

          <form action="${ctx}/video/edit"
                method="post"
                enctype="multipart/form-data"
                id="videoEditForm">

            <!-- REQUIRED -->
            <input type="hidden" name="id" value="${video.id}" />
            <input type="hidden" id="durationSeconds" name="durationSeconds" value="${video.durationSeconds}" />

            <div class="form-field">
              <label class="field-label">
                Title<span class="required-mark">*</span>
              </label>
              <input type="text"
                     name="title"
                     class="field-input"
                     value="${video.title}"
                     placeholder="Add a title that describes your video"
                     maxlength="100"
                     required>
              <div class="field-help">Choose a title that accurately represents your content</div>
            </div>

            <div class="form-field">
              <label class="field-label">Description</label>
              <textarea name="description"
                        class="field-input"
                        placeholder="Tell viewers about your video">${video.description}</textarea>
              <div class="field-help">Add a description to help viewers understand what your video is about</div>
            </div>

            <div class="form-field">
              <label class="field-label">Category</label>
              <select name="categoryId" class="field-input">
                <option value="0">— None —</option>
                <c:forEach var="c" items="${categories}">
                  <option value="${c.id}"
                    <c:if test="${video.category ne null and video.category.id eq c.id}">selected</c:if>>
                    ${c.name}
                  </option>
                </c:forEach>
              </select>
              <div class="field-help">Choose the category that best fits your content</div>
            </div>

            <div class="section-header" style="margin-top: 32px;">
              <div>
                <h2 class="section-title">Media Files</h2>
                <p class="section-subtitle">Replace your video file or thumbnail (optional)</p>
              </div>
            </div>

            <!-- Replace Video (optional) -->
            <div class="form-field">
              <label class="field-label">
                Replace Video File <span class="text-secondary" style="font-weight:400;">(optional)</span>
              </label>

              <label for="videoFileInput" class="file-upload-area" id="videoUploadArea">
                <div class="upload-icon">
                  <i class="bi bi-cloud-arrow-up"></i>
                </div>
                <div class="upload-text-primary">Click to upload new video</div>
                <div class="upload-text-secondary">Leave empty to keep current video</div>
                <div id="videoFileNameDisplay"></div>
              </label>

              <input type="file"
                     name="videoFile"
                     id="videoFileInput"
                     class="hidden-file-input"
                     accept="video/*">
              <div class="field-help">If you upload a new video, duration will update automatically.</div>
            </div>

            <!-- Replace Thumbnail (optional) -->
            <div class="form-field">
              <label class="field-label">
                Replace Thumbnail <span class="text-secondary" style="font-weight:400;">(optional)</span>
              </label>

              <label for="thumbnailInput" class="file-upload-area" id="thumbnailUploadArea">
                <div class="upload-icon">
                  <i class="bi bi-image"></i>
                </div>
                <div class="upload-text-primary">Click to upload new thumbnail</div>
                <div class="upload-text-secondary">Leave empty to keep current thumbnail</div>
                <div id="thumbnailFileNameDisplay"></div>
              </label>

              <input type="file"
                     name="thumbnail"
                     id="thumbnailInput"
                     class="hidden-file-input"
                     accept="image/*">
              <div class="field-help">Tip: Click the preview thumbnail to pick an image quickly.</div>
            </div>

            <div class="section-header" style="margin-top: 32px;">
              <div>
                <h2 class="section-title">Visibility</h2>
                <p class="section-subtitle">Choose who can see your video</p>
              </div>
            </div>

            <div class="form-field">
              <label class="checkbox-field" for="statusCheckbox">
                <input type="checkbox"
                       name="status"
                       id="statusCheckbox"
                       class="checkbox-input"
                       <c:if test="${video.status == true}">checked</c:if>>
                <div class="checkbox-content">
                  <div class="checkbox-label">Make video public</div>
                  <div class="checkbox-description">
                    When enabled, your video will be visible to everyone. Leave unchecked to keep it private.
                  </div>
                </div>
              </label>
            </div>

            <div class="form-actions">
              <button type="submit" class="btn btn-primary">
                <i class="bi bi-check-circle"></i> Save Changes
              </button>
              <a href="${ctx}/video/watch?id=${video.id}" class="btn btn-secondary">
                Cancel
              </a>
            </div>

          </form>
        </div>

        <!-- Right Column -->
        <div class="preview-section">
          <h3 class="preview-title">Preview</h3>

          <div class="video-preview-card">
            <div class="preview-thumbnail" id="thumbnailPreview" title="Click to change thumbnail">
              <img id="currentThumbImg"
                   src="${ctx}/video/thumbnail?id=${video.id}"
                   alt="Thumbnail"
                   onerror="this.style.display='none'; this.parentElement.innerHTML='<i class=&quot;bi bi-play-circle&quot;></i>';" />
            </div>

            <div class="preview-info">
              <div class="preview-video-title" id="titlePreview">
                <c:out value="${video.title}" />
              </div>
              <div class="preview-meta">Current channel • Preview</div>
            </div>
          </div>

          <div class="visibility-card">
            <div class="visibility-label">Visibility</div>
            <div class="visibility-status" id="visibilityPreview">
              <c:choose>
                <c:when test="${video.status == true}">
                  <span class="status-icon">
                    <i class="bi bi-globe2" style="color: var(--yt-blue);"></i>
                  </span>
                  <span>Public</span>
                </c:when>
                <c:otherwise>
                  <span class="status-icon">
                    <i class="bi bi-lock-fill" style="color: var(--yt-text-secondary);"></i>
                  </span>
                  <span>Private</span>
                </c:otherwise>
              </c:choose>
            </div>
          </div>

          <div style="padding: 16px; background-color: var(--yt-bg); border-radius: 8px; font-size: 12px; color: var(--yt-text-secondary);">
            <i class="bi bi-info-circle"></i>
            Upload fields are optional. If you leave them empty, the current files remain unchanged.
          </div>
        </div>

      </div>
    </main>
  </div>

  <!-- ✅ Sidebar toggle -->
  <script>
    (function () {
      const btn = document.getElementById("btnSidebar");
      const body = document.body;
      const KEY = "yt_sidebar_collapsed";

      if (!btn) return;

      if (localStorage.getItem(KEY) === "1") {
        body.classList.add("yt-sidebar-collapsed");
      }

      btn.addEventListener("click", function (e) {
        e.preventDefault();
        body.classList.toggle("yt-sidebar-collapsed");
        localStorage.setItem(KEY, body.classList.contains("yt-sidebar-collapsed") ? "1" : "0");
      });
    })();
  </script>

  <!-- Page JS -->
  <script>
    document.addEventListener('DOMContentLoaded', function() {

      // Video file upload + duration (optional)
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
                '<span>' + file.name + '</span>' +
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
                '<span>' + file.name + '</span>' +
              '</span>';

            // Preview thumbnail
            var reader = new FileReader();
            reader.onload = function(e) {
              thumbnailPreview.innerHTML = '';
              var img = document.createElement('img');
              img.src = e.target.result;
              img.alt = 'Preview';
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

        function renderVisibility() {
          if (statusCheckbox.checked) {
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
        }

        statusCheckbox.addEventListener('change', renderVisibility);
        renderVisibility();
      }

    });
  </script>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
