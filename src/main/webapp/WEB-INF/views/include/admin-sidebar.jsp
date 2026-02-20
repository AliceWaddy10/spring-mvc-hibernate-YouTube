<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<style>
  :root{
    --sidebar-width:240px;
    --yt-border:#e5e5e5;
    --yt-sub:#606060;
    --yt-text:#0f0f0f;
    --yt-blue:#065fd4;
  }

  .sidebar{
    position:fixed;
    left:0;
    top:56px;
    width:var(--sidebar-width);
    height:calc(100vh - 56px);
    background:#fff;
    border-right:1px solid var(--yt-border);
    overflow-y:auto;
    padding:10px 8px;
    z-index:1000;
  }
  .sidebar .nav-link{
    display:flex;
    align-items:center;
    gap:12px;
    padding:10px 12px;
    border-radius:10px;
    color:var(--yt-text);
    font-weight:600;
    font-size:14px;
  }
  .sidebar .nav-link i{ color:var(--yt-sub); font-size:18px; }
  .sidebar .nav-link:hover{ background:rgba(0,0,0,.05); }
  .sidebar .nav-link.active{
    background:rgba(6,95,212,.10);
    color:var(--yt-blue);
  }
  .sidebar .nav-link.active i{ color:var(--yt-blue); }

  .sidebar-divider{ border-color:var(--yt-border); margin:12px 10px; }

  @media (max-width:768px){
    .sidebar{ transform:translateX(-100%); transition:transform .3s; }
    .sidebar.active{ transform:translateX(0); }
  }
</style>

<div class="sidebar" id="sidebar">
  <ul class="nav flex-column">
    <li class="nav-item">
      <a class="nav-link" href="${ctx}/admin">
        <i class="bi bi-house-door"></i> <span>Dashboard</span>
      </a>
    </li>

    <li class="nav-item">
      <a class="nav-link" href="${ctx}/admin/videos">
        <i class="bi bi-play-btn"></i> <span>Content</span>
      </a>
    </li>

    <li class="nav-item">
      <a class="nav-link" href="${ctx}/admin/reports">
        <i class="bi bi-flag"></i> <span>Reports</span>
      </a>
    </li>
  </ul>

  <hr class="sidebar-divider">

  <ul class="nav flex-column">
    <li class="nav-item">
      <a class="nav-link" href="${ctx}/admin/users">
        <i class="bi bi-people"></i> <span>Users</span>
      </a>
    </li>
    <li class="nav-item">
      <a class="nav-link" href="${ctx}/admin/channels">
        <i class="bi bi-collection-play"></i> <span>Channels</span>
      </a>
    </li>
    <li class="nav-item">
      <a class="nav-link" href="${ctx}/admin/categories">
        <i class="bi bi-tags"></i> <span>Video Categories</span>
      </a>
    </li>
  </ul>
</div>

<script>
  // highlight active link (based on current URL)
  document.addEventListener('DOMContentLoaded', function(){
    const path = window.location.pathname;
    document.querySelectorAll('#sidebar a.nav-link').forEach(function(a){
      const href = a.getAttribute('href');
      if (!href) return;
      if (path === href || (href !== '${ctx}/admin' && path.startsWith(href))) {
        a.classList.add('active');
      }
    });
  });
</script>
