<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>YouTube - <c:out value="${pageTitle}" /></title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet" />
  <link href="${pageContext.request.contextPath}/resources/css/style.css" rel="stylesheet" />

  <style>
    body{ background:#f8fafc; }
    .yt-section-title{ font-size: 18px; font-weight: 700; margin: 10px 0 12px; }
    .yt-section-wrap{ padding-top: 12px; padding-bottom: 24px; }
    .videos-grid{ margin-top: 10px; }
  </style>
</head>

<body class="yt-body">

  <jsp:include page="include/header.jsp" />

  <div class="yt-layout">

    <jsp:include page="include/sidebar.jsp" />

    <main class="yt-main" aria-label="Explore">

      <div class="container-fluid yt-section-wrap">
		<h4 class="mb-2 d-flex align-items-center gap-2">
  <c:choose>
    <c:when test="${fn:toLowerCase(pageTitle) == 'gaming'}">
      <i class="bi bi-controller fs-4"></i>
    </c:when>
    <c:when test="${fn:toLowerCase(pageTitle) == 'music'}">
      <i class="bi bi-music-note-beamed fs-4"></i>
    </c:when>
    <c:otherwise>
      <i class="bi bi-grid-3x3-gap fs-4"></i>
    </c:otherwise>
  </c:choose>

  <span><c:out value="${pageTitle}" /></span>
</h4>
		
        

        <c:choose>
          <c:when test="${not empty groupedVideos}">

            <c:forEach var="entry" items="${groupedVideos}">
              <c:set var="groupName" value="${entry.key}" />
              <c:set var="videos" value="${entry.value}" />

              <div class="mt-3">
               
                <div class="videos-grid">
                  <c:choose>
                    <c:when test="${not empty videos}">

                      <c:forEach var="v" items="${videos}">

                        <c:set var="chName"
                               value="${(not empty v.channel and not empty v.channel.name) ? v.channel.name : 'YouTube'}" />

                        <c:set var="catName"
                               value="${(not empty v.category and not empty v.category.name) ? v.category.name : 'Uncategorized'}" />

                        <c:set var="thumbPath"
                               value="${empty v.thumbnailPath ? 'thumbnails/default.jpg' : v.thumbnailPath}" />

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

                                <div class="video-meta">
                                  <span class="video-views" data-views="${v.view}">
                                    <c:out value="${v.view}" />
                                  </span> views
                                  •
                                  <c:choose>
                                    <c:when test="${not empty v.createdAt}">
                                      <span class="video-timeago" data-created="${v.createdAt}"></span>
                                    </c:when>
                                    <c:otherwise><span>-</span></c:otherwise>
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
                      <div class="alert alert-light border m-0">No videos in this category yet.</div>
                    </c:otherwise>
                  </c:choose>
                </div>
              </div>
            </c:forEach>

          </c:when>
          <c:otherwise>
            <div class="alert alert-light border">No videos available yet.</div>
          </c:otherwise>
        </c:choose>

      </div>
    </main>
  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

  <script>
    document.addEventListener("DOMContentLoaded", () => {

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

      document.querySelectorAll("[data-views]").forEach(el => el.textContent = formatCount(el.dataset.views));
      document.querySelectorAll("[data-likes]").forEach(el => el.textContent = formatCount(el.dataset.likes));

      function fmtDur(sec){
        sec = parseInt(sec || "0", 10);
        if (isNaN(sec) || sec < 0) sec = 0;
        const h = Math.floor(sec / 3600);
        const m = Math.floor((sec % 3600) / 60);
        const s = sec % 60;
        const mm = h > 0 ? String(m).padStart(2,'0') : String(m);
        const ss = String(s).padStart(2,'0');
        return h > 0 ? `${h}:${mm}:${ss}` : `${mm}:${ss}`;
      }
      document.querySelectorAll("[data-duration]").forEach(el => el.textContent = fmtDur(el.dataset.duration));

      function timeAgo(iso){
        if (!iso) return "";
        const d = new Date(iso.replace(' ', 'T'));
        if (isNaN(d.getTime())) return "";
        const diff = Date.now() - d.getTime();
        const sec = Math.floor(diff/1000);
        const min = Math.floor(sec/60);
        const hr = Math.floor(min/60);
        const day = Math.floor(hr/24);
        const wk = Math.floor(day/7);
        const mo = Math.floor(day/30);
        const yr = Math.floor(day/365);
        if (sec < 60) return `${sec}s ago`;
        if (min < 60) return `${min}m ago`;
        if (hr < 24) return `${hr}h ago`;
        if (day < 7) return `${day}d ago`;
        if (wk < 5) return `${wk}w ago`;
        if (mo < 12) return `${mo}mo ago`;
        return `${yr}y ago`;
      }
      document.querySelectorAll('.video-timeago').forEach(el => el.textContent = timeAgo(el.dataset.created));
    });
  </script>

</body>
</html>
