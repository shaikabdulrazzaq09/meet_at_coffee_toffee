#!/bin/bash
set -e

# Update system
yum update -y

# Install Java 11 (required for Tomcat)
amazon-linux-extras enable java-openjdk11
yum install -y java-11-openjdk java-11-openjdk-devel

# Install Tomcat 9
cd /tmp
wget https://archive.apache.org/dist/tomcat/tomcat-9/v9.0.80/bin/apache-tomcat-9.0.80.tar.gz
tar -xzf apache-tomcat-9.0.80.tar.gz
mv apache-tomcat-9.0.80 /opt/tomcat9

# Create tomcat user
useradd -r -m -U -d /opt/tomcat9 -s /bin/false tomcat
chown -R tomcat: /opt/tomcat9

# Create systemd service file for Tomcat
cat > /etc/systemd/system/tomcat.service <<'EOF'
[Unit]
Description=Apache Tomcat Web Application Container
After=network.target

[Service]
Type=forking

Environment=JAVA_HOME=/usr/lib/jvm/jre
Environment=CATALINA_PID=/opt/tomcat9/temp/tomcat.pid
Environment=CATALINA_HOME=/opt/tomcat9
Environment=CATALINA_BASE=/opt/tomcat9
Environment='CATALINA_OPTS=-Xms512M -Xmx1024M -server -XX:+UseParallelGC'
Environment='JAVA_OPTS=-Djava.awt.headless=true -Djava.security.egd=file:/dev/./urandom'

ExecStart=/opt/tomcat9/bin/startup.sh
ExecStop=/opt/tomcat9/bin/shutdown.sh

User=tomcat
Group=tomcat
UMask=0007
RestartSec=10
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# Create a sample web application
mkdir -p /opt/tomcat9/webapps/ROOT
cat > /opt/tomcat9/webapps/ROOT/index.jsp <<'EOF'
<%@ page import="java.net.*" %>
<!DOCTYPE html>
<html>
<head>
    <title>${project_name} - Web Tier By Abdul Razzaq Shaik</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 50px;
            background-color: #f0f0f0;
        }
        .container {
            background-color: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 0 10px rgba(0,0,0,0.1);
        }
        h1 { color: #2c3e50; }
        .info { 
            background-color: #ecf0f1;
            padding: 15px;
            border-radius: 5px;
            margin: 10px 0;
        }
        .success { color: #27ae60; font-weight: bold; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚀 ${project_name} - Web Tier By Abdul Razzaq Shaik </h1>
        <p class="success">✓ Apache Tomcat is running successfully!</p>

        <div class="info">
            <h2>Server Information:</h2>
            <p><strong>Server:</strong> <%= InetAddress.getLocalHost().getHostName() %></p>
            <p><strong>IP Address:</strong> <%= InetAddress.getLocalHost().getHostAddress() %></p>
            <p><strong>Time:</strong> <%= new java.util.Date() %></p>
            <p><strong>Tomcat Version:</strong> <%= application.getServerInfo() %></p>
        </div>

        <div class="info">
            <h2>Architecture:</h2>
            <p>This is the <strong>Web Tier</strong> (Presentation Layer) of the 3-tier architecture.</p>
            <p>🌐 Web Tier → 🔧 Application Tier → 🗄️ Database Tier</p>
        </div>
    </div>
</body>
</html>
EOF

chown -R tomcat: /opt/tomcat9/webapps

# Enable and start Tomcat
systemctl daemon-reload
systemctl enable tomcat
systemctl start tomcat

# Install CloudWatch agent (optional)
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
rpm -U ./amazon-cloudwatch-agent.rpm

# Configure firewall (if enabled)
if systemctl is-active --quiet firewalld; then
    firewall-cmd --zone=public --add-port=8080/tcp --permanent
    firewall-cmd --reload
fi

echo "Web tier setup completed successfully!"
