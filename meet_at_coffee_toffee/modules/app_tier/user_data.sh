#!/bin/bash
set -e

# Update system
yum update -y

# Install Java 17 (LTS)
amazon-linux-extras enable java-openjdk11
yum install -y java-11-openjdk java-11-openjdk-devel

# Install PostgreSQL client
amazon-linux-extras enable postgresql14
yum install -y postgresql

# Install development tools
yum groupinstall -y "Development Tools"
yum install -y git wget curl

# Create application directory
mkdir -p /opt/app
cd /opt/app

# Create sample Java Spring Boot application
cat > /opt/app/Application.java <<'JAVAEOF'
import java.io.*;
import java.net.*;
import java.sql.*;
import com.sun.net.httpserver.*;

public class Application {
    private static final int PORT = 8080;
    private static final String DB_URL = "jdbc:postgresql://${db_endpoint}/${db_name}";
    private static final String DB_USER = "${db_username}";
    private static final String DB_PASS = "${db_password}";

    public static void main(String[] args) throws Exception {
        HttpServer server = HttpServer.create(new InetSocketAddress(PORT), 0);

        server.createContext("/", new HttpHandler() {
            public void handle(HttpExchange exchange) throws IOException {
                String response = generateHTML();
                exchange.sendResponseHeaders(200, response.length());
                OutputStream os = exchange.getResponseBody();
                os.write(response.getBytes());
                os.close();
            }
        });

        server.createContext("/health", new HttpHandler() {
            public void handle(HttpExchange exchange) throws IOException {
                String response = "{"status":"healthy","service":"app-tier"}";
                exchange.getResponseHeaders().add("Content-Type", "application/json");
                exchange.sendResponseHeaders(200, response.length());
                OutputStream os = exchange.getResponseBody();
                os.write(response.getBytes());
                os.close();
            }
        });

        server.setExecutor(null);
        server.start();
        System.out.println("Application server started on port " + PORT);
    }

    private static String generateHTML() {
        StringBuilder html = new StringBuilder();
        html.append("<!DOCTYPE html><html><head><title>${project_name} - Application Tier</title>");
        html.append("<style>body{font-family:Arial,sans-serif;margin:50px;background-color:#f0f0f0;}");
        html.append(".container{background-color:white;padding:30px;border-radius:10px;box-shadow:0 0 10px rgba(0,0,0,0.1);}");
        html.append("h1{color:#2c3e50;}.info{background-color:#ecf0f1;padding:15px;border-radius:5px;margin:10px 0;}");
        html.append(".success{color:#27ae60;font-weight:bold;}.error{color:#e74c3c;}</style></head><body>");
        html.append("<div class='container'><h1>🔧 ${project_name} - Application Tier</h1>");
        html.append("<p class='success'>✓ Java Application Server is running!</p>");

        html.append("<div class='info'><h2>Server Information:</h2>");
        try {
            html.append("<p><strong>Hostname:</strong> ").append(InetAddress.getLocalHost().getHostName()).append("</p>");
            html.append("<p><strong>IP Address:</strong> ").append(InetAddress.getLocalHost().getHostAddress()).append("</p>");
        } catch (Exception e) {
            html.append("<p class='error'>Error getting server info: ").append(e.getMessage()).append("</p>");
        }
        html.append("<p><strong>Java Version:</strong> ").append(System.getProperty("java.version")).append("</p>");
        html.append("</div>");

        html.append("<div class='info'><h2>Database Connection:</h2>");
        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {
            html.append("<p class='success'>✓ Database connection successful!</p>");
            html.append("<p><strong>Database:</strong> ${db_name}</p>");
            html.append("<p><strong>Endpoint:</strong> ${db_endpoint}</p>");
            DatabaseMetaData meta = conn.getMetaData();
            html.append("<p><strong>PostgreSQL Version:</strong> ").append(meta.getDatabaseProductVersion()).append("</p>");
        } catch (SQLException e) {
            html.append("<p class='error'>✗ Database connection failed: ").append(e.getMessage()).append("</p>");
        }
        html.append("</div>");

        html.append("<div class='info'><h2>Architecture:</h2>");
        html.append("<p>This is the <strong>Application Tier</strong> (Business Logic Layer) of the 3-tier architecture.</p>");
        html.append("<p>🌐 Web Tier → 🔧 <strong>Application Tier</strong> → 🗄️ Database Tier</p>");
        html.append("</div></div></body></html>");

        return html.toString();
    }
}
JAVAEOF

# Download PostgreSQL JDBC driver
wget https://jdbc.postgresql.org/download/postgresql-42.6.0.jar -O /opt/app/postgresql.jar

# Compile Java application
javac -cp ".:postgresql.jar" Application.java

# Create systemd service for application
cat > /etc/systemd/system/app-server.service <<'EOF'
[Unit]
Description=Java Application Server
After=network.target

[Service]
Type=simple
WorkingDirectory=/opt/app
ExecStart=/usr/bin/java -cp ".:postgresql.jar" Application
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal
SyslogIdentifier=app-server

[Install]
WantedBy=multi-user.target
EOF

# Enable and start the application service
systemctl daemon-reload
systemctl enable app-server
systemctl start app-server

# Install CloudWatch agent (optional)
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
rpm -U ./amazon-cloudwatch-agent.rpm

# Test database connectivity
echo "Testing database connection..."
PGPASSWORD="${db_password}" psql -h ${db_endpoint} -U ${db_username} -d ${db_name} -c "SELECT version();" || echo "Database connection test failed (this is normal if RDS is still initializing)"

echo "Application tier setup completed successfully!"
