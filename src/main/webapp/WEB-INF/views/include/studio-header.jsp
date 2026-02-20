<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<c:set var="isDeactivated" value="${not empty channel and channel.isDeactivate}" />

<style>
  .top-navbar {
    height: 64px;
    background: #fff;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 0 16px;
    border-bottom: 1px solid #e0e0e0;
    position: sticky;
    top: 0;
    z-index: 1000;
  }

  .studio-logo {
    display: flex;
    align-items: center;
    font-weight: 500;
    font-size: 18px;
    color: #111;
    text-decoration: none;
  }
  .studio-logo i {
    font-size: 24px;
    margin-right: 6px;
    color: #f00;
  }

  .search-container { flex: 1; display: flex; justify-content: center; }
  .search-box {
    width: 100%;
    max-width: 420px;
    display: flex;
    align-items: center;
    background: #f1f1f1;
    border-radius: 20px;
    padding: 6px 12px;
  }
  .search-box i { margin-right: 8px; color: #606060; }
  .search-box input {
    flex: 1;
    border: none;
    outline: none;
    background: transparent;
    font-size: 14px;
  }

  .navbar-actions { display: flex; align-items: center; gap: 12px; }

  .icon-btn {
    width: 36px;
    height: 36px;
    border-radius: 50%;
    background: transparent;
    border: none;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    cursor: pointer;
    font-size: 18px;
    color: #111;
    text-decoration: none;
  }
  .icon-btn:hover { background: #f2f2f2; color: #111; }

  .create-btn {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 6px 12px;
    border-radius: 18px;
    background: #065fd4;
    color: #fff;
    text-decoration: none;
    font-size: 14px;
  }
  .create-btn i { font-size: 16px; }
  .create-btn:hover { color: #fff; background: #0b5ed7; text-decoration: none; }

  .profile-avatar {
    width: 32px;
    height: 32px;
    border-radius: 50%;
    background: #ccc;
    object-fit: cover;
    cursor: pointer;
    display: inline-block;
  }

  .notif-read { opacity: 0.6; }

  .channel-settings-overlay {
    position: fixed;
    inset: 0;
    background: rgba(0,0,0,0.6);
    display: none;
    align-items: center;
    justify-content: center;
    z-index: 1200;
  }

  .channel-settings-modal {
    background: #fff;
    border-radius: 12px;
    width: 420px;
    max-height: 80vh;
    padding: 16px;
    box-shadow: 0 4px 16px rgba(0,0,0,0.3);
    display: flex;
    flex-direction: column;
  }

  .channel-settings-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 12px;
  }

  .channel-settings-title { font-size: 18px; font-weight: 500; }
  .channel-settings-close {
    border: none;
    background: transparent;
    font-size: 22px;
    cursor: pointer;
  }

  .channel-settings-body { font-size: 14px; color: #333; }
  .channel-settings-body p { margin-bottom: 10px; }

  .channel-status-pill {
    display: inline-block;
    padding: 2px 8px;
    border-radius: 999px;
    font-size: 11px;
    font-weight: 500;
    margin-left: 8px;
  }
  .channel-status-active { background: #e8f5e9; color: #2e7d32; }
  .channel-status-deactivated { background: #ffebee; color: #c62828; }

  .confirm-box {
    margin-top: 12px;
    padding: 10px 12px;
    border-radius: 8px;
    background: #fff3e0;
    border: 1px solid #ffb74d;
    display: none;
    font-size: 13px;
  }

  .btn-small {
    padding: 6px 12px;
    border-radius: 4px;
    border: none;
    font-size: 13px;
    cursor: pointer;
  }
</style>

<div class="top-navbar">
  <a href="${pageContext.request.contextPath}/home" class="studio-logo">
    <i class="bi bi-play-btn-fill"></i>
    <span>YouTube Studio</span>
  </a>

  <div class="search-container">
    <div class="search-box">
      <i class="bi bi-search"></i>
      <input type="text" placeholder="Search across your channel">
    </div>
  </div>

  <div class="navbar-actions">

    <a href="javascript:void(0)"
       id="notifBellBtn"
       class="icon-btn position-relative"
       onclick="toggleNotifPanel()">
      <i class="bi bi-bell"></i>

      <span id="notifBadge"
            class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger
                   <c:if test='${unreadNotificationCount <= 0}'>d-none</c:if>"
            style="font-size: 10px;"
            data-unread="${unreadNotificationCount}">
        <c:out value="${unreadNotificationCount}" />
      </span>
    </a>

    <div id="notifPanel"
         class="position-fixed d-none"
         style="top: 64px; right: 24px; z-index: 1100;">
      <div class="card shadow" style="width: 360px; max-height: 420px;">
        <div class="card-header d-flex justify-content-between align-items-center">
          <span>Notifications</span>
          <a href="${pageContext.request.contextPath}/channel/notifications" class="small">View all</a>
        </div>

        <div class="list-group list-group-flush"
             style="max-height: 360px; overflow-y: auto; overflow-x: hidden;">

          <c:if test="${empty notifications}">
            <div class="p-3 text-muted small">No notifications yet.</div>
          </c:if>

          <c:forEach var="n" items="${notifications}">
            <c:set var="actor" value="${empty n.actorName ? 'Someone' : n.actorName}"/>

            <c:set var="notifHref" value="${pageContext.request.contextPath}/channel/notifications" />
            <c:if test="${n.videoId != null}">
              <c:set var="notifHref" value="${pageContext.request.contextPath}/watch?id=${n.videoId}" />
            </c:if>

            <a class="list-group-item list-group-item-action d-flex justify-content-between align-items-start notif-item
                      <c:if test='${n.read}'>notif-read</c:if>"
               data-id="${n.id}"
               data-read="${n.read}"
               href="${notifHref}">
              <div class="me-2" style="font-size: 13px;">
                <div>
                  <c:choose>
                    <c:when test="${n.type == 'VIDEO_LIKE'}">
                      <strong><c:out value="${actor}"/></strong> liked your video
                      <c:if test="${not empty n.videoTitle}">
                        "<strong><c:out value="${n.videoTitle}"/></strong>"
                      </c:if>.
                    </c:when>

                    <c:when test="${n.type == 'SUBSCRIBE'}">
                      <strong><c:out value="${actor}"/></strong> subscribed to your channel.
                    </c:when>

                    <%-- ✅ ADMIN BAN --%>
                    <c:when test="${n.type == 'ADMIN_VIDEO_BAN'}">
                      <strong><c:out value="${actor}"/></strong> banned your video
                      <c:if test="${not empty n.videoTitle}">
                        "<strong><c:out value="${n.videoTitle}"/></strong>"
                      </c:if>.
                      <c:if test="${not empty n.message}">
                        <div class="small" style="color:#d93025; line-height:1.2;">
                          Reason: <c:out value="${n.message}"/>
                        </div>
                      </c:if>

                      <div class="small" style="line-height:1.2;">
                        <a href="${pageContext.request.contextPath}/messages/contact-admin?videoId=${n.videoId}"
                           class="text-primary"
                           style="text-decoration:underline;"
                           onclick="event.preventDefault();event.stopPropagation();window.location.href=this.href;">
                          Contact admin team
                        </a>
                      </div>
                    </c:when>

                    <%-- ✅ ADMIN UNBAN --%>
                    <c:when test="${n.type == 'ADMIN_VIDEO_UNBAN'}">
                      <strong><c:out value="${actor}"/></strong> unbanned your video
                      <c:if test="${not empty n.videoTitle}">
                        "<strong><c:out value="${n.videoTitle}"/></strong>"
                      </c:if>.
                      <c:if test="${not empty n.message}">
                        <div class="small" style="color:#d93025; line-height:1.2;">
                          Reason: <c:out value="${n.message}"/>
                        </div>
                      </c:if>

                      <div class="small" style="line-height:1.2;">
                        <a href="${pageContext.request.contextPath}/messages/contact-admin?videoId=${n.videoId}"
                           class="text-primary"
                           style="text-decoration:underline;"
                           onclick="event.preventDefault();event.stopPropagation();window.location.href=this.href;">
                          Contact admin team
                        </a>
                      </div>
                    </c:when>

                    <c:when test="${n.type == 'COMMENT'}">
                      <strong><c:out value="${actor}"/></strong> commented on your video
                      <c:if test="${not empty n.videoTitle}">
                        "<strong><c:out value="${n.videoTitle}"/></strong>"
                      </c:if>.
                    </c:when>

                    <c:when test="${n.type == 'REPLY'}">
                      <strong><c:out value="${actor}"/></strong> replied to your comment
                      <c:if test="${not empty n.videoTitle}">
                        on "<strong><c:out value="${n.videoTitle}"/></strong>".
                      </c:if>
                    </c:when>

                    <c:when test="${n.type == 'COMMENT_LIKE'}">
                      <strong><c:out value="${actor}"/></strong> liked your comment
                      <c:if test="${not empty n.videoTitle}">
                        on "<strong><c:out value="${n.videoTitle}"/></strong>".
                      </c:if>
                    </c:when>

                    <c:otherwise>
                      <strong><c:out value="${actor}"/></strong> did something: <c:out value="${n.type}"/>.
                    </c:otherwise>
                  </c:choose>
                </div>

                <div class="text-muted" style="font-size: 11px;">
                  <c:out value="${n.timeAgo}"/>
                </div>
              </div>

              <c:if test="${n.videoId != null}">
               <img src="${pageContext.request.contextPath}/video/thumbnail?id=${n.videoId}"
                     style="width: 80px; height: 45px; object-fit: cover; border-radius: 4px;"
                     onerror="this.style.display='none';" />
              </c:if>
            </a>
          </c:forEach>

        </div>
      </div>
    </div>

       <a href="javascript:void(0)" class="icon-btn" title="Channel settings"
       onclick="openChannelSettingsModal()">
      <i class="bi bi-gear"></i>
    </a>

    <c:choose>
      <c:when test="${not empty channel and not empty channel.profilePath}">
        <img src="${pageContext.request.contextPath}/channel/profile?id=${channel.id}"
             class="profile-avatar"
             alt="Profile"
             onerror="this.style.display='none';" />
      </c:when>
      <c:otherwise>
        <div class="profile-avatar" style="background: linear-gradient(135deg, #ccc, #e0e0e0);"></div>
      </c:otherwise>
    </c:choose>
  </div>
</div>

<!-- Channel settings modal -->
<div class="channel-settings-overlay" id="channelSettingsOverlay">
  <div class="channel-settings-modal">
    <div class="channel-settings-header">
      <span class="channel-settings-title">Channel settings</span>
      <button type="button" class="channel-settings-close"
              onclick="closeChannelSettingsModal()">&times;</button>
    </div>

    <div class="channel-settings-body">
      <c:if test="${empty channel}">
        <p>No channel selected.</p>
      </c:if>

      <c:if test="${not empty channel}">
        <p>
          Channel: <strong><c:out value="${channel.name}"/></strong>
          <c:choose>
            <c:when test="${isDeactivated}">
              <span class="channel-status-pill channel-status-deactivated">Deactivated</span>
            </c:when>
            <c:otherwise>
              <span class="channel-status-pill channel-status-active">Active</span>
            </c:otherwise>
          </c:choose>
        </p>

        <p style="font-size: 13px; color: #606060;">
          You can deactivate this channel to hide its content. You can reactivate it later from here.
        </p>

        <c:choose>
          <c:when test="${isDeactivated}">
            <!-- Reactivate -->
            <form id="channelReactivateForm"
                  action="${pageContext.request.contextPath}/channel/deactivate"
                  method="post">
              <input type="hidden" name="channelId" value="${channel.id}" />
              <input type="hidden" name="deactivate" value="0" />

              <button type="button" class="btn-small"
                      style="background:#2e7d32;color:#fff;"
                      onclick="showChannelReactivateConfirm()">
                Reactivate channel
              </button>

              <button type="button" class="btn-small"
                      style="margin-left:8px;background:#e0e0e0;"
                      onclick="closeChannelSettingsModal()">
                Cancel
              </button>

              <div id="channelReactivateConfirmBox" class="confirm-box">
                <div style="margin-bottom:8px;">
                  Reactivate <strong><c:out value="${channel.name}"/></strong> ?
                </div>
                <button type="button" class="btn-small"
                        style="background:#2e7d32;color:#fff;"
                        onclick="submitChannelReactivateForm()">
                  Yes, reactivate
                </button>
                <button type="button" class="btn-small"
                        style="margin-left:8px;background:#e0e0e0;"
                        onclick="hideChannelReactivateConfirm()">
                  No, keep deactivated
                </button>
              </div>
            </form>
          </c:when>

          <c:otherwise>
            <!-- Deactivate -->
            <form id="channelDeactivateForm"
                  action="${pageContext.request.contextPath}/channel/deactivate"
                  method="post">
              <input type="hidden" name="channelId" value="${channel.id}" />
              <input type="hidden" name="deactivate" value="1" />

              <button type="button" class="btn-small"
                      style="background:#c62828;color:#fff;"
                      onclick="showChannelDeactivateConfirm()">
                Deactivate channel
              </button>

              <button type="button" class="btn-small"
                      style="margin-left:8px;background:#e0e0e0;"
                      onclick="closeChannelSettingsModal()">
                Cancel
              </button>

              <div id="channelDeactivateConfirmBox" class="confirm-box">
                <div style="margin-bottom:8px;">
                  Are you sure you want to deactivate <strong><c:out value="${channel.name}"/></strong> ?
                </div>
                <button type="button" class="btn-small"
                        style="background:#c62828;color:#fff;"
                        onclick="submitChannelDeactivateForm()">
                  Yes, deactivate
                </button>
                <button type="button" class="btn-small"
                        style="margin-left:8px;background:#e0e0e0;"
                        onclick="hideChannelDeactivateConfirm()">
                  No, keep active
                </button>
              </div>
            </form>
          </c:otherwise>
        </c:choose>
      </c:if>
    </div>
  </div>
</div>

<script>
  let unreadCount = 0;

  function initNotifBadge() {
    const badge = document.getElementById('notifBadge');
    if (!badge) return;
    unreadCount = Number(badge.getAttribute('data-unread') || '0');
    updateNotifBadge(unreadCount);
  }

  function updateNotifBadge(count) {
    const badge = document.getElementById('notifBadge');
    if (!badge) return;

    if (count > 0) {
      badge.textContent = count;
      badge.dataset.unread = String(count);
      badge.classList.remove('d-none');
    } else {
      badge.textContent = '';
      badge.dataset.unread = '0';
      badge.classList.add('d-none');
    }
  }

  async function markNotificationRead(id, el) {
    if (el.classList.contains('notif-read')) return;

    try {
      const resp = await fetch(
        '${pageContext.request.contextPath}/channel/notification-read?id=' + encodeURIComponent(id),
        { method: 'POST', headers: { 'X-Requested-With': 'XMLHttpRequest' } }
      );
      if (!resp.ok) return;

      el.classList.add('notif-read');
      el.dataset.read = 'true';

      if (unreadCount > 0) {
        unreadCount--;
        updateNotifBadge(unreadCount);
      }
    } catch (e) {
      console.error(e);
    }
  }

  function initNotificationItems() {
    const items = document.querySelectorAll('.notif-item');
    items.forEach(function (item) {
      item.addEventListener('click', function (e) {
        // if user clicked the inner "contact admin team" link, do nothing here
        if (e.target && (e.target.closest && e.target.closest('a'))) {
          const a = e.target.closest('a');
          if (!a.classList.contains('notif-item')) return;
        }

        const id     = this.getAttribute('data-id');
        const isRead = this.getAttribute('data-read') === 'true';
        const href   = this.getAttribute('href');

        if (!id) return;

        if (isRead) {
          // already read -> normal navigation
          return;
        }

        e.preventDefault();
        markNotificationRead(id, this).then(function () {
          if (href) window.location.href = href;
        });
      });
    });
  }

  function toggleNotifPanel() {
    const panel = document.getElementById('notifPanel');
    if (!panel) return;
    panel.classList.toggle('d-none');
  }

  document.addEventListener('click', function (e) {
    const panel = document.getElementById('notifPanel');
    const bell  = document.getElementById('notifBellBtn');
    if (!panel || !bell) return;

    if (!panel.classList.contains('d-none')) {
      if (!panel.contains(e.target) && !bell.contains(e.target)) {
        panel.classList.add('d-none');
      }
    }
  });

  function openChannelSettingsModal() {
    const overlay = document.getElementById('channelSettingsOverlay');
    if (overlay) overlay.style.display = 'flex';
  }
  function closeChannelSettingsModal() {
    const overlay = document.getElementById('channelSettingsOverlay');
    if (overlay) overlay.style.display = 'none';
    hideChannelDeactivateConfirm();
    hideChannelReactivateConfirm();
  }

  document.addEventListener('click', function (e) {
    const overlay = document.getElementById('channelSettingsOverlay');
    if (!overlay) return;
    if (e.target === overlay) closeChannelSettingsModal();
  });

  function showChannelDeactivateConfirm() {
    const box = document.getElementById('channelDeactivateConfirmBox');
    if (box) box.style.display = 'block';
  }
  function hideChannelDeactivateConfirm() {
    const box = document.getElementById('channelDeactivateConfirmBox');
    if (box) box.style.display = 'none';
  }
  function submitChannelDeactivateForm() {
    const form = document.getElementById('channelDeactivateForm');
    if (form) form.submit();
  }

  function showChannelReactivateConfirm() {
    const box = document.getElementById('channelReactivateConfirmBox');
    if (box) box.style.display = 'block';
  }
  function hideChannelReactivateConfirm() {
    const box = document.getElementById('channelReactivateConfirmBox');
    if (box) box.style.display = 'none';
  }
  function submitChannelReactivateForm() {
    const form = document.getElementById('channelReactivateForm');
    if (form) form.submit();
  }

  document.addEventListener('DOMContentLoaded', function () {
    initNotifBadge();
    initNotificationItems();
  });
</script>
