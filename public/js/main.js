// public/js/main.js
const API = '/api';

/* ---------- Auth guard ---------- */
const token = localStorage.getItem('token');
const currentUser = JSON.parse(localStorage.getItem('user') || 'null');
if (!token || !currentUser) {
  window.location.href = 'login.html';
}

document.getElementById('userBadge').textContent = `${currentUser?.name || ''} · ${currentUser?.role || ''}`;
document.getElementById('logoutBtn').addEventListener('click', async () => {
  // Tell the server to revoke this token (real invalidation), then clear
  // it locally. We still redirect even if the network call fails, so a
  // user is never stuck unable to log out.
  try {
    await fetch(`${API}/auth/logout`, { method: 'POST', headers: authHeaders() });
  } catch (err) {
    // ignore — we're logging out either way
  }
  localStorage.removeItem('token');
  localStorage.removeItem('user');
  window.location.href = 'login.html';
});

/* ---------- Role-based UI access ----------
   Mirrors the backend's route guards (see routes/*.js + middleware/auth.js)
   so the interface never offers an action the API will reject with 403.
   This is presentation only — the real enforcement is server-side. */
const ROLE = currentUser?.role;
const NAV_ACCESS = {
  admin:   ['dashboard', 'students', 'faculty', 'departments', 'courses', 'classes', 'registrations', 'reports'],
  faculty: ['dashboard', 'profile', 'students', 'faculty', 'courses', 'classes', 'registrations', 'reports'],
  student: ['dashboard', 'profile', 'courses', 'classes', 'registrations']
};
const CREATE_PERMISSION = {
  students: ['admin'], faculty: ['admin'], courses: ['admin'], classes: ['admin'],
  departments: ['admin'],
  registrations: ['admin', 'student']
};
const DECIDE_PERMISSION = ['admin'];   // approve / reject registration requests
const DELETE_PERMISSION = {
  students: ['admin'], faculty: ['admin'], courses: ['admin'], classes: ['admin'],
  departments: ['admin'],
  registrations: ['admin', 'student']
};

document.querySelectorAll('.nav-item[data-view]').forEach(btn => {
  if (!(NAV_ACCESS[ROLE] || []).includes(btn.dataset.view)) {
    btn.style.display = 'none';
  }
});

/* ---------- Entity configs: drives table render + form fields ---------- */
// Level-terms are always written LiTj (Level i, Semester j): L1T1 ... L4T2.
const LEVEL_TERMS = ['L1T1', 'L1T2', 'L2T1', 'L2T2', 'L3T1', 'L3T2', 'L4T1', 'L4T2'];
const LEVEL_TERM_OPTIONS = LEVEL_TERMS.map(v => ({ value: v, label: v, raw: {} }));

// A class runs in one half of a calendar year. The year alone is not enough: one
// batch can take a course in Jan-Jun 2026 and the next batch takes the same course
// in Jul-Dec 2026, and those are two different classes.
const PERIOD_LABELS = { 'JAN-JUN': 'Jan–Jun', 'JUL-DEC': 'Jul–Dec' };
const PERIOD_OPTIONS = Object.entries(PERIOD_LABELS).map(([value, label]) => ({ value, label, raw: {} }));
const periodLabel = p => PERIOD_LABELS[p] || p || '—';
// "2026 · Jul–Dec" — how a class's semester is shown in dropdowns
const semesterLabel = o => `${o.ACADEMIC_YEAR} · ${periodLabel(o.OFFERING_PERIOD)}`;

// select fields are populated at drawer-open time from `optionsEndpoint`
// (or a static `options` list). Extra select settings:
//   optionValue / optionLabel / optionExtraLabel / optionLabelFn  - how to read an option
//   groupBy      - render <optgroup>s using this key of the option's row
//   dependsOn    - name of another field; this select then only lists options whose
//                  row value for each [key, parentKey] pair in `matches` equals the chosen
//                  parent option's row value for parentKey (all pairs must match)
const ENTITIES = {
  students: {
    title: 'Students', singular: 'Student',
    subtitle: 'All enrolled students',
    endpoint: 'students',
    idKey: 'STUDENT_ID',
    fields: [
      { name: 'name', label: 'Full name', type: 'text', required: true },
      { name: 'email', label: 'Email (used to log in)', type: 'email', required: true },
      { name: 'password', label: 'Initial password', type: 'password', required: true, minlength: 6,
        placeholder: 'min 6 characters', hint: 'The student logs in with this and can change it afterwards.' },
      { name: 'session', label: 'Session', type: 'text', placeholder: 'e.g. 2023-24' },
      { name: 'level_term', label: 'Level-Term', type: 'select', required: true, options: LEVEL_TERM_OPTIONS },
      { name: 'dept_id', label: 'Department', type: 'select', required: true, optionsEndpoint: 'departments', optionValue: 'DEPT_ID', optionLabel: 'DEPT_NAME' }
    ],
    columns: ['STUDENT_ID', 'NAME', 'EMAIL', 'SESSION', 'LEVEL_TERM', 'DEPT_NAME']
  },
  faculty: {
    title: 'Faculty', singular: 'Faculty member',
    subtitle: 'Teaching staff directory',
    endpoint: 'faculty',
    idKey: 'FACULTY_ID',
    fields: [
      { name: 'name', label: 'Full name', type: 'text', required: true },
      { name: 'email', label: 'Email (used to log in)', type: 'email', required: true },
      { name: 'password', label: 'Initial password', type: 'password', required: true, minlength: 6,
        placeholder: 'min 6 characters', hint: 'The faculty member logs in with this and can change it afterwards.' },
      { name: 'designation', label: 'Designation', type: 'text' },
      { name: 'dept_id', label: 'Department', type: 'select', required: true, optionsEndpoint: 'departments', optionValue: 'DEPT_ID', optionLabel: 'DEPT_NAME' }
    ],
    columns: ['FACULTY_ID', 'NAME', 'EMAIL', 'DEPT_NAME', 'DESIGNATION']
  },
  departments: {
    title: 'Departments', singular: 'Department',
    subtitle: 'Academic departments — students, faculty and courses belong to one',
    endpoint: 'departments',
    idKey: 'DEPT_ID',
    fields: [
      { name: 'dept_name', label: 'Department name', type: 'text', required: true, placeholder: 'e.g. Civil Engineering' }
    ],
    columns: ['DEPT_ID', 'DEPT_NAME']
  },
  courses: {
    title: 'Courses', singular: 'Course',
    subtitle: 'Courses offered by each department, for a fixed level-term',
    endpoint: 'courses',
    idKey: 'COURSE_CODE',
    fields: [
      { name: 'course_code', label: 'Course code', type: 'text', required: true, placeholder: 'e.g. CSE301' },
      { name: 'title', label: 'Title', type: 'text', required: true },
      { name: 'credit', label: 'Credit', type: 'number', step: '0.25', required: true },
      { name: 'level_term', label: 'Level-Term', type: 'select', required: true, options: LEVEL_TERM_OPTIONS },
      { name: 'dept_id', label: 'Department', type: 'select', required: true, optionsEndpoint: 'departments', optionValue: 'DEPT_ID', optionLabel: 'DEPT_NAME' }
    ],
    columns: ['COURSE_CODE', 'TITLE', 'CREDIT', 'LEVEL_TERM', 'DEPT_NAME']
  },
  classes: {
    title: 'Classes', singular: 'Class',
    subtitle: 'Course offerings — students register into a specific class',
    endpoint: 'classes',
    idKey: 'CLASS_ID',
    fields: [
      // 1) pick the course first ...
      { name: 'course_code', label: 'Course', type: 'select', required: true, optionsEndpoint: 'courses',
        optionValue: 'COURSE_CODE', groupBy: 'DEPT_NAME',
        optionLabelFn: o => `${o.COURSE_CODE} — ${o.TITLE} (${o.LEVEL_TERM || 'no level-term'})` },
      // 2) ... then only faculty from that course's department are offered
      { name: 'faculty_id', label: 'Faculty (same department as the course)', type: 'select', required: true, optionsEndpoint: 'faculty',
        optionValue: 'FACULTY_ID', optionLabelFn: o => `${o.NAME}${o.DESIGNATION ? ' — ' + o.DESIGNATION : ''}`,
        dependsOn: 'course_code', matches: [['DEPT_ID', 'DEPT_ID']],
        waitText: 'Select a course first', emptyText: 'No faculty in this course\'s department' },
      // 3) the course fixes the level-term; year + half of the year say WHEN this offering runs
      { name: 'academic_year', label: 'Year', type: 'number', required: true, placeholder: 'e.g. 2026' },
      { name: 'offering_period', label: 'Period of the year', type: 'select', required: true, options: PERIOD_OPTIONS }
    ],
    columns: ['CLASS_ID', 'COURSE_CODE', 'COURSE_TITLE', 'LEVEL_TERM', 'DEPT_NAME', 'FACULTY_NAME', 'ACADEMIC_YEAR', 'OFFERING_PERIOD']
  },
  registrations: {
    title: 'Registrations', singular: 'Registration',
    subtitle: 'Registration requests — a class counts as enrolled only after an admin approves it',
    endpoint: 'registrations',
    idKey: 'REGISTRATION_ID',
    fields: [
      { name: 'student_id', label: 'Student', type: 'select', required: true, optionsEndpoint: 'students',
        optionValue: 'STUDENT_ID', optionLabelFn: o => `${o.NAME} (${o.LEVEL_TERM || 'no level-term'})` },
      // admins only see classes offered in the chosen student's level-term (any department);
      // the label carries year + period because the same course can run more than once
      { name: 'class_id', label: 'Class', type: 'select', required: true, optionsEndpoint: 'classes',
        optionValue: 'CLASS_ID',
        optionLabelFn: o => `${o.COURSE_CODE} — ${o.COURSE_TITLE} (${o.DEPT_NAME}) · ${semesterLabel(o)} · ${o.FACULTY_NAME}`,
        dependsOn: 'student_id', matches: [['LEVEL_TERM', 'LEVEL_TERM']],
        waitText: 'Select a student first', emptyText: 'No classes for this student\'s level-term' }
    ],
    columns: ['REGISTRATION_ID', 'STUDENT_NAME', 'STUDENT_DEPT_NAME', 'COURSE_CODE', 'ACADEMIC_YEAR', 'OFFERING_PERIOD', 'STATUS', 'GRADE']
  }
};

