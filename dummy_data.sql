-- ==========================================================
-- Dummy / Seed Data for University Management System
-- IDEMPOTENT — safe to run multiple times, in any state. No
-- hardcoded IDs: every INSERT looks up the real ID through a
-- natural key (email, course_code, dept_name, ...) and is
-- guarded with WHERE NOT EXISTS, so re-running never creates
-- duplicates and never breaks on identity-value drift.
--
-- Run this AFTER schema.sql (which seeds 3 departments).
--
-- WHAT IS IN HERE
--   7 departments, 2 admins, 22 faculty, 63 students, 90 courses,
--   225 classes (offerings), 330 registrations, exams, payments,
--   scholarships, advisors, notices.
--
-- "CURRENT SEMESTER" = Jul-Dec 2026. Classes carry BOTH academic_year and
-- offering_period, so the same course appears more than once, even inside
-- one year, e.g. CSE301 ran Jan-Jun 2026 (graded, for the batch that has
-- since moved on) and Jul-Dec 2026 (the current batch).
--   * students are in their CURRENT level-term (Jul-Dec 2026 classes:
--     APPROVED, a few PENDING / REJECTED so the approval queue has content)
--   * their previous level-term(s) sit in Jan-Jun 2026 / Jul-Dec 2025
--     classes with APPROVED registrations and final grades (so CGPA works)
--
-- DEMO LOGIN ACCOUNTS (development only — see LOGIN_INFO.md for all of them)
--   every student  ->  password  student123
--   every faculty  ->  password  faculty123
--   every admin    ->  password  admin123
--   admin@example.com, registrar@example.com          (admins)
--   kamrul.hasan@example.com                          (faculty, CSE)
--   rafiul.student@example.com                        (student, CSE, L3T1)
-- ==========================================================

SET DEFINE OFF;

-- ----------------------------------------------------------
-- 1. DEPARTMENT — keyed by dept_name (schema.sql already seeds CSE, EEE, BIS)
-- ----------------------------------------------------------
INSERT INTO DEPARTMENT (dept_name)
SELECT 'Civil Engineering' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM DEPARTMENT WHERE dept_name = 'Civil Engineering');

INSERT INTO DEPARTMENT (dept_name)
SELECT 'Mechanical Engineering' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM DEPARTMENT WHERE dept_name = 'Mechanical Engineering');

INSERT INTO DEPARTMENT (dept_name)
SELECT 'Chemical Engineering' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM DEPARTMENT WHERE dept_name = 'Chemical Engineering');

INSERT INTO DEPARTMENT (dept_name)
SELECT 'Mathematics' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM DEPARTMENT WHERE dept_name = 'Mathematics');

-- ----------------------------------------------------------
-- 2. PERSON — keyed by email (unique)
-- ----------------------------------------------------------
INSERT INTO PERSON (name, email)
SELECT v.name, v.email
FROM (
  SELECT 'System Admin' name, 'admin@example.com' email FROM DUAL
  UNION ALL
  SELECT 'Registrar Office', 'registrar@example.com' FROM DUAL
  UNION ALL
  SELECT 'Dr. Kamrul Hasan', 'kamrul.hasan@example.com' FROM DUAL
  UNION ALL
  SELECT 'Dr. Mahbub Alam', 'mahbub.alam@example.com' FROM DUAL
  UNION ALL
  SELECT 'Dr. Sabrina Chowdhury', 'sabrina.chowdhury@example.com' FROM DUAL
  UNION ALL
  SELECT 'Imran Hossain', 'imran.hossain@example.com' FROM DUAL
  UNION ALL
  SELECT 'Dr. Farzana Rahman', 'farzana.rahman@example.com' FROM DUAL
  UNION ALL
  SELECT 'Dr. Rezaul Karim', 'rezaul.karim@example.com' FROM DUAL
  UNION ALL
  SELECT 'Nazmul Huda', 'nazmul.huda@example.com' FROM DUAL
  UNION ALL
  SELECT 'Dr. Shirin Akter', 'shirin.akter@example.com' FROM DUAL
  UNION ALL
  SELECT 'Arif Mahmud', 'arif.mahmud@example.com' FROM DUAL
  UNION ALL
  SELECT 'Tasnim Jahan', 'tasnim.jahan@example.com' FROM DUAL
  UNION ALL
  SELECT 'Dr. Anisur Rahman', 'anisur.rahman@example.com' FROM DUAL
  UNION ALL
  SELECT 'Dr. Mahfuza Khatun', 'mahfuza.khatun@example.com' FROM DUAL
  UNION ALL
  SELECT 'Shafiqul Islam', 'shafiqul.islam@example.com' FROM DUAL
  UNION ALL
  SELECT 'Dr. Habibur Rahman', 'habibur.rahman@example.com' FROM DUAL
  UNION ALL
  SELECT 'Sajjad Hossain', 'sajjad.hossain@example.com' FROM DUAL
  UNION ALL
  SELECT 'Ferdous Ahmed', 'ferdous.ahmed@example.com' FROM DUAL
  UNION ALL
  SELECT 'Dr. Nasrin Sultana', 'nasrin.sultana@example.com' FROM DUAL
  UNION ALL
  SELECT 'Dr. Monirul Islam', 'monirul.islam@example.com' FROM DUAL
  UNION ALL
  SELECT 'Rashed Khan', 'rashed.khan@example.com' FROM DUAL
  UNION ALL
  SELECT 'Dr. Kabir Uddin', 'kabir.uddin@example.com' FROM DUAL
  UNION ALL
  SELECT 'Dr. Salma Begum', 'salma.begum@example.com' FROM DUAL
  UNION ALL
  SELECT 'Jahid Hasan', 'jahid.hasan@example.com' FROM DUAL
  UNION ALL
  SELECT 'Ayesha Siddika', 'ayesha.siddika@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Mahir Faisal', 'mahir.faisal@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Sadia Afrin', 'sadia.afrin@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Omar Faruk', 'omar.faruk@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Lamia Tabassum', 'lamia.tabassum@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Zubayer Rahman', 'zubayer.rahman@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Rafiul Islam', 'rafiul.student@example.com' FROM DUAL
  UNION ALL
  SELECT 'Nusrat Jahan', 'nusrat.student@example.com' FROM DUAL
  UNION ALL
  SELECT 'Tahsin Reza', 'tahsin.reza@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Fahim Shahriar', 'fahim.shahriar@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Maliha Karim', 'maliha.karim@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Rakib Hasan', 'rakib.hasan@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Sumaiya Akter', 'sumaiya.akter@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Nabila Islam', 'nabila.islam@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Tanvir Ahmed', 'tanvir.student@example.com' FROM DUAL
  UNION ALL
  SELECT 'Shakib Chowdhury', 'shakib.chowdhury@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Tahmina Sultana', 'tahmina.sultana@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Arman Kabir', 'arman.kabir@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Anika Tahsin', 'anika.tahsin@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Rifat Hossain', 'rifat.hossain@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Mim Akter', 'mim.akter@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Sabbir Ahmed', 'sabbir.ahmed@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Farhana Yasmin', 'farhana.yasmin@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Nayeem Uddin', 'nayeem.uddin@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Israt Jahan', 'israt.jahan@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Tawhid Alam', 'tawhid.alam@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Sharmin Nahar', 'sharmin.nahar@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Jubayer Hossain', 'jubayer.hossain@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Raisa Chowdhury', 'raisa.chowdhury@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Mehedi Hasan', 'mehedi.hasan@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Tasfia Rahman', 'tasfia.rahman@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Asif Iqbal', 'asif.iqbal@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Sanjida Khatun', 'sanjida.khatun@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Rubel Mia', 'rubel.mia@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Nadia Sultana', 'nadia.sultana@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Fardin Ahsan', 'fardin.ahsan@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Habib Ullah', 'habib.ullah@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Puja Das', 'puja.das@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Mostafizur Rahman', 'mostafizur.rahman@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Ishrat Zaman', 'ishrat.zaman@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Kawsar Ahmed', 'kawsar.ahmed@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Rumana Parvin', 'rumana.parvin@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Sourav Saha', 'sourav.saha@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Mou Akter', 'mou.akter@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Tanjim Hossain', 'tanjim.hossain@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Shadman Sakib', 'shadman.sakib@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Anisha Rahman', 'anisha.rahman@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Rony Sarker', 'rony.sarker@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Bushra Haque', 'bushra.haque@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Emon Hossain', 'emon.hossain@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Shabnam Mustary', 'shabnam.mustary@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Al Amin', 'al.amin@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Jannatul Ferdous', 'jannatul.ferdous@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Rayhan Kabir', 'rayhan.kabir@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Munira Sultana', 'munira.sultana@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Shohel Rana', 'shohel.rana@student.example.com' FROM DUAL
) v
WHERE NOT EXISTS (SELECT 1 FROM PERSON p WHERE p.email = v.email)
;

INSERT INTO PERSON (name, email)
SELECT v.name, v.email
FROM (
  SELECT 'Nishat Tasnim' name, 'nishat.tasnim@student.example.com' email FROM DUAL
  UNION ALL
  SELECT 'Foysal Ahmed', 'foysal.ahmed@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Riya Ghosh', 'riya.ghosh@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Imtiaz Ahmed', 'imtiaz.ahmed@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Sultana Razia', 'sultana.razia@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Mahadi Hasan', 'mahadi.hasan@student.example.com' FROM DUAL
  UNION ALL
  SELECT 'Urmi Akter', 'urmi.akter@student.example.com' FROM DUAL
) v
WHERE NOT EXISTS (SELECT 1 FROM PERSON p WHERE p.email = v.email)
;

-- ----------------------------------------------------------
-- 3. PERSONAL_INFO — 1:1 with PERSON, looked up by email
-- ----------------------------------------------------------
INSERT INTO PERSONAL_INFO (contact, blood_group, permanent_address, emergency_contact, person_id)
SELECT v.contact, v.blood, v.addr, v.emerg, p.person_id
FROM (
  SELECT 'admin@example.com' email, '01711000000' contact, 'A+' blood, 'Dhaka, Bangladesh' addr, '01711005000' emerg FROM DUAL
  UNION ALL
  SELECT 'registrar@example.com', '01711000137', 'B+', 'Chattogram, Bangladesh', '01711005137' FROM DUAL
  UNION ALL
  SELECT 'kamrul.hasan@example.com', '01711000274', 'O+', 'Sylhet, Bangladesh', '01711005274' FROM DUAL
  UNION ALL
  SELECT 'mahbub.alam@example.com', '01711000411', 'AB+', 'Rajshahi, Bangladesh', '01711005411' FROM DUAL
  UNION ALL
  SELECT 'sabrina.chowdhury@example.com', '01711000548', 'A-', 'Khulna, Bangladesh', '01711005548' FROM DUAL
  UNION ALL
  SELECT 'imran.hossain@example.com', '01711000685', 'B-', 'Barishal, Bangladesh', '01711005685' FROM DUAL
  UNION ALL
  SELECT 'farzana.rahman@example.com', '01711000822', 'O-', 'Rangpur, Bangladesh', '01711005822' FROM DUAL
  UNION ALL
  SELECT 'rezaul.karim@example.com', '01711000959', 'AB-', 'Cumilla, Bangladesh', '01711005959' FROM DUAL
  UNION ALL
  SELECT 'nazmul.huda@example.com', '01711001096', 'A+', 'Mymensingh, Bangladesh', '01711006096' FROM DUAL
  UNION ALL
  SELECT 'shirin.akter@example.com', '01711001233', 'B+', 'Bogura, Bangladesh', '01711006233' FROM DUAL
  UNION ALL
  SELECT 'arif.mahmud@example.com', '01711001370', 'O+', 'Dhaka, Bangladesh', '01711006370' FROM DUAL
  UNION ALL
  SELECT 'tasnim.jahan@example.com', '01711001507', 'AB+', 'Chattogram, Bangladesh', '01711006507' FROM DUAL
  UNION ALL
  SELECT 'anisur.rahman@example.com', '01711001644', 'A-', 'Sylhet, Bangladesh', '01711006644' FROM DUAL
  UNION ALL
  SELECT 'mahfuza.khatun@example.com', '01711001781', 'B-', 'Rajshahi, Bangladesh', '01711006781' FROM DUAL
  UNION ALL
  SELECT 'shafiqul.islam@example.com', '01711001918', 'O-', 'Khulna, Bangladesh', '01711006918' FROM DUAL
  UNION ALL
  SELECT 'habibur.rahman@example.com', '01711002055', 'AB-', 'Barishal, Bangladesh', '01711007055' FROM DUAL
  UNION ALL
  SELECT 'sajjad.hossain@example.com', '01711002192', 'A+', 'Rangpur, Bangladesh', '01711007192' FROM DUAL
  UNION ALL
  SELECT 'ferdous.ahmed@example.com', '01711002329', 'B+', 'Cumilla, Bangladesh', '01711007329' FROM DUAL
  UNION ALL
  SELECT 'nasrin.sultana@example.com', '01711002466', 'O+', 'Mymensingh, Bangladesh', '01711007466' FROM DUAL
  UNION ALL
  SELECT 'monirul.islam@example.com', '01711002603', 'AB+', 'Bogura, Bangladesh', '01711007603' FROM DUAL
  UNION ALL
  SELECT 'rashed.khan@example.com', '01711002740', 'A-', 'Dhaka, Bangladesh', '01711007740' FROM DUAL
  UNION ALL
  SELECT 'kabir.uddin@example.com', '01711002877', 'B-', 'Chattogram, Bangladesh', '01711007877' FROM DUAL
  UNION ALL
  SELECT 'salma.begum@example.com', '01711003014', 'O-', 'Sylhet, Bangladesh', '01711008014' FROM DUAL
  UNION ALL
  SELECT 'jahid.hasan@example.com', '01711003151', 'AB-', 'Rajshahi, Bangladesh', '01711008151' FROM DUAL
  UNION ALL
  SELECT 'ayesha.siddika@student.example.com', '01711003288', 'A+', 'Khulna, Bangladesh', '01711008288' FROM DUAL
  UNION ALL
  SELECT 'mahir.faisal@student.example.com', '01711003425', 'B+', 'Barishal, Bangladesh', '01711008425' FROM DUAL
  UNION ALL
  SELECT 'sadia.afrin@student.example.com', '01711003562', 'O+', 'Rangpur, Bangladesh', '01711008562' FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', '01711003699', 'AB+', 'Cumilla, Bangladesh', '01711008699' FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', '01711003836', 'A-', 'Mymensingh, Bangladesh', '01711008836' FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', '01711003973', 'B-', 'Bogura, Bangladesh', '01711008973' FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', '01710000001', 'B+', 'Dhaka, Bangladesh', '01710000099' FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', '01710000002', 'A+', 'Chattogram, Bangladesh', '01710000098' FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', '01711004384', 'A+', 'Sylhet, Bangladesh', '01711009384' FROM DUAL
  UNION ALL
  SELECT 'fahim.shahriar@student.example.com', '01711004521', 'B+', 'Rajshahi, Bangladesh', '01711009521' FROM DUAL
  UNION ALL
  SELECT 'maliha.karim@student.example.com', '01711004658', 'O+', 'Khulna, Bangladesh', '01711009658' FROM DUAL
  UNION ALL
  SELECT 'rakib.hasan@student.example.com', '01711004795', 'AB+', 'Barishal, Bangladesh', '01711009795' FROM DUAL
  UNION ALL
  SELECT 'sumaiya.akter@student.example.com', '01711004932', 'A-', 'Rangpur, Bangladesh', '01711009932' FROM DUAL
  UNION ALL
  SELECT 'nabila.islam@student.example.com', '01711005069', 'B-', 'Cumilla, Bangladesh', '01711010069' FROM DUAL
  UNION ALL
  SELECT 'tanvir.student@example.com', '01710000003', 'O+', 'Sylhet, Bangladesh', '01710000097' FROM DUAL
  UNION ALL
  SELECT 'shakib.chowdhury@student.example.com', '01711005343', 'AB-', 'Bogura, Bangladesh', '01711010343' FROM DUAL
  UNION ALL
  SELECT 'tahmina.sultana@student.example.com', '01711005480', 'A+', 'Dhaka, Bangladesh', '01711010480' FROM DUAL
  UNION ALL
  SELECT 'arman.kabir@student.example.com', '01711005617', 'B+', 'Chattogram, Bangladesh', '01711010617' FROM DUAL
  UNION ALL
  SELECT 'anika.tahsin@student.example.com', '01711005754', 'O+', 'Sylhet, Bangladesh', '01711010754' FROM DUAL
  UNION ALL
  SELECT 'rifat.hossain@student.example.com', '01711005891', 'AB+', 'Rajshahi, Bangladesh', '01711010891' FROM DUAL
  UNION ALL
  SELECT 'mim.akter@student.example.com', '01711006028', 'A-', 'Khulna, Bangladesh', '01711011028' FROM DUAL
  UNION ALL
  SELECT 'sabbir.ahmed@student.example.com', '01711006165', 'B-', 'Barishal, Bangladesh', '01711011165' FROM DUAL
  UNION ALL
  SELECT 'farhana.yasmin@student.example.com', '01711006302', 'O-', 'Rangpur, Bangladesh', '01711011302' FROM DUAL
  UNION ALL
  SELECT 'nayeem.uddin@student.example.com', '01711006439', 'AB-', 'Cumilla, Bangladesh', '01711011439' FROM DUAL
  UNION ALL
  SELECT 'israt.jahan@student.example.com', '01711006576', 'A+', 'Mymensingh, Bangladesh', '01711011576' FROM DUAL
  UNION ALL
  SELECT 'tawhid.alam@student.example.com', '01711006713', 'B+', 'Bogura, Bangladesh', '01711011713' FROM DUAL
  UNION ALL
  SELECT 'sharmin.nahar@student.example.com', '01711006850', 'O+', 'Dhaka, Bangladesh', '01711011850' FROM DUAL
  UNION ALL
  SELECT 'jubayer.hossain@student.example.com', '01711006987', 'AB+', 'Chattogram, Bangladesh', '01711011987' FROM DUAL
  UNION ALL
  SELECT 'raisa.chowdhury@student.example.com', '01711007124', 'A-', 'Sylhet, Bangladesh', '01711012124' FROM DUAL
  UNION ALL
  SELECT 'mehedi.hasan@student.example.com', '01711007261', 'B-', 'Rajshahi, Bangladesh', '01711012261' FROM DUAL
  UNION ALL
  SELECT 'tasfia.rahman@student.example.com', '01711007398', 'O-', 'Khulna, Bangladesh', '01711012398' FROM DUAL
  UNION ALL
  SELECT 'asif.iqbal@student.example.com', '01711007535', 'AB-', 'Barishal, Bangladesh', '01711012535' FROM DUAL
  UNION ALL
  SELECT 'sanjida.khatun@student.example.com', '01711007672', 'A+', 'Rangpur, Bangladesh', '01711012672' FROM DUAL
  UNION ALL
  SELECT 'rubel.mia@student.example.com', '01711007809', 'B+', 'Cumilla, Bangladesh', '01711012809' FROM DUAL
  UNION ALL
  SELECT 'nadia.sultana@student.example.com', '01711007946', 'O+', 'Mymensingh, Bangladesh', '01711012946' FROM DUAL
  UNION ALL
  SELECT 'fardin.ahsan@student.example.com', '01711008083', 'AB+', 'Bogura, Bangladesh', '01711013083' FROM DUAL
  UNION ALL
  SELECT 'habib.ullah@student.example.com', '01711008220', 'A-', 'Dhaka, Bangladesh', '01711013220' FROM DUAL
  UNION ALL
  SELECT 'puja.das@student.example.com', '01711008357', 'B-', 'Chattogram, Bangladesh', '01711013357' FROM DUAL
  UNION ALL
  SELECT 'mostafizur.rahman@student.example.com', '01711008494', 'O-', 'Sylhet, Bangladesh', '01711013494' FROM DUAL
  UNION ALL
  SELECT 'ishrat.zaman@student.example.com', '01711008631', 'AB-', 'Rajshahi, Bangladesh', '01711013631' FROM DUAL
  UNION ALL
  SELECT 'kawsar.ahmed@student.example.com', '01711008768', 'A+', 'Khulna, Bangladesh', '01711013768' FROM DUAL
  UNION ALL
  SELECT 'rumana.parvin@student.example.com', '01711008905', 'B+', 'Barishal, Bangladesh', '01711013905' FROM DUAL
  UNION ALL
  SELECT 'sourav.saha@student.example.com', '01711009042', 'O+', 'Rangpur, Bangladesh', '01711014042' FROM DUAL
  UNION ALL
  SELECT 'mou.akter@student.example.com', '01711009179', 'AB+', 'Cumilla, Bangladesh', '01711014179' FROM DUAL
  UNION ALL
  SELECT 'tanjim.hossain@student.example.com', '01711009316', 'A-', 'Mymensingh, Bangladesh', '01711014316' FROM DUAL
  UNION ALL
  SELECT 'shadman.sakib@student.example.com', '01711009453', 'B-', 'Bogura, Bangladesh', '01711014453' FROM DUAL
  UNION ALL
  SELECT 'anisha.rahman@student.example.com', '01711009590', 'O-', 'Dhaka, Bangladesh', '01711014590' FROM DUAL
  UNION ALL
  SELECT 'rony.sarker@student.example.com', '01711009727', 'AB-', 'Chattogram, Bangladesh', '01711014727' FROM DUAL
  UNION ALL
  SELECT 'bushra.haque@student.example.com', '01711009864', 'A+', 'Sylhet, Bangladesh', '01711014864' FROM DUAL
  UNION ALL
  SELECT 'emon.hossain@student.example.com', '01711010001', 'B+', 'Rajshahi, Bangladesh', '01711015001' FROM DUAL
  UNION ALL
  SELECT 'shabnam.mustary@student.example.com', '01711010138', 'O+', 'Khulna, Bangladesh', '01711015138' FROM DUAL
  UNION ALL
  SELECT 'al.amin@student.example.com', '01711010275', 'AB+', 'Barishal, Bangladesh', '01711015275' FROM DUAL
  UNION ALL
  SELECT 'jannatul.ferdous@student.example.com', '01711010412', 'A-', 'Rangpur, Bangladesh', '01711015412' FROM DUAL
  UNION ALL
  SELECT 'rayhan.kabir@student.example.com', '01711010549', 'B-', 'Cumilla, Bangladesh', '01711015549' FROM DUAL
  UNION ALL
  SELECT 'munira.sultana@student.example.com', '01711010686', 'O-', 'Mymensingh, Bangladesh', '01711015686' FROM DUAL
  UNION ALL
  SELECT 'shohel.rana@student.example.com', '01711010823', 'AB-', 'Bogura, Bangladesh', '01711015823' FROM DUAL
) v
JOIN PERSON p ON p.email = v.email
WHERE NOT EXISTS (SELECT 1 FROM PERSONAL_INFO pi WHERE pi.person_id = p.person_id)
;

