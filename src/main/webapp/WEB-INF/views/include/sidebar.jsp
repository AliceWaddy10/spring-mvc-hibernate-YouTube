<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>

<c:set var="activeSection"
       value="${not empty requestScope.activeSection ? requestScope.activeSection : param.activeSection}" />

<!-- ✅ current selected channel id from session (set by your app) -->
<c:set var="myChannelId" value="${sessionScope.currentChannelId}" />

<aside class="yt-sidebar border-end bg-white" id="sidebar" aria-label="Primary sidebar">

  <input type="hidden" id="ctxPath" value="${pageContext.request.contextPath}" />

  <nav class="py-2" aria-label="Menu">
    <ul class="list-unstyled m-0">

      <!-- HOME -->
      <li>
        <a class="yt-side-link ${activeSection == 'home' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/home">
          <i class="bi bi-house-door"></i><span class="yt-nav-text">Home</span>
        </a>
      </li>

      <!-- SUBSCRIPTIONS -->
      <li>
        <a class="yt-side-link ${activeSection == 'subscriptions' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/subscription">
          <i class="bi bi-collection-play"></i><span class="yt-nav-text">Subscriptions</span>
        </a>
      </li>

      <!-- ✅ Subscriptions list in sidebar -->
      <c:if test="${not empty sessionScope.loginUser}">
        <li class="px-3 mt-2 mb-1 text-muted small fw-semibold" id="subsHeader"
            style="${empty subscriptionsSidebar ? 'display:none;' : ''}">
          Subscriptions
        </li>

        <li id="subsWrap" style="${empty subscriptionsSidebar ? 'display:none;' : ''}">
          <div id="subsList" class="yt-sub-list">

            <c:forEach var="sub" items="${subscriptionsSidebar}">
              <!-- ✅ SAFETY: avoid null/empty name crash -->
              <c:set var="subName" value="${empty sub.name ? 'C' : sub.name}" />
              <c:set var="subInitial" value="${fn:substring(subName,0,1)}" />

              <a class="yt-sub-item"
                 href="${pageContext.request.contextPath}/channel?id=${sub.id}"
                 title="${subName}">

                <span class="yt-sub-avatar">
                  <c:choose>
                    <c:when test="${sub.hasProfile}">
                      <img src="${pageContext.request.contextPath}/channel/profile?id=${sub.id}"
                           alt="avatar"
                           onerror="this.style.display='none'; this.parentElement.textContent='${subInitial}';"/>
                    </c:when>
                    <c:otherwise>
                      <span class="yt-sub-initial">${subInitial}</span>
                    </c:otherwise>
                  </c:choose>
                </span>

                <span class="yt-sub-name">${subName}</span>
              </a>
            </c:forEach>

          </div>
        </li>

        <li id="subsMoreWrap" style="${subscriptionsHasMore ? '' : 'display:none;'}">
          <button type="button" id="subsToggleBtn" class="yt-side-link yt-sub-toggle">
            <i class="bi bi-chevron-down"></i><span class="yt-nav-text">Show more</span>
          </button>
        </li>
      </c:if>

      <li><hr class="my-2"></li>

      <li class="px-3 text-muted small fw-semibold">You</li>

      <!-- ✅ YOUR CHANNEL (FIXED: no more ${ch.id}) -->
      <li>
        <c:choose>
          <c:when test="${not empty myChannelId}">
            <a class="yt-side-link ${activeSection == 'your-channel' ? 'active' : ''}"
               href="${pageContext.request.contextPath}/channel?id=${myChannelId}">
              <i class="bi bi-person-circle"></i><span class="yt-nav-text">Your channel</span>
            </a>
          </c:when>
          <c:otherwise>
            <a class="yt-side-link ${activeSection == 'your-channel' ? 'active' : ''}"
               href="${pageContext.request.contextPath}/channel/my">
              <i class="bi bi-person-circle"></i><span class="yt-nav-text">Your channel</span>
            </a>
          </c:otherwise>
        </c:choose>
      </li>

      <!-- HISTORY -->
      <li>
        <a class="yt-side-link ${activeSection == 'history' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/watch/history">
          <i class="bi bi-clock-history"></i><span class="yt-nav-text">History</span>
        </a>
      </li>

      <!-- SAVED VIDEOS -->
      <li>
        <a class="yt-side-link ${activeSection == 'saved-videos' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/saved-videos">
          <i class="bi bi-bookmark"></i><span class="yt-nav-text">Saved videos</span>
        </a>
      </li>

      <!-- LIKED VIDEOS -->
      <li>
        <a class="yt-side-link ${activeSection == 'liked-videos' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/video/liked">
          <i class="bi bi-hand-thumbs-up"></i><span class="yt-nav-text">Liked videos</span>
        </a>
      </li>

      <li><hr class="my-2"></li>

      <li class="px-3 text-muted small fw-semibold">Explore</li>

      <li>
        <a class="yt-side-link ${activeSection == 'trending' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/video/trending">
          <i class="bi bi-fire"></i><span class="yt-nav-text">Trending</span>
        </a>
      </li>

      <li>
        <a class="yt-side-link ${activeSection == 'music' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/category/music">
          <i class="bi bi-music-note-beamed"></i><span class="yt-nav-text">Music</span>
        </a>
      </li>

      <li>
        <a class="yt-side-link ${activeSection == 'gaming' ? 'active' : ''}"
           href="${pageContext.request.contextPath}/category/gaming">
          <i class="bi bi-controller"></i><span class="yt-nav-text">Gaming</span>
        </a>
      </li>

    </ul>
  </nav>
</aside>

<style>
.yt-sub-list{ padding:2px 0; }
.yt-sub-item{
  display:flex; align-items:center; gap:12px;
  padding:8px 12px; margin:0 6px;
  border-radius:10px; text-decoration:none; color:#0f0f0f;
}
.yt-sub-item:hover{ background:#f2f2f2; }
.yt-sub-avatar{
  width:24px; height:24px; border-radius:999px; overflow:hidden;
  background:#e9e9e9; flex:0 0 auto;
  display:flex; align-items:center; justify-content:center;
}
.yt-sub-avatar img{ width:100%; height:100%; object-fit:cover; }
.yt-sub-initial{ font-size:12px; font-weight:700; color:#111; }
.yt-sub-name{
  flex:1; font-size:14px; overflow:hidden;
  white-space:nowrap; text-overflow:ellipsis;
}
.yt-sub-toggle{
  width: calc(100% - 12px);
  margin: 0 6px;
  border: 0;
  background: transparent;
  text-align: left;
  cursor: pointer;
}
</style>
