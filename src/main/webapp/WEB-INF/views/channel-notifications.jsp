<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8"/>
  <title>Channel Notifications</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet"/>
  <style>
    body{ background:#f9f9f9; }
    .wrap{ max-width: 900px; margin: 24px auto; }
    .notif-item{
      display:flex; gap:12px; padding:10px 12px; border-radius:10px;
      background:#fff; border:1px solid #e5e5e5; margin-bottom:6px;
      cursor:pointer;
    }
    .notif-item:hover{ background:#f0f0f0; }
    .notif-item.read{ opacity: .75; }
    .avatar{ width:42px; height:42px; border-radius:999px; overflow:hidden; background:#e5e5e5; flex:0 0 auto;
             display:flex; align-items:center; justify-content:center; }
    .avatar img{ width:100%; height:100%; object-fit:cover; }
    .time{ font-size:12px; color:#606060; }
  </style>
</head>
<body>

<jsp:include page="include/studio-header.jsp"/>

<div class="wrap">
  <div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="m-0">Channel Notifications</h4>
    <button class="btn btn-outline-secondary btn-sm" id="btnMarkAllRead">
      Mark all as read
    </button>
  </div>

  <c:if test="${empty notifications}">
    <div class="alert alert-secondary">No notifications yet.</div>
  </c:if>

  <c:forEach var="n" items="${notifications}">
    <div class="notif-item ${n.read ? 'read' : ''}"
         onclick="window.location='${ctx}${not empty n.targetUrl ? n.targetUrl : '/channel/notifications'}'">
      <div class="avatar">
        <c:choose>
          <c:when test="${not empty n.actorChannelId}">
            <img src="${ctx}/channel/profile?id=${n.actorChannelId}" alt="avatar"
                 onerror="this.style.display='none';"/>
          </c:when>
          <c:otherwise>
            <span class="fw-bold text-secondary"><c:out value="${empty n.actorName ? 'U' : n.actorName.substring(0,1)}"/></span>
          </c:otherwise>
        </c:choose>
      </div>

      <div class="flex-grow-1">
        <div style="font-size:14px;">
          <strong><c:out value="${n.actorName}"/></strong>
          <c:choose>
            <c:when test="${n.type == 'VIDEO_LIKE'}"> liked your video</c:when>
            <c:when test="${n.type == 'SUBSCRIBE'}"> subscribed to your channel</c:when>
            <c:when test="${n.type == 'ADMIN_VIDEO_BAN'}"> banned your video</c:when>
            <c:when test="${n.type == 'ADMIN_VIDEO_UNBAN'}"> unbanned your video</c:when>
            <c:when test="${n.type == 'COMMENT'}"> commented on your video</c:when>
            <c:when test="${n.type == 'REPLY'}"> replied to your comment</c:when>
            <c:when test="${n.type == 'COMMENT_LIKE'}"> liked your comment</c:when>
            <c:otherwise> did: <c:out value="${n.type}"/></c:otherwise>
          </c:choose>

          <c:if test="${not empty n.videoTitle}">
            — "<strong><c:out value="${n.videoTitle}"/></strong>"
          </c:if>
        </div>

        <!-- ✅ admin ban reason -->
        <c:if test="${(n.type == 'ADMIN_VIDEO_BAN' || n.type == 'ADMIN_VIDEO_UNBAN') && not empty n.message}">
          <div class="small" style="color:#d93025; line-height:1.2;">
            Reason: <c:out value="${n.message}"/>
          </div>
        </c:if>

        <!-- ✅ contact admin team (doesn't trigger item click) -->
        <c:if test="${(n.type == 'ADMIN_VIDEO_BAN' || n.type == 'ADMIN_VIDEO_UNBAN')}">
          <div class="small" style="line-height:1.2;">
            <a href="${ctx}/messages/contact-admin?videoId=${n.videoId}"
               class="text-primary"
               style="text-decoration:underline;"
               onclick="event.stopPropagation();">
              Contact admin team
            </a>
          </div>
        </c:if>

        <div class="time"><c:out value="${n.timeAgo}"/></div>
      </div>
    </div>
  </c:forEach>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
  const ctx = '${ctx}';
  document.getElementById('btnMarkAllRead')?.addEventListener('click', () => {
    fetch(ctx + '/channel/notifications/mark-read', { method: 'POST' })
      .then(() => location.reload());
  });
</script>
</body>
</html>
