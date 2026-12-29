// public/js/login.js
const API = '/api';

function esc(v) {
  return String(v ?? '').replace(/[&<>"']/g, c => (
    { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]
  ));
}

// If already logged in, skip straight to the dashboard.
if (localStorage.getItem('token')) {
  window.location.href = 'index.html';
}

/* ---------- Tabs ---------- */
document.querySelectorAll('.auth-tab').forEach(tab => {
  tab.addEventListener('click', () => {
    document.querySelectorAll('.auth-tab').forEach(t => t.classList.toggle('active', t === tab));
    document.querySelectorAll('.auth-form').forEach(f => f.classList.remove('active'));
    document.getElementById(`${tab.dataset.tab}Form`).classList.add('active');
    hideError();
  });
});

function showError(message) {
  const el = document.getElementById('authError');
  el.textContent = message;
  el.classList.add('show');
}
function hideError() {
  document.getElementById('authError').classList.remove('show');
}

/* ---------- Department dropdown + role-based fields (register form) ---------- */
async function loadDepartments() {
  const select = document.getElementById('regDept');
  try {
    const res = await fetch(`${API}/departments`);
    const depts = await res.json();
    select.innerHTML = depts.map(d => `<option value="${esc(d.DEPT_ID)}">${esc(d.DEPT_NAME)}</option>`).join('');
  } catch {
    select.innerHTML = '<option value="">(could not load departments — is the server running?)</option>';
  }
}
loadDepartments();

document.getElementById('regRole').addEventListener('change', (e) => {
  const isStudent = e.target.value === 'student';
  document.getElementById('studentOnlyFields').style.display = isStudent ? 'flex' : 'none';
  document.getElementById('regDeptWrap').style.display = e.target.value === 'admin' ? 'none' : 'block';
});

/* ---------- Login ---------- */
document.getElementById('loginForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  hideError();
  const email = document.getElementById('loginEmail').value.trim();
  const password = document.getElementById('loginPassword').value;

  try {
    const res = await fetch(`${API}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password })
    });
    const data = await res.json();
    if (!res.ok) throw new Error(data.message || 'Login failed');

    localStorage.setItem('token', data.token);
    localStorage.setItem('user', JSON.stringify(data.user));
    window.location.href = 'index.html';
  } catch (err) {
    showError(err.message);
  }
});

/* ---------- Register ---------- */
document.getElementById('registerForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  hideError();

  const role = document.getElementById('regRole').value;
  const payload = {
    name: document.getElementById('regName').value.trim(),
    email: document.getElementById('regEmail').value.trim(),
    password: document.getElementById('regPassword').value,
    role
  };
  if (role !== 'admin') {
    payload.dept_id = Number(document.getElementById('regDept').value) || undefined;
  }
  if (role === 'student') {
    payload.session = document.getElementById('regSession').value.trim() || undefined;
    payload.level_term = document.getElementById('regLevelTerm').value.trim() || undefined;
  }

  try {
    const res = await fetch(`${API}/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload)
    });
    const data = await res.json();
    if (!res.ok) throw new Error(data.message || 'Registration failed');

    localStorage.setItem('token', data.token);
    localStorage.setItem('user', JSON.stringify(data.user));
    window.location.href = 'index.html';
  } catch (err) {
    showError(err.message);
  }
});
