<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Admin - Reports</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
  <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">

  <style>
    :root{
      --sidebar-width:240px;
      --yt-bg:#f9f9f9;
      --yt-border:#e5e5e5;
      --yt-sub:#606060;
    }

    body{ font-family:'Roboto',Arial,sans-serif; background:var(--yt-bg); color:#0f0f0f; }
    .main-content{ margin-left:var(--sidebar-width); margin-top:56px; padding:24px; min-height:calc(100vh - 56px); }
    .card-soft{ background:#fff; border:1px solid var(--yt-border); border-radius:14px; box-shadow:0 2px 10px rgba(0,0,0,.04); }

    .page-title{ font-weight:800; margin:0; }
    .page-sub{ color:var(--yt-sub); margin:0; }

    .toolbar{
      display:flex; gap:12px; align-items:center; justify-content:space-between;
      margin:14px 0 16px;
    }

    .tool-search{
      flex:1;
      display:flex; align-items:center; gap:10px;
      background:#fff;
      border:1px solid #dcdcdc;
      border-radius:999px;
      height:40px;
      padding:0 14px;
      max-width:640px;
    }
    .tool-search input{
      border:none; outline:none; width:100%;
      font-size:14px;
      background:transparent;
    }

    .badge-pill{
      border-radius:999px;
      padding:6px 10px;
      font-weight:800;
      font-size:12px;
    }

    .mini-btn{
      padding:6px 10px;
      border-radius:10px;
      font-weight:700;
      font-size:12px;
      white-space:nowrap;
    }

    .status-select{
      min-width:140px;
      border-radius:10px;
      font-size:13px;
      padding:6px 10px;
    }

    .truncate{
      max-width:520px;
      white-space:nowrap;
      overflow:hidden;
      text-overflow:ellipsis;
    }

    @media(max-width:768px){
      .main-content{ margin-left:0; }
      .toolbar{ flex-direction:column; align-items:stretch; }
      .tool-search{ max-width:100%; }
    }
  </style>
</head>
<body>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<jsp:include page="include/admin-header.jsp"/>
<jsp:include page="include/admin-sidebar.jsp"/>

<c:set var="videoCount" value="0"/>
<c:set var="channelCount" value="0"/>
<c:set var="userCount" value="0"/>

<c:forEach var="x" items="${reports}">
  <c:choose>
    <c:when test="${x.targetType == 'VIDEO'}">
      <c:set var="videoCount" value="${videoCount + 1}"/>
    </c:when>
    <c:when test="${x.targetType == 'CHANNEL'}">
      <c:set var="channelCount" value="${channelCount + 1}"/>
    </c:when>
    <c:when test="${x.targetType == 'USER'}">
      <c:set var="userCount" value="${userCount + 1}"/>
    </c:when>
  </c:choose>
</c:forEach>

<c:set var="totalCount" value="${videoCount + channelCount + userCount}"/>

<div class="main-content">
  <div class="d-flex justify-content-between align-items-start gap-3">
    <div>
      <h3 class="page-title">Reports</h3>
      <p class="page-sub">Review reported videos/channels/users</p>
    </div>
  </div>

  <c:if test="${not empty msg}">
    <div class="alert alert-info card-soft p-3 mt-3 mb-0">${msg}</div>
  </c:if>

  <!-- Most Reported Videos -->
  <div class="card card-soft mt-3">
    <div class="card-body">
      <div class="d-flex justify-content-between align-items-center mb-2">
        <div class="fw-bold">Most Reported Videos</div>
        <div class="text-muted" style="font-size:13px;">Top 10 (by report count)</div>
      </div>

      <c:if test="${empty topVideoReports}">
        <div class="text-muted">No video reports yet.</div>
      </c:if>

      <c:forEach var="v" items="${topVideoReports}" varStatus="st">
        <c:set var="pct" value="${topVideoMax == 0 ? 0 : (v.count * 100 / topVideoMax)}" />

        <div class="mb-2">
          <div class="d-flex justify-content-between align-items-center">
            <div class="truncate" style="max-width:75%;">
              <span class="badge bg-dark me-2">#${st.count}</span>
              <a href="${ctx}/video/watch?id=${v.videoId}" style="text-decoration:none; font-weight:700;">
                ${fn:escapeXml(v.title)}
              </a>
            </div>
            <div class="fw-bold">${v.count}</div>
          </div>
          <div class="progress" style="height:10px;">
            <div class="progress-bar" role="progressbar" style="width:${pct}%;"></div>
          </div>
        </div>
      </c:forEach>
    </div>
  </div>

  <!-- Summary Chart -->
  <div class="card card-soft mt-3">
    <div class="card-body">
      <div class="d-flex justify-content-between align-items-center mb-2">
        <div class="fw-bold">Report Type Summary</div>
        <div class="text-muted" style="font-size:13px;">VIDEO reports are shown first</div>
      </div>

      <div class="mb-2">
        <div class="d-flex justify-content-between">
          <div class="fw-semibold">VIDEO</div>
          <div>${videoCount}</div>
        </div>
        <div class="progress" style="height:10px;">
          <div class="progress-bar" role="progressbar"
               style="width:${totalCount == 0 ? 0 : (videoCount * 100 / totalCount)}%;"></div>
        </div>
      </div>

      <div class="mb-2">
        <div class="d-flex justify-content-between">
          <div class="fw-semibold">CHANNEL</div>
          <div>${channelCount}</div>
        </div>
        <div class="progress" style="height:10px;">
          <div class="progress-bar" role="progressbar"
               style="width:${totalCount == 0 ? 0 : (channelCount * 100 / totalCount)}%;"></div>
        </div>
      </div>

      <div>
        <div class="d-flex justify-content-between">
          <div class="fw-semibold">USER</div>
          <div>${userCount}</div>
        </div>
        <div class="progress" style="height:10px;">
          <div class="progress-bar" role="progressbar"
               style="width:${totalCount == 0 ? 0 : (userCount * 100 / totalCount)}%;"></div>
        </div>
      </div>
    </div>
  </div>

  <!-- Toolbar -->
  <div class="toolbar">
    <div class="tool-search">
      <i class="bi bi-search text-muted"></i>
      <input type="text" id="reportSearch" placeholder="Search reports (reason, target, reporter...)">
    </div>

    <div class="d-flex gap-2 align-items-center flex-wrap">
      <button class="btn btn-outline-secondary mini-btn" type="button" id="btnVideoOnly">
        <i class="bi bi-camera-video"></i> Video only
      </button>

      <button class="btn btn-outline-secondary mini-btn" type="button" id="btnOnlyUnread">
        <i class="bi bi-filter"></i> Unread only
      </button>

      <button class="btn btn-outline-secondary mini-btn" type="button" id="btnShowAll">
        <i class="bi bi-arrow-counterclockwise"></i> Show all
      </button>
    </div>
  </div>

  <div class="card card-soft">
    <div class="card-body">

      <c:choose>
        <c:when test="${empty reports}">
          <div class="text-muted">No reports found.</div>
        </c:when>

        <c:otherwise>

          <div class="table-responsive">
            <table class="table table-hover align-middle mb-0" id="reportTable">
              <thead class="table-light">
              <tr>
                <th style="width:70px;">#</th>
                <th>Reason</th>
                <th>Target</th>
                <th>Reporter</th>
                <th style="width:140px;">Status</th>
                <th style="width:120px;">Read</th>
                <th style="width:190px;">Created</th>
                <th style="width:360px; text-align:right;">Actions</th>
              </tr>
              </thead>

              <tbody>

              <c:set var="rowNo" value="0"/>

              <!-- VIDEO reports first -->
              <c:forEach var="r" items="${reports}">
                <c:if test="${r.targetType == 'VIDEO'}">
                  <c:set var="rowNo" value="${rowNo + 1}"/>
                  <c:set var="targetUrl" value="${ctx}/video/watch?id=${r.targetId}" />

                  <tr id="reportRow-${r.id}"
                      data-report-id="${r.id}"
                      data-read="${r.read}"
                      data-video-banned="${r.videoBanned}"
                      data-target-type="${r.targetType}">
                    <td class="text-muted">${rowNo}</td>

                    <td>
                      <div class="d-flex align-items-center gap-2">
                        <c:if test="${not r.read}">
                          <span class="badge bg-danger">NEW</span>
                        </c:if>
                        <div>
                          <div style="font-weight:800;">${fn:escapeXml(r.reason)}</div>
                          <c:if test="${not empty r.details}">
                            <div class="text-muted truncate" title="${fn:escapeXml(r.details)}">
                              ${fn:escapeXml(r.details)}
                            </div>
                          </c:if>
                        </div>
                      </div>
                    </td>

                    <td>
                      <div style="font-weight:800;">${fn:escapeXml(r.targetType)}</div>
                      <div class="text-muted truncate" title="${fn:escapeXml(r.targetTitle)}">
                        ${fn:escapeXml(r.targetTitle)}
                      </div>
                    </td>

                    <td><span style="font-weight:700;">${fn:escapeXml(r.reporterName)}</span></td>

                    <td>
                      <c:choose>
                        <c:when test="${r.status == 'OPEN'}">
                          <span class="badge bg-warning text-dark badge-pill">OPEN</span>
                        </c:when>
                        <c:when test="${r.status == 'REVIEWED'}">
                          <span class="badge bg-primary badge-pill">REVIEWED</span>
                        </c:when>
                        <c:when test="${r.status == 'RESOLVED'}">
                          <span class="badge bg-success badge-pill">RESOLVED</span>
                        </c:when>
                        <c:otherwise>
                          <span class="badge bg-secondary badge-pill">${fn:escapeXml(r.status)}</span>
                        </c:otherwise>
                      </c:choose>
                    </td>

                    <td>
                      <c:choose>
                        <c:when test="${r.read}">
                          <span class="badge bg-secondary badge-pill read-pill">READ</span>
                        </c:when>
                        <c:otherwise>
                          <span class="badge bg-danger badge-pill read-pill">UNREAD</span>
                        </c:otherwise>
                      </c:choose>
                    </td>

                    <td class="created-at" data-raw="${r.createdAt}">${r.createdAt}</td>

                    <td style="text-align:right;">
                      <div class="d-flex justify-content-end gap-2 flex-wrap">

                        <a class="btn btn-outline-primary mini-btn" href="${targetUrl}">
                          <i class="bi bi-box-arrow-up-right"></i> View
                        </a>

                        <button type="button"
                                class="btn btn-outline-secondary mini-btn btn-mark-read"
                                data-id="${r.id}">
                          <i class="bi bi-check2-circle"></i> Mark read
                        </button>

                        <button type="button"
                                class="mini-btn btn-toggle-ban"
                                data-video-id="${r.targetId}"
                                data-video-title="${fn:escapeXml(r.targetTitle)}"
                                data-banned="${r.videoBanned}">
                        </button>

                        <select class="form-select status-select" data-id="${r.id}">
                          <option value="OPEN" ${r.status == 'OPEN' ? 'selected' : ''}>OPEN</option>
                          <option value="REVIEWED" ${r.status == 'REVIEWED' ? 'selected' : ''}>REVIEWED</option>
                          <option value="RESOLVED" ${r.status == 'RESOLVED' ? 'selected' : ''}>RESOLVED</option>
                        </select>

                        <button type="button"
                                class="btn btn-success mini-btn btn-save-status"
                                data-id="${r.id}">
                          <i class="bi bi-save"></i> Save
                        </button>

                        <!-- ✅ DELETE REPORT -->
                        <button type="button"
                                class="btn btn-outline-danger mini-btn btn-delete-report"
                                data-id="${r.id}">
                          <i class="bi bi-trash"></i> Delete
                        </button>

                      </div>
                    </td>
                  </tr>
                </c:if>
              </c:forEach>

              <!-- non-video reports -->
              <c:forEach var="r" items="${reports}">
                <c:if test="${r.targetType != 'VIDEO'}">
                  <c:set var="rowNo" value="${rowNo + 1}"/>

                  <c:set var="targetUrl" value="${ctx}/admin/reports" />
                  <c:if test="${r.targetType == 'CHANNEL'}">
                    <c:set var="targetUrl" value="${ctx}/channel?id=${r.targetId}" />
                  </c:if>
                  <c:if test="${r.targetType == 'USER'}">
                    <c:set var="targetUrl" value="${ctx}/admin/users" />
                  </c:if>

                  <!-- ✅ IMPORTANT: add stable row id here too -->
                  <tr id="reportRow-${r.id}"
                      data-report-id="${r.id}"
                      data-read="${r.read}"
                      data-target-type="${r.targetType}">
                    <td class="text-muted">${rowNo}</td>

                    <td>
                      <div class="d-flex align-items-center gap-2">
                        <c:if test="${not r.read}">
                          <span class="badge bg-danger">NEW</span>
                        </c:if>
                        <div>
                          <div style="font-weight:800;">${fn:escapeXml(r.reason)}</div>
                          <c:if test="${not empty r.details}">
                            <div class="text-muted truncate" title="${fn:escapeXml(r.details)}">
                              ${fn:escapeXml(r.details)}
                            </div>
                          </c:if>
                        </div>
                      </div>
                    </td>

                    <td>
                      <div style="font-weight:800;">${fn:escapeXml(r.targetType)}</div>
                      <div class="text-muted truncate" title="${fn:escapeXml(r.targetTitle)}">
                        ${fn:escapeXml(r.targetTitle)}
                      </div>
                    </td>

                    <td><span style="font-weight:700;">${fn:escapeXml(r.reporterName)}</span></td>

                    <td>
                      <c:choose>
                        <c:when test="${r.status == 'OPEN'}">
                          <span class="badge bg-warning text-dark badge-pill">OPEN</span>
                        </c:when>
                        <c:when test="${r.status == 'REVIEWED'}">
                          <span class="badge bg-primary badge-pill">REVIEWED</span>
                        </c:when>
                        <c:when test="${r.status == 'RESOLVED'}">
                          <span class="badge bg-success badge-pill">RESOLVED</span>
                        </c:when>
                        <c:otherwise>
                          <span class="badge bg-secondary badge-pill">${fn:escapeXml(r.status)}</span>
                        </c:otherwise>
                      </c:choose>
                    </td>

                    <td>
                      <c:choose>
                        <c:when test="${r.read}">
                          <span class="badge bg-secondary badge-pill read-pill">READ</span>
                        </c:when>
                        <c:otherwise>
                          <span class="badge bg-danger badge-pill read-pill">UNREAD</span>
                        </c:otherwise>
                      </c:choose>
                    </td>

                    <td class="created-at" data-raw="${r.createdAt}">${r.createdAt}</td>

                    <td style="text-align:right;">
                      <div class="d-flex justify-content-end gap-2 flex-wrap">

                        <a class="btn btn-outline-primary mini-btn" href="${targetUrl}">
                          <i class="bi bi-box-arrow-up-right"></i> View
                        </a>

                        <button type="button"
                                class="btn btn-outline-secondary mini-btn btn-mark-read"
                                data-id="${r.id}">
                          <i class="bi bi-check2-circle"></i> Mark read
                        </button>

                        <select class="form-select status-select" data-id="${r.id}">
                          <option value="OPEN" ${r.status == 'OPEN' ? 'selected' : ''}>OPEN</option>
                          <option value="REVIEWED" ${r.status == 'REVIEWED' ? 'selected' : ''}>REVIEWED</option>
                          <option value="RESOLVED" ${r.status == 'RESOLVED' ? 'selected' : ''}>RESOLVED</option>
                        </select>

                        <button type="button"
                                class="btn btn-success mini-btn btn-save-status"
                                data-id="${r.id}">
                          <i class="bi bi-save"></i> Save
                        </button>

                        <!-- ✅ DELETE REPORT -->
                        <button type="button"
                                class="btn btn-outline-danger mini-btn btn-delete-report"
                                data-id="${r.id}">
                          <i class="bi bi-trash"></i> Delete
                        </button>

                      </div>
                    </td>
                  </tr>
                </c:if>
              </c:forEach>

              </tbody>
            </table>
          </div>

        </c:otherwise>
      </c:choose>

    </div>
  </div>
</div>

<!-- Ban Reason Modal -->
<div class="modal fade" id="banReasonModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title" id="banModalTitle">Ban Video</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <div class="modal-body">
        <div class="mb-2 text-muted" style="font-size:13px;">
          Video: <strong id="banVideoTitle"></strong>
        </div>

        <label class="form-label">Reason (will be sent to channel owner)</label>
        <textarea class="form-control" id="banReasonInput" rows="4"
                  placeholder="Write reason..."></textarea>

        <div class="mt-2 text-muted" style="font-size:12px;">
          ✅ This reason will be sent as a message to the channel owner automatically.
        </div>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-outline-secondary btn-sm" data-bs-dismiss="modal">Cancel</button>
        <button type="button" class="btn btn-danger btn-sm" id="banConfirmBtn">
          <i class="bi bi-slash-circle"></i> Confirm
        </button>
      </div>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<script>
  const ctx = '${ctx}';

  function formatDateTime(raw){
    if (!raw) return '';
    let s = raw.toString().trim();
    if (s.endsWith(".0")) s = s.substring(0, s.length - 2);
    s = s.replace(' ', 'T');
    const d = new Date(s);
    if (isNaN(d.getTime())) return raw;

    const dd = String(d.getDate()).padStart(2,'0');
    const mm = String(d.getMonth()+1).padStart(2,'0');
    const yyyy = d.getFullYear();

    let h = d.getHours();
    const mins = String(d.getMinutes()).padStart(2,'0');
    const ampm = h >= 12 ? 'PM' : 'AM';
    h = h % 12; if (h === 0) h = 12;
    const hh = String(h).padStart(2,'0');

    return dd + ' - ' + mm + ' - ' + yyyy + ' (' + hh + ':' + mins + ' ' + ampm + ')';
  }

  function renderBanButton(btn, banned){
    const isBanned = (String(banned) === 'true');
    btn.setAttribute('data-banned', String(isBanned));

    btn.classList.remove('btn', 'btn-danger', 'btn-success');
    btn.classList.add('btn');

    if (isBanned) {
      btn.classList.add('btn-success');
      btn.innerHTML = '<i class="bi bi-check-circle"></i> Unban';
    } else {
      btn.classList.add('btn-danger');
      btn.innerHTML = '<i class="bi bi-slash-circle"></i> Ban video';
    }
  }

  document.addEventListener('DOMContentLoaded', function(){

    document.querySelectorAll('.created-at').forEach(function(td){
      td.textContent = formatDateTime(td.getAttribute('data-raw'));
    });

    // render ban buttons
    document.querySelectorAll('.btn-toggle-ban').forEach(function(btn){
      renderBanButton(btn, btn.getAttribute('data-banned'));
    });

    const table = document.getElementById('reportTable');

    // ✅ IMPORTANT: use let so we can refresh after removing row
    let rows = table ? Array.from(table.querySelectorAll('tbody tr')) : [];

    const search = document.getElementById('reportSearch');
    function applyFilter(q){
      q = (q || '').toLowerCase().trim();
      rows.forEach(function(tr){
        tr.style.display = (q === '' || tr.innerText.toLowerCase().includes(q)) ? '' : 'none';
      });
    }
    if (search) search.addEventListener('keyup', () => applyFilter(search.value));

    const btnVideoOnly = document.getElementById('btnVideoOnly');
    if (btnVideoOnly) {
      btnVideoOnly.addEventListener('click', function(){
        rows.forEach(function(tr){
          const type = tr.getAttribute('data-target-type');
          tr.style.display = (type === 'VIDEO') ? '' : 'none';
        });
      });
    }

    const btnOnlyUnread = document.getElementById('btnOnlyUnread');
    const btnShowAll = document.getElementById('btnShowAll');

    if (btnOnlyUnread) {
      btnOnlyUnread.addEventListener('click', function(){
        rows.forEach(function(tr){
          const isRead = tr.getAttribute('data-read') === 'true';
          tr.style.display = isRead ? 'none' : '';
        });
      });
    }

    if (btnShowAll) {
      btnShowAll.addEventListener('click', function(){
        rows.forEach(tr => tr.style.display = '');
        if (search) search.value = '';
      });
    }

    // mark read
    document.querySelectorAll('.btn-mark-read').forEach(function(btn){
      btn.addEventListener('click', async function(){
        const id = this.getAttribute('data-id');
        if (!id) return;

        try{
          const form = new URLSearchParams();
          form.append('id', id);

          await fetch(ctx + '/admin/reports/mark-read', {
            method:'POST',
            headers:{ 'Content-Type':'application/x-www-form-urlencoded' },
            body: form.toString()
          });
        } catch(e){}

        const tr = document.querySelector('tr[data-report-id="'+id+'"]');
        if (tr) {
          tr.setAttribute('data-read','true');
          const pill = tr.querySelector('.read-pill');
          if (pill) {
            pill.classList.remove('bg-danger');
            pill.classList.add('bg-secondary');
            pill.textContent = 'READ';
          }
          const newBadge = tr.querySelector('.badge.bg-danger');
          if (newBadge && newBadge.textContent.trim() === 'NEW') newBadge.remove();
        }
      });
    });

    // save status
    document.querySelectorAll('.btn-save-status').forEach(function(btn){
      btn.addEventListener('click', async function(){
        const id = this.getAttribute('data-id');
        const sel = document.querySelector('.status-select[data-id="'+id+'"]');
        const status = sel ? sel.value : null;
        if (!id || !status) return;

        try{
          const form = new URLSearchParams();
          form.append('id', id);
          form.append('status', status);

          const res = await fetch(ctx + '/admin/reports/status', {
            method:'POST',
            headers:{ 'Content-Type':'application/x-www-form-urlencoded' },
            body: form.toString()
          });
          const data = await res.json().catch(()=>({ok:false}));
          if (!res.ok || !data.ok) return;
        } catch(e){}

        btn.textContent = 'Saved';
        setTimeout(()=>{ btn.innerHTML = '<i class="bi bi-save"></i> Save'; }, 900);
      });
    });

    // ✅ DELETE REPORT
    document.querySelectorAll('.btn-delete-report').forEach(function(btn){
      btn.addEventListener('click', async function(){
        const id = this.getAttribute('data-id');
        if (!id) return;

        if (!confirm('Delete this report?')) return;

        try{
          const form = new URLSearchParams();
          form.append('id', id);

          const res = await fetch(ctx + '/admin/reports/delete', {
            method:'POST',
            headers:{ 'Content-Type':'application/x-www-form-urlencoded' },
            body: form.toString()
          });

          const data = await res.json().catch(()=>({ok:false}));
          if (!res.ok || !data.ok) return;

          const tr = document.getElementById('reportRow-' + id) || document.querySelector('tr[data-report-id="'+id+'"]');
          if (tr) tr.remove();

          // refresh rows list for search/filter buttons
          rows = table ? Array.from(table.querySelectorAll('tbody tr')) : [];

        } catch(e){}
      });
    });

    // ban/unban modal
    const modal = new bootstrap.Modal(document.getElementById('banReasonModal'));
    let currentVideoId = null;
    let currentBanValue = true;
    let currentBtn = null;

    const titleEl = document.getElementById('banVideoTitle');
    const reasonEl = document.getElementById('banReasonInput');
    const modalTitleEl = document.getElementById('banModalTitle');
    const confirmBtn = document.getElementById('banConfirmBtn');

    document.querySelectorAll('.btn-toggle-ban').forEach(function(btn){
      btn.addEventListener('click', function(){
        currentBtn = this;
        currentVideoId = this.getAttribute('data-video-id');

        const bannedNow = (this.getAttribute('data-banned') === 'true');
        currentBanValue = bannedNow ? false : true;

        titleEl.textContent = this.getAttribute('data-video-title') || '';
        reasonEl.value = '';

        if (currentBanValue) {
          modalTitleEl.textContent = 'Ban Video';
          confirmBtn.classList.remove('btn-success');
          confirmBtn.classList.add('btn-danger');
          confirmBtn.innerHTML = '<i class="bi bi-slash-circle"></i> Confirm Ban';
        } else {
          modalTitleEl.textContent = 'Unban Video';
          confirmBtn.classList.remove('btn-danger');
          confirmBtn.classList.add('btn-success');
          confirmBtn.innerHTML = '<i class="bi bi-check-circle"></i> Confirm Unban';
        }

        modal.show();
      });
    });

    confirmBtn.addEventListener('click', async function(){
      if (!currentVideoId || !currentBtn) return;

      const reason = (reasonEl.value || '').trim();

      try{
        const form = new URLSearchParams();
        form.append('videoId', currentVideoId);
        form.append('ban', String(currentBanValue));
        form.append('reason', reason);

        const res = await fetch(ctx + '/admin/reports/ban-video', {
          method:'POST',
          headers:{ 'Content-Type':'application/x-www-form-urlencoded' },
          body: form.toString()
        });

        const data = await res.json().catch(()=>({ok:false}));
        if (!res.ok || !data.ok) return;

        modal.hide();

        const newBanned = currentBanValue ? true : false;

        // ✅ If UNBAN success: remove this report row from table
        if (currentBanValue === false) {
          const tr = currentBtn.closest('tr');
          if (tr) tr.remove();

          // refresh rows list for search/filter buttons
          rows = table ? Array.from(table.querySelectorAll('tbody tr')) : [];

          // optional: clear modal state
          currentBtn = null;
          currentVideoId = null;
          currentBanValue = true;
          return;
        }

        // If BAN: keep row and just update button + row data
        renderBanButton(currentBtn, newBanned);
        const tr = currentBtn.closest('tr');
        if (tr) tr.setAttribute('data-video-banned', String(newBanned));

      } catch(e){}
    });

  });
</script>
</body>
</html>
