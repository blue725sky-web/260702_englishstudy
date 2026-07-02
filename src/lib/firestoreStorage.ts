import { doc, getDoc, setDoc, serverTimestamp } from 'firebase/firestore'
import { db } from './firebase'
import type { WordEntry } from '../types'

interface UserData {
  words: WordEntry[]
  seenBaseforms: string[]
  updatedAt?: unknown
}

const userDoc = (uid: string) => doc(db, 'ereader_users', uid)

export async function loadFromFirestore(
  uid: string
): Promise<{ words: WordEntry[]; seenBaseforms: string[] } | null> {
  try {
    const snap = await getDoc(userDoc(uid))
    if (!snap.exists()) return null
    const data = snap.data() as UserData
    return {
      words: (data.words ?? []).map(w => ({
        ...w,
        rightSwipeCount: w.rightSwipeCount ?? 0,
        toeicLevel:      w.toeicLevel      ?? null,
      })),
      seenBaseforms: data.seenBaseforms ?? [],
    }
  } catch (e) {
    console.error('[Firestore] load error:', e)
    return null
  }
}

export async function saveToFirestore(
  uid: string,
  words: WordEntry[],
  seenBaseforms: string[]
): Promise<void> {
  try {
    await setDoc(userDoc(uid), { words, seenBaseforms, updatedAt: serverTimestamp() })
  } catch (e) {
    console.error('[Firestore] save error:', e)
  }
}
