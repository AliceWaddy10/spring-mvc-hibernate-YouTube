<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Edit Profile</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet"/>
</head>

<body class="bg-light">

<div class="container py-4" style="max-width: 720px;">

  <div class="d-flex align-items-center justify-content-between mb-3">
    <h3 class="mb-0">Edit profile</h3>
    <a class="btn btn-outline-secondary btn-sm" href="${ctx}/">
      <i class="bi bi-arrow-left"></i> Back
    </a>
  </div>

  <c:if test="${not empty ok}">
    <div class="alert alert-success">${ok}</div>
  </c:if>
  <c:if test="${not empty err}">
    <div class="alert alert-danger">${err}</div>
  </c:if>

  <div class="card shadow-sm">
    <div class="card-body">

      <!-- Avatar preview -->
      <div class="d-flex align-items-center gap-3 mb-4">
        <div style="width:64px;height:64px;border-radius:999px;overflow:hidden;background:#e9ecef;display:flex;align-items:center;justify-content:center;">
          <c:choose>
            <c:when test="${not empty user.profilePath}">
              <img src="${ctx}/media/${user.profilePath}" style="width:100%;height:100%;object-fit:cover;" />
            </c:when>
            <c:otherwise>
              <i class="bi bi-person-fill" style="font-size:32px;"></i>
            </c:otherwise>
          </c:choose>
        </div>
        <div>
          <div class="fw-semibold">${user.username}</div>
          <div class="text-muted small">${user.email}</div>
        </div>
      </div>

      <form action="${ctx}/profile/edit" method="post" enctype="multipart/form-data">

        <div class="row g-3">
          <div class="col-md-6">
            <label class="form-label">First name</label>
            <input class="form-control" name="firstName" value="${form.firstName}" />
          </div>

          <div class="col-md-6">
            <label class="form-label">Last name</label>
            <input class="form-control" name="lastName" value="${form.lastName}" />
          </div>

          <div class="col-md-6">
            <label class="form-label">Username</label>
            <input class="form-control" name="username" value="${form.username}" />
          </div>

          <div class="col-md-6">
            <label class="form-label">Email</label>
            <input class="form-control" name="email" value="${form.email}" required />
          </div>

          <div class="col-12">
            <label class="form-label">Avatar</label>
            <input class="form-control" type="file" name="avatar" accept="image/*" />
            <div class="form-text">Optional. PNG/JPG recommended.</div>
          </div>
        </div>

        <hr class="my-4"/>

        <h6 class="fw-semibold mb-3">Change password (optional)</h6>

        <div class="row g-3">
          <div class="col-md-4">
            <label class="form-label">Current password</label>
            <input class="form-control" type="password" name="currentPassword" />
          </div>
          <div class="col-md-4">
            <label class="form-label">New password</label>
            <input class="form-control" type="password" name="newPassword" />
          </div>
          <div class="col-md-4">
            <label class="form-label">Confirm</label>
            <input class="form-control" type="password" name="confirmPassword" />
          </div>
        </div>

        <div class="d-flex justify-content-end gap-2 mt-4">
          <button class="btn btn-dark px-4">Save changes</button>
        </div>

      </form>

    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