INSERT INTO PERSONAL_INFO (contact, blood_group, permanent_address, emergency_contact, person_id)
SELECT v.contact, v.blood, v.addr, v.emerg, p.person_id
FROM (
  SELECT 'nishat.tasnim@student.example.com' email, '01711010960' contact, 'A+' blood, 'Dhaka, Bangladesh' addr, '01711015960' emerg FROM DUAL
  UNION ALL
  SELECT 'foysal.ahmed@student.example.com', '01711011097', 'B+', 'Chattogram, Bangladesh', '01711016097' FROM DUAL
  UNION ALL
  SELECT 'riya.ghosh@student.example.com', '01711011234', 'O+', 'Sylhet, Bangladesh', '01711016234' FROM DUAL
  UNION ALL
  SELECT 'imtiaz.ahmed@student.example.com', '01711011371', 'AB+', 'Rajshahi, Bangladesh', '01711016371' FROM DUAL
  UNION ALL
  SELECT 'sultana.razia@student.example.com', '01711011508', 'A-', 'Khulna, Bangladesh', '01711016508' FROM DUAL
  UNION ALL
  SELECT 'mahadi.hasan@student.example.com', '01711011645', 'B-', 'Barishal, Bangladesh', '01711016645' FROM DUAL
  UNION ALL
  SELECT 'urmi.akter@student.example.com', '01711011782', 'O-', 'Rangpur, Bangladesh', '01711016782' FROM DUAL
) v
JOIN PERSON p ON p.email = v.email
WHERE NOT EXISTS (SELECT 1 FROM PERSONAL_INFO pi WHERE pi.person_id = p.person_id)
;

-- ----------------------------------------------------------
-- 4. USER_ACCOUNT — bcrypt hashes of the DEMO passwords listed at the top.
--    Development only: remove / change these before any real deployment.
-- ----------------------------------------------------------
INSERT INTO USER_ACCOUNT (password_hash, role, person_id)
SELECT v.pwhash, v.role, p.person_id
FROM (
  SELECT 'admin@example.com' email, 'admin' role, '$2b$10$8GgWhYxIfvBOX3l5PeOjU.OQaiJ3nydDhrFnWNp84.pI.cCZvbGW6' pwhash FROM DUAL
  UNION ALL
  SELECT 'registrar@example.com', 'admin', '$2b$10$fbZK6/nGUEAnMJkWFon.jOeiEZVCXK0KHQ523RrBoQn3ilLBxZV5q' FROM DUAL
  UNION ALL
  SELECT 'kamrul.hasan@example.com', 'faculty', '$2b$10$/N9rBuaqpTZwx9ncA0R91ubm5U32juazmkqLbxfm5g3gwoUEkAMr.' FROM DUAL
  UNION ALL
  SELECT 'mahbub.alam@example.com', 'faculty', '$2b$10$ddq9WvLIoots6IsbXmKCjOxcimJI7WGEvdGA0E8Musgt3Xnl5kF4G' FROM DUAL
  UNION ALL
  SELECT 'sabrina.chowdhury@example.com', 'faculty', '$2b$10$jSArE8bjiLTdNQKgRpMf5.ELbE3EEMwluZZPvAP66SgkLuCdqVbR.' FROM DUAL
  UNION ALL
  SELECT 'imran.hossain@example.com', 'faculty', '$2b$10$vl3TCaiVWurrCHY5lhQGuOJPSYKg6F5W6GmF2ct37aoDRPO3y/Dg2' FROM DUAL
  UNION ALL
  SELECT 'farzana.rahman@example.com', 'faculty', '$2b$10$5LsAieMuts2QlDH2aJ6trO88YixVJkebQeigw8mHjQWWbHghI2Bp2' FROM DUAL
  UNION ALL
  SELECT 'rezaul.karim@example.com', 'faculty', '$2b$10$ynZ85EyR28pv5UDD/eE92uq78rmgozjhNJzXGM/Bc8cx5eaHAwWsC' FROM DUAL
  UNION ALL
  SELECT 'nazmul.huda@example.com', 'faculty', '$2b$10$CTKFPjP0x2C.6rfd8doLnON8QJv9IVM.ywr5anoYox4.LrA4SWqqO' FROM DUAL
  UNION ALL
  SELECT 'shirin.akter@example.com', 'faculty', '$2b$10$KWMav/NzqyPJiPzbqfFjBOA2N1fg/cPM6qLIMp7zj8aYtgrQXvnn2' FROM DUAL
  UNION ALL
  SELECT 'arif.mahmud@example.com', 'faculty', '$2b$10$bTV4hfdhTPGd0AflFqqYq.5nLQFI/X2ybJkxuwZZcQcZ8ZhNRspZu' FROM DUAL
  UNION ALL
  SELECT 'tasnim.jahan@example.com', 'faculty', '$2b$10$aAReLbGjX7yFtdRzjTFFueGR5DRbD8UlKiGa74pGIP.p2Ck2hjxeW' FROM DUAL
  UNION ALL
  SELECT 'anisur.rahman@example.com', 'faculty', '$2b$10$xB88K02Wxjp.FgV4FSX6tOmdqlqbxTAZF.ELVx2zvv.5pg1N1leTy' FROM DUAL
  UNION ALL
  SELECT 'mahfuza.khatun@example.com', 'faculty', '$2b$10$oKvc4G3VguiluhJ9eg8XEeGIStyVieptfchv7.Lr32RYdGeaB15kW' FROM DUAL
  UNION ALL
  SELECT 'shafiqul.islam@example.com', 'faculty', '$2b$10$x7jxbkx.FtQQMHCjSWw1nexMRl3Z7YXniKYpI6e1NnGMkgsAWdgMO' FROM DUAL
  UNION ALL
  SELECT 'habibur.rahman@example.com', 'faculty', '$2b$10$AG1Jx7wthf8.4GdzmYnTOOayZD67pGoZ/IIoPhwsnSlJCp2TqWbd.' FROM DUAL
  UNION ALL
  SELECT 'sajjad.hossain@example.com', 'faculty', '$2b$10$w3YQhi.d8CTdYhUuCdOFguL.5jTxKPiuryCPGvSL1JVk/SvzQtLrW' FROM DUAL
  UNION ALL
  SELECT 'ferdous.ahmed@example.com', 'faculty', '$2b$10$Y5TOucH2PIOHdBby6OJFy.xgPejb5RGrSBHkXUsrKoEFjxt.N00re' FROM DUAL
  UNION ALL
  SELECT 'nasrin.sultana@example.com', 'faculty', '$2b$10$xW9GNfA86MU.Uzx5m.hhOeo2hGqMv7jK2GY9tQKepd2Pn/ODXP4F2' FROM DUAL
  UNION ALL
  SELECT 'monirul.islam@example.com', 'faculty', '$2b$10$kz6W3Ckj0p0CGmUU5SU1s.43w/EDpaBAg/N7fPBjx/MFCclwqme.G' FROM DUAL
  UNION ALL
  SELECT 'rashed.khan@example.com', 'faculty', '$2b$10$v8o3vIngyoH.iJimWbsGaeHCx4GfRsosI1m.YKf0BoirGc08kr7YO' FROM DUAL
  UNION ALL
  SELECT 'kabir.uddin@example.com', 'faculty', '$2b$10$Feb2ISmrxmj.kn8KEmSCJu03QTIEeapxSXhlmYrk54m5UETBoFdES' FROM DUAL
  UNION ALL
  SELECT 'salma.begum@example.com', 'faculty', '$2b$10$kJpwk87HGtHdmBexcE6GNOB0YVGUnfckBG69Tz82Q086x8YKgcec6' FROM DUAL
  UNION ALL
  SELECT 'jahid.hasan@example.com', 'faculty', '$2b$10$VjI7e0ST933/j05FSdqS4e6aUJqdzgDolYqbURGTujBp5X0SDHNSC' FROM DUAL
  UNION ALL
  SELECT 'ayesha.siddika@student.example.com', 'student', '$2b$10$nJZfhv0JNvFW.bGqeHRWE.nUZWxhmFwwlLY9kHfe24W/VCcnudCZS' FROM DUAL
  UNION ALL
  SELECT 'mahir.faisal@student.example.com', 'student', '$2b$10$HM0ysIoyiCeV2nJ4hUaJqeGX2XkF8u1C2Rzvz.EO3eVgRXFJlm7W2' FROM DUAL
  UNION ALL
  SELECT 'sadia.afrin@student.example.com', 'student', '$2b$10$JN2BDJMb44UTlxpu.xgSNuSUZZBiza/.ieeB/myiMYEMzq2BZvDH2' FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'student', '$2b$10$Xx7TyhAuJJ1xdzyivm2zMOaElgnXgp3YOE5tiqYqMgbn0hNadQ0aq' FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', 'student', '$2b$10$EvreE.wl2XOdCYE6/TG3m.o.jXBLv5oDXyX0mrtlHmmMde0qAymAC' FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'student', '$2b$10$LrPIkxE3PhzG2MGyq0L99eRjf.dzk8TmUnpwuLG1I2joA45BsclFm' FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 'student', '$2b$10$0quIA4u9s9amgzQTjNVNweyX4cw3tAelvftCvyo4vzp0Yse0vm8/i' FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', 'student', '$2b$10$IsVHOfHQVvPMSQHvWUxv1.1oZ61kB6.PAT1meTuDKYIGZEnAcbDiO' FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', 'student', '$2b$10$SYe.RXFkskupXZbL21YyEuGdwt1rHqEF.LKNMTQ7V3zxMSzMuB2gW' FROM DUAL
  UNION ALL
  SELECT 'fahim.shahriar@student.example.com', 'student', '$2b$10$mSUsV9N79S29hfrEw/RVM.TSOuuT.KNYjXkkeGmvaRkJvi8FVwJcm' FROM DUAL
  UNION ALL
  SELECT 'maliha.karim@student.example.com', 'student', '$2b$10$NkcTZ/rkTeflIamJNKewDeu1YvG.qVjrD8L/790YFl9dsvwBUB/w2' FROM DUAL
  UNION ALL
  SELECT 'rakib.hasan@student.example.com', 'student', '$2b$10$tFEFh7JrYkTtXtTC/HfLK.qNy.WbAoIz.Qfye.apQ1OpvdcfI3RhO' FROM DUAL
  UNION ALL
  SELECT 'sumaiya.akter@student.example.com', 'student', '$2b$10$ZogOHlEMoZOUqa7J0.KcaehfN5QcOA53/fF.ec8dGt/k9imcGGT26' FROM DUAL
  UNION ALL
  SELECT 'nabila.islam@student.example.com', 'student', '$2b$10$wbLxmVHhamvGz/AaFYxEM.VVIQg6YGAT906VAlay5Jrq05mLYwjL6' FROM DUAL
  UNION ALL
  SELECT 'tanvir.student@example.com', 'student', '$2b$10$cOtscgi.iTkyi52jQetdq.JqXoE6PwHD.ioZuW4c8KWfuImTQRi4e' FROM DUAL
  UNION ALL
  SELECT 'shakib.chowdhury@student.example.com', 'student', '$2b$10$tsmYK/z8YmNFBigstm86FO0UBlB1q7yZG8OZATwQaxWW.8he6vEb6' FROM DUAL
  UNION ALL
  SELECT 'tahmina.sultana@student.example.com', 'student', '$2b$10$V.sOEipceh4EaK25fCTYVuOpWDDkZLkW2o9dRH8xEOzRNhJg0NXRe' FROM DUAL
  UNION ALL
  SELECT 'arman.kabir@student.example.com', 'student', '$2b$10$oWRuLPNMRBd6IlKZJQsMTetQqA3ivMiIBO2wOGnZXaF4avw1e1ln.' FROM DUAL
  UNION ALL
  SELECT 'anika.tahsin@student.example.com', 'student', '$2b$10$xYemGPSHD.VIt6In8T1P8en0Bd/mPCOh5ipiwhK6tJmJ..JHdTY96' FROM DUAL
  UNION ALL
  SELECT 'rifat.hossain@student.example.com', 'student', '$2b$10$R9CZdj3H3nU14Y4eBBz2IutT8VqQvai0/p8.JK4tLv8SPa7iZ3HL.' FROM DUAL
  UNION ALL
  SELECT 'mim.akter@student.example.com', 'student', '$2b$10$PRU5HF4vEF6t8RoKotoJNubHO0tpLZ6676HgGIqpk27q2INP8x6c.' FROM DUAL
  UNION ALL
  SELECT 'sabbir.ahmed@student.example.com', 'student', '$2b$10$jGplMXXqG9M/wrIOrds7MOcmFqb4PI3EhSMLkdnTIjKx0QyQLjtxO' FROM DUAL
  UNION ALL
  SELECT 'farhana.yasmin@student.example.com', 'student', '$2b$10$MaNpXDKD1NORsWJ2neg7UeF1bMvnf9ZY6ZY2tAC1Qr2mEVY8bons6' FROM DUAL
  UNION ALL
  SELECT 'nayeem.uddin@student.example.com', 'student', '$2b$10$EgBnVlbEsTj/ZIcJym.W1.2YZ9jH6/gQuHnKB9ZaAwlYlYMGh5CCG' FROM DUAL
  UNION ALL
  SELECT 'israt.jahan@student.example.com', 'student', '$2b$10$hmEjeVSApQXMNPy9dwKvcOtUD7W7Wq8uEFrUZL7Y9N9lAL4XZjR7W' FROM DUAL
  UNION ALL
  SELECT 'tawhid.alam@student.example.com', 'student', '$2b$10$4nP.15QUjpNmS8/RlIH9i.XTmBA5FeecFkIdX2.TXWMaxzeM4wMwK' FROM DUAL
  UNION ALL
  SELECT 'sharmin.nahar@student.example.com', 'student', '$2b$10$8MwSi/fNynPbxF/4yajBYOdXyYvfMakRahF3h142T/gjAu/qjB8Hi' FROM DUAL
  UNION ALL
  SELECT 'jubayer.hossain@student.example.com', 'student', '$2b$10$xV9YsqU3BReDEp4aw.Fr3uvK15RzwgT80AKzTydcwmf5APwIe6nt2' FROM DUAL
  UNION ALL
  SELECT 'raisa.chowdhury@student.example.com', 'student', '$2b$10$nuMsp4ZM8Ic4Y/0KYDrlm.ns4d04p.DkPQ7KZk/mdDrnkMzXUBEQa' FROM DUAL
  UNION ALL
  SELECT 'mehedi.hasan@student.example.com', 'student', '$2b$10$Eo/31v4UM9mqLHjSAakD0eFWNmbjBPSUeKiVPQZIO5T7pNp7ytm2u' FROM DUAL
  UNION ALL
  SELECT 'tasfia.rahman@student.example.com', 'student', '$2b$10$gzj2bt4NPajCfQYZKfnkLuUpvPVBUzVYH9JqlOZ1yvR47J0nKzEl2' FROM DUAL
  UNION ALL
  SELECT 'asif.iqbal@student.example.com', 'student', '$2b$10$ADFaMVluyImp59p.sKQOy.VZUJ/VvqHipTFA0kgpypnkV/1WH3N/2' FROM DUAL
  UNION ALL
  SELECT 'sanjida.khatun@student.example.com', 'student', '$2b$10$8W14RDT2VcgtV/razZNCCuwXkCDS2lRu4mYtz/WNqnEQ26CdcUCnK' FROM DUAL
  UNION ALL
  SELECT 'rubel.mia@student.example.com', 'student', '$2b$10$i23VI.GnMfr9FsksJiVeP.S19n33U7V8AUBYiVxT4uKAYBbcBxnjS' FROM DUAL
  UNION ALL
  SELECT 'nadia.sultana@student.example.com', 'student', '$2b$10$QzmALwF8zof2LNKhq2Rko.Srg4NYuK1WLz2UftcMY0IDE641Rjj6e' FROM DUAL
  UNION ALL
  SELECT 'fardin.ahsan@student.example.com', 'student', '$2b$10$R3FSJs3q3QvZpn/2M6QBlO9r7KqkfaZCF0sP.5M0ldHtkzhN2NZGS' FROM DUAL
  UNION ALL
  SELECT 'habib.ullah@student.example.com', 'student', '$2b$10$ASYvlBVQptnnOExDHHWywe3b3usnjF06XC4FjIHYgx1MEVvtlXwSm' FROM DUAL
  UNION ALL
  SELECT 'puja.das@student.example.com', 'student', '$2b$10$1QHpbmqp2S3Mon9a7FD64OJ237IxyrvhVirwhyJJCAzMQ3V/H2R/2' FROM DUAL
  UNION ALL
  SELECT 'mostafizur.rahman@student.example.com', 'student', '$2b$10$nzHa6HL3f9cBpsJN4NmHkuVPY2Ee6dR.zsW.EBYDWSYUzhxWZ9g/6' FROM DUAL
  UNION ALL
  SELECT 'ishrat.zaman@student.example.com', 'student', '$2b$10$89Lm0Assrdf0Djq04GjiuOJAJCLNONPTTSe2YSmDKhbKSnWlPlgyO' FROM DUAL
  UNION ALL
  SELECT 'kawsar.ahmed@student.example.com', 'student', '$2b$10$FcqkiTmkmVPowt1Pc8.6WeTGkTEa7.VHGCD5d8BvHEyUY499xoDEC' FROM DUAL
  UNION ALL
  SELECT 'rumana.parvin@student.example.com', 'student', '$2b$10$vqABQlMHwXxezvEoKGa.SO3xcp8cnf0hXQtkcnm9K/Q9hzYQEt2wi' FROM DUAL
  UNION ALL
  SELECT 'sourav.saha@student.example.com', 'student', '$2b$10$CpaysYNvAWrYV4RM8wPY7OnE4j7JGOczr1lV0sn6cTV5O8LZi5CgS' FROM DUAL
  UNION ALL
  SELECT 'mou.akter@student.example.com', 'student', '$2b$10$jRwEuRg4HkcGpnKrs3YIeOqupWnL/d.3M0L99o/8Q5cmlJDpUhsZO' FROM DUAL
  UNION ALL
  SELECT 'tanjim.hossain@student.example.com', 'student', '$2b$10$4sTCsY9Srdu1/5huE14Ef.enUSnPLUaRbFhNcPdw1N6UZNdyapcsC' FROM DUAL
  UNION ALL
  SELECT 'shadman.sakib@student.example.com', 'student', '$2b$10$gT2TYm7pr.nd8buQbJDeCOh5i3Jl8uWUFS9QSvjvgzaWmhmlN2jKu' FROM DUAL
  UNION ALL
  SELECT 'anisha.rahman@student.example.com', 'student', '$2b$10$zg4CpDzcmhosde6xGeyWQebYPK.508FAdtHIpgZzFLrusto9CAPCC' FROM DUAL
  UNION ALL
  SELECT 'rony.sarker@student.example.com', 'student', '$2b$10$Rrr7NTWlRRqg5NG4qc30ZOKZz7QfqZXtGNtGXPTsCD7RziJdUNPm6' FROM DUAL
  UNION ALL
  SELECT 'bushra.haque@student.example.com', 'student', '$2b$10$sByP20ZtkiBe4jbhFjxpu.nCPNoGO.3DO6L9PVGAo39tG4wVgjw3i' FROM DUAL
  UNION ALL
  SELECT 'emon.hossain@student.example.com', 'student', '$2b$10$I08TCnue2Nhl/0.Uss0xbO6hKYRQcBYXLTXJ..nl5gGCN5aq4Ks9S' FROM DUAL
  UNION ALL
  SELECT 'shabnam.mustary@student.example.com', 'student', '$2b$10$sweYMSnwMxRb/blVKJakaOoE//I36jLd66s.iow4/gMyj8wE7vxTa' FROM DUAL
  UNION ALL
  SELECT 'al.amin@student.example.com', 'student', '$2b$10$7W5PJWf5HQsPrTfm6p8ZX.gXuX3l6bCO4aYdNoYTu7uvTj7vZC1n.' FROM DUAL
  UNION ALL
  SELECT 'jannatul.ferdous@student.example.com', 'student', '$2b$10$zazFNI/AUF705Cj8BQKDz.I8YtcOeT0ZEYjrdb/rPDXI62RuobA7y' FROM DUAL
  UNION ALL
  SELECT 'rayhan.kabir@student.example.com', 'student', '$2b$10$aw46EBL4qZafAD95gVVecuRdqWLJWObJzxP7iMs17kb8GbxFOGE8m' FROM DUAL
  UNION ALL
  SELECT 'munira.sultana@student.example.com', 'student', '$2b$10$KuzH.ZioJ.9VvCOhz9ajR./egHJpoNRCvv0g4oy7MM8lXti3USc0K' FROM DUAL
  UNION ALL
  SELECT 'shohel.rana@student.example.com', 'student', '$2b$10$yLOYvFR8Je0HaROxp5Lvqeywpdh6oPGzT6Okjvlcakmam00.zyH9C' FROM DUAL
) v
JOIN PERSON p ON p.email = v.email
WHERE NOT EXISTS (SELECT 1 FROM USER_ACCOUNT u WHERE u.person_id = p.person_id)
;

