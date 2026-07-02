/**
 * TOEIC単語リストをGroq APIで生成
 * 実行: node scripts/generateToeicWords.mjs
 * 目標: Level1=5,000語 / Level2=7,000語 / Level3=1,000語
 */

import fs from 'fs'
import path from 'path'
import { fileURLToPath } from 'url'

const __dirname = path.dirname(fileURLToPath(import.meta.url))
const ROOT = path.join(__dirname, '..')

// .env読み込み
const envText = fs.readFileSync(path.join(ROOT, '.env'), 'utf-8')
let GROQ_API_KEY = ''
for (const line of envText.split('\n')) {
  const m = line.match(/^GROQ_API_KEY=(.+)/); if (m) GROQ_API_KEY = m[1].trim()
}

const OUT_PATH = path.join(ROOT, 'data/vocab/toeic_words_raw.json')
const DELAY_MS = 3000

// ── カテゴリ定義 ──────────────────────────────────────────────────────────────

const LEVEL1_CATEGORIES = [
  // 日常生活
  'food items and cooking verbs (eat, cook, prepare, boil, fry, bake)',
  'drinks and beverages vocabulary',
  'clothing and fashion words (wear, dress, suit, shirt, jacket)',
  'body parts and physical descriptions',
  'family members and relationships',
  'housing and home (room, furniture, appliance, rent, move)',
  'household chores and cleaning',
  'shopping vocabulary (buy, sell, price, cost, discount, receipt)',
  'money and payment (pay, cash, credit, bank, withdraw, deposit)',
  'numbers and quantities',
  'time expressions (schedule, daily, weekly, monthly, annual)',
  'days, months, and calendar vocabulary',
  'weather and seasons (sunny, cloudy, rain, snow, temperature)',
  'colors and basic adjectives',
  'size and measurement words',
  'directions and locations (left, right, north, corner, street)',
  'transportation and vehicles (bus, train, drive, ride, ticket)',
  'travel and tourism basics (hotel, passport, luggage, check-in)',
  'airport and airline vocabulary',
  'health and body (doctor, sick, medicine, hospital, pain)',
  // 基本ビジネス
  'basic office vocabulary (desk, chair, computer, printer, file)',
  'workplace verbs (work, manage, report, assist, organize)',
  'email and communication (send, receive, reply, attach, forward)',
  'telephone communication (call, hold, transfer, message, dial)',
  'meetings and appointments (schedule, attend, cancel, confirm)',
  'basic job titles (manager, assistant, director, clerk, supervisor)',
  'employment basics (hire, apply, interview, salary, contract)',
  'department names (sales, marketing, finance, HR, accounting)',
  'office equipment and supplies',
  'basic business documents (report, invoice, receipt, form, memo)',
  // 学習・教育
  'education vocabulary (school, study, learn, teach, grade)',
  'classroom objects and verbs',
  'academic subjects (math, science, history, language, art)',
  // 余暇・娯楽
  'sports and exercise vocabulary',
  'hobbies and leisure activities',
  'entertainment (movie, music, show, concert, play)',
  'restaurant and dining vocabulary',
  'cooking ingredients and recipes',
  // 環境・自然
  'nature and environment (tree, river, mountain, ocean, forest)',
  'animals and wildlife',
  'plants and gardening',
  // 社会・コミュニティ
  'community facilities (library, hospital, bank, post office)',
  'city and urban vocabulary',
  'emergency and safety words',
  'government and public services basics',
  'culture and social customs',
  // 基本動詞・形容詞
  'common action verbs (make, take, give, get, put, keep, bring)',
  'common verbs of communication (say, tell, ask, answer, explain)',
  'common adjectives (good, bad, big, small, new, old, fast, slow)',
  'common adverbs (quickly, usually, sometimes, always, often)',
  'prepositions and phrases',
  // ネットワーク・テクノロジー基礎
  'basic technology vocabulary (phone, computer, internet, website)',
  'social media and online vocabulary',
  // 追加カテゴリ
  'personal finance basics (budget, save, spend, invest, loan)',
  'real estate basics (house, apartment, buy, rent, move)',
  'legal basics for everyday life (contract, sign, agreement)',
  'environment and recycling vocabulary',
  'charity and volunteering vocabulary',
  'basic science and technology terms',
  'numbers, math, and statistics basics',
  'sports events and competitions',
  'music and arts vocabulary',
  'festival and holiday vocabulary',
  'basic medical terms for patients',
  'pharmacy and medicine vocabulary',
  'fitness and wellness vocabulary',
  'food safety and nutrition basics',
  'travel accommodation vocabulary',
  'map reading and navigation',
  'public transport vocabulary',
  'postal and delivery services',
  'customer service basics',
  'complaint and feedback vocabulary',
  'product descriptions and features',
  'colors, materials, and textures',
  'quantity and measurement expressions',
  'basic construction and buildings',
  'basic agriculture and farming',
  'water and energy basics',
  'basic financial transactions',
  'basic accounting terms',
  'basic legal documents',
  'insurance basics',
  'basic manufacturing terms',
  'quality control basics',
  'warehouse and inventory basics',
  'basic economics terms (supply, demand, market, price)',
  'basic statistics and data terms',
  'basic computer hardware terms',
  'basic software and app vocabulary',
  'communication tools and platforms',
  'basic graphic design terms',
  'photography and media basics',
  'print and publishing basics',
  'broadcasting vocabulary',
  'advertising basics',
  'basic event planning terms',
  'basic project terms (goal, plan, complete, deadline)',
  'safety and health regulations basics',
  'cleanliness and hygiene vocabulary',
  'manners and etiquette vocabulary',
  'greetings and social expressions',
  'problem-solving and decision vocabulary',
  'comparison and contrast expressions',
  'preference and opinion expressions',
  'frequency and time adverbs',
  'linking words and transitions',
]

