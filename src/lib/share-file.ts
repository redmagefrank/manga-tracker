import { requireOptionalNativeModule } from 'expo';
import { Platform } from 'react-native';

const DOCUMENTS = 'content://com.android.externalstorage.documents/document/primary%3ADocuments';

export type ShareResult = 'shared' | 'saved' | 'cancelled';

/**
 * Hands a file to the phone. Where the app has file sharing, the share sheet opens (Drive,
 * email, Sheets...). An app installed before that was added asks for a folder instead
 * (Downloads, say) and saves the file there. A big spreadsheet is never sent as text,
 * which Android can't carry and which crashed the app.
 */
export async function shareTextFile(name: string, text: string, mimeType: string): Promise<ShareResult> {
  // Checked first: loading a module whose native half isn't in the installed app would crash it.
  if (!requireOptionalNativeModule('FileSystem')) throw new Error('Exporting needs the latest version of the app.');
  const { Directory, File, Paths } = await import('expo-file-system');
  if (requireOptionalNativeModule('ExpoSharing')) {
    const Sharing = await import('expo-sharing');
    if (await Sharing.isAvailableAsync()) {
      const file = new File(Paths.cache, name);
      if (file.exists) file.delete();
      file.create();
      file.write(text);
      await Sharing.shareAsync(file.uri, { mimeType, dialogTitle: name, UTI: 'public.comma-separated-values-text' });
      return 'shared';
    }
  }
  if (Platform.OS !== 'android') throw new Error('Sharing files needs the latest version of the app.');
  let folder: InstanceType<typeof Directory>;
  try {
    // Android won't let apps pick the Download folder or the top of storage, so start in
    // Documents, which it allows.
    folder = await Directory.pickDirectoryAsync(DOCUMENTS);
  } catch {
    return 'cancelled'; // the folder picker was closed
  }
  const file = folder.createFile(name, mimeType);
  file.write(text);
  return 'saved';
}
