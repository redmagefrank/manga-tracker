import type { ShareResult } from './share-file';

/** On the web, downloads the file. */
export async function shareTextFile(name: string, text: string, mimeType: string): Promise<ShareResult> {
  const url = URL.createObjectURL(new Blob([text], { type: mimeType }));
  const a = document.createElement('a');
  a.href = url;
  a.download = name;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
  return 'saved';
}
