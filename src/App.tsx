import { useState, useMemo, useEffect } from 'react'
import type { ParsedToken } from './types'
import { WordsProvider, useWords } from './contexts/WordsContext'
import { VersionProvider, useVersion } from './contexts/VersionContext'
import BottomNav from './components/BottomNav'
import InputScreen from './components/reading/InputScreen'
import ReadingScreen from './components/reading/ReadingScreen'
import FlashcardScreen from './components/flashcard/FlashcardScreen'
import WordListScreen from './components/wordlist/WordListScreen'
import PwaUpdatePrompt from './components/PwaUpdatePrompt'
import AuthButton from './components/AuthButton'
import VersionSelector from './components/VersionSelector'
import { getNextText, type ReadingText } from './data/texts'
import { getDictionary, getCachedDictionary } from './data/dictionaryLoader'
import { tokenize } from './utils/tokenizer'

export type Tab = 'reading' | 'flashcard' | 'wordlist'

function AppInner() {
  const [activeTab, setActiveTab] = useState<Tab>('reading')
  const [tokens, setTokens]       = useState<ParsedToken[]>([])
  const [fullText, setFullText]   = useState('')
  const [selectedTopic, setSelectedTopic] = useState('all')
  const [current, setCurrent]     = useState<ReadingText>(() => getNextText('all'))

  const { seenBaseforms, words, user, syncStatus, signOut } = useWords()
  const { version } = useVersion()

  // レベル変更時に辞書をプリフェッチ
  useEffect(() => { getDictionary(version) }, [version])

  const targetWords = useMemo((): Set<string> => {
    const dict = getCachedDictionary(version)
    const masteredSet = new Set(words.filter(w => w.status === 'MASTERED').map(w => w.baseForm))
    const targets = new Set<string>()
    for (const [key, entry] of Object.entries(dict)) {
      if (entry.toeicLevel !== version) continue
      if (!seenBaseforms.has(key) || !masteredSet.has(key)) targets.add(key)
    }
    return targets
  }, [words, seenBaseforms, version])

  const handleStartReading = (t: ParsedToken[], text: string) => {
    setTokens(t); setFullText(text)
  }
  const handleBack = () => { setTokens([]); setFullText('') }
  const handleNext = () => {
    const next = getNextText(selectedTopic, targetWords)
    setCurrent(next)
    setTokens(tokenize(next.english))
    setFullText(next.english)
  }

  return (
    <div className="flex flex-col h-full max-w-lg mx-auto relative">
      <header className="flex items-center justify-between px-4 py-2 border-b border-white/5 shrink-0">
        <span className="text-sm font-bold text-en-blue tracking-wide">E-Reader</span>
        <VersionSelector />
        <AuthButton user={user} syncStatus={syncStatus} onSignOut={signOut} />
      </header>
      <main className="flex-1 overflow-y-auto pb-16">
        {activeTab === 'reading' && (
          tokens.length === 0
            ? <InputScreen
                selectedTopic={selectedTopic}
                current={current}
                onTopicChange={topic => {
                  setSelectedTopic(topic)
                  setCurrent(getNextText(topic, targetWords))
                }}
                onGenerate={() => setCurrent(getNextText(selectedTopic, targetWords))}
                onStartReading={handleStartReading}
              />
            : <ReadingScreen tokens={tokens} fullText={fullText} onBack={handleBack} onNext={handleNext} />
        )}
        {activeTab === 'flashcard' && <FlashcardScreen />}
        {activeTab === 'wordlist'  && <WordListScreen onGoToFlashcard={() => setActiveTab('flashcard')} />}
      </main>
      <BottomNav active={activeTab} onChange={setActiveTab} />
    </div>
  )
}

export default function App() {
  return (
    <VersionProvider>
      <WordsProvider>
        <AppInner />
        <PwaUpdatePrompt />
      </WordsProvider>
    </VersionProvider>
  )
}
