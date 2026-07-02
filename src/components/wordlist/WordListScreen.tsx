import { useState, useMemo, useRef } from 'react'
import { Trash2, Search, X, Download, Layers, Upload, RotateCcw } from 'lucide-react'
import { useWords } from '../../contexts/WordsContext'
import { useVersion } from '../../contexts/VersionContext'
import { dictionary } from '../../data/dictionary'
import { GRADUATE_SWIPES, GRADUATE_DAYS } from '../../constants'
import { exportData, importData } from '../../data/storage'
import type { WordEntry } from '../../types'

const TOEIC_DICT_TOTALS: Record<number, number> = {
  1: Object.values(dictionary).filter(e => e.toeicLevel === 1).length,
  2: Object.values(dictionary).filter(e => e.toeicLevel === 2).length,
}

interface Props {
  onGoToFlashcard: () => void
}

type MainTab = 'active' | 'all'

export default function WordListScreen({ onGoToFlashcard }: Props) {
  const { words, updateStatus, deleteWord, seenBaseforms } = useWords()
  const { version } = useVersion()
  const [mainTab, setMainTab]   = useState<MainTab>('active')
  const [query, setQuery]       = useState('')
  const [pendingDelete, setPendingDelete] = useState<string | null>(null)
  const [restoreMsg, setRestoreMsg]       = useState<string | null>(null)
  const fileInputRef = useRef<HTMLInputElement>(null)

  const activeWords   = useMemo(() => words.filter(w => w.status === 'ACTIVE'), [words])
  const masteredWords = useMemo(() => words.filter(w => w.status === 'MASTERED'), [words])

  const handleDelete = (id: string) => {
    if (pendingDelete === id) {
      deleteWord(id)
      setPendingDelete(null)
    } else {
      setPendingDelete(id)
    }
  }

  const handleBackup = () => exportData()

  const handleRestore = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0]
    if (!file) return
    try {
      const result = await importData(file)
      setRestoreMsg(`復元完了：単語 ${result.wordsCount} 件・閲覧済み ${result.seenCount} 件`)
      setTimeout(() => window.location.reload(), 1500)
    } catch (err) {
      setRestoreMsg(err instanceof Error ? err.message : '復元に失敗しました')
    }
    e.target.value = ''
  }

  const handleExport = () => {
    const header = 'baseForm,meaning,partOfSpeech,status,rightSwipeCount,contextSentence'
    const rows = words.map(w => [
      `"${w.baseForm}"`,
      `"${w.meaning}"`,
      `"${w.partOfSpeech}"`,
      w.status,
      w.rightSwipeCount ?? 0,
      `"${(w.contextSentence ?? '').replace(/"/g, '""')}"`,
    ].join(','))
    const csv  = [header, ...rows].join('\n')
    const blob = new Blob(['﻿' + csv], { type: 'text/csv;charset=utf-8;' })
    const url  = URL.createObjectURL(blob)
    const a    = document.createElement('a')
    a.href     = url
    a.download = `ereader_words_${new Date().toISOString().slice(0,10)}.csv`
    a.click()
    URL.revokeObjectURL(url)
  }

  const q = query.trim().toLowerCase()

  const filteredActive = useMemo(() => {
    let list = activeWords
    if (q) list = list.filter(w =>
      w.baseForm.toLowerCase().includes(q) || w.meaning.toLowerCase().includes(q)
    )
    return [...list].sort((a, b) => (b.rightSwipeCount ?? 0) - (a.rightSwipeCount ?? 0))
  }, [activeWords, q])

  const filteredAll = useMemo(() => {
    let list = words
    if (q) list = list.filter(w =>
      w.baseForm.toLowerCase().includes(q) || w.meaning.toLowerCase().includes(q)
    )
    return [...list].sort((a, b) => (b.updatedAt ?? 0) - (a.updatedAt ?? 0))
  }, [words, q])

  return (
    <div className="flex flex-col h-full">
      <div className="flex border-b border-white/10">
        <TabButton label="学習中" count={activeWords.length} active={mainTab === 'active'}
          onClick={() => setMainTab('active')} />
        <TabButton label="全記録" count={words.length} active={mainTab === 'all'}
          onClick={() => setMainTab('all')} />
      </div>

      <div className="px-4 pt-3 pb-2">
        <div className="flex items-center gap-2 px-3 py-2 rounded-xl bg-surface-2 border border-white/10">
          <Search size={14} className="text-gray-500 shrink-0" />
          <input
            type="text"
            placeholder="英語・日本語で検索"
            value={query}
            onChange={e => setQuery(e.target.value)}
            className="flex-1 bg-transparent text-sm text-gray-100 placeholder:text-gray-600 focus:outline-none"
          />
          {query && (
            <button onClick={() => setQuery('')} className="text-gray-500 hover:text-gray-300">
              <X size={13} />
            </button>
          )}
        </div>
      </div>

      {mainTab === 'active' ? (
        <ActivePanel
          words={filteredActive}
          allActive={activeWords}
          mastered={masteredWords}
          seenBaseforms={seenBaseforms}
          version={version}
          onGoToFlashcard={onGoToFlashcard}
          onDelete={handleDelete}
          pendingDelete={pendingDelete}
          onBlurDelete={() => setPendingDelete(null)}
        />
      ) : (
        <>
          <AllPanel
            words={filteredAll}
            onToggleStatus={(id, cur) => updateStatus(id, cur === 'ACTIVE' ? 'MASTERED' : 'ACTIVE')}
            onDelete={handleDelete}
            onExport={handleExport}
            onBackup={handleBackup}
            onRestoreClick={() => fileInputRef.current?.click()}
            pendingDelete={pendingDelete}
            onBlurDelete={() => setPendingDelete(null)}
          />
          <input
            ref={fileInputRef}
            type="file"
            accept="application/json"
            className="hidden"
            onChange={handleRestore}
          />
          {restoreMsg && (
            <div className="fixed bottom-20 left-1/2 -translate-x-1/2 px-4 py-2 rounded-xl
                            bg-surface-2 border border-white/20 text-sm text-gray-200 shadow-lg z-50">
              {restoreMsg}
            </div>
          )}
        </>
      )}
    </div>
  )
}

