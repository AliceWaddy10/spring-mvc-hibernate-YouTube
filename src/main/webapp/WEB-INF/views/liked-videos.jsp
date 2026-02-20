<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>

<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Liked videos</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">

  <!-- Bootstrap + Icons -->
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet"/>

  <!-- Your global CSS (contains yt-body, yt-layout, sidebar styles) -->
  <link href="${pageContext.request.contextPath}/resources/css/style.css" rel="stylesheet"/>

  <style>
    /* ✅ Only page-specific styles (do NOT override global layout/sidebar) */

    .liked-header{
      font-size: 24px;
      font-weight: 600;
      margin: 8px 0 16px;
      color:#0f0f0f;
    }

    .liked-card{
      background:#fff;
      border:1px solid #e9e9e9;
      border-radius: 14px;
      padding: 12px;
      margin-bottom: 12px;

      display:flex;
      gap: 14px;
      align-items:flex-start;
    }

    .liked-thumb{
      width: 180px;
      height: 100px;
      border-radius: 10px;
      overflow:hidden;
      background:#ddd;
      flex: 0 0 auto;
    }

    .liked-thumb img{
      width:100%;
      height:100%;
      object-fit: cover;
      display:block;
    }

    .liked-info{ flex:1; min-width:0; }

    .liked-title{
      font-size: 15px;
      font-weight: 600;
      margin: 0 0 6px 0;
      color:#0f0f0f;

      overflow:hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }

    .liked-meta{
      font-size: 13px;
      color:#606060;

      overflow:hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }

    .liked-actions{ flex:0 0 auto; }

    .liked-remove{
      border:0;
      background:transparent;
      width: 34px;
      height: 34px;
      border-radius: 999px;
      display:flex;
      align-items:center;
      justify-content:center;
      color:#606060;
      cursor:pointer;
    }
    .liked-remove:hover{
      background:#f2f2f2;
      color:#0f0f0f;
    }

    @media (max-width: 768px){
      .liked-thumb{ width: 150px; height: 84px; }
    }
  </style>
</head>

<body class="yt-body">

  <%@ include file="include/header.jsp" %>

  <!-- ✅ Use your global layout grid (same as home.jsp) -->
  <div class="yt-layout">

    <!-- SIDEBAR -->
    <jsp:include page="include/sidebar.jsp">
      <jsp:param name="activeSection" value="liked-videos"/>
    </jsp:include>

    <!-- MAIN -->
    <main class="p-4">

      <div class="liked-header">
        Liked videos
        <c:if test="${not empty likedVideos}">
          (${fn:length(likedVideos)})
        </c:if>
      </div>

      <c:if test="${empty likedVideos}">
        <div class="text-muted">You haven’t liked any videos yet.</div>
      </c:if>

      <c:forEach var="v" items="${likedVideos}">
        <div class="liked-card">

          <a href="${pageContext.request.contextPath}/video/watch?id=${v.id}" class="text-decoration-none">
            <div class="liked-thumb">
              <img src="${pageContext.request.contextPath}/video/thumbnail?id=${v.id}" alt="${v.title}">
            </div>
          </a>

          <div class="liked-info">
            <div class="liked-title">${v.title}</div>
            <div class="liked-meta">
              ${v.channelName} • ${v.view} views
              <c:if test="${not empty v.timeAgo}">
                • ${v.timeAgo}
              </c:if>
            </div>
          </div>

          <div class="liked-actions">
            <form method="post" action="${pageContext.request.contextPath}/video/liked">
              <input type="hidden" name="action" value="unlike">
              <input type="hidden" name="videoId" value="${v.id}">
              <button type="submit" class="liked-remove" title="Remove">
                <i class="bi bi-x-lg"></i>
              </button>
            </form>
          </div>

        </div>
      </c:forEach>

    </main>
  </div>

</body>
</html>
