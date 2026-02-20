/* video-watch.js
 * ✅ Format views + duration + timeago + like count
 * ✅ COPY LINK / SHARE LINK (GLOBAL)
 * ✅ LIKE/DISLIKE AJAX
 * ✅ SUBSCRIBE AJAX
 * ✅ DRAWER OPEN/CLOSE
 * ✅ SAVE/UNSAVE AJAX
 * ✅ REPORT MODAL (2-step) + SUBMIT AJAX
 *
 * IMPORTANT:
 * This is a static JS file. Do NOT use ${ctx} inside.
 * In video-watch.jsp, set: <body data-ctx="${ctx}">
 */

function getCtx() {
  return (document.body && document.body.dataset && document.body.dataset.ctx)
    ? document.body.dataset.ctx
    : "";
}

/* =========================
   ✅ Helpers
========================= */
function formatCount(n) {
  n = parseInt(n || "0", 10);
  if (isNaN(n) || n < 0) n = 0;
  if (n < 1000) return String(n);

  const units = ["K", "M", "B", "T"];
  let unitIndex = -1;
  let val = n;

  while (val >= 1000 && unitIndex < units.length - 1) {
    val = val / 1000;
    unitIndex++;
  }

  const rounded = val >= 10 ? Math.round(val) : Math.round(val * 10) / 10;
  return String(rounded).replace(/\.0$/, "") + units[unitIndex];
}

function formatDuration(sec) {
  sec = parseInt(sec || "0", 10);
  if (isNaN(sec) || sec < 0) sec = 0;

  const h = Math.floor(sec / 3600);
  const m = Math.floor((sec % 3600) / 60);
  const s = sec % 60;

  if (h > 0) return h + ":" + String(m).padStart(2, "0") + ":" + String(s).padStart(2, "0");
  return String(m).padStart(2, "0") + ":" + String(s).padStart(2, "0");
}

// 2026-02-04T10:22:33.123456 -> 2026-02-04T10:22:33.123
function normalizeLocalDateTime(str) {
  if (!str) return null;
  let s = String(str).trim();
  s = s.replace(/(\.\d{3})\d+$/, "$1");
  s = s.replace(/\.(\d)$/, ".$100");
  s = s.replace(/\.(\d{2})$/, ".$10");
  return s;
}

function timeAgoFromDate(date) {
  const now = new Date();
  const diffSec = Math.round((date - now) / 1000);
  const rtf = new Intl.RelativeTimeFormat("en", { numeric: "auto" });

  const abs = Math.abs(diffSec);
  if (abs < 60) return rtf.format(diffSec, "second");

  const diffMin = Math.round(diffSec / 60);
  if (Math.abs(diffMin) < 60) return rtf.format(diffMin, "minute");

  const diffHr = Math.round(diffMin / 60);
  if (Math.abs(diffHr) < 24) return rtf.format(diffHr, "hour");

  const diffDay = Math.round(diffHr / 24);
  if (Math.abs(diffDay) < 7) return rtf.format(diffDay, "day");

  const diffWeek = Math.round(diffDay / 7);
  if (Math.abs(diffWeek) < 4) return rtf.format(diffWeek, "week");

  const diffMonth = Math.round(diffDay / 30);
  if (Math.abs(diffMonth) < 12) return rtf.format(diffMonth, "month");

  const diffYear = Math.round(diffDay / 365);
  return rtf.format(diffYear, "year");
}

/* =========================
   ✅ COPY LINK / SHARE LINK (GLOBAL)
   called from JSP onclick:
   window.copyVideoLink(123)
   window.shareVideoLink(123)
========================= */

function miniToast(msg) {
  let box = document.getElementById("miniToastBox");
  if (!box) {
    box = document.createElement("div");
    box.id = "miniToastBox";
    box.style.position = "fixed";
    box.style.left = "50%";
    box.style.bottom = "22px";
    box.style.transform = "translateX(-50%)";
    box.style.zIndex = "99999";
    document.body.appendChild(box);
  }

  const t = document.createElement("div");
  t.textContent = msg;
  t.style.background = "rgba(15,15,15,.92)";
  t.style.color = "#fff";
  t.style.padding = "10px 14px";
  t.style.borderRadius = "12px";
  t.style.fontSize = "14px";
  t.style.boxShadow = "0 8px 24px rgba(0,0,0,.25)";
  t.style.marginTop = "8px";
  t.style.maxWidth = "85vw";
  t.style.textAlign = "center";
  box.appendChild(t);

  setTimeout(() => {
    t.style.opacity = "0";
    t.style.transition = "opacity .25s ease";
    setTimeout(() => t.remove(), 300);
  }, 1200);
}

