<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title><c:out value="${video.title}"/></title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">

  <!-- Player icons -->
  <link rel="stylesheet"
        href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

  <style>
    * { margin:0; padding:0; box-sizing:border-box; font-family:'Roboto', Arial, sans-serif; }
    body { background-color:#f9f9f9; }

    .watch-page{
      max-width: 1200px;
      margin: 24px auto;
      padding: 0 24px;
      display: grid;
      grid-template-columns: minmax(0, 1fr);
      gap: 16px;
    }

    .player-wrapper{
      position: relative;
      width: 100%;
      aspect-ratio: 16 / 9;
      background-color: #000;
      border-radius: 12px;
      overflow: hidden;
    }

    .player-wrapper video{
      width: 100%;
      height: 100%;
      display: block;
      background-color:#000;
    }

    .custom-controls{
      position:absolute;
      left:0; right:0; bottom:0;
      padding: 8px 12px;
      background: linear-gradient(to top, rgba(0,0,0,0.7), transparent);
      display:flex;
      align-items:center;
      gap:8px;
    }

    .control-btn, .control-btn-link{
      width:32px; height:32px;
      border-radius:50%;
      background-color: rgba(0,0,0,0.8);
      border:none;
      color:#fff;
      display:inline-flex;
      align-items:center;
      justify-content:center;
      cursor:pointer;
      text-decoration:none;
      flex-shrink:0;
    }

    .control-btn i, .control-btn-link i{ font-size:14px; }
    .control-btn:hover, .control-btn-link:hover{ background-color: rgba(0,0,0,1); }

    .time-display{
      color:#fff;
      font-size:12px;
      margin-left:4px;
      margin-right:8px;
      white-space:nowrap;
    }

    .seek-bar{
      flex:1;
      -webkit-appearance:none;
      appearance:none;
      height:4px;
      border-radius:2px;
      background: rgba(255,255,255,0.3);
      outline:none;
    }

    .seek-bar::-webkit-slider-thumb,
    .seek-bar::-moz-range-thumb{
      width:10px; height:10px;
      border-radius:50%;
      background:#ff0000;
      cursor:pointer;
    }

    .volume-wrapper{
      display:flex;
      align-items:center;
      position:relative;
    }

    .volume-slider{
      width:80px;
      -webkit-appearance:none;
      appearance:none;
      height:4px;
      border-radius:2px;
      background: rgba(255,255,255,0.3);
      outline:none;
      margin-left:6px;
      display:none;
    }

    .volume-wrapper:hover .volume-slider{ display:block; }

    .volume-slider::-webkit-slider-thumb,
    .volume-slider::-moz-range-thumb{
      width:10px; height:10px;
      border-radius:50%;
      background:#ffffff;
      cursor:pointer;
    }

    .autoplay-toggle{
      position:absolute;
      top:12px;
      right:12px;
      width:40px;
      height:15px;
      border-radius:12px;
      background-color: rgba(255,255,255,0.3);
      display:flex;
      align-items:center;
      padding:0 3px;
      cursor:pointer;
      transition: background-color 0.2s ease;
    }

    .autoplay-toggle .autoplay-knob{
      width:20px; height:20px;
      border-radius:50%;
      background-color:#fff;
      display:flex;
      align-items:center;
      justify-content:center;
      box-shadow:0 1px 3px rgba(0,0,0,0.4);
      transition: transform 0.2s ease;
    }

    .autoplay-toggle .autoplay-knob i{
      font-size:11px;
      color:#000;
      margin-left:1px;
    }

    .autoplay-toggle.on{ background-color: rgb(175 169 169 / 90%); }
    .autoplay-toggle.on .autoplay-knob{ transform: translateX(18px); }

    .video-title{
      font-size:18px;
      font-weight:500;
      margin-top:12px;
      margin-bottom:8px;
    }

    .meta-line{
      color:#606060;
      font-size:13px;
      margin-bottom:12px;
    }

    .thumb-row{
      display:flex;
      gap:12px;
      align-items:flex-start;
      margin-top: 8px;
    }

    .thumb-row img{
      width:200px;
      border-radius:10px;
      border:1px solid #ddd;
      background:#fff;
    }
  </style>
</head>

<body>

  <jsp:include page="include/header.jsp"/>

  <div class="watch-page">

    <div class="player-wrapper">
      <video id="videoPlayer" autoplay>
        <source src="${pageContext.request.contextPath}/video/stream?id=${video.id}" type="video/mp4">
        Your browser does not support the video tag.
      </video>

      <!-- Autoplay toggle (UI only for now) -->
      <div class="autoplay-toggle on" id="autoplayToggle" title="Autoplay next video">
        <div class="autoplay-knob">
          <i class="fa-solid fa-play"></i>
        </div>
      </div>

      <div class="custom-controls">
        <!-- Play / Pause -->
        <button type="button" class="control-btn" id="playPauseBtn">
          <i class="fa-solid fa-pause"></i>
        </button>

        <span class="time-display" id="timeDisplay">0:00 / 0:00</span>
        <input type="range" id="seekBar" class="seek-bar" min="0" value="0">

        <!-- Volume -->
        <div class="volume-wrapper">
          <button type="button" class="control-btn" id="muteBtn">
            <i class="fa-solid fa-volume-high"></i>
          </button>
          <input type="range" id="volumeSlider" class="volume-slider"
                 min="0" max="1" step="0.05" value="1">
        </div>

        <!-- PiP -->
        <button type="button" class="control-btn" id="pipBtn" title="Picture in picture">
          <i class="fa-solid fa-square-arrow-up-right"></i>
        </button>

        <!-- Fullscreen -->
        <button type="button" class="control-btn" id="fullscreenBtn">
          <i class="fa-solid fa-expand"></i>
        </button>
      </div>
    </div>

    <div>
      <div class="video-title"><c:out value="${video.title}"/></div>

      <div class="meta-line">
        Views: <c:out value="${video.view}"/> • Duration: <c:out value="${video.durationSeconds}"/>s
      </div>

      <div class="thumb-row">
        <img src="${pageContext.request.contextPath}/video/thumbnail?id=${video.id}"
             onerror="this.style.display='none';"
             alt="thumbnail" />
        <div style="white-space:pre-wrap;">
          <c:out value="${video.description}"/>
        </div>
      </div>
    </div>

  </div>

  <script>
    document.addEventListener('DOMContentLoaded', function () {
      const video = document.getElementById('videoPlayer');
      const playPauseBtn = document.getElementById('playPauseBtn');
      const playPauseIcon = playPauseBtn.querySelector('i');
      const seekBar = document.getElementById('seekBar');
      const timeDisplay = document.getElementById('timeDisplay');
      const muteBtn = document.getElementById('muteBtn');
      const muteIcon = muteBtn.querySelector('i');
      const volumeSlider = document.getElementById('volumeSlider');
      const fullscreenBtn = document.getElementById('fullscreenBtn');
      const pipBtn = document.getElementById('pipBtn');
      const pipIcon = pipBtn ? pipBtn.querySelector('i') : null;

      // Autoplay toggle (UI only)
      const autoplayToggle = document.getElementById('autoplayToggle');
      let autoplayOn = true;
      if (autoplayToggle) {
        autoplayToggle.classList.add('on');
        autoplayToggle.addEventListener('click', function (e) {
          e.stopPropagation();
          autoplayOn = !autoplayOn;
          autoplayToggle.classList.toggle('on', autoplayOn);
        });
      }

      function formatTime(seconds) {
        if (isNaN(seconds)) return "0:00";
        const s = Math.floor(seconds % 60);
        const m = Math.floor(seconds / 60);
        return m + ":" + (s < 10 ? "0" + s : s);
      }

      // Play / Pause
      playPauseBtn.addEventListener('click', function () {
        if (video.paused) video.play(); else video.pause();
      });

      video.addEventListener('click', function () {
        playPauseBtn.click();
      });

      video.addEventListener('play', function () {
        playPauseIcon.classList.replace('fa-play', 'fa-pause');
      });

      video.addEventListener('pause', function () {
        playPauseIcon.classList.replace('fa-pause', 'fa-play');
      });

      // Duration
      video.addEventListener('loadedmetadata', function () {
        seekBar.max = video.duration || 0;
        timeDisplay.textContent = formatTime(0) + " / " + formatTime(video.duration || 0);
      });

      // Seek
      video.addEventListener('timeupdate', function () {
        seekBar.value = video.currentTime;
        timeDisplay.textContent = formatTime(video.currentTime) + " / " + formatTime(video.duration || 0);
      });

      seekBar.addEventListener('input', function () {
        video.currentTime = seekBar.value;
      });

      // Volume
      volumeSlider.addEventListener('input', function () {
        video.volume = volumeSlider.value;
        if (video.volume === 0) {
          muteIcon.classList.replace('fa-volume-high', 'fa-volume-xmark');
        } else {
          muteIcon.classList.replace('fa-volume-xmark', 'fa-volume-high');
        }
      });

      muteBtn.addEventListener('click', function (e) {
        e.stopPropagation();
        video.muted = !video.muted;
        if (video.muted || video.volume === 0) {
          muteIcon.classList.replace('fa-volume-high', 'fa-volume-xmark');
        } else {
          muteIcon.classList.replace('fa-volume-xmark', 'fa-volume-high');
        }
      });

      // Fullscreen
      fullscreenBtn.addEventListener('click', function () {
        if (!document.fullscreenElement) {
          (video.requestFullscreen || video.webkitRequestFullscreen).call(video);
        } else {
          (document.exitFullscreen || document.webkitExitFullscreen).call(document);
        }
      });

      // PiP support
      if (!('pictureInPictureEnabled' in document) && pipBtn) {
        pipBtn.style.display = 'none';
      }

      async function togglePiP() {
        if (!pipBtn || !('pictureInPictureEnabled' in document)) return;
        try {
          if (document.pictureInPictureElement) {
            await document.exitPictureInPicture();
          } else {
            if (video.readyState === 0) {
              await video.play().catch(() => {});
            }
            await video.requestPictureInPicture();
          }
        } catch (err) {}
      }

      if (pipBtn) {
        pipBtn.addEventListener('click', function (e) {
          e.stopPropagation();
          togglePiP();
        });
      }

      if (pipIcon) {
        video.addEventListener('enterpictureinpicture', function () {
          pipIcon.classList.replace('fa-square-arrow-up-right', 'fa-square-minus');
        });
        video.addEventListener('leavepictureinpicture', function () {
          pipIcon.classList.replace('fa-square-minus', 'fa-square-arrow-up-right');
        });
      }
    });
  </script>

</body>
</html>
