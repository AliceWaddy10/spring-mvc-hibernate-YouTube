<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.springframework.org/tags/form" prefix="form" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Create your YouTube Account</title>

<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">

<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/register.css">

<style>
  /* ✅ upgraded error style (if controller returns "error") */
  .alert-custom{
    border: 1px solid rgba(220,53,69,.35);
    background: rgba(220,53,69,.08);
    color: #b02a37;
    padding: 12px 14px;
    border-radius: 12px;
    font-weight: 500;
    margin-bottom: 14px;
  }
  .alert-custom .title{
    font-weight: 700;
    margin-bottom: 4px;
  }

  /* ✅ inline field error (password mismatch) */
  .field-error{
    margin-top: 8px;
    padding: 10px 12px;
    border-radius: 12px;
    border: 1px solid rgba(220,53,69,.35);
    background: rgba(220,53,69,.08);
    color: #b02a37;
    font-size: 0.92rem;
    display: none;
  }

  /* ✅ input error border without relying on bootstrap */
  .input-invalid{
    border-color: #dc3545 !important;
    box-shadow: 0 0 0 .15rem rgba(220,53,69,.15) !important;
  }
</style>

</head>

<body>

<div class="register-container">

    <div class="logo-section">
        <a href="${pageContext.request.contextPath}/" class="youtube-logo">
            <span class="youtube-icon">▶</span>
            <span>YouTube</span>
        </a>
    </div>

    <!-- Back button: Spring MVC URL -->
    <button type="button"
            class="back-button"
            onclick="window.location.href='${pageContext.request.contextPath}/login'"
            aria-label="Go back to login page">
        <span class="icon">←</span>
        <span>Back to Login</span>
    </button>

    <div class="register-card">
        <div class="register-header">
            <h1>Create your YouTube Account</h1>
            <p>Join millions of creators worldwide</p>
        </div>

        <!-- Spring MVC uses "error" attribute from controller -->
        <c:if test="${not empty error}">
            <div class="alert-custom">
                <div class="title">Registration failed</div>
                <div><c:out value="${error}"/></div>
            </div>
        </c:if>

        <!-- ✅ Spring form binds to modelAttribute="user" -->
        <form:form method="post"
                   modelAttribute="user"
                   action="${pageContext.request.contextPath}/register"
                   enctype="multipart/form-data"
                   id="registerForm">

            <div class="form-row-custom">
                <div class="form-group-custom">
                    <label for="firstName">First Name</label>
                    <form:input path="firstName" id="firstName"
                                cssClass="form-control-custom"
                                placeholder="First"
                                autocomplete="given-name"/>
                </div>

                <div class="form-group-custom">
                    <label for="lastName">Last Name</label>
                    <form:input path="lastName" id="lastName"
                                cssClass="form-control-custom"
                                placeholder="Last"
                                autocomplete="family-name"/>
                </div>
            </div>

            <div class="form-group-custom">
                <label for="username">Username (Channel Handle)</label>
                <div class="input-group-custom">
                    <form:input path="username" id="username"
                                cssClass="form-control-custom"
                                placeholder="yourchannel"
                                autocomplete="username"/>
                    <span class="input-group-text-custom">@</span>
                </div>
                <small class="form-text-custom">
                    Your public channel handle. This will be your unique URL (youtube.com/@yourchannel)
                </small>
            </div>

            <div class="form-group-custom">
                <label for="email">Email</label>
                <form:input path="email" id="email"
                            cssClass="form-control-custom"
                            placeholder="youremail@example.com"
                            autocomplete="email"/>
                <small class="form-text-custom">
                    You'll use this email to sign in to your account
                </small>
            </div>

            <div class="form-group-custom">
                <label for="password">Password</label>
                <form:password path="password" id="password"
                               cssClass="form-control-custom"
                               placeholder="Create a strong password"
                               autocomplete="new-password"/>
                <div class="password-strength" id="passwordStrength">
                    <div class="password-strength-bar" id="passwordStrengthBar"></div>
                </div>
                <small class="form-text-custom">
                    Use 8 or more characters with a mix of letters, numbers & symbols
                </small>
            </div>

            <!-- ✅ NEW: Confirm Password -->
            <div class="form-group-custom">
                <label for="confirmPassword">Confirm Password</label>

                <!-- NOTE: your User DTO/Entity must have confirmPassword field for binding -->
               <input type="password"
				       id="confirmPassword"
				       name="confirmPassword"
				       class="form-control-custom"
				       placeholder="Re-type your password"
				       autocomplete="new-password"/>

                <div class="field-error" id="confirmPasswordError">
                    Password and Confirm Password do not match.
                </div>
            </div>

            <div class="form-group-custom">
                <label>Profile Picture (Optional)</label>
                <div class="file-upload-wrapper">
                    <label for="profileFile" class="file-upload-label" id="uploadLabel">
                        <div class="file-upload-text">
                            <div class="upload-icon">
                                <svg width="24" height="24" viewBox="0 0 24 24" fill="none"
                                     stroke="currentColor" stroke-width="2.5">
                                    <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
                                    <polyline points="17 8 12 3 7 8"></polyline>
                                    <line x1="12" y1="3" x2="12" y2="15"></line>
                                </svg>
                            </div>
                            <div>
                                <strong>Choose a profile picture</strong>
                                <small>PNG, JPG or GIF up to 10MB</small>
                            </div>
                        </div>
                    </label>

                    <!-- IMPORTANT: must match controller param name "profileFile" -->
                    <input type="file" id="profileFile" name="profileFile" accept="image/*"/>
                </div>
            </div>

            <div class="divider-custom">or</div>

            <div class="btn-actions">
                <a href="${pageContext.request.contextPath}/login" class="btn-signin">
                    Sign in instead
                </a>
                <button type="submit" class="btn-register" id="btnRegister">
                    Create Account
                </button>
            </div>

        </form:form>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<!-- keep your existing script -->
<script src="${pageContext.request.contextPath}/resources/js/register.js"></script>

<!-- ✅ NEW: password match validation (live + block submit) -->
<script>
(function(){
  const form = document.getElementById('registerForm');
  const pass = document.getElementById('password');
  const confirm = document.getElementById('confirmPassword');
  const errBox = document.getElementById('confirmPasswordError');

  if(!form || !pass || !confirm || !errBox) return;

  function showMismatch(show){
    if(show){
      errBox.style.display = 'block';
      pass.classList.add('input-invalid');
      confirm.classList.add('input-invalid');
    }else{
      errBox.style.display = 'none';
      pass.classList.remove('input-invalid');
      confirm.classList.remove('input-invalid');
    }
  }

  function checkMatch(){
    const p = pass.value || "";
    const c = confirm.value || "";

    // only show mismatch after user starts typing confirm
    if(c.length === 0){
      showMismatch(false);
      return true;
    }
    const ok = (p === c);
    showMismatch(!ok);
    return ok;
  }

  pass.addEventListener('input', checkMatch);
  confirm.addEventListener('input', checkMatch);

  form.addEventListener('submit', function(e){
    const ok = checkMatch();
    if(!ok){
      e.preventDefault();
      confirm.focus();
    }
  });
})();
</script>

</body>
</html>
