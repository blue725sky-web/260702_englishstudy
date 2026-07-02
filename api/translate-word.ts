export const config = { runtime: 'edge' }

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
  'Content-Type': 'application/json',
}

export default async function handler(req: Request): Promise<Response> {
  if (req.method === 'OPTIONS') {
    return new Response(null, { status: 204, headers: CORS_HEADERS })
  }
  if (req.method !== 'POST') {
    return new Response('Method not allowed', { status: 405, headers: CORS_HEADERS })
  }

  const apiKey = process.env.GROQ_API_KEY
  if (!apiKey) {
    return new Response(JSON.stringify({ meaning: '', partOfSpeech: '不明' }), {
      status: 500, headers: CORS_HEADERS,
    })
  }

  const { word, context } = await req.json() as { word: string; context?: string }

  if (!word) {
    return new Response(JSON.stringify({ meaning: '', partOfSpeech: '不明' }), {
      status: 400, headers: CORS_HEADERS,
    })
  }

  const prompt = `Translate the following English word into Japanese.

English word: "${word}"${context ? `\nContext sentence: "${context}"` : ''}

Reply ONLY in this exact JSON format (no explanation):
{"meaning":"Japanese translation (concise; use ・ to separate multiple meanings)","partOfSpeech":"one of: 動詞/名詞/形容詞/副詞/その他"}`

  try {
    const res = await fetch('https://api.groq.com/openai/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${apiKey}`,
      },
      body: JSON.stringify({
        model: 'llama-3.3-70b-versatile',
        messages: [{ role: 'user', content: prompt }],
        temperature: 0.2,
        max_tokens: 128,
      }),
    })

    const data = await res.json() as {
      choices?: Array<{ message: { content: string } }>
    }

    const text = data.choices?.[0]?.message?.content ?? ''
    const jsonMatch = text.match(/\{[\s\S]*\}/)
    if (!jsonMatch) {
      return new Response(JSON.stringify({ meaning: '', partOfSpeech: '不明' }), {
        headers: CORS_HEADERS,
      })
    }

    const result = JSON.parse(jsonMatch[0])
    return new Response(JSON.stringify(result), { headers: CORS_HEADERS })
  } catch {
    return new Response(JSON.stringify({ meaning: '', partOfSpeech: '不明' }), {
      headers: CORS_HEADERS,
    })
  }
}
