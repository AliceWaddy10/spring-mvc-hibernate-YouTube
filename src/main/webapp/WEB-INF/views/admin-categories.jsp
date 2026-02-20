<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>YouTube Studio - Category Management</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
  <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">

  <style>
    :root{ --sidebar-width:240px; --yt-bg:#f9f9f9; --yt-border:#e5e5e5; --yt-sub:#606060; --yt-blue:#065fd4; }
    body{font-family:'Roboto',Arial,sans-serif;background:var(--yt-bg);color:#0f0f0f;}
    .main-content{margin-left:var(--sidebar-width);margin-top:56px;padding:24px;min-height:calc(100vh - 56px);}
    .card-soft{ background:#fff; border:1px solid var(--yt-border); border-radius:14px; box-shadow:0 2px 10px rgba(0,0,0,.04); }
    .btn-yt{ padding:10px 14px; font-size:14px; font-weight:700; border-radius:10px; border:none; cursor:pointer; transition:.2s; }
    .btn-yt-primary{ background:var(--yt-blue); color:#fff; }
    .btn-yt-primary:hover{ filter:brightness(.95); transform:translateY(-1px); }
    .category-name-input{ border-radius:10px; }
    .categories-table thead th{ font-size:12px; color:var(--yt-sub); text-transform:uppercase; }
    .modal-backdrop-custom{display:none;position:fixed;inset:0;background:rgba(0,0,0,.5);z-index:3000;align-items:center;justify-content:center;}
    .modal-backdrop-custom.show{display:flex;}
    .modal-dialog-custom{background:#fff;border-radius:14px;max-width:520px;width:92%;padding:20px;border:1px solid var(--yt-border);box-shadow:0 10px 25px rgba(0,0,0,.18);}
    @media(max-width:768px){ .main-content{margin-left:0;} }
  </style>
</head>
<body>

<jsp:include page="include/admin-header.jsp"/>
<jsp:include page="include/admin-sidebar.jsp"/>

<div class="main-content">
  <div class="d-flex justify-content-between align-items-center mb-3">
    <div>
      <h3 class="mb-1" style="font-weight:800;">Categories</h3>
      <div class="text-muted">Manage video categories</div>
    </div>
  </div>

  <c:if test="${not empty msg}">
    <div class="alert alert-info card-soft">${msg}</div>
  </c:if>

  <div class="card-soft p-4 mb-3">
    <h5 class="mb-3" style="font-weight:800;">Add New Category</h5>
    <form class="d-flex gap-2 align-items-end"
          action="${pageContext.request.contextPath}/admin/categories/create"
          method="post">
      <div style="flex:1;max-width:520px;">
        <label class="form-label" for="categoryName">Category Name</label>
        <input type="text" id="categoryName" name="name" class="form-control"
               placeholder="Enter category name (e.g., Gaming, Music, Education)" required>
      </div>
      <button type="submit" class="btn-yt btn-yt-primary">
        <i class="bi bi-plus-circle"></i> Add
      </button>
    </form>
  </div>

  <div class="card-soft overflow-hidden">
    <div class="d-flex justify-content-between align-items-center px-4 py-3" style="border-bottom:1px solid var(--yt-border);">
      <h5 class="m-0" style="font-weight:800;">All Categories</h5>
      <span class="text-muted">(${not empty categories ? categories.size() : 0})</span>
    </div>

    <c:choose>
      <c:when test="${empty categories}">
        <div class="text-center py-5">
          <i class="bi bi-folder-x" style="font-size:64px;color:#e0e0e0;"></i>
          <h4 class="mt-3" style="font-weight:800;color:var(--yt-sub);">No categories yet</h4>
          <p class="text-muted">Create your first category to organize your videos</p>
        </div>
      </c:when>
      <c:otherwise>
        <div class="table-responsive">
          <table class="table align-middle mb-0 categories-table">
            <thead class="table-light">
            <tr>
              <th style="width:80px;">No</th>
              <th>Category Name</th>
              <th style="width:220px;text-align:right;">Actions</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="c" items="${categories}" varStatus="cat">
              <tr>
                <td class="px-4">${cat.count}</td>
                <td>
                  <form id="editForm${c.id}"
                        action="${pageContext.request.contextPath}/admin/categories/update"
                        method="post" style="margin:0;">
                    <input type="hidden" name="id" value="${c.id}">
                    <div class="d-flex align-items-center gap-2 px-2">
                      <div style="width:38px;height:38px;border-radius:12px;background:#eef3ff;display:flex;align-items:center;justify-content:center;font-weight:800;color:#2b4bd6;">
                        ${c.name.substring(0,1).toUpperCase()}
                      </div>
                      <input type="text" name="name" value="${c.name}" class="form-control category-name-input" required>
                    </div>
                  </form>
                </td>
                <td class="px-4" style="text-align:right;">
                  <button type="button" class="btn btn-outline-success btn-sm"
                          onclick="document.getElementById('editForm${c.id}').submit();">
                    <i class="bi bi-check-lg"></i> Save
                  </button>
                  <%-- <button type="button" class="btn btn-outline-danger btn-sm"
                          onclick="showDeleteModal(${c.id}, '${fn:escapeXml(c.name)}')">
                    <i class="bi bi-trash"></i> Delete
                  </button> --%>
                </td>
              </tr>
            </c:forEach>
            </tbody>
          </table>
        </div>
      </c:otherwise>
    </c:choose>
  </div>
</div>

<div class="modal-backdrop-custom" id="deleteModal">
  <div class="modal-dialog-custom">
    <div class="d-flex justify-content-between align-items-center">
      <h4 class="mb-0" style="font-weight:900;">Delete Category</h4>
      <button type="button" class="btn btn-sm btn-light" onclick="closeDeleteModal()"><i class="bi bi-x-lg"></i></button>
    </div>
    <div class="mt-3 text-muted">
      <p>Are you sure you want to delete the category "<strong id="categoryNameModal"></strong>"?</p>
      <p class="text-danger mb-0"><i class="bi bi-exclamation-triangle"></i> This action cannot be undone.</p>
    </div>
    <div class="d-flex justify-content-end gap-2 mt-3">
      <button type="button" class="btn btn-secondary btn-sm" onclick="closeDeleteModal()">Cancel</button>
      <form id="deleteForm" action="${pageContext.request.contextPath}/admin/categories/delete" method="post" style="margin:0;">
        <input type="hidden" name="id" id="deleteCategoryId">
        <button type="submit" class="btn btn-danger btn-sm">
          <i class="bi bi-trash"></i> Delete
        </button>
      </form>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<script>
  function toggleSidebar(){
    const sidebar = document.getElementById('sidebar');
    if (sidebar) sidebar.classList.toggle('active');
  }

  function showDeleteModal(id, name){
    document.getElementById('deleteCategoryId').value = id;
    document.getElementById('categoryNameModal').textContent = name;
    document.getElementById('deleteModal').classList.add('show');
  }
  function closeDeleteModal(){
    document.getElementById('deleteModal').classList.remove('show');
  }
  document.getElementById('deleteModal').addEventListener('click', function(e){
    if (e.target === this) closeDeleteModal();
  });
</script>
</body>
</html>
