<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="loginUser" value="${sessionScope.loginUser}" />

<!-- Guest fallback -->
<c:set var="isGuest" value="${empty loginUser}" />

<c:set var="displayName"
       value="${not empty loginUser ? (not empty loginUser.firstName ? loginUser.firstName : (not empty loginUser.username ? loginUser.username : loginUser.email)) : 'Guest'}" />

<!-- safe substring -->
<c:set var="avatarInitial"
       value="${not empty displayName ? fn:substring(displayName,0,1) : 'G'}" />

<c:set var="currentChannel" value="${requestScope.currentChannel}" />
<c:set var="myChannels" value="${requestScope.myChannels}" />

<c:set var="currentChannelName"
       value="${not empty currentChannel ? currentChannel.name : displayName}" />

<c:set var="currentChannelInitial"
       value="${not empty currentChannelName ? fn:substring(currentChannelName,0,1) : 'G'}" />

<style>
/* ---------- Search Autocomplete ---------- */
.yt-suggest-box{
  position:absolute;
  top: calc(100% - 2px);
  left: 50%;
  transform: translateX(-50%);
  width: min(720px, 100%);
  background:#fff;
  border:1px solid #e5e5e5;
  border-radius: 12px;
  box-shadow: 0 10px 30px rgba(0,0,0,.12);
  z-index: 2000;
  overflow: hidden;
}
.yt-suggest-item{
  display:flex;
  gap:10px;
  padding:10px 12px;
  cursor:pointer;
  align-items:center;
}
.yt-suggest-item:hover,
.yt-suggest-item.active{
  background:#f5f5f5;
}
.yt-suggest-icon{
  width:28px;height:28px;border-radius:999px;
  display:flex;align-items:center;justify-content:center;
  background:#f2f2f2;flex:0 0 auto;
}
.yt-suggest-title{
  font-size:14px;
  line-height:1.2;
}
.yt-suggest-sub{
  font-size:12px;
  color:#6c757d;
  line-height:1.2;
}

.yt-avatar{
  width: 32px;height: 32px;border-radius: 50%;
  display: inline-flex;align-items: center;justify-content: center;
  font-weight: 700;font-size: 14px;line-height: 1;
  user-select: none;text-transform: uppercase;
  background: #ff0000;color: #ffffff;
}
.yt-avatar-img{
  width: 32px;height: 32px;border-radius: 50%;
  object-fit: cover;display: block;
}
.dropdown-toggle-no-caret::after{ display:none !important; }

