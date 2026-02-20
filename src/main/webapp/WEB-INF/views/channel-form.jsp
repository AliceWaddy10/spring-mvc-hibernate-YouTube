<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Create Channel</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">

  <!-- Bootstrap -->
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet"/>

  <!-- Fonts -->
  <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500;700&family=YouTube+Sans:wght@500;700&display=swap" rel="stylesheet">

  <!-- Your global css (recommended if your layout uses it) -->
  <link href="${pageContext.request.contextPath}/resources/css/style.css" rel="stylesheet"/>

  <style>
    :root {
      --yt-spec-brand-button-background: #065fd4;
      --yt-spec-text-primary: #030303;
      --yt-spec-text-secondary: #606060;
      --yt-spec-10-percent-layer: rgba(0, 0, 0, 0.05);
      --yt-spec-filled-button-focus-outline: rgba(6, 95, 212, 0.3);
      --yt-spec-call-to-action: #065fd4;
      --yt-spec-general-background-a: #f9f9f9;
      --yt-spec-general-background-b: #ffffff;
    }

    body {
      font-family: 'Roboto', sans-serif;
      background: var(--yt-spec-general-background-a);
      color: var(--yt-spec-text-primary);
    }

    /* Main content spacing inside yt-layout */
    .page-shell {
      padding: 24px 0 50px;
    }

    .content-container {
      max-width: 1096px;
      margin: 0 auto;
      padding: 0 24px;
    }

    @media (min-width: 768px) {
      .content-container { padding: 0 64px; }
    }

    .page-title {
      font-size: 36px;
      font-weight: 700;
      margin: 24px 0 8px;
      letter-spacing: -0.5px;
    }

    .page-subtitle {
      font-size: 14px;
      color: var(--yt-spec-text-secondary);
      margin-bottom: 32px;
    }

    .form-section {
      background: var(--yt-spec-general-background-b);
      border-radius: 16px;
      padding: 40px;
      margin-bottom: 24px;
      box-shadow: 0 1px 2px rgba(0,0,0,0.1);
    }

    @media (max-width: 768px) {
      .form-section { padding: 24px; }
    }

    .section-header {
      font-size: 18px;
      font-weight: 500;
      margin-bottom: 24px;
      padding-bottom: 16px;
      border-bottom: 1px solid var(--yt-spec-10-percent-layer);
    }

    .profile-upload-area {
      display: flex;
      align-items: flex-start;
      gap: 32px;
      padding: 8px 0;
    }

    @media (max-width: 768px) {
      .profile-upload-area {
        flex-direction: column;
        gap: 20px;
      }
    }

    .profile-preview { flex-shrink: 0; }

    .profile-image {
      width: 160px;
      height: 160px;
      border-radius: 80px;
      object-fit: cover;
      background: linear-gradient(135deg, #f0f0f0 0%, #e0e0e0 100%);
      border: 4px solid #fff;
      box-shadow: 0 4px 12px rgba(0,0,0,0.08);
      display: block;
    }

    .profile-placeholder {
      width: 160px;
      height: 160px;
      border-radius: 80px;
      background: linear-gradient(135deg, #e8e8e8 0%, #d4d4d4 100%);
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 64px;
      color: #909090;
      border: 4px solid #fff;
      box-shadow: 0 4px 12px rgba(0,0,0,0.08);
    }

    .profile-upload-info { flex: 1; padding-top: 8px; }

    .profile-upload-title {
      font-size: 16px;
      font-weight: 500;
      margin-bottom: 8px;
    }

    .profile-upload-desc {
      font-size: 13px;
      color: var(--yt-spec-text-secondary);
      line-height: 1.8;
      margin-bottom: 16px;
    }

    input[type="file"] { display: none; }

    .upload-button {
      display: inline-flex;
      align-items: center;
      gap: 8px;
      padding: 10px 20px;
      background: var(--yt-spec-brand-button-background);
      color: #fff;
      border: none;
      border-radius: 24px;
      font-size: 14px;
      font-weight: 500;
      cursor: pointer;
      transition: all 0.2s ease;
      box-shadow: 0 2px 4px rgba(0,0,0,0.1);
    }

    .upload-button:hover {
      background: #0552c0;
      box-shadow: 0 4px 8px rgba(0,0,0,0.15);
    }

    .form-group { margin-bottom: 32px; }
    .form-group:last-child { margin-bottom: 0; }

    .form-label {
      display: block;
      font-size: 14px;
      font-weight: 500;
      margin-bottom: 8px;
    }

    .form-input, .form-textarea {
      width: 100%;
      padding: 12px 16px;
      font-size: 14px;
      color: var(--yt-spec-text-primary);
      background: #fff;
      border: 1px solid #d0d0d0;
      border-radius: 8px;
      transition: all 0.2s ease;
      font-family: 'Roboto', sans-serif;
    }

    .form-input:hover, .form-textarea:hover { border-color: #909090; }

    .form-input:focus, .form-textarea:focus {
      outline: none;
      border-color: var(--yt-spec-call-to-action);
      box-shadow: 0 0 0 4px var(--yt-spec-filled-button-focus-outline);
    }

    .form-input.error { border-color: #d93025; }
    .form-input.error:focus { box-shadow: 0 0 0 4px rgba(217,48,37,0.2); }

    .form-textarea { min-height: 120px; resize: vertical; }

    .form-helper {
      display: block;
      font-size: 12px;
      color: var(--yt-spec-text-secondary);
      margin-top: 8px;
      line-height: 1.6;
    }

    .error-message {
      display: flex;
      align-items: center;
      gap: 6px;
      font-size: 12px;
      color: #d93025;
      margin-top: 8px;
      min-height: 16px;
    }

    .char-counter {
      text-align: right;
      font-size: 12px;
      color: var(--yt-spec-text-secondary);
      margin-top: 6px;
    }

    .alert-box {
      background: #fef7e0;
      border: 1px solid #f9dea7;
      border-radius: 8px;
      padding: 16px 20px;
      margin: 0 0 24px;
      font-size: 14px;
      color: #856404;
    }

    .form-actions {
      display: flex;
      gap: 16px;
      padding-top: 8px;
      flex-wrap: wrap;
    }

    .btn-primary-yt {
      padding: 11px 28px;
      background: var(--yt-spec-brand-button-background);
      color: #fff;
      border: none;
      border-radius: 24px;
      font-size: 14px;
      font-weight: 500;
      cursor: pointer;
      transition: all 0.2s ease;
      text-decoration: none;
      display: inline-flex;
      align-items: center;
      box-shadow: 0 2px 4px rgba(0,0,0,0.1);
    }

    .btn-primary-yt:hover {
      background: #0552c0;
      box-shadow: 0 4px 8px rgba(0,0,0,0.15);
    }

    .btn-secondary-yt {
      padding: 11px 28px;
      background: transparent;
      color: var(--yt-spec-call-to-action);
      border: 1px solid #d0d0d0;
      border-radius: 24px;
      font-size: 14px;
      font-weight: 500;
      cursor: pointer;
      transition: all 0.2s ease;
      text-decoration: none;
      display: inline-flex;
      align-items: center;
    }

    .btn-secondary-yt:hover {
      background: var(--yt-spec-10-percent-layer);
      border-color: #909090;
    }
  </style>
</head>

<body class="yt-body">

  <!-- Header -->
  <jsp:include page="/WEB-INF/views/include/header.jsp"/>

  <!-- Layout with sidebar + main (matches your other pages) -->
  <div class="yt-layout">
    <jsp:include page="/WEB-INF/views/include/sidebar.jsp"/>

    <main class="page-shell">
      <div class="content-container">

        <h1 class="page-title">Create a channel</h1>
        <p class="page-subtitle">Set up your channel to start sharing content with the community.</p>

        <c:if test="${not empty error}">
          <div class="alert-box">${error}</div>
        </c:if>

        <form action="${pageContext.request.contextPath}/channel/new"
              method="post"
              enctype="multipart/form-data">

          <!-- Profile Picture Section -->
          <div class="form-section">
            <h2 class="section-header">Profile Picture</h2>

            <div class="profile-upload-area">
              <div class="profile-preview">
                <div class="profile-placeholder" id="profilePlaceholder">📷</div>
                <img class="profile-image" id="profilePreviewImg" alt="Channel Photo" style="display:none;">
              </div>

              <div class="profile-upload-info">
                <div class="profile-upload-title">Choose a picture that represents your channel</div>
                <div class="profile-upload-desc">
                  Your profile picture will appear in comments, videos, and throughout the site.
                  A clear, friendly photo helps viewers recognize your channel.
                </div>

                <label for="profileFile" class="upload-button">
                  <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor">
                    <path d="M9 16h6v-6h4l-7-7-7 7h4v6zm-4 2h14v2H5v-2z"/>
                  </svg>
                  Upload picture
                </label>
                <input type="file" id="profileFile" name="profileFile" accept="image/*">

                <span class="form-helper">Recommended: 800 x 800px, PNG or JPG, max 2MB</span>
              </div>
            </div>
          </div>

          <!-- Channel Info Section -->
          <div class="form-section">
            <h2 class="section-header">Channel Information</h2>

            <div class="form-group">
              <label for="name" class="form-label">Channel Name *</label>
              <input type="text"
                     class="form-input"
                     id="name"
                     name="name"
                     maxlength="100"
                     required
                     value="<c:out value='${param.name}'/>">

              <div id="nameError" class="error-message"></div>

              <div class="char-counter">
                <span id="nameCount">0</span> / 100 characters
              </div>
            </div>

            <div class="form-group">
              <label for="description" class="form-label">Channel Description</label>
              <textarea class="form-textarea"
                        id="description"
                        name="description"
                        maxlength="1000"><c:out value='${param.description}'/></textarea>

              <span class="form-helper">
                Share what your channel is about. Your description appears on your channel page.
              </span>

              <div class="char-counter">
                <span id="descCount">0</span> / 1000 characters
              </div>
            </div>
          </div>

          <!-- Action Buttons -->
          <div class="form-actions">
            <button type="submit" class="btn-primary-yt">Create Channel</button>
            <a href="${pageContext.request.contextPath}/home" class="btn-secondary-yt">Cancel</a>
          </div>

        </form>

      </div>
    </main>
  </div>

  <!-- Bootstrap JS (needed for dropdowns/modals) -->
  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

  <script>
    const ctxPath = '${pageContext.request.contextPath}';

    // ===== Counters =====
    const nameInput = document.getElementById("name");
    const nameCount = document.getElementById("nameCount");
    const descInput = document.getElementById("description");
    const descCount = document.getElementById("descCount");
    const nameError = document.getElementById("nameError");

    function updateCharCount() {
      if (nameInput && nameCount) nameCount.textContent = nameInput.value.length;
      if (descInput && descCount) descCount.textContent = descInput.value.length;
    }
    if (nameInput) nameInput.addEventListener("input", updateCharCount);
    if (descInput) descInput.addEventListener("input", updateCharCount);
    updateCharCount();

    // ===== Name validation + optional duplicate check =====
    let duplicateCheckTimer = null;

    function setNameError(msg) {
      nameInput.classList.add("error");
      nameError.innerHTML =
        '<svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor" style="flex-shrink:0;">' +
        '<path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z"/>' +
        '</svg>' +
        '<span>' + msg + '</span>';
    }

    function clearNameError() {
      nameInput.classList.remove("error");
      nameError.innerHTML = "";
    }

    function validateNameLive() {
      const value = nameInput.value.trim();
      clearNameError();

      if (value.length === 0) { setNameError("Channel name is required."); return false; }
      if (value.length < 3) { setNameError("Channel name must be at least 3 characters."); return false; }
      return true;
    }

    async function checkDuplicateName() {
      const value = nameInput.value.trim();
      if (!validateNameLive()) return;

      // Optional: backend endpoint (safe if not implemented yet)
      // Example expected response: { "duplicate": true/false }
      const params = new URLSearchParams();
      params.append("action", "checkName");
      params.append("name", value);

      try {
        const res = await fetch(ctxPath + "/channel/new?" + params.toString(), {
          headers: { "Accept": "application/json" }
        });
        if (!res.ok) return; // if not implemented, do nothing

        const data = await res.json();
        if (data && data.duplicate) {
          setNameError("This channel name is already taken. Please choose another.");
        } else {
          clearNameError();
        }
      } catch (e) {
        // ignore if endpoint not available
      }
    }

    if (nameInput) {
      nameInput.addEventListener("input", function () {
        validateNameLive();
        if (duplicateCheckTimer) clearTimeout(duplicateCheckTimer);
        duplicateCheckTimer = setTimeout(checkDuplicateName, 400);
      });
      nameInput.addEventListener("blur", checkDuplicateName);
    }

    // ===== Profile picture live preview =====
    const profileInput = document.getElementById("profileFile");
    const placeholder = document.getElementById("profilePlaceholder");
    const previewImg = document.getElementById("profilePreviewImg");

    if (profileInput) {
      profileInput.addEventListener("change", function () {
        const file = this.files && this.files[0];
        if (!file) return;

        const maxSize = 2 * 1024 * 1024; // 2MB
        if (file.size > maxSize) {
          alert("Image is too large. Max 2MB.");
          this.value = "";
          return;
        }

        const reader = new FileReader();
        reader.onload = function (e) {
          previewImg.src = e.target.result;
          previewImg.style.display = "block";
          if (placeholder) placeholder.style.display = "none";
        };
        reader.readAsDataURL(file);
      });
    }
  </script>

</body>
</html>
