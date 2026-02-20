<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Admin - Video List</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
  <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.datatables.net/1.13.8/css/dataTables.bootstrap5.min.css"/>

  <style>
    :root{ --sidebar-width:230px; --bg:#f9f9f9; }
    body{ font-family:'Roboto',Arial,sans-serif; background:var(--bg); }
    .main-content{ margin-left:var(--sidebar-width);margin-top:56px;padding:24px;min-height:calc(100vh - 56px); }
    @media(max-width:768px){ .main-content{margin-left:0;} }
    div.dataTables_filter{ display:none; }
    .thumb{ width:96px;height:54px;border-radius:8px;object-fit:cover;border:1px solid #eee;background:#fafafa; }
    .status-badge{ font-size:12px; }
  </style>
</head>
<body>

<jsp:include page="include/admin-header.jsp"/>
<jsp:include page="include/admin-sidebar.jsp"/>

<div class="main-content">
  <div class="container-fluid">
    <div class="d-flex justify-content-between align-items-center mb-3">
      <h2 class="mb-0">Content All List</h2>
      <span class="text-muted">Total: <strong>${empty videos ? 0 : fn:length(videos)}</strong></span>
    </div>

    <c:if test="${not empty msg}">
      <div class="alert alert-info">${msg}</div>
    </c:if>

    <c:if test="${empty videos}">
      <div class="alert alert-warning">No videos found.</div>
    </c:if>

    <c:if test="${not empty videos}">
      <div class="card shadow-sm">
        <div class="card-body">
          <div class="table-responsive">
            <table id="videoTable" class="table table-hover align-middle video-table">
              <thead class="table-light">
              <tr>
                <th>No.</th>
                <th>Thumbnail</th>
                <th>Title</th>
                <th>Channel</th>
                <th>Category</th>
                <th>Created At</th>
                <th>Status</th>
                <th style="width:160px;">Action</th>
              </tr>
              </thead>
              <tbody>
              <c:forEach var="v" items="${videos}" varStatus="st">
                <tr>
                  <td>${st.count}</td>

                  <td>
                    <c:choose>
                      <c:when test="${not empty v.thumbnailPath}">
                        <img class="thumb" src="${pageContext.request.contextPath}/video/thumbnail?id=${v.id}" alt="thumb">
                      </c:when>
                      <c:otherwise>
                        <div class="thumb d-flex align-items-center justify-content-center text-muted">No Thumb</div>
                      </c:otherwise>
                    </c:choose>
                  </td>

                  <td style="max-width:320px;">
                    <div class="fw-semibold"><c:out value="${v.title}"/></div>
                    <small class="text-muted">ID: ${v.id}</small>
                  </td>

                  <td>
                    <c:choose>
                      <c:when test="${not empty v.channel}">
                        <div class="fw-semibold"><c:out value="${v.channel.name}"/></div>
                        <small class="text-muted">
                          <c:if test="${not empty v.channel.user}">
                            <c:out value="${v.channel.user.firstName}"/> <c:out value="${v.channel.user.lastName}"/>
                          </c:if>
                        </small>
                      </c:when>
                      <c:otherwise>-</c:otherwise>
                    </c:choose>
                  </td>

                  <td>
                    <c:choose>
                      <c:when test="${not empty v.category}"><c:out value="${v.category.name}"/></c:when>
                      <c:otherwise>-</c:otherwise>
                    </c:choose>
                  </td>

                  <!-- ✅ If your createdAt is LocalDateTime, use v.createdAtDate (see Fix #2 below) -->
                  <td><fmt:formatDate value="${v.createdAtDate}" pattern="dd - MM - yyyy (hh:mm a)"/></td>

                  <td>
                    <c:choose>
                      <c:when test="${v.isBanned == true}">
                        <span class="badge text-bg-danger status-badge"><i class="bi bi-slash-circle me-1"></i>BANNED</span>
                      </c:when>
                      <c:otherwise>
                        <span class="badge text-bg-success status-badge"><i class="bi bi-check-circle me-1"></i>OK</span>
                      </c:otherwise>
                    </c:choose>
                  </td>

                  <td>
                    <c:choose>
                      <c:when test="${v.isBanned == true}">
                        <button type="button"
                                class="btn btn-outline-success btn-sm js-unban"
                                data-video-id="${v.id}">
                          <i class="bi bi-arrow-counterclockwise me-1"></i>Unban
                        </button>
                      </c:when>
                      <c:otherwise>
                        <button type="button"
                                class="btn btn-outline-danger btn-sm js-ban"
                                data-video-id="${v.id}"
                                data-video-title="<c:out value='${v.title}'/>">
                          <i class="bi bi-slash-circle me-1"></i>Ban
                        </button>
                      </c:otherwise>
                    </c:choose>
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
</div>

<!-- Ban modal -->
<div class="modal fade" id="banModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title">Ban Video</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <div class="modal-body">
        <div class="mb-2">
          <div class="fw-semibold" id="banModalTitle">Video</div>
          <div class="text-muted small">Please enter a reason (sent to the owner).</div>
        </div>

        <input type="hidden" id="banVideoId" />
        <label class="form-label">Reason</label>
        <textarea id="banReason" class="form-control" rows="4" placeholder="Example: Copyright infringement, harassment, violence, ..."></textarea>
        <div class="form-text">The owner can reply to Admin from Messages.</div>
      </div>
      <div class="modal-footer">
        <button class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
        <button class="btn btn-danger" id="banConfirmBtn">Ban Now</button>
      </div>
    </div>
  </div>
</div>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.datatables.net/1.13.8/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.8/js/dataTables.bootstrap5.min.js"></script>

<script>
  document.addEventListener('DOMContentLoaded', function(){

    // DataTables (optional)
    if (window.jQuery && $('#videoTable').length) {
      $('#videoTable').DataTable({
        dom: 'lrtip',
        pageLength: 10,
        lengthMenu: [5, 10, 25, 50, 100],
        order: [[0, 'asc']]
      });
    }

    // ✅ Event delegation (works even after DataTables redraw)
    document.addEventListener('click', function(e){
      const banBtn = e.target.closest('.js-ban');
      const unbanBtn = e.target.closest('.js-unban');

      if (banBtn) {
        const id = banBtn.getAttribute('data-video-id');
        const title = banBtn.getAttribute('data-video-title') || ('Video #' + id);
        openBanModal(id, title);
      }

      if (unbanBtn) {
        const id = unbanBtn.getAttribute('data-video-id');
        unbanVideo(id);
      }
    });

    document.getElementById('banConfirmBtn').addEventListener('click', confirmBan);
  });

  function openBanModal(videoId, title){
    document.getElementById('banVideoId').value = videoId;
    document.getElementById('banReason').value = '';
    document.getElementById('banModalTitle').textContent = title || ('Video #' + videoId);
    new bootstrap.Modal(document.getElementById('banModal')).show();
  }

  function confirmBan(){
    const vid = document.getElementById('banVideoId').value;
    const reason = document.getElementById('banReason').value || '';

    const fd = new URLSearchParams();
    fd.append('videoId', vid);
    fd.append('ban', 'true');
    fd.append('reason', reason);

    fetch('${pageContext.request.contextPath}/admin/videos/ban-video', {
      method: 'POST',
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: fd.toString()
    })
    .then(r => r.json())
    .then(j => {
      if (!j || !j.ok) { alert((j && j.message) ? j.message : 'Failed'); return; }
      location.reload();
    })
    .catch(() => alert('Network error'));
  }

  function unbanVideo(videoId){
    if (!confirm('Unban this video?')) return;

    const fd = new URLSearchParams();
    fd.append('videoId', videoId);
    fd.append('ban', 'false');
    fd.append('reason', '');

    fetch('${pageContext.request.contextPath}/admin/videos/ban-video', {
      method: 'POST',
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: fd.toString()
    })
    .then(r => r.json())
    .then(j => {
      if (!j || !j.ok) { alert((j && j.message) ? j.message : 'Failed'); return; }
      location.reload();
    })
    .catch(() => alert('Network error'));
  }
</script>
</body>
</html>


