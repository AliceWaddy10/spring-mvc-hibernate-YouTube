<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>Messages</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet" />

  <style>
    body{ background:#f9f9f9; }
    .card-soft{ background:#fff; border:1px solid #e5e5e5; border-radius:14px; }
    .msg-row{ padding:12px 14px; border-bottom:1px solid #eee; cursor:pointer; }
    .msg-row:hover{ background:#fafafa; }
    .msg-title{ font-weight:800; }
    .msg-sub{ color:#606060; font-size:13px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; max-width:720px; }

    .toolbar{ display:flex; gap:10px; align-items:center; }
    .searchbox{
      width:min(520px, 100%);
      display:flex; align-items:center;
      background:#fff;
      border:1px solid #e5e5e5;
      border-radius:999px;
      overflow:hidden;
      height:40px;
      padding:0 6px;
    }
    .searchbox input{
      border:none; outline:none;
      width:100%;
      padding:0 10px;
      font-size:14px;
    }
    .btn-clear{
      border-radius:10px;
      font-weight:700;
    }
  </style>
</head>

<body>

<div class="container py-4">

  <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
    <div>
      <h3 class="m-0" style="font-weight:900;">Messages</h3>
      <div class="text-muted mt-1">Unread: <strong id="unreadCount">${unreadMsgCount}</strong></div>
    </div>

    <!-- Toolbar: Search + Clear -->
    <div class="toolbar">
      <div class="searchbox">
        <i class="bi bi-search" style="font-size:16px;color:#606060;margin-left:8px;"></i>
        <input id="msgSearch" type="text" placeholder="Search messages..." />
      </div>

      <button id="btnClearUI" type="button" class="btn btn-outline-secondary btn-clear">
        Clear
      </button>
    </div>
  </div>

  <div class="card card-soft">
    <div class="card-body p-0" id="msgList">

      <c:choose>
        <c:when test="${empty inbox}">
          <div class="p-4 text-muted" id="emptyBox">No messages.</div>
        </c:when>

        <c:otherwise>
          <!-- emptyBox exists so JS can show when list becomes empty -->
          <div class="p-4 text-muted" id="emptyBox" style="display:none;">No messages.</div>

          <c:forEach var="m" items="${inbox}">
            <div class="msg-row"
                 data-text="${fn:escapeXml(m.senderName)} ${fn:escapeXml(m.subject)} ${fn:escapeXml(m.body)} ${fn:escapeXml(m.videoTitle)}"
                 onclick="location.href='${ctx}/messages/thread?otherId=${m.senderId}&videoId=${m.videoId}'">

              <div class="d-flex justify-content-between">
                <div class="msg-title">
                  <c:if test="${not m.read}">
                    <span class="badge bg-danger me-2">NEW</span>
                  </c:if>

                  ${fn:escapeXml(m.senderName)}

                  <c:if test="${not empty m.videoTitle}">
                    <span class="text-muted">•</span>
                    <span class="text-muted">${fn:escapeXml(m.videoTitle)}</span>
                  </c:if>
                </div>

                <div class="text-muted" style="font-size:12px;">${m.createdAtFmt}
</div>
              </div>

              <div class="msg-sub">
                <c:if test="${not empty m.subject}">
                  <strong>${fn:escapeXml(m.subject)}:</strong>
                </c:if>
                ${fn:escapeXml(m.body)}
              </div>
            </div>
          </c:forEach>
        </c:otherwise>
      </c:choose>

    </div>
  </div>
</div>

<script>
(function(){
  const ctx = '${ctx}';
  const search = document.getElementById('msgSearch');
  const list = document.getElementById('msgList');
  const clearBtn = document.getElementById('btnClearUI');
  const emptyBox = document.getElementById('emptyBox');

  function filterRows(q){
    const rows = list ? list.querySelectorAll('.msg-row') : [];
    if (!rows.length) return;

    const query = (q || '').toLowerCase().trim();
    let shown = 0;

    rows.forEach(r => {
      const t = (r.getAttribute('data-text') || r.innerText || '').toLowerCase();
      const ok = (query === '' || t.indexOf(query) !== -1);
      r.style.display = ok ? '' : 'none';
      if (ok) shown++;
    });

    if (emptyBox) {
      emptyBox.style.display = (shown === 0) ? 'block' : 'none';
      emptyBox.textContent = (shown === 0) ? 'No messages found.' : 'No messages.';
    }
  }

  if (search) {
    search.addEventListener('input', function(){
      filterRows(search.value);
    });
  }

  // ✅ Clear button (delete from DB + clear UI)
  if (clearBtn) {
    clearBtn.addEventListener('click', async function(){
      if (!confirm('Clear all messages?')) return;

      try {
        const res = await fetch(ctx + '/messages/clear', {
          method: 'POST',
          headers: { 'Accept': 'application/json' }
        });

        const data = await res.json().catch(()=>({ok:false}));

        if (!res.ok || !data.ok) {
          alert(data.message || 'Clear failed');
          return;
        }

        // remove all rows from UI
        const rows = list ? list.querySelectorAll('.msg-row') : [];
        rows.forEach(r => r.remove());

        // show empty message
        if (emptyBox) {
          emptyBox.style.display = 'block';
          emptyBox.textContent = 'No messages.';
        }

        // set unread to 0
        const unread = document.getElementById('unreadCount');
        if (unread) unread.textContent = '0';

        // clear search box
        if (search) search.value = '';

      } catch (e) {
        alert('Network error');
      }
    });
  }
})();
</script>

</body>
</html>
