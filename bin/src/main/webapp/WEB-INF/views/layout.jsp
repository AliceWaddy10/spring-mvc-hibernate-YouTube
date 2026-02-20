<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>YouTube</title>

  <!-- Bootstrap CSS -->
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />

  <!-- Bootstrap Icons -->
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet" />

  <!-- Your CSS -->
  <link href="${pageContext.request.contextPath}/resources/css/style.css" rel="stylesheet" />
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
          <div class="d-flex gap-2 overflow-auto yt-scroll-row" id="chipRow">
            <button class="btn btn-sm yt-chip active" data-filter="All">All</button>
            <button class="btn btn-sm yt-chip" data-filter="JavaScript">JavaScript</button>
            <button class="btn btn-sm yt-chip" data-filter="CSS">CSS</button>
            <button class="btn btn-sm yt-chip" data-filter="Bootstrap">Bootstrap</button>
            <button class="btn btn-sm yt-chip" data-filter="UI Design">UI Design</button>
            <button class="btn btn-sm yt-chip" data-filter="Music">Music</button>
            <button class="btn btn-sm yt-chip" data-filter="Gaming">Gaming</button>
            <button class="btn btn-sm yt-chip" data-filter="Study">Study</button>
          </div>
        </div>
      </section>

      <!-- Results meta -->
      <section class="container-fluid py-3">
        <div class="d-flex align-items-center justify-content-between flex-wrap gap-2">
          <h1 class="h6 m-0 text-secondary" id="resultsTitle">Recommended</h1>
          <div class="text-secondary small" id="resultsCount">0 videos</div>
        </div>
      </section>

      <!-- Video grid -->
      <section class="container-fluid pb-4" aria-label="Video grid">
        <div class="row g-3" id="videoGrid">
          <!-- JS renders cards -->
        </div>
      </section>
    </main>
  </div>

  <!-- Bootstrap JS -->
  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

  <!-- Your JS -->
  <script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
</body>
</html>
