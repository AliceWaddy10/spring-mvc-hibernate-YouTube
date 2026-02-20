<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>My Channels</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet"/>
  <link href="${pageContext.request.contextPath}/resources/css/style.css" rel="stylesheet"/>

  <style>
    .page-title { font-size: 24px; font-weight: 500; }
    .channels-grid{ display:flex; flex-wrap:wrap; gap:20px; align-items:flex-start; }

    .channel-card{
      width:360px; max-width:100%;
      background:#fff; border-radius:16px; border:1px solid #e5e5e5;
      padding:16px 20px; box-shadow:0 1px 0 rgba(0,0,0,0.04);
    }
    .channel-card:hover{ box-shadow:0 4px 14px rgba(0,0,0,0.08); border-color:#dedede; }

    .channel-avatar{
      width:64px;height:64px;border-radius:50%;
      overflow:hidden;margin-right:16px;flex-shrink:0;
      background:#ddd;display:flex;align-items:center;justify-content:center;
      font-weight:700;color:#444;text-transform:uppercase;
    }
    .channel-avatar img{ width:100%;height:100%;object-fit:cover;display:block; }

    .status-pill{
      border-radius:999px; padding:4px 12px; font-size:13px;
      border:1px solid transparent; white-space:nowrap;
      display:inline-flex; align-items:center; gap:6px;
    }
    .status-active{ background:#e6f4ea; color:#137333; border-color:#c6e9c0; }
    .status-deactivated{ background:#fff3cd; color:#856404; border-color:#ffeeba; }
    .status-banned{ background:#fde7e9; color:#b00020; border-color:#f5b5bd; }

    .channel-actions{
      display:flex; justify-content:space-between; align-items:center;
      gap:10px; flex-wrap:wrap;
    }

    .btn-pill{ border-radius:999px; padding-left:14px; padding-right:14px; }

    .channel-desc{
      min-height:22px; max-height:44px; overflow:hidden;
      display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical;
    }

    /* ✅ muted/disabled clickable UI */
    .mute-btn{
      pointer-events:none !important;
      cursor:not-allowed !important;
      opacity:.55 !important;
      filter: grayscale(60%);
    }
    .mute-form{
      pointer-events:none !important;
      opacity:.55 !important;
      filter: grayscale(60%);
    }
  </style>
</head>

<body class="yt-body">

  <jsp:include page="/WEB-INF/views/include/header.jsp"/>

  <div class="yt-layout">
    <jsp:include page="/WEB-INF/views/include/sidebar.jsp"/>

    <main class="p-3 p-md-4">
      <div class="d-flex justify-content-between align-items-center mb-3">
        <h3 class="page-title m-0">My Channels</h3>

        <a href="${pageContext.request.contextPath}/channel/new"
           class="btn btn-info text-white rounded-pill px-4">
          <i class="bi bi-plus-lg me-2"></i> Create Channel
        </a>
      </div>

      <c:if test="${param.blockedStudio == 'true'}">
        <div class="alert alert-danger">
          This channel is banned or deactivated, so you can’t open Studio/Dashboard.
        </div>
      </c:if>

      <hr/>

      <!-- ✅ safe fallback: if controller sends "channels" or "myChannels" -->
      <c:if test="${empty myChannels && not empty channels}">
        <c:set var="myChannels" value="${channels}" />
      </c:if>

      <c:if test="${empty myChannels}">
        <p class="text-muted mb-0">You have no channels yet.</p>
      </c:if>

      <div class="channels-grid">
        <c:forEach var="ch" items="${myChannels}">
          <c:set var="chName" value="${empty ch.name ? 'Channel' : ch.name}" />
          <c:set var="chInitial" value="${fn:substring(chName,0,1)}" />

          <!-- ✅ flags -->
          <c:set var="isBanned" value="${ch.ban}" />
          <c:set var="isDeactivated" value="${ch.deactivate}" />
          <c:set var="blockStudio" value="${isBanned or isDeactivated}" />

          <div class="channel-card">
            <div class="d-flex">

              <!-- ✅ Avatar: use hasProfile from ChannelMini/ChannelEntity -->
              <div class="channel-avatar">
                <c:choose>
                  <c:when test="${ch.hasProfile}">
                    <img src="${pageContext.request.contextPath}/channel/profile?id=${ch.id}"
                         alt="${chName}"
                         onerror="this.style.display='none'; this.parentElement.textContent='${chInitial}';">
                  </c:when>
                  <c:otherwise>
                    <c:out value="${chInitial}" />
                  </c:otherwise>
                </c:choose>
              </div>

              <div class="flex-grow-1">

                <div>
                  <!-- ✅ If banned/deactivated -> go public channel page, not dashboard -->
                  <a href="${pageContext.request.contextPath}${blockStudio ? '/channel?id=' : '/channel/dashboard?channelId='}${ch.id}"
                     class="fw-semibold text-decoration-none">
                    <c:out value="${chName}"/>
                  </a>
                </div>

                <div class="mt-2 text-muted channel-desc">
                  <c:out value="${ch.description}"/>
                </div>

                <hr class="my-3"/>

                <div class="channel-actions">

                  <!-- ✅ status -->
                  <c:choose>
                    <c:when test="${isBanned}">
                      <span class="status-pill status-banned">
                        <i class="bi bi-shield-x"></i> Banned
                      </span>
                    </c:when>
                    <c:when test="${isDeactivated}">
                      <span class="status-pill status-deactivated">
                        <i class="bi bi-exclamation-circle"></i> Deactivated
                      </span>
                    </c:when>
                    <c:otherwise>
                      <span class="status-pill status-active">
                        <i class="bi bi-check-circle"></i> Active
                      </span>
                    </c:otherwise>
                  </c:choose>

                  <!-- ✅ Dashboard -->
                  <c:choose>
                    <c:when test="${blockStudio}">
                      <a class="btn btn-outline-secondary btn-sm btn-pill mute-btn"
                         href="#"
                         title="Banned/Deactivated channels cannot open Studio">
                        <i class="bi bi-speedometer2 me-1"></i> Dashboard
                      </a>
                    </c:when>
                    <c:otherwise>
                      <a href="${pageContext.request.contextPath}/channel/dashboard?channelId=${ch.id}"
                         class="btn btn-outline-secondary btn-sm btn-pill">
                        <i class="bi bi-speedometer2 me-1"></i> Dashboard
                      </a>
                    </c:otherwise>
                  </c:choose>

                  <!-- ✅ Edit (mute when banned) -->
                  <c:choose>
                    <c:when test="${isBanned}">
                      <a href="#"
                         class="btn btn-outline-secondary btn-sm btn-pill mute-btn"
                         title="This channel is banned. Editing is disabled.">
                        <i class="bi bi-pencil me-1"></i> Edit
                      </a>
                    </c:when>
                    <c:otherwise>
                      <a href="${pageContext.request.contextPath}/channel/edit?id=${ch.id}"
                         class="btn btn-outline-secondary btn-sm btn-pill">
                        <i class="bi bi-pencil me-1"></i> Edit
                      </a>
                    </c:otherwise>
                  </c:choose>

                  <!-- ✅ Deactivate/Reactivate (mute when banned) -->
                  <c:choose>
                    <c:when test="${isBanned}">
                      <form class="m-0 mute-form">
                        <button type="button" class="btn btn-outline-danger btn-sm btn-pill" title="This channel is banned. Action disabled.">
                          <i class="bi bi-slash-circle me-1"></i>
                          <c:choose>
                            <c:when test="${ch.deactivate}">Reactivate</c:when>
                            <c:otherwise>Deactivate</c:otherwise>
                          </c:choose>
                        </button>
                      </form>
                    </c:when>
                    <c:otherwise>
                      <form action="${pageContext.request.contextPath}/channel/deactivate"
                            method="post"
                            class="m-0"
                            onsubmit="return confirm('Are you sure?')">

                        <input type="hidden" name="channelId" value="${ch.id}"/>
                        <input type="hidden" name="deactivate" value="${ch.deactivate ? false : true}"/>

                        <button type="submit" class="btn btn-outline-danger btn-sm btn-pill">
                          <i class="bi bi-slash-circle me-1"></i>
                          <c:choose>
                            <c:when test="${ch.deactivate}">Reactivate</c:when>
                            <c:otherwise>Deactivate</c:otherwise>
                          </c:choose>
                        </button>
                      </form>
                    </c:otherwise>
                  </c:choose>

                </div>

              </div>
            </div>
          </div>
        </c:forEach>
      </div>

    </main>
  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
