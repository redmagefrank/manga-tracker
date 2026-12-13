// The app version line lives in app-version.native.tsx: the web is always up to date.
export function AppVersion() {
  return null;
}

/** For bug reports: the web app is always the newest version. */
export function appVersionLabel(): string {
  return 'web';
}
