import { BookOpen, Layers, BookMarked } from 'lucide-react'
import type { Tab } from '../App'

interface Props {
  active: Tab
  onChange: (tab: Tab) => void
}

const tabs: { id: Tab; label: string; Icon: React.ElementType }[] = [
  { id: 'reading',   label: 'Reading',   Icon: BookOpen   },
  { id: 'flashcard', label: 'Cards',     Icon: Layers     },
  { id: 'wordlist',  label: 'Word List', Icon: BookMarked },
]

export default function BottomNav({ active, onChange }: Props) {
  return (
    <nav className="fixed bottom-0 left-0 right-0 h-16 bg-surface border-t border-white/10 flex max-w-lg mx-auto">
      {tabs.map(({ id, label, Icon }) => {
        const isActive = active === id
        return (
          <button
            key={id}
            onClick={() => onChange(id)}
            className={`flex-1 flex flex-col items-center justify-center gap-0.5 transition-colors ${
              isActive ? 'text-en-blue' : 'text-gray-500 hover:text-gray-300'
            }`}
          >
            <Icon size={20} />
            <span className="text-[10px] font-medium">{label}</span>
          </button>
        )
      })}
    </nav>
  )
}
