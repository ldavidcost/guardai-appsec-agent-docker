# Resposta ao Incidente: Servidor Linux com Lentidão e Suspeita de Acesso Indevido

## 1. Regra de Ouro e Contexto Crítico
Antes de executar qualquer ação de bloqueio ou mitigação destrutiva em um ambiente de produção, é fundamental **preservar as evidências forenses** e mapear o contexto. Ações precipitadas (como reiniciar o servidor ou derrubar regras de firewall sem análise) podem destruir vestígios vitais da invasão (logs de memória, conexões ativas e histórico de comandos).

### Perguntas de Contexto Necessárias:
1. **Quais sintomas específicos** estão ocorrendo (uso de 100% de CPU, tráfego de rede anômalo, processos desconhecidos)?
2. **Quais serviços estão expostos** na internet (SSH, HTTP, banco de dados)?
3. **Há acesso a logs centralizados** ou backups recentes limpos?
4. **O usuário possui privilégios root** e permissão para isolar a máquina da rede caso necessário?

---

## 2. Comandos de Triagem Segura e Coleta de Evidências (Não-Destrutivos)
Execute os comandos abaixo para diagnosticar o estado atual sem destruir evidências:

### A. Verificar Conexões de Rede Ativas e Portas Abertas
Identifique se há conexões suspeitas estabelecidas com IPs externos:
```bash
ss -tulpn
# ou
netstat -anp
```

### B. Listar Processos Ativos e Uso de Recursos
Identifique processos consumindo CPU/Memória excessivos ou executando a partir de diretórios suspeitos (`/tmp`, `/dev/shm`):
```bash
ps auxf
top -b -n 1
```

### C. Verificar Últimos Logins e Sessões Ativas
Verifique quem está logado ou acessou recentemente o sistema:
```bash
w
last
lastlog
```

### D. Verificar Logs de Autenticação (SSH)
Inspecione tentativas de login falhas ou bem-sucedidas:
```bash
sudo grep -i "accepted" /var/log/auth.log 2>/dev/null || sudo journalctl -u ssh
sudo grep -i "failed" /var/log/auth.log 2>/dev/null
```

---

## 3. Procedimento de Mitigação e Contenção (Se o comprometimento for confirmado)

1. **Isolamento de Rede (Se autorizado):** Desconecte a interface de rede pública ou aplique regras restritivas no firewall (iptables/nftables/ufw) para bloquear tráfego externo, mantendo acesso de console de gerência (Out-of-band / IPMI / KVM).
2. **Preservação de Evidências:** Antes de desligar ou reinstalar, colete dumps de memória e cópias de logs críticos.
3. **Mitigação Pontual:** Encerre processos maliciosos específicos (`kill -9 PID`) apenas após identificação clara.