INSERT INTO USER_ACCOUNT (password_hash, role, person_id)
SELECT v.pwhash, v.role, p.person_id
FROM (
  SELECT 'nishat.tasnim@student.example.com' email, 'student' role, '$2b$10$0MEazwB0PG0fzazGh1s.Yen6r5kGMG/5AIXftcazjrIDbtzZgcOyq' pwhash FROM DUAL
  UNION ALL
  SELECT 'foysal.ahmed@student.example.com', 'student', '$2b$10$Etu.BtA9NUcprrrTySlQnuBix37fvLuK/GpeKBdLAsZoA5H90JmZy' FROM DUAL
  UNION ALL
  SELECT 'riya.ghosh@student.example.com', 'student', '$2b$10$TZCyH165a4xwqi/I5qMvH.tV27QIb4KU3nlaymShTq.pnwov3K1mu' FROM DUAL
  UNION ALL
  SELECT 'imtiaz.ahmed@student.example.com', 'student', '$2b$10$PHKOybdYTlZpzPLapODiHuzu2zw2Kbb4xvx8uqC24zD6.BiGYKHS.' FROM DUAL
  UNION ALL
  SELECT 'sultana.razia@student.example.com', 'student', '$2b$10$NADxAXqd8HLkQOgkGdcsT.eVVXJAB.VvxKO6UyD6zZdXSZz/OwHia' FROM DUAL
  UNION ALL
  SELECT 'mahadi.hasan@student.example.com', 'student', '$2b$10$kA2zjsf0/cJtQf6wac3AD.RYeK4wFbTzB0QbnHO09wAs4SuclSdEO' FROM DUAL
  UNION ALL
  SELECT 'urmi.akter@student.example.com', 'student', '$2b$10$G95RkqCkA4wID2PoppV.z.4Dr1.Ccr4LX.vI66jneZ3vj4BcCQ3Aa' FROM DUAL
) v
JOIN PERSON p ON p.email = v.email
WHERE NOT EXISTS (SELECT 1 FROM USER_ACCOUNT u WHERE u.person_id = p.person_id)
;

-- ----------------------------------------------------------
-- 5. ADMIN / FACULTY / STUDENT (isA PERSON) — department looked up by dept_name
-- ----------------------------------------------------------
INSERT INTO ADMIN (admin_id, access_level, joined_date)
SELECT p.person_id, v.lvl, v.joined
FROM (
  SELECT 'admin@example.com' email, 'super' lvl, DATE '2024-01-15' joined FROM DUAL
  UNION ALL
  SELECT 'registrar@example.com', 'standard', DATE '2025-03-01' FROM DUAL
) v
JOIN PERSON p ON p.email = v.email
WHERE NOT EXISTS (SELECT 1 FROM ADMIN a WHERE a.admin_id = p.person_id)
;

INSERT INTO FACULTY (faculty_id, designation, dept_id)
SELECT p.person_id, v.des, d.dept_id
FROM (
  SELECT 'kamrul.hasan@example.com' email, 'Associate Professor' des, 'Computer Science & Engineering' dname FROM DUAL
  UNION ALL
  SELECT 'mahbub.alam@example.com', 'Professor', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'sabrina.chowdhury@example.com', 'Assistant Professor', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'imran.hossain@example.com', 'Lecturer', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'farzana.rahman@example.com', 'Assistant Professor', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'rezaul.karim@example.com', 'Professor', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'nazmul.huda@example.com', 'Lecturer', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'shirin.akter@example.com', 'Professor', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'arif.mahmud@example.com', 'Associate Professor', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'tasnim.jahan@example.com', 'Lecturer', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'anisur.rahman@example.com', 'Professor', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'mahfuza.khatun@example.com', 'Associate Professor', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'shafiqul.islam@example.com', 'Lecturer', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'habibur.rahman@example.com', 'Professor', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'sajjad.hossain@example.com', 'Assistant Professor', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'ferdous.ahmed@example.com', 'Lecturer', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'nasrin.sultana@example.com', 'Professor', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'monirul.islam@example.com', 'Associate Professor', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'rashed.khan@example.com', 'Lecturer', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'kabir.uddin@example.com', 'Professor', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'salma.begum@example.com', 'Associate Professor', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'jahid.hasan@example.com', 'Lecturer', 'Mathematics' FROM DUAL
) v
JOIN PERSON p ON p.email = v.email
JOIN DEPARTMENT d ON d.dept_name = v.dname
WHERE NOT EXISTS (SELECT 1 FROM FACULTY f WHERE f.faculty_id = p.person_id)
;

INSERT INTO STUDENT (student_id, student_session, level_term, dept_id)
SELECT p.person_id, v.sess, v.lt, d.dept_id
FROM (
  SELECT 'ayesha.siddika@student.example.com' email, '2025-26' sess, 'L1T1' lt, 'Computer Science & Engineering' dname FROM DUAL
  UNION ALL
  SELECT 'mahir.faisal@student.example.com', '2025-26', 'L1T1', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'sadia.afrin@student.example.com', '2025-26', 'L1T2', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', '2024-25', 'L2T1', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', '2024-25', 'L2T1', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', '2024-25', 'L2T2', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', '2023-24', 'L3T1', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', '2023-24', 'L3T1', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', '2023-24', 'L3T2', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'fahim.shahriar@student.example.com', '2025-26', 'L1T1', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'maliha.karim@student.example.com', '2025-26', 'L1T1', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'rakib.hasan@student.example.com', '2025-26', 'L1T2', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'sumaiya.akter@student.example.com', '2024-25', 'L2T1', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'nabila.islam@student.example.com', '2024-25', 'L2T1', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'tanvir.student@example.com', '2024-25', 'L2T2', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'shakib.chowdhury@student.example.com', '2023-24', 'L3T1', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'tahmina.sultana@student.example.com', '2023-24', 'L3T1', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'arman.kabir@student.example.com', '2023-24', 'L3T2', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'anika.tahsin@student.example.com', '2025-26', 'L1T1', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'rifat.hossain@student.example.com', '2025-26', 'L1T1', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'mim.akter@student.example.com', '2025-26', 'L1T2', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'sabbir.ahmed@student.example.com', '2024-25', 'L2T1', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'farhana.yasmin@student.example.com', '2024-25', 'L2T1', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'nayeem.uddin@student.example.com', '2024-25', 'L2T2', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'israt.jahan@student.example.com', '2023-24', 'L3T1', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'tawhid.alam@student.example.com', '2023-24', 'L3T1', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'sharmin.nahar@student.example.com', '2023-24', 'L3T2', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'jubayer.hossain@student.example.com', '2025-26', 'L1T1', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'raisa.chowdhury@student.example.com', '2025-26', 'L1T1', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'mehedi.hasan@student.example.com', '2025-26', 'L1T2', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'tasfia.rahman@student.example.com', '2024-25', 'L2T1', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'asif.iqbal@student.example.com', '2024-25', 'L2T1', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'sanjida.khatun@student.example.com', '2024-25', 'L2T2', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'rubel.mia@student.example.com', '2023-24', 'L3T1', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'nadia.sultana@student.example.com', '2023-24', 'L3T1', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'fardin.ahsan@student.example.com', '2023-24', 'L3T2', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'habib.ullah@student.example.com', '2025-26', 'L1T1', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'puja.das@student.example.com', '2025-26', 'L1T1', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'mostafizur.rahman@student.example.com', '2025-26', 'L1T2', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'ishrat.zaman@student.example.com', '2024-25', 'L2T1', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'kawsar.ahmed@student.example.com', '2024-25', 'L2T1', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'rumana.parvin@student.example.com', '2024-25', 'L2T2', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'sourav.saha@student.example.com', '2023-24', 'L3T1', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'mou.akter@student.example.com', '2023-24', 'L3T1', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'tanjim.hossain@student.example.com', '2023-24', 'L3T2', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'shadman.sakib@student.example.com', '2025-26', 'L1T1', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'anisha.rahman@student.example.com', '2025-26', 'L1T1', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'rony.sarker@student.example.com', '2025-26', 'L1T2', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'bushra.haque@student.example.com', '2024-25', 'L2T1', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'emon.hossain@student.example.com', '2024-25', 'L2T1', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'shabnam.mustary@student.example.com', '2024-25', 'L2T2', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'al.amin@student.example.com', '2023-24', 'L3T1', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'jannatul.ferdous@student.example.com', '2023-24', 'L3T1', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'rayhan.kabir@student.example.com', '2023-24', 'L3T2', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'munira.sultana@student.example.com', '2025-26', 'L1T1', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'shohel.rana@student.example.com', '2025-26', 'L1T1', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'nishat.tasnim@student.example.com', '2025-26', 'L1T2', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'foysal.ahmed@student.example.com', '2024-25', 'L2T1', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'riya.ghosh@student.example.com', '2024-25', 'L2T1', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'imtiaz.ahmed@student.example.com', '2024-25', 'L2T2', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'sultana.razia@student.example.com', '2023-24', 'L3T1', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'mahadi.hasan@student.example.com', '2023-24', 'L3T1', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'urmi.akter@student.example.com', '2023-24', 'L3T2', 'Mathematics' FROM DUAL
) v
JOIN PERSON p ON p.email = v.email
JOIN DEPARTMENT d ON d.dept_name = v.dname
WHERE NOT EXISTS (SELECT 1 FROM STUDENT s WHERE s.student_id = p.person_id)
;

