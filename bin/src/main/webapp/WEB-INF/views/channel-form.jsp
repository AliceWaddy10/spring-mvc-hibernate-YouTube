<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!doctype html>
<html>
<head><meta charset="UTF-8"><title>Create Channel</title></head>
<body>

<h2>Create Channel</h2>

<c:if test="${not empty error}">
  <p style="color:red;">${error}</p>
</c:if>

<form action="${pageContext.request.contextPath}/channel/new" method="post" enctype="multipart/form-data">
  <div>
    <label>Name</label>
    <input name="name" required/>
  </div>
  <div>
    <label>Description</label>
    <textarea name="description" rows="3"></textarea>
  </div>
  <div>
    <label>Profile Image</label>
    <input type="file" name="profileFile" accept="image/*"/>
  </div>

  <button type="submit">Create</button>
</form>

</body>
</html>
