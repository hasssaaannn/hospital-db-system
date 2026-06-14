<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>IVOR Hospital</title>
    <link rel="stylesheet" href="style.css">
    <style>
        .hero {
            max-width: 900px;
            margin: 0 auto;
            padding: 72px 24px 48px;
        }
        .hero .label {
            font-family: 'DM Mono', monospace;
            font-size: 11px; color: var(--accent);
            letter-spacing: 3px; text-transform: uppercase;
            margin-bottom: 16px;
        }
        .hero h1 {
            font-family: 'Bebas Neue', sans-serif;
            font-size: 80px; line-height: 0.9;
            letter-spacing: 4px; margin-bottom: 20px;
        }
        .hero h1 span { color: var(--accent); }
        .hero p {
            font-size: 14px; color: var(--muted);
            max-width: 380px; line-height: 1.7;
            margin-bottom: 52px;
        }
        .cards {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 14px;
            max-width: 900px;
            margin: 0 auto;
            padding: 0 24px 72px;
        }
        .card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 8px;
            padding: 28px 22px;
            text-decoration: none;
            color: var(--text);
            display: block;
            transition: background 0.2s, border-color 0.2s;
        }
        .card:hover { background: var(--surface2); }
        .card.c1:hover { border-color: var(--accent); }
        .card.c2:hover { border-color: var(--blue); }
        .card.c3:hover { border-color: var(--red); }
        .card-num {
            font-family: 'DM Mono', monospace;
            font-size: 10px; color: var(--faint);
            margin-bottom: 18px;
        }
        .card-icon { font-size: 24px; margin-bottom: 12px; display: block; }
        .card h2 { font-size: 14px; font-weight: 600; margin-bottom: 8px; }
        .card.c1 h2 { color: var(--accent); }
        .card.c2 h2 { color: var(--blue); }
        .card.c3 h2 { color: var(--red); }
        .card p { font-size: 12px; color: var(--muted); line-height: 1.6; margin-bottom: 20px; }
        .card-go { font-family: 'DM Mono', monospace; font-size: 11px; }
        .card.c1 .card-go { color: var(--accent); }
        .card.c2 .card-go { color: var(--blue); }
        .card.c3 .card-go { color: var(--red); }
    </style>
</head>
<body>

<header>
    <div class="logo">
        <div class="cross">+</div>
        <div class="logo-name">IVOR <span>HOSPITAL</span></div>
    </div>
    <div class="header-tag">CS204 — FAST NUCES Islamabad</div>
</header>

<div class="hero">
    <div class="label">Hospital Information System</div>
    <h1>IVOR<br><span>PAINE</span></h1>
    <p>Memorial Hospital database system. Select a form below to view patient records, ward info, or doctor performance.</p>
</div>

<div class="cards">
    <a href="patient_form.php" class="card c1">
        <div class="card-num">FORM 01</div>
        <span class="card-icon">🧑‍⚕️</span>
        <h2>Patient Record</h2>
        <p>Enter a patient number to get their full medical profile, complaints, treatments, and ward details.</p>
        <div class="card-go">Open →</div>
    </a>
    <a href="ward_report.php" class="card c2">
        <div class="card-num">FORM 02</div>
        <span class="card-icon">🏨</span>
        <h2>Ward Report</h2>
        <p>Select a ward to see bed occupancy, nursing staff, care units, and all admitted patients.</p>
        <div class="card-go">Open →</div>
    </a>
    <a href="doctor_performance.php" class="card c3">
        <div class="card-num">FORM 03</div>
        <span class="card-icon">📋</span>
        <h2>Consultant Team Record</h2>
        <p>Select a doctor to view their performance review history and current patient list.</p>
        <div class="card-go">Open →</div>
    </a>
</div>

<footer>IVOR Paine Memorial Hospital — I240528_I240846_I240553_I240548_DataBase Lab Project — FAST NUCES Islamabad</footer>

</body>
</html>
