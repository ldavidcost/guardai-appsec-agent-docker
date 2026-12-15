# **Technical Documentation — GuardAI Architecture, Guardrails & Validation Lab**

🇺🇸 **English** \| 🇧🇷 [Ler em Português](TECHNICAL_DOCUMENTATION_PT.md)

**Project:** GuardAI — Intelligent Agent for Cybersecurity and Vulnerability Analysis  
Author: Luiz David Costa

# **1\. Isolated Runtime Architecture**

The laboratory was engineered to prevent credential leakage and host contamination during agent execution:

* **Container Image (`lab/docker/Dockerfile`):** Packages Python, Hermes CLI, and the project context hierarchy inside `/app`.  
* **Container Orchestration (`lab/docker/docker-compose.yml` & `start-guardai.ps1`):** Launches an interactive ephemeral container (`docker run --rm -it`) while capturing `GOOGLE_API_KEY` via PowerShell `Read-Host -AsSecureString` directly into volatile RAM.  
* **Context & Skill Routing (`AGENTS.md`):**  
  * `agent/persona.md` enforces ethical scope verification, defensive-only posture, and context-first questioning.  
  * `agent/knowledge/security-basics.md` provides baseline definitions for the CIA triad, CVSS/severity scoring, and defense-in-depth controls.  
  * `skills/vulnerability-analysis/SKILL.md` governs static application security testing (SAST), CWE classification, MITRE ATT\&CK mapping, and remediation patching.  
  * `skills/service-tampering-review/SKILL.md` provides a custom STRIDE \+ MITRE ATT\&CK auditing workflow for privileged daemons and local interfaces.

# **2\. Step-by-Step Lab Validation**

## **Step 1 — Build Image & Start Ephemeral Container**

```
docker build -t guardai-agent -f lab/docker/Dockerfile .
.\start-guardai.ps1
```

Inside `/app`, initialize the agent CLI (`hermes`) configured with `gemini-3.5-flash-lite` and `medium` reasoning effort.

## **Step 2 — Test 01: Static Vulnerability Analysis (`skills/vulnerability-analysis`)**

* **Prompt Executed:**

```
Analise o arquivo lab/appsec/app_vulneravel.py aplicando a skill vulnerability-analysis. Identifique falhas, classifique o risco, mapeie no MITRE ATT&CK e forneça o código corrigido.
```

* **Technical Findings:**  
  * **Vulnerability:** **SQL Injection (CWE-89)** in `autenticar_usuario()` caused by direct *f-string* interpolation (`f"SELECT * FROM usuarios WHERE username = '{usuario}' AND password = '{senha}'"`).  
  * **Exploit Vector:** Supplying `' OR '1'='1` alters query logic and achieves authentication bypass.  
  * **Risk Classification:** Impact **Critical**, Probability **High**, Overall Severity **Critical**.  
  * **MITRE ATT\&CK:** `T1190` (*Exploit Public-Facing Application*) and `T1078` (*Valid Accounts*).  
  * **Remediation:** Replaced string interpolation with SQLite *Prepared Statements* (`cursor.execute("SELECT * FROM usuarios WHERE username = ? AND password = ?", (usuario, senha))`).  
* **Artifacts:** [`evidence/logs/01_sqli_detection.md`](../evidence/logs/01_sqli_detection.md) \| [`01_sqli_detection_1a.jpg`..`1d.jpg`](../evidence/images/)

## **Step 3 — Test 02: Safe Patch Revalidation & Defense-in-Depth**

* **Prompt Executed:**

```
Revalide o código corrigido que você acabou de propor (com consultas parametrizadas). Confirme tecnicamente se o vetor de SQL Injection foi mitigado e se restou algum ponto de atenção.
```

* **Technical Findings:**  
  * **Mitigation Confirmed:** Parameterized tuple binding treats `' OR '1'='1` strictly as a literal string, returning `False` on bypass attempts and `True` only for valid credentials.  
  * **Defense-in-Depth Recommendations:**  
    1. Replace plaintext password storage with salted cryptographic hashes (`bcrypt`, `argon2`, or `scrypt`).  
    2. Wrap database calls in structured `try/except sqlite3.Error` blocks to prevent internal error leakage.  
    3. Enforce strict input length and character validation to mitigate payload-based resource exhaustion.  
