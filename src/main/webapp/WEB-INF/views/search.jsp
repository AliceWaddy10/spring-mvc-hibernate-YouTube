<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Search</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet"/>

  <link rel="stylesheet" href="${ctx}/resources/css/style.css"/>
</head>
<body>

<jsp:include page="/WEB-INF/views/include/header.jsp"/>

<div class="container-fluid px-3 px-md-4 py-3">
  <h4 class="mb-3">
    Results for: <span class="text-muted">"<c:out value="${q}"/>"</span>
  </h4>

  <c:if test="${empty q}">
    <div class="alert alert-secondary">Type something to search.</div>
  </c:if>

  <c:if test="${not empty q and empty videos}">
    <div class="alert alert-warning">No videos found.</div>
  </c:if>

  <c:if test="${not empty videos}">
    <div class="row g-3">
      <c:forEach var="v" items="${videos}">
        <div class="col-6 col-md-4 col-lg-3">
          <a class="text-decoration-none text-dark" href="${ctx}/video/watch?id=${v.id}">
            <div class="thumbnail ratio ratio-16x9 rounded overflow-hidden"
                 data-preview-src="${ctx}/video/stream?id=${v.id}">
              <img src="${ctx}/video/thumbnail?id=${v.id}" alt="thumb"
                   style="width:100%;height:100%;object-fit:cover;"/>
              <video class="thumb-preview" muted playsinline preload="none" aria-hidden="true"></video>
            </div>

            <div class="mt-2">
              <div class="fw-semibold text-truncate"><c:out value="${v.title}"/></div>
              <div class="small text-muted text-truncate">
                <c:out value="${v.channel != null ? v.channel.name : ''}"/>
              </div>
            </div>
          </a>
        </div>
      </c:forEach>
    </div>
  </c:if>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
