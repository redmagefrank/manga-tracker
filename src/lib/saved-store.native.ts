// Where the copy of your shelf is kept on a phone (see saved-copy.ts): plain files, because
// Android's AsyncStorage can't read back an entry over about 2 MB, which a big library passes.

import { File, Paths } from 'expo-file-system';

const file = (name: string) => new File(Paths.document, `saved-${name}.json`);

export const savedStore = {
  async read(name: string): Promise<string | null> {
    const f = file(name);
    return f.exists ? await f.text() : null;
  },
  async write(name: string, text: string): Promise<void> {
    // Written beside the old copy, then swapped in: closing the app halfway never leaves half a file.
    const next = new File(Paths.document, `saved-${name}.new.json`);
    await next.write(text);
    await next.move(file(name), { overwrite: true });
  },
  async remove(name: string): Promise<void> {
    const f = file(name);
    if (f.exists) f.delete();
  },
};
