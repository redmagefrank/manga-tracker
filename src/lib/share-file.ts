import { Share } from 'react-native';

/**
 * Opens the phone's share sheet with a file (save to Drive, email it, open in Sheets...).
 * An app installed before file sharing was added has no file module, so it shares the
 * text instead.
 */
export async function shareTextFile(name: string, text: string, mimeType: string): Promise<void> {
  let sharing: typeof import('expo-sharing') | null = null;
  let fs: typeof import('expo-file-system') | null = null;
  try {
    sharing = await import('expo-sharing');
    fs = await import('expo-file-system');
  } catch {
    sharing = null;
  }
  if (sharing && fs && (await sharing.isAvailableAsync().catch(() => false))) {
    const file = new fs.File(fs.Paths.cache, name);
    if (file.exists) file.delete();
    file.create();
    file.write(text);
    await sharing.shareAsync(file.uri, { mimeType, dialogTitle: name, UTI: 'public.comma-separated-values-text' });
    return;
  }
  await Share.share({ title: name, message: text });
}
