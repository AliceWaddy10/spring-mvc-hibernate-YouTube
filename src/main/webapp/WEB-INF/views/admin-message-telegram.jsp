<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Admin Messages</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet" />

  <style>
    :root{
      --tg-bg:#0f1720;
      --tg-panel:#111b25;
      --tg-panel2:#0c141d;
      --tg-text:#e5e7eb;
      --tg-muted:#9ca3af;
      --tg-accent:#2dd4bf;
      --tg-border:rgba(255,255,255,.08);

      --bubble-me:#0b84ff;
      --bubble-other:#ffffff;
      --bubble-other-text:#111;
    }

    body{ background:var(--tg-bg); color:var(--tg-text); }
    .tg-shell{ height: 100vh; }

    .tg-left{ background:var(--tg-panel); border-right:1px solid var(--tg-border); }
    .tg-right{ background:var(--tg-panel2); }

    .tg-search input{ background:#0b1220; border:1px solid var(--tg-border); color:var(--tg-text); }
    .tg-search input:focus{ box-shadow:none; border-color:rgba(45,212,191,.35); }

    .chat-item{ padding:12px 12px; border-bottom:1px solid var(--tg-border); cursor:pointer; }
    .chat-item:hover{ background:rgba(255,255,255,.04); }
    .chat-item.active{ background:rgba(45,212,191,.10); }
    .chat-item .name{ font-weight:700; }
    .chat-item .meta{ color:var(--tg-muted); font-size:.85rem; }
    .badge-unread{ background:var(--tg-accent); color:#05201b; }

    .tg-topbar{ border-bottom:1px solid var(--tg-border); padding:12px 14px; }
    .tg-topbar .sub{ color:var(--tg-muted); font-size:.85rem; }

    .badge-closed{
      background: rgba(255, 99, 132, .18);
      border: 1px solid rgba(255, 99, 132, .35);
      color: #ffb3c1;
      font-weight: 700;
    }

    .tg-thread{
      padding:16px 14px;
      overflow-y:auto;
      height: calc(100vh - 140px);
      background: rgba(255,255,255,.06);
    }

    .bubble{
      position: relative;
      max-width: 68%;
      padding: 10px 14px;
      margin-bottom: 12px;
      border-radius: 18px;
      line-height: 1.4;
      white-space: pre-wrap;
      word-break: break-word;
      font-size: .92rem;
    }

    .bubble.me{
      background: var(--bubble-me);
      color: #fff;
      margin-left: auto;
      border-bottom-right-radius: 6px;
    }
    .bubble.me::after{
      content: "";
      position: absolute;
      right: -6px;
      bottom: 0;
      width: 14px;
      height: 14px;
      background: var(--bubble-me);
      clip-path: polygon(0 0, 100% 100%, 0 100%);
    }

    .bubble.other{
      background: var(--bubble-other);
      color: var(--bubble-other-text);
      margin-right: auto;
      border-bottom-left-radius: 6px;
    }
    .bubble.other::after{
      content: "";
      position: absolute;
      left: -6px;
      bottom: 0;
      width: 14px;
      height: 14px;
      background: var(--bubble-other);
      clip-path: polygon(100% 0, 100% 100%, 0 100%);
    }

    .bubble .time{
      display:block;
      margin-top:6px;
      font-size:.72rem;
      opacity:.65;
    }

    .tg-compose{
      border-top:1px solid var(--tg-border);
      padding:10px 12px;
      background:rgba(0,0,0,.15);
    }
    .tg-compose textarea{
      background:#0b1220;
      border:1px solid var(--tg-border);
      color:var(--tg-text);
      resize:none;
    }
    .tg-compose textarea:focus{ box-shadow:none; border-color:rgba(45,212,191,.35); }

    .closed-note{
      padding: 10px 12px;
      border-radius: 12px;
      background: rgba(255,255,255,.06);
      border: 1px dashed rgba(255,255,255,.18);
      color: var(--tg-text);
      text-align: center;
    }
    .closed-note p{ margin:0 0 4px 0; font-weight:700; }
    .closed-note span{ color: var(--tg-muted); }

    /* ✅ NEW: banner inside thread (like screenshot) */
    .closed-banner{
      margin: 6px auto 14px auto;
      max-width: 760px;
      padding: 12px 14px;
      border-radius: 12px;
      background: rgba(0,0,0,.28);
      border: 1px solid rgba(255,255,255,.10);
      color: var(--tg-text);
    }
    .closed-banner .title{
      font-weight: 800;
      margin: 0 0 2px 0;
    }
    .closed-banner .desc{
      margin: 0;
      color: var(--tg-muted);
      font-size: .92rem;
    }
  </style>
</head>

<body>
<div class="container-fluid tg-shell">
  <div class="row h-100">

    <div class="col-12 col-md-4 col-lg-3 p-0 tg-left h-100">
      <div class="p-3 tg-search">
        <div class="input-group">
          <span class="input-group-text" style="background:#0b1220;border:1px solid var(--tg-border);color:var(--tg-muted);">
            <i class="bi bi-search"></i>
          </span>
          <input id="chatSearch" class="form-control" placeholder="Search" />
        </div>
      </div>

      <div id="chatList" style="overflow-y:auto; height: calc(100vh - 72px);">
        <c:if test="${empty conversations}">
          <div class="p-3" style="color:var(--tg-muted);">No messages yet.</div>
        </c:if>

        <c:forEach var="c" items="${conversations}">
          <c:set var="isActive" value="${c.otherUserId == selectedOtherUserId && ((empty c.videoId && empty selectedVideoId) || (not empty c.videoId && c.videoId == selectedVideoId))}" />

          <a class="text-decoration-none" href="${ctx}/admin/messages?otherUserId=${c.otherUserId}<c:if test='${not empty c.videoId}'>&videoId=${c.videoId}</c:if>">
            <div class="chat-item ${isActive ? 'active' : ''}">
              <div class="d-flex align-items-center gap-2">
                <div style="width:42px;height:42px;border-radius:999px;background:rgba(255,255,255,.08);display:flex;align-items:center;justify-content:center;flex:0 0 auto;">
                  <span style="font-weight:700;">
                    <c:out value="${fn:substring(c.otherUserName,0,1)}" />
                  </span>
                </div>
                <div class="flex-grow-1">
                  <div class="d-flex justify-content-between align-items-center">
                    <div class="name">
                      <c:out value="${c.otherUserName}" />
                    </div>
                    <div class="meta">
                      <c:out value="${c.lastAt}" />
                    </div>
                  </div>

                  <div class="d-flex justify-content-between align-items-center">
                    <div class="meta text-truncate" style="max-width: 220px;">
                      <c:if test="${not empty c.videoTitle}">
                        <span class="me-1" style="color:rgba(45,212,191,.9)">#</span>
                        <c:out value="${c.videoTitle}" />
                        <span class="mx-1" style="color:var(--tg-muted)">•</span>
                      </c:if>
                      <c:out value="${c.lastMessage}" />
                    </div>
                    <c:if test="${c.unreadCount > 0}">
                      <span class="badge rounded-pill badge-unread">${c.unreadCount}</span>
                    </c:if>
                  </div>

                </div>
              </div>
            </div>
          </a>
        </c:forEach>
      </div>
    </div>

    <div class="col-12 col-md-8 col-lg-9 p-0 tg-right h-100">

      <div class="tg-topbar">
        <c:choose>
          <c:when test="${not empty selectedOtherUserId}">

            <c:set var="selectedVideoTitle" value="" />
            <c:if test="${not empty thread}">
              <c:forEach var="mm" items="${thread}" begin="0" end="0">
                <c:set var="selectedVideoTitle" value="${mm.videoTitle}" />
              </c:forEach>
            </c:if>

            <div class="d-flex align-items-center justify-content-between">
              <div>
                <div class="d-flex align-items-center gap-2" style="font-weight:700; font-size:1.05rem;">
                  <span>Conversation</span>
                  <c:if test="${threadClosed == true}">
                    <span class="badge rounded-pill badge-closed">
                      <i class="bi bi-lock-fill me-1"></i>Closed
                    </span>
                  </c:if>
                </div>

                <div class="sub">
                  User ID: ${selectedOtherUserId}
                  <c:if test="${not empty selectedVideoId}">
                    <span class="mx-2" style="opacity:.6">•</span>
                    <a href="${ctx}/video/watch?id=${selectedVideoId}" target="_blank"
                       style="color:rgba(45,212,191,.95); text-decoration:none; font-weight:700;">
                      <i class="bi bi-play-btn me-1"></i>
                      <c:choose>
                        <c:when test="${not empty selectedVideoTitle}">
                          <c:out value="${selectedVideoTitle}" />
                        </c:when>
                        <c:otherwise>
                          Video ID: ${selectedVideoId}
                        </c:otherwise>
                      </c:choose>
                    </a>
                  </c:if>
                </div>
              </div>

              <div class="d-flex align-items-center gap-2">
                <form method="post" action="${ctx}/admin/messages/finish" class="m-0">
                  <input type="hidden" name="otherUserId" value="${selectedOtherUserId}" />
                  <c:if test="${not empty selectedVideoId}">
                    <input type="hidden" name="videoId" value="${selectedVideoId}" />
                  </c:if>

                  <button type="submit"
                          class="btn btn-outline-danger btn-sm"
                          style="white-space:nowrap;"
                          <c:if test="${threadClosed == true}">disabled</c:if>>
                    <i class="bi bi-check2-circle me-1"></i>
                    Finish
                  </button>
                </form>
              </div>
            </div>

          </c:when>

          <c:otherwise>
            <div style="color:var(--tg-muted)">Select a chat to view messages.</div>
          </c:otherwise>
        </c:choose>
      </div>

      <div id="thread" class="tg-thread">

        <!-- ✅ NEW: show closed message inside thread (screenshot style) -->
        <c:if test="${not empty selectedOtherUserId && threadClosed == true}">
          <div class="closed-banner">
            <!-- <p class="title">This conversation has been closed by the admin.</p>
            <p class="desc">You can no longer send messages to this chat.</p> -->
          </div>
        </c:if>

        <c:if test="${empty thread}">
          <div style="color:var(--tg-muted);">No messages in this conversation.</div>
        </c:if>

        <c:forEach var="m" items="${thread}">
          <c:set var="isMe" value="${m.senderId != null && m.senderId == sessionScope.loginUser.id}" />
          <div class="bubble ${isMe ? 'me' : 'other'}">
            <div style="font-size:.9rem;">
              <c:out value="${m.body}" />
            </div>
            <span class="time">
              <c:out value="${m.createdAtFmt}" />
            </span>
          </div>
        </c:forEach>
      </div>

      <div class="tg-compose">
        <c:if test="${not empty selectedOtherUserId}">
          <c:choose>
            <c:when test="${threadClosed == true}">
              <div class="closed-note">
                <p>This conversation has been finished.</p>
                <span>You can no longer send messages to this chat.</span>
              </div>
            </c:when>
            <c:otherwise>
              <form method="post" action="${ctx}/admin/messages/reply" class="d-flex gap-2">
                <input type="hidden" name="toUserId" value="${selectedOtherUserId}" />
                <c:if test="${not empty selectedVideoId}">
                  <input type="hidden" name="videoId" value="${selectedVideoId}" />
                </c:if>

                <textarea class="form-control" name="body" rows="1" placeholder="Write a message..." required></textarea>
                <button class="btn btn-success" type="submit" style="white-space:nowrap;">
                  <i class="bi bi-send"></i>
                </button>
              </form>
            </c:otherwise>
          </c:choose>
        </c:if>
      </div>

    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
  const t = document.getElementById('thread');
  if (t) t.scrollTop = t.scrollHeight;

  const input = document.getElementById('chatSearch');
  const list = document.getElementById('chatList');
  if (input && list) {
    input.addEventListener('input', function(){
      const q = (this.value || '').toLowerCase();
      list.querySelectorAll('.chat-item').forEach(item => {
        const txt = (item.innerText || '').toLowerCase();
        item.style.display = txt.indexOf(q) >= 0 ? '' : 'none';
      });
    });
  }
</script>
</body>
</html>