function buildVideoLink(videoId) {
  const ctx = getCtx();
  return window.location.origin + ctx + "/video/watch?id=" + encodeURIComponent(videoId);
}

function fallbackCopy(text) {
  const ta = document.createElement("textarea");
  ta.value = text;
  ta.setAttribute("readonly", "");
  ta.style.position = "fixed";
  ta.style.left = "-9999px";
  document.body.appendChild(ta);
  ta.select();

  try {
    document.execCommand("copy");
    miniToast("Copied link");
  } catch (e) {
    window.prompt("Copy this link:", text);
  }

  document.body.removeChild(ta);
}

window.copyVideoLink = function (videoId) {
  const url = buildVideoLink(videoId);

  if (navigator.clipboard && navigator.clipboard.writeText) {
    navigator.clipboard.writeText(url)
      .then(() => miniToast("Copied link"))
      .catch(() => fallbackCopy(url));
  } else {
    fallbackCopy(url);
  }
};

window.shareVideoLink = async function (videoId) {
  const url = buildVideoLink(videoId);

  // desktop browsers usually don't support navigator.share -> fallback to copy
  if (navigator.share) {
    try {
      await navigator.share({ title: document.title || "Video", url: url });
      return;
    } catch (e) {
      // user canceled -> fallback
    }
  }
  window.copyVideoLink(videoId);
};

/* =========================
   ✅ UI formatting on load
========================= */
document.addEventListener("DOMContentLoaded", function () {
  // views
  document.querySelectorAll("[data-views]").forEach(el => {
    el.textContent = formatCount(el.dataset.views);
  });

  // like count text
  const likeCountEl = document.getElementById("likeCount");
  if (likeCountEl && likeCountEl.dataset.count != null) {
    likeCountEl.textContent = formatCount(likeCountEl.dataset.count);
  }

  // related durations
  document.querySelectorAll(".related-duration[data-duration]").forEach(el => {
    el.textContent = formatDuration(el.dataset.duration);
  });

  // time ago
  document.querySelectorAll(".time-ago[data-created]").forEach(el => {
    const raw = el.dataset.created;
    const normalized = normalizeLocalDateTime(raw);
    const d = new Date(normalized);
    if (isNaN(d.getTime())) {
      el.textContent = raw;
      return;
    }
    el.textContent = timeAgoFromDate(d);
  });
});

/* =========================
   ✅ LIKE / DISLIKE AJAX
========================= */
document.addEventListener("DOMContentLoaded", function () {
  const likeBtn = document.getElementById("likeBtn");
  const dislikeBtn = document.getElementById("dislikeBtn");
  const likeCountEl = document.getElementById("likeCount");

  if (!likeBtn || !dislikeBtn) return;

  let busy = false;

  function setBusy(v) {
    busy = v;
    likeBtn.disabled = v;
    dislikeBtn.disabled = v;
  }

  function setReactionUI(myReaction) {
    likeBtn.classList.toggle("active", myReaction === true || myReaction === "like");
    dislikeBtn.classList.toggle("active", myReaction === false || myReaction === "dislike");
  }

  function updateLikeCount(likes) {
    if (!likeCountEl) return;
    likeCountEl.dataset.count = likes;
    likeCountEl.textContent = formatCount(likes);
  }

  function sendReaction(kind) {
    if (busy) return;
    setBusy(true);

    const videoId = likeBtn.dataset.videoId;
    if (!videoId) { setBusy(false); return; }

    fetch(getCtx() + "/video/reaction/toggle-json", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: "videoId=" + encodeURIComponent(videoId) + "&reaction=" + encodeURIComponent(kind)
    })
      .then(r => r.json())
      .then(data => {
        if (data.status === "login") {
          window.location.href = getCtx() + "/login";
          return;
        }
        if (data.status !== "ok") {
          alert("Something went wrong.");
          return;
        }
        updateLikeCount(data.likeCount);
        setReactionUI(data.myReaction);
      })
      .catch(err => console.error(err))
      .finally(() => setBusy(false));
  }

  likeBtn.addEventListener("click", () => sendReaction("like"));
  dislikeBtn.addEventListener("click", () => sendReaction("dislike"));
});

