import { useState, useCallback, useEffect } from 'react'
import { ArrowLeft, ChevronRight } from 'lucide-react'
import type { ParsedToken, WordStatus } from '../../types'
import { useWords } from '../../contexts/WordsContext'
import { useVersion } from '../../contexts/VersionContext'
import { getDictionary, lookupWord } from '../../data/dictionaryLoader'
import { extractContext, getPossibleBaseForms } from '../../utils/tokenizer'
import WordBottomSheet, { type WordDetail } from './WordBottomSheet'
import { API_BASE } from '../../utils/apiBase'

interface Props {
  tokens: ParsedToken[]
  fullText: string
  onBack: () => void
  onNext: () => void
}

export default function ReadingScreen({ tokens, fullText, onBack, onNext }: Props) {
  const { statusMap, words, upsertWord, recordSeenWords } = useWords()
  const { version } = useVersion()
  const [detail, setDetail] = useState<WordDetail | null>(null)
  const [loading, setLoading] = useState(false)
  const [dictReady, setDictReady] = useState(false)

  // 辞書を事前ロード
  useEffect(() => {
    setDictReady(false)
    getDictionary(version).then(() => setDictReady(true))
  }, [version])

  // テキスト表示時に含まれるターゲット語を記録
  useEffect(() => {
    if (!dictReady) return
    const seen: string[] = []
    for (const token of tokens) {
      if (!token.isWord) continue
      const entry = lookupWord(version, getPossibleBaseForms(token.text))
      if (entry) seen.push(entry.baseForm)
    }
    if (seen.length > 0) recordSeenWords(seen)
  }, [tokens, dictReady, recordSeenWords, version])

  const handleTokenTap = useCallback(async (token: ParsedToken) => {
    setDetail(null)
    setLoading(true)
    await new Promise(r => setTimeout(r, 30))

    // 既登録チェック
    const existingWord = words.find(w =>
      w.baseForm === token.baseForm || w.baseForm === token.text.toLowerCase()
    )
    if (existingWord) {
      setDetail({
        token,
        baseForm: existingWord.baseForm,
        meaning: existingWord.meaning,
        partOfSpeech: existingWord.partOfSpeech,
        contextSentence: existingWord.contextSentence ?? '',
        isAiGenerated: existingWord.isAiGenerated ?? false,
        toeicLevel: existingWord.toeicLevel ?? null,
        isSaved: true,
      })
      setLoading(false)
      return
    }

    // 辞書検索
    const candidates = getPossibleBaseForms(token.text)
    const dict = await getDictionary(version)
    let entry = candidates.map(c => dict[c]).find(Boolean)

    // 他レベルも検索
    if (!entry) {
      for (const lv of [1, 2, 3].filter(l => l !== version)) {
        const d = await getDictionary(lv)
        entry = candidates.map(c => d[c]).find(Boolean)
        if (entry) break
      }
    }

    if (entry) {
      setDetail({
        token,
        baseForm: entry.baseForm,
        meaning: entry.meaning,
        partOfSpeech: entry.partOfSpeech,
        contextSentence: extractContext(fullText, token.text),
        isAiGenerated: false,
        toeicLevel: entry.toeicLevel ?? null,
        isSaved: false,
      })
      setLoading(false)
      return
    }

    // AI翻訳
    const context = extractContext(fullText, token.text)
    try {
      const res = await fetch(`${API_BASE}/api/translate-word`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ word: token.baseForm || token.text, context }),
      })
      const aiResult = res.ok ? await res.json() as { meaning: string; partOfSpeech: string } : null
      setDetail({
        token,
        baseForm: token.baseForm || token.text.toLowerCase(),
        meaning: aiResult?.meaning ?? '',
        partOfSpeech: aiResult?.partOfSpeech ?? '不明',
        contextSentence: context,
        isAiGenerated: true,
        toeicLevel: null,
        isSaved: false,
      })
    } catch {
      setDetail({
        token,
        baseForm: token.baseForm || token.text.toLowerCase(),
        meaning: '',
        partOfSpeech: '不明',
        contextSentence: context,
        isAiGenerated: true,
        toeicLevel: null,
        isSaved: false,
      })
    }
    setLoading(false)
  }, [words, fullText, version])

  const handleSave = useCallback(() => {
    if (!detail) return
    upsertWord({
      english: detail.token.text,
      baseForm: detail.baseForm,
      meaning: detail.meaning,
      partOfSpeech: detail.partOfSpeech,
      contextSentence: detail.contextSentence,
      isAiGenerated: detail.isAiGenerated,
      toeicLevel: detail.toeicLevel,
      status: 'ACTIVE',
    })
    setDetail(prev => prev ? { ...prev, isSaved: true } : null)
  }, [detail, upsertWord])

  const handleMeaningChange = useCallback((v: string) => {
    setDetail(prev => prev ? { ...prev, meaning: v } : null)
  }, [])

  return (
    <div className="flex flex-col h-full">
      <div className="flex items-center gap-2 px-4 py-3 border-b border-white/10">
        <button onClick={onBack} className="text-gray-400 hover:text-white transition-colors shrink-0">
          <ArrowLeft size={22} />
        </button>
        <span className="font-semibold text-white">Reading</span>
        {!dictReady && (
          <span className="text-xs text-gray-500 animate-pulse ml-2">辞書読み込み中…</span>
        )}
        <div className="ml-auto flex items-center gap-3">
          <div className="flex gap-3 text-xs">
            <span className="flex items-center gap-1">
              <span className="w-3 h-3 rounded-sm bg-yellow-400/50 inline-block" />
              <span className="text-gray-400">学習中</span>
            </span>
            <span className="flex items-center gap-1">
              <span className="w-3 h-3 rounded-sm bg-green-400/40 inline-block" />
              <span className="text-gray-400">習得済み</span>
            </span>
          </div>
          <button
            onClick={() => { setDetail(null); onNext() }}
            className="flex items-center gap-1 px-2.5 py-1.5 rounded-lg bg-white/10 hover:bg-white/20
                       text-gray-200 text-xs font-medium transition-colors shrink-0"
          >
            次の文章
            <ChevronRight size={14} />
          </button>
        </div>
      </div>

      <div className="flex-1 overflow-y-auto px-4 py-4">
        <p className="text-lg leading-[2.2rem] text-gray-100">
          {tokens.map((token, i) => {
            if (token.text === '\n') return <br key={i} />
            if (!token.isWord) return <span key={i}>{token.text}</span>

            const status: WordStatus | undefined =
              getPossibleBaseForms(token.text).map(c => statusMap[c]).find(Boolean)

            return (
              <span
                key={i}
                onClick={() => handleTokenTap(token)}
                className={[
                  'cursor-pointer rounded px-0.5 transition-colors hover:bg-blue-400/20',
                  status === 'ACTIVE'   ? 'bg-yellow-400/30' : '',
                  status === 'MASTERED' ? 'bg-green-400/25'  : '',
                ].join(' ')}
              >
                {token.text}
              </span>
            )
          })}
        </p>
      </div>

      <WordBottomSheet
        detail={detail}
        loading={loading}
        onMeaningChange={handleMeaningChange}
        onSave={handleSave}
        onClose={() => { setDetail(null); setLoading(false) }}
      />
    </div>
  )
}
