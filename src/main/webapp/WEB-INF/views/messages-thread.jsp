<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="me" value="${sessionScope.loginUser}" />

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Messages</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet"/>

  <style>
    :root{
      --bg:#f5f7fb;
      --panel:#ffffff;
      --panel2:#ffffff;
      --text:#111827;
      --muted:#6b7280;
      --accent:#2563eb;
      --border:rgba(17,24,39,.10);

      --bubble-me:#2563eb;
      --bubble-other:#ffffff;
      --bubble-other-text:#111827;
    }

    body{ background:var(--bg); color:var(--text); }
    .tg-shell{ height: 100vh; }

    .tg-left{ background:var(--panel); border-right:1px solid var(--border); }
    .tg-right{ background:var(--panel2); }

    .tg-search input{
      background:#ffffff;
      border:1px solid var(--border);
      color:var(--text);
    }
    .tg-search input:focus{ box-shadow:none; border-color:rgba(37,99,235,.35); }

    .chat-item{ padding:12px 12px; border-bottom:1px solid var(--border); cursor:pointer; }
    .chat-item:hover{ background:rgba(37,99,235,.05); }
    .chat-item.active{ background:rgba(37,99,235,.10); }
    .chat-item .name{ font-weight:700; }
    .chat-item .meta{ color:var(--muted); font-size:.85rem; }
    .badge-unread{ background:rgba(37,99,235,.12); color:var(--accent); border:1px solid rgba(37,99,235,.25); }

    .tg-topbar{ border-bottom:1px solid var(--border); padding:12px 14px; background:#fff; }
    .tg-topbar .sub{ color:var(--muted); font-size:.85rem; }

    .tg-thread{
      padding:16px 14px;
      overflow-y:auto;
      height: calc(100vh - 140px);
      background: linear-gradient(180deg, #ffffff 0%, #f3f6ff 100%);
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
      box-shadow: 0 6px 18px rgba(17,24,39,.06);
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
      border: 1px solid var(--border);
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
      border-left: 1px solid transparent;
    }

    .bubble .time{
      display:block;
      margin-top:6px;
      font-size:.72rem;
      opacity:.70;
    }

    .tg-compose{
      border-top:1px solid var(--border);
      padding:10px 12px;
      background:#fff;
    }
    .tg-compose textarea{
      background:#fff;
      border:1px solid var(--border);
      color:var(--text);
      resize:none;
    }
    .tg-compose textarea:focus{ box-shadow:none; border-color:rgba(37,99,235,.35); }

    .closed-note{
      padding: 12px 14px;
      border-radius: 12px;
      background: rgba(37,99,235,.06);
      border: 1px dashed rgba(37,99,235,.28);
      color: var(--text);
      text-align: center;
    }
    .closed-note p{ margin:0 0 4px 0; font-weight:800; }
    .closed-note span{ color: var(--muted); }

    .closed-banner{
      margin: 6px auto 14px auto;
      max-width: 760px;
      padding: 12px 14px;
      border-radius: 12px;
      background: rgba(0,0,0,.06);
      border: 1px solid rgba(17,24,39,.10);
      color: var(--text);
    }
    .closed-banner .title{
      font-weight: 900;
      margin: 0 0 2px 0;
    }
    .closed-banner .desc{
      margin: 0;
      color: var(--muted);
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
          <span class="input-group-text" style="background:#fff;border:1px solid var(--border);color:var(--muted);">
            <i class="bi bi-search"></i>
          </span>
          <input id="chatSearch" class="form-control" placeholder="Search" />
        </div>
      </div>

      <div id="chatList" style="overflow-y:auto; height: calc(100vh - 72px);">
        <c:if test="${empty conversations}">
          <div class="p-3" style="color:var(--muted);">No messages yet.</div>
        </c:if>

        <c:forEach var="c" items="${conversations}">
          <c:set var="isActive"
                 value="${c.otherUserId == selectedOtherUserId && ((empty c.videoId && empty selectedVideoId) || (not empty c.videoId && c.videoId == selectedVideoId))}" />

          <a class="text-decoration-none"
             href="${ctx}/messages/thread?otherId=${c.otherUserId}<c:if test='${not empty c.videoId}'>&videoId=${c.videoId}</c:if>">
            <div class="chat-item ${isActive ? 'active' : ''}">
              <div class="d-flex align-items-center gap-2">
                <div style="width:42px;height:42px;border-radius:999px;background:rgba(37,99,235,.10);display:flex;align-items:center;justify-content:center;flex:0 0 auto;border:1px solid rgba(37,99,235,.18);">
                  <span style="font-weight:800;color:var(--accent);">
                    <c:out value="${fn:substring(c.otherUserName,0,1)}" />
                  </span>
                </div>

                <div class="flex-grow-1">
                  <div class="d-flex justify-content-between align-items-center">
                    <div class="name"><c:out value="${c.otherUserName}" /></div>
                    <div class="meta"><c:out value="${c.lastAt}" /></div>
                  </div>

                  <div class="d-flex justify-content-between align-items-center">
                    <div class="meta text-truncate" style="max-width: 220px;">
                      <c:if test="${not empty c.videoTitle}">
                        <span class="me-1" style="color:var(--accent)">#</span>
                        <c:out value="${c.videoTitle}" />
                        <span class="mx-1" style="color:var(--muted)">•</span>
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

            <div style="font-weight:800; font-size:1.05rem;">Conversation</div>
            <div class="sub">
              User ID: ${selectedOtherUserId}
              <c:if test="${not empty selectedVideoId}">
                <span class="mx-2" style="opacity:.6">•</span>
                <a href="${ctx}/video/watch?id=${selectedVideoId}"
                   target="_blank"
                   style="color:var(--accent); text-decoration:none; font-weight:800;">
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
          </c:when>

          <c:otherwise>
            <div style="color:var(--muted)">Select a chat to view messages.</div>
          </c:otherwise>
        </c:choose>
      </div>

      <div id="thread" class="tg-thread">

        <c:if test="${not empty selectedOtherUserId && threadClosed == true}">
          <div class="closed-banner">
            <p class="title">This conversation has been closed by the admin.</p>
            <p class="desc">You can no longer send messages to this chat.</p>
          </div>
        </c:if>

        <c:if test="${empty thread}">
          <div style="color:var(--muted);">No messages in this conversation.</div>
        </c:if>

        <c:forEach var="m" items="${thread}">
          <c:set var="isMe" value="${m.senderId != null && m.senderId == me.id}" />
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
                <p>This conversation has been closed by the admin.</p>
                <span>You can no longer send messages to this chat.</span>
              </div>
            </c:when>

            <c:otherwise>
              <form id="sendForm" class="d-flex gap-2">
                <input type="hidden" id="toUserId" value="${selectedOtherUserId}" />
                <input type="hidden" id="videoId" value="${selectedVideoId}" />

                <textarea id="msgBody" class="form-control" rows="1" placeholder="Write a message..." required></textarea>

                <button id="btnSend" class="btn btn-primary" type="submit" style="white-space:nowrap;">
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

  const sendForm = document.getElementById('sendForm');
  const btnSend = document.getElementById('btnSend');

  if (sendForm && btnSend) {
    sendForm.addEventListener('submit', async function(e){
      e.preventDefault();

      const toUserId = document.getElementById('toUserId')?.value;
      const videoId  = document.getElementById('videoId')?.value;
      const bodyEl   = document.getElementById('msgBody');
      const body     = (bodyEl?.value || '').trim();
      if (!toUserId || body.length === 0) return;

      btnSend.disabled = true;

      try {
        // ✅ FIX: controller expects @RequestParam => send FormData (not JSON)
        const fd = new FormData();
        fd.append('receiverId', toUserId);
        fd.append('body', body);
        if (videoId && videoId !== "null" && videoId !== "") fd.append('videoId', videoId);

        const res = await fetch('${ctx}/messages/send', {
          method: 'POST',
          body: fd
        });

        const data = await res.json().catch(() => ({}));
        if (!res.ok || data.ok === false) {
          alert(data.message || 'Cannot send message.');
          return;
        }

        const url = new URL(window.location.href);
        url.searchParams.set('otherId', toUserId);
        if (videoId && videoId !== "null" && videoId !== "") url.searchParams.set('videoId', videoId);
        window.location.href = url.toString();

      } catch (err) {
        console.error(err);
        alert('Network error.');
      } finally {
        btnSend.disabled = false;
      }
    });
  }
</script>

</body>
</html>
