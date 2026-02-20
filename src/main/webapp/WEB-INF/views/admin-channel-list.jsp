<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Admin - Channel List</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
  <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">

  <link rel="stylesheet" href="https://cdn.datatables.net/1.13.8/css/dataTables.bootstrap5.min.css"/>

  <style>
    :root{ --sidebar-width:240px; --yt-bg:#f9f9f9; --yt-border:#e5e5e5; }
    body{ font-family:'Roboto',Arial,sans-serif; background:var(--yt-bg); }
    .main-content{ margin-left:var(--sidebar-width); margin-top:56px; padding:24px; min-height:calc(100vh - 56px); }
    .card-soft{ background:#fff; border:1px solid var(--yt-border); border-radius:14px; box-shadow:0 2px 10px rgba(0,0,0,.04); }
    div.dataTables_filter{ display:none; }
    @media(max-width:768px){ .main-content{ margin-left:0; } }
  </style>
</head>
<body>

<jsp:include page="include/admin-header.jsp"/>
<jsp:include page="include/admin-sidebar.jsp"/>

<div class="main-content">
  <div class="d-flex justify-content-between align-items-center mb-3">
    <div>
      <h3 class="mb-1" style="font-weight:800;">Channels</h3>
      <div class="text-muted">Manage creators & channel status</div>
    </div>
  </div>

  <c:if test="${not empty msg}">
    <div class="alert alert-info card-soft">${msg}</div>
  </c:if>

  <c:if test="${empty channels}">
    <div class="alert alert-warning card-soft">No channels found.</div>
  </c:if>

  <c:if test="${not empty channels}">
    <div class="card card-soft">
      <div class="card-body">
        <div class="table-responsive">
          <table id="channelTable" class="table table-hover align-middle channel-table">
            <thead class="table-light">
            <tr>
              <th>No.</th>
              <th>Owner</th>
              <th>Channel Name</th>
              <th>Description</th>
              <th>Created At</th>
              <th>Status</th>
              <th style="width:140px;">Actions</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="cObj" items="${channels}" varStatus="v">
              <tr>
                <td>${v.count}</td>
                <td>
                  <c:choose>
                    <c:when test="${not empty cObj.user}">
                      ${cObj.user.firstName} ${cObj.user.lastName}
                    </c:when>
                    <c:otherwise>-</c:otherwise>
                  </c:choose>
                </td>
                <td>${cObj.name}</td>
                <td>${cObj.description}</td>
                <td class="created-at" data-raw="${cObj.createdAt}">${cObj.createdAt}</td>
                <td>
                  <c:choose>
                    <c:when test="${cObj.isDeactivate}">
                      <span class="badge bg-secondary">Deactivated</span>
                    </c:when>
                    <c:when test="${cObj.isBan}">
                      <span class="badge bg-danger">Banned</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge bg-success">Active</span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <form method="post" action="${pageContext.request.contextPath}/admin/channels/toggleBan" class="d-inline">
                    <input type="hidden" name="channelId" value="${cObj.id}"/>
                    <input type="hidden" name="ban" value="${not cObj.isBan}"/>

                    <button type="button"
                            class="btn btn-sm btn-ban-toggle ${cObj.isBan ? 'btn-success' : 'btn-danger'}"
                            data-channel-name="${cObj.name}"
                            data-action="${cObj.isBan ? 'unban' : 'ban'}">
                      <c:choose>
                        <c:when test="${cObj.isBan}">
                          <i class="bi bi-unlock"></i> Unban
                        </c:when>
                        <c:otherwise>
                          <i class="bi bi-lock"></i> Ban
                        </c:otherwise>
                      </c:choose>
                    </button>
                  </form>
                </td>
              </tr>
            </c:forEach>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  </c:if>
</div>

<!-- Confirm modal -->
<div class="modal fade" id="banConfirmModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content" style="border-radius:14px;">
      <div class="modal-header">
        <h5 class="modal-title" style="font-weight:900;">Confirm Action</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <div class="modal-body">
        <p id="banConfirmText" class="mb-0">Are you sure?</p>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancel</button>
        <button type="button" class="btn btn-danger btn-sm" id="banConfirmOkBtn">Yes, continue</button>
      </div>
    </div>
  </div>
</div>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.datatables.net/1.13.8/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.8/js/dataTables.bootstrap5.min.js"></script>

<script>
  function toggleSidebar(){
    const sidebar = document.getElementById('sidebar');
    if (sidebar) sidebar.classList.toggle('active');
  }

  function formatDateTime(raw){
    if (!raw) return '';
    let cleaned = raw.toString().trim();
    if (cleaned.endsWith(".0")) cleaned = cleaned.substring(0, cleaned.length - 2);
    cleaned = cleaned.replace(' ', 'T');
    const d = new Date(cleaned);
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

  let formToSubmit = null;
  let banConfirmModal = null;

  document.addEventListener('DOMContentLoaded', function(){
    document.querySelectorAll('.created-at').forEach(function(td){
      const raw = td.getAttribute('data-raw');
      td.textContent = formatDateTime(raw);
    });

    const dt = $('#channelTable').DataTable({
      dom: 'lrtip',
      pageLength: 10,
      lengthMenu: [5, 10, 25, 50, 100],
      order: [[0, 'asc']]
    });
    window.__dtInstance = dt;

    const modalEl = document.getElementById('banConfirmModal');
    banConfirmModal = new bootstrap.Modal(modalEl);

    const confirmText = document.getElementById('banConfirmText');
    const confirmOkBtn = document.getElementById('banConfirmOkBtn');

    document.querySelectorAll('.btn-ban-toggle').forEach(function(btn){
      btn.addEventListener('click', function(e){
        e.preventDefault();
        const name = this.getAttribute('data-channel-name') || 'this channel';
        const action = this.getAttribute('data-action') || 'ban';
        confirmText.textContent = `Are you sure you want to ${action} "${name}"?`;
        formToSubmit = this.closest('form');
        banConfirmModal.show();
      });
    });

    confirmOkBtn.addEventListener('click', function(){
      if (formToSubmit) formToSubmit.submit();
    });
  });
</script>
</body>
</html>
