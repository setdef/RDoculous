// Gives a site's front page the color scheme that the reader chose with the
// button on a page of the docs. Without a choice, the style sheet follows the
// system. The style sheet reads the choice from a color-scheme meta element, as
// on those pages.
(() => {
  let meta;
  const apply = () => {
    let choice = null;
    try { choice = localStorage.getItem('rdoculous-color-scheme'); } catch {}
    if (!choice && !meta) return;
    meta ??= document.head.appendChild(Object.assign(document.createElement('meta'), { name: 'color-scheme' }));
    meta.content = choice ?? 'light dark';
  };

  apply();
  // A browser keeps a page for the Back button and doesn't run its scripts
  // again, and a reader can choose in another tab.
  addEventListener('pageshow', apply);
  addEventListener('storage', apply);
})();
