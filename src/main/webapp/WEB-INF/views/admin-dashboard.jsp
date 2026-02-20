<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>YouTube Studio - Admin Dashboard</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
  <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">
  <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>

  <style>
    :root{ --sidebar-width:240px; --yt-bg:#f9f9f9; --yt-border:#e5e5e5; --yt-sub:#606060; }
    body{font-family:'Roboto',Arial,sans-serif;background:var(--yt-bg);color:#0f0f0f;}
    .main-content{margin-left:var(--sidebar-width);margin-top:56px;padding:24px;min-height:calc(100vh - 56px);}
    .page-header h3{ font-weight:700; letter-spacing:.2px; }
    .card-soft{ background:#fff; border:1px solid var(--yt-border); border-radius:14px; }
    .stats-row{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:16px;margin-bottom:18px;}
    .stat-card{ background:#fff; border:1px solid var(--yt-border); border-radius:14px; padding:16px; transition:.2s; box-shadow:0 2px 10px rgba(0,0,0,.04); }
    .stat-card:hover{ box-shadow:0 8px 25px rgba(0,0,0,.08); transform:translateY(-1px); }
    .stat-label{ font-size:13px; color:var(--yt-sub); }
    .stat-value{ font-size:30px; font-weight:700; }
    .chart-container{ background:#fff; border:1px solid var(--yt-border); border-radius:14px; padding:18px; margin-bottom:18px; box-shadow:0 2px 10px rgba(0,0,0,.04); }
    .chart-wrapper{ position:relative; height:300px; }
    .filter-section{ background:#fff; border:1px solid var(--yt-border); border-radius:14px; padding:14px 16px; margin-bottom:18px; display:flex; align-items:center; gap:12px; }
    .filter-section select{ padding:8px 32px 8px 12px; border:1px solid #dcdcdc; border-radius:10px; font-size:14px; background:#fff; cursor:pointer; }
    @media (max-width:768px){
      .main-content{ margin-left:0; }
      .chart-wrapper{ height:260px; }
    }
  </style>
</head>
<body>

<c:set var="userCount"    value="${empty users ? 0 : fn:length(users)}" />
<c:set var="videoCount"   value="${empty videos ? 0 : fn:length(videos)}" />
<c:set var="channelCount" value="${empty channels ? 0 : fn:length(channels)}" />

<jsp:include page="include/admin-header.jsp"/>
<jsp:include page="include/admin-sidebar.jsp"/>

<div class="main-content">
  <div class="page-header mb-3">
    <h3 class="mb-1">Dashboard</h3>
    <p class="text-muted mb-0">Latest platform overview</p>
  </div>

  <c:if test="${not empty msg}">
    <div class="alert alert-info card-soft">${msg}</div>
  </c:if>

  <div class="filter-section">
    <span class="text-muted" style="font-size:14px;">Period:</span>
    <select id="periodFilter" onchange="updateCharts()">
      <option value="7">Last 7 days</option>
      <option value="28" selected>Last 28 days</option>
    </select>
  </div>

  <div class="stats-row">
    <div class="stat-card" style="cursor:pointer;" onclick="location.href='${pageContext.request.contextPath}/admin/users'">
      <div class="d-flex align-items-center justify-content-between mb-2">
        <span class="stat-label">Total Users</span>
        <i class="bi bi-people text-muted"></i>
      </div>
      <div class="stat-value">${userCount}</div>
    </div>

    <div class="stat-card" style="cursor:pointer;" onclick="location.href='${pageContext.request.contextPath}/admin/videos'">
      <div class="d-flex align-items-center justify-content-between mb-2">
        <span class="stat-label">Total Videos</span>
        <i class="bi bi-play-btn text-muted"></i>
      </div>
      <div class="stat-value">${videoCount}</div>
    </div>

    <div class="stat-card" style="cursor:pointer;" onclick="location.href='${pageContext.request.contextPath}/admin/channels'">
      <div class="d-flex align-items-center justify-content-between mb-2">
        <span class="stat-label">Total Channels</span>
        <i class="bi bi-collection-play text-muted"></i>
      </div>
      <div class="stat-value">${channelCount}</div>
    </div>
  </div>

  <div class="chart-container">
    <h5 class="mb-3" style="font-weight:700;">Videos &amp; Channels (per day)</h5>
    <div class="chart-wrapper">
      <canvas id="viewsChart"></canvas>
    </div>
    <small class="text-muted">“Videos” = uploaded per day, “Channels” = created per day.</small>
  </div>

  <div class="chart-container">
    <h5 class="mb-3" style="font-weight:700;">User Growth (per day)</h5>
    <div class="chart-wrapper" style="height:260px;">
      <canvas id="userGrowthChart"></canvas>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<script>
  function toggleSidebar(){
    const sidebar = document.getElementById('sidebar');
    if (sidebar) sidebar.classList.toggle('active');
  }

  const chartLabels28   = [${chartLabels28}];
  const videoCounts28   = [${videoCounts28}];
  const channelCounts28 = [${channelCounts28}];
  const userCounts28    = [${userCounts28}];

  const allLabels   = chartLabels28.slice();
  const allVideos   = videoCounts28.slice();
  const allChannels = channelCounts28.slice();
  const allUsers    = userCounts28.slice();

  const viewsChart = new Chart(document.getElementById('viewsChart'), {
    type: 'line',
    data: {
      labels: allLabels,
      datasets: [{
        label: 'Videos',
        data: allVideos,
        borderColor: '#065fd4',
        backgroundColor: 'rgba(6,95,212,0.10)',
        tension: 0.4,
        fill: true
      },{
        label: 'Channels',
        data: allChannels,
        borderColor: '#ff0000',
        backgroundColor: 'rgba(255,0,0,0.10)',
        tension: 0.4,
        fill: true
      }]
    },
    options: { responsive:true, maintainAspectRatio:false, scales:{ y:{ beginAtZero:true, ticks:{ precision:0 } } } }
  });

  const userGrowthChart = new Chart(document.getElementById('userGrowthChart'), {
    type: 'line',
    data: {
      labels: allLabels,
      datasets: [{
        label: 'New Users',
        data: allUsers,
        borderColor: '#065fd4',
        backgroundColor: 'rgba(6,95,212,0.10)',
        tension: 0.4,
        fill: true
      }]
    },
    options: { responsive:true, maintainAspectRatio:false, scales:{ y:{ beginAtZero:true, ticks:{ precision:0 } } } }
  });

  function applyPeriod(n){
    n = parseInt(n,10);
    if (isNaN(n) || n <= 0) n = allLabels.length;
    if (n > allLabels.length) n = allLabels.length;

    const start = allLabels.length - n;
    const labels = allLabels.slice(start);

    viewsChart.data.labels = labels;
    viewsChart.data.datasets[0].data = allVideos.slice(start);
    viewsChart.data.datasets[1].data = allChannels.slice(start);
    viewsChart.update();

    userGrowthChart.data.labels = labels;
    userGrowthChart.data.datasets[0].data = allUsers.slice(start);
    userGrowthChart.update();
  }

  function updateCharts(){
    const period = document.getElementById('periodFilter').value;
    applyPeriod(period);
  }

  document.addEventListener('DOMContentLoaded', function(){
    applyPeriod(document.getElementById('periodFilter').value);
  });
</script>
</body>
</html>
