import { savedCopies } from './saved-copy';
import { savedStore } from './saved-store';

/** This phone's copy of the signed-in person's library and wishlist. */
export const shelfCopy = savedCopies(savedStore);
