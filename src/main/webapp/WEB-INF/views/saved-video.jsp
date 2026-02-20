<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Saved videos</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet"/>
  <link href="${ctx}/resources/css/style.css" rel="stylesheet"/>

  <style>
    body { background:#fafafa; }
    .page-wrap { min-height:100vh; }
    .content-wrap { padding:16px; }

    .yt-sidebar{ flex:0 0 240px; width:240px; }
    @media (max-width: 768px){
      .yt-sidebar{ flex:0 0 84px; width:84px; }
    }

    .page-title{ font-size:22px; font-weight:700; margin:6px 0 14px; }

    /* ✅ GRID */
    .video-grid{
      display:grid;
      grid-template-columns:repeat(auto-fill, 360px);
      gap:18px;
      justify-content:flex-start;
      align-items:start;
    }
    @media (max-width: 420px){
      .video-grid{ grid-template-columns: 1fr; }
    }

    .video-card-link{ text-decoration:none; color:inherit; display:block; }

    .video-card{
      border-radius:14px;
      overflow:hidden;
      box-shadow:0 6px 20px rgba(0,0,0,.06);
      border:0;
      background:#fff;
      position:relative;
    }

    .thumb-wrap{ position:relative; }
    .thumb{
      width:100%;
      aspect-ratio:16/9;
      object-fit:cover;
      display:block;
      background:#eee;
    }

    .video-duration{
      position:absolute;
      right:10px;
      bottom:10px;
      background:rgba(0,0,0,.75);
      color:#fff;
      font-size:12px;
      font-weight:600;
      padding:2px 6px;
      border-radius:6px;
      line-height:1.2;
      letter-spacing:.2px;
      z-index:2;
      pointer-events:none;
    }

    .video-body{ padding:12px 12px 14px; }

    .video-info{
      display:flex;
      gap:10px;
      align-items:flex-start;
    }

    .channel-avatar{
      width:36px;
      height:36px;
      border-radius:999px;
      overflow:hidden;
      flex:0 0 36px;
      display:flex;
      align-items:center;
      justify-content:center;
      background:#e9ecef;
      color:#495057;
      font-weight:700;
      font-size:14px;
      user-select:none;
    }
    .channel-avatar img{
      width:100%;
      height:100%;
      object-fit:cover;
      display:block;
    }

    .video-details{ min-width:0; flex:1; }

    .vtitle{
      font-size:14px;
      font-weight:700;
      margin:0 0 4px;
      line-height:1.25;
      display:-webkit-box;
      -webkit-line-clamp:2;
      -webkit-box-orient:vertical;
      overflow:hidden;
    }

    .meta{
      font-size:12px;
      color:#6c757d;
      display:flex;
      gap:8px;
      flex-wrap:wrap;
      align-items:center;
    }
    .meta .ch{
      max-width:180px;
      overflow:hidden;
      text-overflow:ellipsis;
      white-space:nowrap;
    }

    /* ✅ remove saved btn like your photo (X button) */
    .remove-save-btn{
      border:0;
      background:transparent;
      color:#6c757d;
      width:34px;
      height:34px;
      border-radius:999px;
      display:flex;
      align-items:center;
      justify-content:center;
      cursor:pointer;
      margin-left:auto;
      flex:0 0 auto;
    }
    .remove-save-btn:hover{
      background:#f1f3f5;
      color:#111;
    }

    .empty-box{
      background:#fff;
      border:1px dashed #d0d7de;
      border-radius:14px;
      padding:26px;
      text-align:center;
    }
  </style>
</head>

<body class="page-wrap">

  <jsp:include page="include/header.jsp"/>

  <div class="d-flex">

    <jsp:include page="include/sidebar.jsp">
      <jsp:param name="activeSection" value="saved-videos"/>
    </jsp:include>

    <main class="flex-grow-1 content-wrap">
      <div class="container-fluid">

        <div class="d-flex align-items-center justify-content-between mb-2">
          <div>
            <div class="page-title">Saved videos</div>
            <div class="text-muted small">
              <c:out value="${fn:length(videos)}"/> video(s)
            </div>
          </div>

          <a href="${ctx}/home" class="btn btn-sm btn-outline-secondary">
            <i class="bi bi-house-door"></i> Home
          </a>
        </div>

        <c:choose>
          <c:when test="${empty videos}">
            <div class="empty-box">
              <div class="fs-5 fw-bold mb-2">No saved videos yet</div>
              <div class="text-muted mb-3">Save videos to watch later.</div>
              <a class="btn btn-primary" href="${ctx}/home">Browse videos</a>
            </div>
          </c:when>

          <c:otherwise>
            <div class="video-grid">
              <c:forEach var="v" items="${videos}">

                <c:set var="chName"
                       value="${(not empty v.channel and not empty v.channel.name) ? v.channel.name : 'YouTube'}" />
                <c:set var="chInitial" value="${fn:substring(chName,0,1)}" />

                <div class="video-card">

                  <!-- ✅ clickable thumbnail/title link -->
                  <a class="video-card-link" href="${ctx}/video/watch?id=${v.id}">

                    <div class="thumb-wrap">
                      <c:choose>
                        <c:when test="${not empty v.thumbnailPath}">
                          <img class="thumb"
                               src="${ctx}/video/thumbnail?id=${v.id}"
                               alt="thumbnail"
                               onerror="this.onerror=null;this.src='data:image/svg+xml;utf8,<svg xmlns=%22http://www.w3.org/2000/svg%22 width=%22480%22 height=%22270%22 viewBox=%220 0 480 270%22><rect width=%22480%22 height=%22270%22 fill=%22%23eeeeee%22/><text x=%2250%25%22 y=%2250%25%22 dominant-baseline=%22middle%22 text-anchor=%22middle%22 fill=%22%23999999%22 font-size=%2220%22 font-family=%22Arial%22>no thumbnail</text></svg>';" />
                        </c:when>
                        <c:otherwise>
                          <div class="thumb d-flex align-items-center justify-content-center">
                            <i class="bi bi-image fs-2 text-secondary"></i>
                          </div>
                        </c:otherwise>
                      </c:choose>

                      <div class="video-duration" data-duration="${v.durationSeconds}">0:00</div>
                    </div>

                    <div class="video-body">
                      <div class="video-info">

                        <div class="channel-avatar">
                          <c:choose>
                            <c:when test="${not empty v.channel and not empty v.channel.profilePath}">
                              <img src="${pageContext.request.contextPath}/media/${v.channel.profilePath}"
                                   alt="<c:out value='${chName}'/>"
                                   onerror="this.style.display='none'; this.parentElement.textContent='${chInitial}';" />
                            </c:when>
                            <c:otherwise>
                              <c:out value="${chInitial}"/>
                            </c:otherwise>
                          </c:choose>
                        </div>

                        <div class="video-details">
                          <p class="vtitle"><c:out value="${v.title}"/></p>

                          <div class="meta">
                            <span class="ch"><c:out value="${chName}"/></span>

                            <span>
                              <c:out value="${v.view != null ? v.view : 0}"/> views
                            </span>

                            <span>•</span>

                            <c:choose>
                              <c:when test="${not empty v.createdAt}">
                                <span class="video-timeago" data-created="${v.createdAt}"></span>
                              </c:when>
                              <c:otherwise>
                                <span>-</span>
                              </c:otherwise>
                            </c:choose>
                          </div>
                        </div>

                      </div>
                    </div>

                  </a>

                  <!-- ✅ Remove saved button (X) - NOT inside link -->
                  <!-- Change action URL to your unsave endpoint -->
                  <form action="${ctx}/saved-video/remove" method="post"
                        onsubmit="event.stopPropagation(); return confirm('Remove from saved?');"
                        style="position:absolute; right:12px; bottom:12px; margin:0;">
                    <input type="hidden" name="videoId" value="${v.id}" />
                    <button type="submit" class="remove-save-btn" aria-label="Remove saved">
                      <i class="bi bi-x-lg"></i>
                    </button>
                  </form>

                </div>

              </c:forEach>
            </div>
          </c:otherwise>
        </c:choose>

      </div>
    </main>

  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

  <script>
    document.addEventListener("DOMContentLoaded", () => {

      /* duration */
      function formatDuration(sec){
        sec = parseInt(sec || "0", 10);
        if (isNaN(sec) || sec < 0) sec = 0;

        const h = Math.floor(sec / 3600);
        const m = Math.floor((sec % 3600) / 60);
        const s = sec % 60;

        if (h > 0) return h + ":" + String(m).padStart(2,"0") + ":" + String(s).padStart(2,"0");
        return String(m).padStart(2,"0") + ":" + String(s).padStart(2,"0");
      }
      document.querySelectorAll(".video-duration[data-duration]").forEach(el => {
        el.textContent = formatDuration(el.dataset.duration);
      });

      /* timeago */
      function normalizeLocalDateTime(str) {
        if (!str) return null;
        let s = String(str).trim();
        s = s.replace(/(\.\d{3})\d+$/, "$1");
        s = s.replace(/\.(\d)$/, ".$100");
        s = s.replace(/\.(\d{2})$/, ".$10");
        return s;
      }

      function timeAgoFromDate(date) {
        const now = new Date();
        const diffSec = Math.round((date - now) / 1000);
        const rtf = new Intl.RelativeTimeFormat('en', { numeric: 'auto' });

        const abs = Math.abs(diffSec);
        if (abs < 60) return rtf.format(diffSec, 'second');

        const diffMin = Math.round(diffSec / 60);
        if (Math.abs(diffMin) < 60) return rtf.format(diffMin, 'minute');

        const diffHr = Math.round(diffMin / 60);
        if (Math.abs(diffHr) < 24) return rtf.format(diffHr, 'hour');

        const diffDay = Math.round(diffHr / 24);
        if (Math.abs(diffDay) < 7) return rtf.format(diffDay, 'day');

        const diffWeek = Math.round(diffDay / 7);
        if (Math.abs(diffWeek) < 4) return rtf.format(diffWeek, 'week');

        const diffMonth = Math.round(diffDay / 30);
        if (Math.abs(diffMonth) < 12) return rtf.format(diffMonth, 'month');

        const diffYear = Math.round(diffDay / 365);
        return rtf.format(diffYear, 'year');
      }

      document.querySelectorAll(".video-timeago[data-created]").forEach(el => {
        const raw = el.dataset.created;
        const normalized = normalizeLocalDateTime(raw);
        const d = new Date(normalized);
        if (isNaN(d.getTime())) { el.textContent = raw; return; }
        el.textContent = timeAgoFromDate(d);
      });

    });
  </script>

</body>
</html>