let currentView = 'dashboard';
const cache = {};

/* ---------- HTML escaping (prevents stored XSS) ---------- */
// Every value that comes from the database or user input MUST go through
// esc() before being placed inside an innerHTML template string.
function esc(v) {
  return String(v ?? '').replace(/[&<>"']/g, c => (
    { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]
  ));
}

/* ---------- API helpers (all authenticated) ---------- */
function authHeaders(extra = {}) {
  return { Authorization: `Bearer ${localStorage.getItem('token')}`, ...extra };
}

// Only a 401 means "your session is invalid/expired" — log the user out.
// A 403 means "you're logged in fine, but not allowed to do this" — that
// should surface as a normal error message, not a silent logout.
async function handleAuthFailure(res) {
  if (res.status === 401) {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    window.location.href = 'login.html';
    return true;
  }
  return false;
}

async function apiGet(endpoint) {
  const res = await fetch(`${API}/${endpoint}`, { headers: authHeaders() });
  if (await handleAuthFailure(res)) return [];
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.message || `Failed to load ${endpoint}`);
  return data;
}

async function apiCreate(endpoint, payload) {
  const res = await fetch(`${API}/${endpoint}`, {
    method: 'POST',
    headers: authHeaders({ 'Content-Type': 'application/json' }),
    body: JSON.stringify(payload)
  });
  if (await handleAuthFailure(res)) return {};
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.message || `Failed to create ${endpoint}`);
  return data;
}

async function apiPut(path) {
  const res = await fetch(`${API}/${path}`, { method: 'PUT', headers: authHeaders() });
  if (await handleAuthFailure(res)) return {};
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.message || 'Request failed');
  return data;
}

async function apiDelete(endpoint, id) {
  const res = await fetch(`${API}/${endpoint}/${id}`, { method: 'DELETE', headers: authHeaders() });
  if (await handleAuthFailure(res)) return {};
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.message || `Failed to delete`);
  return data;
}


/* ---------- Column definitions, labels, sorting ---------- */
const COLUMN_LABELS = {
  STUDENT_ID: 'ID', FACULTY_ID: 'ID', DEPT_ID: 'ID', CLASS_ID: 'ID', REGISTRATION_ID: 'ID',
  NAME: 'Name', EMAIL: 'Email', SESSION: 'Session', LEVEL_TERM: 'Level-Term', DEPT_NAME: 'Department',
  DESIGNATION: 'Designation', TITLE: 'Title', CREDIT: 'Credit',
  COURSE_CODE: 'Course', COURSE_TITLE: 'Title', FACULTY_NAME: 'Faculty',
  ACADEMIC_YEAR: 'Year', OFFERING_PERIOD: 'Period', STUDENT_NAME: 'Student',
  STATUS: 'Status', GRADE: 'Grade', STUDENT_DEPT_NAME: 'Dept', COURSE_DEPT_NAME: 'Course dept', SEATS_LEFT: 'Seats left', ENROLL_STATE: 'My status'
};
const VIEW_LABELS = { courses: { COURSE_CODE: 'Code' }, departments: { DEPT_NAME: 'Department' } };

