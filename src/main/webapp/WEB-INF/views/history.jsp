<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Watch history</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">

  <!-- ✅ Bootstrap + Icons (REQUIRED because header.jsp uses them) -->
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet"/>

  <!-- ✅ FontAwesome (for your history page icons) -->
  <link rel="stylesheet"
        href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

  <!-- ✅ Your global CSS (contains yt-header / yt-sidebar styles) -->
  <link href="${ctx}/resources/css/style.css" rel="stylesheet"/>

  <style>
    /* ===== Page Layout (works with your yt-sidebar) ===== */
    body { background:#f9f9f9; color:#0f0f0f; }

    .layout-wrapper{
      display:flex;
      min-height: calc(100vh - 56px);
    }

    /* Keep sidebar fixed width */
    .sidebar-wrapper{
      flex: 0 0 240px;
      width: 240px;
    }

    .main-wrapper{
      flex: 1;
      min-width: 0;
    }

    /* ===== History Page ===== */
    .history-page{
      max-width: 1320px;
      margin: 18px auto;
      padding: 0 18px 40px;
      display: grid;
      grid-template-columns: minmax(0, 2.2fr) minmax(280px, 1fr);
      gap: 28px;
    }

    .history-left h1{
      font-size: 26px;
      font-weight: 700;
      margin: 10px 0 14px;
      letter-spacing: -0.2px;
    }

    .chip-row{ display:flex; gap:8px; margin:0 0 16px; flex-wrap:wrap; }
    .chip{
      padding: 6px 14px;
      border-radius: 999px;
      background:#f0f0f0;
      font-size: 13px;
      font-weight: 600;
      user-select:none;
    }
    .chip.active{ background:#0f0f0f; color:#fff; }

    .history-list-empty{
      padding: 18px 0;
      font-size: 14px;
      color:#606060;
    }

    #history-list{ display:flex; flex-direction:column; gap: 2px; }

    .history-item{
      display:flex;
      gap: 14px;
      padding: 10px 0;
      border-bottom: 1px solid #e8e8e8;
      align-items:flex-start;
    }

    .history-thumb-link{
      width: 220px;
      height: 124px;
      flex: 0 0 auto;
      border-radius: 12px;
      overflow:hidden;
      background:#ddd;
    }
    .history-thumb-link img{
      width:100%;
      height:100%;
      object-fit:cover;
      display:block;
      transition: transform .2s ease;
    }
    .history-thumb-link:hover img{ transform: scale(1.02); }

    .history-info{ flex:1; min-width:0; padding-top:2px; }
    .history-title{
      font-size: 16px;
      font-weight: 600;
      color:#0f0f0f;
      text-decoration:none;
      display:-webkit-box;
      -webkit-line-clamp: 2;
      -webkit-box-orient: vertical;
      overflow:hidden;
      line-height: 1.25;
      margin-bottom: 6px;
    }
    .history-title:hover{ text-decoration: underline; }

    .history-meta-line{ font-size: 13px; color:#606060; margin-bottom: 4px; }
    .history-channel{ font-size: 13px; color:#606060; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }

    .history-more{ flex:0 0 auto; position:relative; }
    .history-more-btn{
      border:none;
      background:transparent;
      padding: 8px;
      border-radius: 999px;
      cursor:pointer;
      color:#606060;
    }
    .history-more-btn:hover{ background:#efefef; color:#0f0f0f; }

    .history-more-menu{
      position:absolute;
      right:0;
      top: 38px;
      min-width: 220px;
      background:#fff;
      border-radius: 12px;
      box-shadow: 0 8px 22px rgba(0,0,0,.16);
      padding: 8px 0;
      display:none;
      z-index: 30;
      border: 1px solid rgba(0,0,0,.06);
    }
    .history-more-menu button{
      width:100%;
      border:none;
      background:none;
      text-align:left;
      padding: 10px 14px;
      font-size: 14px;
      cursor:pointer;
      display:flex;
      gap:10px;
      align-items:center;
      color:#0f0f0f;
    }
    .history-more-menu button:hover{ background:#f4f4f4; }

    .history-no-results{
      padding: 16px 0;
      font-size: 14px;
      color:#606060;
      display:none;
    }

    /* Right panel */
    .history-right{ padding-top: 52px; }
    .history-right-block{
      margin-bottom: 16px;
      background:#fff;
      border-radius: 16px;
      padding: 14px;
      border: 1px solid rgba(0,0,0,.06);
      box-shadow: 0 2px 10px rgba(0,0,0,.04);
    }
    .history-right-block h3{
      font-size: 14px;
      font-weight: 700;
      margin-bottom: 10px;
    }
    .history-search-input{
      width:100%;
      padding: 10px 12px;
      border-radius: 999px;
      border: 1px solid #d6d6d6;
      outline:none;
      font-size: 14px;
    }
    .history-search-input:focus{
      border-color:#0f0f0f;
      box-shadow: 0 0 0 3px rgba(15,15,15,.08);
    }
    .side-action-btn{
      width:100%;
      border:none;
      border-radius: 999px;
      padding: 10px 12px;
      font-size: 14px;
      font-weight: 600;
      cursor:pointer;
      display:flex;
      align-items:center;
      justify-content:center;
      gap: 10px;
      background:#f2f2f2;
    }
    .side-action-btn:hover{ background:#eaeaea; }

    /* Modal */
    .modal-backdrop-custom{
      position:fixed;
      inset:0;
      background: rgba(0,0,0,.45);
      display:none;
      align-items:center;
      justify-content:center;
      z-index: 9999;
      padding: 18px;
    }
    .modal-content-custom{
      width:100%;
      max-width:420px;
      background:#fff;
      border-radius: 16px;
      padding: 18px 18px 14px;
      box-shadow: 0 10px 28px rgba(0,0,0,.22);
    }
    .modal-actions{ display:flex; justify-content:flex-end; gap:8px; }
    .btn-modal{
      border:none;
      border-radius: 999px;
      padding: 8px 14px;
      font-size: 14px;
      font-weight: 700;
      cursor:pointer;
    }
    .btn-modal-cancel{ background:#ededed; }
    .btn-modal-confirm{ background:#cc0000; color:#fff; }
    .modal-error-text{ margin-top:10px; font-size:13px; color:#cc0000; display:none; font-weight:600; }

    /* Responsive */
    @media (max-width: 960px){
      .history-page{ grid-template-columns: 1fr; }
      .history-right{ padding-top: 0; }
    }
    @media (max-width: 520px){
      .history-thumb-link{ width: 160px; height: 90px; }
      .history-title{ font-size: 14px; }
    }
  </style>
</head>

<body>

  <%@ include file="include/header.jsp" %>

  <div class="layout-wrapper">
    <div class="sidebar-wrapper">
      <jsp:include page="include/sidebar.jsp">
        <jsp:param name="activeSection" value="history" />
      </jsp:include>
    </div>

    <div class="main-wrapper">
      <div class="history-page">

        <!-- LEFT -->
        <div class="history-left">
          <h1>Watch history</h1>

          <div class="chip-row">
            <div class="chip active">All</div>
          </div>

          <c:if test="${empty history}">
            <div id="history-empty-db" class="history-list-empty">
              You haven’t watched any videos yet.
            </div>
          </c:if>

          <div id="history-list">
            <c:forEach var="h" items="${history}">
              <div class="history-item" data-video-id="${h.videoId}">

                <a class="history-thumb-link"
                   href="${ctx}/video/watch?id=${h.videoId}">
                  <img src="${ctx}/video/thumbnail?id=${h.videoId}"
                       alt="${fn:escapeXml(h.videoTitle)}">
                </a>

                <div class="history-info">
                  <a class="history-title"
                     href="${ctx}/video/watch?id=${h.videoId}">
                    <c:out value="${h.videoTitle}" />
                  </a>

                  <div class="history-meta-line">
                    <c:out value="${h.timeAgo}" />
                  </div>

                  <div class="history-channel">
                    <c:out value="${h.channelName}" />
                  </div>
                </div>

                <div class="history-more">
                  <button type="button" class="history-more-btn" title="More actions">
                    <i class="fa-solid fa-ellipsis-vertical"></i>
                  </button>

                  <div class="history-more-menu">
                    <button type="button" class="history-remove-btn">
                      <i class="fa-regular fa-trash-can"></i>
                      Remove from watch history
                    </button>
                  </div>
                </div>

              </div>
            </c:forEach>
          </div>

          <div id="history-no-results" class="history-no-results">
            No results match your search.
          </div>
        </div>

        <!-- RIGHT -->
        <div class="history-right">

          <div class="history-right-block">
            <h3>Search watch history</h3>
            <input type="text"
                   id="history-search-input"
                   class="history-search-input"
                   placeholder="Search watch history">
          </div>

          <div class="history-right-block">
            <button type="button" id="clear-history-btn" class="side-action-btn">
              <i class="fa-solid fa-trash"></i>
              Clear all watch history
            </button>
          </div>

        </div>

      </div>
    </div>
  </div>

  <!-- Modal -->
  <div id="clear-modal" class="modal-backdrop-custom">
    <div class="modal-content-custom">
      <h4 class="mb-2 fw-bold">Clear watch history?</h4>
      <p class="mb-3 text-muted">This will remove all items from your watch history. This action can’t be undone.</p>

      <div class="modal-actions">
        <button type="button" id="clear-modal-cancel" class="btn-modal btn-modal-cancel">Cancel</button>
        <button type="button" id="clear-modal-confirm" class="btn-modal btn-modal-confirm">Clear</button>
      </div>

      <div id="clear-modal-error" class="modal-error-text">
        Failed to clear history. Please try again.
      </div>
    </div>
  </div>

  <!-- ✅ Bootstrap JS bundle (REQUIRED for dropdown + modal in header.jsp) -->
  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

  <script>
    // Filter
    (function () {
      var searchInput = document.getElementById('history-search-input');
      var listContainer = document.getElementById('history-list');
      var items = listContainer ? listContainer.getElementsByClassName('history-item') : [];
      var noResultsMsg = document.getElementById('history-no-results');

      function filterHistory() {
        if (!searchInput) return;
        var query = searchInput.value.toLowerCase().trim();

        if (!items || items.length === 0) {
          if (noResultsMsg) noResultsMsg.style.display = 'none';
          return;
        }

        var visibleCount = 0;

        for (var i = 0; i < items.length; i++) {
          var item = items[i];
          var titleEl = item.querySelector('.history-title');
          var channelEl = item.querySelector('.history-channel');

          var titleText = titleEl ? titleEl.textContent.toLowerCase() : '';
          var channelText = channelEl ? channelEl.textContent.toLowerCase() : '';
          var combined = titleText + ' ' + channelText;

          if (query === '' || combined.indexOf(query) !== -1) {
            item.style.display = 'flex';
            visibleCount++;
          } else {
            item.style.display = 'none';
          }
        }

        if (noResultsMsg) {
          noResultsMsg.style.display = (query !== '' && visibleCount === 0) ? 'block' : 'none';
        }
      }

      if (searchInput) searchInput.addEventListener('input', filterHistory);
    })();

    // Clear modal + request
    (function () {
      var clearBtn = document.getElementById('clear-history-btn');
      if (!clearBtn) return;

      var listContainer = document.getElementById('history-list');
      var noResultsMsg = document.getElementById('history-no-results');
      var emptyDbMsg = document.getElementById('history-empty-db');
      var contextPath = '${ctx}';

      var modal = document.getElementById('clear-modal');
      var modalCancel = document.getElementById('clear-modal-cancel');
      var modalConfirm = document.getElementById('clear-modal-confirm');
      var modalError = document.getElementById('clear-modal-error');

      function openModal() {
        modal.style.display = 'flex';
        if (modalError) modalError.style.display = 'none';
      }
      function closeModal() { modal.style.display = 'none'; }

      clearBtn.addEventListener('click', openModal);
      if (modalCancel) modalCancel.addEventListener('click', closeModal);

      if (modalConfirm) {
        modalConfirm.addEventListener('click', function () {
          fetch(contextPath + '/watch/history', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: 'action=clear'
          }).then(function (res) {
            if (!res.ok) throw new Error('Server error: ' + res.status);

            if (listContainer) listContainer.innerHTML = '';
            if (noResultsMsg) noResultsMsg.style.display = 'none';

            if (!emptyDbMsg) {
              var left = document.querySelector('.history-left');
              if (left) {
                emptyDbMsg = document.createElement('div');
                emptyDbMsg.id = 'history-empty-db';
                emptyDbMsg.className = 'history-list-empty';
                emptyDbMsg.textContent = 'You haven’t watched any videos yet.';
                left.insertBefore(emptyDbMsg, document.getElementById('history-list'));
              }
            } else {
              emptyDbMsg.style.display = 'block';
            }

            closeModal();
          }).catch(function () {
            if (modalError) modalError.style.display = 'block';
          });
        });
      }

      if (modal) {
        modal.addEventListener('click', function (e) {
          if (e.target === modal) closeModal();
        });
      }
    })();

    // More menu + remove
    (function () {
      var contextPath = '${ctx}';
      var listContainer = document.getElementById('history-list');
      var emptyDbMsg = document.getElementById('history-empty-db');
      var noResultsMsg = document.getElementById('history-no-results');

      if (!listContainer) return;

      var openMenu = null;

      function toggleMenu(moreBtn) {
        var container = moreBtn.closest('.history-more');
        if (!container) return;
        var menu = container.querySelector('.history-more-menu');
        if (!menu) return;

        if (openMenu && openMenu !== menu) openMenu.style.display = 'none';

        if (menu.style.display === 'block') {
          menu.style.display = 'none';
          openMenu = null;
        } else {
          menu.style.display = 'block';
          openMenu = menu;
        }
      }

      listContainer.addEventListener('click', function (e) {
        var target = e.target;

        var moreBtn = target.closest('.history-more-btn');
        if (moreBtn && listContainer.contains(moreBtn)) {
          e.stopPropagation();
          toggleMenu(moreBtn);
          return;
        }

        var removeBtn = target.closest('.history-remove-btn');
        if (removeBtn && listContainer.contains(removeBtn)) {
          e.stopPropagation();

          var item = removeBtn.closest('.history-item');
          if (!item) return;

          var videoId = item.getAttribute('data-video-id');
          if (!videoId) return;

          fetch(contextPath + '/watch/history', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: 'action=remove&videoId=' + encodeURIComponent(videoId)
          }).then(function (res) {
            if (!res.ok) throw new Error('Server error');

            item.remove();

            if (openMenu) { openMenu.style.display = 'none'; openMenu = null; }

            var remaining = listContainer.getElementsByClassName('history-item');
            if (remaining.length === 0) {
              if (!emptyDbMsg) {
                var left = document.querySelector('.history-left');
                if (left) {
                  emptyDbMsg = document.createElement('div');
                  emptyDbMsg.id = 'history-empty-db';
                  emptyDbMsg.className = 'history-list-empty';
                  emptyDbMsg.textContent = 'You haven’t watched any videos yet.';
                  left.insertBefore(emptyDbMsg, listContainer);
                }
              } else {
                emptyDbMsg.style.display = 'block';
              }
              if (noResultsMsg) noResultsMsg.style.display = 'none';
            }
          }).catch(function (err) {
            console.error(err);
          });

          return;
        }
      });

      document.addEventListener('click', function () {
        if (openMenu) { openMenu.style.display = 'none'; openMenu = null; }
      });
    })();
  </script>

</body>
</html>
