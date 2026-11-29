
#!/usr/bin/env bash
set -e

echo "=== Configurando App01 ==="

echo "Garantindo que o SSH esteja ativo..."
systemctl enable --now sshd

echo "Configurando chave publica SSH..."
install -d -m 700 -o vagrant -g vagrant /home/vagrant/.ssh

touch /home/vagrant/.ssh/authorized_keys

if ! grep -qF "$(cat /tmp/ansible_ed25519.pub)" \
  /home/vagrant/.ssh/authorized_keys; then
  cat /tmp/ansible_ed25519.pub \
    >> /home/vagrant/.ssh/authorized_keys
fi

chown vagrant:vagrant /home/vagrant/.ssh/authorized_keys
chmod 600 /home/vagrant/.ssh/authorized_keys

rm -f /tmp/ansible_ed25519.pub

echo "App01 configurada para acesso remoto via SSH!"
