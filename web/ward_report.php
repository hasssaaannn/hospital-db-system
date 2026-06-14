<?php
require_once 'db.php';
$ward = null; $beds = []; $nurses = []; $careUnits = []; $error = '';

$wardNames = [];
$stmtW = sqlsrv_query($conn, "SELECT ward_name FROM WARD ORDER BY ward_name");
while ($r = sqlsrv_fetch_array($stmtW, SQLSRV_FETCH_ASSOC)) $wardNames[] = $r['ward_name'];

if ($_SERVER['REQUEST_METHOD'] === 'POST' && !empty($_POST['ward_name'])) {
    $wardName = $_POST['ward_name'];
    $stmtWi = sqlsrv_query($conn,
        "SELECT w.ward_name, sp.speciality_name FROM WARD w
         JOIN SPECIALITY sp ON sp.speciality_id=w.speciality_id WHERE w.ward_name=?", [$wardName]);
    if ($stmtWi && sqlsrv_has_rows($stmtWi)) {
        $ward = sqlsrv_fetch_array($stmtWi, SQLSRV_FETCH_ASSOC);
    } else { $error = "Ward not found."; }
    if ($ward) {
        $stmtB = sqlsrv_query($conn,
            "SELECT b.bed_no, b.is_occupied, p.patient_no, p.patient_name, p.date_admitted,
                    p.unit_no AS care_unit, s.name AS doctor_name, s_con.name AS consultant_name
             FROM BED b
             LEFT JOIN PATIENT p     ON p.bed_no=b.bed_no
             LEFT JOIN DOCTOR d      ON d.staff_no=p.doctor_staffno
             LEFT JOIN STAFF s       ON s.staff_no=d.staff_no
             LEFT JOIN CONSULTANT con ON con.staff_no=d.consultant_no
             LEFT JOIN STAFF s_con   ON s_con.staff_no=con.staff_no
             WHERE b.ward_name=? ORDER BY b.bed_no", [$wardName]);
        while ($row = sqlsrv_fetch_array($stmtB, SQLSRV_FETCH_ASSOC)) $beds[] = $row;

        $stmtN = sqlsrv_query($conn,
            "SELECT s.name, n.role, n.unit_no FROM NURSE n JOIN STAFF s ON s.staff_no=n.staff_no
             WHERE n.ward_name=? ORDER BY n.role, s.name", [$wardName]);
        while ($row = sqlsrv_fetch_array($stmtN, SQLSRV_FETCH_ASSOC)) $nurses[] = $row;

        $stmtCU = sqlsrv_query($conn,
            "SELECT cu.unit_no, s.name AS charge_nurse FROM CARE_UNIT cu
             JOIN NURSE n ON n.staff_no=cu.charge_nurse_no JOIN STAFF s ON s.staff_no=n.staff_no
             WHERE cu.ward_name=? ORDER BY cu.unit_no", [$wardName]);
        while ($row = sqlsrv_fetch_array($stmtCU, SQLSRV_FETCH_ASSOC)) $careUnits[] = $row;
    }
}
function fd($d) {
    if (!$d) return '—';
    if ($d instanceof DateTime) return $d->format('d M Y');
    return date('d M Y', strtotime($d));
}
$roleColors = [
    'day_sister'           => 'badge-yellow',
    'night_sister'         => 'badge-blue',
    'staff_nurse'          => 'badge-green',
    'non_registered_nurse' => 'badge-grey',
];
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Ward Report — IVOR</title>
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
    <a href="ward_report.php" class="active">Ward Report</a>
    <a href="doctor_performance.php">Consultant Team Record</a>
</nav>

<div class="page-wrap">

    <div class="page-title">
        <div class="label">Form 02</div>
        <h1>Ward Report</h1>
        <p>Select a ward to view its beds, nurses, and care units.</p>
    </div>

    <div class="search-box">
        <span class="field-label">Ward Name</span>
        <form method="POST">
            <div class="search-row">
                <select name="ward_name" required>
                    <option value="">— Select a Ward —</option>
                    <?php foreach ($wardNames as $wn): ?>
                        <option value="<?= htmlspecialchars($wn) ?>"
                            <?= (isset($_POST['ward_name']) && $_POST['ward_name']===$wn) ? 'selected' : '' ?>>
                            <?= htmlspecialchars(ucwords($wn)) ?>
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

    <?php if ($ward):
        $total = count($beds);
        $occ   = count(array_filter($beds, fn($b) => $b['is_occupied']));
        $free  = $total - $occ;
    ?>

        <div class="ward-banner">
            <h2><?= htmlspecialchars(strtoupper($ward['ward_name'])) ?> WARD</h2>
            <span class="badge badge-yellow"><?= htmlspecialchars($ward['speciality_name']) ?></span>
        </div>

        <div class="stats">
            <div class="stat"><div class="num"><?= $total ?></div><div class="lbl">Total Beds</div></div>
            <div class="stat"><div class="num" style="color:var(--red)"><?= $occ ?></div><div class="lbl">Occupied</div></div>
            <div class="stat"><div class="num" style="color:#4ade80"><?= $free ?></div><div class="lbl">Available</div></div>
            <div class="stat"><div class="num" style="color:var(--blue)"><?= count($nurses) ?></div><div class="lbl">Nurses</div></div>
        </div>

        <?php if (!empty($careUnits)): ?>
        <div class="sec-title">Care Units</div>
        <div class="data-table-wrap">
            <table class="data-table">
                <thead><tr><th>Unit No</th><th>Staff Nurse in Charge</th></tr></thead>
                <tbody>
                    <?php foreach ($careUnits as $cu): ?>
                    <tr>
                        <td class="mono">Unit <?= $cu['unit_no'] ?></td>
                        <td class="name-cell"><?= htmlspecialchars(ucwords($cu['charge_nurse'])) ?></td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
        <?php endif; ?>

        <?php if (!empty($nurses)): ?>
        <div class="sec-title">Nursing Staff</div>
        <div class="nurse-grid">
            <?php foreach ($nurses as $n):
                $bc = $roleColors[$n['role']] ?? 'badge-grey';
            ?>
            <div class="nurse-card">
                <div class="n-name"><?= htmlspecialchars(ucwords($n['name'])) ?></div>
                <div style="margin-top:6px;">
                    <span class="badge <?= $bc ?>"><?= ucwords(str_replace('_',' ',$n['role'])) ?></span>
                </div>
                <?php if ($n['unit_no']): ?>
                    <div class="n-unit">Unit <?= $n['unit_no'] ?></div>
                <?php endif; ?>
            </div>
            <?php endforeach; ?>
        </div>
        <?php endif; ?>

        <div class="sec-title" style="margin-top:24px;">Beds &amp; Patients</div>
        <div class="data-table-wrap">
            <table class="data-table">
                <thead>
                    <tr><th>Bed</th><th>Status</th><th>Patient No</th><th>Patient Name</th><th>Care Unit</th><th>Consultant</th><th>Date Admitted</th></tr>
                </thead>
                <tbody>
                    <?php foreach ($beds as $b): ?>
                    <tr>
                        <td class="mono"><?= $b['bed_no'] ?></td>
                        <td>
                            <?= $b['is_occupied']
                                ? '<span class="badge badge-red">Occupied</span>'
                                : '<span class="badge badge-green">Free</span>' ?>
                        </td>
                        <td class="mono"><?= $b['patient_no'] ?? '—' ?></td>
                        <td class="name-cell"><?= $b['patient_name'] ? htmlspecialchars(ucwords($b['patient_name'])) : '—' ?></td>
                        <td class="mono"><?= $b['care_unit'] ? 'Unit '.$b['care_unit'] : '—' ?></td>
                        <td><?= $b['consultant_name'] ? htmlspecialchars(ucwords($b['consultant_name'])) : '—' ?></td>
                        <td><?= fd($b['date_admitted']) ?></td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>

    <?php endif; ?>

</div>

<footer>IVOR Paine Memorial Hospital —I240528_I240846_I240553_I240548_DataBase Lab Project— FAST NUCES Islamabad</footer>
</body>
</html>
