<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<%--
  Prefer currentChannel from CurrentChannelInterceptor.
  Fallback to request attribute "channel" if some pages use that name.
--%>
<c:set var="sidebarChannel"
       value="${not empty requestScope.currentChannel ? requestScope.currentChannel : requestScope.channel}" />

<c:set var="sidebarChannelId"
       value="${not empty sidebarChannel ? sidebarChannel.id : null}" />

<style>
  :root { --yt-sidebar-width: 240px; }

  .sidebar {
    position: fixed;
    top: 64px;
    left: 0;
    width: var(--yt-sidebar-width);
    height: calc(100vh - 64px);
    background: #fff;
    border-right: 1px solid #e5e5e5;
    padding: 14px 10px;
    overflow-y: auto;
    z-index: 900;
  }

  .sidebar-channel {text-align:center; padding: 10px 10px 14px; border-bottom: 1px solid #eee; margin-bottom: 10px; }
  .sidebar-channel-avatar, .sidebar-channel-placeholder {
    width: 100px; height: 100px; border-radius: 50%;
    display: inline-flex; align-items: center; justify-content: center;
    object-fit: cover; background: #f2f2f2;
  }
  .sidebar-channel-name { margin-top: 10px; font-size: 12px; color: #606060; }
  .sidebar-channel-subtitle { font-size: 14px; font-weight: 600; color: #111; }

  .sidebar-menu { list-style: none; padding: 10px 0 0; margin: 0; }
  .sidebar-menu-item {
    display: flex; align-items: center; gap: 10px;
    padding: 10px 12px;
    border-radius: 10px;
    text-decoration: none;
    color: #111;
    font-size: 14px;
  }
  .sidebar-menu-item:hover { background: #f2f2f2; }
  .sidebar-menu-item i { font-size: 18px; }

  .logout-modal-overlay {
    position: fixed; inset: 0;
    background: rgba(0,0,0,0.6);
    display: none;
    align-items: center;
    justify-content: center;
    z-index: 9999;
  }
  .logout-modal {
    background: #fff;
    border-radius: 12px;
    width: 360px;
    max-width: 90vw;
    padding: 16px 18px 14px;
    box-shadow: 0 4px 16px rgba(0,0,0,0.3);
    color: #111;
    font-family: Arial, sans-serif;
  }
  .logout-modal-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px; }
  .logout-modal-header span { font-size: 18px; font-weight: 500; }
  .logout-modal-close { border: none; background: transparent; font-size: 22px; cursor: pointer; line-height: 1; }

  .logout-modal-body { font-size: 14px; color: #333; margin-bottom: 14px; }
  .logout-modal-actions { display: flex; justify-content: flex-end; gap: 8px; }

  .logout-btn-cancel, .logout-btn-confirm {
    border-radius: 6px;
    font-size: 14px;
    padding: 8px 14px;
    cursor: pointer;
    border: none;
  }
  .logout-btn-cancel { background: #e0e0e0; color: #111; }
  .logout-btn-cancel:hover { background: #d3d3d3; }
  .logout-btn-confirm { background: #d32f2f; color: #fff; }
  .logout-btn-confirm:hover { background: #b71c1c; }
</style>

<div class="sidebar" id="sidebar">
  <div class="sidebar-channel">
    <c:choose>
      <c:when test="${not empty sidebarChannel and sidebarChannel.hasProfile}">
        <img src="${pageContext.request.contextPath}/channel/profile?id=${sidebarChannelId}"
             class="sidebar-channel-avatar"
             alt="Channel"
             onerror="this.style.display='none';">
      </c:when>
      <c:otherwise>
        <div class="sidebar-channel-placeholder">
          <i class="bi bi-person-fill"></i>
        </div>
      </c:otherwise>
    </c:choose>

    <div class="sidebar-channel-name">Your channel</div>
    <div class="sidebar-channel-subtitle">
      <c:out value="${not empty sidebarChannel ? sidebarChannel.name : 'My Channel'}" />
    </div>
  </div>

  <ul class="sidebar-menu">
    <li>
      <!-- ✅ FIX: use sidebarChannelId (not ${channel.id}) -->
      <a href="${pageContext.request.contextPath}/channel/dashboard?channelId=${sidebarChannelId}"
         class="sidebar-menu-item">
        <i class="bi bi-grid-fill"></i>
        <span>Dashboard</span>
      </a>
    </li>

    <li>
      <!-- ✅ FIX: channelId (not channelIdd) -->
      <a href="${pageContext.request.contextPath}/channel/content?channelId=${sidebarChannelId}"
         class="sidebar-menu-item">
        <i class="bi bi-play-circle"></i>
        <span>Content</span>
      </a>
    </li>

    <li>
      <a href="${pageContext.request.contextPath}/channel/recently-deleted?channelId=${sidebarChannelId}"
         class="sidebar-menu-item">
        <i class="bi bi-trash3"></i>
        <span>Recently Deleted</span>
      </a>
    </li>

    <li>
      <a href="${pageContext.request.contextPath}/logout"
         class="sidebar-menu-item"
         onclick="openLogoutModal(event);">
        <i class="bi bi-box-arrow-right"></i>
        <span>Logout</span>
      </a>
    </li>
  </ul>
</div>

<div class="logout-modal-overlay" id="logoutModalOverlay">
  <div class="logout-modal">
    <div class="logout-modal-header">
      <span>Sign out</span>
      <button type="button" class="logout-modal-close" onclick="closeLogoutModal()">&times;</button>
    </div>
    <div class="logout-modal-body">
      Are you sure you want to sign out of your account?
    </div>
    <div class="logout-modal-actions">
      <button type="button" class="logout-btn-confirm" onclick="confirmLogout()">Yes, log me out</button>
      <button type="button" class="logout-btn-cancel" onclick="closeLogoutModal()">Cancel</button>
    </div>
  </div>
</div>

<script>
  function openLogoutModal(event) {
    if (event) event.preventDefault();
    const overlay = document.getElementById('logoutModalOverlay');
    if (overlay) overlay.style.display = 'flex';
  }

  function closeLogoutModal() {
    const overlay = document.getElementById('logoutModalOverlay');
    if (overlay) overlay.style.display = 'none';
  }

  function confirmLogout() {
    window.location.href = '<%= request.getContextPath() %>/logout';
  }

  document.addEventListener('click', function (e) {
    const overlay = document.getElementById('logoutModalOverlay');
    if (!overlay || overlay.style.display !== 'flex') return;
    if (e.target === overlay) closeLogoutModal();
  });
</script>
