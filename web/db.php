<?php
$server   = "USMANSLAPTOP\SQLEXPRESS";   
$database = "Ivorhospital";          
$uid      = "";                     
$pwd      = "";      

$connectionInfo = [
    "Database" => $database,
    "UID"      => $uid,
    "PWD"      => $pwd,
    "CharacterSet" => "UTF-8",
    "TrustServerCertificate" => true,  ];

$conn = sqlsrv_connect($server, $connectionInfo);

if (!$conn) {
    echo "<div style='color:red; font-family:monospace; padding:20px;'>";
    echo "<strong>Database connection failed:</strong><br>";
    foreach (sqlsrv_errors() as $err) {
        echo htmlspecialchars($err['message']) . "<br>";
    }
    echo "</div>";
    exit;
}
?>
