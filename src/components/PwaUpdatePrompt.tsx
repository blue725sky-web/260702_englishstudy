import { useRegisterSW } from 'virtual:pwa-register/react'

export default function PwaUpdatePrompt() {
  const { needRefresh: [needRefresh], updateServiceWorker } = useRegisterSW()

  if (!needRefresh) return null

  return (
    <div className="fixed bottom-20 left-1/2 -translate-x-1/2 z-50
                    flex items-center gap-3 px-4 py-3 rounded-xl
                    bg-blue-900/90 border border-blue-400/40 shadow-lg backdrop-blur-sm
                    text-sm text-blue-100 whitespace-nowrap">
      <span>新しいバージョンがあります</span>
      <button
        onClick={() => updateServiceWorker(true)}
        className="px-3 py-1 rounded-lg bg-blue-500 hover:bg-blue-400 text-white font-medium transition-colors"
      >
        更新
      </button>
    </div>
  )
}
