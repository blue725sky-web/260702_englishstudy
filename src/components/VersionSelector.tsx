import { useVersion, type AppVersion } from '../contexts/VersionContext'

const OPTIONS: { value: AppVersion; label: string }[] = [
  { value: 1, label: 'TOEIC ~600' },
  { value: 2, label: 'TOEIC ~730' },
  { value: 3, label: 'TOEIC ~860' },
]

export default function VersionSelector() {
  const { version, setVersion } = useVersion()

  return (
    <select
      value={version}
      onChange={e => setVersion(Number(e.target.value) as AppVersion)}
      className="text-xs bg-white/8 text-gray-300 border border-white/10 rounded-md px-2 py-1
                 focus:outline-none focus:ring-1 focus:ring-blue-500 cursor-pointer"
    >
      {OPTIONS.map(o => (
        <option key={o.value} value={o.value} className="bg-slate-900">
          {o.label}
        </option>
      ))}
    </select>
  )
}