/* =========================
   ✅ SUBSCRIBE / UNSUBSCRIBE AJAX
========================= */
document.addEventListener("DOMContentLoaded", function () {
  const btn = document.getElementById("subscribeBtn");
  if (!btn) return;

  let busy = false;

  function setSubscribedUI(subscribed) {
    if (subscribed) {
      btn.classList.add("subscribed");
      btn.textContent = "Subscribed";
    } else {
      btn.classList.remove("subscribed");
      btn.textContent = "Subscribe";
    }
  }

  btn.addEventListener("click", function () {
    if (busy) return;
    busy = true;
    btn.disabled = true;

    const channelId = btn.dataset.channelId;
    if (!channelId) { btn.disabled = false; busy = false; return; }

    fetch(getCtx() + "/subscription/toggle-json", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: "channelId=" + encodeURIComponent(channelId)
    })
      .then(r => r.json())
      .then(data => {
        if (data.status === "login") { window.location.href = getCtx() + "/login"; return; }
        if (data.status === "not_found") { alert("Channel not found"); return; }
        if (data.status === "owner") { alert("You cannot subscribe to your own channel"); return; }

        setSubscribedUI(data.subscribed === true);

        if (typeof window.refreshSidebarSubscriptions === "function") {
          window.refreshSidebarSubscriptions();
        }
      })
      .catch(err => console.error(err))
      .finally(() => {
        btn.disabled = false;
        busy = false;
      });
  });
});

/* =========================
   ✅ DRAWER OPEN/CLOSE
========================= */
(function () {
  const body = document.body;
  const backdrop = document.getElementById("ytBackdrop");
  const sidebarEl = document.getElementById("sidebar");

  const btn =
    document.getElementById("btnSidebar") ||
    document.getElementById("ytMenuBtn") ||
    document.getElementById("sidebarToggle") ||
    document.getElementById("menuToggle") ||
    document.querySelector("[data-yt-drawer-toggle]") ||
    document.querySelector(".yt-menu-btn");

  if (!btn || !sidebarEl || !backdrop) return;

  function lockScroll() {
    const y = window.scrollY || 0;
    body.dataset.scrollY = String(y);
    body.classList.add("lock-scrollbar");
    body.style.top = `-${y}px`;
  }

  function unlockScroll() {
    const y = parseInt(body.dataset.scrollY || "0", 10);
    body.classList.remove("lock-scrollbar");
    body.style.top = "";
    delete body.dataset.scrollY;
    window.scrollTo(0, y);
  }

  function ensureDrawerHeader() {
    if (sidebarEl.querySelector(".yt-drawer-header")) return;

    const h = document.createElement("div");
    h.className = "yt-drawer-header";
    h.innerHTML =
      '<button type="button" class="btn yt-icon-btn yt-drawer-toggle" aria-label="Toggle menu">' +
      '<i class="bi bi-list fs-4"></i>' +
      "</button>" +
      '<a class="yt-drawer-brand" href="' + getCtx() + '/">' +
      '<span class="yt-logo d-inline-flex align-items-center justify-content-center rounded">' +
      '<i class="bi bi-play-fill"></i>' +
      "</span>" +
      "<span>YouTube</span>" +
      "</a>";

    sidebarEl.prepend(h);

    h.querySelector(".yt-drawer-toggle").addEventListener("click", function () {
      if (body.classList.contains("yt-drawer-open")) closeDrawer();
      else openDrawer();
    });
  }

  function openDrawer() {
    ensureDrawerHeader();

    body.classList.remove("yt-sidebar-collapsed");
    try { localStorage.removeItem("yt_sidebar_collapsed"); } catch (e) {}

    sidebarEl.classList.remove("collapsed", "is-collapsed", "mini", "compact");
    sidebarEl.style.width = "260px";
    sidebarEl.style.minWidth = "260px";

    body.classList.add("yt-drawer-open");
    backdrop.style.display = "block";
    backdrop.setAttribute("aria-hidden", "false");
    lockScroll();
  }

  function closeDrawer() {
    body.classList.remove("yt-drawer-open");
    backdrop.style.display = "none";
    backdrop.setAttribute("aria-hidden", "true");
    unlockScroll();
  }

  btn.addEventListener("click", function (e) {
    e.preventDefault();
    e.stopPropagation();
    if (body.classList.contains("yt-drawer-open")) closeDrawer();
    else openDrawer();
  });

  backdrop.addEventListener("click", closeDrawer);

  document.addEventListener("keydown", function (e) {
    if (e.key === "Escape" && body.classList.contains("yt-drawer-open")) closeDrawer();
  });

  sidebarEl.addEventListener("click", function (e) {
    const a = e.target.closest("a");
    if (a) closeDrawer();
  });

  ensureDrawerHeader();
})();

