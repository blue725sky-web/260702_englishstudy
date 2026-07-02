import type { WordEntry } from '../types'

const KEY      = 'ereader_words'
const SEEN_KEY = 'ereader_seen'

export function loadSeenBaseforms(): Set<string> {
  try {
    return new Set<string>(JSON.parse(localStorage.getItem(SEEN_KEY) ?? '[]'))
  } catch {
    return new Set()
  }
}

export function saveSeenBaseforms(seen: Set<string>): void {
  localStorage.setItem(SEEN_KEY, JSON.stringify([...seen]))
}

export function loadWords(): WordEntry[] {
  try {
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    const raw = JSON.parse(localStorage.getItem(KEY) ?? '[]') as any[]
    return raw.map(w => ({
      rightSwipeCount: 0,
      toeicLevel: null,
      ...w,
    })) as WordEntry[]
  } catch {
    return []
  }
}

export function saveWords(words: WordEntry[]): void {
  localStorage.setItem(KEY, JSON.stringify(words))
}

export function generateId(): string {
  return `${Date.now()}_${Math.random().toString(36).slice(2, 8)}`
}

interface BackupData {
  version: 1
  exportedAt: number
  words: WordEntry[]
  seenBaseforms: string[]
}

export function exportData(): void {
  const data: BackupData = {
    version: 1,
    exportedAt: Date.now(),
    words: loadWords(),
    seenBaseforms: [...loadSeenBaseforms()],
  }
  const blob = new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' })
  const url  = URL.createObjectURL(blob)
  const a    = document.createElement('a')
  const date = new Date().toISOString().slice(0, 10)
  a.href     = url
  a.download = `ereader_backup_${date}.json`
  a.click()
  URL.revokeObjectURL(url)
}

export function importData(file: File): Promise<{ wordsCount: number; seenCount: number }> {
  return new Promise((resolve, reject) => {
    const reader = new FileReader()
    reader.onload = (e) => {
      try {
        const data = JSON.parse(e.target?.result as string) as BackupData
        if (data.version !== 1 || !Array.isArray(data.words)) {
          reject(new Error('無効なバックアップファイルです'))
          return
        }
        saveWords(data.words)
        saveSeenBaseforms(new Set(data.seenBaseforms ?? []))
        resolve({ wordsCount: data.words.length, seenCount: (data.seenBaseforms ?? []).length })
      } catch {
        reject(new Error('ファイルの読み込みに失敗しました'))
      }
    }
    reader.onerror = () => reject(new Error('ファイルの読み込みに失敗しました'))
    reader.readAsText(file)
  })
}
