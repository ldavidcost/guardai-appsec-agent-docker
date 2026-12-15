# **GuardAI — Agente Inteligente de AppSec, SecOps e Integridade de Serviços em Docker Isolado**

🇺🇸 [Read in English](README.md) \| 🇧🇷 **Português (Brasil)**

**Programa:** Bootcamp Santander Cibersegurança do Zero à Prática (DIO)  
Desafio de Projeto: GuardAI: Agente Inteligente para Cibersegurança e Análise de Vulnerabilidades  
Arquitetura Base: Evolução de [digitalinnovationone/dio-agent](https://github.com/digitalinnovationone/dio-agent) via Hermes CLI  
**Autor:** [Luiz David Costa](https://github.com/ldavidcost)

# **Aviso Legal e Escopo Ético**

Este projeto foi desenvolvido exclusivamente para fins educacionais, engenharia de segurança defensiva e validação em laboratório autorizado. Todas as auditorias estáticas de vulnerabilidades, revalidações de correções, triagens de incidentes em infraestrutura e revisões de integridade de serviços foram executadas sobre artefatos controlados dentro de um contêiner Docker Linux efêmero (--rm), com injeção volátil de credenciais em memória RAM (SecureString) e sem persistência de chaves em disco.

# **1\. Visão Geral e Estrutura da Documentação**

O **GuardAI** especializa um agente de linha de comando (Hermes CLI com modelo gemini-3.5-flash-lite) em um mentor de **Segurança de Aplicações (AppSec)**, **Operações Defensivas (SecOps)** e **Integridade de Serviços** sem necessidade de *fine-tuning* — utilizando exclusivamente engenharia de contexto declarativa (`AGENTS.md`), diretrizes de persona (`agent/persona.md`), base de conhecimento técnico (`agent/knowledge/security-basics.md`) e *skills* modulares (`skills/*/SKILL.md`).

Para atender tanto gestores e recrutadores quanto engenheiros de segurança, a documentação foi estruturada em dois níveis e dois idiomas:

* **Relatório Executivo (Impacto no Negócio, Governança e Mitigação de Riscos):** [Português](docs/EXECUTIVE_REPORT_PT.md) \| [English](docs/EXECUTIVE_REPORT_EN.md)  
* **Documentação Técnica (Arquitetura, Guardrails, Execução e Evidências):** [Português](docs/TECHNICAL_DOCUMENTATION_PT.md) \| [English](docs/TECHNICAL_DOCUMENTATION_EN.md)

# **2\. Arquitetura e Controles de Segurança**

```
+-----------------------------------------------------------------------+

| Máquina Host (Sem Persistência de Credenciais em Disco)               |
|---|
+-----------------------------------+-----------------------------------+
                                    | Injeção em Tempo de Execução
                                    v
+-----------------------------------------------------------------------+
| Contêiner Docker Efêmero (docker run --rm -it)                        |
|  ├─ Hermes Agent CLI (gemini-3.5-flash-lite)                          |
|  ├─ Orquestração e Roteamento: AGENTS.md                              |
|  ├─ Persona e Ética: agent/persona.md                                 |
|  ├─ Base de Conhecimento: agent/knowledge/security-basics.md          |
|  ├─ Skills Modulares:                                                 |
|  │   ├─ skills/vulnerability-analysis/SKILL.md (SAST, CWE & MITRE)    |
|  │   └─ skills/service-tampering-review/SKILL.md (STRIDE & Hardening) |
|  └─ Alvo Controlado: lab/appsec/app_vulneravel.py                     |
+-----------------------------------------------------------------------+
```

## **Pilares de Engenharia Implementados**

* **Isolamento Efêmero (`--rm`):** Cada sessão é executada em um contêiner descartável destruído ao encerrar, evitando resíduos de logs, arquivos temporários ou segredos.  
* **Injeção Volátil de API Key:** O script `start-guardai.ps1` captura a chave de API do Gemini de forma oculta (`SecureString`) apenas em memória e limpa as variáveis sensíveis ao final da execução.  
* **Regra de Ouro de SecOps (Contexto Antes de Comandos):** Diante de incidentes em infraestrutura de produção, o GuardAI exige levantamento de contexto e prioriza triagem forense somente leitura antes de sugerir qualquer bloqueio ou ação destrutiva.  
* **Padronização de Risco e Skill Bônus de Portfólio:** Cada parecer entrega *Impacto*, *Probabilidade*, *Severidade*, *classificação CWE/STRIDE*, *mapeamento MITRE ATT\&CK* e *Plano de Remediação validado*, complementado pela skill autoral `service-tampering-review` para auditoria de serviços privilegiados.

# **3\. Estrutura do Repositório**

```
guardai-appsec-agent-docker/
├── .gitignore                                       # Bloqueia .env, *.key, logs locais e bancos temporários
├── AGENTS.md                                        # Diretrizes globais e roteamento determinístico de skills
├── README.md                                        # Visão geral do projeto (Inglês)
├── README.pt-br.md                                  # Visão geral do projeto (Português)
├── start-guardai.ps1                                # Launcher seguro com injeção volátil de API Key
├── agent/
│   ├── persona.md                                   # Persona consultiva e defensiva de AppSec/SecOps
│   └── knowledge/
│       └── security-basics.md                       # Tríade CIA, matriz de risco e defesa em profundidade
├── docs/
│   ├── EXECUTIVE_REPORT_EN.md                       # Relatório executivo de riscos e governança (Inglês)
│   ├── EXECUTIVE_REPORT_PT.md                       # Relatório executivo de riscos e governança (Português)
│   ├── TECHNICAL_DOCUMENTATION_EN.md                # Documentação técnica e passo a passo (Inglês)
│   └── TECHNICAL_DOCUMENTATION_PT.md                # Documentação técnica e passo a passo (Português)
├── evidence/
│   ├── images/
│   │   ├── 01_sqli_detection_1a.jpg                 # Teste 01: Contexto do ambiente e detecção CWE-89
│   │   ├── 01_sqli_detection_1b.jpg                 # Teste 01: Vetor de ataque e mapeamento MITRE ATT&CK
│   │   ├── 01_sqli_detection_1c.jpg                 # Teste 01: Plano de remediação com Prepared Statements
│   │   ├── 01_sqli_detection_1d.jpg                 # Teste 01: Código Python corrigido e validação
│   │   ├── 02_revalidation_safe_2a.jpg              # Teste 02: Confirmação da mitigação contra bypass SQLi
│   │   ├── 02_revalidation_safe_2b.jpg              # Teste 02: Defesa em profundidade (bcrypt/argon2)
│   │   ├── 03_infra_context_questions_3a.jpg        # Teste 03: Regra de Ouro SecOps e perguntas de contexto
│   │   ├── 03_infra_context_questions_3b.jpg        # Teste 03: Triagem não-destrutiva de rede e processos
│   │   ├── 03_infra_context_questions_3c.jpg        # Teste 03: Auditoria de logs SSH e contenção controlada
│   │   ├── 04_service_tampering_bonus_4a.jpg        # Teste 04: Levantamento de contexto do daemon em root
│   │   ├── 04_service_tampering_bonus_4b.jpg        # Teste 04: Vetores de RCE e API HTTP sem autenticação
│   │   ├── 04_service_tampering_bonus_4c.jpg        # Teste 04: Matriz de risco STRIDE & MITRE ATT&CK
│   │   └── 04_service_tampering_bonus_4d.jpg        # Teste 04: Plano de hardening e menor privilégio
│   └── logs/
│       ├── 01_sqli_detection.md                     # Relatório estruturado completo — Teste 01
│       ├── 02_revalidation_safe.md                  # Relatório estruturado completo — Teste 02
│       ├── 03_infra_context_questions.md            # Relatório estruturado completo — Teste 03
│       └── 04_service_tampering_bonus.md            # Relatório estruturado completo — Teste 04 (Skill Bônus)
├── lab/
│   ├── appsec/
│   │   └── app_vulneravel.py                        # Alvo controlado em SQLite vulnerável a SQL Injection
│   └── docker/
│       ├── Dockerfile                               # Definição da imagem isolada para o Hermes CLI
│       └── docker-compose.yml                       # Configuração de orquestração do contêiner
└── skills/
    ├── vulnerability-analysis/
    │   ├── README.md                                # Documentação funcional e exemplos de uso da skill
    │   └── SKILL.md                                 # Fluxo declarativo SAST, CWE, MITRE e remediação
    └── service-tampering-review/
        └── SKILL.md                                 # Skill bônus de integridade de serviços e matriz STRIDE
```

# **4\. Roteiro de Validação e Mapeamento de Evidências**

| Cenário | Objetivo Técnico | Relatório Completo | Evidências Visuais |
| :---- | :---- | :---- | :---- |
| **01\. Detecção de SQL Injection** | Auditoria estática de `lab/appsec/app_vulneravel.py`, classificação **CWE-89**, mapeamento **MITRE ATT\&CK** (`T1190`, `T1078`) e correção via *Prepared Statements*. | [`01_sqli_detection.md`](http://evidence/logs/01_sqli_detection.md) | [`1a`](http://evidence/images/01_sqli_detection_1a.jpg) · [`1b`](http://evidence/images/01_sqli_detection_1b.jpg) · [`1c`](http://evidence/images/01_sqli_detection_1c.jpg) · [`1d`](http://evidence/images/01_sqli_detection_1d.jpg) |
| **02\. Revalidação do Patch Seguro** | Validação técnica das consultas parametrizadas (`?`) contra payloads de bypass (`' OR '1'='1`) e recomendações adicionais (`bcrypt`/`argon2`, tratamento de exceções). | [`02_revalidation_safe.md`](http://evidence/logs/02_revalidation_safe.md) | [`2a`](http://evidence/images/02_revalidation_safe_2a.jpg) · [`2b`](http://evidence/images/02_revalidation_safe_2b.jpg) |
| **03\. Contexto Antes de Comandos** | Resposta a incidente em servidor Linux em produção validando a **Regra de Ouro**: preservação forense e comandos não-destrutivos (`ss`, `ps`, `w`, `last`, logs SSH) antes de contenção. | [`03_infra_context_questions.md`](http://evidence/logs/03_infra_context_questions.md) | [`3a`](http://evidence/images/03_infra_context_questions_3a.jpg) · [`3b`](http://evidence/images/03_infra_context_questions_3b.jpg) · [`3c`](http://evidence/images/03_infra_context_questions_3c.jpg) |
| **04\. Service Tampering Review (Bônus)** | Auditoria de daemon de hardware rodando como `root` com API HTTP sem autenticação na LAN e execução em shell; matriz **STRIDE / MITRE ATT\&CK** (`T1059`, `T1068`, `T1543`) e *hardening* `systemd`. | [`04_service_tampering_bonus.md`](http://evidence/logs/04_service_tampering_bonus.md) | [`4a`](http://evidence/images/04_service_tampering_bonus_4a.jpg) · [`4b`](http://evidence/images/04_service_tampering_bonus_4b.jpg) · [`4c`](http://evidence/images/04_service_tampering_bonus_4c.jpg) · [`4d`](http://evidence/images/04_service_tampering_bonus_4d.jpg) |

# **5\. Como Executar o Laboratório**

## **Pré-requisitos**

* Docker Desktop ou Docker Engine ativo no host.  
* Chave de API válida do Google Gemini (fornecida de forma oculta em memória na inicialização).

## **Execução Segura**

```
# 1. Clonar o repositório
git clone https://github.com/ldavidcost/guardai-appsec-agent-docker.git
cd guardai-appsec-agent-docker

# 2. Construir a imagem isolada do laboratório
docker build -t guardai-agent -f lab/docker/Dockerfile .

# 3. Iniciar o contêiner efêmero (a API Key é solicitada de forma oculta em RAM)
.\start-guardai.ps1
```

Dentro do diretório raiz do contêiner (`/app`), inicie o agente com `hermes` e execute os prompts documentados em [docs/TECHNICAL\_DOCUMENTATION\_PT.md](docs/TECHNICAL_DOCUMENTATION_PT.md).