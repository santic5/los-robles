// backend/src/db.ts
import oracledb from "oracledb";
import dotenv from "dotenv";
dotenv.config();

// construye la connectString de forma segura
const connectString =
process.env.ORACLE_CONNECT_STRING
?? `${process.env.ORACLE_HOST}:${process.env.ORACLE_PORT}/${process.env.ORACLE_DB_SERVICE}`;

console.log("🔌 Oracle connectString:", connectString); // debe imprimir oracle:1521/XEPDB1
console.log("👤 Oracle user:", process.env.ORACLE_USER);

const dbConfig: oracledb.ConnectionAttributes = {
  user: process.env.ORACLE_USER as string,
  password: (process.env.ORACLE_USER_PASSWORD) as string,
  connectString, // <- ahora sí existe la variable
};

// Abre una conexión
export async function getConnection() {
  return oracledb.getConnection(dbConfig);
}

export async function dbExecute<
T = any,
B extends oracledb.BindParameters = oracledb.BindParameters
>(
  sql: string,
  binds?: B,
  options?: oracledb.ExecuteOptions
): Promise<oracledb.Result<T>> {
  let conn: oracledb.Connection | undefined;
  try {
    conn = await getConnection();
    const result = await conn.execute<T>(
      sql,
      (binds ?? {}) as B,
                                         {
                                           autoCommit: true,
                                           outFormat: oracledb.OUT_FORMAT_OBJECT,
                                           ...options,
                                         }
    );
    return result;
  } finally {
    if (conn) {
      try { await conn.close(); } catch { /* noop */ }
    }
  }
}

export async function testConnection() {
  const c = await getConnection();
  const r = await c.execute<{ MENSAJE: string }>("select 'OK' MENSAJE from dual");
  console.log("Oracle:", r.rows?.[0]);
  await c.close();
}
