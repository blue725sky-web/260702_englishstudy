import { createContext, useContext, useState, type ReactNode } from 'react'

export type AppVersion = 1 | 2 | 3  // 1 = TOEIC~600, 2 = TOEIC~730, 3 = TOEIC~860

interface VersionContextValue {
  version: AppVersion
  setVersion: (v: AppVersion) => void
}

const VersionContext = createContext<VersionContextValue>({
  version: 1,
  setVersion: () => {},
})

export function VersionProvider({ children }: { children: ReactNode }) {
  const [version, setVersionState] = useState<AppVersion>(() => {
    const saved = localStorage.getItem('ereader_version')
    return saved === '3' ? 3 : saved === '2' ? 2 : 1
  })

  const setVersion = (v: AppVersion) => {
    localStorage.setItem('ereader_version', String(v))
    setVersionState(v)
  }

  return (
    <VersionContext.Provider value={{ version, setVersion }}>
      {children}
    </VersionContext.Provider>
  )
}

export function useVersion() {
  return useContext(VersionContext)
}
