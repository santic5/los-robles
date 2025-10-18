// backend/src/index.js
import express from 'express';
import cors from 'cors';
import { getConnection } from './db.js';

const app = express();
app.use(cors({ origin: process.env.CORS_ORIGIN?.split(',') || true }));
app.use(express.json());

app.get('/api/health', (req, res) => res.json({ ok: true }));

app.get('/api/now', async (_req, res) => {
    try {
        const conn = await getConnection();
        const result = await conn.execute("SELECT SYSDATE AS now FROM dual");
        await conn.close();
        res.json(result.rows?.[0] ?? null);
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
});

const port = Number(process.env.PORT || 3000);
app.listen(port, () => console.log(`API listening on :${port}`));
