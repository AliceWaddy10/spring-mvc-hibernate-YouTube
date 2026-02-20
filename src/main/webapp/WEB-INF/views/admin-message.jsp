<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<h3>📬 Admin Messages</h3>

<table class="table">
  <tr>
    <th>From</th>
    <th>Video</th>
    <th>Date</th>
    <th></th>
  </tr>

  <c:forEach var="m" items="${messages}">
    <tr>
      <td>${m.senderName}</td>
      <td>${m.videoTitle}</td>
      <td>${m.createdAtFmt}</td>
      <td>
        <a class="btn btn-sm btn-primary"
           href="${pageContext.request.contextPath}/admin/messages/${m.id}">
           Open
        </a>
      </td>
    </tr>
  </c:forEach>
</table>
