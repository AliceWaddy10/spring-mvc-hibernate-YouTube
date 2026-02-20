<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>YouTube - Subscriptions</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet" />
  <link href="${pageContext.request.contextPath}/resources/css/style.css" rel="stylesheet" />

  <style>
    .sub-grid .thumb-wrap { border-radius: 14px; overflow: hidden; background: #f2f2f2; }
    .sub-grid .thumb-img { width: 100%; height: 100%; object-fit: cover; display:block; }

    .sub-meta { display:flex; gap:10px; margin-top:10px; align-items:flex-start; }
    .avatar {
      width:36px; height:36px; border-radius:999px; overflow:hidden;
      background:#e9e9e9; flex:0 0 auto;
      display:flex; align-items:center; justify-content:center;
      font-weight:700; color:#555;
    }
    .avatar img { width:100%; height:100%; object-fit:cover; display:block; }

    .title-row { display:flex; gap:10px; align-items:flex-start; }
    .v-title { font-weight:600; line-height:1.25; max-height:2.5em; overflow:hidden; }
    .kebab {
      border:0; background:transparent; padding:6px 8px; margin-left:auto;
      color:#555;
    }
    .kebab:hover { background:#f3f3f3; border-radius:999px; }

    .v-sub { color:#606060; font-size:0.9rem; }
    .v-sub a { color:#606060; text-decoration:none; }
    .v-sub a:hover { text-decoration:underline; }

    .v-stats { color:#606060; font-size:0.9rem; }

    .topbar { display:flex; align-items:center; justify-content:space-between; gap:12px; }
    .pill {
      border:1px solid #e5e5e5; border-radius:999px; padding:7px 12px;
      background:#fff; font-size:0.9rem;
    }
  </style>
</head>

<body class="yt-body">

  <jsp:include page="include/header.jsp" />

  <div class="yt-layout">
    <jsp:include page="include/sidebar.jsp" />

    <main class="yt-main" aria-label="Content">
      <div class="container-fluid py-3">

        <div class="topbar mb-3">
          <h5 class="m-0 fw-semibold">Latest</h5>
          <a class="pill text-decoration-none text-dark"
		   href="${pageContext.request.contextPath}/subscription/channels">
		  All subscriptions
		</a>

        </div>

        <c:choose>
          <c:when test="${empty videos}">
            <div class="alert alert-light border">
              No videos yet. Subscribe to channels to see new videos here.
            </div>
          </c:when>

          <c:otherwise>
            <div class="row g-4 sub-grid">
              <c:forEach var="v" items="${videos}">
                <div class="col-12 col-sm-6 col-md-4 col-lg-3">

                  <a class="text-decoration-none text-dark"
                     href="${pageContext.request.contextPath}/video/watch?id=${v.id}">

                    <div class="ratio ratio-16x9 thumb-wrap">
                      <img class="thumb-img"
                           src="${pageContext.request.contextPath}/media/${v.thumbnailPath}"
                           alt="thumb"
                           onerror="this.style.display='none';" />
                    </div>

                    <div class="sub-meta">

                      <div class="avatar">
                        <c:choose>
                          <c:when test="${not empty v.channel.profilePath}">
                            <img src="${pageContext.request.contextPath}/media/${v.channel.profilePath}"
                                 alt="avatar"
                                 onerror="this.style.display='none';" />
                          </c:when>
                          <c:otherwise>
                            <c:out value="${fn:substring(v.channel.name,0,1)}" />
                          </c:otherwise>
                        </c:choose>
                      </div>

                      <div style="min-width:0; flex:1;">

                        <div class="title-row">
                          <div class="v-title" title="${fn:escapeXml(v.title)}">
                            <c:out value="${v.title}" />
                          </div>

                          <button type="button" class="kebab" onclick="event.preventDefault();">
                            <i class="bi bi-three-dots-vertical"></i>
                          </button>
                        </div>

                        <div class="v-sub text-truncate">
                          <a href="${pageContext.request.contextPath}/channel/view?id=${v.channel.id}"
                             onclick="event.stopPropagation();">
                            <c:out value="${v.channel.name}" />
                          </a>
                        </div>

                        <div class="v-stats">
                          <c:out value="${v.view}" /> views
                          •
                          <c:out value="${timeAgoMap[v.id]}" />
                        </div>

                      </div>

                    </div>
                  </a>

                </div>
              </c:forEach>
            </div>

            <c:if test="${totalPages > 1}">
              <nav class="mt-4">
                <ul class="pagination pagination-sm">

                  <li class="page-item ${page <= 1 ? 'disabled' : ''}">
                    <a class="page-link"
                       href="${pageContext.request.contextPath}/subscription?page=${page-1}">
                      Prev
                    </a>
                  </li>

                  <c:forEach var="p" begin="1" end="${totalPages}">
                    <li class="page-item ${p == page ? 'active' : ''}">
                      <a class="page-link"
                         href="${pageContext.request.contextPath}/subscription?page=${p}">
                        ${p}
                      </a>
                    </li>
                  </c:forEach>

                  <li class="page-item ${page >= totalPages ? 'disabled' : ''}">
                    <a class="page-link"
                       href="${pageContext.request.contextPath}/subscription?page=${page+1}">
                      Next
                    </a>
                  </li>

                </ul>
              </nav>
            </c:if>

          </c:otherwise>
        </c:choose>

      </div>
    </main>
  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
