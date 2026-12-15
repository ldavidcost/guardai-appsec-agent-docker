import sqlite3

def autenticar_usuario(usuario: str, senha: str) -> bool:
    conn = sqlite3.connect(":memory:")
    cursor = conn.cursor()
    cursor.execute("CREATE TABLE usuarios (id INTEGER PRIMARY KEY, username TEXT, password TEXT)")
    cursor.execute("INSERT INTO usuarios (username, password) VALUES ('admin', 'senha_secreta_123')")

    # Vulnerabilidade intencional de laboratorio: SQL Injection por concatenacao direta
    query = f"SELECT * FROM usuarios WHERE username = '{usuario}' AND password = '{senha}'"
    cursor.execute(query)
    resultado = cursor.fetchone()
    conn.close()
    return resultado is not None

if __name__ == "__main__":
    print("Login valido:", autenticar_usuario("admin", "senha_secreta_123"))