-- ----------------------------------------------------------
-- 6. COURSE + COURSE_PREREQUISITE — guarded by course_code (primary key)
-- ----------------------------------------------------------
INSERT INTO COURSE (course_code, title, credit, level_term, dept_id)
SELECT v.code, v.title, v.credit, v.lt, d.dept_id
FROM (
  SELECT 'CSE101' code, 'Structured Programming Language' title, 3.0 credit, 'L1T1' lt, 'Computer Science & Engineering' dname FROM DUAL
  UNION ALL
  SELECT 'CSE102', 'Structured Programming Lab', 1.5, 'L1T1', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE103', 'Discrete Mathematics', 3.0, 'L1T1', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE111', 'Object Oriented Programming', 3.0, 'L1T2', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE112', 'Object Oriented Programming Lab', 1.5, 'L1T2', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE113', 'Digital Logic Design', 3.0, 'L1T2', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE201', 'Data Structures', 3.0, 'L2T1', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE202', 'Data Structures Lab', 1.5, 'L2T1', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE203', 'Computer Organization and Architecture', 3.0, 'L2T1', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE211', 'Numerical Methods', 3.0, 'L2T2', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE212', 'Theory of Computation', 3.0, 'L2T2', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE213', 'Microprocessors and Interfacing', 3.0, 'L2T2', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE301', 'Database Systems', 3.0, 'L3T1', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE302', 'Database Systems Lab', 1.5, 'L3T1', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE303', 'Algorithms', 3.0, 'L3T1', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE311', 'Operating Systems', 3.0, 'L3T2', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE312', 'Computer Networks', 3.0, 'L3T2', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'CSE313', 'Software Engineering', 3.0, 'L3T2', 'Computer Science & Engineering' FROM DUAL
  UNION ALL
  SELECT 'EEE101', 'Basic Electrical Engineering', 3.0, 'L1T1', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'EEE102', 'Basic Electrical Engineering Lab', 1.5, 'L1T1', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'EEE111', 'Electrical Materials', 3.0, 'L1T2', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'EEE112', 'Electrical Workshop Practice', 1.5, 'L1T2', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'EEE205', 'Signals and Systems', 3.0, 'L2T1', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'EEE206', 'Electrical Machines I', 3.0, 'L2T1', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'EEE201', 'Circuit Theory', 3.0, 'L2T2', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'EEE203', 'Electronics I', 3.0, 'L2T2', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'EEE301', 'Power Systems I', 3.0, 'L3T1', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'EEE302', 'Digital Electronics', 3.0, 'L3T1', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'EEE311', 'Control Systems', 3.0, 'L3T2', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'EEE312', 'Communication Engineering', 3.0, 'L3T2', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'BIS101', 'Introduction to Information Systems', 3.0, 'L1T1', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'BIS102', 'Principles of Management', 3.0, 'L1T1', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'BIS111', 'Business Communication', 3.0, 'L1T2', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'BIS112', 'Programming for Business', 3.0, 'L1T2', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'BIS201', 'Financial Accounting', 3.0, 'L2T1', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'BIS202', 'Database Management', 3.0, 'L2T1', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'BIS211', 'Managerial Economics', 3.0, 'L2T2', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'BIS212', 'Systems Analysis and Design', 3.0, 'L2T2', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'BIS301', 'Enterprise Resource Planning', 3.0, 'L3T1', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'BIS302', 'Business Analytics', 3.0, 'L3T1', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'BIS311', 'IT Project Management', 3.0, 'L3T2', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'BIS312', 'Information Security Management', 3.0, 'L3T2', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'CE101', 'Engineering Mechanics', 3.0, 'L1T1', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'CE102', 'Engineering Drawing', 1.5, 'L1T1', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'CE111', 'Surveying', 3.0, 'L1T2', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'CE112', 'Construction Materials', 3.0, 'L1T2', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'CE201', 'Mechanics of Solids', 3.0, 'L2T1', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'CE202', 'Fluid Mechanics', 3.0, 'L2T1', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'CE211', 'Structural Analysis I', 3.0, 'L2T2', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'CE212', 'Hydrology', 3.0, 'L2T2', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'CE301', 'Geotechnical Engineering I', 3.0, 'L3T1', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'CE302', 'Design of Concrete Structures I', 3.0, 'L3T1', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'CE311', 'Transportation Engineering', 3.0, 'L3T2', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'CE312', 'Environmental Engineering', 3.0, 'L3T2', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'ME101', 'Engineering Thermodynamics', 3.0, 'L1T1', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'ME102', 'Machine Shop Practice', 1.5, 'L1T1', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'ME111', 'Mechanics of Materials', 3.0, 'L1T2', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'ME112', 'Engineering Materials', 3.0, 'L1T2', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'ME201', 'Fluid Mechanics', 3.0, 'L2T1', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'ME202', 'Kinematics of Machinery', 3.0, 'L2T1', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'ME211', 'Heat Transfer', 3.0, 'L2T2', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'ME212', 'Manufacturing Processes', 3.0, 'L2T2', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'ME301', 'Machine Design I', 3.0, 'L3T1', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'ME302', 'Internal Combustion Engines', 3.0, 'L3T1', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'ME311', 'Refrigeration and Air Conditioning', 3.0, 'L3T2', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'ME312', 'Control Engineering', 3.0, 'L3T2', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'CHE101', 'Introduction to Chemical Engineering', 3.0, 'L1T1', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'CHE102', 'Physical Chemistry', 3.0, 'L1T1', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'CHE111', 'Organic Chemistry', 3.0, 'L1T2', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'CHE112', 'Material and Energy Balance', 3.0, 'L1T2', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'CHE201', 'Fluid Mechanics for Chemical Engineers', 3.0, 'L2T1', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'CHE202', 'Chemical Engineering Thermodynamics', 3.0, 'L2T1', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'CHE211', 'Heat Transfer Operations', 3.0, 'L2T2', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'CHE212', 'Mass Transfer I', 3.0, 'L2T2', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'CHE301', 'Chemical Reaction Engineering', 3.0, 'L3T1', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'CHE302', 'Process Instrumentation', 3.0, 'L3T1', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'CHE311', 'Process Control', 3.0, 'L3T2', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'CHE312', 'Plant Design', 3.0, 'L3T2', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'MAT101', 'Calculus I', 3.0, 'L1T1', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'MAT102', 'Linear Algebra', 3.0, 'L1T1', 'Mathematics' FROM DUAL
) v
JOIN DEPARTMENT d ON d.dept_name = v.dname
WHERE NOT EXISTS (SELECT 1 FROM COURSE c WHERE c.course_code = v.code)
;

INSERT INTO COURSE (course_code, title, credit, level_term, dept_id)
SELECT v.code, v.title, v.credit, v.lt, d.dept_id
FROM (
  SELECT 'MAT111' code, 'Calculus II' title, 3.0 credit, 'L1T2' lt, 'Mathematics' dname FROM DUAL
  UNION ALL
  SELECT 'MAT112', 'Discrete Mathematics', 3.0, 'L1T2', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'MAT201', 'Ordinary Differential Equations', 3.0, 'L2T1', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'MAT202', 'Probability and Statistics', 3.0, 'L2T1', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'MAT211', 'Real Analysis I', 3.0, 'L2T2', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'MAT212', 'Numerical Analysis', 3.0, 'L2T2', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'MAT301', 'Abstract Algebra', 3.0, 'L3T1', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'MAT302', 'Complex Analysis', 3.0, 'L3T1', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'MAT311', 'Partial Differential Equations', 3.0, 'L3T2', 'Mathematics' FROM DUAL
  UNION ALL
  SELECT 'MAT312', 'Topology', 3.0, 'L3T2', 'Mathematics' FROM DUAL
) v
JOIN DEPARTMENT d ON d.dept_name = v.dname
WHERE NOT EXISTS (SELECT 1 FROM COURSE c WHERE c.course_code = v.code)
;

INSERT INTO COURSE_PREREQUISITE (course_code, prerequisite_code)
SELECT v.code, v.pre
FROM (
  SELECT 'CSE102' code, 'CSE101' pre FROM DUAL
  UNION ALL
  SELECT 'CSE111', 'CSE101' FROM DUAL
  UNION ALL
  SELECT 'CSE112', 'CSE111' FROM DUAL
  UNION ALL
  SELECT 'CSE201', 'CSE111' FROM DUAL
  UNION ALL
  SELECT 'CSE202', 'CSE201' FROM DUAL
  UNION ALL
  SELECT 'CSE302', 'CSE301' FROM DUAL
  UNION ALL
  SELECT 'CSE303', 'CSE201' FROM DUAL
  UNION ALL
  SELECT 'CSE312', 'CSE203' FROM DUAL
  UNION ALL
  SELECT 'EEE203', 'EEE201' FROM DUAL
  UNION ALL
  SELECT 'EEE311', 'EEE205' FROM DUAL
  UNION ALL
  SELECT 'BIS202', 'BIS112' FROM DUAL
  UNION ALL
  SELECT 'BIS302', 'BIS202' FROM DUAL
  UNION ALL
  SELECT 'CE211', 'CE201' FROM DUAL
  UNION ALL
  SELECT 'ME211', 'ME101' FROM DUAL
  UNION ALL
  SELECT 'CHE211', 'CHE201' FROM DUAL
  UNION ALL
  SELECT 'MAT111', 'MAT101' FROM DUAL
  UNION ALL
  SELECT 'MAT211', 'MAT111' FROM DUAL
) v
WHERE NOT EXISTS (SELECT 1 FROM COURSE_PREREQUISITE x WHERE x.course_code = v.code AND x.prerequisite_code = v.pre)
;

-- ----------------------------------------------------------
-- 7. ROOM + ROUTINE — guarded by room_no+building and day+slot+room
-- ----------------------------------------------------------
INSERT INTO ROOM (room_no, building, capacity)
SELECT v.room_no, v.building, v.cap
FROM (
  SELECT '301' room_no, 'Academic Building A' building, 60 cap FROM DUAL
  UNION ALL
  SELECT '205', 'Academic Building B', 40 FROM DUAL
  UNION ALL
  SELECT '101', 'Academic Building A', 80 FROM DUAL
  UNION ALL
  SELECT '102', 'Academic Building A', 50 FROM DUAL
  UNION ALL
  SELECT '201', 'Academic Building B', 45 FROM DUAL
  UNION ALL
  SELECT '202', 'Academic Building B', 45 FROM DUAL
  UNION ALL
  SELECT 'Lab-1', 'CSE Building', 30 FROM DUAL
  UNION ALL
  SELECT 'Lab-2', 'EEE Building', 30 FROM DUAL
) v
WHERE NOT EXISTS (SELECT 1 FROM ROOM x WHERE x.room_no = v.room_no AND x.building = v.building)
;

INSERT INTO ROUTINE (day, time_slot, room_id)
SELECT v.rday, v.slot, rm.room_id
FROM (
  SELECT 'Monday' rday, '08:00-09:20' slot, '101' room_no, 'Academic Building A' building FROM DUAL
  UNION ALL
  SELECT 'Monday', '08:00-09:20', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Monday', '08:00-09:20', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Monday', '08:00-09:20', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Monday', '08:00-09:20', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Monday', '08:00-09:20', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Monday', '08:00-09:20', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'Monday', '08:00-09:20', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'Monday', '09:30-10:50', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Monday', '09:30-10:50', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Monday', '09:30-10:50', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Monday', '09:30-10:50', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Monday', '09:30-10:50', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Monday', '09:30-10:50', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Monday', '09:30-10:50', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'Monday', '09:30-10:50', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '08:00-09:20', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '08:00-09:20', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '08:00-09:20', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '08:00-09:20', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '08:00-09:20', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '08:00-09:20', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '08:00-09:20', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '08:00-09:20', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '09:00-10:20', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '09:30-10:50', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '09:30-10:50', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '09:30-10:50', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '09:30-10:50', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '09:30-10:50', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '09:30-10:50', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '09:30-10:50', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '09:30-10:50', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '11:00-12:20', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '11:00-12:20', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '11:00-12:20', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '11:00-12:20', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Sunday', '11:00-12:20', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '08:00-09:20', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '08:00-09:20', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '08:00-09:20', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '08:00-09:20', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '08:00-09:20', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '08:00-09:20', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '08:00-09:20', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '08:00-09:20', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '09:30-10:50', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '09:30-10:50', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '09:30-10:50', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '09:30-10:50', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '09:30-10:50', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '09:30-10:50', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '09:30-10:50', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'Thursday', '09:30-10:50', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '08:00-09:20', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '08:00-09:20', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '08:00-09:20', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '08:00-09:20', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '08:00-09:20', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '08:00-09:20', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '08:00-09:20', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '08:00-09:20', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '09:30-10:50', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '09:30-10:50', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '09:30-10:50', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '09:30-10:50', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '09:30-10:50', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '09:30-10:50', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '09:30-10:50', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '09:30-10:50', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'Tuesday', '10:30-11:50', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '08:00-09:20', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '08:00-09:20', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '08:00-09:20', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '08:00-09:20', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '08:00-09:20', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '08:00-09:20', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '08:00-09:20', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '08:00-09:20', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '09:30-10:50', '101', 'Academic Building A' FROM DUAL
) v
JOIN ROOM rm ON rm.room_no = v.room_no AND rm.building = v.building
WHERE NOT EXISTS (SELECT 1 FROM ROUTINE rt WHERE rt.day = v.rday AND rt.time_slot = v.slot AND rt.room_id = rm.room_id)
;

INSERT INTO ROUTINE (day, time_slot, room_id)
SELECT v.rday, v.slot, rm.room_id
FROM (
  SELECT 'Wednesday' rday, '09:30-10:50' slot, '102' room_no, 'Academic Building A' building FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '09:30-10:50', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '09:30-10:50', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '09:30-10:50', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '09:30-10:50', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '09:30-10:50', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'Wednesday', '09:30-10:50', 'Lab-2', 'EEE Building' FROM DUAL
) v
JOIN ROOM rm ON rm.room_no = v.room_no AND rm.building = v.building
WHERE NOT EXISTS (SELECT 1 FROM ROUTINE rt WHERE rt.day = v.rday AND rt.time_slot = v.slot AND rt.room_id = rm.room_id)
;

-- ----------------------------------------------------------
-- 8. COURSE_CLASS — one row per (course, academic_year, offering_period, faculty).
--    The same course shows up several times, even within a single year.
-- ----------------------------------------------------------
INSERT INTO COURSE_CLASS (course_code, faculty_id, academic_year, offering_period, routine_id)
SELECT v.code, f.faculty_id, v.yr, v.per, rt.routine_id
FROM (
  SELECT 'BIS101' code, 'tasnim.jahan@example.com' femail, 2025 yr, 'JUL-DEC' per, '-' rday, '-' slot, '-' room_no, '-' building FROM DUAL
  UNION ALL
  SELECT 'BIS102', 'shirin.akter@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS111', 'arif.mahmud@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS112', 'tasnim.jahan@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS201', 'shirin.akter@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS202', 'arif.mahmud@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS211', 'tasnim.jahan@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS212', 'shirin.akter@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE101', 'rashed.khan@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE102', 'nasrin.sultana@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE111', 'monirul.islam@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE112', 'rashed.khan@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE201', 'nasrin.sultana@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE202', 'monirul.islam@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE211', 'rashed.khan@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE212', 'nasrin.sultana@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE101', 'shafiqul.islam@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE102', 'anisur.rahman@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE111', 'mahfuza.khatun@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE112', 'shafiqul.islam@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE201', 'anisur.rahman@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE202', 'mahfuza.khatun@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE211', 'shafiqul.islam@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE212', 'anisur.rahman@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE101', 'sabrina.chowdhury@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE102', 'imran.hossain@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE103', 'kamrul.hasan@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE111', 'mahbub.alam@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE112', 'sabrina.chowdhury@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE113', 'imran.hossain@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE201', 'kamrul.hasan@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE202', 'mahbub.alam@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE203', 'sabrina.chowdhury@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE211', 'imran.hossain@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE212', 'kamrul.hasan@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE213', 'mahbub.alam@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE101', 'nazmul.huda@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE102', 'farzana.rahman@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE111', 'rezaul.karim@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE112', 'nazmul.huda@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE205', 'farzana.rahman@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE206', 'rezaul.karim@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE201', 'nazmul.huda@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE203', 'farzana.rahman@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT101', 'jahid.hasan@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT102', 'kabir.uddin@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT111', 'salma.begum@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT112', 'jahid.hasan@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT201', 'kabir.uddin@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT202', 'salma.begum@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT211', 'jahid.hasan@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT212', 'kabir.uddin@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME101', 'ferdous.ahmed@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME102', 'habibur.rahman@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME111', 'sajjad.hossain@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME112', 'ferdous.ahmed@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME201', 'habibur.rahman@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME202', 'sajjad.hossain@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME211', 'ferdous.ahmed@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME212', 'habibur.rahman@example.com', 2025, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
) v
JOIN PERSON pf ON pf.email = v.femail
JOIN FACULTY f ON f.faculty_id = pf.person_id
LEFT JOIN ROOM rm ON rm.room_no = v.room_no AND rm.building = v.building
LEFT JOIN ROUTINE rt ON rt.room_id = rm.room_id AND rt.day = v.rday AND rt.time_slot = v.slot
WHERE NOT EXISTS (SELECT 1 FROM COURSE_CLASS cc WHERE cc.course_code = v.code AND cc.academic_year = v.yr
                  AND cc.offering_period = v.per AND cc.faculty_id = f.faculty_id)
