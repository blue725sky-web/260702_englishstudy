import type { ParsedToken } from '../types'

export function tokenize(text: string): ParsedToken[] {
  const tokens: ParsedToken[] = []
  // Match words (letters + apostrophes) or non-words
  const regex = /([a-zA-Z][a-zA-Z']*)|([^a-zA-Z]+)/g
  let match: RegExpExecArray | null
  while ((match = regex.exec(text)) !== null) {
    if (match[1]) {
      tokens.push({ text: match[1], isWord: true, baseForm: getBaseForm(match[1]) })
    } else {
      const nonWord = match[2]
      // Split newlines out so ReadingScreen can render <br>
      const lines = nonWord.split('\n')
      for (let i = 0; i < lines.length; i++) {
        if (lines[i]) tokens.push({ text: lines[i], isWord: false })
        if (i < lines.length - 1) tokens.push({ text: '\n', isWord: false })
      }
    }
  }
  return tokens
}

function getBaseForm(word: string): string {
  let w = word.toLowerCase()
  if (w.endsWith("'s"))  w = w.slice(0, -2)
  if (w.endsWith("n't")) w = w.slice(0, -3)
  if (w.endsWith("'re")) w = w.slice(0, -3)
  if (w.endsWith("'ll")) w = w.slice(0, -3)
  if (w.endsWith("'ve")) w = w.slice(0, -3)
  if (w.endsWith("'d"))  w = w.slice(0, -2)
  return w
}

export function getPossibleBaseForms(word: string): string[] {
  const lower = word.toLowerCase()
  const base  = getBaseForm(word)
  const forms = new Set<string>([lower, base])

  // -ing: running→run, making→make
  if (lower.endsWith('ing') && lower.length > 5) {
    forms.add(lower.slice(0, -3))
    forms.add(lower.slice(0, -3) + 'e')
    // double consonant: running→run
    const stem = lower.slice(0, -3)
    if (stem.length > 2 && stem[stem.length - 1] === stem[stem.length - 2]) {
      forms.add(stem.slice(0, -1))
    }
  }
  // -ed: walked→walk, loved→love, stopped→stop
  if (lower.endsWith('ed') && lower.length > 4) {
    forms.add(lower.slice(0, -2))
    forms.add(lower.slice(0, -2) + 'e')
    const stem = lower.slice(0, -2)
    if (stem.length > 2 && stem[stem.length - 1] === stem[stem.length - 2]) {
      forms.add(stem.slice(0, -1))
    }
  }
  // -ies → -y: companies→company
  if (lower.endsWith('ies') && lower.length > 4) forms.add(lower.slice(0, -3) + 'y')
  // -es → base: watches→watch
  if (lower.endsWith('es') && lower.length > 4) forms.add(lower.slice(0, -2))
  // -s → base: runs→run
  if (lower.endsWith('s') && !lower.endsWith('ss') && lower.length > 3) forms.add(lower.slice(0, -1))
  // -er/-est: faster→fast
  if (lower.endsWith('er') && lower.length > 4)  forms.add(lower.slice(0, -2))
  if (lower.endsWith('est') && lower.length > 5) forms.add(lower.slice(0, -3))
  // -ly: quickly→quick
  if (lower.endsWith('ly') && lower.length > 4) forms.add(lower.slice(0, -2))

  return [...forms]
}

export function extractContext(fullText: string, word: string): string {
  const sentences = fullText.split(/(?<=[.!?])\s+/)
  const found = sentences.find(s => s.toLowerCase().includes(word.toLowerCase()))
  return found ?? ''
}