function ActivePanel({ words, allActive, mastered, seenBaseforms, version, onGoToFlashcard, onDelete, pendingDelete, onBlurDelete }: {
  words: WordEntry[]
  allActive: WordEntry[]
  mastered: WordEntry[]
  seenBaseforms: Set<string>
  version: number
  onGoToFlashcard: () => void
  onDelete: (id: string) => void
  pendingDelete: string | null
  onBlurDelete: () => void
}) {
  const registeredBaseforms = new Set([...allActive, ...mastered].map(w => w.baseForm))
  const targetLevel = version as 1 | 2

  const tMastered  = mastered.filter(w => w.toeicLevel === targetLevel).length
  const tActive    = allActive.filter(w => w.toeicLevel === targetLevel).length
  const tSeenOnly  = [...seenBaseforms].filter(bf => {
    const entry = dictionary[bf]
    return entry?.toeicLevel === targetLevel && !registeredBaseforms.has(bf)
  }).length
  const total       = TOEIC_DICT_TOTALS[targetLevel] ?? 0
  const pctMastered = total > 0 ? (tMastered / total * 100) : 0
  const pctActive   = total > 0 ? (tActive   / total * 100) : 0
  const pctSeenOnly = total > 0 ? (tSeenOnly  / total * 100) : 0
  const nearGrad    = allActive.filter(w => (w.rightSwipeCount ?? 0) >= GRADUATE_SWIPES).length

  const levelLabel = version === 1 ? 'TOEIC ~600' : 'TOEIC ~730'

  return (
    <div className="flex-1 overflow-y-auto">
      <div className="px-4 py-3 space-y-3">
        <div>
          <div className="flex justify-between items-baseline mb-1.5">
            <span className="text-xs text-blue-300/80 font-medium">{levelLabel} 学習進捗</span>
            <span className="text-[11px] text-gray-500">全 {total} 語</span>
          </div>

          <div className="h-3 rounded-full bg-white/8 overflow-hidden flex">
            <div className="h-full bg-green-500 transition-all" style={{ width: `${pctMastered}%` }} />
            <div className="h-full bg-blue-500 transition-all"  style={{ width: `${pctActive}%` }} />
            <div className="h-full bg-cyan-500/70 transition-all" style={{ width: `${pctSeenOnly}%` }} />
          </div>

          <div className="flex flex-wrap gap-x-3 gap-y-1 mt-2">
            <LegendItem color="bg-green-500"    label="習得済み"    count={tMastered} total={total} />
            <LegendItem color="bg-blue-500"     label="学習中"      count={tActive}   total={total} />
            <LegendItem color="bg-cyan-500/70"  label="読書で遭遇"  count={tSeenOnly} total={total} />
            <LegendItem color="bg-white/15"     label="未遭遇"      count={total - tMastered - tActive - tSeenOnly} total={total} />
          </div>

          {nearGrad > 0 && (
            <p className="text-xs text-amber-400 mt-2">🔥 あと {GRADUATE_DAYS} 日で習得できる単語が {nearGrad} 語あります</p>
          )}
        </div>

        {allActive.length > 0 && (
          <button
            onClick={onGoToFlashcard}
            className="w-full flex items-center justify-center gap-2 py-2.5 rounded-xl
                       bg-en-blue/90 hover:bg-en-blue text-white font-medium text-sm
                       active:scale-95 transition-all"
          >
            <Layers size={16} />
            復習を始める（{allActive.length} 語）
          </button>
        )}
      </div>

      <div className="px-4 pb-4 space-y-2">
        {words.length === 0 ? (
          <EmptyPlaceholder hasWords={allActive.length > 0} />
        ) : (
          words.map(word => (
            <ActiveWordCard
              key={word.id}
              word={word}
              onDelete={onDelete}
              pendingDelete={pendingDelete}
              onBlur={onBlurDelete}
            />
          ))
        )}
      </div>
    </div>
  )
}

