// A copy of your library and wishlist kept on the phone, so your shelf opens without signal. It
// is replaced by every full load from the server and follows each change you make once the
// server has it, so it never shows a mark that wasn't saved.

import type { LibraryEntry, UserSeries, UserVolume } from './data';

export type Shelf = 'library' | 'wishlist';
export const SHELVES: Shelf[] = ['library', 'wishlist'];

/** `at`: when the server last sent the whole list. */
export type Saved = { version: 1; userId: string; at: string; entries: LibraryEntry[] };

export type Store = {
  read(name: string): Promise<string | null>;
  write(name: string, text: string): Promise<void>;
  remove(name: string): Promise<void>;
};

export type SavedCopies = ReturnType<typeof savedCopies>;

export function savedCopies(store: Store) {
  const memory = new Map<Shelf, Saved | null>();
  // One at a time, in order. A copy that can't be kept (full storage) is only a lost convenience.
  let queue: Promise<unknown> = Promise.resolve();
  const inTurn = <T>(work: () => Promise<T>): Promise<T> => {
    const next = queue.then(work);
    queue = next.catch(() => {});
    return next;
  };
  let changes = 0;

  const load = async (shelf: Shelf): Promise<Saved | null> => {
    if (!memory.has(shelf)) {
      let saved: Saved | null = null;
      try {
        const parsed = JSON.parse((await store.read(shelf)) ?? 'null') as Saved | null;
        if (parsed?.version === 1 && Array.isArray(parsed.entries)) saved = parsed;
      } catch {
        // Unreadable: as if there were none.
      }
      memory.set(shelf, saved);
    }
    return memory.get(shelf) ?? null;
  };
  const keep = async (shelf: Shelf, saved: Saved) => {
    memory.set(shelf, saved);
    await store.write(shelf, JSON.stringify(saved)).catch(() => {});
  };

  /** Applies a change the server has accepted to both lists. */
  const change = (edit: (lists: Record<Shelf, LibraryEntry[]>) => Record<Shelf, LibraryEntry[]>) => {
    changes += 1;
    return inTurn(async () => {
      const saved = { library: await load('library'), wishlist: await load('wishlist') };
      const before = { library: saved.library?.entries ?? [], wishlist: saved.wishlist?.entries ?? [] };
      const after = edit(before);
      for (const shelf of SHELVES) {
        const s = saved[shelf];
        if (s && after[shelf] !== before[shelf]) await keep(shelf, { ...s, entries: after[shelf] });
      }
    });
  };

  return {
    /** The person's saved list, or null when there is none. */
    read: (shelf: Shelf, userId: string): Promise<Saved | null> =>
      inTurn(async () => {
        const saved = await load(shelf);
        return saved?.userId === userId ? saved : null;
      }),

    /** Goes up with every change; read it before loading a list, and pass it to `save`. */
    changeCount: () => changes,

    /** Keeps a list just loaded, unless something changed while it was loading (it may be from before). */
    save: (shelf: Shelf, userId: string, entries: LibraryEntry[], loadedAfter: number): Promise<void> =>
      inTurn(async () => {
        if (loadedAfter !== changes) return;
        await keep(shelf, { version: 1, userId, at: new Date().toISOString(), entries });
      }),

    setMarks: (marks: Map<string, UserVolume>) => {
      const edit = (entries: LibraryEntry[]) =>
        entries.some((e) => e.volumes.some((v) => marks.has(v.id)))
          ? entries.map((e) => ({
              ...e,
              volumes: e.volumes.map((v) => (marks.has(v.id) ? { ...v, user_volumes: [marks.get(v.id)!] } : v)),
            }))
          : entries;
      return change((l) => ({ library: edit(l.library), wishlist: edit(l.wishlist) }));
    },

    /** A follow's own settings; moving it off the wishlist puts it in the library. */
    setFollow: (seriesId: string, patch: Partial<UserSeries>) =>
      change((l) => {
        const entry = [...l.library, ...l.wishlist].find((e) => e.series_id === seriesId);
        if (!entry) return l;
        const next = { ...entry, ...patch };
        const others = (list: LibraryEntry[]) => list.filter((e) => e !== entry);
        const place = (list: LibraryEntry[], here: boolean) =>
          here
            ? list.includes(entry)
              ? list.map((e) => (e === entry ? next : e))
              : [next, ...list]
            : list.includes(entry)
              ? others(list)
              : list;
        return { library: place(l.library, !next.wishlist), wishlist: place(l.wishlist, next.wishlist) };
      }),

    drop: (seriesId: string) => {
      const edit = (list: LibraryEntry[]) =>
        list.some((e) => e.series_id === seriesId) ? list.filter((e) => e.series_id !== seriesId) : list;
      return change((l) => ({ library: edit(l.library), wishlist: edit(l.wishlist) }));
    },

    /** Signing out takes the copy off the phone. */
    clear: () => {
      changes += 1;
      return inTurn(async () => {
        for (const shelf of SHELVES) {
          memory.set(shelf, null);
          await store.remove(shelf).catch(() => {});
        }
      });
    },
  };
}
