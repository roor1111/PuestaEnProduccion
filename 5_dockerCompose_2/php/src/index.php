<?php
// Lee la configuración de PostgreSQL desde Docker o usa valores locales como respaldo.
$host = getenv('DB_HOST') ?: 'postgres_db';
$port = getenv('DB_PORT') ?: '5432';
$db   = getenv('DB_NAME') ?: 'roberto';
$user = getenv('DB_USER') ?: 'root';
$pass = getenv('DB_PASS') ?: 'clave1';

try {
    // Construye la cadena de conexión para el controlador PostgreSQL de PDO.
    $dsn = "pgsql:host=$host;port=$port;dbname=$db;";
    $pdo = new PDO($dsn, $user, $pass, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);

    echo "<h2>Conexión exitosa a PostgreSQL (Base de datos: $db)</h2>";
    // Consulta y muestra los productos creados durante la inicialización.
    $stmt = $pdo->query("SELECT id, nombre, precio FROM productos");
    echo "<ul>";
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        echo "<li>{$row['id']} - {$row['nombre']}: {$row['precio']} €</li>";
    }
    echo "</ul>";
} catch (PDOException $e) {
    // Expone el error de conexión para facilitar la resolución de problemas.
    echo "<h2>Error de conexión:</h2><p>" . $e->getMessage() . "</p>";
}
?>