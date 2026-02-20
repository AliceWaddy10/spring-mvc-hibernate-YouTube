// File upload preview with enhanced UX
const fileInput = document.getElementById('profileFile');
const uploadLabel = document.getElementById('uploadLabel');
const uploadLabelText = uploadLabel ? uploadLabel.querySelector('.file-upload-text') : null;

if (fileInput && uploadLabel && uploadLabelText) {
  fileInput.addEventListener('change', function (e) {
    const file = e.target.files[0];
    if (file) {
      const fileName = file.name;
      const fileSize = (file.size / 1024 / 1024).toFixed(2);

      uploadLabel.classList.add('active');
      uploadLabelText.innerHTML = `
        <div class="upload-icon" style="background: linear-gradient(135deg, #4caf50 0%, #8bc34a 100%);">
          <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
            <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
            <polyline points="22 4 12 14.01 9 11.01"></polyline>
          </svg>
        </div>
        <div>
          <strong style="background: linear-gradient(135deg, #4caf50 0%, #8bc34a 100%); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">
            ${fileName}
          </strong>
          <small>${fileSize} MB • Click to change</small>
        </div>
      `;
    }
  });
}

// Password strength indicator
const passwordInput = document.getElementById('password');
const passwordStrength = document.getElementById('passwordStrength');
const passwordStrengthBar = document.getElementById('passwordStrengthBar');

if (passwordInput && passwordStrength && passwordStrengthBar) {
  passwordInput.addEventListener('input', function (e) {
    const password = e.target.value;

    if (password.length === 0) {
      passwordStrength.style.display = 'none';
      return;
    }
    passwordStrength.style.display = 'block';

    let strength = 0;
    if (password.length >= 8) strength++;
    if (password.match(/[a-z]/) && password.match(/[A-Z]/)) strength++;
    if (password.match(/[0-9]/)) strength++;
    if (password.match(/[^a-zA-Z0-9]/)) strength++;

    passwordStrengthBar.className = 'password-strength-bar';

    if (strength <= 1) {
      passwordStrengthBar.classList.add('strength-weak');
    } else if (strength <= 3) {
      passwordStrengthBar.classList.add('strength-medium');
    } else {
      passwordStrengthBar.classList.add('strength-strong');
    }
  });
}

// Real-time username validation
const usernameInput = document.getElementById('username');
if (usernameInput) {
  usernameInput.addEventListener('input', function (e) {
    const value = e.target.value;
    const validPattern = /^[a-zA-Z0-9_-]*$/;
    if (!validPattern.test(value)) {
      e.target.value = value.replace(/[^a-zA-Z0-9_-]/g, '');
    }
  });
}
