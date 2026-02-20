<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Account Settings</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
</head>
<body class="bg-light">

<div class="container py-4" style="max-width:720px;">
  <h3 class="mb-3">Account settings</h3>

  <div class="card">
    <div class="card-body">
      <div class="mb-2"><strong>Username:</strong> <c:out value="${user.username}"/></div>
      <div class="mb-2"><strong>Email:</strong> <c:out value="${user.email}"/></div>

      <hr/>

      <div class="alert alert-warning mb-3">
        Deactivating your account will hide your channels and videos, and you will be logged out.
      </div>

      <form method="post" action="${pageContext.request.contextPath}/account/deactivate"
            onsubmit="return confirm('Are you sure you want to deactivate your account?');">
        <input type="hidden" name="deactivate" value="true"/>
        <button class="btn btn-danger">Deactivate account</button>
        <a class="btn btn-secondary ms-2" href="${pageContext.request.contextPath}/home">Cancel</a>
      </form>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
