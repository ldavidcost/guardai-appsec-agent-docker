# Relatório de Revisão de Integridade e Tampering (GuardAI)
## Avaliação de Serviço de Monitoramento de Hardware Local

---

## 1. Levantamento de Contexto
- **Escopo e Autorização:** Ambiente de laboratório / infraestrutura controlada avaliada sob escopo autorizado.
- **Superfície de Exposição:** API HTTP escutando na rede local (LAN), acessível por qualquer dispositivo na mesma rede sem restrição de firewall ou segmentação.
- **Privilégio de Execução:** O daemon do serviço executa integralmente com privilégios de superusuário (`root`).
- **Mecanismo de Comunicação:** Requisições HTTP recebem parâmetros que são repassados e executados diretamente no shell do sistema operacional.

---

## 2. Análise Técnica de Vetores de Adulteração e Riscos

O cenário descrito apresenta falhas arquiteturais e de implementação gravíssimas, criando um vetor direto para Remote Code Execution (RCE) com privilégios máximos (`root`).

1. **Remote Code Execution via Command Injection (Tampering de Comandos):**
   - Repassar parâmetros HTTP diretamente para o shell sem sanitização ou uso de APIs seguras permite que um atacante na rede local injete comandos arbitrários (ex.: `; rm -rf /` ou binários maliciosos).
2. **Ausência de Autenticação na API Local:**
   - A exposição de uma interface de controle administrativo na rede local sem autenticação mútua, tokens ou chaves de API permite que qualquer host na LAN envie comandos sem verificação de identidade.
3. **Privilégio Excessivo (`root` permanente):**
   - Um serviço de monitoramento rotineiro executando como `root` viola o Princípio do Menor Privilégio. Caso a API seja comprometida, o atacante obtém controle total do sistema hospedeiro instantaneamente.

---

## 3. Matriz de Risco (STRIDE & MITRE ATT&CK)

| Categoria STRIDE | Vetor / Falha Identificada | Impacto | Probabilidade | Severidade | MITRE ATT&CK |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Tampering (T)** | Modificação de parâmetros de execução repassados ao shell | Crítico | Alta | **Crítica** | **T1059** (Command and Scripting Interpreter)<br>**T1565** (Data Manipulation) |
| **Elevation of Privilege (E)** | Execução do daemon como `root` permitindo RCE privilegiado | Crítico | Alta | **Crítica** | **T1068** (Exploitation for Privilege Escalation)<br>**T1543** (Create or Modify System Process) |
| **Information Disclosure (I)** | Exposição de telemetria de hardware e endpoints de controle sem autenticação | Alto | Alta | **Alta** | **T1046** (Network Service Discovery) |

---

## 4. Plano de Hardening e Remediação Segura

Para mitigar os riscos mapeados, implemente as seguintes diretrizes de segurança defensiva:

### 1. Princípio do Menor Privilégio e Hardening de Systemd
- Crie um usuário de sistema dedicado (ex.: `hwmon`) sem privilégios de login shell (`/bin/false`).
- Configure restrições no arquivo de serviço do `systemd` para limitar o acesso ao sistema de arquivos e rede (ex.: `ProtectSystem=full`, `NoNewPrivileges=true`).

### 2. Eliminação de Execução Direta no Shell
- Nunca utilize `os.system`, `subprocess.run(..., shell=True)` ou eval de parâmetros.
- Utilize chamadas nativas do Python ou bibliotecas de sistema (ex.: `psutil`) para leitura de métricas de hardware, ou execute binários específicos com argumentos em lista (`shell=False`) e validação estrita de tipos.

### 3. Autenticação e Controle de Acesso na API
- Exija autenticação forte em todos os endpoints (ex.: Bearer Tokens JWT, HMAC ou mTLS).
- Se a API for estritamente local, altere o *binding* de escuta de `0.0.0.0` para `127.0.0.1` (localhost) ou utilize sockets Unix com permissões restritas. Se precisar ser acessada na LAN, utilize túneis seguros (WireGuard, SSH port forwarding).

### 4. Validação de Entrada (Whitelist)
- Implemente validação estrita baseada em lista branca (*whitelist*) para qualquer parâmetro recebido, rejeitando imediatamente caracteres especiais ou comandos não esperados.
