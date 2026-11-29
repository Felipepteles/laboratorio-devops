#!/usr/bin/env bash
set -e

echo "=== Instalando SonarScanner CLI ==="

cd /opt

wget -O sonarscanner.zip \
https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-8.0.1.6346-linux-x64.zip

unzip -q sonarscanner.zip

mv sonar-scanner-8.0.1.6346-linux-x64 /opt/sonar-scanner

rm -f sonarscanner.zip

ln -sf /opt/sonar-scanner/bin/sonar-scanner /usr/local/bin/sonar-scanner

echo "=== SonarScanner instalado ==="

sonar-scanner --version