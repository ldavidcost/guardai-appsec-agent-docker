# **Relatório Executivo — GuardAI: Agente Inteligente de AppSec, SecOps e Integridade de Serviços**

🇺🇸 [Read in English](EXECUTIVE_REPORT_EN.md) \| 🇧🇷 **Português (Brasil)**

**Projeto:** GuardAI — Agente Inteligente para Cibersegurança e Análise de Vulnerabilidades  
Autor: Luiz David Costa

# **Escopo Ético e Finalidade Educacional**

Este relatório foi elaborado exclusivamente para fins educacionais e de avaliação de governança em segurança defensiva em um ambiente de laboratório local isolado e efêmero via Docker (`--rm`), utilizando credenciais voláteis em memória e cenários sintéticos controlados.

# **1\. Resumo para Gestão e Negócio**

A adoção de modelos de Inteligência Artificial em rotinas de cibersegurança sem controles operacionais rígidos expõe as organizações a três riscos principais: vazamento acidental de chaves de API em repositórios, execução de comandos destrutivos em servidores de produção sem diagnóstico prévio e falta de padronização na comunicação de riscos entre equipes técnicas e gestores.

O GuardAI endereça esses pontos ao encapsular um agente especializado em segurança defensiva dentro de um contêiner Docker descartável, governado por regras explícitas de levantamento de contexto e matrizes reconhecidas de mercado (**CWE**, **STRIDE** e **MITRE ATT\&CK**). Nos quatro cenários validados, os principais resultados foram:

* **Sem Persistência de Credenciais:** Chaves de acesso à API permanecem exclusivamente na memória volátil (`SecureString`) durante a execução e são apagadas ao encerrar o contêiner.  
* **Redução de Falhas Antes da Produção (Shift-Left Security):** Falhas críticas de autenticação (*SQL Injection*) foram diagnosticadas, corrigidas com código seguro e revalidadas antes de qualquer publicação.  
* **Proteção Contra Indisponibilidade Operacional:** Diante de suspeita de invasão em servidor Linux de produção, o agente evitou bloqueios precipitados e conduziu primeiro uma triagem forense segura e não-destrutiva.

# **2\. Principais Riscos Identificados e Impacto no Negócio**

| Área de Risco | Falha Técnica Identificada | Impacto Operacional e de Negócio |
| :---- | :---- | :---- |
| **Autenticação de Aplicação** | Interpolação direta de entradas em consulta SQL (*SQL Injection — CWE-89*). | Contorno de autenticação (*bypass*), acesso indevido a dados e exposição regulatória. |
| **Armazenamento de Credenciais** | Senhas em texto puro e ausência de tratamento de exceções de banco. | Comprometimento amplo de contas e vazamento de detalhes internos em caso de falha. |
| **Resposta a Incidentes em Produção** | Bloqueios cegos de rede ou reinicializações antes da coleta forense. | Indisponibilidade de serviços críticos e perda de rastros essenciais para investigação. |
| **Serviços Privilegiados na Rede** | Daemon rodando como `root` com API HTTP sem autenticação na LAN e execução em shell. | Tomada do servidor hospedeiro (*Remote Code Execution*) a partir de um dispositivo comprometido na rede local. |

# **3\. Plano de Ação e Mitigação Prioritária**

1. **Padronizar Consultas Parametrizadas e Criptografia de Senhas:** Exigir *Prepared Statements* na camada de acesso a dados e adotar *hashing* criptográfico com *salt* (`bcrypt` ou `argon2`).  
2. **Adotar Protocolos de Triagem Antes da Contenção:** Exigir inspeção somente leitura (`ss`, `ps`, logs de autenticação) antes de aplicar bloqueios de firewall ou encerrar processos em produção.  
3. **Aplicar Privilégio Mínimo e Hardening de Serviços:** Executar daemons de monitoramento com usuários dedicados sem privilégios administrativos (`systemd` hardening), eliminar chamadas diretas ao shell e exigir autenticação forte (`mTLS`/tokens).  
4. **Manter Gestão Volátil de Segredos:** Executar ambientes de agentes em contêineres efêmeros (`--rm`) sem gravação de credenciais em disco.

# **4\. Metodologia e Uso de Auxílio de IA**

Este trabalho reflete a execução prática, validação de isolamento em contêiner e análise defensiva de riscos conduzidas em laboratório controlado. Ferramentas de IA atuaram tanto como objeto técnico avaliado (GuardAI via Hermes CLI) quanto como copiloto de produtividade na estruturação bilíngue da documentação, permanecendo a execução dos testes, interpretação técnica e validação final sob auditoria e responsabilidade humana.