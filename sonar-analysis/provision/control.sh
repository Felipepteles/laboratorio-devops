
#!/usr/bin/env bash
set -e

echo "=== Configurando Control Node ==="

echo "Instalando Ansible e Git..."
dnf install -y ansible-core git

echo "Preparando chave SSH..."
install -d -m 700 -o vagrant -g vagrant /home/vagrant/.ssh

install -m 600 -o vagrant -g vagrant \
  /tmp/ansible_ed25519 \
  /home/vagrant/.ssh/ansible_ed25519

rm -f /tmp/ansible_ed25519

echo "Control Node configurado!"
