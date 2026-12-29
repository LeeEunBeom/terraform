<?php

// ----------------------------------------
// Load EC2 Instance Information
// ----------------------------------------
$infoFile = "/etc/mini2/instance.json";

$info = [];

if (is_readable($infoFile)) {
    $info = json_decode(file_get_contents($infoFile), true) ?? [];
}

// ----------------------------------------
// EC2 Instance Variables
// ----------------------------------------
$hostname = gethostname();
$instanceId = $info["instanceId"] ?? "Unknown";
$privateIp = $info["privateIp"] ?? "Unknown";
$availabilityZone = $info["availabilityZone"] ?? "Unknown";
$region = $info["region"] ?? "Unknown";
$instanceType = $info["instanceType"] ?? "Unknown";

// ----------------------------------------
// PHP Information
// ----------------------------------------
$phpVersion = PHP_VERSION;

// ----------------------------------------
// Database Configuration
// ----------------------------------------
$dbConfigFile = "/etc/mini2/database.json";

$dbStatus = "Disconnected";
$dbStatusClass = "failed";

$pdo = null;

// ----------------------------------------
// Connect to Aurora MySQL
// ----------------------------------------
try {
    if (!is_readable($dbConfigFile)) {
        throw new RuntimeException("Database configuration unavailable");
    }

    $dbConfig = json_decode(
        file_get_contents($dbConfigFile),
        true,
        512,
        JSON_THROW_ON_ERROR
    );

    $dsn = sprintf(
        "mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4",
        $dbConfig["host"],
        $dbConfig["port"],
        $dbConfig["database"]
    );

    $pdo = new PDO(
        $dsn,
        $dbConfig["username"],
        $dbConfig["password"],
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
            PDO::ATTR_TIMEOUT => 5
        ]
    );

    $pdo->query("SELECT 1 FROM messages LIMIT 1");

    $dbStatus = "Connected";
    $dbStatusClass = "running";

} catch (Throwable $e) {
    $pdo = null;
    $dbStatus = "Disconnected";
    $dbStatusClass = "failed";

    error_log("Database connection failed");
}

unset($dbConfig);

// ----------------------------------------
// Insert Message into Database
// ----------------------------------------
if ($_SERVER["REQUEST_METHOD"] === "POST") {

    header("Content-Type: application/json; charset=UTF-8");

    if (($_SERVER["HTTP_X_MINI2_REQUEST"] ?? "") !== "1") {
        http_response_code(403);
        echo json_encode(["error" => "Invalid request"]);
        exit;
    }

    if ($pdo === null) {
        http_response_code(503);
        echo json_encode(["error" => "Database unavailable"]);
        exit;
    }

    $message = $_POST["message"] ?? "";

    if (!is_string($message)) {
        http_response_code(400);
        echo json_encode(["error" => "Invalid message"]);
        exit;
    }

    $message = trim($message);

    if (!preg_match('/\A.{1,255}\z/us', $message)) {
        http_response_code(400);
        echo json_encode(["error" => "Enter 1 to 255 characters"]);
        exit;
    }

    try {
        $sql = "INSERT INTO messages (message, hostname)
                VALUES (:message, :hostname)";

        $stmt = $pdo->prepare($sql);

        $stmt->execute([
            "message"  => $message,
            "hostname" => $hostname
        ]);

        echo json_encode(["success" => true]);

    } catch (Throwable $e) {
        http_response_code(500);
        echo json_encode(["error" => "Failed to save message"]);
        error_log("Message insert failed");
    }

    exit;
}

// ----------------------------------------
// Select Recent Messages
// ----------------------------------------
$messages = [];
$queryError = false;

if ($pdo !== null) {
    try {
        $sql = "SELECT id, message, hostname, created_at
                FROM messages
                ORDER BY id DESC
                LIMIT 20";

        $stmt = $pdo->query($sql);

        $messages = $stmt->fetchAll();

    } catch (Throwable $e) {
        $queryError = true;
        error_log("Message select failed");
    }
}

// ----------------------------------------
// HTML Escape Function
// ----------------------------------------
function escape($value) {
    return htmlspecialchars((string)$value, ENT_QUOTES, "UTF-8");
}
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>AWS Terraform Mini Project 2</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            background: #f1f5f9;
            color: #1e293b;
            font-family: Arial, sans-serif;
        }

        header {
            background: #16263d;
            color: white;
            padding: 32px 20px;
            text-align: center;
            border-bottom: 5px solid #ff9900;
        }

        header h1 {
            margin: 0;
            font-size: 28px;
        }

        header p {
            margin: 10px 0 0;
            color: #cbd5e1;
        }

        .container {
            max-width: 850px;
            margin: 30px auto;
            padding: 0 18px;
        }

        .card {
            background: white;
            padding: 25px;
            margin-bottom: 22px;
            border-radius: 12px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.07);
        }

        h2 {
            margin-top: 0;
            font-size: 20px;
            border-left: 5px solid #ff9900;
            padding-left: 12px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td, th {
            padding: 14px 10px;
            text-align: left;
            border-bottom: 1px solid #e2e8f0;
            overflow-wrap: anywhere;
        }

        th {
            width: 40%;
            color: #475569;
        }

        .running {
            color: #15803d;
            font-weight: bold;
        }

        .pending {
            color: #b45309;
            font-weight: bold;
        }

        .failed {
            color: #dc2626;
            font-weight: bold;
        }

        .zone {
            color: #2563eb;
            font-weight: bold;
        }

        .button {
            display: inline-block;
            padding: 12px 20px;
            background: #16263d;
            color: white;
            text-decoration: none;
            border-radius: 6px;
            border: none;
            cursor: pointer;
        }

        .button:hover {
            background: #334155;
        }

        footer {
            text-align: center;
            padding: 20px;
            color: #64748b;
            font-size: 13px;
        }

            .message-form {
            display: flex;
            gap: 12px;
            margin-bottom: 20px;
        }

        .message-form input {
            flex: 1;
            min-width: 0;
            padding: 12px;
            border: 1px solid #cbd5e1;
            border-radius: 6px;
            font-size: 15px;
        }

        .message-form input:focus {
            outline: 2px solid #2563eb;
        }

        .message-form button {
            background: #ff9900;
            color: #16263d;
            border: none;
            border-radius: 6px;
            padding: 12px 24px;
            font-size: 15px;
            font-weight: bold;
            cursor: pointer;
        }

        .message-form button:hover {
            background: #e88b00;
        }

        .message-form button:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }

        .record-table {
            font-size: 14px;
        }

        .record-table th {
            width: auto;
            background: #16263d;
            color: white;
        }

        .record-table tr:nth-child(even) {
            background: #f8fafc;
        }

        .record-table tr:hover {
            background: #e2e8f0;
        }

        .table-container {
            overflow-x: auto;
        }

        .notice {
            padding: 12px;
            background: #f1f5f9;
            border-radius: 6px;
            text-align: center;
            color: #475569;
        }

        .server-name {
            color: #2563eb;
            font-weight: bold;
        }
    </style>
