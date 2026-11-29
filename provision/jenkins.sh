#!/usr/bin/env bash
set -e
echo "=== Instalando Jenkins na Control Node ==="

dnf install -y java-21-openjdk-devel wget fontconfig

wget -O /etc/yum.repos.d/jenkins.repo \
https://pkg.jenkins.io/rpm-stable/jenkins.repo

rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2026.key

dnf install -y jenkins
systemctl daemon-reload
systemctl enable jenkins
systemctl start jenkins
firewall-cmd --permanent --add-port=8080/tcp
firewall-cmd --reload

echo "=== Instalacao do Jenkins concluida ==="
systemctl status jenkins --no-pager