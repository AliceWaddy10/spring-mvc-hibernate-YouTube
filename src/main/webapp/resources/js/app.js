const videos = [
  {
    title: "Build a YouTube-like Layout (HTML + CSS + Bootstrap)",
    channel: "Frontend Lab",
    views: "182K views",
    age: "2 weeks ago",
    category: "Bootstrap",
    thumb: "https://images.unsplash.com/photo-1522542550221-31fd19575a2d?w=1200&h=675&fit=crop",
    avatar: "https://images.unsplash.com/photo-1544723795-3fb6469f5b39?w=96&h=96&fit=crop&crop=faces",
    duration: "12:24",
  },
  {
    title: "CSS Units Explained: px, em, rem, %, vw, vh",
    channel: "CSS School",
    views: "1.1M views",
    age: "1 year ago",
    category: "CSS",
    thumb: "https://images.unsplash.com/photo-1522202176988-66273c2fd55f?w=1200&h=675&fit=crop",
    avatar: "https://images.unsplash.com/photo-1502685104226-ee32379fefbe?w=96&h=96&fit=crop&crop=faces",
    duration: "9:10",
  },
  {
    title: "JavaScript DOM Crash Course",
    channel: "JS Buddy",
    views: "640K views",
    age: "4 months ago",
    category: "JavaScript",
    thumb: "https://images.unsplash.com/photo-1515879218367-8466d910aaa4?w=1200&h=675&fit=crop",
    avatar: "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=96&h=96&fit=crop&crop=faces",
    duration: "18:02",
  },
  {
    title: "UI Design Tips for Beginners (Clean Layouts)",
    channel: "Design Daily",
    views: "92K views",
    age: "3 days ago",
    category: "UI Design",
    thumb: "https://images.unsplash.com/photo-1557683316-973673baf926?w=1200&h=675&fit=crop",
    avatar: "https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=96&h=96&fit=crop&crop=faces",
    duration: "7:45",
  },
  {
    title: "Study with Me — Pomodoro 50/10",
    channel: "Focus Room",
    views: "2.3M views",
    age: "6 months ago",
    category: "Study",
    thumb: "https://images.unsplash.com/photo-1524995997946-a1c2e315a42f?w=1200&h=675&fit=crop",
    avatar: "https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=96&h=96&fit=crop&crop=faces",
    duration: "2:00:00",
  },
  {
    title: "Top 10 Gaming Moments (Compilation)",
    channel: "Game Hub",
    views: "410K views",
    age: "1 month ago",
    category: "Gaming",
    thumb: "https://images.unsplash.com/photo-1511512578047-dfb367046420?w=1200&h=675&fit=crop",
    avatar: "https://images.unsplash.com/photo-1548142813-c348350df52b?w=96&h=96&fit=crop&crop=faces",
    duration: "10:01",
  },
];

const grid = document.getElementById("videoGrid");
const resultsTitle = document.getElementById("resultsTitle");
const resultsCount = document.getElementById("resultsCount");

function render(list) {
  grid.innerHTML = "";

  list.forEach((v) => {
    const col = document.createElement("div");
    col.className = "col-12 col-sm-6 col-lg-4 col-xl-3";

    col.innerHTML = `
      <article class="yt-card">
        <div class="position-relative">
          <img class="yt-thumb" src="${v.thumb}" alt="Video thumbnail" loading="lazy" />
          <span class="badge text-bg-dark position-absolute bottom-0 end-0 m-2">${v.duration}</span>
        </div>

        <div class="yt-meta">
          <img class="yt-channel-pic" src="${v.avatar}" alt="Channel avatar" loading="lazy" />

          <div>
            <div class="d-flex align-items-start gap-2">
              <h2 class="yt-title flex-grow-1">${v.title}</h2>
              <button class="btn btn-light btn-sm yt-kebab" aria-label="More options">
                <i class="bi bi-three-dots-vertical"></i>
              </button>
            </div>

            <p class="yt-subtitle mb-0">${v.channel}</p>
            <p class="yt-subtitle mb-0">${v.views} • ${v.age}</p>
          </div>
        </div>
      </article>
    `;

    grid.appendChild(col);
  });

  resultsCount.textContent = `${list.length} videos`;
}

function setActiveChip(value) {
  document.querySelectorAll(".yt-chip").forEach((b) => {
    b.classList.toggle("active", b.dataset.filter === value);
  });
}

function filterByChip(category) {
  if (category === "All") return videos;
  return videos.filter((v) => v.category === category);
}

function searchInList(list, q) {
  const query = q.trim().toLowerCase();
  if (!query) return list;
  return list.filter((v) =>
    (v.title + " " + v.channel + " " + v.category).toLowerCase().includes(query)
  );
}

/* Sidebar toggle */
document.getElementById("btnSidebar").addEventListener("click", () => {
  document.body.classList.toggle("yt-collapsed");
});

/* Chip filters */
document.getElementById("chipRow").addEventListener("click", (e) => {
  const btn = e.target.closest(".yt-chip");
  if (!btn) return;

  const category = btn.dataset.filter;
  setActiveChip(category);

  const q = document.getElementById("searchInput").value;
  const filtered = searchInList(filterByChip(category), q);

  resultsTitle.textContent = category === "All" ? "Recommended" : category;
  render(filtered);
});

/* Search submit */
document.getElementById("searchForm").addEventListener("submit", (e) => {
  e.preventDefault();
  const q = document.getElementById("searchInput").value;

  const activeEl = document.querySelector(".yt-chip.active");
  const activeChip = activeEl ? activeEl.dataset.filter : "All";

  resultsTitle.textContent = q.trim()
    ? `Search: "${q.trim()}"`
    : (activeChip === "All" ? "Recommended" : activeChip);

  render(filtered);
});

/* Initial render */
render(videos);


