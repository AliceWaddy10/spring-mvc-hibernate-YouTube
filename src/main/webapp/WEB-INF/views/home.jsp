<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>YouTube - Home</title>

  <!-- Bootstrap CSS -->
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
  <!-- Bootstrap Icons -->
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet" />

  <!-- Your CSS -->
  <link href="${pageContext.request.contextPath}/resources/css/style.css" rel="stylesheet" />

  <style>
    .yt-chips { margin-bottom: 10px; }
    .videos-grid { margin-top: 10px; }

    /* ✅ FIX: chips horizontal scroll (mouse + drag) */
    .yt-scroll-row{
      overflow-x: auto;
      overflow-y: hidden;
      -webkit-overflow-scrolling: touch;
      scrollbar-width: none;
      display: flex;
      flex-wrap: nowrap !important; /* IMPORTANT */
      white-space: nowrap;
      cursor: grab;
    }
    .yt-scroll-row::-webkit-scrollbar { display: none; }

    .yt-scroll-row.dragging{
      cursor: grabbing;
      user-select: none;
    }

    /* keep each chip size */
    .yt-scroll-row .yt-chip{
      flex: 0 0 auto;
    }
  </style>
</head>

<body class="yt-body">

  <!-- Header include -->
  <jsp:include page="include/header.jsp" />

  <!-- Layout -->
  <div class="yt-layout">

    <!-- Sidebar include -->
    <jsp:include page="include/sidebar.jsp" />

    <!-- Main -->
    <main class="yt-main" aria-label="Content">

      <!-- Category chips -->
      <section class="yt-chips bg-white border-bottom" aria-label="Categories">
        <div class="container-fluid py-2">
          <div class="d-flex gap-2 yt-scroll-row" id="chipRow">

            <!-- All -->
            <button class="yt-chip active" type="button" data-filter="__all">
              <span class="yt-spec-touch-feedback-shape">
                <span class="yt-spec-touch-feedback-shape__fill"></span>
              </span>
              <span class="yt-chip__text">All</span>
            </button>

            <!-- Dynamic categories -->
            <c:forEach var="cat" items="${categories}">
              <button class="yt-chip" type="button" data-filter="${fn:escapeXml(cat.name)}">
                <span class="yt-spec-touch-feedback-shape">
                  <span class="yt-spec-touch-feedback-shape__fill"></span>
                </span>
                <span class="yt-chip__text"><c:out value="${cat.name}" /></span>
              </button>
            </c:forEach>

          </div>
        </div>
      </section>

      <!-- Video grid -->
      <section class="container-fluid pb-4" aria-label="Video grid">
        <div class="videos-grid" id="videosGrid">

          <c:choose>
            <c:when test="${not empty videos}">
              <c:forEach var="v" items="${videos}">

                <c:set var="chName"
                       value="${(not empty v.channel and not empty v.channel.name) ? v.channel.name : 'YouTube'}" />

                <c:set var="catName"
                       value="${(not empty v.category and not empty v.category.name) ? v.category.name : 'Uncategorized'}" />

                <!-- safe thumbnail path -->
                <c:set var="thumbPath"
                       value="${empty v.thumbnailPath ? 'thumbnails/default.jpg' : v.thumbnailPath}" />

                <!-- ✅ SAFE likes using likeCountMap[videoId] -->
                <c:set var="safeLikeCount"
                       value="${empty likeCountMap ? 0 : (empty likeCountMap[v.id] ? 0 : likeCountMap[v.id])}" />

                <a class="video-card-link"
                   data-category="${fn:escapeXml(catName)}"
                   href="${pageContext.request.contextPath}/video/watch?id=${v.id}">
                  <div class="video-card">

                    <div class="thumbnail">
                      <img src="${pageContext.request.contextPath}/media/${thumbPath}"
                           alt="<c:out value='${v.title}'/>"
                           loading="lazy"
                           onerror="this.onerror=null; this.src='${pageContext.request.contextPath}/resources/img/no-thumbnail.png';" />

                      <div class="video-duration" data-duration="${v.durationSeconds}">0:00</div>
                    </div>

                    <div class="video-info">

                      <!-- channel avatar -->
                      <div class="channel-avatar">
                        <c:choose>
                          <c:when test="${not empty v.channel and not empty v.channel.profilePath}">
                            <img src="${pageContext.request.contextPath}/media/${v.channel.profilePath}"
                                 alt="<c:out value='${chName}'/>"
                                 onerror="this.style.display='none';
                                          this.parentElement.classList.add('fallback');
                                          this.parentElement.textContent='${fn:substring(chName,0,1)}';" />
                          </c:when>
                          <c:otherwise>
                            ${fn:substring(chName,0,1)}
                          </c:otherwise>
                        </c:choose>
                      </div>

                      <div class="video-details">
                        <div class="video-title"><c:out value="${v.title}" /></div>
                        <div class="channel-name"><c:out value="${chName}" /></div>

                        <!-- ✅ views • timeAgo • likes -->
                        <div class="video-meta">
                          <span class="video-views" data-views="${v.view}">
                            <c:out value="${v.view}" />
                          </span> views
                          •
                          <c:choose>
                            <c:when test="${not empty v.createdAt}">
                              <span class="video-timeago" data-created="${v.createdAt}"></span>
                            </c:when>
                            <c:otherwise>
                              <span>-</span>
                            </c:otherwise>
                          </c:choose>
                          •
                          <span class="video-likes" data-likes="${safeLikeCount}">
                            <c:out value="${safeLikeCount}" />
                          </span> likes
                        </div>
                      </div>

                    </div>

                  </div>
                </a>

              </c:forEach>
            </c:when>

            <c:otherwise>
              <div class="alert alert-light border m-0">
                No videos available yet.
              </div>
            </c:otherwise>
          </c:choose>

        </div>

        <div id="videosNoResults" class="videos-no-results" style="display:none;">
          No videos match your category.
        </div>
      </section>

    </main>
  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

  <script>
    document.addEventListener("DOMContentLoaded", () => {

      /* ✅ FIX: Make chips scroll with mouse wheel + drag */
      const chipRow = document.getElementById("chipRow");
      if (chipRow) {
        // mouse wheel => horizontal scroll
        chipRow.addEventListener("wheel", (e) => {
          // if user is using vertical wheel, convert to horizontal
          if (Math.abs(e.deltaY) > Math.abs(e.deltaX)) {
            chipRow.scrollLeft += e.deltaY;
            e.preventDefault();
          }
        }, { passive: false });

        // drag to scroll
        let isDown = false;
        let startX = 0;
        let scrollLeft = 0;

        chipRow.addEventListener("mousedown", (e) => {
          isDown = true;
          chipRow.classList.add("dragging");
          startX = e.pageX - chipRow.offsetLeft;
          scrollLeft = chipRow.scrollLeft;
        });

        chipRow.addEventListener("mouseleave", () => {
          isDown = false;
          chipRow.classList.remove("dragging");
        });

        chipRow.addEventListener("mouseup", () => {
          isDown = false;
          chipRow.classList.remove("dragging");
        });

        chipRow.addEventListener("mousemove", (e) => {
          if (!isDown) return;
          e.preventDefault();
          const x = e.pageX - chipRow.offsetLeft;
          const walk = (x - startX);
          chipRow.scrollLeft = scrollLeft - walk;
        });
      }

      /* ===== format views/likes ===== */
      function formatCount(n){
        n = parseInt(n || "0", 10);
        if (isNaN(n) || n < 0) n = 0;
        if (n < 1000) return String(n);
        const units = ["K","M","B","T"];
        let unitIndex = -1;
        let val = n;
        while (val >= 1000 && unitIndex < units.length - 1){
          val = val / 1000;
          unitIndex++;
        }
        const rounded = val >= 10 ? Math.round(val) : Math.round(val * 10) / 10;
        return String(rounded).replace(/\.0$/, "") + units[unitIndex];
      }

      document.querySelectorAll("[data-views]").forEach(el => {
        el.textContent = formatCount(el.dataset.views);
      });
      document.querySelectorAll("[data-likes]").forEach(el => {
        el.textContent = formatCount(el.dataset.likes);
      });

      /* ===== duration ===== */
      function formatDuration(sec){
        sec = parseInt(sec || "0", 10);
        const h = Math.floor(sec / 3600);
        const m = Math.floor((sec % 3600) / 60);
        const s = sec % 60;
        if (h > 0) return h + ":" + String(m).padStart(2,"0") + ":" + String(s).padStart(2,"0");
        return m + ":" + String(s).padStart(2,"0");
      }
      document.querySelectorAll(".video-duration[data-duration]").forEach(el => {
        el.textContent = formatDuration(el.dataset.duration);
      });

      /* ===== timeago ===== */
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

      /* ===== category filter ===== */
      function applyCategoryFilter(filter) {
        const links = Array.from(document.querySelectorAll(".video-card-link"));
        let shown = 0;

        links.forEach(a => {
          const cat = (a.dataset.category || "").trim();
          const ok = (filter === "__all") || (cat.toLowerCase() === String(filter).toLowerCase());
          a.style.display = ok ? "" : "none";
          if (ok) shown++;
        });

        const noRes = document.getElementById("videosNoResults");
        if (noRes) noRes.style.display = (shown === 0) ? "" : "none";
      }

      document.querySelectorAll("#chipRow .yt-chip").forEach(btn => {
        btn.addEventListener("click", () => {
          document.querySelectorAll("#chipRow .yt-chip").forEach(b => b.classList.remove("active"));
          btn.classList.add("active");
          applyCategoryFilter(btn.dataset.filter);
        });
      });

      applyCategoryFilter("__all");
    });
  </script>

</body>
</html>