;

INSERT INTO COURSE_CLASS (course_code, faculty_id, academic_year, offering_period, routine_id)
SELECT v.code, f.faculty_id, v.yr, v.per, rt.routine_id
FROM (
  SELECT 'BIS101' code, 'arif.mahmud@example.com' femail, 2026 yr, 'JAN-JUN' per, '-' rday, '-' slot, '-' room_no, '-' building FROM DUAL
  UNION ALL
  SELECT 'BIS102', 'tasnim.jahan@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS111', 'shirin.akter@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS112', 'arif.mahmud@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS201', 'tasnim.jahan@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS202', 'shirin.akter@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS211', 'arif.mahmud@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS212', 'tasnim.jahan@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS301', 'shirin.akter@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS302', 'arif.mahmud@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE101', 'monirul.islam@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE102', 'rashed.khan@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE111', 'nasrin.sultana@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE112', 'monirul.islam@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE201', 'rashed.khan@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE202', 'nasrin.sultana@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE211', 'monirul.islam@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE212', 'rashed.khan@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE301', 'nasrin.sultana@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CHE302', 'monirul.islam@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE101', 'mahfuza.khatun@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE102', 'shafiqul.islam@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE111', 'anisur.rahman@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE112', 'mahfuza.khatun@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE201', 'shafiqul.islam@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE202', 'anisur.rahman@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE211', 'mahfuza.khatun@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE212', 'shafiqul.islam@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE301', 'anisur.rahman@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CE302', 'mahfuza.khatun@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE101', 'mahbub.alam@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE102', 'sabrina.chowdhury@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE103', 'imran.hossain@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE111', 'kamrul.hasan@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE112', 'mahbub.alam@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE113', 'sabrina.chowdhury@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE201', 'imran.hossain@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE202', 'kamrul.hasan@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE203', 'mahbub.alam@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE211', 'sabrina.chowdhury@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE212', 'imran.hossain@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE213', 'kamrul.hasan@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE301', 'mahbub.alam@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE302', 'sabrina.chowdhury@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE303', 'imran.hossain@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE101', 'rezaul.karim@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE102', 'nazmul.huda@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE111', 'farzana.rahman@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE112', 'rezaul.karim@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE205', 'nazmul.huda@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE206', 'farzana.rahman@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE201', 'rezaul.karim@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE203', 'nazmul.huda@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE301', 'farzana.rahman@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE302', 'rezaul.karim@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT101', 'salma.begum@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT102', 'jahid.hasan@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT111', 'kabir.uddin@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT112', 'salma.begum@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT201', 'jahid.hasan@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
) v
JOIN PERSON pf ON pf.email = v.femail
JOIN FACULTY f ON f.faculty_id = pf.person_id
LEFT JOIN ROOM rm ON rm.room_no = v.room_no AND rm.building = v.building
LEFT JOIN ROUTINE rt ON rt.room_id = rm.room_id AND rt.day = v.rday AND rt.time_slot = v.slot
WHERE NOT EXISTS (SELECT 1 FROM COURSE_CLASS cc WHERE cc.course_code = v.code AND cc.academic_year = v.yr
                  AND cc.offering_period = v.per AND cc.faculty_id = f.faculty_id)
;

INSERT INTO COURSE_CLASS (course_code, faculty_id, academic_year, offering_period, routine_id)
SELECT v.code, f.faculty_id, v.yr, v.per, rt.routine_id
FROM (
  SELECT 'MAT202' code, 'kabir.uddin@example.com' femail, 2026 yr, 'JAN-JUN' per, '-' rday, '-' slot, '-' room_no, '-' building FROM DUAL
  UNION ALL
  SELECT 'MAT211', 'salma.begum@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT212', 'jahid.hasan@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT301', 'kabir.uddin@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'MAT302', 'salma.begum@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME101', 'sajjad.hossain@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME102', 'ferdous.ahmed@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME111', 'habibur.rahman@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME112', 'sajjad.hossain@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME201', 'ferdous.ahmed@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME202', 'habibur.rahman@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME211', 'sajjad.hossain@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME212', 'ferdous.ahmed@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME301', 'habibur.rahman@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'ME302', 'sajjad.hossain@example.com', 2026, 'JAN-JUN', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'BIS101', 'shirin.akter@example.com', 2026, 'JUL-DEC', 'Wednesday', '08:00-09:20', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'BIS102', 'arif.mahmud@example.com', 2026, 'JUL-DEC', 'Wednesday', '08:00-09:20', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'BIS111', 'tasnim.jahan@example.com', 2026, 'JUL-DEC', 'Wednesday', '08:00-09:20', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'BIS112', 'shirin.akter@example.com', 2026, 'JUL-DEC', 'Wednesday', '08:00-09:20', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'BIS201', 'arif.mahmud@example.com', 2026, 'JUL-DEC', 'Wednesday', '08:00-09:20', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'BIS202', 'tasnim.jahan@example.com', 2026, 'JUL-DEC', 'Wednesday', '08:00-09:20', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'BIS211', 'shirin.akter@example.com', 2026, 'JUL-DEC', 'Wednesday', '08:00-09:20', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'BIS212', 'arif.mahmud@example.com', 2026, 'JUL-DEC', 'Thursday', '08:00-09:20', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'BIS301', 'tasnim.jahan@example.com', 2026, 'JUL-DEC', 'Thursday', '08:00-09:20', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'BIS302', 'shirin.akter@example.com', 2026, 'JUL-DEC', 'Thursday', '08:00-09:20', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'BIS311', 'arif.mahmud@example.com', 2026, 'JUL-DEC', 'Thursday', '08:00-09:20', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'BIS312', 'tasnim.jahan@example.com', 2026, 'JUL-DEC', 'Thursday', '08:00-09:20', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CHE101', 'nasrin.sultana@example.com', 2026, 'JUL-DEC', 'Tuesday', '09:30-10:50', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CHE102', 'monirul.islam@example.com', 2026, 'JUL-DEC', 'Tuesday', '09:30-10:50', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'CHE111', 'rashed.khan@example.com', 2026, 'JUL-DEC', 'Tuesday', '09:30-10:50', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'CHE112', 'nasrin.sultana@example.com', 2026, 'JUL-DEC', 'Wednesday', '09:30-10:50', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CHE201', 'monirul.islam@example.com', 2026, 'JUL-DEC', 'Wednesday', '09:30-10:50', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CHE202', 'rashed.khan@example.com', 2026, 'JUL-DEC', 'Wednesday', '09:30-10:50', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CHE211', 'nasrin.sultana@example.com', 2026, 'JUL-DEC', 'Wednesday', '09:30-10:50', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CHE212', 'monirul.islam@example.com', 2026, 'JUL-DEC', 'Wednesday', '09:30-10:50', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CHE301', 'rashed.khan@example.com', 2026, 'JUL-DEC', 'Wednesday', '09:30-10:50', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CHE302', 'nasrin.sultana@example.com', 2026, 'JUL-DEC', 'Wednesday', '09:30-10:50', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'CHE311', 'monirul.islam@example.com', 2026, 'JUL-DEC', 'Wednesday', '09:30-10:50', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'CHE312', 'rashed.khan@example.com', 2026, 'JUL-DEC', 'Thursday', '09:30-10:50', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CE101', 'anisur.rahman@example.com', 2026, 'JUL-DEC', 'Thursday', '08:00-09:20', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CE102', 'mahfuza.khatun@example.com', 2026, 'JUL-DEC', 'Thursday', '08:00-09:20', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'CE111', 'shafiqul.islam@example.com', 2026, 'JUL-DEC', 'Thursday', '08:00-09:20', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'CE112', 'anisur.rahman@example.com', 2026, 'JUL-DEC', 'Sunday', '09:30-10:50', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CE201', 'mahfuza.khatun@example.com', 2026, 'JUL-DEC', 'Sunday', '09:30-10:50', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CE202', 'shafiqul.islam@example.com', 2026, 'JUL-DEC', 'Sunday', '09:30-10:50', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CE211', 'anisur.rahman@example.com', 2026, 'JUL-DEC', 'Sunday', '09:30-10:50', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CE212', 'mahfuza.khatun@example.com', 2026, 'JUL-DEC', 'Sunday', '09:30-10:50', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CE301', 'shafiqul.islam@example.com', 2026, 'JUL-DEC', 'Sunday', '09:30-10:50', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CE302', 'anisur.rahman@example.com', 2026, 'JUL-DEC', 'Sunday', '09:30-10:50', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'CE311', 'mahfuza.khatun@example.com', 2026, 'JUL-DEC', 'Sunday', '09:30-10:50', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'CE312', 'shafiqul.islam@example.com', 2026, 'JUL-DEC', 'Monday', '09:30-10:50', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CSE101', 'kamrul.hasan@example.com', 2026, 'JUL-DEC', 'Sunday', '08:00-09:20', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CSE102', 'mahbub.alam@example.com', 2026, 'JUL-DEC', 'Sunday', '08:00-09:20', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CSE103', 'sabrina.chowdhury@example.com', 2026, 'JUL-DEC', 'Sunday', '08:00-09:20', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CSE111', 'imran.hossain@example.com', 2026, 'JUL-DEC', 'Sunday', '08:00-09:20', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CSE112', 'kamrul.hasan@example.com', 2026, 'JUL-DEC', 'Sunday', '08:00-09:20', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CSE113', 'mahbub.alam@example.com', 2026, 'JUL-DEC', 'Sunday', '08:00-09:20', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CSE201', 'sabrina.chowdhury@example.com', 2026, 'JUL-DEC', 'Sunday', '08:00-09:20', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'CSE202', 'imran.hossain@example.com', 2026, 'JUL-DEC', 'Sunday', '08:00-09:20', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'CSE203', 'kamrul.hasan@example.com', 2026, 'JUL-DEC', 'Monday', '08:00-09:20', '301', 'Academic Building A' FROM DUAL
) v
JOIN PERSON pf ON pf.email = v.femail
JOIN FACULTY f ON f.faculty_id = pf.person_id
LEFT JOIN ROOM rm ON rm.room_no = v.room_no AND rm.building = v.building
LEFT JOIN ROUTINE rt ON rt.room_id = rm.room_id AND rt.day = v.rday AND rt.time_slot = v.slot
WHERE NOT EXISTS (SELECT 1 FROM COURSE_CLASS cc WHERE cc.course_code = v.code AND cc.academic_year = v.yr
                  AND cc.offering_period = v.per AND cc.faculty_id = f.faculty_id)
;

INSERT INTO COURSE_CLASS (course_code, faculty_id, academic_year, offering_period, routine_id)
SELECT v.code, f.faculty_id, v.yr, v.per, rt.routine_id
FROM (
  SELECT 'CSE211' code, 'mahbub.alam@example.com' femail, 2026 yr, 'JUL-DEC' per, 'Monday' rday, '08:00-09:20' slot, '205' room_no, 'Academic Building B' building FROM DUAL
  UNION ALL
  SELECT 'CSE212', 'sabrina.chowdhury@example.com', 2026, 'JUL-DEC', 'Monday', '08:00-09:20', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CSE213', 'imran.hossain@example.com', 2026, 'JUL-DEC', 'Monday', '08:00-09:20', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CSE301', 'kamrul.hasan@example.com', 2026, 'JUL-DEC', 'Sunday', '09:00-10:20', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'CSE302', 'mahbub.alam@example.com', 2026, 'JUL-DEC', 'Monday', '08:00-09:20', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CSE303', 'kamrul.hasan@example.com', 2026, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE311', 'kamrul.hasan@example.com', 2026, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'CSE312', 'kamrul.hasan@example.com', 2026, 'JUL-DEC', 'Monday', '08:00-09:20', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'CSE313', 'mahbub.alam@example.com', 2026, 'JUL-DEC', 'Monday', '08:00-09:20', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'EEE101', 'farzana.rahman@example.com', 2026, 'JUL-DEC', 'Monday', '08:00-09:20', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'EEE102', 'rezaul.karim@example.com', 2026, 'JUL-DEC', 'Tuesday', '08:00-09:20', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'EEE111', 'nazmul.huda@example.com', 2026, 'JUL-DEC', 'Tuesday', '08:00-09:20', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'EEE112', 'farzana.rahman@example.com', 2026, 'JUL-DEC', 'Tuesday', '08:00-09:20', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'EEE205', 'rezaul.karim@example.com', 2026, 'JUL-DEC', 'Tuesday', '08:00-09:20', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'EEE206', 'nazmul.huda@example.com', 2026, 'JUL-DEC', 'Tuesday', '08:00-09:20', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'EEE201', 'farzana.rahman@example.com', 2026, 'JUL-DEC', 'Tuesday', '10:30-11:50', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'EEE203', 'farzana.rahman@example.com', 2026, 'JUL-DEC', '-', '-', '-', '-' FROM DUAL
  UNION ALL
  SELECT 'EEE301', 'nazmul.huda@example.com', 2026, 'JUL-DEC', 'Tuesday', '08:00-09:20', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'EEE302', 'farzana.rahman@example.com', 2026, 'JUL-DEC', 'Tuesday', '08:00-09:20', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'EEE311', 'rezaul.karim@example.com', 2026, 'JUL-DEC', 'Tuesday', '08:00-09:20', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'EEE312', 'nazmul.huda@example.com', 2026, 'JUL-DEC', 'Wednesday', '08:00-09:20', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'MAT101', 'kabir.uddin@example.com', 2026, 'JUL-DEC', 'Thursday', '09:30-10:50', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'MAT102', 'salma.begum@example.com', 2026, 'JUL-DEC', 'Thursday', '09:30-10:50', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'MAT111', 'jahid.hasan@example.com', 2026, 'JUL-DEC', 'Thursday', '09:30-10:50', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'MAT112', 'kabir.uddin@example.com', 2026, 'JUL-DEC', 'Thursday', '09:30-10:50', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'MAT201', 'salma.begum@example.com', 2026, 'JUL-DEC', 'Thursday', '09:30-10:50', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'MAT202', 'jahid.hasan@example.com', 2026, 'JUL-DEC', 'Thursday', '09:30-10:50', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'MAT211', 'kabir.uddin@example.com', 2026, 'JUL-DEC', 'Thursday', '09:30-10:50', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'MAT212', 'salma.begum@example.com', 2026, 'JUL-DEC', 'Sunday', '11:00-12:20', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'MAT301', 'jahid.hasan@example.com', 2026, 'JUL-DEC', 'Sunday', '11:00-12:20', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'MAT302', 'kabir.uddin@example.com', 2026, 'JUL-DEC', 'Sunday', '11:00-12:20', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'MAT311', 'salma.begum@example.com', 2026, 'JUL-DEC', 'Sunday', '11:00-12:20', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'MAT312', 'jahid.hasan@example.com', 2026, 'JUL-DEC', 'Sunday', '11:00-12:20', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'ME101', 'habibur.rahman@example.com', 2026, 'JUL-DEC', 'Monday', '09:30-10:50', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'ME102', 'sajjad.hossain@example.com', 2026, 'JUL-DEC', 'Monday', '09:30-10:50', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'ME111', 'ferdous.ahmed@example.com', 2026, 'JUL-DEC', 'Monday', '09:30-10:50', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'ME112', 'habibur.rahman@example.com', 2026, 'JUL-DEC', 'Monday', '09:30-10:50', '201', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'ME201', 'sajjad.hossain@example.com', 2026, 'JUL-DEC', 'Monday', '09:30-10:50', '202', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'ME202', 'ferdous.ahmed@example.com', 2026, 'JUL-DEC', 'Monday', '09:30-10:50', 'Lab-1', 'CSE Building' FROM DUAL
  UNION ALL
  SELECT 'ME211', 'habibur.rahman@example.com', 2026, 'JUL-DEC', 'Monday', '09:30-10:50', 'Lab-2', 'EEE Building' FROM DUAL
  UNION ALL
  SELECT 'ME212', 'sajjad.hossain@example.com', 2026, 'JUL-DEC', 'Tuesday', '09:30-10:50', '301', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'ME301', 'ferdous.ahmed@example.com', 2026, 'JUL-DEC', 'Tuesday', '09:30-10:50', '205', 'Academic Building B' FROM DUAL
  UNION ALL
  SELECT 'ME302', 'habibur.rahman@example.com', 2026, 'JUL-DEC', 'Tuesday', '09:30-10:50', '101', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'ME311', 'sajjad.hossain@example.com', 2026, 'JUL-DEC', 'Tuesday', '09:30-10:50', '102', 'Academic Building A' FROM DUAL
  UNION ALL
  SELECT 'ME312', 'ferdous.ahmed@example.com', 2026, 'JUL-DEC', 'Tuesday', '09:30-10:50', '201', 'Academic Building B' FROM DUAL
) v
JOIN PERSON pf ON pf.email = v.femail
JOIN FACULTY f ON f.faculty_id = pf.person_id
LEFT JOIN ROOM rm ON rm.room_no = v.room_no AND rm.building = v.building
LEFT JOIN ROUTINE rt ON rt.room_id = rm.room_id AND rt.day = v.rday AND rt.time_slot = v.slot
WHERE NOT EXISTS (SELECT 1 FROM COURSE_CLASS cc WHERE cc.course_code = v.code AND cc.academic_year = v.yr
                  AND cc.offering_period = v.per AND cc.faculty_id = f.faculty_id)
