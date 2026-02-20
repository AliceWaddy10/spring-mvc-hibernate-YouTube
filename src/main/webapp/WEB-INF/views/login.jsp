<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Sign in - YouTube</title>

<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">

<!-- ✅ external CSS -->
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/login.css">
</head>

<body>
<div class="login-container">

  <div class="logo-section">
    <a class="youtube-logo" href="${pageContext.request.contextPath}/">
      <span class="youtube-icon">▶</span>
      YouTube
    </a>
  </div>

  <div class="login-header">
    <h1>Sign in</h1>
    <p>to continue to YouTube</p>
  </div>

  <!-- ✅ Spring MVC uses "error" -->
  <c:if test="${not empty error}">
    <div class="error-message">
      <c:out value="${error}"/>
    </div>
  </c:if>

  <!-- ✅ controller expects usernameOrEmail + password -->
  <form action="${pageContext.request.contextPath}/login" method="post" id="loginForm">
    <div class="form-group">
      <label for="usernameOrEmail">Username or Email</label>
      <input
        type="text"
        id="usernameOrEmail"
        name="usernameOrEmail"
        value="<c:out value='${param.usernameOrEmail}'/>"
        placeholder="Enter your username or email"
        autocomplete="username"
        required>
    </div>

    <div class="form-group">
      <label for="password">Password</label>
      <input
        type="password"
        id="password"
        name="password"
        placeholder="Enter your password"
        autocomplete="current-password"
        required>
    </div>

    <div class="form-actions">
      <a href="${pageContext.request.contextPath}/register" class="btn-create">Create account</a>
      <button type="submit" class="btn-login">Sign in</button>
    </div>
  </form>

  <!-- Continue as guest -->
  <div class="guest-link">
    <span>Or </span>
    <a href="${pageContext.request.contextPath}/home">continue as guest</a>
  </div>

  <!-- <div class="footer-note">
    <span>By continuing, you agree to YouTube’s </span>
    <a href="#">Terms</a>
    <span> and acknowledge you’ve read our </span>
    <a href="#">Privacy Policy</a>.
  </div> -->

</div>

<!-- ✅ external JS -->
<script src="${pageContext.request.contextPath}/resources/js/login.js"></script>
</body>
</html>
