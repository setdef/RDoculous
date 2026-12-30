// Gives the front page of a site of the default theme the color scheme that the
// reader chose with Aliki's button on a page of the docs, or else the system's.
// Aliki's script would store the system's scheme as though the reader had chosen
// it, and it stops where a page can store nothing.
(() => {
  const system = matchMedia('(prefers-color-scheme: dark)');
  const chosen = () => {
    // The first is a choice that somebody made, on a page of any theme.
    try { return localStorage.getItem('rdoculous-color-scheme') ?? localStorage.getItem('rdoc-theme'); } catch { return null; }
  };
  const apply = () => {
    document.documentElement.dataset.theme = chosen() ?? (system.matches ? 'dark' : 'light');
  };

  apply();
  system.addEventListener('change', apply);
  // A browser keeps a page for the Back button and doesn't run its scripts
  // again, and a reader can choose in another tab.
  addEventListener('pageshow', apply);
  addEventListener('storage', apply);
})();