function ActiveWordCard({ word, onDelete, pendingDelete, onBlur }: {
  word: WordEntry
  onDelete: (id: string) => void
  pendingDelete: string | null
  onBlur: () => void
}) {
  const count      = word.rightSwipeCount ?? 0
  const firstAt    = word.updatedAt ?? 0
  const daysElapsed = firstAt > 0 ? Math.floor((Date.now() - firstAt) / (1000 * 60 * 60 * 24)) : 0
  const daysNeeded  = Math.max(0, GRADUATE_DAYS - daysElapsed)
  const swipesLeft  = Math.max(0, GRADUATE_SWIPES - count)

  return (
    <div className="flex items-center gap-3 px-4 py-3 rounded-xl bg-surface-2 border border-white/8">
      <div className="flex-1 min-w-0">
        <div className="flex items-baseline gap-2 flex-wrap">
          <span className="text-base font-bold text-white">{word.baseForm}</span>
          <span className="text-xs text-gray-500">{word.partOfSpeech}</span>
          {word.isAiGenerated && (
            <span className="text-[10px] px-1.5 py-0.5 rounded-full bg-amber-500/20 text-amber-400">AI</span>
          )}
        </div>
        <p className="text-sm text-gray-300 truncate">{word.meaning}</p>

        <div className="flex items-center gap-2 mt-1.5">
          <SwipeDots count={count} total={GRADUATE_SWIPES} />
          <span className="text-[10px] text-gray-600">
            {swipesLeft > 0
              ? `あと ${swipesLeft} 回`
              : daysNeeded > 0
                ? `あと ${daysNeeded} 日`
                : '習得条件達成！'
            }
          </span>
        </div>

        {word.contextSentence && (
          <p className="text-xs text-gray-600 truncate mt-0.5">{word.contextSentence}</p>
        )}
      </div>

      <button
        onClick={() => onDelete(word.id!)}
        onBlur={onBlur}
        className={`shrink-0 p-1.5 rounded transition-colors ${
          pendingDelete === word.id
            ? 'text-red-400 bg-red-400/20'
            : 'text-gray-600 hover:text-red-400'
        }`}
        title={pendingDelete === word.id ? 'もう一度タップで削除' : '削除'}
      >
        <Trash2 size={14} />
      </button>
    </div>
  )
}

function AllPanel({ words, onToggleStatus, onDelete, onExport, onBackup, onRestoreClick, pendingDelete, onBlurDelete }: {
  words: WordEntry[]
  onToggleStatus: (id: string, cur: WordEntry['status']) => void
  onDelete: (id: string) => void
  onExport: () => void
  onBackup: () => void
  onRestoreClick: () => void
  pendingDelete: string | null
  onBlurDelete: () => void
}) {
  return (
    <div className="flex-1 overflow-y-auto">
      <div className="px-4 py-3 flex flex-wrap gap-2">
        <button
          onClick={onBackup}
          className="flex items-center gap-2 px-3 py-2 rounded-lg bg-blue-500/20 border border-blue-400/30
                     text-sm text-blue-300 hover:bg-blue-500/30 transition-colors"
        >
          <Download size={14} />
          バックアップ
        </button>
        <button
          onClick={onRestoreClick}
          className="flex items-center gap-2 px-3 py-2 rounded-lg bg-surface-2 border border-white/15
                     text-sm text-gray-300 hover:text-white hover:border-white/30 transition-colors"
        >
          <RotateCcw size={14} />
          復元
        </button>
        <button
          onClick={onExport}
          className="flex items-center gap-2 px-3 py-2 rounded-lg bg-surface-2 border border-white/15
                     text-sm text-gray-400 hover:text-gray-200 hover:border-white/30 transition-colors"
        >
          <Upload size={14} />
          CSV出力
        </button>
      </div>

      <div className="px-4 pb-4 space-y-2">
        {words.length === 0 ? (
          <EmptyPlaceholder hasWords={false} />
        ) : (
          words.map(word => (
            <AllWordCard
              key={word.id}
              word={word}
              onToggleStatus={onToggleStatus}
              onDelete={onDelete}
              pendingDelete={pendingDelete}
              onBlur={onBlurDelete}
            />
          ))
        )}
      </div>
    </div>
  )
}