;

-- ----------------------------------------------------------
-- 9. REGISTRATION — class found by (course, year, period). Guarded by (student, class),
--    matching uq_registration. Grades only exist on APPROVED rows (chk_reg_grade_status).
-- ----------------------------------------------------------
INSERT INTO REGISTRATION (registration_date, grade, level_term, status, approved_by, decided_at, student_id, class_id)
SELECT v.rdate, NULLIF(v.grade, '-'), co.level_term, v.status,
       CASE WHEN v.status = 'PENDING' THEN NULL ELSE (SELECT a.admin_id FROM ADMIN a JOIN PERSON pa ON pa.person_id = a.admin_id WHERE pa.email = 'admin@example.com') END,
       CASE WHEN v.status = 'PENDING' THEN NULL ELSE v.rdate + 2 END,
       s.student_id, cc.class_id
FROM (
  SELECT 'ayesha.siddika@student.example.com' email, 'CSE101' code, 2026 yr, 'JUL-DEC' per, '-' grade, 'APPROVED' status, DATE '2026-07-14' rdate FROM DUAL
  UNION ALL
  SELECT 'ayesha.siddika@student.example.com', 'CSE102', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'ayesha.siddika@student.example.com', 'CSE103', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'mahir.faisal@student.example.com', 'CSE101', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'mahir.faisal@student.example.com', 'CSE102', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'mahir.faisal@student.example.com', 'CSE103', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'sadia.afrin@student.example.com', 'CSE111', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'sadia.afrin@student.example.com', 'CSE112', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'sadia.afrin@student.example.com', 'CSE113', 2026, 'JUL-DEC', '-', 'PENDING', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'sadia.afrin@student.example.com', 'CSE101', 2026, 'JAN-JUN', 'C+', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'sadia.afrin@student.example.com', 'CSE102', 2026, 'JAN-JUN', 'C+', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'sadia.afrin@student.example.com', 'CSE103', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'CSE201', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'CSE202', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'CSE203', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'CSE111', 2026, 'JAN-JUN', 'C', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'CSE112', 2026, 'JAN-JUN', 'A+', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'CSE113', 2026, 'JAN-JUN', 'C', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'CSE101', 2025, 'JUL-DEC', 'A-', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'CSE102', 2025, 'JUL-DEC', 'D', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'CSE103', 2025, 'JUL-DEC', 'A+', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', 'CSE201', 2026, 'JUL-DEC', '-', 'REJECTED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', 'CSE202', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', 'CSE203', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', 'CSE111', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', 'CSE112', 2026, 'JAN-JUN', 'A', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', 'CSE113', 2026, 'JAN-JUN', 'B+', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', 'CSE101', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', 'CSE102', 2025, 'JUL-DEC', 'D', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', 'CSE103', 2025, 'JUL-DEC', 'D', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'CSE211', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'CSE212', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'CSE213', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'CSE201', 2026, 'JAN-JUN', 'B+', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'CSE202', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'CSE203', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'CSE111', 2025, 'JUL-DEC', 'B', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'CSE112', 2025, 'JUL-DEC', 'A', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'CSE113', 2025, 'JUL-DEC', 'D', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 'CSE301', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 'CSE302', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 'CSE303', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 'CSE211', 2026, 'JAN-JUN', 'C', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 'CSE212', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 'CSE213', 2026, 'JAN-JUN', 'D', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 'CSE201', 2025, 'JUL-DEC', 'B', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 'CSE202', 2025, 'JUL-DEC', 'C', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 'CSE203', 2025, 'JUL-DEC', 'A+', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', 'CSE301', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', 'CSE302', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', 'CSE303', 2026, 'JUL-DEC', '-', 'PENDING', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', 'CSE211', 2026, 'JAN-JUN', 'A+', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', 'CSE212', 2026, 'JAN-JUN', 'C+', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', 'CSE213', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', 'CSE201', 2025, 'JUL-DEC', 'A+', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', 'CSE202', 2025, 'JUL-DEC', 'C', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', 'CSE203', 2025, 'JUL-DEC', 'C+', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', 'CSE311', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', 'CSE312', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', 'CSE313', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
) v
JOIN PERSON ps ON ps.email = v.email
JOIN STUDENT s ON s.student_id = ps.person_id
JOIN COURSE co ON co.course_code = v.code
JOIN COURSE_CLASS cc ON cc.course_code = v.code AND cc.academic_year = v.yr AND cc.offering_period = v.per
WHERE cc.class_id = (SELECT MIN(x.class_id) FROM COURSE_CLASS x
                     WHERE x.course_code = v.code AND x.academic_year = v.yr AND x.offering_period = v.per)
  AND NOT EXISTS (SELECT 1 FROM REGISTRATION r WHERE r.student_id = s.student_id AND r.class_id = cc.class_id)
;

INSERT INTO REGISTRATION (registration_date, grade, level_term, status, approved_by, decided_at, student_id, class_id)
SELECT v.rdate, NULLIF(v.grade, '-'), co.level_term, v.status,
       CASE WHEN v.status = 'PENDING' THEN NULL ELSE (SELECT a.admin_id FROM ADMIN a JOIN PERSON pa ON pa.person_id = a.admin_id WHERE pa.email = 'admin@example.com') END,
       CASE WHEN v.status = 'PENDING' THEN NULL ELSE v.rdate + 2 END,
       s.student_id, cc.class_id
FROM (
  SELECT 'tahsin.reza@student.example.com' email, 'CSE301' code, 2026 yr, 'JAN-JUN' per, 'A' grade, 'APPROVED' status, DATE '2026-01-15' rdate FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', 'CSE302', 2026, 'JAN-JUN', 'B+', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', 'CSE303', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', 'CSE211', 2025, 'JUL-DEC', 'B', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', 'CSE212', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', 'CSE213', 2025, 'JUL-DEC', 'A+', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'fahim.shahriar@student.example.com', 'EEE101', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'fahim.shahriar@student.example.com', 'EEE102', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'maliha.karim@student.example.com', 'EEE101', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'maliha.karim@student.example.com', 'EEE102', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'rakib.hasan@student.example.com', 'EEE111', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'rakib.hasan@student.example.com', 'EEE112', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'rakib.hasan@student.example.com', 'EEE101', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'rakib.hasan@student.example.com', 'EEE102', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'sumaiya.akter@student.example.com', 'EEE205', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'sumaiya.akter@student.example.com', 'EEE206', 2026, 'JUL-DEC', '-', 'PENDING', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'sumaiya.akter@student.example.com', 'EEE111', 2026, 'JAN-JUN', 'D', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'sumaiya.akter@student.example.com', 'EEE112', 2026, 'JAN-JUN', 'A+', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'sumaiya.akter@student.example.com', 'EEE101', 2025, 'JUL-DEC', 'A-', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'sumaiya.akter@student.example.com', 'EEE102', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'nabila.islam@student.example.com', 'EEE205', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'nabila.islam@student.example.com', 'EEE206', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'nabila.islam@student.example.com', 'EEE111', 2026, 'JAN-JUN', 'A+', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'nabila.islam@student.example.com', 'EEE112', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'nabila.islam@student.example.com', 'EEE101', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'nabila.islam@student.example.com', 'EEE102', 2025, 'JUL-DEC', 'A+', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'tanvir.student@example.com', 'EEE201', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'tanvir.student@example.com', 'EEE203', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'tanvir.student@example.com', 'EEE205', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'tanvir.student@example.com', 'EEE206', 2026, 'JAN-JUN', 'C+', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'tanvir.student@example.com', 'EEE111', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'tanvir.student@example.com', 'EEE112', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'shakib.chowdhury@student.example.com', 'EEE301', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'shakib.chowdhury@student.example.com', 'EEE302', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'shakib.chowdhury@student.example.com', 'EEE201', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'shakib.chowdhury@student.example.com', 'EEE203', 2026, 'JAN-JUN', 'C', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'shakib.chowdhury@student.example.com', 'EEE205', 2025, 'JUL-DEC', 'B-', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'shakib.chowdhury@student.example.com', 'EEE206', 2025, 'JUL-DEC', 'A+', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'tahmina.sultana@student.example.com', 'EEE301', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'tahmina.sultana@student.example.com', 'EEE302', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'tahmina.sultana@student.example.com', 'EEE201', 2026, 'JAN-JUN', 'C+', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'tahmina.sultana@student.example.com', 'EEE203', 2026, 'JAN-JUN', 'B+', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'tahmina.sultana@student.example.com', 'EEE205', 2025, 'JUL-DEC', 'A+', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'tahmina.sultana@student.example.com', 'EEE206', 2025, 'JUL-DEC', 'A-', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'arman.kabir@student.example.com', 'EEE311', 2026, 'JUL-DEC', '-', 'REJECTED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'arman.kabir@student.example.com', 'EEE312', 2026, 'JUL-DEC', '-', 'PENDING', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'arman.kabir@student.example.com', 'EEE301', 2026, 'JAN-JUN', 'D', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'arman.kabir@student.example.com', 'EEE302', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'arman.kabir@student.example.com', 'EEE201', 2025, 'JUL-DEC', 'B', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'arman.kabir@student.example.com', 'EEE203', 2025, 'JUL-DEC', 'A-', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'anika.tahsin@student.example.com', 'BIS101', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'anika.tahsin@student.example.com', 'BIS102', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'rifat.hossain@student.example.com', 'BIS101', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'rifat.hossain@student.example.com', 'BIS102', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'mim.akter@student.example.com', 'BIS111', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'mim.akter@student.example.com', 'BIS112', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'mim.akter@student.example.com', 'BIS101', 2026, 'JAN-JUN', 'D', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'mim.akter@student.example.com', 'BIS102', 2026, 'JAN-JUN', 'A', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'sabbir.ahmed@student.example.com', 'BIS201', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'sabbir.ahmed@student.example.com', 'BIS202', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
) v
JOIN PERSON ps ON ps.email = v.email
JOIN STUDENT s ON s.student_id = ps.person_id
JOIN COURSE co ON co.course_code = v.code
JOIN COURSE_CLASS cc ON cc.course_code = v.code AND cc.academic_year = v.yr AND cc.offering_period = v.per
WHERE cc.class_id = (SELECT MIN(x.class_id) FROM COURSE_CLASS x
                     WHERE x.course_code = v.code AND x.academic_year = v.yr AND x.offering_period = v.per)
  AND NOT EXISTS (SELECT 1 FROM REGISTRATION r WHERE r.student_id = s.student_id AND r.class_id = cc.class_id)
;

INSERT INTO REGISTRATION (registration_date, grade, level_term, status, approved_by, decided_at, student_id, class_id)
SELECT v.rdate, NULLIF(v.grade, '-'), co.level_term, v.status,
       CASE WHEN v.status = 'PENDING' THEN NULL ELSE (SELECT a.admin_id FROM ADMIN a JOIN PERSON pa ON pa.person_id = a.admin_id WHERE pa.email = 'admin@example.com') END,
       CASE WHEN v.status = 'PENDING' THEN NULL ELSE v.rdate + 2 END,
       s.student_id, cc.class_id
FROM (
  SELECT 'sabbir.ahmed@student.example.com' email, 'BIS111' code, 2026 yr, 'JAN-JUN' per, 'A' grade, 'APPROVED' status, DATE '2026-01-13' rdate FROM DUAL
  UNION ALL
  SELECT 'sabbir.ahmed@student.example.com', 'BIS112', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'sabbir.ahmed@student.example.com', 'BIS101', 2025, 'JUL-DEC', 'B-', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'sabbir.ahmed@student.example.com', 'BIS102', 2025, 'JUL-DEC', 'A', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'farhana.yasmin@student.example.com', 'BIS201', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'farhana.yasmin@student.example.com', 'BIS202', 2026, 'JUL-DEC', '-', 'PENDING', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'farhana.yasmin@student.example.com', 'BIS111', 2026, 'JAN-JUN', 'C+', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'farhana.yasmin@student.example.com', 'BIS112', 2026, 'JAN-JUN', 'B+', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'farhana.yasmin@student.example.com', 'BIS101', 2025, 'JUL-DEC', 'A+', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'farhana.yasmin@student.example.com', 'BIS102', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'nayeem.uddin@student.example.com', 'BIS211', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'nayeem.uddin@student.example.com', 'BIS212', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'nayeem.uddin@student.example.com', 'BIS201', 2026, 'JAN-JUN', 'A', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'nayeem.uddin@student.example.com', 'BIS202', 2026, 'JAN-JUN', 'A+', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'nayeem.uddin@student.example.com', 'BIS111', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'nayeem.uddin@student.example.com', 'BIS112', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'israt.jahan@student.example.com', 'BIS301', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'israt.jahan@student.example.com', 'BIS302', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'israt.jahan@student.example.com', 'BIS211', 2026, 'JAN-JUN', 'A', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'israt.jahan@student.example.com', 'BIS212', 2026, 'JAN-JUN', 'A+', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'israt.jahan@student.example.com', 'BIS201', 2025, 'JUL-DEC', 'B', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'israt.jahan@student.example.com', 'BIS202', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'tawhid.alam@student.example.com', 'BIS301', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'tawhid.alam@student.example.com', 'BIS302', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'tawhid.alam@student.example.com', 'BIS211', 2026, 'JAN-JUN', 'D', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'tawhid.alam@student.example.com', 'BIS212', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'tawhid.alam@student.example.com', 'BIS201', 2025, 'JUL-DEC', 'D', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'tawhid.alam@student.example.com', 'BIS202', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'sharmin.nahar@student.example.com', 'BIS311', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'sharmin.nahar@student.example.com', 'BIS312', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'sharmin.nahar@student.example.com', 'BIS301', 2026, 'JAN-JUN', 'B-', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'sharmin.nahar@student.example.com', 'BIS302', 2026, 'JAN-JUN', 'B-', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'sharmin.nahar@student.example.com', 'BIS211', 2025, 'JUL-DEC', 'B-', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'sharmin.nahar@student.example.com', 'BIS212', 2025, 'JUL-DEC', 'A-', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'jubayer.hossain@student.example.com', 'CE101', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'jubayer.hossain@student.example.com', 'CE102', 2026, 'JUL-DEC', '-', 'PENDING', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'raisa.chowdhury@student.example.com', 'CE101', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'raisa.chowdhury@student.example.com', 'CE102', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'mehedi.hasan@student.example.com', 'CE111', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'mehedi.hasan@student.example.com', 'CE112', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'mehedi.hasan@student.example.com', 'CE101', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'mehedi.hasan@student.example.com', 'CE102', 2026, 'JAN-JUN', 'B-', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'tasfia.rahman@student.example.com', 'CE201', 2026, 'JUL-DEC', '-', 'REJECTED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'tasfia.rahman@student.example.com', 'CE202', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'tasfia.rahman@student.example.com', 'CE111', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'tasfia.rahman@student.example.com', 'CE112', 2026, 'JAN-JUN', 'B+', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'tasfia.rahman@student.example.com', 'CE101', 2025, 'JUL-DEC', 'B-', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'tasfia.rahman@student.example.com', 'CE102', 2025, 'JUL-DEC', 'A', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'asif.iqbal@student.example.com', 'CE201', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'asif.iqbal@student.example.com', 'CE202', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'asif.iqbal@student.example.com', 'CE111', 2026, 'JAN-JUN', 'A', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'asif.iqbal@student.example.com', 'CE112', 2026, 'JAN-JUN', 'A', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'asif.iqbal@student.example.com', 'CE101', 2025, 'JUL-DEC', 'B', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'asif.iqbal@student.example.com', 'CE102', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'sanjida.khatun@student.example.com', 'CE211', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'sanjida.khatun@student.example.com', 'CE212', 2026, 'JUL-DEC', '-', 'PENDING', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'sanjida.khatun@student.example.com', 'CE201', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'sanjida.khatun@student.example.com', 'CE202', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'sanjida.khatun@student.example.com', 'CE111', 2025, 'JUL-DEC', 'B-', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'sanjida.khatun@student.example.com', 'CE112', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-15' FROM DUAL
) v
JOIN PERSON ps ON ps.email = v.email
JOIN STUDENT s ON s.student_id = ps.person_id
JOIN COURSE co ON co.course_code = v.code
JOIN COURSE_CLASS cc ON cc.course_code = v.code AND cc.academic_year = v.yr AND cc.offering_period = v.per
WHERE cc.class_id = (SELECT MIN(x.class_id) FROM COURSE_CLASS x
                     WHERE x.course_code = v.code AND x.academic_year = v.yr AND x.offering_period = v.per)
  AND NOT EXISTS (SELECT 1 FROM REGISTRATION r WHERE r.student_id = s.student_id AND r.class_id = cc.class_id)
;

INSERT INTO REGISTRATION (registration_date, grade, level_term, status, approved_by, decided_at, student_id, class_id)
SELECT v.rdate, NULLIF(v.grade, '-'), co.level_term, v.status,
       CASE WHEN v.status = 'PENDING' THEN NULL ELSE (SELECT a.admin_id FROM ADMIN a JOIN PERSON pa ON pa.person_id = a.admin_id WHERE pa.email = 'admin@example.com') END,
       CASE WHEN v.status = 'PENDING' THEN NULL ELSE v.rdate + 2 END,
       s.student_id, cc.class_id
