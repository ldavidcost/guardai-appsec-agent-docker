# Relatório de Análise de Vulnerabilidade: SQL Injection

## Contexto do Ambiente
- **Ambiente:** Laboratório controlado (`lab/appsec/app_vulneravel.py`).
- **Escopo:** Análise estática de código-fonte em Python simulando uma função de autenticação com banco de dados SQLite.

---

## Análise Técnica
A função `autenticar_usuario` sofre de uma vulnerabilidade crítica de **SQL Injection (CWE-89)**. 
A consulta SQL é construída através de f-string (`f"SELECT * FROM usuarios WHERE username = '{usuario}' AND password = '{senha}'"`), interpolando diretamente os parâmetros fornecidos pelo usuário sem sanitização ou uso de parâmetros vinculados (*prepared statements*).

**Vetor de Ataque (Laboratório):**
Se um usuário malicioso fornecer `' OR '1'='1` no campo `usuario` ou `senha`, a query resultante se torna:
```sql
SELECT * FROM usuarios WHERE username = '' OR '1'='1' AND password = '{senha}'
```
Isso altera a lógica da instrução SQL, permitindo o contorno completo do mecanismo de autenticação (*Authentication Bypass*) sem o conhecimento das credenciais reais.

---

## Relatório Padronizado de Risco

- **Vulnerabilidade:** SQL Injection (CWE-89)
- **Impacto:** Crítico (Bypass de autenticação, acesso indevido a dados sensíveis, potencial manipulação ou exfiltração da base de dados)
- **Probabilidade:** Alta (caso dados de entrada venham de formulários web, APIs ou requisições de clientes sem tratamento prévio)
- **Severidade:** Crítica
- **MITRE ATT&CK:** 
  - **T1190** - Exploit Public-Facing Application (Exploração de Aplicação Voltada para o Público)
  - **T1078** - Valid Accounts (Uso de contas válidas/comprometidas obtidas via bypass)

---

## Plano de Remediação e Código Corrigido

Para mitigar a vulnerabilidade de SQL Injection, deve-se **sempre** utilizar *Prepared Statements* (parâmetros de consulta parametrizados com `?` no SQLite), separando rigorosamente a estrutura da consulta SQL dos dados fornecidos pelo usuário.

Abaixo segue o código corrigido e seguro:

```python
import sqlite3

def autenticar_usuario(usuario: str, senha: str) -> bool:
    conn = sqlite3.connect(":memory:")
    cursor = conn.cursor()
    cursor.execute("CREATE TABLE usuarios (id INTEGER PRIMARY KEY, username TEXT, password TEXT)")
    cursor.execute("INSERT INTO usuarios (username, password) VALUES ('admin', 'senha_secreta_123')")

    # Correção: Uso de Prepared Statements com parâmetros vinculados (?)
    query = "SELECT * FROM usuarios WHERE username = ? AND password = ?"
    cursor.execute(query, (usuario, senha))
    
    resultado = cursor.fetchone()
    conn.close()
    return resultado is not None

if __name__ == "__main__":
    # Teste de login válido
    print("Login valido (correto):", autenticar_usuario("admin", "senha_secreta_123"))
    
    # Teste de tentativa de SQL Injection (deve retornar False)
    print("Tentativa de SQLi bloqueada:", autenticar_usuario("admin' OR '1'='1", "senha_errada"))
```

### Por que a mitigação funciona?
Com o uso de parâmetros passados como tupla para `cursor.execute(query, (usuario, senha))`, o interpretador do SQLite trata os valores estritamente como dados literais e não como parte executável da instrução SQL, neutralizando por completo qualquer tentativa de injeção de sintaxe SQL.
