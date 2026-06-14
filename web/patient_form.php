<?php
require_once 'db.php';
$patient = null; $complaints = []; $error = ''; $searched = false;

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['patient_no'])) {
    $patientNo = (int) $_POST['patient_no'];
    $searched = true;
    $stmtP = sqlsrv_query($conn, "
        SELECT p.patient_no, p.patient_name, p.dob, p.address, p.date_admitted,
               p.ward_name, p.bed_no, cu.unit_no AS care_unit,
               d.staff_no AS doctor_no,
               s_doc.name AS primary_doctor, d.position AS doctor_position,
               s_con.name AS consultant, sp.speciality_name
        FROM PATIENT p
        JOIN CARE_UNIT cu   ON cu.unit_no=p.unit_no
        JOIN DOCTOR d       ON d.staff_no=p.doctor_staffno
        JOIN STAFF s_doc    ON s_doc.staff_no=d.staff_no
        JOIN CONSULTANT con ON con.staff_no=d.consultant_no
        JOIN STAFF s_con    ON s_con.staff_no=con.staff_no
        JOIN SPECIALITY sp  ON sp.speciality_id=con.speciality_id
        WHERE p.patient_no=?", [$patientNo]);
    if ($stmtP && sqlsrv_has_rows($stmtP)) {
        $patient = sqlsrv_fetch_array($stmtP, SQLSRV_FETCH_ASSOC);
    } else { $error = "No patient found with Patient No: $patientNo"; }
    if ($patient) {
        $stmtC = sqlsrv_query($conn, "
            SELECT c.complaint_id, c.complaint_name, pc.onset_date,
                   t.treatment_id, t.treatment_name,
                   pt.treatment_date, pt.treatment_end_date,
                   d.staff_no AS treating_doctor_no, s.name AS treating_doctor
            FROM PATIENT_COMPLAINT pc
            JOIN COMPLAINT c               ON c.complaint_id=pc.complaint_id
            LEFT JOIN PATIENT_TREATMENT pt ON pt.patient_no=pc.patient_no AND pt.complaint_id=pc.complaint_id
            LEFT JOIN TREATMENT t          ON t.treatment_id=pt.treatment_id
            LEFT JOIN DOCTOR d             ON d.staff_no=pt.doctor_no
            LEFT JOIN STAFF s              ON s.staff_no=d.staff_no
            WHERE pc.patient_no=? ORDER BY pc.onset_date, pt.treatment_date", [$patientNo]);
        while ($row = sqlsrv_fetch_array($stmtC, SQLSRV_FETCH_ASSOC)) $complaints[] = $row;
    }
}
function fd($d) {
    if (!$d) return '—';
    if ($d instanceof DateTime) return $d->format('d M Y');
    return date('d M Y', strtotime($d));
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Patient Record — IVOR</title>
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
    <a href="patient_form.php" class="active">Patient Record</a>
    <a href="ward_report.php">Ward Report</a>
    <a href="doctor_performance.php">Consultant Team Record</a>
</nav>

<div class="page-wrap">

    <div class="page-title">
        <div class="label">Form 01</div>
        <h1>Patient Record</h1>
        <p>Enter a patient number to view their full medical details.</p>
    </div>

    <div class="search-box">
        <span class="field-label">Patient Number</span>
        <form method="POST">
            <div class="search-row">
                <input type="number" name="patient_no" placeholder="e.g. 1001"
                       value="<?= isset($_POST['patient_no']) ? (int)$_POST['patient_no'] : '' ?>" min="1" required>
                <button type="submit">Search</button>
            </div>
        </form>
    </div>

    <?php if ($error): ?>
        <div class="error-msg">⚠ <?= htmlspecialchars($error) ?></div>
    <?php endif; ?>

    <?php if ($patient): ?>

        <div class="sec-title">Patient Information</div>
        <div class="info-table-wrap">
            <table class="info-table">
                <tr><td>Patient No</td><td><?= $patient['patient_no'] ?></td></tr>
                <tr><td>Doctor No</td><td><?= $patient['doctor_no'] ?></td></tr>
                <tr><td>Name</td><td><?= htmlspecialchars(ucwords($patient['patient_name'])) ?></td></tr>
                <tr><td>Date of Birth</td><td><?= fd($patient['dob']) ?></td></tr>
                <tr><td>Address</td><td><?= htmlspecialchars(ucwords($patient['address'])) ?></td></tr>
                <tr><td>Date Admitted</td><td><?= fd($patient['date_admitted']) ?></td></tr>
                <tr><td>Ward</td><td><?= htmlspecialchars(ucwords($patient['ward_name'])) ?></td></tr>
                <tr><td>Bed No</td><td><?= $patient['bed_no'] ?></td></tr>
                <tr><td>Care Unit</td><td>Unit <?= $patient['care_unit'] ?></td></tr>
                <tr><td>Primary Doctor</td><td><?= htmlspecialchars(ucwords($patient['primary_doctor'])) ?></td></tr>
                <tr><td>Doctor Position</td><td><?= str_replace('_',' ',$patient['doctor_position']) ?></td></tr>
                <tr><td>Consultant</td><td><?= htmlspecialchars(ucwords($patient['consultant'])) ?></td></tr>
                <tr><td>Speciality</td><td><?= htmlspecialchars($patient['speciality_name']) ?></td></tr>
            </table>
        </div>

        <div class="sec-title">Complaints &amp; Treatments</div>
        <?php if (empty($complaints)): ?>
            <p style="color:var(--muted);font-size:13px;">No complaints recorded.</p>
        <?php else: ?>
        <div class="data-table-wrap">
            <table class="data-table">
                <thead>
                    <tr>
                        <th>Complaint Code</th><th>Complaint</th><th>Onset Date</th>
                        <th>Treatment Code</th><th>Treatment</th>
                        <th>Doctor No</th><th>Doctor</th>
                        <th>Date Treatment Started</th><th>Date Treatment Ended</th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach ($complaints as $c): ?>
                    <tr>
                        <td class="mono"><?= $c['complaint_id'] ?></td>
                        <td class="name-cell"><?= htmlspecialchars($c['complaint_name']) ?></td>
                        <td><?= fd($c['onset_date']) ?></td>
                        <td class="mono"><?= $c['treatment_id'] ?? '—' ?></td>
                        <td><?= htmlspecialchars($c['treatment_name'] ?? '—') ?></td>
                        <td class="mono"><?= $c['treating_doctor_no'] ?? '—' ?></td>
                        <td><?= htmlspecialchars(ucwords($c['treating_doctor'] ?? '—')) ?></td>
                        <td><?= $c['treatment_date'] ? fd($c['treatment_date']) : '—' ?></td>
                        <td>
                            <?php if (!$c['treatment_date']): echo '—';
                            elseif (!$c['treatment_end_date']): ?>
                                <span class="badge badge-green">Ongoing</span>
                            <?php else: ?>
                                <?= fd($c['treatment_end_date']) ?>
                            <?php endif; ?>
                        </td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
        <?php endif; ?>

    <?php endif; ?>

</div>

<footer>IVOR Paine Memorial Hospital —I240528_I240846_I240553_I240548_DataBase Lab Project— FAST NUCES Islamabad </footer>
</body>
</html>