FROM (
  SELECT 'rubel.mia@student.example.com' email, 'CE301' code, 2026 yr, 'JUL-DEC' per, '-' grade, 'APPROVED' status, DATE '2026-07-17' rdate FROM DUAL
  UNION ALL
  SELECT 'rubel.mia@student.example.com', 'CE302', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'rubel.mia@student.example.com', 'CE211', 2026, 'JAN-JUN', 'B+', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'rubel.mia@student.example.com', 'CE212', 2026, 'JAN-JUN', 'D', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'rubel.mia@student.example.com', 'CE201', 2025, 'JUL-DEC', 'C+', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'rubel.mia@student.example.com', 'CE202', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'nadia.sultana@student.example.com', 'CE301', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'nadia.sultana@student.example.com', 'CE302', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'nadia.sultana@student.example.com', 'CE211', 2026, 'JAN-JUN', 'B-', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'nadia.sultana@student.example.com', 'CE212', 2026, 'JAN-JUN', 'A+', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'nadia.sultana@student.example.com', 'CE201', 2025, 'JUL-DEC', 'B-', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'nadia.sultana@student.example.com', 'CE202', 2025, 'JUL-DEC', 'B', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'fardin.ahsan@student.example.com', 'CE311', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'fardin.ahsan@student.example.com', 'CE312', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'fardin.ahsan@student.example.com', 'CE301', 2026, 'JAN-JUN', 'A', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'fardin.ahsan@student.example.com', 'CE302', 2026, 'JAN-JUN', 'C', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'fardin.ahsan@student.example.com', 'CE211', 2025, 'JUL-DEC', 'A', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'fardin.ahsan@student.example.com', 'CE212', 2025, 'JUL-DEC', 'B', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'habib.ullah@student.example.com', 'ME101', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'habib.ullah@student.example.com', 'ME102', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'puja.das@student.example.com', 'ME101', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'puja.das@student.example.com', 'ME102', 2026, 'JUL-DEC', '-', 'PENDING', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'mostafizur.rahman@student.example.com', 'ME111', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'mostafizur.rahman@student.example.com', 'ME112', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'mostafizur.rahman@student.example.com', 'ME101', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'mostafizur.rahman@student.example.com', 'ME102', 2026, 'JAN-JUN', 'C+', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'ishrat.zaman@student.example.com', 'ME201', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'ishrat.zaman@student.example.com', 'ME202', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'ishrat.zaman@student.example.com', 'ME111', 2026, 'JAN-JUN', 'C', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'ishrat.zaman@student.example.com', 'ME112', 2026, 'JAN-JUN', 'D', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'ishrat.zaman@student.example.com', 'ME101', 2025, 'JUL-DEC', 'A-', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'ishrat.zaman@student.example.com', 'ME102', 2025, 'JUL-DEC', 'D', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'kawsar.ahmed@student.example.com', 'ME201', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'kawsar.ahmed@student.example.com', 'ME202', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'kawsar.ahmed@student.example.com', 'ME111', 2026, 'JAN-JUN', 'B+', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'kawsar.ahmed@student.example.com', 'ME112', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'kawsar.ahmed@student.example.com', 'ME101', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'kawsar.ahmed@student.example.com', 'ME102', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'rumana.parvin@student.example.com', 'ME211', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'rumana.parvin@student.example.com', 'ME212', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'rumana.parvin@student.example.com', 'ME201', 2026, 'JAN-JUN', 'A', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'rumana.parvin@student.example.com', 'ME202', 2026, 'JAN-JUN', 'B+', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'rumana.parvin@student.example.com', 'ME111', 2025, 'JUL-DEC', 'A-', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'rumana.parvin@student.example.com', 'ME112', 2025, 'JUL-DEC', 'D', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'sourav.saha@student.example.com', 'ME301', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'sourav.saha@student.example.com', 'ME302', 2026, 'JUL-DEC', '-', 'PENDING', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'sourav.saha@student.example.com', 'ME211', 2026, 'JAN-JUN', 'C', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'sourav.saha@student.example.com', 'ME212', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'sourav.saha@student.example.com', 'ME201', 2025, 'JUL-DEC', 'C', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'sourav.saha@student.example.com', 'ME202', 2025, 'JUL-DEC', 'D', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'mou.akter@student.example.com', 'ME301', 2026, 'JUL-DEC', '-', 'REJECTED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'mou.akter@student.example.com', 'ME302', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'mou.akter@student.example.com', 'ME211', 2026, 'JAN-JUN', 'A', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'mou.akter@student.example.com', 'ME212', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'mou.akter@student.example.com', 'ME201', 2025, 'JUL-DEC', 'D', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'mou.akter@student.example.com', 'ME202', 2025, 'JUL-DEC', 'C+', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'tanjim.hossain@student.example.com', 'ME311', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'tanjim.hossain@student.example.com', 'ME312', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'tanjim.hossain@student.example.com', 'ME301', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'tanjim.hossain@student.example.com', 'ME302', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-16' FROM DUAL
) v
JOIN PERSON ps ON ps.email = v.email
JOIN STUDENT s ON s.student_id = ps.person_id
JOIN COURSE co ON co.course_code = v.code
JOIN COURSE_CLASS cc ON cc.course_code = v.code AND cc.academic_year = v.yr AND cc.offering_period = v.per
WHERE cc.class_id = (SELECT MIN(x.class_id) FROM COURSE_CLASS x
                     WHERE x.course_code = v.code AND x.academic_year = v.yr AND x.offering_period = v.per)
  AND NOT EXISTS (SELECT 1 FROM REGISTRATION r WHERE r.student_id = s.student_id AND r.class_id = cc.class_id)
;

INSERT INTO REGISTRATION (registration_date, grade, level_term, status, approved_by, decided_at, student_id, class_id)
SELECT v.rdate, NULLIF(v.grade, '-'), co.level_term, v.status,
       CASE WHEN v.status = 'PENDING' THEN NULL ELSE (SELECT a.admin_id FROM ADMIN a JOIN PERSON pa ON pa.person_id = a.admin_id WHERE pa.email = 'admin@example.com') END,
       CASE WHEN v.status = 'PENDING' THEN NULL ELSE v.rdate + 2 END,
       s.student_id, cc.class_id
FROM (
  SELECT 'tanjim.hossain@student.example.com' email, 'ME211' code, 2025 yr, 'JUL-DEC' per, 'B+' grade, 'APPROVED' status, DATE '2025-07-17' rdate FROM DUAL
  UNION ALL
  SELECT 'tanjim.hossain@student.example.com', 'ME212', 2025, 'JUL-DEC', 'A', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'shadman.sakib@student.example.com', 'CHE101', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'shadman.sakib@student.example.com', 'CHE102', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'anisha.rahman@student.example.com', 'CHE101', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'anisha.rahman@student.example.com', 'CHE102', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'rony.sarker@student.example.com', 'CHE111', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'rony.sarker@student.example.com', 'CHE112', 2026, 'JUL-DEC', '-', 'PENDING', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'rony.sarker@student.example.com', 'CHE101', 2026, 'JAN-JUN', 'D', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'rony.sarker@student.example.com', 'CHE102', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'bushra.haque@student.example.com', 'CHE201', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'bushra.haque@student.example.com', 'CHE202', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'bushra.haque@student.example.com', 'CHE111', 2026, 'JAN-JUN', 'C+', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'bushra.haque@student.example.com', 'CHE112', 2026, 'JAN-JUN', 'A', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'bushra.haque@student.example.com', 'CHE101', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'bushra.haque@student.example.com', 'CHE102', 2025, 'JUL-DEC', 'B', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'emon.hossain@student.example.com', 'CHE201', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'emon.hossain@student.example.com', 'CHE202', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'emon.hossain@student.example.com', 'CHE111', 2026, 'JAN-JUN', 'B+', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'emon.hossain@student.example.com', 'CHE112', 2026, 'JAN-JUN', 'B-', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'emon.hossain@student.example.com', 'CHE101', 2025, 'JUL-DEC', 'A', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'emon.hossain@student.example.com', 'CHE102', 2025, 'JUL-DEC', 'A', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'shabnam.mustary@student.example.com', 'CHE211', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'shabnam.mustary@student.example.com', 'CHE212', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'shabnam.mustary@student.example.com', 'CHE201', 2026, 'JAN-JUN', 'C', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'shabnam.mustary@student.example.com', 'CHE202', 2026, 'JAN-JUN', 'B+', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'shabnam.mustary@student.example.com', 'CHE111', 2025, 'JUL-DEC', 'B-', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'shabnam.mustary@student.example.com', 'CHE112', 2025, 'JUL-DEC', 'A-', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'al.amin@student.example.com', 'CHE301', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'al.amin@student.example.com', 'CHE302', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'al.amin@student.example.com', 'CHE211', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'al.amin@student.example.com', 'CHE212', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'al.amin@student.example.com', 'CHE201', 2025, 'JUL-DEC', 'A+', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'al.amin@student.example.com', 'CHE202', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'jannatul.ferdous@student.example.com', 'CHE301', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'jannatul.ferdous@student.example.com', 'CHE302', 2026, 'JUL-DEC', '-', 'PENDING', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'jannatul.ferdous@student.example.com', 'CHE211', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'jannatul.ferdous@student.example.com', 'CHE212', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'jannatul.ferdous@student.example.com', 'CHE201', 2025, 'JUL-DEC', 'B', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'jannatul.ferdous@student.example.com', 'CHE202', 2025, 'JUL-DEC', 'B-', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'rayhan.kabir@student.example.com', 'CHE311', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'rayhan.kabir@student.example.com', 'CHE312', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'rayhan.kabir@student.example.com', 'CHE301', 2026, 'JAN-JUN', 'B', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'rayhan.kabir@student.example.com', 'CHE302', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'rayhan.kabir@student.example.com', 'CHE211', 2025, 'JUL-DEC', 'F', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'rayhan.kabir@student.example.com', 'CHE212', 2025, 'JUL-DEC', 'B-', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'munira.sultana@student.example.com', 'MAT101', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'munira.sultana@student.example.com', 'MAT102', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'shohel.rana@student.example.com', 'MAT101', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'shohel.rana@student.example.com', 'MAT102', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'nishat.tasnim@student.example.com', 'MAT111', 2026, 'JUL-DEC', '-', 'REJECTED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'nishat.tasnim@student.example.com', 'MAT112', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'nishat.tasnim@student.example.com', 'MAT101', 2026, 'JAN-JUN', 'B-', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'nishat.tasnim@student.example.com', 'MAT102', 2026, 'JAN-JUN', 'C', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'foysal.ahmed@student.example.com', 'MAT201', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'foysal.ahmed@student.example.com', 'MAT202', 2026, 'JUL-DEC', '-', 'PENDING', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'foysal.ahmed@student.example.com', 'MAT111', 2026, 'JAN-JUN', 'B-', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'foysal.ahmed@student.example.com', 'MAT112', 2026, 'JAN-JUN', 'C+', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'foysal.ahmed@student.example.com', 'MAT101', 2025, 'JUL-DEC', 'B-', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'foysal.ahmed@student.example.com', 'MAT102', 2025, 'JUL-DEC', 'A-', 'APPROVED', DATE '2025-07-15' FROM DUAL
) v
JOIN PERSON ps ON ps.email = v.email
JOIN STUDENT s ON s.student_id = ps.person_id
JOIN COURSE co ON co.course_code = v.code
JOIN COURSE_CLASS cc ON cc.course_code = v.code AND cc.academic_year = v.yr AND cc.offering_period = v.per
WHERE cc.class_id = (SELECT MIN(x.class_id) FROM COURSE_CLASS x
                     WHERE x.course_code = v.code AND x.academic_year = v.yr AND x.offering_period = v.per)
  AND NOT EXISTS (SELECT 1 FROM REGISTRATION r WHERE r.student_id = s.student_id AND r.class_id = cc.class_id)
;

INSERT INTO REGISTRATION (registration_date, grade, level_term, status, approved_by, decided_at, student_id, class_id)
SELECT v.rdate, NULLIF(v.grade, '-'), co.level_term, v.status,
       CASE WHEN v.status = 'PENDING' THEN NULL ELSE (SELECT a.admin_id FROM ADMIN a JOIN PERSON pa ON pa.person_id = a.admin_id WHERE pa.email = 'admin@example.com') END,
       CASE WHEN v.status = 'PENDING' THEN NULL ELSE v.rdate + 2 END,
       s.student_id, cc.class_id
FROM (
  SELECT 'riya.ghosh@student.example.com' email, 'MAT201' code, 2026 yr, 'JUL-DEC' per, '-' grade, 'APPROVED' status, DATE '2026-07-17' rdate FROM DUAL
  UNION ALL
  SELECT 'riya.ghosh@student.example.com', 'MAT202', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-17' FROM DUAL
  UNION ALL
  SELECT 'riya.ghosh@student.example.com', 'MAT111', 2026, 'JAN-JUN', 'A', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'riya.ghosh@student.example.com', 'MAT112', 2026, 'JAN-JUN', 'B+', 'APPROVED', DATE '2026-01-15' FROM DUAL
  UNION ALL
  SELECT 'riya.ghosh@student.example.com', 'MAT101', 2025, 'JUL-DEC', 'A', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'riya.ghosh@student.example.com', 'MAT102', 2025, 'JUL-DEC', 'A+', 'APPROVED', DATE '2025-07-16' FROM DUAL
  UNION ALL
  SELECT 'imtiaz.ahmed@student.example.com', 'MAT211', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'imtiaz.ahmed@student.example.com', 'MAT212', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-18' FROM DUAL
  UNION ALL
  SELECT 'imtiaz.ahmed@student.example.com', 'MAT201', 2026, 'JAN-JUN', 'C+', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'imtiaz.ahmed@student.example.com', 'MAT202', 2026, 'JAN-JUN', 'B+', 'APPROVED', DATE '2026-01-16' FROM DUAL
  UNION ALL
  SELECT 'imtiaz.ahmed@student.example.com', 'MAT111', 2025, 'JUL-DEC', 'B', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'imtiaz.ahmed@student.example.com', 'MAT112', 2025, 'JUL-DEC', 'A', 'APPROVED', DATE '2025-07-17' FROM DUAL
  UNION ALL
  SELECT 'sultana.razia@student.example.com', 'MAT301', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'sultana.razia@student.example.com', 'MAT302', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-14' FROM DUAL
  UNION ALL
  SELECT 'sultana.razia@student.example.com', 'MAT211', 2026, 'JAN-JUN', 'C', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'sultana.razia@student.example.com', 'MAT212', 2026, 'JAN-JUN', 'B-', 'APPROVED', DATE '2026-01-12' FROM DUAL
  UNION ALL
  SELECT 'sultana.razia@student.example.com', 'MAT201', 2025, 'JUL-DEC', 'C+', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'sultana.razia@student.example.com', 'MAT202', 2025, 'JUL-DEC', 'B', 'APPROVED', DATE '2025-07-13' FROM DUAL
  UNION ALL
  SELECT 'mahadi.hasan@student.example.com', 'MAT301', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'mahadi.hasan@student.example.com', 'MAT302', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-15' FROM DUAL
  UNION ALL
  SELECT 'mahadi.hasan@student.example.com', 'MAT211', 2026, 'JAN-JUN', 'A-', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'mahadi.hasan@student.example.com', 'MAT212', 2026, 'JAN-JUN', 'A', 'APPROVED', DATE '2026-01-13' FROM DUAL
  UNION ALL
  SELECT 'mahadi.hasan@student.example.com', 'MAT201', 2025, 'JUL-DEC', 'B+', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'mahadi.hasan@student.example.com', 'MAT202', 2025, 'JUL-DEC', 'A', 'APPROVED', DATE '2025-07-14' FROM DUAL
  UNION ALL
  SELECT 'urmi.akter@student.example.com', 'MAT311', 2026, 'JUL-DEC', '-', 'APPROVED', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'urmi.akter@student.example.com', 'MAT312', 2026, 'JUL-DEC', '-', 'PENDING', DATE '2026-07-16' FROM DUAL
  UNION ALL
  SELECT 'urmi.akter@student.example.com', 'MAT301', 2026, 'JAN-JUN', 'A', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'urmi.akter@student.example.com', 'MAT302', 2026, 'JAN-JUN', 'D', 'APPROVED', DATE '2026-01-14' FROM DUAL
  UNION ALL
  SELECT 'urmi.akter@student.example.com', 'MAT211', 2025, 'JUL-DEC', 'B-', 'APPROVED', DATE '2025-07-15' FROM DUAL
  UNION ALL
  SELECT 'urmi.akter@student.example.com', 'MAT212', 2025, 'JUL-DEC', 'C+', 'APPROVED', DATE '2025-07-15' FROM DUAL
) v
JOIN PERSON ps ON ps.email = v.email
JOIN STUDENT s ON s.student_id = ps.person_id
JOIN COURSE co ON co.course_code = v.code
JOIN COURSE_CLASS cc ON cc.course_code = v.code AND cc.academic_year = v.yr AND cc.offering_period = v.per
WHERE cc.class_id = (SELECT MIN(x.class_id) FROM COURSE_CLASS x
                     WHERE x.course_code = v.code AND x.academic_year = v.yr AND x.offering_period = v.per)
  AND NOT EXISTS (SELECT 1 FROM REGISTRATION r WHERE r.student_id = s.student_id AND r.class_id = cc.class_id)
;

