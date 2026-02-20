<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="loginUser" value="${sessionScope.loginUser}" />

<c:set var="displayName"
       value="${not empty loginUser ? (not empty loginUser.firstName ? loginUser.firstName : (not empty loginUser.username ? loginUser.username : loginUser.email)) : ''}" />

<c:set var="avatarInitial"
       value="${not empty displayName ? displayName.substring(0,1) : 'U'}" />

<c:set var="currentChannel" value="${requestScope.currentChannel}" />
<c:set var="myChannels" value="${requestScope.myChannels}" />

<c:set var="currentChannelName"
       value="${not empty currentChannel ? currentChannel.name : displayName}" />

<c:set var="currentChannelInitial"
       value="${not empty currentChannelName ? fn:substring(currentChannelName,0,1) : 'C'}" />

<style>
.yt-avatar{
  width: 32px;
  height: 32px;
  border-radius: 50%;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-weight: 700;
  font-size: 14px;
  line-height: 1;
  user-select: none;
  text-transform: uppercase;
  background: #ff0000;
  color: #ffffff;
}
.yt-avatar-img{
  width: 32px;
  height: 32px;
  border-radius: 50%;
  object-fit: cover;
  display: block;
}
.dropdown-toggle-no-caret::after{ display:none !important; }

.yt-channel-card{ padding: 10px 12px; }
.yt-channel-card .title{ font-weight:600; line-height:1.1; }
.yt-channel-card .subtitle{ font-size:12px; color:#6c757d; line-height:1.1; }

.yt-channel-avatar-img{
  width: 36px; height: 36px; border-radius: 50%;
  object-fit: cover; display:block;
}
.yt-channel-avatar-fallback{
  width: 36px; height: 36px; border-radius: 50%;
  display:inline-flex; align-items:center; justify-content:center;
  font-weight:700; font-size:14px; text-transform:uppercase;
  background:#ff0000; color:#fff;
}

/* Switch channel modal cards */
.channel-switch-card{
  display:flex; align-items:center;
  padding:10px 4px; border-radius:8px;
  cursor:pointer; text-decoration:none; color:inherit;
}
.channel-switch-card:hover{ background:#f2f2f2; }
.channel-switch-avatar{
  width:40px; height:40px; border-radius:50%;
  overflow:hidden; background:#ff0000;
  display:flex; align-items:center; justify-content:center;
  color:#fff; font-weight:600; text-transform:uppercase;
  margin-right:12px; flex-shrink:0;
}
.channel-switch-avatar img{ width:100%; height:100%; object-fit:cover; display:block; }
.channel-switch-name{ font-size:14px; font-weight:600; }
.channel-switch-sub{ font-size:12px; color:#606060; }
</style>

<header class="yt-header border-bottom bg-white sticky-top">
  <nav class="navbar navbar-expand-lg px-2 px-md-3">

    <div class="d-flex align-items-center gap-2">
      <button class="btn yt-icon-btn" id="btnSidebar" aria-label="Toggle menu">
        <i class="bi bi-list fs-4"></i>
      </button>

      <a class="navbar-brand d-flex align-items-center gap-2 fw-semibold m-0"
         href="${pageContext.request.contextPath}/home">
        <span class="yt-logo d-inline-flex align-items-center justify-content-center rounded">
          <i class="bi bi-play-fill"></i>
        </span>
        <span class="d-none d-sm-inline">YouTube</span>
      </a>
    </div>

    <!-- Search -->
    <form class="d-flex flex-grow-1 justify-content-center mx-2 mx-md-4" role="search" id="searchForm">
      <div class="input-group yt-search-group">
        <input class="form-control yt-search-input" type="search" placeholder="Search" aria-label="Search" id="searchInput" />
        <button class="btn btn-outline-secondary yt-search-btn" type="submit" aria-label="Search button">
          <i class="bi bi-search"></i>
        </button>
      </div>
    </form>

    <!-- Actions -->
    <div class="d-flex align-items-center gap-2">

      <!-- ✅ UPDATED: Create button now opens Upload page if a channel is selected -->
      <c:choose>
        <c:when test="${not empty loginUser and not empty currentChannel}">
          <a class="btn btn-light yt-icon-btn"
             href="${pageContext.request.contextPath}/video/new"
             aria-label="Create"
             title="Upload video">
            <i class="bi bi-camera-video fs-5"></i>
          </a>
        </c:when>
        <c:when test="${not empty loginUser and empty currentChannel}">
          <a class="btn btn-light yt-icon-btn"
             href="${pageContext.request.contextPath}/channel/new"
             aria-label="Create"
             title="Create a channel first">
            <i class="bi bi-camera-video fs-5"></i>
          </a>
        </c:when>
        <c:otherwise>
          <a class="btn btn-light yt-icon-btn"
             href="${pageContext.request.contextPath}/login"
             aria-label="Create"
             title="Sign in to upload">
            <i class="bi bi-camera-video fs-5"></i>
          </a>
        </c:otherwise>
      </c:choose>

      <button class="btn btn-light yt-icon-btn" aria-label="Notifications">
        <i class="bi bi-bell fs-5"></i>
      </button>

      <!-- Profile dropdown -->
      <div class="dropdown">
        <a class="d-flex align-items-center text-decoration-none dropdown-toggle-no-caret"
           href="#"
           id="userMenuToggle"
           role="button"
           data-bs-toggle="dropdown"
           aria-expanded="false"
           aria-label="Profile menu">

          <c:choose>
            <c:when test="${not empty currentChannel and currentChannel.hasProfile}">
              <img class="yt-avatar-img"
                   src="${pageContext.request.contextPath}/channel/profile/${currentChannel.id}"
                   alt="Channel profile" />
            </c:when>
            <c:otherwise>
              <span class="yt-avatar" aria-hidden="true">
                <c:out value="${currentChannelInitial}" />
              </span>
            </c:otherwise>
          </c:choose>

        </a>

        <ul class="dropdown-menu dropdown-menu-end mt-2" aria-labelledby="userMenuToggle" style="min-width: 260px;">

          <c:if test="${not empty loginUser}">

            <li class="px-3 py-2">
              <div class="d-flex align-items-center gap-2">
                <span class="yt-avatar" aria-hidden="true"><c:out value="${avatarInitial}" /></span>
                <div class="lh-sm">
                  <div class="fw-semibold">
                    <c:choose>
                      <c:when test="${not empty loginUser.firstName or not empty loginUser.lastName}">
                        <c:out value="${loginUser.firstName}" />
                        <c:out value="${loginUser.lastName}" />
                      </c:when>
                      <c:otherwise><c:out value="${loginUser.username}" /></c:otherwise>
                    </c:choose>
                  </div>
                  <div class="text-muted small"><c:out value="${loginUser.email}" /></div>
                </div>
              </div>
            </li>

            <li><hr class="dropdown-divider"></li>

            <li>
              <a class="dropdown-item" href="${pageContext.request.contextPath}/user/profile">
                <i class="bi bi-person me-2"></i> View profile
              </a>
            </li>

            <li><hr class="dropdown-divider"></li>

            <li class="yt-channel-card">
              <div class="d-flex align-items-center gap-2">
                <c:choose>
                  <c:when test="${not empty currentChannel and currentChannel.hasProfile}">
                    <img class="yt-channel-avatar-img"
                         src="${pageContext.request.contextPath}/channel/profile/${currentChannel.id}"
                         alt="Channel profile" />
                  </c:when>
                  <c:otherwise>
                    <span class="yt-channel-avatar-fallback" aria-hidden="true">
                      <c:out value="${currentChannelInitial}" />
                    </span>
                  </c:otherwise>
                </c:choose>

                <div class="lh-sm">
                  <div class="title"><c:out value="${currentChannelName}" /></div>
                  <div class="subtitle">Current channel</div>
                </div>
              </div>
            </li>

            <li><hr class="dropdown-divider"></li>

            <li>
              <a class="dropdown-item" href="${pageContext.request.contextPath}/channel/new">
                <i class="bi bi-plus-circle me-2"></i> Create a channel
              </a>
            </li>

            <li>
              <a class="dropdown-item" href="${pageContext.request.contextPath}/channel/my">
                <i class="bi bi-tv me-2"></i> My channels
              </a>
            </li>

            <li>
              <a class="dropdown-item" href="javascript:void(0)" onclick="openChannelModal()">
                <i class="bi bi-arrow-left-right me-2"></i> Switch channel
              </a>
            </li>

            <li><hr class="dropdown-divider"></li>

            <li>
              <a class="dropdown-item" href="${pageContext.request.contextPath}/logout">
                <i class="bi bi-box-arrow-right me-2"></i> Sign out
              </a>
            </li>
          </c:if>

          <c:if test="${empty loginUser}">
            <li>
              <a class="dropdown-item" href="${pageContext.request.contextPath}/login">
                <i class="bi bi-box-arrow-in-right me-2"></i> Sign in
              </a>
            </li>
            <li>
              <a class="dropdown-item" href="${pageContext.request.contextPath}/register">
                <i class="bi bi-person-plus me-2"></i> Register
              </a>
            </li>
          </c:if>

        </ul>
      </div>
    </div>

  </nav>
</header>

<!-- Switch Channel Modal -->
<div class="modal fade" id="channelSwitchModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">

      <div class="modal-header">
        <h5 class="modal-title">Switch account</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>

      <div class="modal-body">
        <c:choose>
          <c:when test="${not empty myChannels}">
            <c:forEach var="ch" items="${myChannels}">
              <form method="post" action="${pageContext.request.contextPath}/switch-channel" class="m-0">
                <input type="hidden" name="channelId" value="${ch.id}" />

                <button type="submit" class="channel-switch-card w-100 border-0 bg-transparent text-start">
                  <div class="channel-switch-avatar">
                    <c:choose>
                      <c:when test="${ch.hasProfile}">
                        <img src="${pageContext.request.contextPath}/channel/profile/${ch.id}" alt="Channel" />
                      </c:when>
                      <c:otherwise>
                        <c:out value="${fn:substring(ch.name,0,1)}" />
                      </c:otherwise>
                    </c:choose>
                  </div>

                  <div>
                    <div class="channel-switch-name"><c:out value="${ch.name}" /></div>
                    <div class="channel-switch-sub">Your channel</div>
                  </div>
                </button>
              </form>
            </c:forEach>
          </c:when>
          <c:otherwise>
            <p class="mb-0 text-muted">You don't have any channels yet.</p>
          </c:otherwise>
        </c:choose>
      </div>

      <div class="modal-footer border-0 pt-0">
        <a class="channel-switch-card w-100" href="${pageContext.request.contextPath}/channel/new">
          <div class="channel-switch-avatar" style="background-color:transparent; border:1px solid #d3d3d3; color:#000;">
            <i class="bi bi-plus"></i>
          </div>
          <div>
            <div class="channel-switch-name">Create a channel</div>
          </div>
        </a>
      </div>

    </div>
  </div>
</div>

<script>
function openChannelModal(){
  const el = document.getElementById('channelSwitchModal');
  new bootstrap.Modal(el).show();
}
</script>
