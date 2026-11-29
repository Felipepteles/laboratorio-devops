#!/usr/bin/env bash
set -e
echo "=== Instalando SonarQube na Control Node ==="
dnf update -y
dnf install -y java-21-openjdk-devel wget unzip
if ! id sonarqube &>/dev/null; then
    useradd --system --create-home --shell /bin/bash sonarqube
fi
cd /opt
wget -O sonarqube.zip https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-26.11.0.134175.zip
unzip -q sonarqube.zip
mv sonarqube-26.11.0.134175 sonarqube
rm -f sonarqube.zip
chown -R sonarqube:sonarqube /opt/sonarqube
cat > /etc/sysctl.d/99-sonarqube.conf <<'EOF'
vm.max_map_count=524288
fs.file-max=131072
EOF
sysctl --system
cat > /etc/systemd/system/sonarqube.service <<'EOF'
[Unit]
Description=SonarQube Community Build
After=network.target

[Service]
Type=forking
User=sonarqube
Group=sonarqube
ExecStart=/opt/sonarqube/bin/linux-x86-64/sonar.sh start
ExecStop=/opt/sonarqube/bin/linux-x86-64/sonar.sh stop
LimitNOFILE=131072
LimitNPROC=8192
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable sonarqube
systemctl start sonarqube

echo "=== Instalacao do SonarQube concluida ==="
