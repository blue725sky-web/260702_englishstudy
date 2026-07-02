import { Shuffle, BookOpenCheck } from 'lucide-react'
import { tokenize } from '../../utils/tokenizer'
import { ALL_TOPICS, type ReadingText } from '../../data/texts'
import type { ParsedToken } from '../../types'

interface Props {
  selectedTopic: string
  current: ReadingText
  onTopicChange: (topic: string) => void
  onGenerate: () => void
  onStartReading: (tokens: ParsedToken[], text: string) => void
}

const TOPIC_LABELS: Record<string, string> = {
  business:    '💼 Business',
  travel:      '✈️ Travel',
  daily:       '🌅 Daily Life',
  technology:  '💻 Technology',
  health:      '🏥 Health',
  environment: '🌿 Environment',
}

export default function InputScreen({ selectedTopic, current, onTopicChange, onGenerate, onStartReading }: Props) {
  const handleStart = () => {
    onStartReading(tokenize(current.english), current.english)
  }

  return (
    <div className="flex flex-col gap-4 p-4 pt-6">

      <div>
        <h1 className="text-2xl font-bold text-en-blue">E-Reader</h1>
        <p className="text-sm text-gray-400 mt-1">英語テキストで語彙を増やそう</p>
      </div>

      <div>
        <p className="text-xs text-gray-500 mb-2">テーマを選ぶ</p>
        <div className="flex flex-wrap gap-2">
          <TopicChip
            label="🔀 All"
            active={selectedTopic === 'all'}
            onClick={() => onTopicChange('all')}
          />
          {ALL_TOPICS.map(topic => (
            <TopicChip
              key={topic}
              label={TOPIC_LABELS[topic] ?? topic}
              active={selectedTopic === topic}
              onClick={() => onTopicChange(topic)}
            />
          ))}
        </div>
      </div>

      <div className="rounded-2xl bg-surface-2 border border-white/10 p-4 flex flex-col gap-3">
        <div className="flex items-center gap-2">
          <span className="text-lg">{current.topicEmoji}</span>
          <span className="text-xs px-2 py-0.5 rounded-full bg-white/10 text-gray-300">
            {TOPIC_LABELS[current.topic] ?? current.topic}
          </span>
        </div>
        <p className="text-gray-100 text-base leading-relaxed line-clamp-5">
          {current.english}
        </p>
        <p className="text-right text-xs text-gray-600">{current.english.split(/\s+/).length} words</p>
      </div>

      <button
        onClick={onGenerate}
        className="w-full py-3 rounded-xl border border-white/20 text-gray-200 font-medium
                   hover:bg-white/5 active:scale-95 transition-all flex items-center justify-center gap-2"
      >
        <Shuffle size={18} />
        別の文章に切り替える
      </button>

      <button
        onClick={handleStart}
        className="w-full py-4 rounded-xl bg-en-blue text-white font-semibold text-lg
                   hover:opacity-90 active:scale-95 transition-all flex items-center justify-center gap-2"
      >
        <BookOpenCheck size={22} />
        読み始める
      </button>

    </div>
  )
}

function TopicChip({ label, active, onClick }: {
  label: string
  active: boolean
  onClick: () => void
}) {
  return (
    <button
      onClick={onClick}
      className={`px-3 py-1.5 rounded-full text-sm font-medium transition-colors
        ${active
          ? 'bg-en-blue text-white'
          : 'bg-surface-2 border border-white/15 text-gray-400 hover:text-gray-200'
        }`}
    >
      {label}
    </button>
  )
}
