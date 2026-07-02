export interface ParsedToken {
  text: string
  isWord: boolean
  baseForm?: string
}

export type WordStatus = 'ACTIVE' | 'MASTERED'

export interface WordEntry {
  id?: string
  english: string
  baseForm: string
  meaning: string
  partOfSpeech: string
  contextSentence?: string
  isAiGenerated?: boolean
  toeicLevel: number | null  // 1=600, 2=730, 3=860, null=その他
  status: WordStatus
  rightSwipeCount?: number
  updatedAt?: number
}

export interface DictEntry {
  baseForm: string
  meaning: string
  partOfSpeech: string
  toeicLevel: number | null
}
