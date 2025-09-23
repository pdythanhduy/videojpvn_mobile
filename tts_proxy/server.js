/* Simple Azure TTS proxy - do not expose your Azure key in client apps */
import express from 'express';
import fetch from 'node-fetch';

const app = express();

const AZURE_KEY = process.env.AZURE_TTS_KEY || '';
const AZURE_REGION = process.env.AZURE_TTS_REGION || 'japanwest';
// Ensure endpoint has /cognitiveservices/v1
const AZURE_ENDPOINT = (process.env.AZURE_TTS_ENDPOINT || 'https://japanwest.tts.speech.microsoft.com/cognitiveservices/v1').replace(/\/$/, '');

app.get('/tts', async (req, res) => {
  try {
    if (!AZURE_KEY) {
      return res.status(500).send('Missing AZURE_TTS_KEY');
    }
    const text = (req.query.text || '').toString();
    if (!text) return res.status(400).send('text required');
    const voiceName = (req.query.voiceName || 'ja-JP-NanamiNeural').toString();
    const rateNum = Number(req.query.rate || '1.0');
    const ratePct = `${Math.round(rateNum * 100 - 100)}%`;

    const escape = (s) => s.replace(/[<>&"]/g, (c) => ({'<':'&lt;','>':'&gt;','&':'&amp;','"':'&quot;'}[c]));
    const ssml = `<speak version="1.0" xml:lang="ja-JP">
  <voice xml:lang="ja-JP" name="${voiceName}">
    <prosody rate="${ratePct}">${escape(text)}</prosody>
  </voice>
</speak>`;

    const r = await fetch(`${AZURE_ENDPOINT}`, {
      method: 'POST',
      headers: {
        'Ocp-Apim-Subscription-Key': AZURE_KEY,
        'Ocp-Apim-Subscription-Region': AZURE_REGION,
        'Content-Type': 'application/ssml+xml',
        'X-Microsoft-OutputFormat': 'audio-24khz-48kbitrate-mono-mp3',
        'User-Agent': 'videojpvn-mobile-tts-proxy'
      },
      body: ssml
    });

    if (!r.ok) {
      const body = await r.text();
      return res.status(502).send(`Azure TTS failed ${r.status}: ${body}`);
    }

    res.set('Content-Type', 'audio/mpeg');
    res.set('Cache-Control', 'no-store');
    r.body.pipe(res);
  } catch (e) {
    res.status(500).send(String(e));
  }
});

const port = process.env.PORT || 3002;
app.listen(port, () => {
  console.log(`TTS proxy listening on http://localhost:${port}`);
});


