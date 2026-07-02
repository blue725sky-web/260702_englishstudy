import { createContext, useContext, useState, useEffect, useMemo, useCallback, useRef } from 'react'
import type { User } from 'firebase/auth'
import { onAuthStateChanged, signOut as firebaseSignOut } from 'firebase/auth'
import type { WordEntry, WordStatus } from '../types'
import { loadWords, saveWords, generateId, loadSeenBaseforms, saveSeenBaseforms } from '../data/storage'
import { loadFromFirestore, saveToFirestore } from '../lib/firestoreStorage'
import { auth } from '../lib/firebase'
import { GRADUATE_SWIPES, GRADUATE_DAYS } from '../constants'

interface WordsContextValue {
  words: WordEntry[]
  activeWords: WordEntry[]
  masteredWords: WordEntry[]
  statusMap: Record<string, WordStatus>
  seenBaseforms: Set<string>
  user: User | null
  syncStatus: 'idle' | 'saving'
  signOut: () => Promise<void>
  recordSeenWords: (baseforms: string[]) => void
  upsertWord: (word: Omit<WordEntry, 'id' | 'createdAt' | 'lastReviewedAt' | 'rightSwipeCount'> & { id?: string }) => void
  restoreWord: (word: WordEntry) => void
  updateStatus: (id: string, status: WordStatus) => void
  recordRightSwipe: (id: string) => boolean
  requeueWord: (id: string) => void
  deleteWord: (id: string) => void
  undoStack: WordEntry[]
  pushUndo: (word: WordEntry) => void
  popUndo: () => WordEntry | undefined
}

const WordsContext = createContext<WordsContextValue | null>(null)