.yt-channel-card{ padding: 10px 12px; }
.yt-channel-card .title{ font-weight:600; line-height:1.1; }
.yt-channel-card .subtitle{ font-size:12px; color:#6c757d; line-height:1.1; }

.yt-channel-avatar-fallback{
  width: 36px;height: 36px;border-radius: 50%;
  display:inline-flex;align-items:center;justify-content:center;
  font-weight:700;font-size:14px;text-transform:uppercase;
  background:#ff0000;color:#fff;
}

.channel-switch-card{
  display:flex;align-items:center;
  padding:10px 4px;border-radius:8px;
  cursor:pointer;text-decoration:none;color:inherit;
}
.channel-switch-card:hover{ background:#f2f2f2; }
.channel-switch-avatar{
  width:40px;height:40px;border-radius:50%;
  overflow:hidden;background:#ff0000;
  display:flex;align-items:center;justify-content:center;
  color:#fff;font-weight:600;text-transform:uppercase;
  margin-right:12px;flex-shrink:0;
}
.channel-switch-avatar img{ width:100%;height:100%;object-fit:cover;display:block; }
.channel-switch-name{ font-size:14px;font-weight:600; }
.channel-switch-sub{ font-size:12px;color:#606060; }
</style>

<header class="yt-header border-bottom bg-white sticky-top">
  <nav class="navbar navbar-expand-lg px-2 px-md-3">

    <div class="d-flex align-items-center gap-2">
      <button class="btn yt-icon-btn" id="btnSidebar" aria-label="Toggle menu" type="button">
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

    <!-- ✅ Search (ONLY ONE FORM + ONE SUGGEST BOX) -->
    <form class="d-flex flex-grow-1 justify-content-center mx-2 mx-md-4 position-relative"
          role="search"
          id="searchForm"
          action="${pageContext.request.contextPath}/search"
          method="get"
          autocomplete="off">

      <div class="input-group yt-search-group" style="max-width:720px;width:100%;">
        <input class="form-control yt-search-input"
               type="search"
               placeholder="Search"
               aria-label="Search"
               id="globalSearchInput"
               name="q"
               value="${param.q}"
               autocomplete="off" />

        <button class="btn btn-outline-secondary yt-search-btn"
                type="button"
                id="globalSearchBtn"
                aria-label="Search button">
          <i class="bi bi-search"></i>
        </button>
      </div>

      <!-- ✅ Dropdown suggestions -->
      <div id="searchSuggestBox" class="yt-suggest-box d-none"></div>
    </form>

    <!-- Actions -->
    <div class="d-flex align-items-center gap-2">

      <!-- Create -->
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

      <!-- Messages -->
      <c:if test="${not empty loginUser}">
        <a class="btn btn-light yt-icon-btn position-relative"
           href="javascript:void(0)"
           onclick="openMessagesModal()"
           aria-label="Messages"
           title="Messages">
          <i class="bi bi-envelope fs-5"></i>

          <c:if test="${unreadMsgCount != null && unreadMsgCount > 0}">
            <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger"
                  style="font-size:10px;padding:2px 5px;">
              <c:choose>
                <c:when test="${unreadMsgCount > 9}">9+</c:when>
                <c:otherwise>${unreadMsgCount}</c:otherwise>
              </c:choose>
            </span>
          </c:if>
        </a>
      </c:if>

      <!-- Account Settings -->
      <c:if test="${not empty loginUser}">
        <a class="btn btn-light yt-icon-btn"
           href="javascript:void(0)"
           onclick="openAccountSettingsModal()"
           aria-label="Account settings"
           title="Account settings">
          <i class="bi bi-gear fs-5"></i>
        </a>
      </c:if>

      <!-- Notifications dropdown -->
      <c:if test="${not empty loginUser}">
        <div class="dropdown">
          <a class="btn btn-light yt-icon-btn position-relative dropdown-toggle-no-caret"
             href="#"
             id="notifDropdownToggle"
             role="button"
             data-bs-toggle="dropdown"
             aria-expanded="false"
             aria-label="Notifications"
             title="Notifications">

            <i class="bi bi-bell fs-5"></i>

            <c:choose>
              <c:when test="${not empty currentChannel}">
                <c:if test="${channelUnreadCount != null && channelUnreadCount > 0}">
                  <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger"
                        style="font-size:10px;padding:2px 5px;">
                    <c:choose>
                      <c:when test="${channelUnreadCount > 9}">9+</c:when>
                      <c:otherwise>${channelUnreadCount}</c:otherwise>
                    </c:choose>
                  </span>
                </c:if>
              </c:when>
              <c:otherwise>
                <c:if test="${unreadCount != null && unreadCount > 0}">
                  <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger"
                        style="font-size:10px;padding:2px 5px;">
                    <c:choose>
                      <c:when test="${unreadCount > 9}">9+</c:when>
                      <c:otherwise>${unreadCount}</c:otherwise>
                    </c:choose>
                  </span>
                </c:if>
              </c:otherwise>
            </c:choose>

          </a>

          <ul class="dropdown-menu dropdown-menu-end mt-2"
              aria-labelledby="notifDropdownToggle"
              style="width:360px; max-height:600px; overflow-y:auto;"
              id="notifDropdownMenu">

            <li class="d-flex align-items-center justify-content-between px-3 py-2 border-bottom">
              <span class="fw-semibold">Notifications</span>

              <c:choose>
                <c:when test="${not empty currentChannel}">
                  <a class="small text-decoration-none"
                     href="${pageContext.request.contextPath}/channel/notifications">See all</a>
                </c:when>
                <c:otherwise>
                  <a class="small text-decoration-none"
                     href="${pageContext.request.contextPath}/notifications">See all</a>
                </c:otherwise>
              </c:choose>
            </li>

            <!-- channel notifications -->
            <c:if test="${not empty currentChannel}">
              <c:if test="${empty headerChannelNotifications}">
                <li class="px-3 py-3 text-muted small">No notifications</li>
              </c:if>

              <c:forEach var="n" items="${headerChannelNotifications}">
                <li>
                  <a class="dropdown-item d-flex gap-2 py-2 ${n.read ? '' : 'bg-light'}"
                     href="${pageContext.request.contextPath}${not empty n.targetUrl ? n.targetUrl : '/channel/notifications'}">

                    <div style="width:36px;height:36px;border-radius:999px;overflow:hidden;background:#e5e5e5;flex:0 0 auto;display:flex;align-items:center;justify-content:center;">
                      <c:choose>
                        <c:when test="${not empty n.actorChannelId}">
                          <img src="${pageContext.request.contextPath}/channel/profile?id=${n.actorChannelId}"
                               alt="avatar"
                               style="width:100%;height:100%;object-fit:cover;"
                               onerror="this.style.display='none';"/>
                        </c:when>
                        <c:otherwise>
                          <span style="font-weight:700;color:#555;">
                            <c:out value="${not empty n.actorName ? fn:substring(n.actorName,0,1) : 'U'}"/>
                          </span>
                        </c:otherwise>
                      </c:choose>
                    </div>

                    <div class="flex-grow-1">
                      <div class="small" style="line-height:1.2;">
                        <strong><c:out value="${n.actorName}"/></strong>

                        <c:choose>
                          <c:when test="${n.type == 'SUBSCRIBE'}"> subscribed to your channel</c:when>
                          <c:when test="${n.type == 'VIDEO_LIKE'}"> liked your video</c:when>
                          <c:when test="${n.type == 'COMMENT'}"> commented on your video</c:when>
                          <c:when test="${n.type == 'REPLY'}"> replied to your comment</c:when>
                          <c:when test="${n.type == 'COMMENT_LIKE'}"> liked your comment</c:when>
                          <c:otherwise> did: <c:out value="${n.type}"/></c:otherwise>
                        </c:choose>

                        <c:if test="${not empty n.videoTitle}">
                          — "<strong><c:out value="${n.videoTitle}"/></strong>"
                        </c:if>

                        <div class="text-muted small mt-1">
                          <c:out value="${n.createdAt}"/>
                        </div>
                      </div>
                    </div>

                  </a>
                </li>
              </c:forEach>
            </c:if>

            <!-- user notifications -->
            <c:if test="${empty currentChannel}">
              <c:if test="${empty headerNotifications}">
                <li class="px-3 py-3 text-muted small">No notifications</li>
              </c:if>

              <c:forEach var="n" items="${headerNotifications}">
                <li>
                  <a class="dropdown-item d-flex gap-2 py-2 ${n.read ? '' : 'bg-light'}"
                     href="${pageContext.request.contextPath}${not empty n.targetUrl ? n.targetUrl : '/notifications'}">

                    <div style="width:36px;height:36px;border-radius:999px;overflow:hidden;background:#e5e5e5;flex:0 0 auto;display:flex;align-items:center;justify-content:center;">
                      <c:choose>
                        <c:when test="${not empty n.channelId}">
                          <img src="${pageContext.request.contextPath}/channel/profile?id=${n.channelId}"
                               alt="avatar"
                               style="width:100%;height:100%;object-fit:cover;"
                               onerror="this.style.display='none';"/>
                        </c:when>
                        <c:otherwise>
                          <span style="font-weight:700;color:#555;">
                            <c:out value="${not empty n.channelName ? fn:substring(n.channelName,0,1) : 'U'}"/>
                          </span>
                        </c:otherwise>
                      </c:choose>
                    </div>

                    <div class="flex-grow-1">
                      <div class="small" style="line-height:1.2;">
                       <strong><c:out value="${n.channelName}"/></strong>
						<span class="ms-1">uploaded:</span>
						<c:out value="${n.videoTitle}"/>
						
						<div class="text-muted small mt-1">
						  <c:out value="${not empty n.timeAgo ? n.timeAgo : n.createdAt}"/>
						</div>

                      </div>
                    </div>

                  </a>
                </li>
              </c:forEach>
            </c:if>

            <li class="border-top">
              <c:choose>
                <c:when test="${not empty currentChannel}">
                  <a class="dropdown-item text-center"
                     href="${pageContext.request.contextPath}/channel/notifications">
                    View all notifications
                  </a>
                </c:when>
                <c:otherwise>
                  <a class="dropdown-item text-center"
                     href="${pageContext.request.contextPath}/notifications">
                    View all notifications
                  </a>
                </c:otherwise>
              </c:choose>
            </li>
          </ul>
        </div>
      </c:if>

      <c:if test="${empty loginUser}">
        <a class="btn btn-light yt-icon-btn"
           href="${pageContext.request.contextPath}/login"
           aria-label="Notifications"
           title="Sign in to see notifications">
          <i class="bi bi-bell fs-5"></i>
        </a>
      </c:if>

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
            <c:when test="${not empty loginUser and not empty currentChannel and currentChannel.hasProfile}">
              <img class="yt-avatar-img"
                   src="${pageContext.request.contextPath}/channel/profile?id=${currentChannel.id}"
                   alt="Channel profile"
                   onerror="this.style.display='none';" />
            </c:when>

            <c:when test="${not empty loginUser and not empty currentChannel}">
              <span class="yt-avatar" aria-hidden="true">
                <c:out value="${currentChannelInitial}" />
              </span>
            </c:when>

            <c:when test="${not empty loginUser and empty currentChannel and not empty loginUser.profilePath}">
              <img class="yt-avatar-img"
                   src="${pageContext.request.contextPath}/media/${loginUser.profilePath}"
                   alt="User profile"
                   onerror="this.style.display='none';" />
            </c:when>

            <c:when test="${not empty loginUser and empty currentChannel}">
              <span class="yt-avatar" aria-hidden="true">
                <c:out value="${avatarInitial}" />
              </span>
            </c:when>

            <c:otherwise>
              <span class="yt-avatar" aria-hidden="true">G</span>
            </c:otherwise>
          </c:choose>
        </a>

        <ul class="dropdown-menu dropdown-menu-end mt-2"
            aria-labelledby="userMenuToggle"
            style="min-width: 260px;">

          <c:if test="${not empty loginUser}">
            <li class="px-3 py-2">
              <div class="d-flex align-items-center gap-2">
                <c:choose>
                  <c:when test="${not empty loginUser.profilePath}">
                    <img class="yt-avatar-img"
                         src="${pageContext.request.contextPath}/media/${loginUser.profilePath}"
                         alt="User profile"
                         onerror="this.style.display='none';" />
                  </c:when>
                  <c:otherwise>
                    <span class="yt-avatar" aria-hidden="true">
                      <c:out value="${avatarInitial}" />
                    </span>
                  </c:otherwise>
                </c:choose>

                <div class="lh-sm">
                  <div class="fw-semibold">
                    <c:choose>
                      <c:when test="${not empty loginUser.firstName or not empty loginUser.lastName}">
                        <c:out value="${loginUser.firstName}" /> <c:out value="${loginUser.lastName}" />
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

            <li>
              <a class="dropdown-item" href="javascript:void(0)" onclick="openAccountSettingsModal()">
                <i class="bi bi-gear me-2"></i> Account settings
              </a>
            </li>

            <c:if test="${not empty currentChannel}">
              <li><hr class="dropdown-divider"></li>

              <li class="yt-channel-card">
                <div class="d-flex align-items-center gap-2">
                  <c:choose>
                    <c:when test="${currentChannel.hasProfile}">
                      <img class="yt-avatar-img"
                           src="${pageContext.request.contextPath}/channel/profile?id=${currentChannel.id}"
                           alt="Channel profile"
                           onerror="this.style.display='none';" />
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

              <li class="px-3 pb-2">
                <a class="small text-decoration-none"
                   href="${pageContext.request.contextPath}/channel/dashboard?channelId=${currentChannel.id}">
                  View your channel
                </a>
              </li>
            </c:if>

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
              <a class="dropdown-item"
                 href="#"
                 onclick="openLogoutModal(); return false;">
                <i class="bi bi-box-arrow-right me-2"></i> Sign out
              </a>
            </li>
          </c:if>

          <c:if test="${empty loginUser}">
            <li class="px-3 py-2">
              <div class="d-flex align-items-center gap-2">
                <span class="yt-avatar" aria-hidden="true">G</span>
                <div class="lh-sm">
                  <div class="fw-semibold">Guest</div>
                  <div class="text-muted small">Please sign in</div>
                </div>
              </div>
            </li>

            <li><hr class="dropdown-divider"></li>

            <li>
              <a class="dropdown-item" href="${pageContext.request.contextPath}/login">
                <i class="bi bi-box-arrow-in-right me-2"></i> Sign in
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
                        <img src="${pageContext.request.contextPath}/channel/profile?id=${ch.id}"
                             alt="Channel"
                             onerror="this.style.display='none';" />
                      </c:when>
                      <c:otherwise>
                        <c:out value="${fn:substring((empty ch.name ? 'C' : ch.name),0,1)}" />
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

<!-- Account Settings Modal -->
<c:if test="${not empty loginUser}">
  <c:set var="accountDeactivated" value="${loginUser.isDeactivate}" />

  <div class="modal fade" id="accountSettingsModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
      <div class="modal-content" style="border-radius:14px;">

        <div class="modal-header border-0 pb-1">
          <h5 class="modal-title">Account settings</h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
        </div>

        <div class="modal-body pt-1">

          <div class="small text-muted mb-2">
            Logged in as
            <strong>@<c:out value="${loginUser.username}" /></strong>
            (<c:out value="${loginUser.email}" />)
          </div>

          <c:choose>
            <c:when test="${accountDeactivated}">
              <div class="small text-muted">
                Your account is currently <strong>deactivated</strong>.
                Reactivating will restore access immediately.
              </div>
            </c:when>
            <c:otherwise>
              <div class="small text-muted">
                Deactivating your account will log you out immediately.
                When you log in again later, your account will be reactivated automatically.
              </div>
            </c:otherwise>
          </c:choose>

          <div class="d-flex gap-2 mt-3">
            <c:choose>
              <c:when test="${accountDeactivated}">
                <button type="button" class="btn btn-success" id="btnShowReactivateConfirm">
                  Reactivate my account
                </button>
              </c:when>
              <c:otherwise>
                <button type="button" class="btn btn-danger" id="btnShowDeactivateConfirm">
                  Deactivate my account
                </button>
              </c:otherwise>
            </c:choose>

            <button type="button" class="btn btn-light" data-bs-dismiss="modal">
              Cancel
            </button>
          </div>

          <div class="mt-3 p-3 border rounded"
               style="background:#fff4e6; border-color:#ffb74d !important; display:none;"
               id="accountConfirmBox">

            <div class="small mb-2" id="accountConfirmText">
              Are you sure you want to deactivate your account?
            </div>

            <div class="d-flex gap-2">
              <form method="post"
                    action="${pageContext.request.contextPath}/account/deactivate"
                    class="m-0">
                <input type="hidden" name="deactivate" value="true" id="accountDeactivateValue" />
                <button type="submit" class="btn btn-danger btn-sm" id="btnConfirmYes">
                  Yes, deactivate
                </button>
              </form>

              <button type="button" class="btn btn-light btn-sm" id="btnConfirmNo">
                No, keep my account
              </button>
            </div>
          </div>

        </div>
      </div>
    </div>
  </div>
</c:if>

<!-- Messages Modal -->
<c:if test="${not empty loginUser}">
  <div class="modal fade" id="messagesModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-xl">
      <div class="modal-content" style="border-radius:16px; overflow:hidden;">

        <div class="modal-header" style="background:linear-gradient(180deg, rgba(13,110,253,.10), rgba(13,110,253,.02));">
          <h5 class="modal-title fw-bold">
            <i class="bi bi-envelope me-2"></i> Messages
          </h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
        </div>

        <div class="modal-body p-0" style="height: min(75vh, 650px); overflow:hidden;">
          <iframe
            id="messagesFrame"
            src=""
            style="width:100%; height:100%; border:0; display:block;"
            loading="lazy"></iframe>
        </div>

      </div>
    </div>
  </div>
</c:if>

<!-- ✅ Logout Confirm Modal (ADDED) -->
<div class="modal fade" id="logoutModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content" style="border-radius:14px;">

      <div class="modal-header border-0 pb-1">
        <h5 class="modal-title">Sign out</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>

      <div class="modal-body pt-1">
        Are you sure you want to sign out of your account?
      </div>

      <div class="modal-footer border-0 pt-0">
        <a class="btn btn-danger"
           href="${pageContext.request.contextPath}/logout">
          Yes, log me out
        </a>
        <button type="button" class="btn btn-light" data-bs-dismiss="modal">
          Cancel
        </button>
      </div>

    </div>
  </div>
</div>

<script>
function openAccountSettingsModal(){
  const el = document.getElementById('accountSettingsModal');
  if(!el) return;
  new bootstrap.Modal(el).show();
}

function openChannelModal(){
  const el = document.getElementById('channelSwitchModal');
  if(!el) return;
  new bootstrap.Modal(el).show();
}

function openMessagesModal(){
  const modalEl = document.getElementById('messagesModal');
  const frame = document.getElementById('messagesFrame');
  if(!modalEl || !frame) return;

  frame.src = '${pageContext.request.contextPath}/messages';

  const modal = bootstrap.Modal.getOrCreateInstance(modalEl);
  modal.show();
}

/* ✅ Logout modal open */
function openLogoutModal(){
  const el = document.getElementById('logoutModal');
  if(!el) return;
  bootstrap.Modal.getOrCreateInstance(el).show();
}

// When modal closes: reload page so unread badge updates
document.addEventListener('DOMContentLoaded', function(){
  const modalEl = document.getElementById('messagesModal');
  if(modalEl){
    modalEl.addEventListener('hidden.bs.modal', function(){
      try{
        const frame = document.getElementById('messagesFrame');
        if(frame) frame.src = '';
      }catch(e){}
      location.reload();
    });
  }
});

/* ===========================
   Search Autocomplete (JSP SAFE)
   =========================== */
(function(){
  var ctx = '${pageContext.request.contextPath}';
  var input = document.getElementById('globalSearchInput');
  var btn = document.getElementById('globalSearchBtn');
  var box = document.getElementById('searchSuggestBox');

  if(!input || !box) return;

  var timer = null;
  var items = [];
  var activeIndex = -1;
  var lastQ = '';
  var aborter = null;

  function escapeHtml(s){
    s = s || '';
    return s.replace(/[&<>"']/g, function(m){
      return ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'})[m];
    });
  }

  function hideBox(){
    box.classList.add('d-none');
    box.innerHTML = '';
    items = [];
    activeIndex = -1;
  }

  function showBox(){
    box.classList.remove('d-none');
  }

  function setActive(idx){
    var rows = box.querySelectorAll('.yt-suggest-item');
    for(var i=0;i<rows.length;i++) rows[i].classList.remove('active');
    if(idx >= 0 && idx < rows.length){
      rows[idx].classList.add('active');
      activeIndex = idx;
    }else{
      activeIndex = -1;
    }
  }

  function go(item){
    if(!item) return;
    if(item.videoId){
      window.location.href = ctx + '/video/watch?id=' + item.videoId;
      return;
    }
    var q = (item.text || item.title || input.value || '').trim();
    if(q){
      window.location.href = ctx + '/search?q=' + encodeURIComponent(q);
    }
  }

  function render(list){
    if(!list || list.length === 0){
      hideBox();
      return;
    }

    items = list;
    activeIndex = -1;

    var html = '';
    for(var i=0; i<list.length; i++){
      var it = list[i] || {};
      var title = escapeHtml(it.title || it.text || '');
      var sub = escapeHtml(it.channelName || '');
      var isVideo = !!it.videoId;

      html += '<div class="yt-suggest-item" data-idx="' + i + '">' +
                '<div class="yt-suggest-icon">' +
                  '<i class="bi ' + (isVideo ? 'bi-play-circle' : 'bi-search') + '"></i>' +
                '</div>' +
                '<div>' +
                  '<div class="yt-suggest-title">' + title + '</div>' +
                  (sub ? ('<div class="yt-suggest-sub">' + sub + '</div>') : '') +
                '</div>' +
              '</div>';
    }

    box.innerHTML = html;
    showBox();
  }

  function fetchSuggest(q){
    if(aborter) aborter.abort();
    aborter = new AbortController();

    var url = ctx + '/search/suggest?q=' + encodeURIComponent(q);
    return fetch(url, { signal: aborter.signal })
      .then(function(res){
        if(!res.ok) return [];
        return res.json();
      })
      .catch(function(){
        return [];
      });
  }

  function schedule(){
    var q = (input.value || '').trim();
    if(q.length < 2){
      hideBox();
      return;
    }
    if(q === lastQ) return;

    if(timer) clearTimeout(timer);
    timer = setTimeout(function(){
      lastQ = q;
      fetchSuggest(q).then(function(list){
        render(list);
      });
    }, 200);
  }

  // type -> show suggestions
  input.addEventListener('input', schedule);
  input.addEventListener('focus', schedule);

  // click search button -> search
  if(btn){
    btn.addEventListener('click', function(e){
      e.preventDefault();
      var q = (input.value || '').trim();
      if(q) window.location.href = ctx + '/search?q=' + encodeURIComponent(q);
      else input.focus();
    });
  }

  // keyboard navigation
  input.addEventListener('keydown', function(e){
    if(box.classList.contains('d-none')) return;

    var max = items.length;
    if(max === 0) return;

    if(e.key === 'ArrowDown'){
      e.preventDefault();
      setActive((activeIndex + 1) % max);
    }else if(e.key === 'ArrowUp'){
      e.preventDefault();
      setActive((activeIndex - 1 + max) % max);
    }else if(e.key === 'Enter'){
      if(activeIndex >= 0){
        e.preventDefault();
        go(items[activeIndex]);
      }
      // else allow normal form submit (GET /search?q=)
    }else if(e.key === 'Escape'){
      hideBox();
    }
  });

  // click suggestion
  box.addEventListener('click', function(e){
    var row = e.target.closest('.yt-suggest-item');
    if(!row) return;
    var idx = parseInt(row.getAttribute('data-idx'), 10);
    go(items[idx]);
  });

  // hover highlight
  box.addEventListener('mousemove', function(e){
    var row = e.target.closest('.yt-suggest-item');
    if(!row) return;
    var idx = parseInt(row.getAttribute('data-idx'), 10);
    setActive(idx);
  });

  // click outside close
  document.addEventListener('click', function(e){
    if(e.target.closest('#searchForm')) return;
    hideBox();
  });

})();

// Sidebar toggle
(function(){
  var btn = document.getElementById("btnSidebar");
  if(!btn) return;
  btn.addEventListener("click", function(){
    document.body.classList.toggle("yt-collapsed");
  });
})();

// Notifications mark-read
(function(){
  const ctx = '${pageContext.request.contextPath}';
  const toggle = document.getElementById('notifDropdownToggle');
  if(!toggle) return;

  const hasChannel = ${not empty currentChannel ? "true" : "false"};
  const badge = toggle.querySelector('.badge');
  let marked = false;

  toggle.addEventListener('shown.bs.dropdown', function(){
    if(marked) return;

    const url = hasChannel
      ? (ctx + '/channel/notifications/mark-read')
      : (ctx + '/notifications/mark-read');

    fetch(url, { method: 'POST' })
      .then(() => {
        marked = true;
        if (badge) badge.style.display = 'none';
      })
      .catch(err => console.log('mark-read error', err));
  });
})();
</script>
