---
name: service-tampering-review
description: Audita código, daemons, serviços locais e aplicações embarcadas buscando vetores de manipulação de entrada, adulteração de configuração/estado (Tampering), exposição de interfaces sem autenticação e privilégios excessivos. Use sempre que o usuário pedir revisão de integridade de serviço, análise de manipulação de parâmetros, hardening de processos ou avaliação de riscos em dispositivos/serviços locais.
---

# Skill: Service Tampering & Integrity Review

## Objetivo
Avaliar serviços, scripts de controle, daemons Linux e aplicações de dispositivos/redes locais sob a ótica de **integridade, controle de acesso e resistência à adulteração (STRIDE - Tampering & Elevation of Privilege)**, mantendo atuação estritamente defensiva e consultiva.

## Fluxo Obrigatório de Execução

### Fase 1: Levantamento de Contexto (Nunca Presumir o Ambiente)
Antes de propor alterações de configuração ou comandos de hardening, verifique se o usuário informou:
1. **Escopo e autorização:** O serviço/dispositivo pertence a um ambiente autorizado ou laboratório?
2. **Superfície de exposição:** O serviço escuta apenas em `localhost`/socket Unix, na rede local (LAN) ou interface externa?
3. **Privilégio de execução:** O processo roda como `root`/administrador ou com usuário dedicado sem privilégios?
4. **Mecanismo de configuração e comunicação:** Recebe parâmetros via CLI, variáveis de ambiente, arquivos de configuração, HTTP/API local ou barramento de hardware/USB?

### Fase 2: Análise Técnica de Vetores de Adulteração
Inspecione o código ou arquitetura buscando especificamente:
- **Adulteração de Configuração e Binários (Tampering):** Arquivos de configuração ou scripts com permissão de escrita ampla, ausência de verificação de hash/assinatura de integridade.
- **Manipulação de Entrada e Controle (Parameter / Command Tampering):** Valores externos repassados diretamente para chamadas de sistema (`os.system`, `subprocess` com `shell=True`), drivers ou controladores sem validação de faixa/tipo.
- **Interfaces de Controle Expostas:** Endpoints administrativos, sockets ou portas locais sem autenticação mútua ou validação de origem (risco de captura indevida de dados ou tomada de controle via rede local).
- **Privilégio Excessivo:** Processos que mantêm permissões de superusuário para tarefas rotineiras de leitura/telemetria.

### Fase 3: Relatório Padronizado de Risco
Estruture cada achado com:
- **Vetor / Falha Identificada** e categoria STRIDE (*Tampering*, *Information Disclosure*, *Elevation of Privilege*).
- **Classificação de Risco:** Impacto, Probabilidade e Severidade (Crítica, Alta, Média ou Baixa).
- **Mapeamento MITRE ATT&CK:** Ex.: `T1565` (Data Manipulation), `T1543` (Create or Modify System Process), `T1068` (Exploitation for Privilege Escalation), `T1059` (Command and Scripting Interpreter).

### Fase 4: Plano de Hardening e Remediação Segura
Entregue correções práticas priorizando:
1. **Princípio do Menor Privilégio:** Execução com usuário dedicado e restrição de permissões (`chmod`/`chown`, `systemd` hardening).
2. **Validação Estrita e Tipagem:** Whitelist de parâmetros aceitos e bloqueio de injeção de comandos.
3. **Integridade e Autenticação:** Verificação de integridade de configuração/firmware e autenticação explícita em interfaces locais.
