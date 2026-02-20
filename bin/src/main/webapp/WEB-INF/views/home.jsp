<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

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
</head>

<body class="yt-body">

  <!-- If not logged in, redirect (UI safe guard) -->
  <c:if test="${empty sessionScope.loginUser}">
    <script>
      window.location.href = "${pageContext.request.contextPath}/login";
    </script>
  </c:if>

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
          <div class="d-flex gap-2 overflow-auto yt-scroll-row" id="chipRow">
            <button class="btn btn-sm yt-chip active" data-filter="All">All</button>
            <button class="btn btn-sm yt-chip" data-filter="Java">Java</button>
            <button class="btn btn-sm yt-chip" data-filter="Spring">Spring</button>
            <button class="btn btn-sm yt-chip" data-filter="Hibernate">Hibernate</button>
            <button class="btn btn-sm yt-chip" data-filter="JSP">JSP</button>
            <button class="btn btn-sm yt-chip" data-filter="Bootstrap">Bootstrap</button>
            <button class="btn btn-sm yt-chip" data-filter="Study">Study</button>
          </div>
        </div>
      </section>

      <!-- Welcome + meta -->
      <section class="container-fluid py-3">
        <div class="d-flex align-items-center justify-content-between flex-wrap gap-2">
          <div>
            <h1 class="h6 m-0 text-secondary" id="resultsTitle">Recommended</h1>
            <div class="small text-muted">
              Welcome, <strong><c:out value="${sessionScope.loginUser.username}" /></strong>
            </div>
          </div>

          <!-- right meta -->
          <div class="text-secondary small" id="resultsCount">
            <c:choose>
              <c:when test="${not empty videos}">
                ${fn:length(videos)} videos
              </c:when>
              <c:otherwise>
                0 videos
              </c:otherwise>
            </c:choose>
          </div>
        </div>
      </section>

      <!-- Video grid -->
      <section class="container-fluid pb-4" aria-label="Video grid">
        <div class="row g-3" id="videoGrid">

          <!-- ✅ If you already have 'videos' from controller -->
          <c:if test="${not empty videos}">
            <c:forEach var="v" items="${videos}">
              <div class="col-12 col-sm-6 col-md-4 col-lg-3">
                <a class="yt-card-link text-decoration-none text-dark"
                   href="${pageContext.request.contextPath}/watch?id=${v.id}">
                  <div class="yt-video-card">

                    <div class="yt-thumb-wrap">
                      <!-- thumbnail -->
                      <img class="yt-thumb"
                           src="${pageContext.request.contextPath}/thumbnail?id=${v.id}"
                           alt="${v.title}"
                           loading="lazy" />

                      <!-- duration -->
                      <span class="yt-duration" data-duration="${v.durationSeconds}">0:00</span>
                    </div>

                    <div class="yt-meta d-flex gap-2 mt-2">
                      <!-- channel avatar -->
                      <div class="yt-channel-avatar">
                        <img
                          src="${pageContext.request.contextPath}/channel/profile?id=${v.channelId}"
                          alt="${v.channelName}"
                          onerror="this.style.display='none'; this.parentElement.classList.add('yt-avatar-fallback'); this.parentElement.textContent='${v.channelName != null && v.channelName.length() > 0 ? v.channelName.substring(0,1) : "Y"}';">
                      </div>

                      <div class="flex-grow-1">
                        <div class="yt-title">
                          <c:out value="${v.title}" />
                        </div>
                        <div class="yt-channel text-muted">
                          <c:out value="${v.channelName}" />
                        </div>
                        <div class="yt-stats text-muted small">
                          <span class="yt-views" data-views="${v.view}"><c:out value="${v.view}" /></span> views
                          • <c:out value="${v.timeAgo}" />
                        </div>
                      </div>
                    </div>

                  </div>
                </a>
              </div>
            </c:forEach>
          </c:if>

          <!-- ✅ If no videos from controller, show demo cards -->
          <c:if test="${empty videos}">
            <div class="col-12">
              <div class="alert alert-light border">
                No videos available yet. (This is your new home layout.)  
                Add videos in DB and return them as <code>model.addAttribute("videos", list)</code>.
              </div>
            </div>

            <!-- Demo cards (static) -->
            <c:forEach var="i" begin="1" end="8">
              <div class="col-12 col-sm-6 col-md-4 col-lg-3">
                <a class="yt-card-link text-decoration-none text-dark" href="#">
                  <div class="yt-video-card">
                    <div class="yt-thumb-wrap">
                      <img class="yt-thumb"
                           src="https://picsum.photos/seed/${i}/640/360"
                           alt="Demo video ${i}" loading="lazy" />
                      <span class="yt-duration">8:12</span>
                    </div>

                    <div class="yt-meta d-flex gap-2 mt-2">
                      <div class="yt-channel-avatar yt-avatar-fallback">Y</div>
                      <div class="flex-grow-1">
                        <div class="yt-title">Demo Video Title ${i}</div>
                        <div class="yt-channel text-muted">Demo Channel</div>
                        <div class="yt-stats text-muted small">12K views • 2 days ago</div>
                      </div>
                    </div>
                  </div>
                </a>
              </div>
            </c:forEach>
          </c:if>

        </div>
      </section>

    </main>
  </div>

  <!-- Bootstrap JS -->
  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<!-- Sidebar toggle JS (NEW) -->
<script src="${pageContext.request.contextPath}/resources/js/sidebar-toggle.js"></script>
  <!-- Your JS -->
  <script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
</body>
</html>