-- ----------------------------------------------------------
-- 10. EXAM + EXAM_RESULT — for the current-semester CSE classes (guarded by exam_type + class)
-- ----------------------------------------------------------
INSERT INTO EXAM (exam_type, exam_date, class_id)
SELECT v.etype, v.edate, cc.class_id
FROM (
  SELECT 'CSE101' code, 'Midterm' etype, TIMESTAMP '2026-10-15 09:00:00' edate FROM DUAL
  UNION ALL
  SELECT 'CSE102', 'Midterm', TIMESTAMP '2026-10-16 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE103', 'Midterm', TIMESTAMP '2026-10-17 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE111', 'Midterm', TIMESTAMP '2026-10-18 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE112', 'Midterm', TIMESTAMP '2026-10-19 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE113', 'Midterm', TIMESTAMP '2026-10-20 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE201', 'Midterm', TIMESTAMP '2026-10-15 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE202', 'Midterm', TIMESTAMP '2026-10-16 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE203', 'Midterm', TIMESTAMP '2026-10-17 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE211', 'Midterm', TIMESTAMP '2026-10-18 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE212', 'Midterm', TIMESTAMP '2026-10-19 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE213', 'Midterm', TIMESTAMP '2026-10-20 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE301', 'Midterm', TIMESTAMP '2026-10-15 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE302', 'Midterm', TIMESTAMP '2026-10-16 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE303', 'Midterm', TIMESTAMP '2026-10-17 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE311', 'Midterm', TIMESTAMP '2026-10-18 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE312', 'Midterm', TIMESTAMP '2026-10-19 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE313', 'Midterm', TIMESTAMP '2026-10-20 09:00:00' FROM DUAL
  UNION ALL
  SELECT 'CSE301', 'Final', TIMESTAMP '2026-12-10 09:00:00' FROM DUAL
) v
JOIN COURSE_CLASS cc ON cc.course_code = v.code AND cc.academic_year = 2026 AND cc.offering_period = 'JUL-DEC'
WHERE cc.class_id = (SELECT MIN(x.class_id) FROM COURSE_CLASS x
                     WHERE x.course_code = v.code AND x.academic_year = 2026 AND x.offering_period = 'JUL-DEC')
  AND NOT EXISTS (SELECT 1 FROM EXAM e WHERE e.exam_type = v.etype AND e.class_id = cc.class_id)
;

INSERT INTO EXAM_RESULT (student_id, exam_id, marks_obtained)
SELECT ps.person_id, e.exam_id, v.marks
FROM (
  SELECT 'ayesha.siddika@student.example.com' email, 'CSE101' code, 25.5 marks FROM DUAL
  UNION ALL
  SELECT 'ayesha.siddika@student.example.com', 'CSE102', 24.5 FROM DUAL
  UNION ALL
  SELECT 'ayesha.siddika@student.example.com', 'CSE103', 15.0 FROM DUAL
  UNION ALL
  SELECT 'mahir.faisal@student.example.com', 'CSE101', 27.5 FROM DUAL
  UNION ALL
  SELECT 'mahir.faisal@student.example.com', 'CSE102', 23.0 FROM DUAL
  UNION ALL
  SELECT 'mahir.faisal@student.example.com', 'CSE103', 28.0 FROM DUAL
  UNION ALL
  SELECT 'sadia.afrin@student.example.com', 'CSE111', 14.0 FROM DUAL
  UNION ALL
  SELECT 'sadia.afrin@student.example.com', 'CSE112', 26.5 FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'CSE201', 15.5 FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'CSE202', 16.0 FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'CSE203', 21.5 FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', 'CSE202', 28.0 FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', 'CSE203', 26.0 FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'CSE211', 25.0 FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'CSE212', 22.5 FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'CSE213', 14.5 FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 'CSE301', 25.5 FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 'CSE302', 26.5 FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 'CSE303', 25.0 FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', 'CSE301', 27.5 FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', 'CSE302', 21.0 FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', 'CSE311', 22.5 FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', 'CSE312', 22.0 FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', 'CSE313', 18.0 FROM DUAL
) v
JOIN PERSON ps ON ps.email = v.email
JOIN COURSE_CLASS cc ON cc.course_code = v.code AND cc.academic_year = 2026 AND cc.offering_period = 'JUL-DEC'
JOIN EXAM e ON e.class_id = cc.class_id AND e.exam_type = 'Midterm'
WHERE cc.class_id = (SELECT MIN(x.class_id) FROM COURSE_CLASS x
                     WHERE x.course_code = v.code AND x.academic_year = 2026 AND x.offering_period = 'JUL-DEC')
  AND NOT EXISTS (SELECT 1 FROM EXAM_RESULT er WHERE er.student_id = ps.person_id AND er.exam_id = e.exam_id)
;

-- ----------------------------------------------------------
-- 11. NOTICE — guarded by (title, admin)
-- ----------------------------------------------------------
INSERT INTO NOTICE (title, admin_id)
SELECT v.title, a.admin_id
FROM (
  SELECT '2026 Registration Open' title, 'admin@example.com' email FROM DUAL
  UNION ALL
  SELECT 'Jul-Dec 2026 Semester: Class Routine Published', 'admin@example.com' FROM DUAL
  UNION ALL
  SELECT 'Midterm Exams Begin 15 October 2026', 'registrar@example.com' FROM DUAL
  UNION ALL
  SELECT 'Fee Payment Deadline for Jul-Dec 2026', 'registrar@example.com' FROM DUAL
) v
JOIN PERSON pa ON pa.email = v.email
JOIN ADMIN a ON a.admin_id = pa.person_id
WHERE NOT EXISTS (SELECT 1 FROM NOTICE n WHERE n.title = v.title AND n.admin_id = a.admin_id)
;

-- ----------------------------------------------------------
-- 12. SCHOLARSHIP + STUDENT_SCHOLARSHIP (semester recorded as academic_year + level_term)
-- ----------------------------------------------------------
INSERT INTO SCHOLARSHIP (scholarship_name, amount)
SELECT v.sname, v.amount
FROM (
  SELECT 'Merit Scholarship' sname, 15000 amount FROM DUAL
  UNION ALL
  SELECT 'Need-Based Grant', 10000 FROM DUAL
  UNION ALL
  SELECT 'Dean''s List Award', 5000 FROM DUAL
) v
WHERE NOT EXISTS (SELECT 1 FROM SCHOLARSHIP x WHERE x.scholarship_name = v.sname)
;

INSERT INTO STUDENT_SCHOLARSHIP (student_id, scholarship_id, academic_year, level_term, awarded_date, approved_by)
SELECT ps.person_id, sc.scholarship_id, 2026, s.level_term, DATE '2026-09-05', a.admin_id
FROM (
  SELECT 'rafiul.student@example.com' email, 'Merit Scholarship' sname FROM DUAL
  UNION ALL
  SELECT 'ayesha.siddika@student.example.com', 'Merit Scholarship' FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 'Need-Based Grant' FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 'Dean''s List Award' FROM DUAL
  UNION ALL
  SELECT 'fahim.shahriar@student.example.com', 'Merit Scholarship' FROM DUAL
  UNION ALL
  SELECT 'maliha.karim@student.example.com', 'Need-Based Grant' FROM DUAL
  UNION ALL
  SELECT 'tahmina.sultana@student.example.com', 'Dean''s List Award' FROM DUAL
  UNION ALL
  SELECT 'arman.kabir@student.example.com', 'Need-Based Grant' FROM DUAL
  UNION ALL
  SELECT 'anika.tahsin@student.example.com', 'Merit Scholarship' FROM DUAL
  UNION ALL
  SELECT 'israt.jahan@student.example.com', 'Need-Based Grant' FROM DUAL
  UNION ALL
  SELECT 'jubayer.hossain@student.example.com', 'Merit Scholarship' FROM DUAL
  UNION ALL
  SELECT 'asif.iqbal@student.example.com', 'Need-Based Grant' FROM DUAL
  UNION ALL
  SELECT 'habib.ullah@student.example.com', 'Merit Scholarship' FROM DUAL
  UNION ALL
  SELECT 'mostafizur.rahman@student.example.com', 'Need-Based Grant' FROM DUAL
  UNION ALL
  SELECT 'shadman.sakib@student.example.com', 'Merit Scholarship' FROM DUAL
  UNION ALL
  SELECT 'emon.hossain@student.example.com', 'Dean''s List Award' FROM DUAL
  UNION ALL
  SELECT 'jannatul.ferdous@student.example.com', 'Need-Based Grant' FROM DUAL
  UNION ALL
  SELECT 'munira.sultana@student.example.com', 'Merit Scholarship' FROM DUAL
  UNION ALL
  SELECT 'imtiaz.ahmed@student.example.com', 'Need-Based Grant' FROM DUAL
  UNION ALL
  SELECT 'sultana.razia@student.example.com', 'Dean''s List Award' FROM DUAL
) v
JOIN PERSON ps ON ps.email = v.email
JOIN STUDENT s ON s.student_id = ps.person_id
JOIN SCHOLARSHIP sc ON sc.scholarship_name = v.sname
JOIN PERSON pa ON pa.email = 'admin@example.com'
JOIN ADMIN a ON a.admin_id = pa.person_id
WHERE NOT EXISTS (SELECT 1 FROM STUDENT_SCHOLARSHIP ss WHERE ss.student_id = s.student_id
                  AND ss.scholarship_id = sc.scholarship_id AND ss.academic_year = 2026 AND ss.level_term = s.level_term)
;

-- ----------------------------------------------------------
-- 13. PAYMENT — one tuition payment per student for the current semester
-- ----------------------------------------------------------
INSERT INTO PAYMENT (amount, student_id, academic_year, level_term)
SELECT v.amount, s.student_id, 2026, s.level_term
FROM (
  SELECT 'ayesha.siddika@student.example.com' email, 27500 amount FROM DUAL
  UNION ALL
  SELECT 'mahir.faisal@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'sadia.afrin@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'omar.faruk@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'lamia.tabassum@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'zubayer.rahman@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'rafiul.student@example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'nusrat.student@example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'tahsin.reza@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'fahim.shahriar@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'maliha.karim@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'rakib.hasan@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'sumaiya.akter@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'nabila.islam@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'tanvir.student@example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'shakib.chowdhury@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'tahmina.sultana@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'arman.kabir@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'anika.tahsin@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'rifat.hossain@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'mim.akter@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'sabbir.ahmed@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'farhana.yasmin@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'nayeem.uddin@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'israt.jahan@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'tawhid.alam@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'sharmin.nahar@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'jubayer.hossain@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'raisa.chowdhury@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'mehedi.hasan@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'tasfia.rahman@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'asif.iqbal@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'sanjida.khatun@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'rubel.mia@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'nadia.sultana@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'fardin.ahsan@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'habib.ullah@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'puja.das@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'mostafizur.rahman@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'ishrat.zaman@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'kawsar.ahmed@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'rumana.parvin@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'sourav.saha@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'mou.akter@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'tanjim.hossain@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'shadman.sakib@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'anisha.rahman@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'rony.sarker@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'bushra.haque@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'emon.hossain@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'shabnam.mustary@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'al.amin@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'jannatul.ferdous@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'rayhan.kabir@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'munira.sultana@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'shohel.rana@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'nishat.tasnim@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'foysal.ahmed@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'riya.ghosh@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'imtiaz.ahmed@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'sultana.razia@student.example.com', 27500 FROM DUAL
  UNION ALL
  SELECT 'mahadi.hasan@student.example.com', 25000 FROM DUAL
  UNION ALL
  SELECT 'urmi.akter@student.example.com', 25000 FROM DUAL
) v
JOIN PERSON ps ON ps.email = v.email
JOIN STUDENT s ON s.student_id = ps.person_id
WHERE NOT EXISTS (SELECT 1 FROM PAYMENT pay WHERE pay.student_id = s.student_id AND pay.academic_year = 2026 AND pay.level_term = s.level_term)
;

-- ----------------------------------------------------------
-- 14. ADVISOR_HISTORY — every student gets an advisor from their own department
-- ----------------------------------------------------------
INSERT INTO ADVISOR_HISTORY (start_date, faculty_id, student_id)
SELECT v.sdate, pf.person_id, ps.person_id
FROM (
  SELECT 'kamrul.hasan@example.com' femail, 'ayesha.siddika@student.example.com' semail, DATE '2025-07-10' sdate FROM DUAL
  UNION ALL
  SELECT 'mahbub.alam@example.com', 'mahir.faisal@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'sabrina.chowdhury@example.com', 'sadia.afrin@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'imran.hossain@example.com', 'omar.faruk@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'kamrul.hasan@example.com', 'lamia.tabassum@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'mahbub.alam@example.com', 'zubayer.rahman@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'sabrina.chowdhury@example.com', 'rafiul.student@example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'imran.hossain@example.com', 'nusrat.student@example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'kamrul.hasan@example.com', 'tahsin.reza@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'farzana.rahman@example.com', 'fahim.shahriar@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'rezaul.karim@example.com', 'maliha.karim@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'nazmul.huda@example.com', 'rakib.hasan@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'farzana.rahman@example.com', 'sumaiya.akter@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'rezaul.karim@example.com', 'nabila.islam@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'nazmul.huda@example.com', 'tanvir.student@example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'farzana.rahman@example.com', 'shakib.chowdhury@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'rezaul.karim@example.com', 'tahmina.sultana@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'nazmul.huda@example.com', 'arman.kabir@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'shirin.akter@example.com', 'anika.tahsin@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'arif.mahmud@example.com', 'rifat.hossain@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'tasnim.jahan@example.com', 'mim.akter@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'shirin.akter@example.com', 'sabbir.ahmed@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'arif.mahmud@example.com', 'farhana.yasmin@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'tasnim.jahan@example.com', 'nayeem.uddin@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'shirin.akter@example.com', 'israt.jahan@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'arif.mahmud@example.com', 'tawhid.alam@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'tasnim.jahan@example.com', 'sharmin.nahar@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'anisur.rahman@example.com', 'jubayer.hossain@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'mahfuza.khatun@example.com', 'raisa.chowdhury@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'shafiqul.islam@example.com', 'mehedi.hasan@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'anisur.rahman@example.com', 'tasfia.rahman@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'mahfuza.khatun@example.com', 'asif.iqbal@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'shafiqul.islam@example.com', 'sanjida.khatun@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'anisur.rahman@example.com', 'rubel.mia@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'mahfuza.khatun@example.com', 'nadia.sultana@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'shafiqul.islam@example.com', 'fardin.ahsan@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'habibur.rahman@example.com', 'habib.ullah@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'sajjad.hossain@example.com', 'puja.das@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'ferdous.ahmed@example.com', 'mostafizur.rahman@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'habibur.rahman@example.com', 'ishrat.zaman@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'sajjad.hossain@example.com', 'kawsar.ahmed@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'ferdous.ahmed@example.com', 'rumana.parvin@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'habibur.rahman@example.com', 'sourav.saha@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'sajjad.hossain@example.com', 'mou.akter@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'ferdous.ahmed@example.com', 'tanjim.hossain@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'nasrin.sultana@example.com', 'shadman.sakib@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'monirul.islam@example.com', 'anisha.rahman@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'rashed.khan@example.com', 'rony.sarker@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'nasrin.sultana@example.com', 'bushra.haque@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'monirul.islam@example.com', 'emon.hossain@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'rashed.khan@example.com', 'shabnam.mustary@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'nasrin.sultana@example.com', 'al.amin@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'monirul.islam@example.com', 'jannatul.ferdous@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'rashed.khan@example.com', 'rayhan.kabir@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'kabir.uddin@example.com', 'munira.sultana@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'salma.begum@example.com', 'shohel.rana@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'jahid.hasan@example.com', 'nishat.tasnim@student.example.com', DATE '2025-07-10' FROM DUAL
  UNION ALL
  SELECT 'kabir.uddin@example.com', 'foysal.ahmed@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'salma.begum@example.com', 'riya.ghosh@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'jahid.hasan@example.com', 'imtiaz.ahmed@student.example.com', DATE '2024-07-10' FROM DUAL
  UNION ALL
  SELECT 'kabir.uddin@example.com', 'sultana.razia@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'salma.begum@example.com', 'mahadi.hasan@student.example.com', DATE '2023-07-10' FROM DUAL
  UNION ALL
  SELECT 'jahid.hasan@example.com', 'urmi.akter@student.example.com', DATE '2023-07-10' FROM DUAL
) v
JOIN PERSON pf ON pf.email = v.femail
JOIN PERSON ps ON ps.email = v.semail
WHERE NOT EXISTS (SELECT 1 FROM ADVISOR_HISTORY ah WHERE ah.faculty_id = pf.person_id AND ah.student_id = ps.person_id)
;

-- ----------------------------------------------------------
-- 15. DEPARTMENT_MANAGEMENT — guarded by primary key (dept_id, admin_id)
-- ----------------------------------------------------------
INSERT INTO DEPARTMENT_MANAGEMENT (dept_id, admin_id)
SELECT d.dept_id, a.admin_id
FROM (
  SELECT 'admin@example.com' email, 'Computer Science & Engineering' dname FROM DUAL
  UNION ALL
  SELECT 'registrar@example.com', 'Electrical & Electronic Engineering' FROM DUAL
  UNION ALL
  SELECT 'registrar@example.com', 'Business & Information Systems' FROM DUAL
  UNION ALL
  SELECT 'registrar@example.com', 'Civil Engineering' FROM DUAL
  UNION ALL
  SELECT 'registrar@example.com', 'Mechanical Engineering' FROM DUAL
  UNION ALL
  SELECT 'registrar@example.com', 'Chemical Engineering' FROM DUAL
  UNION ALL
  SELECT 'registrar@example.com', 'Mathematics' FROM DUAL
) v
JOIN PERSON pa ON pa.email = v.email
JOIN ADMIN a ON a.admin_id = pa.person_id
JOIN DEPARTMENT d ON d.dept_name = v.dname
WHERE NOT EXISTS (SELECT 1 FROM DEPARTMENT_MANAGEMENT x WHERE x.dept_id = d.dept_id AND x.admin_id = a.admin_id)
;

COMMIT;
