import fetch from 'node-fetch';
import { z } from 'zod';
import { redactAadhaar } from './intakeSchemas.js';

const GEMINI_API_KEY = process.env.GEMINI_API_KEY;
const GEMINI_MODEL = process.env.GEMINI_MODEL || 'gemini-2.0-flash';
const BASE_URL = `https://generativelanguage.googleapis.com/v1beta/models/${GEMINI_MODEL}:generateContent`;

const field = (value) => z.object({
  value: value.nullable(),
  confidence: z.number().min(0).max(1),
});

export const structuredIntakeSchema = z.object({
  page_1: z.object({
    village: field(z.string()),
    my_savings: field(z.number().nonnegative()),
    business: field(z.string()),
  }),
  page_2: z.object({
    monthly_income: field(z.number().nonnegative()),
    aadhar_number: field(z.string()),
    mobile_number: field(z.string()),
    debt: field(z.number().nonnegative()),
  }),
});

const responseSchema = {
  type: 'OBJECT',
  properties: {
    page_1: {
      type: 'OBJECT',
      properties: {
        village: { type: 'OBJECT', properties: { value: { type: 'STRING', nullable: true }, confidence: { type: 'NUMBER' } }, required: ['value', 'confidence'] },
        my_savings: { type: 'OBJECT', properties: { value: { type: 'NUMBER', nullable: true }, confidence: { type: 'NUMBER' } }, required: ['value', 'confidence'] },
        business: { type: 'OBJECT', properties: { value: { type: 'STRING', nullable: true }, confidence: { type: 'NUMBER' } }, required: ['value', 'confidence'] },
      },
      required: ['village', 'my_savings', 'business'],
    },
    page_2: {
      type: 'OBJECT',
      properties: {
        monthly_income: { type: 'OBJECT', properties: { value: { type: 'NUMBER', nullable: true }, confidence: { type: 'NUMBER' } }, required: ['value', 'confidence'] },
        aadhar_number: { type: 'OBJECT', properties: { value: { type: 'STRING', nullable: true }, confidence: { type: 'NUMBER' } }, required: ['value', 'confidence'] },
        mobile_number: { type: 'OBJECT', properties: { value: { type: 'STRING', nullable: true }, confidence: { type: 'NUMBER' } }, required: ['value', 'confidence'] },
        debt: { type: 'OBJECT', properties: { value: { type: 'NUMBER', nullable: true }, confidence: { type: 'NUMBER' } }, required: ['value', 'confidence'] },
      },
      required: ['monthly_income', 'aadhar_number', 'mobile_number', 'debt'],
    },
  },
  required: ['page_1', 'page_2'],
};

export function buildStructuredIntakePrompt(transcript) {
  const { redacted } = redactAadhaar(transcript);
  return `You are a structured data extraction engine for a Flutter rural business and loan eligibility application.

The user's statement may be English, Hindi, Hinglish, Marathi, or a mixture. Extract ONLY the seven predefined fields below and return ONLY valid JSON matching the response schema.

PAGE 1: village, my_savings (numeric INR), business.
PAGE 2: monthly_income (numeric INR), aadhar_number, mobile_number, debt (numeric INR).

Strict rules:
- Never create additional fields or guess missing information. Use null and confidence 0 when absent or ambiguous.
- Convert Hindi, Marathi, Hinglish, and English number expressions such as 10 hazaar, 10k, one lakh, ₹10,000 into numeric values.
- Preserve Aadhaar and mobile numbers as strings. Normalize mobile to ten digits without +91, spaces, dashes, or a leading trunk 0.
- Do not confuse savings, monthly income, or debt.
- If a field occurs more than once, use the clearest/latest value.
- Translate business to a short standard English description.
- Confidence is 0 when missing, 0.5-0.7 ambiguous, 0.7-0.9 reasonably clear, and 0.9-1 explicitly stated.
- The transcript was checked for Aadhaar before this prompt. Any Aadhaar-like value is replaced with [AADHAAR_REDACTED]; never reconstruct a redacted value. The secure Aadhaar value, when permitted, is supplied separately by the application and must not be inferred here.

Example input: "Rampura mein rehta hoon, 50 hazaar savings hai, dairy karunga, mahine ka 15 hazaar kamata hoon, 20 hazaar loan hai, mobile 9876543210."
Example output: {"page_1":{"village":{"value":"Rampura","confidence":0.98},"my_savings":{"value":50000,"confidence":0.97},"business":{"value":"Dairy","confidence":0.96}},"page_2":{"monthly_income":{"value":15000,"confidence":0.97},"aadhar_number":{"value":null,"confidence":0},"mobile_number":{"value":"9876543210","confidence":1},"debt":{"value":20000,"confidence":0.96}}}

USER INPUT:
"""${redacted}"""`;
}

async function callGemini(prompt) {
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 15000);
  let res;
  try {
    res = await fetch(`${BASE_URL}?key=${GEMINI_API_KEY}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        contents: [{ role: 'user', parts: [{ text: prompt }] }],
        generationConfig: { temperature: 0, responseMimeType: 'application/json', responseSchema },
      }),
      signal: controller.signal,
    });
  } catch (error) {
    if (error.name === 'AbortError') throw new Error('Gemini request timed out after 15 seconds');
    throw error;
  } finally {
    clearTimeout(timeout);
  }
  const body = await res.json();
  if (!res.ok) throw new Error(`Gemini request failed (${res.status})`);
  const raw = body.candidates?.[0]?.content?.parts?.[0]?.text;
  if (!raw) throw new Error('Gemini returned no structured content');
  return JSON.parse(raw);
}

function normalize(data, transcript) {
  const output = structuredIntakeSchema.parse(data);
  const mobile = output.page_2.mobile_number.value?.replace(/\D/g, '') || null;
  const normalizedMobile = mobile?.startsWith('91') && mobile.length === 12 ? mobile.slice(2) : mobile?.startsWith('0') ? mobile.slice(1) : mobile;
  if (normalizedMobile && !/^[6-9]\d{9}$/.test(normalizedMobile)) {
    output.page_2.mobile_number = { value: null, confidence: 0 };
  } else {
    output.page_2.mobile_number = { ...output.page_2.mobile_number, value: normalizedMobile };
  }
  if (output.page_2.aadhar_number.value === '[AADHAAR_REDACTED]') {
    output.page_2.aadhar_number = { value: null, confidence: 0 };
  }
  return output;
}

export async function extractStructuredIntake(transcript) {
  const prompt = buildStructuredIntakePrompt(transcript);
  const { lastFour } = redactAadhaar(transcript);
  let raw = await callGemini(prompt);
  try {
    const result = normalize(raw, transcript);
    if (lastFour) {
      result.page_2.aadhar_number = { value: lastFour, confidence: 1 };
    }
    return result;
  } catch (error) {
    raw = await callGemini(`${prompt}\nThe previous response failed validation. Return the exact schema only. Validation error: ${error.message}`);
    const result = normalize(raw, transcript);
    if (lastFour) {
      result.page_2.aadhar_number = { value: lastFour, confidence: 1 };
    }
    return result;
  }
}
