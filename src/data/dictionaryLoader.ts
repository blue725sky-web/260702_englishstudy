import type { DictEntry } from '../types'

type DictMap = Record<string, DictEntry>

const cache = new Map<number, DictMap>()
const loading = new Map<number, Promise<DictMap>>()

export async function getDictionary(level: number): Promise<DictMap> {
  if (cache.has(level)) return cache.get(level)!
  if (loading.has(level)) return loading.get(level)!

  const promise = fetch(`/dict/level${level}.json`)
    .then(r => r.json() as Promise<DictMap>)
    .then(data => { cache.set(level, data); loading.delete(level); return data })
    .catch(() => {
      loading.delete(level)
      return {} as DictMap
    })

  loading.set(level, promise)
  return promise
}

export function getCachedDictionary(level: number): DictMap {
  return cache.get(level) ?? {}
}

export function lookupWord(level: number, candidates: string[]): DictEntry | undefined {
  const dict = getCachedDictionary(level)
  for (const c of candidates) {
    if (dict[c]) return dict[c]
  }
  return undefined
}
