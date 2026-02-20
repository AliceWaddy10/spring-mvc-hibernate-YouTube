<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Admin Profile</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
  <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">

  <style>
    :root{ --sidebar-width:240px; --bg:#f9f9f9; --text2:#606060; --red:#ff0000; }
    body{ font-family:'Roboto',Arial,sans-serif; background:var(--bg); }
    .topbar{ background:#fff;height:56px;border-bottom:1px solid #e5e5e5;display:flex;align-items:center;padding:0 16px;position:fixed;top:0;left:0;right:0;z-index:2000;}
    .sidebar{ position:fixed;left:0;top:56px;width:var(--sidebar-width);height:calc(100vh - 56px);background:#fff;overflow-y:auto;padding:12px 0;z-index:1000;border-right:1px solid #e5e5e5;}
    .main-content{ margin-left:var(--sidebar-width);margin-top:56px;padding:24px;min-height:calc(100vh - 56px);}
    @media(max-width:768px){ .sidebar{transform:translateX(-100%);transition:transform .3s;} .sidebar.active{transform:translateX(0);} .main-content{margin-left:0;} }
  </style>
</head>
<body>

<jsp:include page="include/admin-header.jsp"/>
<jsp:include page="include/admin-sidebar.jsp"/>

<c:set var="u" value="${adminUser}" />

<c:choose>
  <c:when test="${not empty u.username and fn:startsWith(u.username,'@')}">
    <c:set var="usernameHandle" value="${fn:substring(u.username,1,fn:length(u.username))}" />
  </c:when>
  <c:otherwise>
    <c:set var="usernameHandle" value="${u.username}" />
  </c:otherwise>
</c:choose>

<div class="main-content">
  <div class="container-fluid">
    <h3 class="mb-1">Admin Profile</h3>
    <p class="text-muted mb-3">Update your account information.</p>
    <hr>

    <c:if test="${not empty msg}">
      <div class="alert alert-info">${msg}</div>
    </c:if>

    <div class="row">
      <div class="col-lg-6 col-md-8">
        <form action="${pageContext.request.contextPath}/admin/profile"
              method="post"
              enctype="multipart/form-data"
              class="mt-3">

          <div class="mb-3">
            <label class="form-label">First Name</label>
            <input type="text" name="firstName" class="form-control" value="${u.firstName}" required>
          </div>

          <div class="mb-3">
            <label class="form-label">Last Name</label>
            <input type="text" name="lastName" class="form-control" value="${u.lastName}" required>
          </div>

          <div class="mb-3">
            <label class="form-label">Username (Channel Handle)</label>
            <div class="input-group">
              <span class="input-group-text">@</span>
              <input type="text"
                     name="username"
                     class="form-control"
                     value="${usernameHandle}"
                     pattern="[a-zA-Z0-9_-]+"
                     title="Only letters, numbers, underscores and hyphens allowed"
                     required>
            </div>
            <div class="form-text">Public handle, used in URL (youtube.com/@yourchannel)</div>
          </div>

          <div class="mb-3">
            <label class="form-label">Email</label>
            <input type="email" name="email" class="form-control" value="${u.email}" required>
          </div>

          <div class="mb-3">
            <label class="form-label">New Password (optional)</label>
            <input type="password" name="password" class="form-control" placeholder="Leave empty to keep current password">
          </div>

          <div class="mb-3">
            <label class="form-label">Confirm New Password</label>
            <input type="password" name="confirmPassword" class="form-control" placeholder="Repeat new password">
          </div>

          <div class="mb-3">
            <label class="form-label">Profile Picture (optional)</label>
            <!-- IMPORTANT: Controller expects profileFile -->
            <input type="file" name="profileFile" class="form-control" accept="image/*">
            <div class="form-text">Upload a new image to replace current profile (max 5MB).</div>

            <c:if test="${not empty u.profilePath}">
              <div class="mt-2 d-flex align-items-center gap-2">
                <img src="${pageContext.request.contextPath}/media/${u.profilePath}"
                     style="width:52px;height:52px;border-radius:999px;object-fit:cover;border:1px solid #eee;">
                <small class="text-muted">Current profile image</small>
              </div>
            </c:if>
          </div>

          <button type="submit" class="btn btn-primary">Save Changes</button>
          <a href="${pageContext.request.contextPath}/admin" class="btn btn-secondary ms-2">Back to Dashboard</a>
        </form>
      </div>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<script>
  function toggleSidebar(){
    const sidebar = document.getElementById('sidebar');
    if (sidebar) sidebar.classList.toggle('active');
  }
</script>
</body>
</html>
