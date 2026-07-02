/**
 * toeic_words_raw.json → public/dict/level{1,2,3}.json を生成
 * 実行: node scripts/buildDictionary.mjs
 */
import fs from 'fs'
import path from 'path'
import { fileURLToPath } from 'url'

const __dirname = path.dirname(fileURLToPath(import.meta.url))
const ROOT = path.join(__dirname, '..')
const IN_PATH    = path.join(ROOT, 'data/vocab/toeic_words_raw.json')
const OUT_DIR    = path.join(ROOT, 'public/dict')

fs.mkdirSync(OUT_DIR, { recursive: true })

const words = JSON.parse(fs.readFileSync(IN_PATH, 'utf-8'))

for (const level of [1, 2, 3]) {
  const seen = new Set()
  const entries = {}
  for (const w of words.filter(w => w.level === level)) {
    const key = w.english.toLowerCase()
    if (seen.has(key)) continue
    seen.add(key)
    entries[key] = {
      baseForm:    w.english,
      meaning:     w.meaning,
      partOfSpeech: w.partOfSpeech,
      toeicLevel:  level,
    }
  }
  const outPath = path.join(OUT_DIR, `level${level}.json`)
  fs.writeFileSync(outPath, JSON.stringify(entries), 'utf-8')
  const kb = (fs.statSync(outPath).size / 1024).toFixed(1)
  console.log(`level${level}.json: ${Object.keys(entries).length}語 / ${kb}KB`)
}

console.log('✅ public/dict/ を更新しました')
