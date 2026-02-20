<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!doctype html>
<html>
<head><meta charset="UTF-8"><title>My Channels</title></head>
<body>

<h2>My Channels</h2>
<a href="${pageContext.request.contextPath}/channel/new">+ Create Channel</a>
<hr/>

<c:if test="${empty channels}">
  <p>No channels yet.</p>
</c:if>

<c:forEach var="c" items="${channels}">
  <div style="border:1px solid #ddd; padding:10px; margin:10px 0;">
    <b>${c.name}</b><br/>
    <small>${c.description}</small><br/>

    <a href="${pageContext.request.contextPath}/channel/edit?id=${c.id}">Edit</a>

    <form action="${pageContext.request.contextPath}/channel/delete" method="post" style="display:inline;">
      <input type="hidden" name="id" value="${c.id}"/>
      <button type="submit" onclick="return confirm('Delete this channel?')">Delete</button>
    </form>
  </div>
</c:forEach>

</body>
</html>
