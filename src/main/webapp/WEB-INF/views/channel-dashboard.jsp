<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title><c:out value="${channel.name}"/> - Dashboard</title>

  <!-- Bootstrap + Icons (ONE version only) -->
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet"/>

  <!-- Chart.js -->
  <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

  <style>
    :root {
      --yt-bg: #f9f9f9;
      --yt-white: #ffffff;
      --yt-border: #e5e5e5;
      --yt-text: #0f0f0f;
      --yt-text-secondary: #606060;
      --yt-sidebar-width: 240px;
    }

    * { margin: 0; padding: 0; box-sizing: border-box; }

    body {
      background-color: var(--yt-bg);
      color: var(--yt-text);
      font-family: Arial, sans-serif;
    }

    .main-content {
      margin-left: var(--yt-sidebar-width);
      margin-top: 6px;
      padding: 24px;
      min-height: calc(100vh - 64px);
    }

    .content-title { font-size: 20px; font-weight: 600; margin-bottom: 4px; }
    .content-subtitle { font-size: 14px; color: var(--yt-text-secondary); margin-bottom: 18px; }

    .stat-card {
      background-color: var(--yt-white);
      border-radius: 10px;
      padding: 16px 18px;
      border: 1px solid var(--yt-border);
      height: 100%;
    }
    .stat-label { font-size: 13px; color: var(--yt-text-secondary); margin-bottom: 4px; }
    .stat-value { font-size: 24px; font-weight: 700; margin-bottom: 4px; }
    .stat-extra { font-size: 12px; color: var(--yt-text-secondary); }

    .chart-card {
      background-color: var(--yt-white);
      border-radius: 10px;
      padding: 16px 18px 24px 18px;
      border: 1px solid var(--yt-border);
    }
    .chart-title { font-size: 16px; font-weight: 700; margin-bottom: 8px; }

    @media (max-width: 1024px) {
      :root { --yt-sidebar-width: 72px; }
      .main-content { margin-left: var(--yt-sidebar-width); }
      .sidebar .sidebar-menu-item span,
      .sidebar .sidebar-channel-name,
      .sidebar .sidebar-channel-subtitle { display: none; }
    }

    @media (max-width: 768px) {
      .main-content { margin-left: 0; }
      .sidebar { display: none; }
    }
  </style>
</head>

