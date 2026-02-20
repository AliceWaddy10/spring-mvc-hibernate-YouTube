<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@taglib uri="http://www.springframework.org/tags/form" prefix="form"%>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%-- ✅ support both attribute names: subs OR subscribedChannels --%>
<c:set var="list" value="${not empty subs ? subs : subscribedChannels}" />

<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>YouTube - All subscriptions</title>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet" />
  <link href="${ctx}/resources/css/style.css" rel="stylesheet" />

  <style>
    .subs-page { background:#fff; padding: 20px; }
    .subs-page, .subs-page * { color:#0f0f0f !important; }

    .subs-title { font-size: 2.4rem; font-weight: 800; margin: 0; }

    .filter-btn{
      display:inline-flex; align-items:center; gap:8px;
      border:1px solid #e6e6e6; background:#f5f5f5;
      padding:8px 12px; border-radius:10px;
      font-weight:600;
    }

    .dropdown-menu{
      border-radius: 14px;
      padding: 8px;
      border: 1px solid #eee;
      box-shadow: 0 10px 28px rgba(0,0,0,.10);
    }
    .dropdown-item{
      border-radius: 10px;
      padding: 10px 12px;
      font-weight: 500;
    }
    .dropdown-item.active,
    .dropdown-item:active{
      background:#f1f1f1 !important;
      color:#0f0f0f !important;
    }

    .sub-row { display:flex; align-items:center; gap:18px; padding: 18px 0; }
    .sub-row + .sub-row { border-top:1px solid #eee; }

    .avatar-lg{
      width: 92px; height: 92px;
      border-radius:999px; overflow:hidden;
      background:#e9e9e9;
      flex:0 0 auto;
      display:flex; align-items:center; justify-content:center;
      font-size:2rem; font-weight:800; color:#666 !important;
    }
    .avatar-lg img{ width:100%; height:100%; object-fit:cover; display:block; }

    .sub-info{ min-width:0; flex:1; }
    .ch-name{ font-size:1.25rem; font-weight:700; margin:0; }
    .ch-name a{ text-decoration:none; color:#0f0f0f !important; }
    .ch-name a:hover{ text-decoration:underline; }

    .ch-meta{ margin-top:6px; color:#606060 !important; font-size:.95rem; }
    .ch-desc{ margin-top:8px; color:#303030 !important; font-size:.95rem; }

    .actions{ margin-left:auto; }

    .btn-subscribed{
      border:1px solid #e5e5e5;
      background:#f3f3f3;
      border-radius:999px;
      padding:8px 14px;
      font-weight:700;
      display:inline-flex;
      align-items:center;
      gap:10px;
    }
    .btn-subscribed:hover{ background:#ededed; }
  </style>
</head>

<body class="yt-body">
  <jsp:include page="include/header.jsp" />

  <div class="yt-layout">
    <jsp:include page="include/sidebar.jsp" />

    <main class="yt-main">
      <div class="container-fluid subs-page">

        <div class="mb-4">
          <h1 class="subs-title">All subscriptions</h1>

          <div class="mt-2">
            <div class="dropdown">
              <button class="filter-btn dropdown-toggle"
                      type="button"
                      id="sortDropdown"
                      data-bs-toggle="dropdown"
                      aria-expanded="false">
                <span id="sortLabel">Most relevant</span>
              </button>

              <ul class="dropdown-menu" aria-labelledby="sortDropdown" style="min-width: 240px;">
                <li><a class="dropdown-item" href="#" data-sort="relevant">Most relevant</a></li>
                <li><a class="dropdown-item" href="#" data-sort="activity">New activity</a></li>
                <li><a class="dropdown-item" href="#" data-sort="az">A-Z</a></li>
              </ul>
            </div>
          </div>
        </div>

        <c:choose>
          <c:when test="${empty list}">
            <div class="alert alert-light border">
              No subscriptions found.
            </div>
          </c:when>

          <c:otherwise>
            <c:forEach var="c" items="${list}">
              <div class="sub-row">

                <%-- ✅ DTO uses channelId/channelName --%>
                <a href="${ctx}/channel/view?id=${c.channelId}" style="text-decoration:none;">
                  <div class="avatar-lg">
                    <c:choose>
                      <c:when test="${not empty c.profilePath}">
                        <img src="${ctx}/media/${c.profilePath}"
                             alt="avatar"
                             onerror="this.style.display='none';" />
                      </c:when>
                      <c:otherwise>
                        <c:out value="${not empty c.channelName ? fn:substring(c.channelName,0,1) : 'C'}" />
                      </c:otherwise>
                    </c:choose>
                  </div>
                </a>

                <div class="sub-info">
                  <div class="ch-name">
                    <a href="${ctx}/channel/view?id=${c.channelId}">
                      <c:out value="${c.channelName}" />
                    </a>
                  </div>

                  <div class="ch-meta">
                    <c:if test="${not empty c.username}">
                      @<c:out value="${c.username}" /> •
                    </c:if>
                    <c:out value="${c.subscriberCount}" /> subscribers
                  </div>

                  <c:if test="${not empty c.description}">
                    <div class="ch-desc">
                      <c:out value="${c.description}" />
                    </div>
                  </c:if>
                </div>

                <%-- ✅ FIXED: Notification dropdown (no nested forms, icon switches) --%>
                <div class="actions">
                  <c:set var="lv" value="${empty c.notificationLevel ? 'ALL' : c.notificationLevel}" />

                  <div class="dropdown">

                    <button class="btn-subscribed dropdown-toggle"
                            type="button"
                            data-bs-toggle="dropdown"
                            aria-expanded="false">

                      <c:choose>
                        <c:when test="${lv == 'NONE'}">
                          <i class="bi bi-bell-slash"></i>
                        </c:when>
                        <c:when test="${lv == 'PERSONALIZED'}">
                          <i class="bi bi-bell-half"></i>
                        </c:when>
                        <c:otherwise>
                          <i class="bi bi-bell"></i>
                        </c:otherwise>
                      </c:choose>

                      Subscribed
                    </button>

                    <ul class="dropdown-menu shadow-sm" style="min-width: 260px;">

                      <%-- ALL --%>
                      <li>
                        <form action="${ctx}/subscription/notification" method="post" class="m-0">
                          <input type="hidden" name="channelId" value="${c.channelId}" />
                          <input type="hidden" name="level" value="ALL" />
                          <button type="submit"
                                  class="dropdown-item d-flex align-items-center gap-2 ${lv=='ALL' ? 'active' : ''}">
                            <i class="bi bi-bell"></i>
                            All
                          </button>
                        </form>
                      </li>

                      <%-- PERSONALIZED --%>
                      <li>
                        <form action="${ctx}/subscription/notification" method="post" class="m-0">
                          <input type="hidden" name="channelId" value="${c.channelId}" />
                          <input type="hidden" name="level" value="PERSONALIZED" />
                          <button type="submit"
                                  class="dropdown-item d-flex align-items-center gap-2 ${lv=='PERSONALIZED' ? 'active' : ''}">
                            <i class="bi bi-bell-half"></i>
                            Personalized
                          </button>
                        </form>
                      </li>

                      <%-- NONE --%>
                      <li>
                        <form action="${ctx}/subscription/notification" method="post" class="m-0">
                          <input type="hidden" name="channelId" value="${c.channelId}" />
                          <input type="hidden" name="level" value="NONE" />
                          <button type="submit"
                                  class="dropdown-item d-flex align-items-center gap-2 ${lv=='NONE' ? 'active' : ''}">
                            <i class="bi bi-bell-slash"></i>
                            None
                          </button>
                        </form>
                      </li>

                      <li><hr class="dropdown-divider"></li>

                      <%-- UNSUBSCRIBE --%>
                      <li>
                        <form action="${ctx}/subscription/unsubscribe" method="post" class="m-0">
						  <input type="hidden" name="channelId" value="${c.channelId}" />
						  <input type="hidden" name="redirect" value="${ctx}/subscription" />
						  <button type="submit" class="dropdown-item d-flex align-items-center gap-2 text-danger">
						    <i class="bi bi-person-x"></i>
						    Unsubscribe
						  </button>
						</form>

                      </li>

                    </ul>
                  </div>
                </div>

              </div>
            </c:forEach>
          </c:otherwise>
        </c:choose>

      </div>
    </main>
  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

  <script>
    (function () {
      const sortLabel = document.getElementById('sortLabel');
      const items = document.querySelectorAll('#sortDropdown + .dropdown-menu .dropdown-item[data-sort]');

      function getSort() {
        const url = new URL(window.location.href);
        return (url.searchParams.get('sort') || 'relevant').toLowerCase();
      }

      function setLabel(sort) {
        if (sort === 'activity') sortLabel.textContent = 'New activity';
        else if (sort === 'az') sortLabel.textContent = 'A-Z';
        else sortLabel.textContent = 'Most relevant';
      }

      function setActive(sort) {
        items.forEach(a => a.classList.toggle('active', (a.getAttribute('data-sort') === sort)));
      }

      const current = getSort();
      setLabel(current);
      setActive(current);

      items.forEach(a => {
        a.addEventListener('click', function (e) {
          e.preventDefault();
          const sort = (a.getAttribute('data-sort') || 'relevant').toLowerCase();
          const url = new URL(window.location.href);
          url.searchParams.set('sort', sort);
          window.location.href = url.toString();
        });
      });
    })();
  </script>
</body>
</html>
