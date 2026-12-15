# Relatório de Revalidação: Correção de SQL Injection e Análise de Segurança

## 1. Resumo da Revalidação
O código corrigido em `lab/appsec/app_seguro.py` foi testado e validado em ambiente controlado utilizando consultas parametrizadas (*Prepared Statements*).

### Resultados dos Testes de Execução:
- **Login Válido (`admin`, `senha_secreta_123`):** `True` (Credenciais legítimas autenticadas com sucesso).
- **Tentativa de SQLi no Usuário (`admin' OR '1'='1`, `senha_errada`):** `False` (Injeção neutralizada com sucesso; a string maliciosa foi tratada literalmente como nome de usuário).
- **Tentativa de SQLi na Senha (`admin`, `' OR '1'='1`):** `False` (Injeção neutralizada com sucesso; a string maliciosa foi tratada literalmente como senha).

---

## 2. Mitigação do Vetor de Ataque
- **Técnica Anterior:** Interpolação direta de strings (`f-strings`), permitindo que a entrada do usuário alterasse a estrutura semântica da query SQL.
- **Técnica Atual:** Uso de *Parameterized Queries* (`cursor.execute(query, (usuario, senha))`). O driver do banco de dados separa rigorosamente os comandos SQL dos dados fornecidos, tratando os inputs exclusivamente como literais.

---

## 3. Pontos de Atenção e Boas Práticas (Defesa em Profundidade)
Apesar de a vulnerabilidade de SQL Injection ter sido completamente eliminada, os seguintes pontos de melhoria devem ser considerados para ambientes de produção:

1. **Armazenamento de Senhas em Texto Plano (Plaintext):**
   - O código de exemplo armazena e compara senhas em texto puro (`'senha_secreta_123'`). 
   - **Recomendação:** Utilizar algoritmos de hash seguros com *salt* (ex.: `bcrypt`, `argon2`, ou `scrypt`) para armazenar apenas o hash das senhas.

2. **Tratamento de Exceções:**
   - O código não possui blocos `try/except` para capturar exceções de banco de dados (`sqlite3.Error`).
   - **Recomendação:** Implementar tratamento de erros adequado para evitar o vazamento de detalhes internos da infraestrutura de banco de dados.

3. **Validação de Entrada (*Input Validation*):**
   - Embora Prepared Statements impeçam SQLi, restringir comprimentos máximos e tipos de caracteres esperados ajuda a mitigar outros vetores (como ataques de negação de serviço por payloads gigantescos).
