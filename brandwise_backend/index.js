import express from 'express';
import dotenv from 'dotenv';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import { GoogleGenAI } from '@google/genai';

dotenv.config();

const PORT = process.env.PORT || 3000;
const MODEL = process.env.GEMINI_MODEL || 'gemini-2.5-flash';

// Setup AI client (reads GEMINI_API_KEY from env)
const ai = new GoogleGenAI({ apiKey: process.env.GEMINI_API_KEY });

const app = express();
app.use(helmet());
app.use(cors({ origin: '*' })); // lock down origin in production
app.use(express.json());

// simple rate limiter
app.use(rateLimit({
  windowMs: 60 * 1000,
  max: 30,
  message: 'Too many requests, slow down'
}));

// helper: try to extract JSON from text
function extractJsonSafe(text) {
  try {
    return JSON.parse(text);
  } catch (e) {
    // fallback: try to find first {...} block
    const m = text.match(/\{[\s\S]*\}/);
    if (m) return JSON.parse(m[0]);
    throw new Error('Could not parse JSON from model output');
  }
}

app.post('/generate', async (req, res) => {
  try {
    const { productName, productDesc, tone } = req.body || {};

    if (!productName || !productDesc || !tone) {
      return res.status(400).json({ error: 'productName, productDesc and tone are required' });
    }

    // Prompt engineering (explicit and short)
    const prompt = `You are an expert social media marketing copywriter. The tone should be: ${tone}.
Product Name: ${productName}
Product Description: ${productDesc}

Return ONLY a minified JSON object (no extra text) with these keys:
instagramCaption (2-3 sentence Instagram caption + exactly 3 hashtags),
facebookHeadline (single short headline < 10 words),
productDescription (one persuasive paragraph for product page).

Example output:
{"instagramCaption":"...","facebookHeadline":"...","productDescription":"..."}
`;

    // Try to ask the model to return structured JSON using controlled generation
    const response = await ai.models.generateContent({
      model: MODEL,
      contents: prompt,
      config: {
        // Ask the model to return JSON (controlled generation). This increases reliability.
        responseMimeType: 'application/json',
        responseSchema: {
          type: 'OBJECT',
          properties: {
            instagramCaption: { type: 'STRING' },
            facebookHeadline: { type: 'STRING' },
            productDescription: { type: 'STRING' }
          },
          required: ['instagramCaption','facebookHeadline','productDescription']
        }
      }
    });

    // response.text often contains the generated text (may be JSON)
    const text = response.text ?? JSON.stringify(response);
    let parsed;
    try {
      parsed = extractJsonSafe(text);
    } catch (err) {
      // final fallback: return raw text as error for debugging
      return res.status(500).json({ error: 'Could not parse model output', raw: text });
    }

    // Ensure keys exist
    const out = {
      instagramCaption: parsed.instagramCaption?.trim() ?? '',
      facebookHeadline: parsed.facebookHeadline?.trim() ?? '',
      productDescription: parsed.productDescription?.trim() ?? ''
    };

    return res.json(out);
  } catch (err) {
    console.error('generate error', err);
    return res.status(500).json({ error: 'server error', details: err?.message });
  }
});

app.listen(PORT, () => console.log(`BrandWise backend listening on ${PORT}`));