export function WordsProvider({ children }: { children: React.ReactNode }) {
  const [words, setWords]             = useState<WordEntry[]>(loadWords)
  const [undoStack, setUndoStack]     = useState<WordEntry[]>([])
  const [seenBaseforms, setSeenBaseforms] = useState<Set<string>>(loadSeenBaseforms)
  const [user, setUser]               = useState<User | null>(null)
  const [syncStatus, setSyncStatus]   = useState<'idle' | 'saving'>('idle')

  useEffect(() => {
    const unsubscribe = onAuthStateChanged(auth, async (firebaseUser) => {
      if (firebaseUser) {
        setUser(firebaseUser)
        setSyncStatus('saving')
        try {
          const remote = await loadFromFirestore(firebaseUser.uid)
          if (remote) {
            setWords(remote.words)
            setSeenBaseforms(new Set(remote.seenBaseforms))
            saveWords(remote.words)
            saveSeenBaseforms(new Set(remote.seenBaseforms))
          } else {
            const localWords = loadWords()
            const localSeen  = loadSeenBaseforms()
            await saveToFirestore(firebaseUser.uid, localWords, [...localSeen])
          }
        } finally {
          setSyncStatus('idle')
        }
      } else {
        setUser(null)
        setSyncStatus('idle')
      }
    })
    return unsubscribe
  }, [])

  useEffect(() => { saveWords(words) }, [words])
  useEffect(() => { saveSeenBaseforms(seenBaseforms) }, [seenBaseforms])

  const saveTimerRef  = useRef<ReturnType<typeof setTimeout> | null>(null)
  const isFirstRender = useRef(true)
  useEffect(() => {
    if (isFirstRender.current) { isFirstRender.current = false; return }
    if (!user) return
    setSyncStatus('saving')
    if (saveTimerRef.current) clearTimeout(saveTimerRef.current)
    saveTimerRef.current = setTimeout(async () => {
      await saveToFirestore(user.uid, words, [...seenBaseforms])
      setSyncStatus('idle')
    }, 1500)
    return () => { if (saveTimerRef.current) clearTimeout(saveTimerRef.current) }
  }, [words, seenBaseforms, user])

  const signOut = useCallback(async () => {
    try { await firebaseSignOut(auth) } catch (e) { console.error('[Auth] sign out error:', e) }
  }, [])

  const activeWords = useMemo(
    () => words.filter(w => w.status === 'ACTIVE').sort((a, b) => (a.updatedAt ?? 0) - (b.updatedAt ?? 0)),
    [words]
  )
  const masteredWords = useMemo(
    () => words.filter(w => w.status === 'MASTERED').sort((a, b) => (b.updatedAt ?? 0) - (a.updatedAt ?? 0)),
    [words]
  )
  const statusMap = useMemo<Record<string, WordStatus>>(
    () => Object.fromEntries(words.map(w => [w.baseForm, w.status])),
    [words]
  )

  const recordSeenWords = useCallback((baseforms: string[]) => {
    if (baseforms.length === 0) return
    setSeenBaseforms(prev => {
      const next = new Set(prev)
      let changed = false
      for (const bf of baseforms) {
        if (!next.has(bf)) { next.add(bf); changed = true }
      }
      return changed ? next : prev
    })
  }, [])

  const upsertWord = useCallback(
    (input: Omit<WordEntry, 'id' | 'createdAt' | 'lastReviewedAt' | 'rightSwipeCount'> & { id?: string }) => {
      setWords(prev => {
        const idx = prev.findIndex(w => w.id === input.id || w.baseForm === input.baseForm)
        const next = [...prev]
        if (idx >= 0) {
          next[idx] = { ...next[idx], ...input, updatedAt: next[idx].updatedAt }
        } else {
          next.unshift({
            ...input,
            id: input.id ?? generateId(),
            rightSwipeCount: 0,
            updatedAt: 0,
            toeicLevel: input.toeicLevel ?? null,
          } as WordEntry)
        }
        return next
      })
    },
    []
  )

  const restoreWord = useCallback((word: WordEntry) => {
    setWords(prev => prev.map(w => w.id === word.id ? word : w))
  }, [])

  const updateStatus = useCallback((id: string, status: WordStatus) => {
    setWords(prev =>
      prev.map(w => w.id === id ? { ...w, status, updatedAt: Date.now() } : w)
    )
  }, [])

  const recordRightSwipe = useCallback((id: string): boolean => {
    let graduated = false
    setWords(prev => prev.map(w => {
      if (w.id !== id) return w
      const newCount   = (w.rightSwipeCount ?? 0) + 1
      const firstAt    = w.updatedAt || Date.now()
      const daysPassed = (Date.now() - firstAt) / (1000 * 60 * 60 * 24)
      const shouldGrad = newCount >= GRADUATE_SWIPES && daysPassed >= GRADUATE_DAYS
      if (shouldGrad) graduated = true
      return {
        ...w,
        rightSwipeCount: newCount,
        updatedAt: firstAt,
        status: shouldGrad ? 'MASTERED' : 'ACTIVE',
      }
    }))
    return graduated
  }, [])

  const requeueWord = useCallback((id: string) => {
    setWords(prev => prev.map(w => w.id === id ? { ...w, updatedAt: Date.now() } : w))
  }, [])

  const deleteWord = useCallback((id: string) => {
    setWords(prev => prev.filter(w => w.id !== id))
  }, [])

  const pushUndo = useCallback((word: WordEntry) => {
    setUndoStack(prev => [word, ...prev].slice(0, 10))
  }, [])

  const undoStackRef = useRef(undoStack)
  undoStackRef.current = undoStack

  const popUndo = useCallback((): WordEntry | undefined => {
    const top = undoStackRef.current[0]
    if (top) setUndoStack(prev => prev.slice(1))
    return top
  }, [])

  return (
    <WordsContext.Provider
      value={{
        words, activeWords, masteredWords, statusMap,
        seenBaseforms, recordSeenWords,
        user, syncStatus, signOut,
        upsertWord, restoreWord, updateStatus, recordRightSwipe, requeueWord, deleteWord,
        undoStack, pushUndo, popUndo,
      }}
    >
      {children}
    </WordsContext.Provider>
  )
}

export function useWords(): WordsContextValue {
  const ctx = useContext(WordsContext)
  if (!ctx) throw new Error('useWords must be used within WordsProvider')
  return ctx
}
