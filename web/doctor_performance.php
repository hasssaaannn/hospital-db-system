<?php
require_once 'db.php';
$doctor = null; $reviews = []; $patients = []; $experience = []; $error = '';

$doctors = [];
$stmtD = sqlsrv_query($conn, "SELECT d.staff_no, s.name, d.position FROM DOCTOR d JOIN STAFF s ON s.staff_no=d.staff_no ORDER BY s.name");
while ($r = sqlsrv_fetch_array($stmtD, SQLSRV_FETCH_ASSOC)) $doctors[] = $r;

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['staff_no'])) {
    $staffNo = (int) $_POST['staff_no'];
    $stmtDi = sqlsrv_query($conn,
        "SELECT d.staff_no, s.name, d.position, d.date_joined_team,
                s_con.name AS consultant_name, sp.speciality_name
         FROM DOCTOR d JOIN STAFF s ON s.staff_no=d.staff_no
         JOIN CONSULTANT con ON con.staff_no=d.consultant_no
         JOIN STAFF s_con ON s_con.staff_no=con.staff_no
         JOIN SPECIALITY sp ON sp.speciality_id=con.speciality_id
         WHERE d.staff_no=?", [$staffNo]);
    if ($stmtDi && sqlsrv_has_rows($stmtDi)) {
        $doctor = sqlsrv_fetch_array($stmtDi, SQLSRV_FETCH_ASSOC);
    } else { $error = "No doctor found with Staff No: $staffNo"; }
    if ($doctor) {
        $stmtR = sqlsrv_query($conn,
            "SELECT dp.review_date, dp.grade, s_con.name AS reviewed_by
             FROM DOCTOR_PERFORMANCE dp
             JOIN CONSULTANT con ON con.staff_no=dp.consultant_staffno
             JOIN STAFF s_con ON s_con.staff_no=con.staff_no
             WHERE dp.doctor_staffno=? ORDER BY dp.review_date", [$staffNo]);
        while ($row = sqlsrv_fetch_array($stmtR, SQLSRV_FETCH_ASSOC)) $reviews[] = $row;

        $stmtE = sqlsrv_query($conn,
            "SELECT from_date, to_date, position, establishment
             FROM DOCTOR_EXPERIENCE
             WHERE staff_no=? ORDER BY from_date", [$staffNo]);
        if ($stmtE) {
            while ($row = sqlsrv_fetch_array($stmtE, SQLSRV_FETCH_ASSOC)) $experience[] = $row;
        }

        $stmtPat = sqlsrv_query($conn,
            "SELECT p.patient_no, p.patient_name, p.ward_name, p.date_admitted, cu.unit_no
             FROM PATIENT p JOIN CARE_UNIT cu ON cu.unit_no=p.unit_no
             WHERE p.doctor_staffno=? ORDER BY p.patient_name", [$staffNo]);
        while ($row = sqlsrv_fetch_array($stmtPat, SQLSRV_FETCH_ASSOC)) $patients[] = $row;
    }
}
function fd($d) {
    if (!$d) return '—';
    if ($d instanceof DateTime) return $d->format('d M Y');
    return date('d M Y', strtotime($d));
}
$gradeBadge = [
    'A' => 'badge-green', 'B' => 'badge-blue',
    'C' => 'badge-yellow', 'D' => 'badge-red', 'F' => 'badge-red'
];
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Doctor Performance — IVOR</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

<header>
    <a href="index.php" class="logo">
        <div class="cross">+</div>
        <div class="logo-name">IVOR <span>HOSPITAL</span></div>
    </a>
    <div class="header-tag">CS204 — FAST NUCES Islamabad</div>
</header>

<nav>
    <a href="patient_form.php">Patient Record</a>
    <a href="ward_report.php">Ward Report</a>
    <a href="doctor_performance.php" class="active">Consultant Team Record</a>
</nav>

<div class="page-wrap">

    <div class="page-title">
        <div class="label">Form 03</div>
        <h1>Consultant Team Record </h1>
        <p>Select a doctor to view their performance review history and current patients.</p>
    </div>

    <div class="search-box">
        <span class="field-label">Doctor (Staff No)</span>
        <form method="POST">
            <div class="search-row">
                <select name="staff_no" required style="max-width:400px;">
                    <option value="">— Select a Doctor —</option>
                    <?php foreach ($doctors as $doc): ?>
                        <option value="<?= $doc['staff_no'] ?>"
                            <?= (isset($_POST['staff_no']) && (int)$_POST['staff_no']===$doc['staff_no']) ? 'selected' : '' ?>>
                            #<?= $doc['staff_no'] ?> — <?= htmlspecialchars(ucwords($doc['name'])) ?>
                            (<?= str_replace('_',' ',$doc['position']) ?>)
                        </option>
                    <?php endforeach; ?>
                </select>
                <button type="submit">View</button>
            </div>
        </form>
    </div>

    <?php if ($error): ?>
        <div class="error-msg">⚠ <?= htmlspecialchars($error) ?></div>
    <?php endif; ?>

    <?php if ($doctor): ?>

        <div class="sec-title">Doctor Information</div>
        <div class="info-table-wrap">
            <table class="info-table">
                <tr><td>Staff No</td><td><?= $doctor['staff_no'] ?></td></tr>
                <tr><td>Name</td><td><?= htmlspecialchars(ucwords($doctor['name'])) ?></td></tr>
                <tr><td>Position</td><td><?= str_replace('_',' ',$doctor['position']) ?></td></tr>
                <tr><td>Date Joined Team</td><td><?= fd($doctor['date_joined_team']) ?></td></tr>
                <tr><td>Consultant</td><td><?= htmlspecialchars(ucwords($doctor['consultant_name'])) ?></td></tr>
                <tr><td>Speciality</td><td><?= htmlspecialchars($doctor['speciality_name']) ?></td></tr>
            </table>
        </div>

        <div class="sec-title">Previous Experience</div>
        <?php if (empty($experience)): ?>
            <p style="color:var(--muted);font-size:13px;">No previous experience recorded.</p>
        <?php else: ?>
        <div class="data-table-wrap">
            <table class="data-table">
                <thead>
                    <tr><th>From Date</th><th>To Date</th><th>Position</th><th>Establishment</th></tr>
                </thead>
                <tbody>
                    <?php foreach ($experience as $e): ?>
                    <tr>
                        <td><?= fd($e['from_date']) ?></td>
                        <td><?= $e['to_date'] ? fd($e['to_date']) : '<span class="badge badge-green">Current</span>' ?></td>
                        <td><?= htmlspecialchars(str_replace('_',' ',$e['position'])) ?></td>
                        <td class="name-cell"><?= htmlspecialchars($e['establishment']) ?></td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
        <?php endif; ?>

        <div class="sec-title">Performance Reviews (<?= count($reviews) ?>)</div>
        <?php if (empty($reviews)): ?>
            <p style="color:var(--muted);font-size:13px;">No reviews recorded.</p>
        <?php else: ?>
        <div class="data-table-wrap">
            <table class="data-table">
                <thead>
                    <tr><th>#</th><th>Review Date</th><th>Grade</th><th>Reviewed By</th></tr>
                </thead>
                <tbody>
                    <?php foreach ($reviews as $i => $r):
                        $bc = $gradeBadge[$r['grade']] ?? 'badge-grey';
                    ?>
                    <tr>
                        <td class="mono"><?= str_pad($i+1, 2, '0', STR_PAD_LEFT) ?></td>
                        <td><?= fd($r['review_date']) ?></td>
                        <td><span class="badge <?= $bc ?>"><?= $r['grade'] ?></span></td>
                        <td class="name-cell"><?= htmlspecialchars(ucwords($r['reviewed_by'])) ?></td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
        <?php endif; ?>

        <div class="sec-title">Current Patients (<?= count($patients) ?>)</div>
        <?php if (empty($patients)): ?>
            <p style="color:var(--muted);font-size:13px;">No patients assigned.</p>
        <?php else: ?>
        <div class="data-table-wrap">
            <table class="data-table">
                <thead>
                    <tr><th>Patient No</th><th>Name</th><th>Ward</th><th>Unit</th><th>Date Admitted</th></tr>
                </thead>
                <tbody>
                    <?php foreach ($patients as $p): ?>
                    <tr>
                        <td class="mono"><?= $p['patient_no'] ?></td>
                        <td class="name-cell"><?= htmlspecialchars(ucwords($p['patient_name'])) ?></td>
                        <td><?= htmlspecialchars(ucwords($p['ward_name'])) ?></td>
                        <td class="mono">Unit <?= $p['unit_no'] ?></td>
                        <td><?= fd($p['date_admitted']) ?></td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
        <?php endif; ?>

    <?php endif; ?>

</div>

<footer>IVOR Paine Memorial Hospital —I240528_I240846_I240553_I240548_DataBase Lab Project— FAST NUCES Islamabad</footer>
</body>
</html>
