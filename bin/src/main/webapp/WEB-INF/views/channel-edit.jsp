<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!doctype html>
<html>
<head><meta charset="UTF-8"><title>Edit Channel</title></head>
<body>

<h2>Edit Channel</h2>

<c:if test="${not empty error}">
  <p style="color:red;">${error}</p>
</c:if>

<form action="${pageContext.request.contextPath}/channel/edit" method="post" enctype="multipart/form-data">
  <input type="hidden" name="id" value="${channel.id}"/>

  <div>
    <label>Name</label>
    <input name="name" value="${channel.name}" required/>
  </div>

  <div>
    <label>Description</label>
    <textarea name="description" rows="3">${channel.description}</textarea>
  </div>

  <div>
    <label>Replace Profile Image</label>
    <input type="file" name="profileFile" accept="image/*"/>
  </div>

  <button type="submit">Update</button>
</form>

</body>
</html>
