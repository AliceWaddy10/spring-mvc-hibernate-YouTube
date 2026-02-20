<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Recently deleted - ${channel.name}</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">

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

        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            background-color: var(--yt-bg);
            color: var(--yt-text);
            font-family: 'Roboto', Arial, sans-serif;
        }

        .sidebar {
            position: fixed;
            top: 64px;
            left: 0;
            width: var(--yt-sidebar-width);
            height: calc(100vh - 64px);
            background-color: var(--yt-white);
            border-right: 1px solid var(--yt-border);
            overflow-y: auto;
            padding: 12px 0;
        }

        .main-content {
            margin-left: var(--yt-sidebar-width);
            margin-top: 64px;
            padding: 24px;
            min-height: calc(100vh - 64px);
        }

        .content-header { margin-bottom: 24px; }

        .content-title {
            font-size: 20px;
            font-weight: 400;
            color: var(--yt-text);
            margin-bottom: 4px;
        }

        .content-subtitle {
            font-size: 14px;
            color: var(--yt-text-secondary);
        }

        .video-list-table {
            background-color: var(--yt-white);
            border-radius: 8px;
            overflow: hidden;
        }

        /* ✅ FIX: Make sure Actions column has space so button is visible */
        th.actions-col, td.actions-col { width: 140px; min-width: 140px; white-space: nowrap; }

        /* ✅ FIX: Force restore button to be visible even if other CSS overrides Bootstrap */
        a.restore-btn{
            display: inline-block !important;
            padding: 6px 10px !important;
            border-radius: 6px !important;
            background: #198754 !important;
            color: #fff !important;
            text-decoration: none !important;
            font-size: 12px !important;
            font-weight: 600 !important;
            line-height: 1.2 !important;
        }
        a.restore-btn:hover{ filter: brightness(0.95); }

        /* Thumbnail fallback */
        .thumb-box{
            width:120px; height:80px;
            border: 1px solid #e5e5e5;
            border-radius: 6px;
            background:#f3f3f3;
            display:flex;
            align-items:center;
            justify-content:center;
            overflow:hidden;
        }
        .thumb-box img{ width:120px; height:80px; object-fit:cover; display:block; }
        .thumb-placeholder{ color:#888; font-size:12px; }

        @media (max-width: 1024px) {
            .sidebar { width: 72px; }
            .main-content { margin-left: 72px; }
        }

        @media (max-width: 768px) {
            .sidebar { transform: translateX(-100%); }
            .sidebar.sidebar-open { transform: translateX(0); }
            .main-content { margin-left: 0; }
        }
    </style>
</head>

<body>

<!-- Top Navbar -->
<jsp:include page="include/studio-header.jsp" />

<!-- Sidebar -->
<jsp:include page="include/studio-sidebar.jsp" />

<!-- Main Content -->
<div class="main-content">
    <div class="content-header">
        <h1 class="content-title">Recently deleted videos – ${channel.name}</h1>
        <div class="content-subtitle">
            Videos are kept for 30 days, then deleted permanently.
        </div>
    </div>

    <c:if test="${empty deletedVideos}">
        <div class="video-list-table">
            <div class="alert alert-info mb-0">
                No recently deleted videos.
            </div>
        </div>
    </c:if>

    <c:if test="${not empty deletedVideos}">
        <div class="video-list-table">
            <div class="card shadow-sm">
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                            <tr>
                                <th>Thumbnail</th>
                                <th>Title</th>
                                <th>Deleted at</th>
                                <th>Views</th>
                                <th>Duration</th>
                                <th class="actions-col">Actions</th>
                            </tr>
                            </thead>
                            <tbody>
                            <c:forEach var="v" items="${deletedVideos}">
                                <tr>
                                    <td>
                                        <div class="thumb-box">
                                            <c:choose>
                                                <c:when test="${not empty v.thumbnailPath}">
                                                   <img src="${pageContext.request.contextPath}/media/${v.thumbnailPath}" alt="thumb">

                                                </c:when>
                                                <c:otherwise>
                                                    <span class="thumb-placeholder">No thumb</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </td>

                                    <td><c:out value="${v.title}"/></td>

                                    <td>
                                        <c:choose>
                                            <c:when test="${not empty v.deletedAtDate}">
                                                <fmt:formatDate value="${v.deletedAtDate}" pattern="dd-MM-yyyy (hh:mm a)" />
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-muted">-</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>

                                    <td><c:out value="${v.view}"/></td>

                                <td>
  <c:choose>
    <c:when test="${v.durationSeconds != null && v.durationSeconds > 0}">

      <!-- hours, minutes, seconds -->
      <fmt:parseNumber var="hh" value="${v.durationSeconds div 3600}" integerOnly="true"/>
      <fmt:parseNumber var="mm" value="${(v.durationSeconds mod 3600) div 60}" integerOnly="true"/>
      <c:set var="ss" value="${v.durationSeconds mod 60}" />

      <!-- If >= 1 hour => h:mm:ss, else => m:ss -->
      <c:choose>
        <c:when test="${hh gt 0}">
          <c:out value="${hh}"/>:
          <c:if test="${mm lt 10}">0</c:if><c:out value="${mm}"/>:
          <c:if test="${ss lt 10}">0</c:if><c:out value="${ss}"/>
        </c:when>
        <c:otherwise>
          <c:out value="${mm}"/>:
          <c:if test="${ss lt 10}">0</c:if><c:out value="${ss}"/>
        </c:otherwise>
      </c:choose>

    </c:when>

    <c:otherwise>
      <span class="text-muted">0:00</span>
    </c:otherwise>
  </c:choose>
</td>




                                    <!-- ✅ FIXED Actions cell -->
                                    <td class="actions-col">
                                        <a class="restore-btn"
                                           href="${pageContext.request.contextPath}/video/restore?id=${v.id}"
                                           onclick="return confirm('Restore this video?');">
                                            <i class="bi bi-arrow-counterclockwise me-1"></i>Restore
                                        </a>
                                    </td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </c:if>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function toggleSidebar() {
        const sidebar = document.getElementById('sidebar');
        if (sidebar) sidebar.classList.toggle('sidebar-open');
    }
</script>

</body>
</html>
