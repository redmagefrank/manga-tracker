// Where the copy of your shelf is kept in a browser (see saved-copy.ts).

const PREFIX = 'saved-copy:';

export const savedStore = {
  async read(name: string): Promise<string | null> {
    return localStorage.getItem(PREFIX + name);
  },
  async write(name: string, text: string): Promise<void> {
    localStorage.setItem(PREFIX + name, text);
  },
  async remove(name: string): Promise<void> {
    localStorage.removeItem(PREFIX + name);
  },
};
