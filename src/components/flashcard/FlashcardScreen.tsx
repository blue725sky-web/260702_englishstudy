import { useState, useRef, useCallback } from 'react'
import { RotateCcw } from 'lucide-react'
import type { WordEntry } from '../../types'
import { useWords } from '../../contexts/WordsContext'
import { GRADUATE_SWIPES, GRADUATE_DAYS } from '../../constants'

const SWIPE_THRESHOLD = 110

export default function FlashcardScreen() {
  const { activeWords, masteredWords, recordRightSwipe, requeueWord, restoreWord, pushUndo, popUndo, undoStack } = useWords()
  const [graduatedWord, setGraduatedWord] = useState<WordEntry | null>(null)

  const handleSwipeRight = useCallback((word: WordEntry) => {
    pushUndo({ ...word })
    const graduated = recordRightSwipe(word.id!)
    if (graduated) setGraduatedWord(word)
  }, [pushUndo, recordRightSwipe])

  const handleSwipeLeft = useCallback((word: WordEntry) => {
    pushUndo({ ...word })
    requeueWord(word.id!)
  }, [pushUndo, requeueWord])

  const handleUndo = useCallback(() => {
    const prev = popUndo()
    if (prev) restoreWord(prev)
  }, [popUndo, restoreWord])

  return (
    <div className="flex flex-col h-full">
      <div className="flex items-center justify-between px-4 py-3 border-b border-white/10">
        <div>
          <h1 className="font-semibold text-white">スワイプ復習</h1>
          <p className="text-xs text-gray-500 mt-0.5">
            残り {activeWords.length} 枚　✅ 習得 {masteredWords.length} 枚
          </p>
        </div>
        {undoStack.length > 0 && (
          <button
            onClick={handleUndo}
            className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-surface-2
                       text-en-blue text-sm hover:bg-surface-3 transition-colors"
          >
            <RotateCcw size={15} /> 元に戻す
          </button>
        )}
      </div>

      {graduatedWord && (
        <GraduationToast word={graduatedWord} onClose={() => setGraduatedWord(null)} />
      )}

      <div className="flex-1 flex items-center justify-center overflow-hidden">
        {activeWords.length === 0 && masteredWords.length === 0 ? (
          <EmptyState />
        ) : activeWords.length === 0 ? (
          <AllMasteredState count={masteredWords.length} />
        ) : (
          <SwipeCard
            key={activeWords[0].id}
            word={activeWords[0]}
            onSwipeLeft={handleSwipeLeft}
            onSwipeRight={handleSwipeRight}
          />
        )}
      </div>

      {activeWords.length > 0 && (
        <p className="text-center text-[11px] text-gray-600 pb-4">
          右スワイプ {GRADUATE_SWIPES} 回 ＋ {GRADUATE_DAYS} 日間で習得
        </p>
      )}
    </div>
  )
}

