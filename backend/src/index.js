import 'dotenv/config';
import express from 'express';
import cors from 'cors';
import rateLimit from 'express-rate-limit';

import translateRoute from './routes/translate.js';
import voiceRoute from './routes/voice.js';
import intakeRoute from './routes/intake.js';
import reportRoute from './routes/report.js';

const app = express();
const PORT = process.env.PORT || 4000;

const allowedOrigins = (process.env.CORS_ORIGIN || '*')
  .split(',')
  .map((o) => o.trim());

app.use(
  cors({
    origin: allowedOrigins.includes('*') ? true : allowedOrigins,
  })
);
app.use(express.json({ limit: '1mb' }));

// Basic abuse protection - tune per your traffic/cost budget.
// STT/TTS calls cost real money upstream, so this matters more than it
// looks: without it, one buggy client can burn your Sarvam credits.
app.use(
  rateLimit({
    windowMs: 60 * 1000,
    max: 60, // 60 requests/minute/IP across translate+voice
    standardHeaders: true,
    legacyHeaders: false,
  })
);

app.get('/health', (_req, res) => res.json({ status: 'ok' }));

app.use('/api/translate', translateRoute);
app.use('/api/voice', voiceRoute);
app.use('/api/intake', intakeRoute);
app.use('/api/report', reportRoute);

app.use((err, _req, res, _next) => {
  console.error('[unhandled]', err);
  res.status(500).json({ error: 'internal_error', message: 'Unexpected server error' });
});

app.listen(PORT, () => {
  console.log(`GramUdyam API listening on port ${PORT}`);
});
