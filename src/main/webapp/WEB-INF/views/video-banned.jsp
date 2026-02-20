<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<c:set var="loginUser" value="${sessionScope.loginUser}" />

<!DOCTYPE html>
<html>
<head>
  <title>Video Unavailable</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" />
</head>
<body>

<div class="container mt-5 text-center">
  <h2 class="mb-2">This video is unavailable</h2>
  <p class="text-muted mb-4">This video was removed (banned) after Admin review.</p>

  <c:if test="${not empty loginUser}">
    <a class="btn btn-outline-dark me-2"
       href="${pageContext.request.contextPath}/messages/contact-admin?videoId=${videoId}">
       <i class="bi bi-chat-dots me-1"></i> Contact Admin
    </a>
  </c:if>

  <a href="${pageContext.request.contextPath}/home" class="btn btn-dark">Go Home</a>
</div>

</body>
</html>
