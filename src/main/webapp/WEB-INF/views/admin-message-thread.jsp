<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<h4>Conversation</h4>

<div class="border p-3 mb-3" style="max-height:300px;overflow:auto">
  <c:forEach var="m" items="${thread}">
    <div class="mb-2">
      <strong>
        <c:choose>
          <c:when test="${m.fromAdmin}">Admin</c:when>
          <c:otherwise>${m.senderName}</c:otherwise>
        </c:choose>
      </strong>
      <div class="text-muted small">s</div>
      <div>${m.body}</div>
    </div>
    <hr/>
  </c:forEach>
</div>

<!-- ✅ ADMIN REPLY BOX -->
<form method="post"
      action="${pageContext.request.contextPath}/admin/messages/reply">

  <input type="hidden" name="toUserId" value="${thread[0].senderId}" />
  <input type="hidden" name="videoId" value="${thread[0].videoId}" />

  <textarea name="body"
            class="form-control mb-2"
            rows="4"
            placeholder="Type admin reply..."
            required></textarea>

  <button class="btn btn-danger">
    Send Reply
  </button>
</form>
