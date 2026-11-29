# Laboratório DevOps

Projeto acadêmico da disciplina Fundamentos de DevOps — Centro Universitário Senac, 2026.

## Objetivo

Demonstrar provisionamento de infraestrutura, versionamento, automação remota, análise estática e execução de pipelines utilizando Vagrant, VirtualBox, Git, GitHub, Ansible, SonarQube e Jenkins. O laboratório não utiliza Docker.

## Arquitetura

| Máquina | IP | RAM | CPUs | Função |
|---|---|---|---|---|
| control-node | 192.168.56.10 | 5120 MB | 2 | Ansible, SonarQube, SonarScanner e Jenkins |
| app01 | 192.168.56.11 | 1024 MB | 2 | Host gerenciado pelo Ansible |

Ambas utilizam Rocky Linux 9 (`generic/rocky9`).

## Estrutura

```text
.
├── .gitignore
├── vagrantfile
├── provision/
│   ├── app.sh
│   ├── control.sh
│   ├── sonarqube.sh
│   ├── sonarscanner.sh
│   └── jenkins.sh
└── projeto/
    ├── ansible/
    │   ├── inventory.ini
    │   └── site.yml
    └── src/
        └── README.md
```

## Pré-requisitos

- Git, Vagrant e VirtualBox.
- Virtualização habilitada e memória suficiente para as duas VMs e o sistema host.
- Conexão com a internet para baixar a box e os pacotes.

## Inicialização

No PowerShell:

```powershell
git clone https://github.com/Felipepteles/laboratorio-devops.git
cd laboratorio-devops
```

Em uma instalação nova, gere um par de chaves exclusivo para o laboratório. Não reutilize chaves antigas nem publique a chave privada.

```powershell
ssh-keygen -t ed25519 -f provision/ansible_ed25519
vagrant up
vagrant status
```

Se houver uma chave pública antiga no clone, a geração deverá substituí-la pelo novo par correspondente. Não sobrescreva chaves de um ambiente ativo sem planejar a troca. O script original do SonarQube pode exigir a liberação manual da porta 9000:

```powershell
vagrant ssh control-node
```

```bash
sudo firewall-cmd --permanent --add-port=9000/tcp
sudo firewall-cmd --reload
```

## Serviços

| Serviço | Acesso pelo Windows |
|---|---|
| SonarQube | http://localhost:19000 |
| Jenkins | http://localhost:18080 |

Na control-node, os serviços utilizam as portas 9000 e 8080, respectivamente.

```bash
sudo systemctl status sonarqube --no-pager
sudo systemctl status jenkins --no-pager
sonar-scanner --version
```

## Ansible

Copie `projeto/ansible` para `/home/vagrant/ansible` na control-node antes de executar os comandos abaixo. O inventário utiliza a chave SSH provisionada para o usuário vagrant.

```bash
cd /home/vagrant/ansible
ansible all -i inventory.ini -m ping
ansible-playbook -i inventory.ini site.yml
```

O playbook cria `/opt/laboratorio-devops/README.txt` na app01. Para conferir, acesse a app01 com `vagrant ssh app01` pelo host e execute `cat /opt/laboratorio-devops/README.txt`.

## SonarQube

Crie o projeto `Projeto-DevOps` na interface e gere um token de análise. Transfira uma cópia dos arquivos versionados para `/home/vagrant/sonar-analysis`, sem incluir chaves privadas ou arquivos temporários. Na control-node:

```bash
cd /home/vagrant/sonar-analysis
read -rs -p 'Token SonarQube: ' SONAR_TOKEN; echo
export SONAR_TOKEN
sonar-scanner -Dsonar.projectKey=Projeto-DevOps -Dsonar.sources=. -Dsonar.host.url=http://localhost:9000
unset SONAR_TOKEN
```

A análise realizada no laboratório retornou `EXECUTION SUCCESS`.

## Jenkins

O Jenkins LTS 2.580.3 foi instalado por provisionamento. Para a configuração inicial, obtenha a senha na control-node com `sudo cat /var/lib/jenkins/secrets/initialAdminPassword`, instale os plugins sugeridos e crie um usuário administrador. Crie um job do tipo Pipeline chamado `Projeto-DevOps`, selecione Pipeline script e utilize:

```groovy
pipeline {
    agent any
    stages {
        stage('Build') { steps { echo 'Iniciando a etapa de Build' } }
        stage('Test') { steps { echo 'Executando os testes' } }
        stage('Deploy') { steps { echo 'Executando a implantacao' } }
    }
    post {
        success { echo 'Pipeline executado com sucesso!' }
        failure { echo 'Falha na execucao do Pipeline!' }
    }
}
```

Execute com Build Now e consulte Console Output. O pipeline é demonstrativo: não compila, testa ou implanta uma aplicação real.

## Integração conceitual

```mermaid
flowchart LR
    G[GitHub] --> J[Jenkins]
    J --> S[SonarQube]
    S -->|Quality Gate| J
    J --> A[Ansible]
    A --> H[app01]
```

As ferramentas foram utilizadas individualmente. O fluxo acima representa uma arquitetura proposta, não uma integração CI/CD completa já implementada.

## Segurança e manutenção

O `.gitignore` exclui chaves privadas, `.vagrant/` e arquivos temporários. Chaves anteriormente versionadas devem ser substituídas, pois podem permanecer no histórico. Os scripts de instalação do SonarQube e SonarScanner não foram validados para reexecução; evite reprovisionar todos os serviços indiscriminadamente.

Para desligar as VMs sem apagar os dados:

```powershell
vagrant halt
```
