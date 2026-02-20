<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8"/>
  <title>Notifications</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet"/>
  <style>
    body{ background:#fafafa; }
    .wrap{ max-width: 900px; margin: 24px auto; }
    .notif-item{
      display:flex; gap:12px; align-items:flex-start;
      padding:10px 12px; border:1px solid #e5e5e5; border-radius:10px;
      background:#fff; margin-bottom:6px;
    }
    .notif-item.unread{ background:#f7f7f7; }
    .avatar{ width:42px; height:42px; border-radius:999px; overflow:hidden; background:#e5e5e5; flex:0 0 auto;
             display:flex; align-items:center; justify-content:center; }
    .avatar img{ width:100%; height:100%; object-fit:cover; }
    .meta{ flex:1; }
    .time{ font-size:12px; color:#777; }
  </style>
</head>
<body>

<jsp:include page="include/header.jsp"/>

<div class="wrap">
  <div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="m-0">Notifications</h4>

    <button class="btn btn-outline-secondary btn-sm" id="btnMarkAllRead">
      Mark all as read
    </button>
  </div>

  <c:if test="${empty notifications}">
    <div class="alert alert-secondary">No notifications yet.</div>
  </c:if>

  <c:forEach var="n" items="${notifications}">
    <div class="notif-item ${n.read ? '' : 'unread'}"
         style="cursor:pointer;"
         onclick="window.location='${ctx}${not empty n.targetUrl ? n.targetUrl : '/notifications'}'">

      <div class="avatar">
        <c:choose>
          <c:when test="${not empty n.channelId}">
            <img src="${ctx}/channel/profile?id=${n.channelId}" alt="avatar"
                 onerror="this.style.display='none';"/>
          </c:when>
          <c:otherwise>
            <span class="fw-bold text-secondary"><c:out value="${not empty n.channelName ? n.channelName.substring(0,1) : 'C'}"/></span>
          </c:otherwise>
        </c:choose>
      </div>

      <div class="meta">
        <div class="fw-semibold" style="line-height:1.2;">
          <strong><c:out value="${n.channelName}"/></strong> uploaded:
          <c:out value="${n.videoTitle}"/>
        </div>
        <div class="time"><c:out value="${n.timeAgo}"/></div>

        <div class="mt-2 d-flex gap-2">
          <button class="btn btn-sm btn-outline-danger btnHide"
                  data-id="${n.id}">
            Hide
          </button>

          <button class="btn btn-sm btn-outline-secondary btnTurnOff"
                  data-channel="${n.channelId}">
            Turn off this channel
          </button>
        </div>
      </div>
    </div>
  </c:forEach>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
  const ctx = '${ctx}';

  document.getElementById('btnMarkAllRead')?.addEventListener('click', () => {
    fetch(ctx + '/notifications/mark-read', { method: 'POST' })
      .then(() => location.reload());
  });

  document.querySelectorAll('.btnHide').forEach(btn => {
    btn.addEventListener('click', (e) => {
      e.preventDefault();
      e.stopPropagation();
      const id = btn.getAttribute('data-id');
      fetch(ctx + '/notifications/hide?id=' + encodeURIComponent(id), { method: 'POST' })
        .then(() => location.reload());
    });
  });

  document.querySelectorAll('.btnTurnOff').forEach(btn => {
    btn.addEventListener('click', (e) => {
      e.preventDefault();
      e.stopPropagation();
      const ch = btn.getAttribute('data-channel');
      fetch(ctx + '/notifications/turn-off?channelId=' + encodeURIComponent(ch), { method: 'POST' })
        .then(() => location.reload());
    });
  });
</script>
</body>
</html>
