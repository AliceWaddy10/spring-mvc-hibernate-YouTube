<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title><c:out value="${video.title}"/></title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">

  <!-- ✅ Myanmar font -->
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+Myanmar:wght@400;600;700&display=swap" rel="stylesheet">

  <!-- Bootstrap -->
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet"/>

  <!-- Your global css -->
  <link href="${ctx}/resources/css/style.css" rel="stylesheet"/>

  <style>
  /* =========================
   ✅ PLAYER OVERLAY CONTROLS (Prev/Next + Autoplay toggle)
========================= */
.player-overlay-controls{
  position:absolute;
  top:10px;
  right:10px;
  display:flex;
  align-items:center;
  gap:10px;
  z-index:5;
  pointer-events:none; /* allow video clicks */
}
.player-overlay-controls > *{ pointer-events:auto; } /* but buttons clickable */

.poc-btn{
  width:40px;
  height:40px;
  border:none;
  border-radius:999px;
  background: rgba(255,255,255,0.92);
  display:inline-flex;
  align-items:center;
  justify-content:center;
  box-shadow: 0 8px 18px rgba(0,0,0,0.18);
  cursor:pointer;
}
.poc-btn:hover{ filter: brightness(0.98); }
.poc-btn:disabled{ opacity:.45; cursor:not-allowed; }

.autoplay-toggle{
  display:flex;
  align-items:center;
  gap:10px;
  background: rgba(255,255,255,0.92);
  padding:6px 10px;
  border-radius:999px;
  box-shadow: 0 8px 18px rgba(0,0,0,0.18);
}

