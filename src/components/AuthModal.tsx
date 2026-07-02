import { useState } from 'react'
import {
  signInWithEmailAndPassword,
  createUserWithEmailAndPassword,
  sendPasswordResetEmail,
} from 'firebase/auth'
import { X } from 'lucide-react'
import { auth } from '../lib/firebase'

type Mode = 'login' | 'signup' | 'reset'

const ERROR_MESSAGES: Record<string, string> = {
  'auth/invalid-credential':   'メールアドレスまたはパスワードが正しくありません',
  'auth/user-not-found':       'メールアドレスまたはパスワードが正しくありません',
  'auth/wrong-password':       'メールアドレスまたはパスワードが正しくありません',
  'auth/email-already-in-use': 'このメールアドレスは既に登録されています',
  'auth/weak-password':        'パスワードは6文字以上にしてください',
  'auth/invalid-email':        'メールアドレスの形式が正しくありません',
  'auth/too-many-requests':    'しばらく時間をおいてから再試行してください',
}

export default function AuthModal({ onClose }: { onClose: () => void }) {
  const [mode, setMode]         = useState<Mode>('login')
  const [email, setEmail]       = useState('')
  const [password, setPassword] = useState('')
  const [error, setError]       = useState('')
  const [message, setMessage]   = useState('')
  const [loading, setLoading]   = useState(false)

  const reset = (next: Mode) => { setMode(next); setError(''); setMessage('') }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setError('')
    setMessage('')
    setLoading(true)
    try {
      if (mode === 'login') {
        await signInWithEmailAndPassword(auth, email, password)
        onClose()
      } else if (mode === 'signup') {
        await createUserWithEmailAndPassword(auth, email, password)
        onClose()
      } else {
        await sendPasswordResetEmail(auth, email)
        setMessage('リセットメールを送信しました。メールをご確認ください。')
      }
    } catch (err: unknown) {
      const code = (err as { code?: string }).code ?? ''
      setError(ERROR_MESSAGES[code] ?? 'エラーが発生しました。もう一度お試しください。')
    } finally {
      setLoading(false)
    }
  }

  const title = mode === 'login' ? 'ログイン' : mode === 'signup' ? '新規登録' : 'パスワードリセット'

  return (
    <div className="fixed inset-0 bg-black/60 flex items-center justify-center z-50 p-4">
      <div className="bg-slate-900 rounded-xl w-full max-w-sm p-6 relative border border-white/10">
        <button
          onClick={onClose}
          className="absolute top-4 right-4 text-gray-500 hover:text-gray-300 transition-colors"
        >
          <X size={18} />
        </button>

        <h2 className="text-base font-bold text-white mb-5">{title}</h2>

        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label className="text-xs text-gray-400 block mb-1">メールアドレス</label>
            <input
              type="email"
              value={email}
              onChange={e => setEmail(e.target.value)}
              required
              autoComplete="email"
              className="w-full bg-slate-800 text-white rounded-lg px-3 py-2.5 text-sm outline-none focus:ring-1 focus:ring-blue-500"
              placeholder="example@email.com"
            />
          </div>

          {mode !== 'reset' && (
            <div>
              <label className="text-xs text-gray-400 block mb-1">パスワード</label>
              <input
                type="password"
                value={password}
                onChange={e => setPassword(e.target.value)}
                required
                minLength={6}
                autoComplete={mode === 'signup' ? 'new-password' : 'current-password'}
                className="w-full bg-slate-800 text-white rounded-lg px-3 py-2.5 text-sm outline-none focus:ring-1 focus:ring-blue-500"
                placeholder="6文字以上"
              />
            </div>
          )}

          {error   && <p className="text-red-400 text-xs">{error}</p>}
          {message && <p className="text-green-400 text-xs">{message}</p>}

          <button
            type="submit"
            disabled={loading}
            className="w-full bg-blue-600 hover:bg-blue-500 disabled:opacity-50
                       text-white rounded-lg py-2.5 text-sm font-medium transition-colors"
          >
            {loading
              ? '処理中...'
              : mode === 'login'  ? 'ログイン'
              : mode === 'signup' ? '登録する'
              : 'リセットメールを送信'}
          </button>
        </form>

        <div className="mt-4 space-y-2 text-center">
          {mode === 'login' && (
            <>
              <button
                onClick={() => reset('reset')}
                className="text-xs text-gray-500 hover:text-gray-300 block w-full transition-colors"
              >
                パスワードを忘れた
              </button>
              <button
                onClick={() => reset('signup')}
                className="text-xs text-blue-400 hover:text-blue-300 block w-full transition-colors"
              >
                アカウントを新規作成
              </button>
            </>
          )}
          {(mode === 'signup' || mode === 'reset') && (
            <button
              onClick={() => reset('login')}
              className="text-xs text-gray-500 hover:text-gray-300 block w-full transition-colors"
            >
              ログインに戻る
            </button>
          )}
        </div>
      </div>
    </div>
  )
}