<body>

  <!-- Top Navbar -->
  <jsp:include page="include/studio-header.jsp" />

  <!-- Sidebar -->
  <jsp:include page="include/studio-sidebar.jsp" />

  <!-- ===== BANNED MODAL (exists always) ===== -->
  <div class="modal fade" id="channelBannedModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
      <div class="modal-content">
        <div class="modal-header bg-danger text-white">
          <h5 class="modal-title">
            <i class="bi bi-exclamation-triangle-fill me-2"></i>
            Channel Banned
          </h5>
        </div>
        <div class="modal-body">
          <p>Your channel <strong><c:out value="${channel.name}"/></strong> has been banned by an administrator.</p>
          <p class="mb-0">You cannot access the dashboard or upload content until the ban is removed.</p>
        </div>
        <div class="modal-footer">
          <a href="${pageContext.request.contextPath}/channel/my" class="btn btn-secondary">
            Back to Channel List
          </a>
          <button type="button" class="btn btn-danger" data-bs-dismiss="modal">OK</button>
        </div>
      </div>
    </div>
  </div>

  <!-- =========================
       Main Content
       ========================= -->
  <div class="main-content">

    <!-- If banned: show visible alert (no blank page) -->
    <c:if test="${channelBanned}">
      <div class="alert alert-danger d-flex align-items-center" role="alert">
        <i class="bi bi-exclamation-triangle-fill me-2"></i>
        <div>
          Your channel <strong><c:out value="${channel.name}"/></strong> is banned.
          You cannot use the dashboard until the ban is removed.
        </div>
      </div>
    </c:if>

    <!-- Only show dashboard details if NOT banned -->
    <c:if test="${not channelBanned}">
      <div class="mb-3">
        <h1 class="content-title">Dashboard</h1>
        <div class="content-subtitle">
          Overview for <strong><c:out value="${channel.name}"/></strong>
        </div>
      </div>

      <!-- Stat Cards -->
      <div class="row g-3 mb-4">
        <div class="col-md-3 col-sm-6">
          <div class="stat-card">
            <div class="stat-label">Subscribers</div>
            <div class="stat-value"><c:out value="${subscriberCount != null ? subscriberCount : 0}" /></div>
            <div class="stat-extra">Total subscribers</div>
          </div>
        </div>

        <div class="col-md-3 col-sm-6">
          <div class="stat-card">
            <div class="stat-label">Videos</div>
            <div class="stat-value"><c:out value="${videoCount != null ? videoCount : 0}" /></div>
            <div class="stat-extra">
              <c:out value="${publicVideos != null ? publicVideos : 0}" /> public ·
              <c:out value="${privateVideos != null ? privateVideos : 0}" /> private
            </div>
          </div>
        </div>

        <div class="col-md-3 col-sm-6">
          <div class="stat-card">
            <div class="stat-label">Channel status</div>

            <!-- IMPORTANT: use model flags -->
            <div class="stat-value"
                 id="channelStatusValue"
                 data-banned="${channelBanned}"
                 data-deactivated="${channelDeactivated}">
            </div>

            <div class="stat-extra" id="channelStatusExtra"></div>
          </div>
        </div>

        <div class="col-md-3 col-sm-6">
          <div class="stat-card">
            <div class="stat-label">Views</div>
            <div class="stat-value"><c:out value="${totalViews != null ? totalViews : 0}" /></div>
            <div class="stat-extra">Total views on all videos</div>
          </div>
        </div>
      </div>

      <div class="row g-3">
        <div class="col-lg-8">
          <div class="chart-card">
            <div class="chart-title">Subscribers vs Videos vs Views</div>
            <div style="font-size: 12px; color: var(--yt-text-secondary); margin-bottom: 8px;">
              Simple comparison of your main metrics.
            </div>
            <canvas id="summaryChart" height="120"></canvas>
          </div>
        </div>

        <div class="col-lg-4">
          <div class="chart-card">
            <div class="chart-title">Quick tips</div>
            <ul style="font-size: 13px; color: var(--yt-text-secondary); padding-left: 18px;">
              <li>Upload consistently to grow subscribers.</li>
              <li>Use engaging thumbnails and titles.</li>
              <li>Promote your videos on social media.</li>
              <li>Manage your videos in
                <a href="${pageContext.request.contextPath}/channel?id=${ch.id}">My Channels</a>.
              </li>
            </ul>
          </div>
        </div>
      </div>
    </c:if>

  </div>

  <!-- ✅ Bootstrap JS FIRST (so modal works) -->
  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

  <script>
    // ===== CHANNEL STATUS: Active / Deactivated / Banned =====
    (function () {
      const statusEl = document.getElementById('channelStatusValue');
      const extraEl  = document.getElementById('channelStatusExtra');
      if (!statusEl || !extraEl) return;

      const isBanned      = (statusEl.getAttribute('data-banned') === 'true');
      const isDeactivated = (statusEl.getAttribute('data-deactivated') === 'true');

      if (isBanned) {
        statusEl.innerHTML =
          '<span class="text-danger"><i class="bi bi-exclamation-triangle-fill me-1"></i> Banned</span>';
        extraEl.textContent = 'Your channel is banned. Content is not visible to viewers.';
      } else if (isDeactivated) {
        statusEl.innerHTML =
          '<span class="text-warning"><i class="bi bi-pause-circle-fill me-1"></i> Deactivated</span>';
        extraEl.textContent = 'Your channel is deactivated and not visible to other users.';
      } else {
        statusEl.innerHTML =
          '<span class="text-success"><i class="bi bi-check-circle-fill me-1"></i> Active</span>';
        extraEl.textContent = 'Your channel is in good standing.';
      }
    })();

    // ===== CHART (only when dashboard exists) =====
    (function () {
      const canvas = document.getElementById('summaryChart');
      if (!canvas) return;

      const subscriberCount = Number("${subscriberCount != null ? subscriberCount : 0}");
      const videoCount      = Number("${videoCount != null ? videoCount : 0}");
      const totalViews      = Number("${totalViews != null ? totalViews : 0}");

      const ctx = canvas.getContext('2d');
      new Chart(ctx, {
        type: 'bar',
        data: {
          labels: ['Subscribers', 'Videos', 'Views'],
          datasets: [{
            label: 'Count',
            data: [subscriberCount, videoCount, totalViews],
            borderWidth: 1
          }]
        },
        options: {
          responsive: true,
          plugins: { legend: { display: false } },
          scales: { y: { beginAtZero: true, ticks: { precision: 0 } } }
        }
      });
    })();

    // ===== SHOW BANNED MODAL (works because bootstrap is loaded above) =====
    window.addEventListener('load', function () {
      const isChannelBanned = ("${channelBanned}" === "true");
      if (!isChannelBanned) return;

      const modalEl = document.getElementById('channelBannedModal');
      if (!modalEl) return;

      const modal = new bootstrap.Modal(modalEl, { backdrop: 'static', keyboard: false });
      modal.show();
    });
  </script>

</body>
</html>