.autoplay-pill{
  width:54px;
  height:30px;
  border-radius:999px;
  background:#bdbdbd;
  position:relative;
  border:none;
  cursor:pointer;
  padding:0;
}
.autoplay-pill .knob{
  width:26px;
  height:26px;
  border-radius:999px;
  background:#fff;
  position:absolute;
  top:2px;
  left:2px;
  display:flex;
  align-items:center;
  justify-content:center;
  transition: transform .18s ease;
}
.autoplay-pill.on{ background:#0f0f0f; }
.autoplay-pill.on .knob{ transform: translateX(24px); }
.autoplay-pill .knob i{ font-size:16px; color:#0f0f0f; }
.autoplay-pill.on .knob i{ color:#0f0f0f; }

@media (max-width: 520px){
  .autoplay-toggle .label{ display:none; }
}
  
    * { font-family: 'Roboto', 'Noto Sans Myanmar', 'Myanmar Text', Arial, sans-serif; }
    body { background:#f9f9f9; }

    /* ✅ Watch page: force single column layout */
    body.yt-watch-page .yt-layout{ grid-template-columns: 1fr !important; }

    /* ✅ Drawer sidebar (watch page only) */
    body.yt-watch-page #sidebar{
      position: fixed;
      top: 0; left: 0;
      width: 260px; min-width: 260px;
      height: 100vh;
      background: #fff;
      z-index: 2101;
      transform: translateX(-110%);
      transition: transform .2s ease;
      overflow-y: auto;
      box-shadow: 0 8px 24px rgba(0,0,0,0.18);
    }
    body.yt-watch-page.yt-drawer-open #sidebar{ transform: translateX(0); }

    .yt-backdrop{
      position: fixed;
      inset: 0;
      background: rgba(0,0,0,0.45);
      z-index: 2100;
      display: none;
    }
    body.yt-watch-page.yt-drawer-open .yt-backdrop{ display:block; }

    /* ✅ Ensure header stays above drawer/backdrop */
    .yt-header, .top-navbar, .navbar{
      position: sticky;
      top: 0;
      z-index: 2200;
    }

    .lock-scrollbar{
      overflow: hidden !important;
      position: fixed !important;
      width: 100% !important;
      left: 0 !important;
      right: 0 !important;
    }

    #sidebar .yt-side-link{
      display:flex;
      align-items:center;
      gap: 16px;
      padding: 10px 12px;
      margin: 2px 8px;
      border-radius: 12px;
      text-decoration:none;
      color:#0f0f0f;
    }
    #sidebar .yt-side-link:hover{ background:#f2f2f2; }
    #sidebar .yt-side-link i{
      width: 24px;
      text-align: center;
      font-size: 20px;
    }
    #sidebar .yt-nav-text{
      display:inline;
      visibility: visible;
      opacity: 1;
    }

    body.yt-sidebar-collapsed #sidebar{
      width: 72px;
      min-width: 72px;
    }
    body.yt-sidebar-collapsed #sidebar .yt-side-link{
      flex-direction: column;
      justify-content: center;
      gap: 4px;
      padding: 12px 0;
      margin: 2px 6px;
    }
    body.yt-sidebar-collapsed #sidebar .yt-nav-text{ display:none; }
    body.yt-sidebar-collapsed #sidebar .px-3{ display:none; }

    body.yt-watch-page.yt-drawer-open #sidebar{
      width: 260px !important;
      min-width: 260px !important;
    }
    body.yt-watch-page.yt-drawer-open #sidebar .yt-side-link{
      flex-direction: row !important;
      justify-content: flex-start !important;
      gap: 16px !important;
      padding: 10px 12px !important;
      margin: 2px 8px !important;
    }
    body.yt-watch-page.yt-drawer-open #sidebar .yt-nav-text{
      display:inline !important;
      visibility: visible !important;
      opacity: 1 !important;
    }
    body.yt-watch-page.yt-drawer-open #sidebar .px-3{ display:block !important; }

    body.yt-watch-page .yt-drawer-header{
      height: 56px;
      display:flex;
      align-items:center;
      gap:10px;
      padding: 0 12px;
      background:#fff;
      border-bottom: 1px solid #eee;
      position: sticky;
      top:0;
      z-index:3;
    }
    body.yt-watch-page .yt-drawer-header .yt-icon-btn{
      width:40px;
      height:40px;
      display:inline-flex;
      align-items:center;
      justify-content:center;
      border-radius:999px;
    }
    body.yt-watch-page .yt-drawer-header .yt-drawer-brand{
      display:inline-flex;
      align-items:center;
      gap:8px;
      color:inherit;
      text-decoration:none;
      font-weight:600;
      line-height:1;
    }

    .watch-page {
      max-width: 1600px;
      margin: 24px auto;
      padding: 0 24px;
      display: grid;
      grid-template-columns: minmax(0, 2.5fr) minmax(0, 1fr);
      gap: 24px;
    }

    .player-wrapper{
      position: relative;
      width: 100%;
      padding-top: 56.25%;
      background: #000;
      border-radius: 12px;
      overflow: hidden;
    }
    .player-wrapper video{
      position: absolute; inset: 0;
      width: 100%; height: 100%;
      display:block;
      background:#000;
    }

    .video-title{
      font-size: 18px;
      font-weight: 600;
      margin-top: 12px;
      margin-bottom: 10px;
    }

    .video-meta-row{
      display:flex;
      align-items:center;
      justify-content: space-between;
      gap: 14px;
      margin-bottom: 12px;
      flex-wrap: wrap;
    }

    .channel-info{ display:flex; align-items:center; gap:10px; min-width:0; }
    .channel-avatar-lg{
      width: 40px; height: 40px;
      border-radius: 999px;
      overflow:hidden;
      background:#e5e5e5;
      flex-shrink:0;
      display:flex;
      align-items:center;
      justify-content:center;
    }
    .channel-avatar-lg img{ width:100%; height:100%; object-fit:cover; display:block; }

    .channel-name{
      font-weight: 600;
      font-size: 14px;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
      max-width: 360px;
    }

    .video-stats{
      background:#f2f2f2;
      border-radius:12px;
      padding:12px;
      font-size:14px;
      margin-top: 10px;
    }
    .video-stats .stats-top{
      color:#606060;
      font-size:13px;
      margin-bottom:8px;
    }
    .video-stats .video-description{
      white-space: pre-wrap;
      color:#0f0f0f;
      font-size:14px;
    }

    .chips-row{ display:flex; gap:8px; align-items:center; margin-bottom:12px; flex-wrap:wrap; }
    .chip{ font-size:13px; padding:7px 12px; border-radius:999px; background:#f2f2f2; color:#0f0f0f; }
    .chip.active{ background:#0f0f0f; color:#fff; }

    .related-link{ text-decoration:none; color:inherit; display:block; }
    .related-card{ display:flex; gap:10px; margin-bottom:12px; }
    .related-thumb{
      width:168px; height:94px;
      border-radius:10px; overflow:hidden;
      background:#ddd; flex-shrink:0;
      position: relative;
    }
    .related-thumb img{ width:100%; height:100%; object-fit:cover; display:block; }
    .related-duration{
      position:absolute; right:6px; bottom:6px;
      background: rgba(0,0,0,0.8);
      color:#fff; font-size:12px;
      padding:2px 6px; border-radius:6px;
    }
    .related-info{ min-width:0; }
    .related-title{
      font-weight:500; font-size:13px; line-height:1.2;
      display:-webkit-box;
      -webkit-line-clamp:2;
      -webkit-box-orient:vertical;
      overflow:hidden;
    }
    .related-channel, .related-meta{ color:#606060; font-size:12px; margin-top:4px; }

    .subscribe-btn{
      border: none;
      border-radius: 999px;
      padding: 8px 16px;
      font-weight: 600;
      font-size: 13px;
      background: #0f0f0f;
      color:#fff;
      cursor: pointer;
      transition: filter .15s ease;
    }
    .subscribe-btn:hover{ filter: brightness(1.05); }
    .subscribe-btn.subscribed{ background: #efefef; color:#111; }

    /* Like / Dislike */
    .actions-row{ display:flex; align-items:center; gap:10px; flex-wrap:wrap; justify-content:flex-end; }
    .reaction-group{
      display:flex;
      align-items:center;
      border-radius: 999px;
      background:#efefef;
      overflow:hidden;
      border:1px solid #e2e2e2;
    }
    .react-btn{
      display:flex;
      align-items:center;
      gap:8px;
      padding:8px 14px;
      border:none;
      background:transparent;
      font-weight:600;
      font-size:13px;
      color:#0f0f0f;
      cursor:pointer;
      white-space:nowrap;
    }
    .react-btn:hover{ background:#e7e7e7; }
    .react-btn.active{ background:#0f0f0f; color:#fff; }
    .react-divider{ width:1px; height:22px; background:#d6d6d6; }
    .react-btn.active .bi{ color:#fff; }
    .react-btn:disabled{ opacity:.6; cursor:not-allowed; }

    /* SAVE button */
    #btnSaveVideo.btn-outline-secondary.active{
      background:#0f0f0f;
      border-color:#0f0f0f;
      color:#fff;
    }
    #btnSaveVideo.btn-outline-secondary.active .bi{ color:#fff; }

    /* ✅ 3-dot menu button */
    .more-btn{
      width: 40px;
      height: 40px;
      border-radius: 999px;
      display:inline-flex;
      align-items:center;
      justify-content:center;
    }

    /* ✅ Report modal */
    .report-option{
      display:flex;
      gap:10px;
      align-items:flex-start;
      padding:10px 10px;
      border-radius:10px;
      cursor:pointer;
    }
    .report-option:hover{ background:#f6f6f6; }
    .report-option input{ margin-top:4px; }

    .comment-box{
      background:#fff;
      border:1px solid #eee;
      border-radius:12px;
      padding:12px;
    }

    @media (max-width: 960px){
      .watch-page{ grid-template-columns: 1fr; }
    }
  </style>
</head>

<body class="yt-body yt-watch-page" data-ctx="${ctx}">

  <jsp:include page="include/header.jsp"/>

  <div class="yt-layout">
    <jsp:include page="include/sidebar.jsp"/>

    <div class="yt-backdrop" id="ytBackdrop" aria-hidden="true"></div>

    <main class="yt-main">
      <div class="watch-page">
      <c:if test="${videoBanned == true && isChannelOwner == true}">
  <div class="alert alert-danger d-flex flex-wrap justify-content-between align-items-center gap-2" style="margin-bottom:12px;">
    <div>
      <strong><i class="bi bi-slash-circle me-1"></i> This video is banned by Admin.</strong>
      <div class="small mt-1">
        Open <a href="${ctx}/messages" class="fw-semibold">Messages</a> to read the reason, or contact Admin.
      </div>
    </div>
    <a class="btn btn-light btn-sm" href="${ctx}${contactAdminLink}">
      <i class="bi bi-chat-dots me-1"></i> Contact Admin
    </a>
  </div>
</c:if>
      

        <!-- LEFT -->
        <div>
          <div class="player-wrapper">
            <video id="videoPlayer" controls preload="metadata" autoplay playsinline>
              <source src="${ctx}/video/stream?id=${video.id}" type="video/mp4">
              Your browser does not support the video tag.
            </video>
          </div>

          <div class="video-title"><c:out value="${video.title}"/></div>

          <div class="video-meta-row">
            <div class="channel-info">
              <a class="d-flex align-items-center gap-2 text-decoration-none text-dark"
                 href="${ctx}/channel?id=${video.channel.id}">
                <div class="channel-avatar-lg">
                  <c:choose>
                    <c:when test="${not empty video.channel and not empty video.channel.profilePath}">
                      <img src="${ctx}/media/${video.channel.profilePath}"
                           alt="Channel"
                           onerror="this.style.display='none';" />
                    </c:when>
                    <c:otherwise>
                      <span style="font-weight:700;">
                        <c:out value="${fn:substring(video.channel.name,0,1)}"/>
                      </span>
                    </c:otherwise>
                  </c:choose>
                </div>

                <div style="min-width:0;">
                  <div class="channel-name">
                    <c:out value="${video.channel.name}"/>
                  </div>
                </div>
              </a>
            </div>

            <!-- ACTIONS -->
            <div class="actions-row">

              <!-- ✅ 3 DOT MENU (Download / Clip / Report) -->
              <div class="dropdown">
                <button class="btn btn-light more-btn" type="button" data-bs-toggle="dropdown" aria-expanded="false"
                        aria-label="More actions">
                  <i class="bi bi-three-dots-vertical"></i>
                </button>

                <ul class="dropdown-menu dropdown-menu-end">

  <!-- ✅ Download -->
  <li>
    <a class="dropdown-item" href="${ctx}/video/download?id=${video.id}">
  <i class="bi bi-download me-2"></i>Download
</a>

  </li>

 <%--  <!-- ✅ Copy link -->
  <li>
    <a class="dropdown-item" href="#" onclick="event.preventDefault(); window.copyVideoLink(${video.id});">
      <i class="bi bi-link-45deg me-2"></i>Copy link
    </a>
  </li>

  <!-- ✅ Share -->
  <li>
    <a class="dropdown-item" href="#" onclick="event.preventDefault(); window.shareVideoLink(${video.id});">
      <i class="bi bi-share me-2"></i>Share
    </a>
  </li>

  <!-- ✅ Clip (optional keep) -->
  <li>
    <a class="dropdown-item" href="#" onclick="event.preventDefault(); alert('Clip not implemented');">
      <i class="bi bi-scissors me-2"></i>Clip
    </a>
  </li> --%>

  <!-- ✅ Report (hide for owner) -->
  <c:if test="${not isChannelOwner}">
    <li><hr class="dropdown-divider"></li>
    <li>
      <a class="dropdown-item text-danger" href="#"
         onclick="event.preventDefault(); openReportModal('VIDEO','${video.id}');">
        <i class="bi bi-flag me-2"></i>Report
      </a>
    </li>
  </c:if>

</ul>

              </div>

              <!-- ✅ SAVE BUTTON -->
              <button
                id="btnSaveVideo"
                type="button"
                class="btn btn-outline-secondary rounded-pill px-3 fw-semibold ${saved ? 'active' : ''}"
                data-video-id="${video.id}"
                data-saved="${saved ? '1' : '0'}"
                aria-label="Save video">
                <i id="saveIcon" class="bi ${saved ? 'bi-bookmark-check-fill' : 'bi-bookmark'} me-1"></i>
                <span id="saveText">
                  <c:choose>
                    <c:when test="${saved}">Saved</c:when>
                    <c:otherwise>Save</c:otherwise>
                  </c:choose>
                </span>
              </button>

              <!-- ✅ LIKE count only -->
              <div class="reaction-group" aria-label="Video reactions">
                <button id="likeBtn"
                        type="button"
                        class="react-btn ${myReaction == true ? 'active' : ''}"
                        data-video-id="${video.id}">
                  <i class="bi bi-hand-thumbs-up"></i>
                  <span class="reaction-count" id="likeCount" data-count="${likeCount}">
                    <c:out value="${likeCount}"/>
                  </span>
                </button>

                <div class="react-divider"></div>

                <button id="dislikeBtn"
                        type="button"
                        class="react-btn ${myReaction == false ? 'active' : ''}"
                        data-video-id="${video.id}">
                  <i class="bi bi-hand-thumbs-down"></i>
                </button>
              </div>

              <!-- SUBSCRIBE / UNSUBSCRIBE -->
              <c:choose>
                <c:when test="${isChannelOwner}">
                  <button type="button" class="subscribe-btn subscribed" disabled>Your channel</button>
                </c:when>
                <c:otherwise>
                  <button id="subscribeBtn"
                          type="button"
                          class="subscribe-btn ${isSubscribed ? 'subscribed' : ''}"
                          data-channel-id="${video.channel.id}">
                    <c:choose>
                      <c:when test="${isSubscribed}">Subscribed</c:when>
                      <c:otherwise>Subscribe</c:otherwise>
                    </c:choose>
                  </button>
                </c:otherwise>
              </c:choose>
            </div>
          </div>

          <!-- Video stats & description -->
          <div class="video-stats">
            <div class="stats-top">
              <span class="view-count" data-views="${video.view}">
                <c:out value="${video.view}"/>
              </span> views •
              <span class="time-ago" data-created="${video.createdAt}">
                <c:out value="${video.createdAt}"/>
              </span>
            </div>
            <div class="video-description">
              <c:out value="${video.description}"/>
            </div>
          </div>

          <!-- ✅ COMMENTS SECTION -->
          <div class="mt-4 comment-box">

            <div class="d-flex align-items-center justify-content-between mb-3">
              <h5 class="fw-bold mb-0">
                <c:out value="${fn:length(comments)}"/> Comments
              </h5>
            </div>

            <!-- ADD COMMENT (only if channel selected) -->
            <c:if test="${not empty sessionScope.currentChannelId}">
              <form action="${ctx}/comment/add" method="post" class="mb-4">
                <input type="hidden" name="videoId" value="${video.id}" />
                <input type="hidden" name="returnUrl" value="/video/watch?id=${video.id}" />

                <textarea name="comment"
                          class="form-control mb-2"
                          rows="2"
                          maxlength="200"
                          placeholder="Add a comment..."
                          required></textarea>

                <button class="btn btn-dark btn-sm rounded-pill px-3">Comment</button>
              </form>
            </c:if>

            <!-- ✅ FIX: loginuser -> loginUser -->
            <c:if test="${empty sessionScope.currentChannelId and not empty sessionScope.loginUser}">
              <div class="alert alert-warning py-2 small">
                Please select a channel before commenting.
              </div>
            </c:if>

            <!-- LIST COMMENTS -->
            <c:choose>
              <c:when test="${empty comments}">
                <div class="text-muted small">No comments yet.</div>
              </c:when>

              <c:otherwise>
                <c:forEach var="cm" items="${comments}">
                  <c:set var="c" value="${cm}" scope="request" />
                  <jsp:include page="include/comment-item.jsp">
                    <jsp:param name="level" value="0" />
                    <jsp:param name="videoId" value="${video.id}" />
                  </jsp:include>
                </c:forEach>
              </c:otherwise>
            </c:choose>

          </div>
          <!-- ✅ END COMMENTS -->

        </div>

        <!-- RIGHT -->
        <div>
          <div class="chips-row">
            <div class="chip active">Related video</div>
          </div>

          <c:choose>
            <c:when test="${empty relatedVideos}">
              <div class="text-muted small">No related videos.</div>
            </c:when>

            <c:otherwise>
              <c:forEach var="rv" items="${relatedVideos}">
                <a class="related-link" href="${ctx}/video/watch?id=${rv.id}">
                  <div class="related-card">
                    <div class="related-thumb">
                      <c:choose>
                        <c:when test="${not empty rv.thumbnailPath}">
                          <img src="${ctx}/media/${rv.thumbnailPath}"
                               alt="<c:out value='${rv.title}'/>"
                               onerror="this.style.display='none';" />
                        </c:when>
                        <c:otherwise>
                          <span></span>
                        </c:otherwise>
                      </c:choose>
                      <div class="related-duration" data-duration="${rv.durationSeconds}">0:00</div>
                    </div>

                    <div class="related-info">
                      <div class="related-title"><c:out value="${rv.title}"/></div>

                      <div class="related-channel">
                        <c:out value="${rv.channel.name}"/>
                      </div>

                      <div class="related-meta">
                        <span class="view-count" data-views="${rv.view}">
                          <c:out value="${rv.view}"/>
                        </span> views •
                        <span class="time-ago" data-created="${rv.createdAt}">
                          <c:out value="${rv.createdAt}"/>
                        </span>
                      </div>
                    </div>
                  </div>
                </a>
              </c:forEach>
            </c:otherwise>
          </c:choose>
        </div>

      </div>
    </main>
  </div>

  <!-- ✅ REPORT MODAL (2 STEP like screenshot) -->
  <div class="modal fade" id="reportModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
      <div class="modal-content">

        <div class="modal-header">
          <h5 class="modal-title">Report</h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
        </div>

        <div class="modal-body">
          <input type="hidden" id="reportTargetType">
          <input type="hidden" id="reportTargetId">

          <!-- STEP 1 -->
          <div id="reportStep1">
            <div class="fw-semibold mb-2">What's going on?</div>
            <div class="text-muted small mb-3">
              We'll check all Community Guidelines, so don't worry about making the perfect choice.
            </div>

            <label class="report-option w-100">
              <input type="radio" name="reportReason" value="Sexual content">
              <div>Sexual content</div>
            </label>

            <label class="report-option w-100">
              <input type="radio" name="reportReason" value="Violent or repulsive content">
              <div>Violent or repulsive content</div>
            </label>

            <label class="report-option w-100">
              <input type="radio" name="reportReason" value="Hateful or abusive content">
              <div>Hateful or abusive content</div>
            </label>

            <label class="report-option w-100">
              <input type="radio" name="reportReason" value="Harassment or bullying">
              <div>Harassment or bullying</div>
            </label>

            <label class="report-option w-100">
              <input type="radio" name="reportReason" value="Harmful or dangerous acts">
              <div>Harmful or dangerous acts</div>
            </label>

            <label class="report-option w-100">
              <input type="radio" name="reportReason" value="Suicide, self-harm, or eating disorders">
              <div>Suicide, self-harm, or eating disorders</div>
            </label>
          </div>

          <!-- STEP 2 -->
          <div id="reportStep2" class="d-none">
            <div class="fw-semibold mb-1">Want to tell us more? <span class="fw-normal">It's optional</span></div>
            <div class="text-muted small mb-3">
              Sharing a few details can help us understand the issue. Please don't include personal info.
            </div>

            <textarea id="reportDetails" class="form-control" rows="6"
                      placeholder="Add details..."></textarea>
          </div>

          <div class="alert alert-danger mt-3 d-none" id="reportError"></div>
          <div class="alert alert-success mt-3 d-none" id="reportSuccess"></div>
        </div>

        <div class="modal-footer">
          <button type="button" class="btn btn-light" id="btnReportBack" style="display:none;">Back</button>
          <button type="button" class="btn btn-light" data-bs-dismiss="modal" id="btnReportCancel">Cancel</button>
          <button type="button" class="btn btn-primary" id="btnSubmitReport" disabled>Next</button>
        </div>

      </div>
    </div>
  </div>

  <!-- ✅ IMPORTANT: load Bootstrap first, then video-watch.js -->
  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
  <script src="${ctx}/resources/js/video-watch.js"></script>

</body>
</html>
