import oracledb from "oracledb";
import dotenv from "dotenv";
dotenv.config();

const connectString =
process.env.ORACLE_CONNECT_STRING ??
`${process.env.ORACLE_HOST}:${process.env.ORACLE_PORT}/${process.env.ORACLE_DB_SERVICE}`;

const cfg: oracledb.ConnectionAttributes = {
    user: process.env.ORACLE_USER as string,
    password: (process.env.ORACLE_USER_PASSWORD || process.env.ORACLE_PASSWORD) as string,
    connectString,
};

async function waitForOracle(tries = 60, delayMs = 2000) {
    for (let i = 1; i <= tries; i++) {
        try {
            const c = await oracledb.getConnection(cfg);
            await c.close();
            console.log("✅ Oracle está listo.");
            return;
        } catch (e) {
            console.log(`⏳ Esperando Oracle (${i}/${tries})...`);
            await new Promise(r => setTimeout(r, delayMs));
        }
    }
    throw new Error("Oracle no estuvo listo a tiempo");
}

(async () => {
    console.log("🔌 Oracle connectString:", connectString);
    console.log("👤 Oracle user:", process.env.ORACLE_USER);
    await waitForOracle();
    // importa y levanta tu server recién ahora
    const { default: startServer } = await import("./server");
    startServer(); // exporta una función por defecto en server.ts que haga app.listen(...)
})();
