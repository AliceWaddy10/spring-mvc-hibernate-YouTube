<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title><c:out value="${channel.name}"/> - Channel</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet"/>
  <link href="${pageContext.request.contextPath}/resources/css/style.css" rel="stylesheet"/>

  <style>
    .ch-banner{ height:160px; background: linear-gradient(90deg,#ff9a3c 0%,#ff6e7f 45%,#6a5cff 100%); }
    .ch-hero{ background:#fff; border-bottom:1px solid #e9e9e9; }
    .ch-hero-inner{ max-width:1400px; margin:0 auto; padding:14px 24px 18px; display:flex; gap:16px; align-items:flex-start; }
    .ch-avatar-wrap{ margin-top:-44px; flex-shrink:0; }
    .ch-avatar{ width:150px;height:150px;border-radius:999px; overflow:hidden;background:#e5e5e5; display:flex;align-items:center;justify-content:center; font-size:30px;font-weight:700;color:#444; border:4px solid #fff; box-shadow:0 2px 10px rgba(0,0,0,.10); }
    .ch-avatar img{ width:100%;height:100%;object-fit:cover;display:block; }
    .ch-meta{ min-width:0; flex:1; padding-top:2px; }
    .ch-name{ font-size:22px;font-weight:700; white-space:nowrap;overflow:hidden;text-overflow:ellipsis; margin-top:2px; }
    .ch-handle{ color:#606060;font-size:13px;margin-top:2px; white-space:nowrap;overflow:hidden;text-overflow:ellipsis; }
    .ch-stats{ color:#606060; font-size:13px; margin-top:4px; display:flex; gap:6px; flex-wrap:wrap; align-items:center; }
    .ch-desc{ color:#0f0f0f;font-size:13px;margin-top:10px; max-width:900px; display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden; white-space:normal; }
    .ch-actions{ display:flex; gap:10px; align-items:center; flex-shrink:0; padding-top:8px; }
    .btn-pill{ border-radius:999px; padding:8px 18px; font-weight:600; }

    .ch-tabs{ background:#fff; border-bottom:1px solid #e9e9e9; }
    .ch-tabs .nav-link{ color:#606060; font-weight:600; padding:12px 14px; border:0; border-bottom:2px solid transparent; border-radius:0; }
    .ch-tabs .nav-link.active{ color:#0f0f0f; border-bottom-color:#0f0f0f; background:transparent; }
    .ch-content{ max-width:1400px; margin:0 auto; padding:18px 24px 40px; }

    .videos-grid{ display:grid; grid-template-columns:repeat(4,minmax(0,1fr)); gap:16px; }
    @media (max-width:1200px){ .videos-grid{ grid-template-columns:repeat(3,minmax(0,1fr)); } }
    @media (max-width:900px){ .videos-grid{ grid-template-columns:repeat(2,minmax(0,1fr)); } }
    @media (max-width:560px){
      .videos-grid{ grid-template-columns:1fr; }
      .ch-hero-inner{ padding:12px 16px 16px; }
      .ch-content{ padding:16px; }
      .ch-avatar-wrap{ margin-top:-38px; }
      .ch-avatar{ width:76px;height:76px; }
    }

    .video-card-link{ text-decoration:none; color:inherit; display:block; }
    .video-card{ background:#fff; border:1px solid #eee; border-radius:14px; overflow:hidden; transition:transform .08s ease; }
    .video-card:hover{ transform: translateY(-1px); }
    .thumb{ position:relative; width:100%; padding-top:56.25%; background:#ddd; }
    .thumb img{ position:absolute; inset:0; width:100%; height:100%; object-fit:cover; display:block; }
    .duration{ position:absolute; right:8px; bottom:8px; background:rgba(0,0,0,.85); color:#fff; padding:2px 6px; border-radius:6px; font-size:12px; font-weight:600; }
    .v-body{ padding:10px 12px 12px; }
    .v-title{ font-size:14px; font-weight:600; line-height:1.25; display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden; min-height:36px; }
    .v-meta{ margin-top:6px; color:#606060; font-size:12px; display:flex; gap:6px; flex-wrap:wrap; align-items:center; }
  </style>
</head>

<body class="yt-body">
  <jsp:include page="include/header.jsp" />

  <div class="yt-layout">
    <jsp:include page="include/sidebar.jsp" />

    <main class="yt-main" aria-label="Channel">

      <div class="ch-banner"></div>

      <c:set var="channelUsername" value="${requestScope.channelUsername}" />
      <c:set var="loginUser" value="${sessionScope.loginUser}" />

      <!-- IMPORTANT: make isChannelOwner a REAL boolean -->
      <c:set var="isChannelOwnerBool" value="${requestScope.isChannelOwner eq true}" />

      <!-- If controller didn't provide it, compute with safe fallbacks -->
      <c:if test="${requestScope.isChannelOwner == null}">
        <c:set var="isChannelOwnerBool"
               value="${not empty loginUser and not empty channel and (
                        (not empty channel.user and (loginUser.id eq channel.user.id)) or
                        (not empty channel.userId and (loginUser.id eq channel.userId)) or
                        (not empty channel.ownerId and (loginUser.id eq channel.ownerId))
                      )}" />
      </c:if>

      <section class="ch-hero">
        <div class="ch-hero-inner">

          <div class="ch-avatar-wrap">
            <div class="ch-avatar">
              <c:choose>
                <c:when test="${not empty channel and not empty channel.profilePath}">
                  <img src="${pageContext.request.contextPath}/channel/profile?id=${channel.id}"
                       alt="Channel"
                       onerror="this.style.display='none';" />
                </c:when>
                <c:otherwise>
                  <span>
                    <c:out value="${not empty channel and not empty channel.name ? fn:substring(channel.name,0,1) : 'C'}" />
                  </span>
                </c:otherwise>
              </c:choose>
            </div>
          </div>

          <div class="ch-meta">
            <div class="ch-name"><c:out value="${channel.name}" /></div>

            <div class="ch-handle">
              <c:choose>
                <c:when test="${not empty channelUsername}">
                  @<c:out value="${channelUsername}" />
                </c:when>
                <c:otherwise>
                  @<c:out value="${fn:toLowerCase(fn:replace(channel.name,' ','_'))}" />
                </c:otherwise>
              </c:choose>

              <span class="mx-1">•</span>
              <c:set var="videoCount" value="${empty videos ? 0 : fn:length(videos)}" />
              <c:choose>
                <c:when test="${videoCount == 1}">1 video</c:when>
                <c:otherwise><c:out value="${videoCount}" /> videos</c:otherwise>
              </c:choose>
            </div>

            <c:if test="${not empty channel.description}">
              <div class="ch-desc"><c:out value="${channel.description}" /></div>
            </c:if>
          </div>

          <div class="ch-actions">
            <c:choose>

              <c:when test="${isChannelOwnerBool}">
                <a class="btn btn-outline-dark btn-pill"
                   href="${pageContext.request.contextPath}/channel/edit?id=${channel.id}">
                  Customize channel
                </a>
                <a class="btn btn-outline-dark btn-pill"
                   href="${pageContext.request.contextPath}/channel/content?channelId=${channel.id}">
                  Manage videos
                </a>
              </c:when>

              <c:otherwise>
                <c:choose>
                  <c:when test="${empty loginUser}">
                    <a class="btn btn-dark btn-pill"
                       href="${pageContext.request.contextPath}/login">
                      Subscribe
                    </a>
                  </c:when>

                  <c:otherwise>
                    <button id="subscribeBtn"
                            type="button"
                            class="btn ${(isSubscribed eq true) ? 'btn-outline-dark' : 'btn-dark'} btn-pill"
                            style="min-width:120px;"
                            data-channel-id="${channel.id}">
                      <span id="subText"><c:out value="${(isSubscribed eq true) ? 'Subscribed' : 'Subscribe'}"/></span>
                    </button>
                  </c:otherwise>
                </c:choose>
              </c:otherwise>

            </c:choose>
          </div>

        </div>
      </section>

      <section class="ch-tabs">
        <div class="container-fluid px-0">
          <ul class="nav nav-tabs border-0 px-3">
            <li class="nav-item">
              <a class="nav-link active" href="javascript:void(0)">Videos</a>
            </li>
          </ul>
        </div>
      </section>

      <section class="ch-content">
        <c:choose>
          <c:when test="${empty videos}">
            <div class="alert alert-light border">No videos in this channel.</div>
          </c:when>

          <c:otherwise>
            <div class="videos-grid">
              <c:forEach var="v" items="${videos}">
                <a class="video-card-link"
                   href="${pageContext.request.contextPath}/video/watch?id=${v.id}">
                  <div class="video-card">
                    <div class="thumb">
                    <!-- ✅ Owner can see banned badge in Studio "Content" list -->
					<c:if test="${isChannelOwner and (v.isBanned == true)}">
					  <span class="position-absolute top-0 start-0 m-2 badge bg-danger"
					        title="Banned by admin"
					        style="z-index:2;">
					    <i class="bi bi-slash-circle"></i> Banned
					  </span>
					</c:if>
                    
                      <c:choose>
                        <c:when test="${not empty v.thumbnailPath}">
                          <img src="${pageContext.request.contextPath}/media/${v.thumbnailPath}"
                               alt="<c:out value='${v.title}'/>"
                               loading="lazy"
                               onerror="this.style.display='none';" />
                        </c:when>
                        <c:otherwise>
                          <img style="display:none" alt="" />
                        </c:otherwise>
                      </c:choose>
                      <div class="duration" data-duration="${v.durationSeconds}">0:00</div>
                    </div>

                    <div class="v-body">
                      <div class="v-title"><c:out value="${v.title}" /></div>
                      <div class="v-meta">
                        <span class="view-count" data-views="${v.view}">
                          <c:out value="${v.view}" />
                        </span>
                        views
                        <c:if test="${not empty v.createdAt}">
                          • <span class="time-ago" data-created="${fn:escapeXml(v.createdAt)}"></span>
                        </c:if>
                      </div>
                    </div>
                  </div>
                </a>
              </c:forEach>
            </div>
          </c:otherwise>
        </c:choose>
      </section>

    </main>
  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

  <script>
    function formatDuration(sec){
      sec = parseInt(sec || "0", 10);
      const h = Math.floor(sec / 3600);
      const m = Math.floor((sec % 3600) / 60);
      const s = sec % 60;
      if (h > 0) return h + ":" + String(m).padStart(2,"0") + ":" + String(s).padStart(2,"0");
      return m + ":" + String(s).padStart(2,"0");
    }
    document.querySelectorAll(".duration[data-duration]").forEach(el => {
      el.textContent = formatDuration(el.dataset.duration);
    });

    document.addEventListener("DOMContentLoaded", function () {
      const btn = document.getElementById("subscribeBtn");
      const textEl = document.getElementById("subText");
      if (!btn || !textEl) return;

      let busy = false;

      function setSubscribedUI(subscribed){
        if (subscribed) {
          btn.classList.remove("btn-dark");
          btn.classList.add("btn-outline-dark");
          textEl.textContent = "Subscribed";
        } else {
          btn.classList.remove("btn-outline-dark");
          btn.classList.add("btn-dark");
          textEl.textContent = "Subscribe";
        }
      }

      btn.addEventListener("click", function () {
        if (busy) return;
        busy = true;
        btn.disabled = true;

        const channelId = btn.dataset.channelId;

        fetch("${pageContext.request.contextPath}/subscription/toggle-json", {
          method: "POST",
          headers: { "Content-Type": "application/x-www-form-urlencoded" },
          body: "channelId=" + encodeURIComponent(channelId)
        })
        .then(r => r.json())
        .then(data => {
          if (!data || !data.status) return;

          if (data.status === "login") {
            window.location.href = "${pageContext.request.contextPath}/login";
            return;
          }
          if (data.status === "not_found") {
            alert("Channel not found");
            return;
          }
          if (data.status === "owner") return;

          setSubscribedUI(data.subscribed === true);
        })
        .catch(console.error)
        .finally(() => {
          btn.disabled = false;
          busy = false;
        });
      });
    });
  </script>

</body>
</html>