const LEVEL2_CATEGORIES = [
  // ビジネスオペレーション
  'business strategy and planning vocabulary',
  'corporate finance (revenue, profit, loss, margin, equity)',
  'accounting terms (depreciation, amortization, ledger, audit)',
  'investment and portfolio management',
  'banking and financial services',
  'budget management and cost control',
  'financial reporting and analysis',
  'tax and fiscal policy vocabulary',
  'currency and foreign exchange',
  'venture capital and startup vocabulary',
  // マーケティング・営業
  'marketing strategy (branding, positioning, segmentation)',
  'advertising and promotion vocabulary',
  'digital marketing terms (SEO, conversion, analytics)',
  'market research and consumer behavior',
  'sales strategy and negotiation',
  'pricing strategy vocabulary',
  'product development lifecycle',
  'customer relationship management',
  'retail and merchandising vocabulary',
  'e-commerce vocabulary',
  // 人事・組織
  'recruitment and selection vocabulary',
  'employee training and development',
  'performance appraisal vocabulary',
  'compensation and benefits terms',
  'organizational structure vocabulary',
  'leadership and management styles',
  'workplace diversity and inclusion',
  'labor relations and unions',
  'remote work and flexible working vocabulary',
  'employee engagement and retention',
  // 法律・コンプライアンス
  'contract law vocabulary',
  'intellectual property terms (patent, trademark, copyright)',
  'regulatory compliance vocabulary',
  'corporate governance terms',
  'dispute resolution vocabulary',
  'data privacy and security law',
  'employment law basics',
  'consumer protection vocabulary',
  'environmental regulations',
  'international trade law',
  // ロジスティクス・サプライチェーン
  'supply chain management vocabulary',
  'logistics and distribution terms',
  'inventory management vocabulary',
  'procurement and purchasing terms',
  'warehousing and storage vocabulary',
  'import and export documentation',
  'customs and tariffs vocabulary',
  'transportation and freight terms',
  'order fulfillment vocabulary',
  'lean manufacturing and efficiency terms',
  // プロジェクト管理
  'project management methodology (agile, scrum, kanban)',
  'project planning and scheduling',
  'risk assessment and management',
  'stakeholder management vocabulary',
  'project reporting and documentation',
  'change management vocabulary',
  'quality assurance and control',
  'resource allocation vocabulary',
  'milestone and deliverable terms',
  'project closure and evaluation',
  // テクノロジー・IT
  'software development vocabulary',
  'data analytics and business intelligence',
  'cybersecurity vocabulary',
  'cloud computing terms',
  'artificial intelligence and machine learning basics',
  'ERP and enterprise software vocabulary',
  'IT infrastructure vocabulary',
  'digital transformation vocabulary',
  'information management terms',
  'technology project vocabulary',
  // 不動産・建設
  'commercial real estate vocabulary',
  'construction project management',
  'property valuation and appraisal',
  'lease and rental agreement terms',
  'urban development vocabulary',
  'architecture and design vocabulary',
  'facilities management terms',
  'green building and sustainability',
  'property investment vocabulary',
  'zoning and land use vocabulary',
  // ヘルスケア産業
  'healthcare administration vocabulary',
  'medical billing and insurance',
  'hospital management vocabulary',
  'pharmaceutical industry terms',
  'clinical research vocabulary',
  'healthcare technology terms',
  'patient care quality vocabulary',
  'health policy vocabulary',
  'public health vocabulary',
  'medical device industry terms',
  // メディア・広告
  'media planning vocabulary',
  'content marketing vocabulary',
  'public relations and communications',
  'crisis management vocabulary',
  'broadcast media vocabulary',
  'print media and publishing vocabulary',
  'film and production vocabulary',
  'event management vocabulary',
  'sponsorship and partnership vocabulary',
  'journalism and reporting vocabulary',
  // 国際ビジネス
  'international trade vocabulary',
  'global market entry strategies',
  'cross-cultural business communication',
  'trade agreement and negotiation terms',
  'offshore and outsourcing vocabulary',
  'joint venture vocabulary',
  'emerging market vocabulary',
  'currency risk management',
  'international logistics vocabulary',
  'global supply chain vocabulary',
  // 環境・サステナビリティ
  'environmental management vocabulary',
  'corporate social responsibility terms',
  'sustainability reporting vocabulary',
  'carbon management vocabulary',
  'renewable energy business vocabulary',
  'waste management and recycling (business)',
  'ESG investing vocabulary',
  'environmental compliance vocabulary',
  'sustainable supply chain vocabulary',
  'green marketing vocabulary',
  // 経済
  'macroeconomics vocabulary (GDP, inflation, recession)',
  'microeconomics vocabulary (elasticity, equilibrium)',
  'monetary policy vocabulary',
  'fiscal policy vocabulary',
  'trade economics vocabulary',
  'economic indicators and data',
  'market structure vocabulary (monopoly, oligopoly)',
  'behavioral economics vocabulary',
  'development economics vocabulary',
  'economic forecasting vocabulary',
  // 追加専門語彙
  'insurance industry vocabulary',
  'mergers and acquisitions vocabulary',
  'restructuring and turnaround vocabulary',
  'business continuity and disaster recovery',
  'customer experience vocabulary',
  'innovation and R&D vocabulary',
  'business analytics vocabulary',
  'entrepreneurship vocabulary',
  'nonprofit and social enterprise vocabulary',
  'education industry and e-learning vocabulary',
  'tourism and hospitality industry vocabulary',
  'food and beverage industry vocabulary',
  'fashion and retail industry vocabulary',
  'automotive industry vocabulary',
  'aerospace and aviation vocabulary',
  'energy sector vocabulary',
  'mining and natural resources vocabulary',
  'telecommunications vocabulary',
  'semiconductor and electronics vocabulary',
  'financial technology (fintech) vocabulary',
]

