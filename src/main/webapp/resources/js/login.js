// Optional: focus first input when page loads
const userInput = document.getElementById('usernameOrEmail');
if (userInput) userInput.focus();

// Optional: prevent double submit
const form = document.getElementById('loginForm');
if (form) {
  form.addEventListener('submit', function () {
    const btn = form.querySelector('button[type="submit"]');
    if (btn) {
      btn.disabled = true;
      btn.textContent = "Signing in...";
    }
  });
}
