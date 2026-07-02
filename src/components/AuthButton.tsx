import { useState } from 'react'
import { Cloud, LogIn, LogOut } from 'lucide-react'
import type { User } from 'firebase/auth'
import AuthModal from './AuthModal'

interface Props {
  user: User | null
  syncStatus: 'idle' | 'saving'
  onSignOut: () => void
}

export default function AuthButton({ user, syncStatus, onSignOut }: Props) {
  const [showModal, setShowModal] = useState(false)

  if (user) {
    return (
      <div className="flex items-center gap-2">
        <Cloud
          size={14}
          className={syncStatus === 'saving' ? 'text-blue-400 animate-pulse' : 'text-green-400'}
        />
        <span className="text-xs text-gray-400 truncate max-w-[130px]">
          {user.email}
        </span>
        <button
          onClick={onSignOut}
          title="ログアウト"
          className="text-gray-500 hover:text-gray-300 transition-colors"
        >
          <LogOut size={15} />
        </button>
      </div>
    )
  }

  return (
    <>
      <button
        onClick={() => setShowModal(true)}
        className="flex items-center gap-1.5 px-3 py-1 rounded-lg bg-white/10
                   hover:bg-white/20 text-xs text-gray-200 transition-colors"
      >
        <LogIn size={13} />
        ログイン
      </button>
      {showModal && <AuthModal onClose={() => setShowModal(false)} />}
    </>
  )
}