const LEVEL3_CATEGORIES = [
  'advanced legal and judicial terminology',
  'advanced financial engineering terms (derivatives, hedging, securitization)',
  'advanced corporate governance and board management',
  'advanced macroeconomic analysis vocabulary',
  'advanced mergers, acquisitions, and restructuring',
  'advanced international trade law and arbitration',
  'advanced risk management and actuarial terms',
  'advanced HR: organizational psychology, talent management',
  'advanced logistics: lean six sigma, just-in-time, kaizen',
  'advanced marketing: neuromarketing, omnichannel, CLV',
  'advanced technology: blockchain, IoT, quantum computing',
  'advanced accounting: IFRS, GAAP, forensic accounting',
  'advanced investment: private equity, hedge funds, derivatives',
  'advanced compliance: AML, KYC, GDPR, SOX',
  'advanced strategy: disruptive innovation, blue ocean, BCG matrix',
  'advanced supply chain: resilience, nearshoring, vendor risk',
  'advanced media: programmatic advertising, RTB, DSP',
  'advanced sustainability: carbon credits, scope 1-2-3 emissions',
  'advanced economics: game theory, econometrics, externalities',
  'advanced project management: earned value, critical path, PMBOK',
]

// ── Groq API呼び出し ───────────────────────────────────────────────────────────