function SwipeCard({ word, onSwipeLeft, onSwipeRight }: {
  word: WordEntry
  onSwipeLeft: (w: WordEntry) => void
  onSwipeRight: (w: WordEntry) => void
}) {
  const [isFlipped, setIsFlipped] = useState(false)
  const [offsetX, setOffsetX] = useState(0)
  const [phase, setPhase] = useState<'idle' | 'dragging' | 'snapping' | 'flying'>('idle')
  const startX = useRef(0)

  const rotation  = (offsetX / 40).toFixed(2)
  const rightHint = Math.min(offsetX / SWIPE_THRESHOLD, 1)
  const leftHint  = Math.min(-offsetX / SWIPE_THRESHOLD, 1)

  const swipeCount  = word.rightSwipeCount ?? 0
  const firstAt     = word.updatedAt ?? 0
  const daysElapsed = firstAt > 0 ? Math.floor((Date.now() - firstAt) / (1000 * 60 * 60 * 24)) : 0
  const daysNeeded  = Math.max(0, GRADUATE_DAYS - daysElapsed)

  const handlePointerDown = (e: React.PointerEvent) => {
    e.currentTarget.setPointerCapture(e.pointerId)
    startX.current = e.clientX
    setPhase('dragging')
  }
  const handlePointerMove = (e: React.PointerEvent) => {
    if (phase !== 'dragging') return
    setOffsetX(e.clientX - startX.current)
  }
  const handlePointerUp = (e: React.PointerEvent) => {
    if (phase !== 'dragging') return
    const dx = e.clientX - startX.current
    if (Math.abs(dx) < 6) {
      setIsFlipped(f => !f); setPhase('idle'); setOffsetX(0); return
    }
    if (dx > SWIPE_THRESHOLD) {
      setOffsetX(1200); setPhase('flying')
      setTimeout(() => { onSwipeRight(word); setOffsetX(0); setPhase('idle') }, 290)
    } else if (dx < -SWIPE_THRESHOLD) {
      setOffsetX(-1200); setPhase('flying')
      setTimeout(() => { onSwipeLeft(word); setOffsetX(0); setPhase('idle') }, 290)
    } else {
      setOffsetX(0); setPhase('snapping')
      setTimeout(() => setPhase('idle'), 350)
    }
  }

  const cardClass = phase === 'flying' ? 'card-fly' : phase === 'snapping' ? 'card-snap' : ''

  return (
    <div className="relative w-full max-w-sm px-4 select-none">
      {rightHint > 0 && (
        <div className="absolute left-6 top-1/2 -translate-y-1/2 px-4 py-2 rounded-xl
                        bg-green-500 text-white font-bold text-sm z-10" style={{ opacity: rightHint }}>
          覚えた！ ✓
        </div>
      )}
      {leftHint > 0 && (
        <div className="absolute right-6 top-1/2 -translate-y-1/2 px-4 py-2 rounded-xl
                        bg-red-500 text-white font-bold text-sm z-10" style={{ opacity: leftHint }}>
          またあとで ×
        </div>
      )}

      <div
        className={`${cardClass} cursor-grab active:cursor-grabbing`}
        style={{ transform: `translateX(${offsetX}px) rotate(${rotation}deg)` }}
        onPointerDown={handlePointerDown}
        onPointerMove={handlePointerMove}
        onPointerUp={handlePointerUp}
        onPointerCancel={handlePointerUp}
      >
        <div className="flip-container h-72">
          <div className={`flip-card w-full h-full ${isFlipped ? 'flipped' : ''}`}>
            {/* Front */}
            <div className="flip-face rounded-2xl bg-surface-2 border border-white/10
                            flex flex-col items-center justify-center gap-3 p-6">
              <span className="text-5xl font-bold text-white">{word.baseForm}</span>
              <span className="px-3 py-1 rounded-full bg-white/10 text-xs text-gray-300">
                {word.partOfSpeech}
              </span>
              <SwipeDots count={swipeCount} total={GRADUATE_SWIPES} />
              <button
                className="mt-2 px-5 py-2 rounded-xl border border-white/20 text-gray-300
                           text-sm hover:bg-white/5 transition-colors"
                onPointerDown={e => e.stopPropagation()}
                onClick={() => setIsFlipped(true)}
              >
                タップして確認
              </button>
            </div>

            {/* Back */}
            <div className="flip-back flip-face rounded-2xl bg-en-blue-dark border border-en-blue/20
                            flex flex-col items-center justify-center gap-3 p-6">
              <span className="text-sm text-en-blue/80">{word.baseForm}</span>
              <span className="text-3xl font-bold text-white text-center">{word.meaning}</span>
              {word.contextSentence && (
                <>
                  <hr className="w-full border-white/10" />
                  <p className="text-sm text-gray-300 text-center leading-relaxed">
                    {word.contextSentence}
                  </p>
                </>
              )}
              <div className="flex flex-col items-center gap-1">
                <SwipeDots count={swipeCount} total={GRADUATE_SWIPES} />
                {swipeCount >= GRADUATE_SWIPES && daysNeeded > 0 && (
                  <p className="text-xs text-gray-500">あと {daysNeeded} 日で習得</p>
                )}
                {swipeCount < GRADUATE_SWIPES && (
                  <p className="text-xs text-gray-600">あと {GRADUATE_SWIPES - swipeCount} 回 右スワイプで習得へ</p>
                )}
              </div>
              <p className="text-xs text-gray-500 mt-1">← またあとで　覚えた！ →</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

function SwipeDots({ count, total }: { count: number; total: number }) {
  return (
    <div className="flex gap-1.5">
      {Array.from({ length: total }).map((_, i) => (
        <span
          key={i}
          className={`w-2.5 h-2.5 rounded-full transition-colors ${
            i < count ? 'bg-green-400' : 'bg-white/20'
          }`}
        />
      ))}
    </div>
  )
}

function GraduationToast({ word, onClose }: { word: WordEntry; onClose: () => void }) {
  return (
    <div
      className="mx-4 my-2 px-4 py-3 rounded-xl bg-green-600/20 border border-green-500/40
                 flex items-center justify-between"
      onClick={onClose}
    >
      <div>
        <span className="text-green-300 font-semibold">🎓 {word.baseForm} 習得！</span>
        <p className="text-xs text-green-400/70 mt-0.5">右スワイプ{GRADUATE_SWIPES}回 ＋ {GRADUATE_DAYS}日間 達成</p>
      </div>
      <span className="text-green-400/50 text-sm">✕</span>
    </div>
  )
}

function EmptyState() {
  return (
    <div className="text-center px-8">
      <p className="text-4xl mb-4">📚</p>
      <p className="text-lg font-semibold text-white">単語がまだありません</p>
      <p className="text-sm text-gray-500 mt-2 leading-relaxed">
        「Reading」タブでテキストを読んで、<br />気になった単語を登録してください
      </p>
    </div>
  )
}

function AllMasteredState({ count }: { count: number }) {
  return (
    <div className="text-center px-8">
      <p className="text-5xl mb-4">🎉</p>
      <p className="text-2xl font-bold text-green-400">全 {count} 語習得！</p>
      <p className="text-sm text-gray-500 mt-2 leading-relaxed">
        すべての単語を習得しました。<br />
        Readingタブで新しい単語を追加しましょう！
      </p>
    </div>
  )
}
