<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="loginUser" value="${sessionScope.loginUser}" />

<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet" />

<style>
  :root{
    --yt-bg:#f9f9f9;
    --yt-card:#fff;
    --yt-border:#e5e5e5;
    --yt-text:#0f0f0f;
    --yt-sub:#606060;
    --yt-blue:#065fd4;
    --yt-red:#ff0000;
    --yt-danger:#d32f2f;
    --yt-shadow:0 2px 10px rgba(0,0,0,.06);
  }

  /* --- Topbar (YouTube Studio style) --- */
  .topbar{
    background:var(--yt-card);
    height:56px;
    border-bottom:1px solid var(--yt-border);
    display:flex;
    align-items:center;
    justify-content:space-between;
    padding:0 16px;
    position:fixed;
    top:0; left:0; right:0;
    z-index:2000;
  }
  .logo-section{ display:flex; align-items:center; gap:12px; min-width:240px; }
  .hamburger{
    width:40px;height:40px;border-radius:999px;
    display:flex;align-items:center;justify-content:center;
    cursor:pointer;
  }
  .hamburger:hover{ background:rgba(0,0,0,.05); }

  .logo{
    display:flex; align-items:center; gap:10px;
    color:var(--yt-text); text-decoration:none;
    font-weight:600;
  }
  .logo i{ color:var(--yt-red); font-size:20px; }
  .logo span{ font-size:14px; letter-spacing:.2px; }

  /* --- Search --- */
  .search-container{ flex:1; display:flex; justify-content:center; padding:0 12px; }
  .search-box{
    width:min(680px, 100%);
    display:flex; align-items:center;
    background:#fff;
    border:1px solid #dcdcdc;
    border-radius:999px;
    overflow:hidden;
    height:40px;
  }
  .search-box input{
    border:none; outline:none;
    width:100%;
    padding:0 14px;
    font-size:14px;
  }
  .search-box button{
    width:52px; height:40px;
    border:none;
    border-left:1px solid #e6e6e6;
    background:#f8f8f8;
    cursor:pointer;
  }
  .search-box button:hover{ background:#efefef; }

  /* --- Right icons --- */
  .right-icons{ display:flex; align-items:center; gap:10px; min-width:240px; justify-content:flex-end; }

  .icon-btn-round{
    width:40px; height:40px; border-radius:999px;
    display:flex; align-items:center; justify-content:center;
    background:#fff;
    border:1px solid transparent;
    text-decoration:none;
    color:var(--yt-text);
    position:relative;
  }
  .icon-btn-round:hover{
    background:rgba(0,0,0,.05);
    border-color:rgba(0,0,0,.04);
    color:var(--yt-text);
  }

  /* --- Avatar --- */
  .user-avatar{
    width:36px; height:36px; border-radius:999px;
    background:var(--yt-blue);
    color:#fff;
    display:flex; align-items:center; justify-content:center;
    font-weight:700;
    cursor:pointer;
    user-select:none;
    text-transform:uppercase;
  }

  /* ---- Simple logout modal styles ---- */
  .modal-overlay-logout{
    position:fixed; inset:0; background:rgba(0,0,0,.45);
    display:none; align-items:center; justify-content:center; z-index:9999;
  }
  .modal-overlay-logout.show{ display:flex; }
  .modal-box-logout{
    background:#fff; border-radius:12px; padding:20px 24px; max-width:360px; width:100%;
    box-shadow:0 10px 25px rgba(0,0,0,.2); font-family:Arial,sans-serif;
  }
  .modal-box-logout h4{ margin:0 0 8px 0; font-size:18px; font-weight:700; }
  .modal-box-logout p{ margin:0 0 18px 0; font-size:14px; color:#444; }
  .modal-buttons-logout{ display:flex; justify-content:flex-end; gap:8px; }
  .btn-logout-cancel,.btn-logout-confirm{
    padding:8px 14px; border-radius:8px; border:none; font-size:14px; cursor:pointer;
    transition:background-color .2s,color .2s,transform .1s;
  }
  .btn-logout-cancel{ background:#f2f2f2; color:#333; }
  .btn-logout-cancel:hover{ background:#e0e0e0; transform:translateY(-1px); }
  .btn-logout-confirm{ background:var(--yt-danger); color:#fff; }
  .btn-logout-confirm:hover{ background:#b71c1c; transform:translateY(-1px); }

  /* ---- Report bell badge ---- */
  .notif-wrap { position:relative; display:inline-flex; align-items:center; justify-content:center; }
  .notif-badge{
    position:absolute; top:-6px; right:-6px;
    background:var(--yt-danger); color:#fff; font-size:11px; font-weight:800;
    min-width:18px; height:18px; border-radius:999px;
    display:flex; align-items:center; justify-content:center;
    padding:0 5px;
  }

  /* ---- Report dropdown list style ---- */
  .report-dd { width:360px; max-height:420px; overflow:auto; padding:0; border-radius:12px; box-shadow:var(--yt-shadow); border:1px solid var(--yt-border); }
  .report-item { padding:10px 12px; cursor:pointer; }
  .report-item:hover { background:#f7f7f7; }
  .report-title { font-weight:700; font-size:13px; }
  .report-sub { font-size:12px; color:#666; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:320px; }
  .report-actions { display:flex; gap:8px; padding:10px 12px; border-top:1px solid #eee; background:#fafafa; position:sticky; bottom:0; }

  /* ✅ Message unread badge (reuse notif-badge style) */
  .msg-badge{
    position:absolute; top:-6px; right:-6px;
    background:var(--yt-danger); color:#fff; font-size:11px; font-weight:800;
    min-width:18px; height:18px; border-radius:999px;
    display:flex; align-items:center; justify-content:center;
    padding:0 5px;
  }
</style>

<div class="topbar">
  <div class="logo-section">
    <div class="hamburger" onclick="toggleSidebar()">
      <i class="bi bi-list" style="font-size:22px;"></i>
    </div>
    <a href="${ctx}/admin" class="logo">
      <i class="bi bi-youtube"></i>
      <span>Admin Studio</span>
    </a>
  </div>

  <div class="search-container">
    <div class="search-box">
      <input type="text" id="globalSearchBox" placeholder="Search videos, channels, users...">
      <button type="button" id="globalSearchButton"><i class="bi bi-search"></i></button>
    </div>
  </div>

  <div class="right-icons">

    <!-- ✅ REPORT BELL -->
    <div class="dropdown">
      <a class="icon-btn-round notif-wrap" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
        <i class="bi bi-flag" style="font-size:18px;"></i>
        <c:if test="${adminUnreadReportCount != null && adminUnreadReportCount > 0}">
          <span class="notif-badge" id="reportUnreadBadge">${adminUnreadReportCount}</span>
        </c:if>
      </a>

      <div class="dropdown-menu dropdown-menu-end report-dd">
        <div class="px-3 py-2" style="border-bottom:1px solid #eee;">
          <div class="fw-bold">Reports</div>
          <div class="text-muted" style="font-size:12px;">
            Unread: <span id="reportUnreadText">${adminUnreadReportCount}</span>
          </div>
        </div>

        <c:choose>
          <c:when test="${empty adminTopReports}">
            <div class="px-3 py-3 text-muted" style="font-size:13px;">No new reports</div>
          </c:when>
          <c:otherwise>
            <c:forEach var="r" items="${adminTopReports}">
              <c:set var="targetUrl" value="${ctx}/admin/reports" />
              <c:if test="${r.targetType == 'VIDEO'}">
                <c:set var="targetUrl" value="${ctx}/video/watch?id=${r.targetId}" />
              </c:if>

              <div class="report-item" data-report-id="${r.id}" data-target-url="${targetUrl}">
                <div class="report-title">
                  <span class="badge bg-danger me-1">NEW</span>
                  ${fn:escapeXml(r.reason)}
                </div>
                <div class="report-sub">
                  ${fn:escapeXml(r.targetType)} • ${fn:escapeXml(r.targetTitle)}
                </div>
              </div>
            </c:forEach>
          </c:otherwise>
        </c:choose>

        <div class="report-actions">
          <a class="btn btn-sm btn-outline-primary w-100" href="${ctx}/admin/reports">View all</a>
          <button type="button" class="btn btn-sm btn-outline-secondary w-100" id="btnMarkAllReportsRead">Mark all read</button>
        </div>
      </div>
    </div>

    <!-- ✅ MESSAGES ICON (Admin) -->
    <a href="${ctx}/admin/messages" class="icon-btn-round notif-wrap" title="Messages">
      <i class="bi bi-chat-dots" style="font-size:18px;"></i>
      <span id="adminMsgBadge" class="msg-badge" style="display:none;">0</span>
    </a>

    <!-- USER AVATAR DROPDOWN -->
    <div class="dropdown">
      <div class="user-avatar" data-bs-toggle="dropdown" aria-expanded="false">
        <c:choose>
          <c:when test="${not empty loginUser}">
            <c:choose>
              <c:when test="${not empty loginUser.firstName}">
                ${fn:substring(loginUser.firstName,0,1)}
              </c:when>
              <c:otherwise>
                A
              </c:otherwise>
            </c:choose>
          </c:when>
          <c:otherwise>A</c:otherwise>
        </c:choose>
      </div>

      <ul class="dropdown-menu dropdown-menu-end" style="border-radius:12px; border:1px solid var(--yt-border); box-shadow:var(--yt-shadow);">
        <li>
          <a class="dropdown-item" href="${ctx}/admin/profile">
            <i class="bi bi-person"></i> Profile
          </a>
        </li>
        <li><hr class="dropdown-divider"></li>
        <li>
          <a class="dropdown-item" href="${ctx}/logout" id="logoutLink">
            <i class="bi bi-box-arrow-right"></i> Sign Out
          </a>
        </li>
      </ul>
    </div>

  </div>
</div>

<!-- Logout confirm modal -->
<div class="modal-overlay-logout" id="logoutModalOverlay">
  <div class="modal-box-logout">
    <h4>Sign out?</h4>
    <p>Are you sure you want to sign out of your account?</p>
    <div class="modal-buttons-logout">
      <button type="button" class="btn-logout-cancel" id="logoutCancelBtn">Cancel</button>
      <button type="button" class="btn-logout-confirm" id="logoutConfirmBtn">Sign Out</button>
    </div>
  </div>
</div>

<script>
  document.addEventListener('DOMContentLoaded', function () {
    const ctx = '${ctx}';

    // Global search:
    const input  = document.getElementById('globalSearchBox');
    const button = document.getElementById('globalSearchButton');

    function applyGlobalSearch() {
      if (!input) return;
      const q = (input.value || '').toLowerCase().trim();

      if (window.__dtInstance && typeof window.__dtInstance.search === 'function') {
        window.__dtInstance.search(q).draw();
        return;
      }

      const tbody = document.querySelector('.video-table tbody') ||
                    document.querySelector('.user-table tbody') ||
                    document.querySelector('.channel-table tbody');
      if (!tbody) return;

      const rows = tbody.querySelectorAll('tr');
      rows.forEach(function (tr) {
        const text = (tr.innerText || '').toLowerCase();
        tr.style.display = (q === '' || text.indexOf(q) !== -1) ? '' : 'none';
      });
    }

    if (input) input.addEventListener('keyup', applyGlobalSearch);
    if (button) button.addEventListener('click', applyGlobalSearch);

    // Logout modal
    const logoutLink = document.getElementById('logoutLink');
    const overlay = document.getElementById('logoutModalOverlay');
    const cancelBtn = document.getElementById('logoutCancelBtn');
    const confirmBtn = document.getElementById('logoutConfirmBtn');

    if (logoutLink && overlay && cancelBtn && confirmBtn) {
      const logoutUrl = logoutLink.getAttribute('href');

      logoutLink.addEventListener('click', function (e) {
        e.preventDefault();
        overlay.classList.add('show');
      });

      cancelBtn.addEventListener('click', function () {
        overlay.classList.remove('show');
      });

      confirmBtn.addEventListener('click', function () {
        window.location.href = logoutUrl;
      });

      overlay.addEventListener('click', function (evt) {
        if (evt.target === overlay) overlay.classList.remove('show');
      });
    }

    // ✅ Report dropdown: click report -> mark read + redirect
    document.querySelectorAll('.report-item[data-report-id]').forEach(function (item) {
      item.addEventListener('click', async function () {
        const reportId = item.getAttribute('data-report-id');
        const targetUrl = item.getAttribute('data-target-url') || (ctx + '/admin/reports');

        try {
          const form = new URLSearchParams();
          form.append('id', reportId);

          await fetch(ctx + '/admin/reports/mark-read', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: form.toString()
          });
        } catch (e) {}

        window.location.href = targetUrl;
      });
    });

    // ✅ mark all reports read
    const btnAll = document.getElementById('btnMarkAllReportsRead');
    if (btnAll) {
      btnAll.addEventListener('click', async function (e) {
        e.preventDefault();
        e.stopPropagation();

        try {
          const res = await fetch(ctx + '/admin/reports/mark-all-read', { method:'POST' });
          const data = await res.json().catch(()=>({ok:false}));
          if (!res.ok || !data.ok) return;

          const badge = document.getElementById('reportUnreadBadge');
          if (badge) badge.remove();

          const txt = document.getElementById('reportUnreadText');
          if (txt) txt.textContent = '0';

          document.querySelectorAll('.report-item').forEach(el => el.remove());
        } catch (e) {}
      });
    }

    // ✅ Message unread badge refresh
    const msgBadge = document.getElementById('adminMsgBadge');

    async function refreshMsg() {
      if (!msgBadge) return;

      try {
        const res = await fetch(ctx + '/admin/messages/unread-count', {
          headers: { 'Accept': 'application/json' }
        });
        if (!res.ok) return;
        const data = await res.json();
        const n = Number(data.unread || 0);

        if (n > 0) {
          msgBadge.textContent = (n > 99) ? '99+' : String(n);
          msgBadge.style.display = 'flex';
        } else {
          msgBadge.style.display = 'none';
        }
      } catch (e) {
        // ignore
      }
    }

    refreshMsg();
    setInterval(refreshMsg, 8000);
  });
</script>