async function callGroq(prompt) {
  const res = await fetch('https://api.groq.com/openai/v1/chat/completions', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${GROQ_API_KEY}` },
    body: JSON.stringify({
      model: 'llama-3.1-8b-instant',
      messages: [{ role: 'user', content: prompt }],
      temperature: 0.4,
      max_tokens: 2048,
    }),
  })
  if (!res.ok) {
    const retryAfter = res.headers.get('retry-after')
    const err = new Error(`HTTP ${res.status}`)
    if (retryAfter) err.retryAfter = parseInt(retryAfter, 10)
    throw err
  }
  const data = await res.json()
  return data.choices?.[0]?.message?.content ?? ''
}

async function generateBatch(level, category, count) {
  const levelLabel = level === 1 ? '~600 (elementary-intermediate)' : level === 2 ? '~730 (intermediate-upper)' : '~860 (upper-advanced)'
  const prompt = `Generate exactly ${count} English vocabulary words for TOEIC ${levelLabel} learners.

Category: "${category}"

Requirements:
- Appropriate TOEIC ${levelLabel} level only
- Base forms only (infinitive for verbs, singular for nouns)
- All ${count} words must be DIFFERENT from each other
- Include mix of verbs, nouns, adjectives, adverbs
- Japanese meaning: concise, use ・ for multiple meanings
- partOfSpeech: 動詞/名詞/形容詞/副詞/その他

Reply ONLY with JSON array (no markdown, no explanation):
[{"english":"word","meaning":"日本語訳","partOfSpeech":"品詞"},...]`

  const text = await callGroq(prompt)
  const match = text.match(/\[[\s\S]*\]/)
  if (!match) return []
  try { return JSON.parse(match[0]) } catch { return [] }
}

// ── メイン ────────────────────────────────────────────────────────────────────

async function main() {
  let results = []
  if (fs.existsSync(OUT_PATH)) {
    results = JSON.parse(fs.readFileSync(OUT_PATH, 'utf-8'))
    console.log(`既存データ読み込み: ${results.length}件`)
  }

  const existingKeys = new Set(results.map(w => `${w.level}:${w.english.toLowerCase()}`))

  const configs = [
    { level: 1, categories: LEVEL1_CATEGORIES, wordsPerBatch: 40 },
    { level: 2, categories: LEVEL2_CATEGORIES, wordsPerBatch: 40 },
    { level: 3, categories: LEVEL3_CATEGORIES, wordsPerBatch: 40 },
  ]

  for (const { level, categories, wordsPerBatch } of configs) {
    const doneCategories = new Set(
      results.filter(r => r.level === level && r._category)
             .map(r => r._category)
    )

    console.log(`\n── Level ${level} ──`)
    for (let i = 0; i < categories.length; i++) {
      const category = categories[i]
      if (doneCategories.has(category)) {
        console.log(`  [${i+1}/${categories.length}] スキップ: ${category.slice(0, 50)}`)
        continue
      }

      console.log(`  [${i+1}/${categories.length}] ${category.slice(0, 60)}`)
      let retries = 0
      const MAX_RETRIES = 4
      while (retries <= MAX_RETRIES) {
        try {
          const words = await generateBatch(level, category, wordsPerBatch)
          let added = 0
          for (const w of words) {
            if (!w.english || !w.meaning) continue
            const eng = w.english.toLowerCase().trim()
            const key = `${level}:${eng}`
            if (existingKeys.has(key)) continue
            existingKeys.add(key)
            results.push({ level, english: eng, meaning: w.meaning.trim(), partOfSpeech: w.partOfSpeech ?? 'その他', _category: category })
            added++
          }
          const levelTotal = results.filter(r => r.level === level).length
          console.log(`    → +${added} 語 (Level${level}合計: ${levelTotal})`)
          fs.writeFileSync(OUT_PATH, JSON.stringify(results, null, 2), 'utf-8')
          await new Promise(r => setTimeout(r, DELAY_MS))
          break // 成功したらループを抜ける
        } catch (e) {
          retries++
          // retry-afterヘッダーがあればその値を使用、なければ指数バックオフ
          const wait = e.retryAfter ? e.retryAfter * 1000 : DELAY_MS * Math.pow(2, retries)
          console.error(`    エラー: ${e.message} (リトライ ${retries}/${MAX_RETRIES}, ${Math.round(wait/1000)}秒待機)`)
          if (retries > MAX_RETRIES) {
            console.log(`    → スキップ (${MAX_RETRIES}回失敗)`)
            break
          }
          await new Promise(r => setTimeout(r, wait))
        }
      }
    }
  }

  const l1 = results.filter(r => r.level === 1).length
  const l2 = results.filter(r => r.level === 2).length
  const l3 = results.filter(r => r.level === 3).length
  console.log(`\n✅ 完了: Level1=${l1} / Level2=${l2} / Level3=${l3} / 合計=${results.length}`)
}

main().catch(console.error)