// Student's Classes tab shows only this semester's classes they are eligible for.
// Grades a teacher can give (must match VALID_GRADES on the server; F = fail, 0 points)
const GRADES = ['A+', 'A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'D', 'F'];
const STUDENT_CLASS_COLUMNS = ['COURSE_CODE', 'COURSE_TITLE', 'DEPT_NAME', 'CREDIT', 'FACULTY_NAME', 'SEATS_LEFT', 'ENROLL_STATE'];

// The columns a view shows for the current role.
function columnsFor(view) {
  const cfg = ENTITIES[view];
  if (view === 'classes' && ROLE === 'student') return STUDENT_CLASS_COLUMNS;
  if (view === 'classes' && ROLE === 'faculty') return cfg.columns.filter(c => c !== 'FACULTY_NAME');   // they're all yours
  if (view === 'registrations' && ROLE === 'student') return cfg.columns.filter(c => c !== 'STUDENT_NAME' && c !== 'STUDENT_DEPT_NAME'); // it's always you
  if (view === 'registrations' && ROLE === 'faculty') return cfg.columns.filter(c => c !== 'STUDENT_DEPT_NAME');
  return cfg.columns;
}
// Only the student's class list is read-only with no action column.
const hasActions = view => !(view === 'classes' && ROLE === 'student');
const colCount = view => columnsFor(view).length + (hasActions(view) ? 1 : 0);

// Current semester follows the calendar (Jan–Jun / Jul–Dec), same rule as the server.
function currentSemesterLabel() {
  const d = new Date();
  return `${d.getFullYear()} · ${d.getMonth() < 6 ? 'Jan–Jun' : 'Jul–Dec'}`;
}

// One sort state per view: { key, dir } or undefined (= natural order from the server).
const sortState = {};

function sortRows(rows, state) {
  if (!state) return rows;
  const m = state.dir === 'desc' ? -1 : 1;
  return rows.slice().sort((a, b) => {
    const x = a[state.key], y = b[state.key];
    if (x == null && y == null) return 0;
    if (x == null) return 1;            // empty values always sink to the bottom
    if (y == null) return -1;
    return m * String(x).localeCompare(String(y), undefined, { numeric: true, sensitivity: 'base' });
  });
}

// Rebuilds a table's header row: clickable, sortable column titles.
function renderHead(view) {
  const table = document.getElementById(`${view}Body`).closest('table');
  const thead = table.querySelector('thead');
  const st = sortState[view];
  const ths = columnsFor(view).map(key => {
    const label = (VIEW_LABELS[view] && VIEW_LABELS[view][key]) || COLUMN_LABELS[key] || key;
    const active = st && st.key === key;
    const arrow = active ? (st.dir === 'asc' ? '▲' : '▼') : '↕';
    return `<th class="sortable${active ? ' sorted' : ''}" data-key="${esc(key)}" title="Sort by ${esc(label)}">${esc(label)}<span class="sort-arrow">${arrow}</span></th>`;
  }).join('') + (hasActions(view) ? '<th></th>' : '');
  thead.innerHTML = `<tr>${ths}</tr>`;
  thead.onclick = (e) => {
    const th = e.target.closest('th.sortable');
    if (!th) return;
    const key = th.dataset.key;
    const cur = sortState[view];
    // asc -> desc -> back to natural order
    sortState[view] = !cur || cur.key !== key ? { key, dir: 'asc' } : cur.dir === 'asc' ? { key, dir: 'desc' } : undefined;
    if (view === 'courses') renderCourses(); else renderTable(view);
  };
}

/* ---------- Profile (for the logged-in user) ---------- */
let profilePromise;
function getProfile(force = false) {
  if (!profilePromise || force) profilePromise = apiGet('profile');
  return profilePromise;
}

/* ---------- Navigation ---------- */
document.querySelectorAll('.nav-item[data-view]').forEach(btn => {
  btn.addEventListener('click', () => switchView(btn.dataset.view));
});

function switchView(view) {
  currentView = view;
  document.querySelectorAll('.nav-item[data-view]').forEach(b => b.classList.toggle('active', b.dataset.view === view));
  document.querySelectorAll('.view').forEach(v => v.classList.toggle('active', v.id === `view-${view}`));

  const addBtn = document.getElementById('addBtn');
  const titleEl = document.getElementById('viewTitle');
  const subEl = document.getElementById('viewSubtitle');

  if (view === 'dashboard') {
    addBtn.style.display = 'none';
    titleEl.textContent = 'Dashboard';
    subEl.textContent = 'Overview';
    loadDashboard();
  } else if (view === 'profile') {
    addBtn.style.display = 'none';
    titleEl.textContent = 'Personal Info';
    subEl.textContent = 'Your details and contact information';
    loadProfileView();
  } else if (view === 'reports') {
    addBtn.style.display = 'none';
    titleEl.textContent = 'Reports';
    subEl.textContent = 'Aggregate views across the whole system';
    loadReports();
  } else {
    const cfg = ENTITIES[view];
    const canCreate = (CREATE_PERMISSION[view] || []).includes(ROLE);
    addBtn.style.display = canCreate ? 'inline-block' : 'none';
    titleEl.textContent = cfg.title;
    subEl.textContent = cfg.subtitle;
    if (ROLE === 'student' && view === 'classes') {
      subEl.textContent = `Classes open to you this semester (${currentSemesterLabel()}) — any department, same level-term as you. The ones you're in are marked`;
    } else if (ROLE === 'student' && view === 'registrations') {
      subEl.textContent = 'Your registration requests — a class counts as enrolled only after an admin approves it';
    } else if (ROLE === 'faculty' && view === 'classes') {
      subEl.textContent = 'The classes you teach';
    } else if (ROLE === 'faculty' && view === 'registrations') {
      subEl.textContent = 'Students registered in the classes you teach — assign grades to approved students here';
    }
    loadTable(view);
  }
}

/* ---------- Shared sort helpers ---------- */
const cmpStr = (x, y) => String(x ?? '').localeCompare(String(y ?? ''), undefined, { numeric: true, sensitivity: 'base' });
const by = (...keys) => (a, b) => { for (const k of keys) { const c = cmpStr(a[k], b[k]); if (c) return c; } return 0; };
// newest semester first (Jul–Dec comes before Jan–Jun of the same year)
const bySemesterDesc = (a, b) => (b.ACADEMIC_YEAR - a.ACADEMIC_YEAR) ||
  ((a.OFFERING_PERIOD === 'JUL-DEC' ? 0 : 1) - (b.OFFERING_PERIOD === 'JUL-DEC' ? 0 : 1));
const semesterOf = r => (r.ACADEMIC_YEAR ? `${r.ACADEMIC_YEAR} · ${periodLabel(r.OFFERING_PERIOD)}` : null);

/* ---------- Reports: 3 sub-tabs (+ audit log for admins), each with its own toolbar ---------- */
const num = k => (a, b) => (Number(b[k]) - Number(a[k]));   // biggest first
const REPORTS = {
  enrollment: {
    endpoint: 'reports/course-enrollment',
    columns: [['COURSE_CODE', 'Code', 'mono'], ['TITLE', 'Title'], ['DEPT_NAME', 'Department'], ['CREDIT', 'Credit', 'mono'],
              ['ACADEMIC_YEAR', 'Year', 'mono'], ['OFFERING_PERIOD', 'Period', 'period'], ['ENROLLED_COUNT', 'Enrolled', 'mono']],
    filters: [['DEPT_NAME', 'Department', 'All departments'], ['SEMESTER', 'Semester', 'All']],
    sorts: [
      { value: 'enrolled', label: 'Most enrolled', cmp: (a, b) => num('ENROLLED_COUNT')(a, b) || by('COURSE_CODE')(a, b) },
      { value: 'sem', label: 'Semester (newest)', cmp: (a, b) => bySemesterDesc(a, b) || num('ENROLLED_COUNT')(a, b), group: 'SEMESTER' },
      { value: 'dept', label: 'Department', cmp: by('DEPT_NAME', 'COURSE_CODE'), group: 'DEPT_NAME' },
      { value: 'code', label: 'Course code', cmp: by('COURSE_CODE') },
      { value: 'credit', label: 'Credit', cmp: (a, b) => num('CREDIT')(a, b) || by('COURSE_CODE')(a, b) }
    ],
    search: ['COURSE_CODE', 'TITLE', 'DEPT_NAME'], placeholder: 'Search code or title…', noun: 'offering'
  },
  load: {
    endpoint: 'reports/faculty-load',
    columns: [['FACULTY_NAME', 'Faculty'], ['DEPT_NAME', 'Department'], ['CLASSES_TAUGHT', 'Classes taught', 'mono']],
    filters: [['DEPT_NAME', 'Department', 'All departments']],
    sorts: [
      { value: 'load', label: 'Heaviest load', cmp: (a, b) => num('CLASSES_TAUGHT')(a, b) || by('FACULTY_NAME')(a, b) },
      { value: 'dept', label: 'Department', cmp: by('DEPT_NAME', 'FACULTY_NAME'), group: 'DEPT_NAME' },
      { value: 'name', label: 'Name', cmp: by('FACULTY_NAME') }
    ],
    search: ['FACULTY_NAME', 'DEPT_NAME'], placeholder: 'Search faculty…', noun: 'faculty member'
  },
  depts: {
    endpoint: 'reports/department-students',
    columns: [['DEPT_NAME', 'Department'], ['STUDENT_COUNT', 'Students', 'mono']],
    filters: [],
    sorts: [
      { value: 'count', label: 'Most students', cmp: (a, b) => num('STUDENT_COUNT')(a, b) || by('DEPT_NAME')(a, b) },
      { value: 'name', label: 'Department', cmp: by('DEPT_NAME') }
    ],
    search: ['DEPT_NAME'], placeholder: 'Search department…', noun: 'department'
  },
  audit: {
    endpoint: 'reports/grade-audit-log',
    columns: [['STUDENT_ID', 'Student', 'mono'], ['CLASS_ID', 'Class', 'mono'], ['OLD_GRADE', 'Old grade'], ['NEW_GRADE', 'New grade'],
              ['ACTION_TYPE', 'Action'], ['MODIFIED_BY', 'By'], ['MODIFIED_AT', 'When']],
    filters: [['ACTION_TYPE', 'Action', 'All']],
    sorts: [
      { value: 'when', label: 'Newest first', cmp: (a, b) => cmpStr(b.MODIFIED_AT, a.MODIFIED_AT) },
      { value: 'student', label: 'Student', cmp: by('STUDENT_ID', 'MODIFIED_AT') },
      { value: 'action', label: 'Action', cmp: by('ACTION_TYPE', 'MODIFIED_AT'), group: 'ACTION_TYPE' }
    ],
    search: ['STUDENT_ID', 'CLASS_ID', 'OLD_GRADE', 'NEW_GRADE', 'MODIFIED_BY'], placeholder: 'Search student, class, grade…', noun: 'entry', plural: 'entries',
    empty: 'No audit entries yet — assign or change a grade to generate one.'
  }
};
const reportState = {};   // key -> { rows, filters, sort, search, headSort, built }
let activeReport = 'enrollment';

function buildReport(key) {
  const cfg = REPORTS[key];
  const st = reportState[key] = { rows: [], filters: {}, sort: cfg.sorts[0].value, search: '', headSort: undefined };
  const bar = document.getElementById(`rep-${key}-bar`);
  bar.innerHTML =
    cfg.filters.map(([k, label, all]) => `<label>${esc(label)}<select data-filter="${k}"><option value="">${esc(all)}</option></select></label>`).join('') +
    `<label>Sort by<select data-sort>${cfg.sorts.map(o => `<option value="${o.value}">${esc(o.label)}</option>`).join('')}</select></label>` +
    `<input type="search" data-search placeholder="${esc(cfg.placeholder)}"><span class="muted small" data-count></span>`;
  bar.querySelectorAll('[data-filter]').forEach(sel => sel.addEventListener('change', () => { st.filters[sel.dataset.filter] = sel.value; renderReport(key); }));
  bar.querySelector('[data-sort]').addEventListener('change', e => { st.sort = e.target.value; st.headSort = undefined; renderReport(key); });
  bar.querySelector('[data-search]').addEventListener('input', e => { st.search = e.target.value; renderReport(key); });
  document.getElementById(`rep-${key}-table`).addEventListener('click', e => {
    const th = e.target.closest('th.sortable');
    if (!th) return;
    const k = th.dataset.key, cur = st.headSort;
    st.headSort = !cur || cur.key !== k ? { key: k, dir: 'asc' } : cur.dir === 'asc' ? { key: k, dir: 'desc' } : undefined;
    renderReport(key);
  });
}

function renderReport(key) {
  const cfg = REPORTS[key], st = reportState[key];
  const table = document.getElementById(`rep-${key}-table`);
  const all = st.rows;

  // refresh filter dropdowns from the data, keeping the selection
  cfg.filters.forEach(([k]) => {
    const sel = document.querySelector(`#rep-${key}-bar [data-filter="${k}"]`);
    const vals = [...new Set(all.map(r => r[k]).filter(v => v != null && v !== ''))].sort(k === 'SEMESTER' ? (a, b) => b.localeCompare(a) : cmpStr);
    const first = sel.options[0].outerHTML;
    sel.innerHTML = first + vals.map(v => `<option value="${esc(v)}">${esc(v)}</option>`).join('');
    sel.value = vals.includes(st.filters[k]) ? st.filters[k] : '';
  });

  const q = st.search.trim().toLowerCase();
  let rows = all.filter(r =>
    Object.entries(st.filters).every(([k, v]) => !v || String(r[k]) === v) &&
    (!q || cfg.search.some(k => String(r[k] ?? '').toLowerCase().includes(q))));

  let groupKey = null;
  if (st.headSort) rows = sortRows(rows, st.headSort);
  else { const o = cfg.sorts.find(o => o.value === st.sort) || cfg.sorts[0]; rows = rows.slice().sort(o.cmp); groupKey = o.group || null; }

  const plural = cfg.plural || `${cfg.noun}s`;
  const noun = n => (n === 1 ? cfg.noun : plural);
  document.querySelector(`#rep-${key}-bar [data-count]`).textContent =
    rows.length === all.length ? `${all.length} ${noun(all.length)}` : `${rows.length} of ${all.length} ${plural}`;

  const head = cfg.columns.map(([k, label]) => {
    const active = st.headSort && st.headSort.key === k;
    return `<th class="sortable${active ? ' sorted' : ''}" data-key="${k}" title="Sort by ${esc(label)}">${esc(label)}<span class="sort-arrow">${active ? (st.headSort.dir === 'asc' ? '▲' : '▼') : '↕'}</span></th>`;
  }).join('');

  let body;
  if (rows.length === 0) {
    body = `<tr><td colspan="${cfg.columns.length}" class="muted">${all.length ? 'Nothing matches these filters.' : (cfg.empty || 'No data')}</td></tr>`;
  } else {
    const counts = {};
    if (groupKey) rows.forEach(r => { counts[r[groupKey]] = (counts[r[groupKey]] || 0) + 1; });
    body = ''; let last;
    for (const r of rows) {
      if (groupKey && r[groupKey] !== last) {
        last = r[groupKey];
        body += `<tr class="group-row"><td colspan="${cfg.columns.length}">${esc(last ?? '—')}<span class="count">${counts[last]} ${noun(counts[last])}</span></td></tr>`;
      }
      body += '<tr>' + cfg.columns.map(([k, , kind]) => {
        const v = r[k];
        if (kind === 'period') return `<td><span class="badge lt">${esc(periodLabel(v))}</span></td>`;
        return `<td${kind === 'mono' ? ' class="mono"' : ''}>${esc(v ?? '—')}</td>`;
      }).join('') + '</tr>';
    }
  }
  table.innerHTML = `<thead><tr>${head}</tr></thead><tbody>${body}</tbody>`;
}

async function loadReport(key) {
  if (!reportState[key]) buildReport(key);
  try {
    const rows = await apiGet(REPORTS[key].endpoint);
    rows.forEach(r => { r.SEMESTER = semesterOf(r); });
    reportState[key].rows = rows;
    renderReport(key);
  } catch (err) {
    showToast(err.message, true);
  }
}

function showReportTab(key) {
  activeReport = key;
  document.querySelectorAll('#reportTabs .subtab').forEach(b => b.classList.toggle('active', b.dataset.report === key));
  document.querySelectorAll('.report-pane').forEach(p => p.classList.toggle('active', p.dataset.pane === key));
  loadReport(key);
}

document.getElementById('reportTabs').addEventListener('click', e => {
  const b = e.target.closest('.subtab');
  if (b) showReportTab(b.dataset.report);
});

function loadReports() {
  // The audit log is admin-only on the backend, so only admins get its tab.
  document.getElementById('auditTabBtn').style.display = ROLE === 'admin' ? '' : 'none';
  showReportTab(activeReport === 'audit' && ROLE !== 'admin' ? 'enrollment' : activeReport);
}

/* ---------- Dashboard ---------- */
function setStat(id, label, value) {
  const el = document.getElementById(id);
  const card = el.closest('.stat-card');
  card.style.display = '';
  card.querySelector('.stat-label').textContent = label;
  el.textContent = value;
}
function hideStat(id) {
  document.getElementById(id).closest('.stat-card').style.display = 'none';
}

// "Welcome <Name>" banner + the department (students and faculty).
async function loadBanner() {
  document.getElementById('welcomeName').textContent = `Welcome, ${currentUser.name}`;
  const meta = document.getElementById('welcomeMeta');
  meta.innerHTML = '';
  try {
    const p = await getProfile();
    const chips = [];
    if (ROLE === 'admin') chips.push('Administrator');
    if (p.DEPT_NAME) chips.push(`${p.DEPT_NAME}`);
    if (ROLE === 'student' && p.LEVEL_TERM) chips.push(p.LEVEL_TERM);
    if (ROLE === 'faculty' && p.DESIGNATION) chips.push(p.DESIGNATION);
    meta.innerHTML = chips.map((c, i) => `<span class="chip${i === 0 && p.DEPT_NAME ? ' chip-main' : ''}">${esc(c)}</span>`).join('');
  } catch {
    // banner still shows the name if the profile can't be loaded
  }
}

async function loadDashboard() {
  loadBanner();
  try {
    if (ROLE === 'student') {
      // A student can't list all students/faculty/registrations (staff-only
      // endpoints) — show what's relevant to them instead.
      const [myRegs, cgpaRes] = await Promise.all([
        apiGet(`registrations/student/${currentUser.person_id}`),
        apiGet(`students/${currentUser.person_id}/cgpa`)
      ]);
      setStat('statStudents', 'My CGPA', cgpaRes.cgpa ?? '–');
      hideStat('statFaculty');
      hideStat('statCourses');
      setStat('statRegistrations', 'My registrations', myRegs.length);
    } else if (ROLE === 'faculty') {
      // Faculty: only what concerns their own classes.
      const [myClasses, regs] = await Promise.all([apiGet('classes'), apiGet('registrations')]);
      const studentIds = new Set(regs.map(r => r.STUDENT_ID));
      setStat('statStudents', 'Students in my classes', studentIds.size);
      hideStat('statFaculty');
      setStat('statCourses', 'Classes I teach', myClasses.length);
      setStat('statRegistrations', 'Registrations in my classes', regs.length);
    } else {
      const [students, faculty, courses, registrations] = await Promise.all([
        apiGet('students'), apiGet('faculty'), apiGet('courses'), apiGet('registrations')
      ]);
      setStat('statStudents', 'Students', students.length);
      setStat('statFaculty', 'Faculty', faculty.length);
      setStat('statCourses', 'Courses', courses.length);
      setStat('statRegistrations', 'Registrations', registrations.length);
    }
  } catch (err) {
    showToast(err.message, true);
  }
}

/* ---------- Personal info tab ---------- */
async function loadProfileView() {
  const box = document.getElementById('profileContent');
  box.innerHTML = '<p class="muted">Loading…</p>';
  try {
    const p = await getProfile(true);
    const row = (k, v) => `<div class="kv"><span class="k">${esc(k)}</span><span class="v">${esc(v || '—')}</span></div>`;
    const roleRows = ROLE === 'student'
      ? row('Department', p.DEPT_NAME) + row('Level-Term', p.LEVEL_TERM) + row('Session', p.SESSION)
      : ROLE === 'faculty'
        ? row('Department', p.DEPT_NAME) + row('Designation', p.DESIGNATION)
        : '';
    box.innerHTML = `
      <div class="profile-grid">
        <div class="card">
          <h3 class="card-title">Account</h3>
          ${row('Name', p.NAME)}${row('Email', p.EMAIL)}${roleRows}
          <p class="muted small" style="margin-top:12px;">Name, email, department and level-term are managed by an admin.</p>
        </div>
        <form class="card" id="profileForm">
          <h3 class="card-title">Contact &amp; personal details</h3>
          <div class="field"><label for="pi_contact">Contact number</label>
            <input id="pi_contact" name="contact" type="tel" maxlength="20" value="${esc(p.CONTACT)}"></div>
          <div class="field"><label for="pi_emergency">Emergency contact</label>
            <input id="pi_emergency" name="emergency_contact" type="tel" maxlength="20" value="${esc(p.EMERGENCY_CONTACT)}"></div>
          <div class="field"><label for="pi_blood">Blood group</label>
            <select id="pi_blood" name="blood_group">
              <option value="">—</option>
              ${['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'].map(b => `<option value="${b}" ${p.BLOOD_GROUP === b ? 'selected' : ''}>${b}</option>`).join('')}
            </select></div>
          <div class="field"><label for="pi_addr">Permanent address</label>
            <textarea id="pi_addr" name="permanent_address" rows="3" maxlength="1000">${esc(p.PERMANENT_ADDRESS)}</textarea></div>
          <button type="submit" class="btn-primary">Save changes</button>
        </form>
      </div>`;
    document.getElementById('profileForm').onsubmit = async (e) => {
      e.preventDefault();
      const fd = new FormData(e.target);
      try {
        const res = await fetch(`${API}/profile`, {
          method: 'PUT',
          headers: authHeaders({ 'Content-Type': 'application/json' }),
          body: JSON.stringify(Object.fromEntries(fd.entries()))
        });
        if (await handleAuthFailure(res)) return;
        const data = await res.json().catch(() => ({}));
        if (!res.ok) throw new Error(data.message || 'Could not save');
        showToast(data.message || 'Saved');
        profilePromise = null;
      } catch (err) {
        showToast(err.message, true);
      }
    };
  } catch (err) {
    box.innerHTML = '<p class="muted">Could not load your profile.</p>';
    showToast(err.message, true);
  }
}

/* ---------- Table rendering ---------- */
async function loadTable(view) {
  const cfg = ENTITIES[view];
  const body = document.getElementById(`${view}Body`);
  buildToolbar(view);
  renderHead(view);
  // Students only reach their own data: their registrations via the per-student
  // endpoint, and their classes via the eligible-classes endpoint (this
  // semester, own level-term + department).
  let endpoint = cfg.endpoint;
  if (ROLE === 'student' && view === 'registrations') endpoint = `registrations/student/${currentUser.person_id}`;
  if (ROLE === 'student' && view === 'classes') endpoint = `registrations/available/${currentUser.person_id}`;
  try {
    const rows = await apiGet(endpoint);
    if (ROLE === 'student' && view === 'classes') {
      rows.forEach(r => { r.ENROLL_STATE = enrollLabel(r); });
    }
    rows.forEach(r => { r.SEMESTER = semesterOf(r); });
    cache[view] = rows;
    if (view !== 'courses') populateToolbarFilters(view);
    if (view === 'courses') {
      populateCourseFilters(rows);
      renderCourses();
      return;
    }
    renderTable(view);
  } catch (err) {
    body.innerHTML = `<tr><td colspan="${colCount(view)}" class="muted">Could not load data — is the API running?</td></tr>`;
    showToast(err.message, true);
  }
}

// What a student sees in the "My status" column of the eligible-classes list.
function enrollLabel(c) {
  if (c.MY_STATUS === 'APPROVED') return 'Enrolled';
  if (c.MY_STATUS === 'PENDING') return 'Pending approval';
  if (c.MY_STATUS === 'REJECTED') return 'Rejected';
  return c.SEATS_LEFT <= 0 ? 'Full' : 'Available';
}

/* ---------- Toolbars (filter / sort / group / search) for every table ---------- */
// Same idea as the Courses toolbar, driven by a small config per view:
//   filters : dropdowns built from the values in the data
//   sorts   : "Sort by" choices; `group` also inserts a header row per value
//   search  : row fields the search box looks in
function toolbarConfig(view) {
  const student = ROLE === 'student';
  switch (view) {
    case 'students': return {
      filters: [['DEPT_NAME', 'Department', 'All departments'], ['LEVEL_TERM', 'Level-Term', 'All'], ['SESSION', 'Session', 'All']],
      sorts: [
        { value: 'dept', label: 'Department', cmp: by('DEPT_NAME', 'LEVEL_TERM', 'NAME'), group: 'DEPT_NAME' },
        { value: 'lt', label: 'Level-Term', cmp: by('LEVEL_TERM', 'DEPT_NAME', 'NAME'), group: 'LEVEL_TERM' },
        { value: 'name', label: 'Name', cmp: by('NAME') },
        { value: 'session', label: 'Session', cmp: by('SESSION', 'NAME') },
        { value: 'id', label: 'ID', cmp: by('STUDENT_ID') }
      ],
      search: ['NAME', 'EMAIL', 'STUDENT_ID'], placeholder: 'Search name, email or ID…', noun: 'student'
    };
    case 'faculty': return {
      filters: [['DEPT_NAME', 'Department', 'All departments'], ['DESIGNATION', 'Designation', 'All']],
      sorts: [
        { value: 'dept', label: 'Department', cmp: by('DEPT_NAME', 'NAME'), group: 'DEPT_NAME' },
        { value: 'desig', label: 'Designation', cmp: by('DESIGNATION', 'NAME'), group: 'DESIGNATION' },
        { value: 'name', label: 'Name', cmp: by('NAME') },
        { value: 'id', label: 'ID', cmp: by('FACULTY_ID') }
      ],
      search: ['NAME', 'EMAIL', 'FACULTY_ID'], placeholder: 'Search name or email…', noun: 'faculty member'
    };
    case 'departments': return {
      filters: [],
      sorts: [{ value: 'name', label: 'Name', cmp: by('DEPT_NAME') }, { value: 'id', label: 'ID', cmp: by('DEPT_ID') }],
      search: ['DEPT_NAME'], placeholder: 'Search department…', noun: 'department'
    };
    case 'classes': return student ? {
      filters: [['DEPT_NAME', 'Department', 'All departments'], ['ENROLL_STATE', 'My status', 'All']],
      sorts: [
        { value: 'code', label: 'Course code', cmp: by('COURSE_CODE') },
        { value: 'dept', label: 'Department', cmp: by('DEPT_NAME', 'COURSE_CODE'), group: 'DEPT_NAME' },
        { value: 'status', label: 'My status', cmp: by('ENROLL_STATE', 'COURSE_CODE'), group: 'ENROLL_STATE' },
        { value: 'credit', label: 'Credit', cmp: (a, b) => (b.CREDIT - a.CREDIT) || by('COURSE_CODE')(a, b) },
        { value: 'seats', label: 'Seats left', cmp: (a, b) => (b.SEATS_LEFT - a.SEATS_LEFT) || by('COURSE_CODE')(a, b) }
      ],
      search: ['COURSE_CODE', 'COURSE_TITLE', 'FACULTY_NAME'], placeholder: 'Search code, title or faculty…', noun: 'class', plural: 'classes'
    } : {
      filters: [['DEPT_NAME', 'Department', 'All departments'], ['LEVEL_TERM', 'Level-Term', 'All'], ['SEMESTER', 'Semester', 'All'],
                ...(ROLE === 'admin' ? [['FACULTY_NAME', 'Faculty', 'All']] : [])],
      sorts: [
        { value: 'sem', label: 'Semester (newest)', cmp: (a, b) => bySemesterDesc(a, b) || by('DEPT_NAME', 'LEVEL_TERM', 'COURSE_CODE')(a, b), group: 'SEMESTER' },
        { value: 'dept', label: 'Department', cmp: by('DEPT_NAME', 'LEVEL_TERM', 'COURSE_CODE'), group: 'DEPT_NAME' },
        { value: 'lt', label: 'Level-Term', cmp: by('LEVEL_TERM', 'DEPT_NAME', 'COURSE_CODE'), group: 'LEVEL_TERM' },
        { value: 'code', label: 'Course code', cmp: by('COURSE_CODE', 'CLASS_ID') },
        ...(ROLE === 'admin' ? [{ value: 'fac', label: 'Faculty', cmp: by('FACULTY_NAME', 'COURSE_CODE'), group: 'FACULTY_NAME' }] : [])
      ],
      search: ['COURSE_CODE', 'COURSE_TITLE', 'FACULTY_NAME', 'CLASS_ID'], placeholder: 'Search code, title or faculty…', noun: 'class', plural: 'classes'
    };
    case 'registrations': return {
      filters: [['STATUS', 'Status', 'All'], ['SEMESTER', 'Semester', 'All'], ['LEVEL_TERM', 'Level-Term', 'All'],
                ...(ROLE === 'admin' ? [['STUDENT_DEPT_NAME', "Student's dept", 'All departments'], ['COURSE_DEPT_NAME', "Course's dept", 'All departments']] : [])],
      sorts: [
        { value: 'id', label: 'Registration ID', cmp: by('REGISTRATION_ID') },
        ...(ROLE === 'admin' ? [
          { value: 'sdept', label: "Department (student's)", cmp: by('STUDENT_DEPT_NAME', 'STUDENT_NAME', 'COURSE_CODE'), group: 'STUDENT_DEPT_NAME' },
          { value: 'cdept', label: "Department (course's)", cmp: by('COURSE_DEPT_NAME', 'COURSE_CODE', 'STUDENT_NAME'), group: 'COURSE_DEPT_NAME' }
        ] : []),
        { value: 'sem', label: 'Semester (newest)', cmp: (a, b) => bySemesterDesc(a, b) || by('COURSE_CODE')(a, b), group: 'SEMESTER' },
        { value: 'status', label: 'Status', cmp: by('STATUS', 'COURSE_CODE'), group: 'STATUS' },
        { value: 'course', label: 'Course', cmp: by('COURSE_CODE', 'STUDENT_NAME'), group: 'COURSE_CODE' },
        ...(student ? [] : [{ value: 'student', label: 'Student', cmp: by('STUDENT_NAME', 'COURSE_CODE'), group: 'STUDENT_NAME' }]),
        { value: 'grade', label: 'Grade', cmp: by('GRADE', 'COURSE_CODE') }
      ],
      search: ['STUDENT_NAME', 'COURSE_CODE', 'COURSE_TITLE', 'STUDENT_DEPT_NAME', 'COURSE_DEPT_NAME', 'REGISTRATION_ID'],
      placeholder: student ? 'Search course…' : 'Search student or course…', noun: 'registration'
    };
  }
  return null;
}

const toolbarState = {};   // view -> { filters: {key: value}, sort: 'value', search: '' }

function buildToolbar(view) {
  const cfg = toolbarConfig(view);
  const section = document.getElementById(`view-${view}`);
  if (!cfg || !section || document.getElementById(`${view}Toolbar`)) return;
  toolbarState[view] = { filters: {}, sort: cfg.sorts[0].value, search: '' };
  const bar = document.createElement('div');
  bar.className = 'toolbar';
  bar.id = `${view}Toolbar`;
  bar.innerHTML =
    cfg.filters.map(([key, label, all]) =>
      `<label>${esc(label)}<select data-filter="${key}"><option value="">${esc(all)}</option></select></label>`).join('') +
    `<label>Sort by<select data-sort>${cfg.sorts.map(o => `<option value="${o.value}">${esc(o.label)}</option>`).join('')}</select></label>` +
    `<input type="search" data-search placeholder="${esc(cfg.placeholder)}">` +
    `<span class="muted small" data-count></span>`;
  section.insertBefore(bar, section.firstChild);

  bar.querySelectorAll('[data-filter]').forEach(sel => sel.addEventListener('change', () => {
    toolbarState[view].filters[sel.dataset.filter] = sel.value; renderTable(view);
  }));
  bar.querySelector('[data-sort]').addEventListener('change', e => {
    toolbarState[view].sort = e.target.value;
    sortState[view] = undefined;          // the dropdown replaces any column-header sort
    renderTable(view);
  });
  bar.querySelector('[data-search]').addEventListener('input', e => {
    toolbarState[view].search = e.target.value; renderTable(view);
  });
}

// Fill each filter dropdown from the loaded rows, keeping the current selection.
function populateToolbarFilters(view) {
  const cfg = toolbarConfig(view);
  const bar = document.getElementById(`${view}Toolbar`);
  if (!cfg || !bar) return;
  const rows = cache[view] || [];
  cfg.filters.forEach(([key, , all]) => {
    const sel = bar.querySelector(`[data-filter="${key}"]`);
    const keep = toolbarState[view].filters[key] || '';
    let values = [...new Set(rows.map(r => r[key]).filter(v => v != null && v !== ''))];
    values = key === 'SEMESTER'
      ? values.sort((a, b) => b.localeCompare(a))
      : values.sort(cmpStr);
    sel.innerHTML = `<option value="">${esc(all)}</option>` + values.map(v => `<option value="${esc(v)}">${esc(v)}</option>`).join('');
    if (values.includes(keep)) sel.value = keep; else toolbarState[view].filters[key] = '';
  });
}

function renderTable(view) {
  const cfg = ENTITIES[view];
  const tcfg = toolbarConfig(view);
  const st = toolbarState[view];
  const body = document.getElementById(`${view}Body`);
  const all = cache[view] || [];
  renderHead(view);

  // filter + search
  const q = (st?.search || '').trim().toLowerCase();
  let rows = all.filter(r =>
    Object.entries(st?.filters || {}).every(([k, v]) => !v || String(r[k]) === v) &&
    (!q || tcfg.search.some(k => String(r[k] ?? '').toLowerCase().includes(q))));

  // sort: a clicked column header wins over the dropdown (and turns grouping off)
  const sortOpt = tcfg.sorts.find(o => o.value === st.sort) || tcfg.sorts[0];
  let groupKey = null;
  if (sortState[view]) rows = sortRows(rows, sortState[view]);
  else { rows = rows.slice().sort(sortOpt.cmp); groupKey = sortOpt.group || null; }

  const plural = tcfg.plural || `${tcfg.noun}s`;
  const noun = n => (n === 1 ? tcfg.noun : plural);
  const countEl = document.querySelector(`#${view}Toolbar [data-count]`);
  if (countEl) countEl.textContent = rows.length === all.length ? `${all.length} ${noun(all.length)}` : `${rows.length} of ${all.length} ${plural}`;

  if (rows.length === 0) {
    let msg = 'No records yet.';
    if (all.length) msg = 'Nothing matches these filters.';
    else if (ROLE === 'student' && view === 'classes') msg = 'No classes are offered this semester for your level-term.';
    else if (ROLE === 'faculty' && view === 'classes') msg = 'You are not teaching any classes.';
    else if (ROLE === 'faculty' && view === 'registrations') msg = 'No students have registered in your classes yet.';
    else if ((CREATE_PERMISSION[view] || []).includes(ROLE)) msg += ' Click "Add New" to create one.';
    body.innerHTML = `<tr><td colspan="${colCount(view)}" class="muted">${msg}</td></tr>`;
    return;
  }

  const canDelete = (DELETE_PERMISSION[view] || []).includes(ROLE);
  const counts = {};
  if (groupKey) rows.forEach(r => { counts[r[groupKey]] = (counts[r[groupKey]] || 0) + 1; });
  let html = '', last;
  for (const row of rows) {
    if (groupKey && row[groupKey] !== last) {
      last = row[groupKey];
      const n = counts[last];
      html += `<tr class="group-row"><td colspan="${colCount(view)}">${esc(last || '—')}<span class="count">${n} ${noun(n)}</span></td></tr>`;
    }
    html += renderRow(view, cfg, row, canDelete);
  }
  body.innerHTML = html;
  bindRowActions(body, view, cfg);
}

async function saveGrade(select) {
  const id = select.dataset.id;
  const row = (cache.registrations || []).find(r => String(r.REGISTRATION_ID) === id);
  const previous = row ? row.GRADE : null;
  try {
    const res = await fetch(`${API}/registrations/${id}`, {
      method: 'PUT',
      headers: authHeaders({ 'Content-Type': 'application/json' }),
      body: JSON.stringify({ grade: select.value })
    });
    if (await handleAuthFailure(res)) return;
    const data = await res.json().catch(() => ({}));
    if (!res.ok) throw new Error(data.message || 'Could not save the grade');
    if (row) row.GRADE = select.value || null;
    showToast(select.value ? `Grade ${select.value} saved` : 'Grade cleared');
  } catch (err) {
    select.value = previous || '';
    showToast(err.message, true);
  }
}

function bindRowActions(body, view, cfg) {
  body.querySelectorAll('select.grade-select').forEach(sel => sel.addEventListener('change', () => saveGrade(sel)));
  body.querySelectorAll('button.del').forEach(btn => {
    btn.addEventListener('click', () => handleDelete(view, cfg, btn.dataset.id));
  });
  body.querySelectorAll('button.approve, button.reject').forEach(btn => {
    btn.addEventListener('click', () => handleDecision(view, btn.dataset.id, btn.classList.contains('approve') ? 'approve' : 'reject'));
  });
}

/* ---------- Courses: filter / sort / group ---------- */
const courseDeptFilter = document.getElementById('courseDeptFilter');
const courseLtFilter = document.getElementById('courseLtFilter');
const courseSort = document.getElementById('courseSort');
const courseSearch = document.getElementById('courseSearch');
[courseDeptFilter, courseLtFilter].forEach(el => el.addEventListener('change', renderCourses));
// picking a sort/group mode from the dropdown replaces any column-header sort
courseSort.addEventListener('change', () => { sortState.courses = undefined; renderCourses(); });
courseSearch.addEventListener('input', renderCourses);

// Fill the two filter dropdowns from the data, keeping the current selection.
function populateCourseFilters(rows) {
  const fill = (select, values, allLabel) => {
    const keep = select.value;
    select.innerHTML = `<option value="">${allLabel}</option>` +
      values.map(v => `<option value="${esc(v)}">${esc(v)}</option>`).join('');
    if (values.includes(keep)) select.value = keep;
  };
  const uniq = key => [...new Set(rows.map(r => r[key]).filter(Boolean))].sort();
  fill(courseDeptFilter, uniq('DEPT_NAME'), 'All departments');
  fill(courseLtFilter, uniq('LEVEL_TERM'), 'All');
}

function renderCourses() {
  const cfg = ENTITIES.courses;
  const body = document.getElementById('coursesBody');
  const all = cache.courses || [];
  const q = courseSearch.value.trim().toLowerCase();

  let rows = all.filter(r =>
    (!courseDeptFilter.value || r.DEPT_NAME === courseDeptFilter.value) &&
    (!courseLtFilter.value || r.LEVEL_TERM === courseLtFilter.value) &&
    (!q || `${r.COURSE_CODE} ${r.TITLE}`.toLowerCase().includes(q))
  );

  const mode = courseSort.value;
  const str = v => String(v ?? '');
  const by = (...keys) => (x, y) => {
    for (const k of keys) {
      const c = str(x[k]).localeCompare(str(y[k]), undefined, { numeric: true });
      if (c) return c;
    }
    return 0;
  };
  // Grouped views get a header row per department / level-term.
  let groupKey = null;
  if (mode === 'dept')   { rows.sort(by('DEPT_NAME', 'LEVEL_TERM', 'COURSE_CODE')); groupKey = 'DEPT_NAME'; }
  if (mode === 'lt')     { rows.sort(by('LEVEL_TERM', 'DEPT_NAME', 'COURSE_CODE')); groupKey = 'LEVEL_TERM'; }
  if (mode === 'code')   rows.sort(by('COURSE_CODE'));
  if (mode === 'credit') rows.sort((x, y) => (y.CREDIT - x.CREDIT) || by('COURSE_CODE')(x, y));

  // a clicked column header wins over the dropdown's mode (and turns grouping off)
  if (sortState.courses) { rows = sortRows(rows, sortState.courses); groupKey = null; }
  renderHead('courses');

  document.getElementById('courseCount').textContent =
    rows.length === all.length ? `${all.length} course${all.length === 1 ? '' : 's'}` : `${rows.length} of ${all.length} courses`;

  if (rows.length === 0) {
    body.innerHTML = `<tr><td colspan="${colCount('courses')}" class="muted">${all.length ? 'No courses match these filters.' : 'No courses yet.'}</td></tr>`;
    return;
  }

  const canDelete = (DELETE_PERMISSION.courses || []).includes(ROLE);
  const counts = {};
  if (groupKey) rows.forEach(r => { counts[r[groupKey]] = (counts[r[groupKey]] || 0) + 1; });

  let html = '';
  let last;
  for (const row of rows) {
    if (groupKey && row[groupKey] !== last) {
      last = row[groupKey];
      const n = counts[last];
      html += `<tr class="group-row"><td colspan="${colCount('courses')}">${esc(last || '—')}<span class="count">${n} course${n === 1 ? '' : 's'}</span></td></tr>`;
    }
    html += renderRow('courses', cfg, row, canDelete);
  }
  body.innerHTML = html;
  bindRowActions(body, 'courses', cfg);
}

function renderRow(view, cfg, row, canDelete) {
  const cells = columnsFor(view).map(col => {
    const val = row[col];
    if (col === 'ENROLL_STATE') {
      const cls = val === 'Enrolled' ? 'registered' : (val === 'Rejected' || val === 'Full') ? 'dropped' : val === 'Available' ? 'lt' : 'pending';
      return `<td><span class="badge ${cls}">${val === 'Enrolled' ? '✓ ' : ''}${esc(val)}</span></td>`;
    }
    if (col === 'STATUS') {
      const cls = val === 'APPROVED' ? 'registered' : val === 'REJECTED' ? 'dropped' : 'pending';
      const label = val === 'PENDING' ? 'Pending approval' : (val || '—');
      return `<td><span class="badge ${cls}">${esc(label)}</span></td>`;
    }
    if (col === 'LEVEL_TERM') {
      return val ? `<td><span class="badge lt">${esc(val)}</span></td>` : `<td class="muted">—</td>`;
    }
    if (col === 'OFFERING_PERIOD') {
      return val ? `<td><span class="badge lt">${esc(periodLabel(val))}</span></td>` : `<td class="muted">—</td>`;
    }
    if (col === 'ACADEMIC_YEAR') {
      return `<td class="mono">${esc(val ?? '—')}</td>`;
    }
    if (col === 'GRADE') {
      if (view === 'registrations' && row.STATUS !== 'APPROVED') return `<td class="muted">—</td>`;
      // Faculty (own classes) and admins assign grades right in the table.
      if (view === 'registrations' && (ROLE === 'faculty' || ROLE === 'admin')) {
        const opts = ['', ...GRADES].map(g => `<option value="${g}" ${(val || '') === g ? 'selected' : ''}>${g || 'Not graded'}</option>`).join('');
        return `<td><select class="grade-select" data-id="${esc(row.REGISTRATION_ID)}" aria-label="Grade">${opts}</select></td>`;
      }
      return `<td><span class="badge ${val ? 'completed' : 'registered'}">${esc(val || 'In progress')}</span></td>`;
    }
    if (col.endsWith('_ID') || col === 'CREDIT' || col === 'SEATS_LEFT') {
      return `<td class="mono">${esc(val ?? '—')}</td>`;
    }
    return `<td>${esc(val ?? '—')}</td>`;
  }).join('');
  const id = esc(row[cfg.idKey]);
  const canDecide = view === 'registrations' && row.STATUS === 'PENDING' && DECIDE_PERMISSION.includes(ROLE);
  const decideButtons = canDecide
    ? `<button class="approve" data-id="${id}">Approve</button><button class="reject" data-id="${id}">Reject</button>`
    : '';
  const deleteLabel = (view === 'registrations' && ROLE === 'student') ? (row.STATUS === 'PENDING' ? 'Cancel' : 'Drop') : 'Delete';
  const deleteButton = canDelete ? `<button class="del" data-id="${id}">${deleteLabel}</button>` : '';
  const actionCell = hasActions(view) ? `<td class="row-actions">${decideButtons}${deleteButton}</td>` : '';
  const rowClass = (view === 'classes' && row.MY_STATUS === 'APPROVED') ? ' class="enrolled-row"' : '';
  return `<tr${rowClass}>${cells}${actionCell}</tr>`;
}

async function handleDecision(view, id, action) {
  if (!confirm(`${action === 'approve' ? 'Approve' : 'Reject'} this registration request?`)) return;
  try {
    await apiPut(`registrations/${id}/${action}`);
    showToast(action === 'approve' ? 'Registration approved' : 'Registration rejected');
    loadTable(view);
  } catch (err) {
    showToast(err.message, true);
  }
}

async function handleDelete(view, cfg, id) {
  const CONSEQUENCE = {
    students: 'This also removes the student\'s login and all of their registrations.',
    faculty: 'This also removes every class this faculty member teaches, together with those classes\' registrations.',
    courses: 'This also removes all classes of this course and their registrations.',
    classes: 'This also removes every registration and exam for this class.',
    departments: '',
    registrations: ''
  };
  const isStudentDrop = view === 'registrations' && ROLE === 'student';
  const question = isStudentDrop ? 'Remove this registration?' : 'Delete this record? This cannot be undone.';
  if (!confirm(`${question} ${CONSEQUENCE[view] || ''}`.trim())) return;
  try {
    await apiDelete(cfg.endpoint, id);
    showToast(isStudentDrop ? 'Registration removed' : 'Record deleted');
    loadTable(view);
  } catch (err) {
    showToast(err.message, true);
  }
}

/* ---------- Add drawer ---------- */
const overlay = document.getElementById('overlay');
const drawer = document.getElementById('drawer');
const drawerForm = document.getElementById('drawerForm');
const drawerTitle = document.getElementById('drawerTitle');

document.getElementById('addBtn').addEventListener('click', () => openDrawer(currentView));
document.getElementById('drawerClose').addEventListener('click', closeDrawer);
overlay.addEventListener('click', closeDrawer);

// Turn raw API rows into normalized options: { value, label, group, raw }.
function toOptions(f, rows) {
  return rows.map(o => ({
    value: o[f.optionValue],
    label: f.optionLabelFn
      ? f.optionLabelFn(o)
      : (f.optionExtraLabel && o[f.optionExtraLabel] ? `${o[f.optionLabel]} — ${o[f.optionExtraLabel]}` : o[f.optionLabel]),
    group: f.groupBy ? o[f.groupBy] : null,
    raw: o
  }));
}

// <option>s (with <optgroup>s when options carry a group), after a placeholder.
function optionsHtml(opts, placeholder) {
  const one = o => `<option value="${esc(o.value)}">${esc(o.label)}</option>`;
  let html = `<option value="">${esc(placeholder)}</option>`;
  const grouped = opts.some(o => o.group);
  if (!grouped) return html + opts.map(one).join('');
  const groups = [...new Set(opts.map(o => o.group || 'Other'))].sort();
  for (const g of groups) {
    html += `<optgroup label="${esc(g)}">${opts.filter(o => (o.group || 'Other') === g).map(one).join('')}</optgroup>`;
  }
  return html;
}

async function openDrawer(view) {
  const cfg = ENTITIES[view];
  // A student registering themselves doesn't pick "which student" — that
  // would require the staff-only /api/students list. Drop that field and
  // fill it in automatically in handleCreate instead.
  const studentPicksClass = (view === 'registrations' && ROLE === 'student');
  const fields = studentPicksClass
    ? cfg.fields.filter(f => f.name !== 'student_id')
    : cfg.fields;

  drawerTitle.textContent = `Add ${cfg.singular}`;
  drawerForm.innerHTML = `<p class="muted small">Loading form…</p>`;
  overlay.classList.add('show');
  drawer.classList.add('show');

  // Pre-fetch options for any select fields
  const optionSets = {};
  for (const f of fields) {
    if (f.type !== 'select') continue;
    if (f.options) { optionSets[f.name] = f.options; continue; }
    try {
      if (studentPicksClass && f.name === 'class_id') {
        // Only this semester's classes of the student's own level-term that they haven't
        // already requested (a rejected one can be requested again).
        const available = await apiGet(`registrations/available/${currentUser.person_id}`);
        optionSets[f.name] = available
          .filter(c => !c.MY_STATUS || c.MY_STATUS === 'REJECTED')
          .filter(c => c.SEATS_LEFT > 0)
          .map(c => ({
            value: c.CLASS_ID,
            label: `${c.COURSE_CODE} — ${c.COURSE_TITLE} · ${semesterLabel(c)} · ${c.FACULTY_NAME} (${c.CREDIT} cr, ${c.SEATS_LEFT} seats left)`,
            group: null, raw: c
          }));
      } else {
        optionSets[f.name] = toOptions(f, await apiGet(f.optionsEndpoint));
      }
    } catch {
      optionSets[f.name] = [];
    }
  }

  if (studentPicksClass && (optionSets.class_id || []).length === 0) {
    drawerForm.innerHTML = `<p class="muted">There are no more classes available for you to register for this semester.</p>`;
    return;
  }
  const note = studentPicksClass
    ? `<p class="muted small">You can register for this semester's classes of any department, as long as the course is offered in your own level-term. An admin must approve your request before you are enrolled.</p>`
    : '';

  // A field is "dependent" only if the field it depends on is actually in the form.
  const isDependent = f => f.dependsOn && fields.some(x => x.name === f.dependsOn);

  drawerForm.innerHTML = note + fields.map(f => {
    if (f.type === 'select') {
      const dependent = isDependent(f);
      return `
        <div class="field">
          <label for="f_${f.name}">${f.label}${f.required ? ' *' : ''}</label>
          <select id="f_${f.name}" name="${f.name}" ${f.required ? 'required' : ''} ${dependent ? 'disabled' : ''}>
            ${dependent ? optionsHtml([], f.waitText || 'Select above first') : optionsHtml(optionSets[f.name] || [], 'Select…')}
          </select>
        </div>`;
    }
    return `
      <div class="field">
        <label for="f_${f.name}">${f.label}${f.required ? ' *' : ''}</label>
        <input
          id="f_${f.name}"
          name="${f.name}"
          type="${f.type}"
          ${f.step ? `step="${f.step}"` : ''}
          ${f.minlength ? `minlength="${f.minlength}"` : ''}
          ${f.type === 'password' ? 'autocomplete="new-password"' : ''}
          ${f.placeholder ? `placeholder="${f.placeholder}"` : ''}
          ${f.required ? 'required' : ''}
        />
        ${f.hint ? `<p class="muted small" style="margin-top:4px;">${esc(f.hint)}</p>` : ''}
      </div>`;
  }).join('') + `<button type="submit" class="btn-primary">Save ${cfg.singular}</button>`;

  // Dependent selects: refill whenever the parent select changes.
  for (const f of fields.filter(isDependent)) {
    const parentSel = drawerForm.querySelector(`[name="${f.dependsOn}"]`);
    const childSel = drawerForm.querySelector(`[name="${f.name}"]`);
    parentSel.addEventListener('change', () => {
      const parentOpt = (optionSets[f.dependsOn] || []).find(o => String(o.value) === parentSel.value);
      if (!parentOpt) {
        childSel.innerHTML = optionsHtml([], f.waitText || 'Select above first');
        childSel.disabled = true;
        return;
      }
      const matches = (optionSets[f.name] || []).filter(o =>
        f.matches.every(([key, parentKey]) => parentOpt.raw[parentKey] != null && o.raw[key] === parentOpt.raw[parentKey]));
      childSel.innerHTML = optionsHtml(matches, matches.length ? 'Select…' : (f.emptyText || 'Nothing available'));
      childSel.disabled = matches.length === 0;
    });
  }

  drawerForm.onsubmit = (e) => handleCreate(e, view, cfg, fields);
}

function closeDrawer() {
  overlay.classList.remove('show');
  drawer.classList.remove('show');
}

async function handleCreate(e, view, cfg, fields) {
  e.preventDefault();
  const formData = new FormData(drawerForm);
  const payload = {};
  for (const f of fields) {
    const raw = formData.get(f.name);
    payload[f.name] = (f.type === 'number' || f.type === 'select') && raw !== null && raw !== ''
      ? (isNaN(Number(raw)) ? raw : Number(raw))
      : (raw || undefined);
  }
  // A student registering themselves: the form has no "student" field
  // (see openDrawer), so fill it in from the logged-in user.
  if (view === 'registrations' && ROLE === 'student') {
    payload.student_id = currentUser.person_id;
  }
  // Disabled (still-locked) selects are left out of the form data, so check
  // required fields ourselves and say which one is missing.
  const missing = fields.find(f => f.required && payload[f.name] === undefined);
  if (missing) {
    showToast(`${missing.label.replace(/ \(.*\)$/, '')} is required`, true);
    return;
  }
  try {
    const result = await apiCreate(cfg.endpoint, payload);
    showToast(result.message || `${cfg.singular} added`);
    closeDrawer();
    loadTable(view);
  } catch (err) {
    showToast(err.message, true);
  }
}

/* ---------- Change my password ----------
   Any logged-in user can pick their own password (admin-created accounts start
   with the password the admin typed). The server revokes the current token on
   success, so we send the user back to the login page. */
document.getElementById('changePwBtn').addEventListener('click', () => {
  drawerTitle.textContent = 'Change password';
  drawerForm.innerHTML = `
    <div class="field">
      <label for="pw_current">Current password *</label>
      <input id="pw_current" type="password" autocomplete="current-password" required />
    </div>
    <div class="field">
      <label for="pw_new">New password *</label>
      <input id="pw_new" type="password" autocomplete="new-password" minlength="6" required />
      <p class="muted small" style="margin-top:4px;">At least 6 characters.</p>
    </div>
    <div class="field">
      <label for="pw_confirm">Confirm new password *</label>
      <input id="pw_confirm" type="password" autocomplete="new-password" minlength="6" required />
    </div>
    <button type="submit" class="btn-primary">Change password</button>`;
  drawerForm.onsubmit = async (e) => {
    e.preventDefault();
    const current_password = document.getElementById('pw_current').value;
    const new_password = document.getElementById('pw_new').value;
    if (new_password !== document.getElementById('pw_confirm').value) {
      showToast('The new passwords do not match', true);
      return;
    }
    try {
      await apiCreate('auth/change-password', { current_password, new_password });
      // the server revoked this session; sign in again with the new password
      localStorage.removeItem('token');
      localStorage.removeItem('user');
      window.location.href = 'login.html';
    } catch (err) {
      showToast(err.message, true);
    }
  };
  overlay.classList.add('show');
  drawer.classList.add('show');
});

/* ---------- Toast ---------- */
let toastTimer;
function showToast(msg, isError = false) {
  const toast = document.getElementById('toast');
  toast.textContent = msg;
  toast.classList.toggle('err', isError);
  toast.classList.add('show');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => toast.classList.remove('show'), 2800);
}

/* ---------- DB health check ---------- */
async function checkHealth() {
  const el = document.getElementById('dbStatus');
  try {
    const res = await fetch(`${API}/health`);
    const data = await res.json();
    if (data.status === 'ok') {
      el.classList.add('ok');
      el.innerHTML = `<span class="dot"></span> DB connected`;
    } else {
      throw new Error();
    }
  } catch {
    el.classList.add('err');
    el.innerHTML = `<span class="dot"></span> DB unreachable`;
  }
}

/* ---------- Init ---------- */
checkHealth();
loadDashboard();