</head>

<body>

<header>
    <h1>AWS Terraform Mini Project 2</h1>
    <p>3-Tier Web Architecture</p>
</header>

<div class="container">

    <!-- EC2 Instance Information -->
    <div class="card">
        <h2>EC2 Instance Information</h2>

        <table>
            <tr>
                <th>Hostname</th>
                <td><?= escape($hostname) ?></td>
            </tr>

            <tr>
                <th>Instance ID</th>
                <td><?= escape($instanceId) ?></td>
            </tr>

            <tr>
                <th>Private IP</th>
                <td><?= escape($privateIp) ?></td>
            </tr>

            <tr>
                <th>Instance Type</th>
                <td><?= escape($instanceType) ?></td>
            </tr>

            <tr>
                <th>Availability Zone</th>
                <td class="zone">
                    <?= escape($availabilityZone) ?>
                </td>
            </tr>

            <tr>
                <th>Region</th>
                <td><?= escape($region) ?></td>
            </tr>
        </table>
    </div>

    <!-- Service Status -->
    <div class="card">
        <h2>Service Status</h2>

        <table>
            <tr>
                <th>Web Server</th>
                <td class="running">
                    Apache - Running
                </td>
            </tr>

            <tr>
                <th>PHP</th>
                <td class="running">
                    PHP <?= escape($phpVersion) ?> - Running
                </td>
            </tr>

            <tr>
                <th>Aurora MySQL</th>
                <td class="<?= escape($dbStatusClass) ?>">
                    <?= escape($dbStatus) ?>
                </td>
            </tr>
        </table>
    </div>

    <!-- Load Balancing Test -->
    <div class="card">
        <h2>Load Balancing Test</h2>

        <p>
            Refresh the page to check the EC2 instance.
        </p>

        <a class="button" href="/">
            Refresh Page
        </a>
    </div>

    <!-- Database Test -->

        <!-- Message Input -->
    <div class="card">

        <h2>Database Test</h2>

        <form id="messageForm"
              class="message-form"
              method="post">

            <input
                type="text"
                name="message"
                placeholder="Enter a message"
                aria-label="Message"
                maxlength="255"
                required
            >

            <button type="submit"
                <?= $pdo === null ? "disabled" : "" ?>>
                Save
            </button>

        </form>

        <p id="saveStatus" role="status"></p>

        <p>
            Current Server:
            <span class="server-name">
                <?= escape($hostname) ?>
            </span>
        </p>

    </div>

    <!-- Database Records -->
    <div class="card">

        <h2>Recent Database Records</h2>

        <?php if ($pdo === null): ?>

            <p class="failed">
                Database connection unavailable.
            </p>

        <?php elseif ($queryError): ?>

            <p class="failed">
                Failed to load database records.
            </p>

        <?php elseif (empty($messages)): ?>

            <p class="notice">
                No messages available.
            </p>

        <?php else: ?>

            <div class="table-container">

                <table class="record-table">

                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Message</th>
                            <th>Web Server</th>
                            <th>Created At</th>
                        </tr>
                    </thead>

                    <tbody>

                        <?php foreach ($messages as $row): ?>

                            <tr>
                                <td>
                                    <?= escape($row["id"]) ?>
                                </td>

                                <td>
                                    <?= escape($row["message"]) ?>
                                </td>

                                <td class="server-name">
                                    <?= escape($row["hostname"]) ?>
                                </td>

                                <td>
                                    <?= escape($row["created_at"]) ?>
                                </td>
                            </tr>

                        <?php endforeach; ?>

                    </tbody>

                </table>

            </div>

        <?php endif; ?>

    </div>

</div>

<footer>
    AWS | Terraform | ALB | ASG | Aurora MySQL
</footer>

<script>
document.getElementById("messageForm")
    .addEventListener("submit", async function (event) {

        event.preventDefault();

        const button = this.querySelector("button");
        const status = document.getElementById("saveStatus");

        button.disabled = true;
        status.textContent = "Saving message...";

        try {
            const response = await fetch(window.location.pathname, {
                method: "POST",
                headers: {
                    "X-Mini2-Request": "1"
                },
                body: new FormData(this)
            });

            const result = await response.json();

            if (!response.ok || !result.success) {
                throw new Error(result.error || "Save failed");
            }

            window.location.reload();

        } catch (error) {
            status.className = "failed";
            status.textContent = error.message;
            button.disabled = false;
        }
    });
</script>

</body>
</html>