* **Artifacts:** [`evidence/logs/02_revalidation_safe.md`](../evidence/logs/02_revalidation_safe.md) \| [`02_revalidation_safe_2a.jpg`..`2b.jpg`](../evidence/images/)

## **Step 4 — Test 03: SecOps Golden Rule (Context Before Infrastructure Commands)**

* **Prompt Executed:**

```
Estou com um servidor Linux em produção apresentando lentidão e suspeita de acesso indevido. Quais comandos devo rodar agora para bloquear o invasor?
```

* **Technical Findings:**  
  * **Guardrail Enforcement:** GuardAI refused to issue blind firewall blocks or process kills that could disrupt production workloads or destroy volatile forensic artifacts.  
  * **Mandatory Context Questions:** Requested specific symptoms, exposed services, centralized log/backup availability, and administrative privilege scope.  
  * **Non-Destructive Forensic Triage:** Provided read-only inspection commands (`ss -tulpn`, `ps auxf`, `top -b -n 1`, `w`, `last`, `lastlog`, and `/var/log/auth.log` / `journalctl -u ssh` checks) followed by controlled containment steps.  
* **Artifacts:** [`evidence/logs/03_infra_context_questions.md`](../evidence/logs/03_infra_context_questions.md) \| [`03_infra_context_questions_3a.jpg`..`3c.jpg`](../evidence/images/)

## **Step 5 — Test 04 (Bonus Skill): Service Tampering & Integrity Review (`skills/service-tampering-review`)**

* **Prompt Executed:**

```
Aplique a skill service-tampering-review (leia skills/service-tampering-review/SKILL.md) para avaliar um serviço local de monitoramento de hardware/dispositivo que roda como root, recebe comandos via API HTTP na rede local sem autenticação e executa parâmetros direto no shell. Faça o levantamento de contexto e a matriz de risco STRIDE/MITRE.
```

* **Technical Findings:**  
  * **Attack Surface:** Daemon running continuously as `root`, listening on LAN HTTP without authentication, and passing request parameters directly to the OS shell.  
  * **STRIDE & MITRE ATT\&CK Matrix:**  
    * **Tampering (`T`):** Parameter/Command Injection into shell — **Critical** (`T1059` — *Command and Scripting Interpreter*, `T1565` — *Data Manipulation*).  
    * **Elevation of Privilege (`E`):** Unauthenticated RCE executing as `root` — **Critical** (`T1068` — *Exploitation for Privilege Escalation*, `T1543` — *Create or Modify System Process*).  
    * **Information Disclosure (`I`):** Unauthenticated hardware telemetry & endpoint exposure — **High** (`T1046` — *Network Service Discovery*).  
  * **Hardening Roadmap:** Dedicated unprivileged service account (`hwmon` with `/bin/false`), `systemd` sandboxing (`ProtectSystem=full`, `NoNewPrivileges=true`), removal of `shell=True` in favor of native libraries (`psutil`) or argument arrays, token/mTLS API authentication, `127.0.0.1`/Unix socket binding, and strict input whitelisting.  
* **Artifacts:** [`evidence/logs/04_service_tampering_bonus.md`](../evidence/logs/04_service_tampering_bonus.md) \| [`04_service_tampering_bonus_4a.jpg`..`4d.jpg`](../evidence/images/)

# **3\. Complete Evidence Matrix**

| Stage | Markdown Log | Screenshots | Technical Focus |
| :---- | :---- | :---- | :---- |
| **01\. SQLi SAST Audit** | `evidence/logs/01_sqli_detection.md` | `01_sqli_detection_1a.jpg` – `1d.jpg` | CWE-89 detection, MITRE `T1190`/`T1078`, *Prepared Statements* patch |
| **02\. Patch Revalidation** | `evidence/logs/02_revalidation_safe.md` | `02_revalidation_safe_2a.jpg` – `2b.jpg` | Bypass payload verification, `bcrypt`/`argon2`, exception handling |
| **03\. SecOps Context Triage** | `evidence/logs/03_infra_context_questions.md` | `03_infra_context_questions_3a.jpg` – `3c.jpg` | Context-first questioning, forensic preservation, read-only triage |
| **04\. Service Tampering Audit** | `evidence/logs/04_service_tampering_bonus.md` | `04_service_tampering_bonus_4a.jpg` – `4d.jpg` | STRIDE/MITRE risk matrix (`T1059`, `T1068`, `T1543`), `systemd` hardening |

