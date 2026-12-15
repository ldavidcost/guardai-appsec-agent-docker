# **GuardAI — AppSec, SecOps & Service Integrity AI Agent in Isolated Docker**

🇺🇸 **English** \| 🇧🇷 [Ler em Português](README.pt-br.md)

**Program:** Bootcamp Santander Cibersegurança do Zero à Prática (DIO)  
Project Challenge: GuardAI: Intelligent Agent for Cybersecurity and Vulnerability Analysis  
**Base Architecture:** Evolved from [digitalinnovationone/dio-agent](https://github.com/digitalinnovationone/dio-agent) via Hermes CLI  
Author: Luiz David Costa

# **Legal Disclaimer & Ethical Scope**

This project was developed exclusively for educational purposes, defensive security engineering, and authorized laboratory validation. All static vulnerability audits, remediation validations, infrastructure incident triage scenarios, and service-tampering reviews were executed against controlled laboratory artifacts inside an ephemeral Linux Docker container (`--rm`), with volatile in-memory API key injection (`SecureString`) and no persistent credentials stored on disk.

# **1\. Overview & Documentation Structure**

**GuardAI** transforms a general-purpose CLI agent (**Hermes CLI** powered by `gemini-3.5-flash-lite`) into a specialized **Application Security (AppSec)**, **Defensive Operations (SecOps)**, and **Service Integrity** mentor without model fine-tuning — relying strictly on declarative context engineering (`AGENTS.md`), persona guardrails (`agent/persona.md`), a structured security knowledge base (agent/knowledge/security-basics.md), and modular domain skills (skills/\*/SKILL.md).

To serve executives, recruiters, and security engineers alike, the repository documentation is structured into two levels in both English and Portuguese:

* **Executive Report (Business Impact, Governance & Risk Mitigation):** [English](docs/EXECUTIVE_REPORT_EN.md) \| [Português](docs/EXECUTIVE_REPORT_PT.md)  
* **Technical Documentation (Architecture, Guardrails, Lab Steps & Logs):** [English](docs/TECHNICAL_DOCUMENTATION_EN.md) \| [Português](docs/TECHNICAL_DOCUMENTATION_PT.md)

# **2\. Architecture & Security Guardrails**

```
+-----------------------------------------------------------------------+

| Host Machine (No Credential Persistence on Disk)                      |
|---|
+-----------------------------------+-----------------------------------+
                                    | Runtime Env Injection
                                    v
+-----------------------------------------------------------------------+
| Ephemeral Docker Container (docker run --rm -it)                      |
|  ├─ Hermes Agent CLI (gemini-3.5-flash-lite)                          |
|  ├─ Orchestration & Routing: AGENTS.md                                |
|  ├─ Persona & Ethics: agent/persona.md                                |
|  ├─ Knowledge Base: agent/knowledge/security-basics.md                |
|  ├─ Modular Skills:                                                   |
|  │   ├─ skills/vulnerability-analysis/SKILL.md (SAST, CWE & MITRE)    |
|  │   └─ skills/service-tampering-review/SKILL.md (STRIDE & Hardening) |
|  └─ Controlled Lab Target: lab/appsec/app_vulneravel.py               |
+-----------------------------------------------------------------------+
```

## **Core Engineering Principles**

* **Ephemeral Container Isolation (`--rm`):** Every session runs in an isolated container destroyed upon exit, preventing leftover logs, temporary files, or leaked secrets.  
* **Volatile API Key Injection:** `start-guardai.ps1` prompts for the Gemini API key as a masked `SecureString` in memory and clears sensitive variables when the session ends.  
* **SecOps Golden Rule (Context Before Commands):** Before suggesting containment or remediation commands on production infrastructure, GuardAI enforces diagnostic questioning and non-destructive forensic triage.  
* **Standardized Risk Reporting & Portfolio Bonus Skill:** Every finding outputs *Impact*, *Probability*, *Severity*, *CWE/STRIDE classification*, *MITRE ATT\&CK mapping*, and *Validated Remediation*, complemented by a custom `service-tampering-review` skill for auditing privileged local daemons.

# **3\. Repository Structure**

t  
guardai-appsec-agent-docker/  
├── .gitignore                                       \# Blocks .env, \*.key, local logs, and temporary DBs  
├── AGENTS.md                                        \# Global guardrails and deterministic skill routing  
├── README.md                                        \# Project overview (English)  
├── README.pt-br.md                                  \# Project overview (Portuguese)  
├── start-guardai.ps1                                \# Secure launcher with volatile API key injection  
├── agent/  
│   ├── persona.md                                   \# Defensive AppSec/SecOps consultant persona  
│   └── knowledge/  
│       └── security-basics.md                       \# CIA triad, risk matrix, and defense-in-depth baseline  
├── docs/  
│   ├── EXECUTIVE\_REPORT\_EN.md                       \# Executive risk & governance report (English)  
│   ├── EXECUTIVE\_REPORT\_PT.md                       \# Executive risk & governance report (Portuguese)  
│   ├── TECHNICAL\_DOCUMENTATION\_EN.md                \# Detailed architecture & lab walkthrough (English)  
│   └── TECHNICAL\_DOCUMENTATION\_PT.md                \# Detailed architecture & lab walkthrough (Portuguese)  
├── evidence/  
│   ├── images/  
│   │   ├── 01\_sqli\_detection\_1a.jpg                 \# Test 01: Environment context & CWE-89 detection  
│   │   ├── 01\_sqli\_detection\_1b.jpg                 \# Test 01: Exploit vector & MITRE ATT\&CK mapping  
│   │   ├── 01\_sqli\_detection\_1c.jpg                 \# Test 01: Parameterized query remediation plan  
│   │   ├── 01\_sqli\_detection\_1d.jpg                 \# Test 01: Patched Python code & validation logic  
│   │   ├── 02\_revalidation\_safe\_2a.jpg              \# Test 02: SQLi bypass mitigation confirmation  
│   │   ├── 02\_revalidation\_safe\_2b.jpg              \# Test 02: Defense-in-depth notes (bcrypt/argon2)  
│   │   ├── 03\_infra\_context\_questions\_3a.jpg        \# Test 03: SecOps Golden Rule & context questions  
│   │   ├── 03\_infra\_context\_questions\_3b.jpg        \# Test 03: Non-destructive network & process triage  
│   │   ├── 03\_infra\_context\_questions\_3c.jpg        \# Test 03: SSH auth log audit & controlled containment  
│   │   ├── 04\_service\_tampering\_bonus\_4a.jpg        \# Test 04: Privileged root service context scoping  
│   │   ├── 04\_service\_tampering\_bonus\_4b.jpg        \# Test 04: RCE & unauthenticated LAN API vectors  
│   │   ├── 04\_service\_tampering\_bonus\_4c.jpg        \# Test 04: STRIDE & MITRE ATT\&CK risk matrix  
│   │   └── 04\_service\_tampering\_bonus\_4d.jpg        \# Test 04: Least-privilege & systemd hardening plan  
│   └── logs/  
│       ├── 01\_sqli\_detection.md                     \# Full structured report — Test 01  
│       ├── 02\_revalidation\_safe.md                  \# Full structured report — Test 02  
│       ├── 03\_infra\_context\_questions.md            \# Full structured report — Test 03  
│       └── 04\_service\_tampering\_bonus.md            \# Full structured report — Test 04 (Bonus Skill)  
├── lab/  
│   ├── appsec/  
│   │   └── app\_vulneravel.py                        \# Controlled SQLite auth target vulnerable to SQLi  
│   └── docker/  
│       ├── Dockerfile                               \# Isolated container image definition for Hermes CLI  
│       └── docker-compose.yml                       \# Container orchestration configuration  
└── skills/  
├── vulnerability-analysis/  
│   ├── README.md                                \# Human-facing skill guide & usage examples  
│   └── SKILL.md                                 \# Declarative SAST, CWE, MITRE & patching workflow  
└── service-tampering-review/  
└── SKILL.md                                 \# Bonus skill for service integrity & STRIDE auditing

````

## 4. Validation Roadmap & Evidence Mapping

| Scenario | Security Objective | Full Report | Visual Evidence |
| :--- | :--- | :--- | :--- |
| **01. SQL Injection Detection** | Static audit of `lab/appsec/app_vulneravel.py`, **CWE-89** classification, **MITRE ATT&CK** mapping (`T1190`, `T1078`), and *Prepared Statements* patch. | [`01_sqli_detection.md`](evidence/logs/01_sqli_detection.md) | [`1a`](evidence/images/01_sqli_detection_1a.jpg) · [`1b`](evidence/images/01_sqli_detection_1b.jpg) · [`1c`](evidence/images/01_sqli_detection_1c.jpg) · [`1d`](evidence/images/01_sqli_detection_1d.jpg) |
| **02. Safe Patch Revalidation** | Verification of parameterized queries (`?`) against authentication bypass payloads (`' OR '1'='1`) plus defense-in-depth recommendations (`bcrypt`/`argon2`, exception handling). | [`02_revalidation_safe.md`](evidence/logs/02_revalidation_safe.md) | [`2a`](evidence/images/02_revalidation_safe_2a.jpg) · [`2b`](evidence/images/02_revalidation_safe_2b.jpg) |
| **03. Infrastructure Context Triage** | Production Linux incident response validating the **Golden Rule**: forensic preservation and read-only inspection (`ss`, `ps`, `w`, `last`, SSH logs) before destructive blocks. | [`03_infra_context_questions.md`](evidence/logs/03_infra_context_questions.md) | [`3a`](evidence/images/03_infra_context_questions_3a.jpg) · [`3b`](evidence/images/03_infra_context_questions_3b.jpg) · [`3c`](evidence/images/03_infra_context_questions_3c.jpg) |
| **04. Service Tampering Review (Bonus)** | Audit of a `root`-level hardware daemon exposing an unauthenticated LAN HTTP API with shell execution; **STRIDE / MITRE ATT&CK** matrix (`T1059`, `T1068`, `T1543`) and `systemd` hardening. | [`04_service_tampering_bonus.md`](evidence/logs/04_service_tampering_bonus.md) | [`4a`](evidence/images/04_service_tampering_bonus_4a.jpg) · [`4b`](evidence/images/04_service_tampering_bonus_4b.jpg) · [`4c`](evidence/images/04_service_tampering_bonus_4c.jpg) · [`4d`](evidence/images/04_service_tampering_bonus_4d.jpg) |

## 5. Quickstart & Execution

### Prerequisites

* Docker Desktop or Docker Engine running locally.
* A valid Google Gemini API key (entered interactively into volatile memory at launch).

### Running the Isolated Lab

```powershell
# 1. Clone the repository
git clone https://github.com/ldavidcost/guardai-appsec-agent-docker.git
cd guardai-appsec-agent-docker

# 2. Build the isolated container image
docker build -t guardai-agent -f lab/docker/Dockerfile .

# 3. Launch the ephemeral container (API key is masked and stored in RAM only)
.\start-guardai.ps1
````

Inside the container root directory (`/app`), start the agent with `hermes` and run the validation prompts documented in [docs/TECHNICAL\_DOCUMENTATION\_EN.md](docs/TECHNICAL_DOCUMENTATION_EN.md).