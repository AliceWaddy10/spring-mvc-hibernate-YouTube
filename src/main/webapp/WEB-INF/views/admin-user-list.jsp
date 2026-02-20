<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>User Management - Admin</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
  <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">

  <link rel="stylesheet" href="https://cdn.datatables.net/1.13.8/css/dataTables.bootstrap5.min.css"/>

  <style>
    :root{ --sidebar-width:240px; --yt-bg:#f9f9f9; --yt-border:#e5e5e5; --yt-red:#ff0000; }
    body{ font-family:'Roboto',Arial,sans-serif; background:var(--yt-bg); }
    .main-content{ margin-left:var(--sidebar-width); margin-top:56px; padding:24px; min-height:calc(100vh - 56px); }
    .card-soft{ background:#fff; border:1px solid var(--yt-border); border-radius:14px; box-shadow:0 2px 10px rgba(0,0,0,.04); }
    .table-avatar{ width:40px;height:40px;border-radius:50%; background:var(--yt-red); color:#fff; display:inline-flex; align-items:center; justify-content:center; font-weight:700; text-transform:uppercase; }
    @media(max-width:768px){ .main-content{ margin-left:0; } }
  </style>
</head>
<body>

<jsp:include page="include/admin-header.jsp"/>
<jsp:include page="include/admin-sidebar.jsp"/>

<div class="main-content">
  <div class="d-flex justify-content-between align-items-center mb-3">
    <div>
      <h3 class="mb-1" style="font-weight:800;">Users</h3>
      <div class="text-muted">Manage accounts & restrictions</div>
    </div>
    <span class="text-muted">
      Total users: <strong>${empty users ? 0 : fn:length(users)}</strong>
    </span>
  </div>

  <c:if test="${not empty msg}">
    <div class="alert alert-info card-soft">${msg}</div>
  </c:if>

  <c:if test="${empty users}">
    <div class="alert alert-warning card-soft">No users found.</div>
  </c:if>

  <c:if test="${not empty users}">
    <div class="card card-soft">
      <div class="card-body">
        <div class="table-responsive">
          <table id="userTable" class="table table-hover align-middle user-table">
            <thead class="table-light">
            <tr>
              <th>No.</th>
              <th>Profile</th>
              <th>First Name</th>
              <th>Last Name</th>
              <th>Email</th>
              <th>Role</th>
              <th>Created At</th>
              <th>Status</th>
              <th style="width:120px;">Actions</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach varStatus="st" var="u" items="${users}">
              <tr data-role-id="${u.role.id}">
                <td>${st.count}</td>
                <td>
                  <c:choose>
                    <c:when test="${not empty u.profilePath}">
                      <img src="${pageContext.request.contextPath}/media/${u.profilePath}"
                           alt="profile"
                           class="rounded-circle"
                           style="width:40px;height:40px;object-fit:cover;"/>
                    </c:when>
                    <c:otherwise>
                      <div class="table-avatar">
                        <c:choose>
                          <c:when test="${not empty u.firstName and not empty u.lastName}">
                            ${fn:substring(u.firstName,0,1)}${fn:substring(u.lastName,0,1)}
                          </c:when>
                          <c:when test="${not empty u.firstName}">
                            ${fn:substring(u.firstName,0,1)}
                          </c:when>
                          <c:otherwise>U</c:otherwise>
                        </c:choose>
                      </div>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>${u.firstName}</td>
                <td>${u.lastName}</td>
                <td>${u.email}</td>
                <td>${u.role.name}</td>
                <td>
                  <fmt:formatDate value="${u.createAtDate}" pattern="dd - MM - yyyy (hh:mm a)"/>
                </td>
                <td>
                  <c:choose>
                    <c:when test="${u.isDeactivate}">
                      <span class="badge bg-secondary">Deactivated</span>
                    </c:when>
                    <c:when test="${u.isBan}">
                      <span class="badge bg-danger">Banned</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge bg-success">Active</span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <form method="post" action="${pageContext.request.contextPath}/admin/users/toggleBan" class="d-inline">
                    <input type="hidden" name="userId" value="${u.id}"/>
                    <input type="hidden" name="ban" value="${not u.isBan}"/>
                    <button type="button"
                            class="btn btn-sm ${u.isBan ? 'btn-success' : 'btn-danger'} ban-btn"
                            data-user-name="${u.firstName} ${u.lastName}">
                      <c:choose>
                        <c:when test="${u.isBan}">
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

<!-- Confirm Modal -->
<div class="modal fade" id="banConfirmModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content" style="border-radius:14px;">
      <div class="modal-header">
        <h5 class="modal-title" style="font-weight:900;">Confirm Action</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <div class="modal-body">
        <p id="banConfirmMessage" class="mb-0">Are you sure?</p>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancel</button>
        <button type="button" class="btn btn-primary btn-sm" id="banConfirmBtn">Yes, continue</button>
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

  let formToSubmit = null;
  let banModal = null;

  function hideBanForRole1(){
    document.querySelectorAll('#userTable tbody tr').forEach(function(row){
      const roleId = row.getAttribute('data-role-id');
      if (roleId === '1') {
        const btn = row.querySelector('.ban-btn');
        if (btn) btn.classList.add('d-none');
      }
    });
  }

  document.addEventListener('DOMContentLoaded', function(){
    const dt = $('#userTable').DataTable({
      pageLength: 10,
      lengthMenu: [5, 10, 25, 50, 100],
      order: [[0, 'asc']],
      drawCallback: function(){ hideBanForRole1(); }
    });
    window.__dtInstance = dt;

    hideBanForRole1();

    const modalEl = document.getElementById('banConfirmModal');
    banModal = new bootstrap.Modal(modalEl);

    document.querySelectorAll('.ban-btn').forEach(function(btn){
      btn.addEventListener('click', function(){
        formToSubmit = this.closest('form');
        const banVal = formToSubmit.querySelector('input[name="ban"]').value === 'true';
        const userName = this.getAttribute('data-user-name') || 'this user';
        document.getElementById('banConfirmMessage').textContent =
          banVal ? ('Are you sure you want to BAN ' + userName + '?')
                 : ('Are you sure you want to UNBAN ' + userName + '?');
        banModal.show();
      });
    });

    document.getElementById('banConfirmBtn').addEventListener('click', function(){
      if (formToSubmit) formToSubmit.submit();
    });
  });
</script>
</body>
</html>
