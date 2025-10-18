// backend/src/db.js
import oracledb from 'oracledb';

const user = process.env.ORACLE_USER;
const password = process.env.ORACLE_PASSWORD;
const connectString = `${process.env.ORACLE_HOST}:${process.env.ORACLE_PORT}/${process.env.ORACLE_DB_SERVICE}`;

export async function getConnection() {
    // oracledb.initOracleClient(); // NO necesario en "thin"
    return await oracledb.getConnection({
        user,
        password,
        connectString
    });
}