/* =========================
   ✅ SAVE / UNSAVE AJAX
   POST /saved/toggle
========================= */
document.addEventListener("DOMContentLoaded", function () {
  const btn = document.getElementById("btnSaveVideo") || document.getElementById("saveBtn");
  if (!btn) return;

  let busy = false;

  function setUI(saved) {
    btn.dataset.saved = saved ? "1" : "0";
    btn.classList.toggle("active", saved);

    const icon = document.getElementById("saveIcon") || btn.querySelector("i");
    const text = document.getElementById("saveText") || document.getElementById("saveBtnText");

    if (icon) {
      const savedIcon = icon.id === "saveIcon" ? "bi-bookmark-check-fill" : "bi-bookmark-fill";
      const unsavedIcon = "bi-bookmark";
      icon.className = "bi " + (saved ? savedIcon : unsavedIcon) + " me-1";
    }
    if (text) text.textContent = saved ? "Saved" : "Save";
  }

  setUI(btn.dataset.saved === "1");

  btn.addEventListener("click", function () {
    if (busy) return;
    busy = true;
    btn.disabled = true;

    const videoId = btn.dataset.videoId;
    if (!videoId) { btn.disabled = false; busy = false; return; }

    fetch(getCtx() + "/saved/toggle", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: "videoId=" + encodeURIComponent(videoId)
    })
      .then(async (r) => {
        if (r.status === 401 || r.status === 403) {
          window.location.href = getCtx() + "/login";
          return null;
        }
        return r.json();
      })
      .then(data => {
        if (!data) return;
        if (data.status !== "ok") {
          alert(data.message || "Save failed");
          return;
        }
        setUI(data.saved === true);
      })
      .catch(err => console.error(err))
      .finally(() => {
        btn.disabled = false;
        busy = false;
      });
  });
});

/* =========================
   ✅ REPORT MODAL (2 STEP) + SUBMIT AJAX
   POST /report/create
========================= */
window.openReportModal = function (type, id) {
  const modalEl = document.getElementById("reportModal");
  if (!modalEl) return;

  const err = document.getElementById("reportError");
  const ok = document.getElementById("reportSuccess");
  if (err) { err.classList.add("d-none"); err.textContent = ""; }
  if (ok) { ok.classList.add("d-none"); ok.textContent = ""; }

  document.querySelectorAll('input[name="reportReason"]').forEach(r => r.checked = false);
  const details = document.getElementById("reportDetails");
  if (details) details.value = "";

  const tt = document.getElementById("reportTargetType");
  const ti = document.getElementById("reportTargetId");
  if (tt) tt.value = type;
  if (ti) ti.value = id;

  const step1 = document.getElementById("reportStep1");
  const step2 = document.getElementById("reportStep2");
  const backBtn = document.getElementById("btnReportBack");
  const submitBtn = document.getElementById("btnSubmitReport");

  if (step1) step1.classList.remove("d-none");
  if (step2) step2.classList.add("d-none");
  if (backBtn) backBtn.style.display = "none";
  if (submitBtn) {
    submitBtn.textContent = "Next";
    submitBtn.disabled = true;
  }

  if (window.bootstrap && typeof window.bootstrap.Modal === "function") {
    const m = window.bootstrap.Modal.getOrCreateInstance(modalEl);
    m.show();
  } else {
    alert("Bootstrap not loaded.");
  }
};