function AllWordCard({ word, onToggleStatus, onDelete, pendingDelete, onBlur }: {
  word: WordEntry
  onToggleStatus: (id: string, cur: WordEntry['status']) => void
  onDelete: (id: string) => void
  pendingDelete: string | null
  onBlur: () => void
}) {
  const count    = word.rightSwipeCount ?? 0
  const mastered = word.status === 'MASTERED'

  return (
    <div className="flex items-start gap-3 px-4 py-3 rounded-xl bg-surface-2 border border-white/8">
      <div className="flex-1 min-w-0">
        <div className="flex items-center gap-2 flex-wrap">
          <span className="text-base font-bold text-white">{word.baseForm}</span>
          <span className="text-xs text-gray-500">{word.partOfSpeech}</span>
          <span className={`text-[10px] px-1.5 py-0.5 rounded-full font-medium ${
            mastered
              ? 'bg-green-400/15 text-green-400'
              : 'bg-yellow-400/15 text-yellow-400'
          }`}>
            {mastered ? '習得済み' : '学習中'}
          </span>
        </div>
        <p className="text-sm text-gray-300 truncate">{word.meaning}</p>
        <div className="flex items-center gap-3 mt-1 text-[11px] text-gray-600 flex-wrap">
          <span>右スワイプ: {count}/{GRADUATE_SWIPES} 回</span>
          {word.toeicLevel === 1 && <span className="text-sky-400/70">TOEIC ~600</span>}
          {word.toeicLevel === 2 && <span className="text-blue-400/70">TOEIC ~730</span>}
          {word.toeicLevel === 3 && <span className="text-purple-400/70">TOEIC ~860</span>}
          {word.isAiGenerated && <span className="text-amber-500/70">辞書外</span>}
        </div>
        {word.contextSentence && (
          <p className="text-xs text-gray-600 truncate mt-0.5">{word.contextSentence}</p>
        )}
      </div>

      <div className="flex flex-col items-end gap-1 shrink-0">
        <button
          onClick={() => onToggleStatus(word.id!, word.status)}
          className={`text-[10px] px-2 py-1 rounded-lg border transition-colors ${
            mastered
              ? 'border-green-400/30 text-green-400 hover:bg-green-400/10'
              : 'border-white/15 text-gray-500 hover:text-gray-300'
          }`}
        >
          {mastered ? '戻す' : '習得'}
        </button>
        <button
          onClick={() => onDelete(word.id!)}
          onBlur={onBlur}
          className={`p-1 rounded transition-colors ${
            pendingDelete === word.id
              ? 'text-red-400 bg-red-400/20'
              : 'text-gray-700 hover:text-red-400'
          }`}
          title={pendingDelete === word.id ? 'もう一度タップで削除' : '削除'}
        >
          <Trash2 size={13} />
        </button>
      </div>
    </div>
  )
}

function LegendItem({ color, label, count, total }: {
  color: string; label: string; count: number; total: number
}) {
  const pct = total > 0 ? Math.round(count / total * 100) : 0
  return (
    <div className="flex items-center gap-1.5 text-[11px] text-gray-400">
      <span className={`w-2.5 h-2.5 rounded-sm ${color}`} />
      <span>{label}</span>
      <span className="text-gray-600">{count}語 ({pct}%)</span>
    </div>
  )
}

function TabButton({ label, count, active, onClick }: {
  label: string; count: number; active: boolean; onClick: () => void
}) {
  return (
    <button
      onClick={onClick}
      className={`flex-1 py-3 text-sm font-medium transition-colors relative ${
        active ? 'text-white' : 'text-gray-500 hover:text-gray-300'
      }`}
    >
      {label}
      <span className={`ml-1.5 text-xs px-1.5 py-0.5 rounded-full ${
        active ? 'bg-en-blue/30 text-en-blue' : 'bg-white/8 text-gray-600'
      }`}>
        {count}
      </span>
      {active && (
        <span className="absolute bottom-0 left-0 right-0 h-0.5 bg-en-blue rounded-t" />
      )}
    </button>
  )
}

function SwipeDots({ count, total }: { count: number; total: number }) {
  return (
    <div className="flex gap-1">
      {Array.from({ length: total }).map((_, i) => (
        <span
          key={i}
          className={`w-2 h-2 rounded-full ${i < count ? 'bg-green-400' : 'bg-white/15'}`}
        />
      ))}
    </div>
  )
}

function EmptyPlaceholder({ hasWords }: { hasWords: boolean }) {
  return (
    <div className="flex flex-col items-center justify-center py-20 gap-3 text-gray-600">
      <span className="text-4xl">📭</span>
      <p className="text-sm text-center">
        {hasWords ? 'この条件の単語はありません' : 'Readingで単語をタップして登録しましょう'}
      </p>
    </div>
  )
}
