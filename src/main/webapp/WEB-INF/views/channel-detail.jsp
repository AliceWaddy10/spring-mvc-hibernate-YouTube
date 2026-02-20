<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><c:out value="${channel.name}"/> - Channel Content</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

  <style>
    :root {
      --yt-red: #ff0000;
      --yt-bg: #f9f9f9;
      --yt-white: #ffffff;
      --yt-border: #e5e5e5;
      --yt-text: #0f0f0f;
      --yt-text-secondary: #606060;
      --yt-hover: #f2f2f2;
      --yt-sidebar-width: 240px;
    }

    body { background: var(--yt-bg); color: var(--yt-text); font-family: Roboto, Arial, sans-serif; }
    .main-content {
      margin-left: var(--yt-sidebar-width);
      margin-top: 6px;
      padding: 24px;
      min-height: calc(100vh - 64px);
    }

    .content-title { font-size: 20px; font-weight: 500; margin-bottom: 18px; }

    .videos-tab {
      margin-top: 10px;
      border-bottom: 1px solid var(--yt-border);
      padding-bottom: 10px;
      margin-bottom: 16px;
    }
    .videos-tab .tab-title {
      font-size: 14px;
      font-weight: 600;
      display: inline-block;
      padding-bottom: 10px;
      border-bottom: 2px solid var(--yt-text);
    }

    .filter-section {
      display: flex;
      align-items: center;
      gap: 12px;
      margin-bottom: 16px;
    }
    .filter-btn {
      display: inline-flex; align-items: center; gap: 8px;
      padding: 8px 14px; border: 1px solid var(--yt-border);
      background: #fff; border-radius: 10px; cursor: pointer;
      color: var(--yt-text-secondary);
    }
    .filter-btn:hover { background: var(--yt-hover); }
    #filterInput { max-width: 260px; display: none; }

    .upload-btn {
      margin-left: auto;
      display: inline-flex; align-items: center; gap: 8px;
      padding: 10px 16px;
      background: #065fd4; color: #fff;
      border: none; border-radius: 10px;
      text-decoration: none; font-weight: 600;
    }
    .upload-btn:hover { background: #0556c4; }

    .video-list-table {
      background: #fff;
      border: 1px solid var(--yt-border);
      border-radius: 12px;
      overflow: hidden;
    }
    table { width: 100%; border-collapse: collapse; }
    thead { background: #fafafa; border-bottom: 1px solid var(--yt-border); }
    th {
      padding: 12px 14px;
      font-size: 12px; font-weight: 700;
      color: var(--yt-text-secondary);
      text-transform: uppercase;
      white-space: nowrap;
    }
    td { padding: 14px; border-bottom: 1px solid var(--yt-border); vertical-align: top; }
    tr:hover { background: #fafafa; }

    .video-thumbnail-cell { display: flex; gap: 14px; align-items: flex-start; }
    .thumb-link { display: inline-block; line-height: 0; }

    .thumb-wrap{
      position: relative;
      width: 120px;
      height: 68px;
      flex: 0 0 auto;
    }
    .video-thumbnail {
      width: 100%;
      height: 100%;
      border-radius: 10px;
      object-fit: cover;
      background: #eee;
      border: 1px solid var(--yt-border);
      display: block;
    }

    .banned-badge{
      position: absolute;
      top: 6px;
      left: 6px;
      background: #d93025;
      color: #fff;
      font-size: 11px;
      font-weight: 700;
      padding: 2px 8px;
      border-radius: 999px;
      display: inline-flex;
      align-items: center;
      gap: 6px;
      box-shadow: 0 2px 8px rgba(0,0,0,.15);
    }

    .thumb-banned .video-thumbnail{
      opacity: .92;
      filter: saturate(.85);
    }

    .video-title { font-weight: 600; margin-bottom: 4px; }
    .video-title a { color: var(--yt-text); text-decoration: none; }
    .video-title a:hover { text-decoration: underline; }

    .video-description { font-size: 12px; color: var(--yt-text-secondary); }

    .badge {
      display: inline-flex; align-items: center; gap: 6px;
      padding: 4px 10px; border-radius: 999px;
      font-size: 12px; font-weight: 600;
    }
    .badge-visible { background: #e8f5e9; color: #1e8e3e; }
    .badge-hidden  { background: #f1f3f4; color: #444; }
    .badge-danger  { background: #fce8e6; color: #d93025; }

    .action-buttons { display: flex; gap: 8px; }
    .action-btn {
      padding: 6px 12px;
      border: 1px solid var(--yt-border);
      border-radius: 10px;
      background: #fff;
      color: #065fd4;
      text-decoration: none;
      font-weight: 600;
      font-size: 13px;
    }
    .action-btn:hover { background: var(--yt-hover); }
    .action-btn-danger { color: #d93025; }

    .empty-state {
      text-align: center;
      padding: 60px 20px;
      background: #fff;
      border-radius: 12px;
      border: 1px solid var(--yt-border);
    }
    .empty-state i { font-size: 64px; color: var(--yt-text-secondary); }
    .empty-state h5 { margin-top: 10px; font-weight: 700; }
    .empty-state p { color: var(--yt-text-secondary); }

    @media (max-width: 1024px) {
      :root { --yt-sidebar-width: 72px; }
      .main-content { margin-left: var(--yt-sidebar-width); }
    }
    @media (max-width: 768px) {
      .main-content { margin-left: 0; }
    }
  </style>
</head>

<body>

<jsp:include page="include/studio-header.jsp"/>
<jsp:include page="include/studio-sidebar.jsp"/>

<div class="main-content">

  <div class="d-flex align-items-center justify-content-between mb-3">
    <h1 class="content-title mb-0">Channel content</h1>
  </div>

  <!-- channel banned alert -->
  <c:if test="${channel != null && channel.isBan}">
    <div class="alert alert-danger mb-3">
      <i class="bi bi-exclamation-triangle-fill"></i>
      This channel is currently banned
    </div>
  </c:if>

  <div class="videos-tab">
    <span class="tab-title">Videos</span>
  </div>

  <div class="filter-section">
    <button class="filter-btn" type="button" onclick="toggleFilterInput()">
      <i class="bi bi-funnel"></i> Filter
    </button>

    <input id="filterInput" class="form-control" type="text"
           placeholder="Filter by title or description"
           oninput="applyFilter()"/>

    <c:if test="${not empty videos}">
      <span style="font-size: 14px; color: var(--yt-text-secondary);">
        ${fn:length(videos)} video<c:if test="${fn:length(videos) > 1}">s</c:if>
      </span>
    </c:if>

    <a class="upload-btn" href="${ctx}/video/new?channelId=${channel.id}">
      <i class="bi bi-upload"></i> Upload
    </a>
  </div>

  <c:choose>
    <c:when test="${empty videos}">
      <div class="empty-state">
        <i class="bi bi-camera-video"></i>
        <h5>No videos uploaded yet</h5>
        <p>Start sharing your content with the world</p>
        <a href="${ctx}/video/new?channelId=${channel.id}" class="upload-btn">
          <i class="bi bi-camera-video"></i> Upload Your First Video
        </a>
      </div>
    </c:when>

    <c:otherwise>
      <div class="video-list-table">
        <table>
          <thead>
          <tr>
            <th>Video</th>
            <th>Visibility</th>
            <th>Restrictions</th>
            <th>Date</th>
            <th>Views</th>
            <th>Actions</th>
          </tr>
          </thead>

          <tbody>
          <c:forEach var="v" items="${videos}">
            <tr>
              <td>
                <div class="video-thumbnail-cell">

                  <a class="thumb-link" href="${ctx}/video/watch?id=${v.id}" title="Watch">

                    <!-- build banned class safely without ternary -->
                    <c:set var="thumbClass" value="thumb-wrap" />
                    <c:if test="${v.isBanned}">
                      <c:set var="thumbClass" value="thumb-wrap thumb-banned" />
                    </c:if>

                    <div class="${thumbClass}">
                      <img class="video-thumbnail"
                           src="${ctx}/video/thumbnail?id=${v.id}"
                           alt="<c:out value='${v.title}'/>"
                           onerror="this.onerror=null;this.src='${ctx}/resources/img/no-thumb.png';">

                      <!-- ✅ show banned badge when VIDEO is banned -->
                      <c:if test="${v.isBanned}">
                        <span class="banned-badge">
                          <i class="bi bi-slash-circle"></i> Banned
                        </span>
                      </c:if>
                    </div>

                  </a>

                  <div>
                    <div class="video-title">
                      <a href="${ctx}/video?id=${v.id}">
                        <c:out value="${v.title}"/>
                      </a>
                    </div>

                    <div class="video-description">
                      <c:choose>
                        <c:when test="${not empty v.description}">
                          <c:out value="${v.description}"/>
                        </c:when>
                        <c:otherwise>Add description</c:otherwise>
                      </c:choose>
                    </div>
                  </div>

                </div>
              </td>

              <td>
                <c:choose>
                  <c:when test="${v.status}">
                    <span class="badge badge-visible"><i class="bi bi-globe"></i> Public</span>
                  </c:when>
                  <c:otherwise>
                    <span class="badge badge-hidden"><i class="bi bi-lock"></i> Private</span>
                  </c:otherwise>
                </c:choose>
              </td>

              <!-- ✅ Restrictions is per VIDEO -->
              <td>
                <c:choose>
                  <c:when test="${v.isBanned}">
                    <span class="badge badge-danger"><i class="bi bi-exclamation-triangle"></i> Banned</span>
                  </c:when>
                  <c:otherwise>
                    <span style="color: var(--yt-text-secondary); font-size: 13px;">None</span>
                  </c:otherwise>
                </c:choose>
              </td>

             <td style="color: var(--yt-text-secondary); font-size: 13px;">
			  <span><c:out value="${v.createdAtFormatted}"/></span>
			</td>



              <td style="color: var(--yt-text-secondary); font-size: 13px;">
                <c:out value="${v.view}"/>
              </td>

              <td>
                <div class="action-buttons">
                  <a class="action-btn" href="${ctx}/video/edit?id=${v.id}">Edit</a>
                  <a class="action-btn action-btn-danger"
                     href="${ctx}/video-delete?id=${v.id}"
                     onclick="openDeleteModal(event, this.href);">
                    Delete
                  </a>
                </div>
              </td>
            </tr>
          </c:forEach>
          </tbody>
        </table>
      </div>
    </c:otherwise>
  </c:choose>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<script>
  function toggleFilterInput() {
    const input = document.getElementById('filterInput');
    if (input.style.display === 'none' || input.style.display === '') {
      input.style.display = 'block';
      input.focus();
    } else {
      input.value = '';
      input.style.display = 'none';
      applyFilter();
    }
  }

  function applyFilter() {
    const input = document.getElementById('filterInput');
    const filter = (input.value || '').toLowerCase();
    const rows = document.querySelectorAll('.video-list-table tbody tr');

    rows.forEach(row => {
      const titleEl = row.querySelector('.video-title');
      const descEl  = row.querySelector('.video-description');
      const title = titleEl ? titleEl.textContent.toLowerCase() : '';
      const desc  = descEl ? descEl.textContent.toLowerCase() : '';

      row.style.display = (!filter || title.includes(filter) || desc.includes(filter)) ? '' : 'none';
    });
  }

  let deleteUrl = null;
  let deleteModalInstance = null;

  function openDeleteModal(event, url) {
    event.preventDefault();
    deleteUrl = url;
    const modalEl = document.getElementById('deleteConfirmModal');
    deleteModalInstance = new bootstrap.Modal(modalEl);
    deleteModalInstance.show();
  }

  function confirmDelete() {
    if (deleteUrl) window.location.href = deleteUrl;
  }
  
//===== Format LocalDateTime: dd/MM/yyyy (hh:mm AM/PM) =====
  function formatLocalDateTime(raw) {
    if (!raw) return '-';
    const s = String(raw).trim();

    // Accept: 2026-02-08T22:16:00.771371 OR 2026-02-08 22:16:00
    const m = s.match(/^(\d{4})-(\d{1,2})-(\d{1,2})[T\s](\d{1,2}):(\d{1,2})/);
    if (!m) return s;

    const yyyy = m[1];
    const MM = String(m[2]).padStart(2, '0');
    const dd = String(m[3]).padStart(2, '0');

    let hh24 = parseInt(m[4], 10);
    const min = String(m[5]).padStart(2, '0');

    const ampm = hh24 >= 12 ? 'PM' : 'AM';
    let hh12 = hh24 % 12;
    if (hh12 === 0) hh12 = 12;

    const HH = String(hh12).padStart(2, '0');

    return `${dd}/${MM}/${yyyy} (${HH}:${min} ${ampm})`;
  }

  // Apply to all date cells
  document.querySelectorAll('.dt-local').forEach(function (el) {
    const raw = el.getAttribute('data-raw');
    el.textContent = formatLocalDateTime(raw);
  });

</script>

<div class="modal fade" id="deleteConfirmModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Move video to Recently deleted?</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <div class="modal-body">
        <p>This video will be moved to <strong>Recently deleted</strong>.</p>
        <p>You can recall it within <strong>30 days</strong>. After that, it will be permanently removed.</p>
        <p class="mb-0">Do you want to continue?</p>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
        <button type="button" class="btn btn-danger" onclick="confirmDelete();">Delete</button>
      </div>
    </div>
  </div>
</div>

</body>
</html>
