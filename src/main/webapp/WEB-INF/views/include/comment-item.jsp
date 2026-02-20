<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>

<c:set var="lvl" value="${param.level}" />
<c:set var="videoIdParam" value="${param.videoId}" />

<div class="mb-3" style="margin-left:${lvl * 28}px;">

  <div class="d-flex align-items-start gap-2">

    <!-- Avatar -->
    <div style="width:36px;height:36px;border-radius:999px;overflow:hidden;background:#e5e5e5;flex:0 0 auto;display:flex;align-items:center;justify-content:center;">
      <c:choose>
        <c:when test="${not empty requestScope.c.channelProfilePath}">
          <img src="${pageContext.request.contextPath}/media/${requestScope.c.channelProfilePath}"
               style="width:100%;height:100%;object-fit:cover;"
               onerror="this.style.display='none';"/>
        </c:when>
        <c:otherwise>
          <span style="font-weight:700;">
            <c:out value="${fn:substring(requestScope.c.channelName,0,1)}"/>
          </span>
        </c:otherwise>
      </c:choose>
    </div>

    <!-- Content -->
    <div style="flex:1;min-width:0;">

      <!-- Header row: name + time + 3-dot menu -->
      <div class="d-flex align-items-start justify-content-between gap-2">
        <div class="small fw-semibold">

          <a href="${pageContext.request.contextPath}/channel?id=${requestScope.c.channelId}"
             class="text-decoration-none text-dark">
            <c:out value="${requestScope.c.channelName}"/>
          </a>

          <span class="text-muted fw-normal ms-2">
            <c:out value="${requestScope.c.timeAgo}"/>
            <c:if test="${not empty requestScope.c.editedAt}">
              <span class="ms-1">• edited <c:out value="${requestScope.c.editedTimeAgo}"/></span>
            </c:if>
          </span>

        </div>

        <!-- ✅ 3-dot menu (only owner of this comment) -->
        <c:if test="${sessionScope.currentChannelId == requestScope.c.channelId}">
          <div class="dropdown" style="flex:0 0 auto;">
            <button class="btn btn-sm btn-light border-0 p-1"
                    type="button"
                    data-bs-toggle="dropdown"
                    aria-expanded="false"
                    title="More">
              <i class="bi bi-three-dots-vertical"></i>
            </button>

            <ul class="dropdown-menu dropdown-menu-end">
              <li>
                <a class="dropdown-item" href="javascript:void(0)"
                   onclick="window.toggleCommentEdit(${requestScope.c.id});">
                  Edit
                </a>
              </li>
              <li>
                <form action="${pageContext.request.contextPath}/comment/delete"
                      method="post"
                      class="m-0">
                  <input type="hidden" name="commentId" value="${requestScope.c.id}" />
                  <input type="hidden" name="videoId" value="${videoIdParam}" />
                  <input type="hidden" name="returnUrl" value="/video/watch?id=${videoIdParam}" />
                  <button type="submit" class="dropdown-item text-danger">Delete</button>
                </form>
              </li>
            </ul>
          </div>
        </c:if>
      </div>

      <!-- Comment text -->
      <div class="mb-1">
        <c:out value="${requestScope.c.comment}"/>
      </div>

      <!-- Actions row -->
      <div class="small text-muted d-flex flex-wrap gap-3 align-items-center">

        <!-- LIKE (count only) -->
        <form action="${pageContext.request.contextPath}/comment/reaction"
              method="post"
              class="d-inline">
          <input type="hidden" name="commentId" value="${requestScope.c.id}" />
          <input type="hidden" name="videoId" value="${videoIdParam}" />
          <input type="hidden" name="returnUrl" value="/video/watch?id=${videoIdParam}" />

          <c:choose>
            <c:when test="${requestScope.c.likedByMe}">
              <button type="submit" name="action" value="unlike"
                      class="btn btn-link btn-sm p-0 text-decoration-none text-primary">
                <i class="bi bi-hand-thumbs-up-fill"></i>
                <c:out value="${requestScope.c.likeCount}" />
              </button>
            </c:when>
            <c:otherwise>
              <button type="submit" name="action" value="like"
                      class="btn btn-link btn-sm p-0 text-decoration-none">
                <i class="bi bi-hand-thumbs-up"></i>
                <c:out value="${requestScope.c.likeCount}" />
              </button>
            </c:otherwise>
          </c:choose>
        </form>

        <!-- DISLIKE (icon only, no count) -->
        <form action="${pageContext.request.contextPath}/comment/reaction"
              method="post"
              class="d-inline">
          <input type="hidden" name="commentId" value="${requestScope.c.id}" />
          <input type="hidden" name="videoId" value="${videoIdParam}" />
          <input type="hidden" name="returnUrl" value="/video/watch?id=${videoIdParam}" />

          <c:choose>
            <c:when test="${requestScope.c.dislikedByMe}">
              <button type="submit" name="action" value="undislike"
                      class="btn btn-link btn-sm p-0 text-decoration-none text-primary">
                <i class="bi bi-hand-thumbs-down-fill"></i>
              </button>
            </c:when>
            <c:otherwise>
              <button type="submit" name="action" value="dislike"
                      class="btn btn-link btn-sm p-0 text-decoration-none">
                <i class="bi bi-hand-thumbs-down"></i>
              </button>
            </c:otherwise>
          </c:choose>
        </form>

        <!-- Reply -->
        <c:if test="${not empty sessionScope.currentChannelId}">
          <a href="javascript:void(0)"
             class="text-decoration-none"
             onclick="var f=document.getElementById('replyForm_${requestScope.c.id}'); if(f) f.style.display=(f.style.display==='none'?'block':'none');">
            Reply
          </a>
        </c:if>
      </div>

      <!-- EDIT FORM -->
      <c:if test="${sessionScope.currentChannelId == requestScope.c.channelId}">
        <form id="editForm_${requestScope.c.id}"
              action="${pageContext.request.contextPath}/comment/update"
              method="post"
              class="mt-2"
              style="display:none;">
          <input type="hidden" name="commentId" value="${requestScope.c.id}" />
          <input type="hidden" name="videoId" value="${videoIdParam}" />
          <input type="hidden" name="returnUrl" value="/video/watch?id=${videoIdParam}" />

          <textarea name="comment"
                    class="form-control form-control-sm mb-2"
                    rows="2"
                    maxlength="200"
                    required><c:out value="${requestScope.c.comment}"/></textarea>

          <button class="btn btn-dark btn-sm rounded-pill px-3">Save</button>
        </form>
      </c:if>

      <!-- REPLY FORM -->
      <c:if test="${not empty sessionScope.currentChannelId}">
        <form id="replyForm_${requestScope.c.id}"
              action="${pageContext.request.contextPath}/comment/add"
              method="post"
              class="mt-2"
              style="display:none;">
          <input type="hidden" name="videoId" value="${videoIdParam}" />
          <input type="hidden" name="parentId" value="${requestScope.c.id}" />
          <input type="hidden" name="returnUrl" value="/video/watch?id=${videoIdParam}" />

          <textarea name="comment"
                    class="form-control form-control-sm mb-2"
                    rows="2"
                    maxlength="200"
                    placeholder="Write a reply..."
                    required></textarea>

          <button class="btn btn-outline-secondary btn-sm rounded-pill px-3">Reply</button>
        </form>
      </c:if>

      <!-- ✅ REPLIES DROPDOWN TOGGLE (like screenshot) -->
      <c:set var="replyCount" value="${fn:length(requestScope.c.replies)}" />

      <c:if test="${replyCount > 0}">
        <div class="mt-2">
          <button type="button"
                  class="btn btn-link btn-sm p-0 text-decoration-none fw-semibold"
                  onclick="window.toggleReplies(${requestScope.c.id});"
                  style="color:#065fd4;">
            <span id="replyLabel_${requestScope.c.id}">
              <c:out value="${replyCount}"/> replies
            </span>
            <span id="replyIcon_${requestScope.c.id}" class="ms-1">
              <i class="bi bi-chevron-down"></i>
            </span>
          </button>
        </div>
      </c:if>

      <!-- ✅ Replies container (hidden by default like YouTube) -->
      <div id="repliesWrap_${requestScope.c.id}" style="display:none;" class="mt-3">
        <c:if test="${replyCount > 0}">
          <c:forEach var="r" items="${requestScope.c.replies}">
            <c:set var="c" value="${r}" scope="request"/>
            <jsp:include page="/WEB-INF/views/include/comment-item.jsp">
              <jsp:param name="level" value="${lvl + 1}" />
              <jsp:param name="videoId" value="${videoIdParam}" />
            </jsp:include>
          </c:forEach>
        </c:if>
      </div>

    </div>
  </div>
</div>
