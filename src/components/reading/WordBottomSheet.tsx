import { useEffect, useRef, useState } from 'react'
import { Bookmark, BookmarkCheck, X } from 'lucide-react'
import type { ParsedToken } from '../../types'

export interface WordDetail {
  token: ParsedToken
  baseForm: string
  meaning: string
  partOfSpeech: string
  contextSentence: string
  isAiGenerated: boolean
  isSaved: boolean
  toeicLevel: number | null
}

interface Props {
  detail: WordDetail | null
  loading: boolean
  onMeaningChange: (v: string) => void
  onSave: () => void
  onClose: () => void
}

export default function WordBottomSheet({ detail, loading, onMeaningChange, onSave, onClose }: Props) {
  const isOpen = loading || detail !== null
  const [editMeaning, setEditMeaning] = useState('')
  const prevBaseForm = useRef('')

  useEffect(() => {
    if (detail && detail.baseForm !== prevBaseForm.current) {
      setEditMeaning(detail.meaning)
      prevBaseForm.current = detail.baseForm
    }
  }, [detail])

  const handleMeaningChange = (v: string) => {
    setEditMeaning(v)
    onMeaningChange(v)
  }

  return (
    <>
      <div
        className={`sheet-backdrop fixed inset-0 bg-black/60 z-40 ${isOpen ? 'open' : ''}`}
        onClick={onClose}
      />

      <div
        className={`sheet-panel ${isOpen ? 'open' : ''} fixed bottom-0 left-0 right-0 max-w-lg mx-auto
                    bg-surface-2 rounded-t-2xl z-50`}
        style={{ paddingBottom: 'env(safe-area-inset-bottom, 12px)' }}
      >
        <div className="flex justify-center pt-3 pb-1">
          <div className="w-10 h-1 rounded-full bg-white/20" />
        </div>

        {loading ? (
          <div className="flex flex-col items-center gap-3 py-12">
            <div className="w-8 h-8 rounded-full border-2 border-en-blue/30 border-t-en-blue animate-spin" />
            <p className="text-sm text-gray-400">AIが意味を検索中…</p>
          </div>
        ) : detail ? (
          <div className="flex flex-col gap-4 px-5 pt-2 pb-4">
            <div className="flex items-start justify-between">
              <div className="flex items-center gap-2 flex-wrap">
                <span className="text-3xl font-bold text-white">{detail.baseForm}</span>
                <span className="px-2 py-0.5 rounded-full bg-white/10 text-xs text-gray-300">
                  {detail.partOfSpeech}
                </span>
                <ToeicBadge level={detail.toeicLevel} />
                {detail.isAiGenerated && (
                  <span className="flex items-center gap-1 px-2.5 py-1 rounded-full
                                   bg-amber-500/25 border border-amber-400/50 text-xs text-amber-300 font-medium">
                    🤖 辞書未収録
                  </span>
                )}
              </div>
              <button onClick={onClose} className="text-gray-500 hover:text-gray-300 ml-2 mt-0.5">
                <X size={20} />
              </button>
            </div>

            <div className="flex flex-col gap-1">
              <label className="text-xs text-gray-500">意味（編集可能）</label>
              <input
                className="w-full px-3 py-2.5 rounded-xl bg-surface-3 border border-white/10
                           text-white text-base focus:border-en-blue/60 focus:outline-none"
                value={editMeaning}
                placeholder="日本語訳を入力して単語帳に登録できます"
                onChange={e => handleMeaningChange(e.target.value)}
              />
            </div>

            {detail.contextSentence && (
              <div className="flex flex-col gap-1">
                <label className="text-xs text-gray-500">コンテキスト</label>
                <div className="px-3 py-2.5 rounded-xl bg-surface text-gray-300 text-sm leading-relaxed">
                  {detail.contextSentence}
                </div>
              </div>
            )}

            <button
              onClick={onSave}
              className={`w-full py-3.5 rounded-xl font-semibold flex items-center justify-center gap-2 transition-colors
                ${detail.isSaved
                  ? 'bg-green-700/40 text-green-300 border border-green-600/30'
                  : 'bg-en-blue text-white hover:opacity-90 active:scale-95'
                }`}
            >
              {detail.isSaved
                ? <><BookmarkCheck size={18} /> 登録済み（更新する）</>
                : <><Bookmark size={18} /> 単語帳に登録する</>
              }
            </button>
          </div>
        ) : null}
      </div>
    </>
  )
}

function ToeicBadge({ level }: { level: number | null }) {
  if (level === null) return (
    <span className="px-2 py-0.5 rounded-full bg-white/8 text-[10px] text-gray-500">
      その他
    </span>
  )
  if (level === 1) return (
    <span className="px-2.5 py-0.5 rounded-full bg-sky-500/20 border border-sky-400/30 text-[10px] text-sky-400">
      TOEIC ~600
    </span>
  )
  if (level === 2) return (
    <span className="px-2.5 py-0.5 rounded-full bg-blue-500/25 border border-blue-400/40 text-[10px] text-blue-300 font-medium">
      TOEIC ~730
    </span>
  )
  return (
    <span className="px-2.5 py-0.5 rounded-full bg-purple-500/20 border border-purple-400/30 text-[10px] text-purple-300">
      TOEIC ~860
    </span>
  )
}
