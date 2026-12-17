// How the new-password field (components/password-field.tsx) shows dots while keeping the real
// password: kept apart from the screen so it can be tested.

const DOT = '•';

/** The password after the person changed the on-screen text from `shown` to `next`. */
export function nextPassword(password: string, shown: string, next: string): string {
  if (next.length > shown.length && next.startsWith(shown)) return password + next.slice(shown.length);
  if (next.length < shown.length && shown.startsWith(next)) return password.slice(0, next.length);
  // All selected and replaced (or pasted over): the new text is the password. A change in the
  // middle of the dots can't be followed, so it's ignored.
  return next.includes(DOT) ? password : next;
}

/** Dots, with the last letter visible while `reveal` is on. */
export function maskPassword(password: string, reveal: boolean): string {
  if (!password) return '';
  return DOT.repeat(password.length - 1) + (reveal ? password.slice(-1) : DOT);
}