document.addEventListener("DOMContentLoaded", function () {
  const submitBtn = document.getElementById("btnSubmitReport");
  if (!submitBtn) return;

  const backBtn = document.getElementById("btnReportBack");
  const step1 = document.getElementById("reportStep1");
  const step2 = document.getElementById("reportStep2");

  let busy = false;

  document.querySelectorAll('input[name="reportReason"]').forEach(r => {
    r.addEventListener("change", function () {
      submitBtn.disabled = false;
    });
  });

  if (backBtn) {
    backBtn.addEventListener("click", function () {
      const err = document.getElementById("reportError");
      const ok = document.getElementById("reportSuccess");
      if (err) { err.classList.add("d-none"); err.textContent = ""; }
      if (ok) { ok.classList.add("d-none"); ok.textContent = ""; }

      if (step2) step2.classList.add("d-none");
      if (step1) step1.classList.remove("d-none");

      backBtn.style.display = "none";
      submitBtn.textContent = "Next";

      const selected = document.querySelector('input[name="reportReason"]:checked');
      submitBtn.disabled = !selected;
    });
  }

  submitBtn.addEventListener("click", async function () {
    if (busy) return;
    busy = true;
    submitBtn.disabled = true;

    const type = (document.getElementById("reportTargetType") || {}).value || "";
    const id = (document.getElementById("reportTargetId") || {}).value || "";

    const selected = document.querySelector('input[name="reportReason"]:checked');
    const reason = selected ? selected.value : "";
    const details = (document.getElementById("reportDetails") || {}).value || "";

    const err = document.getElementById("reportError");
    const ok = document.getElementById("reportSuccess");
    if (err) { err.classList.add("d-none"); err.textContent = ""; }
    if (ok) { ok.classList.add("d-none"); ok.textContent = ""; }

    if (step1 && !step1.classList.contains("d-none")) {
      if (!reason) {
        if (err) { err.textContent = "Please select a reason."; err.classList.remove("d-none"); }
        submitBtn.disabled = false;
        busy = false;
        return;
      }

      step1.classList.add("d-none");
      if (step2) step2.classList.remove("d-none");
      if (backBtn) backBtn.style.display = "";
      submitBtn.textContent = "Report";
      submitBtn.disabled = false;
      busy = false;
      return;
    }

    if (!reason) {
      if (err) { err.textContent = "Please select a reason."; err.classList.remove("d-none"); }
      submitBtn.disabled = false;
      busy = false;
      return;
    }

    try {
      const form = new URLSearchParams();
      form.append("targetType", type);
      form.append("targetId", id);
      form.append("reason", reason);
      form.append("details", details);

      const res = await fetch(getCtx() + "/report/create", {
        method: "POST",
        headers: { "Content-Type": "application/x-www-form-urlencoded" },
        body: form.toString()
      });

      if (res.status === 401) {
        window.location.href = getCtx() + "/login";
        return;
      }

      const data = await res.json().catch(() => ({ ok: false, message: "Server error" }));

      if (!res.ok || !data.ok) {
        if (err) { err.textContent = data.message || "Failed to report"; err.classList.remove("d-none"); }
        return;
      }

      if (ok) { ok.textContent = data.message || "Reported successfully"; ok.classList.remove("d-none"); }

      setTimeout(() => {
        const modalEl = document.getElementById("reportModal");
        if (modalEl && window.bootstrap) {
          const m = window.bootstrap.Modal.getOrCreateInstance(modalEl);
          m.hide();
        }
      }, 900);

    } catch (e) {
      console.error(e);
      if (err) { err.textContent = "Network error"; err.classList.remove("d-none"); }
    } finally {
      submitBtn.disabled = false;
      busy = false;
    }
  });
});

/* =========================
   ✅ COMMENT 3-DOT MENU HELPERS
   Used by /WEB-INF/views/include/comment-item.jsp
========================= */
window.toggleCommentEdit = function (commentId) {
  const editForm = document.getElementById("editForm_" + commentId);
  if (!editForm) return;

  // close reply form if open (optional)
  const replyForm = document.getElementById("replyForm_" + commentId);
  if (replyForm) replyForm.style.display = "none";

  // toggle edit form
  editForm.style.display =
    (editForm.style.display === "none" || !editForm.style.display)
      ? "block"
      : "none";

  // focus textarea when opened
  if (editForm.style.display === "block") {
    const ta = editForm.querySelector("textarea");
    if (ta) {
      ta.focus();
      const len = ta.value.length;
      try { ta.setSelectionRange(len, len); } catch (e) {}
    }
  }
};
/* =========================
   ✅ REPLIES DROPDOWN (YouTube style)
========================= */
window.toggleReplies = function (commentId) {
  const wrap = document.getElementById("repliesWrap_" + commentId);
  const icon = document.getElementById("replyIcon_" + commentId);
  if (!wrap) return;

  const isOpen = wrap.style.display === "block";
  wrap.style.display = isOpen ? "none" : "block";

  // change arrow
  if (icon) {
    icon.innerHTML = isOpen
      ? '<i class="bi bi-chevron-down"></i>'
      : '<i class="bi bi-chevron-up"></i>';
  }
};

