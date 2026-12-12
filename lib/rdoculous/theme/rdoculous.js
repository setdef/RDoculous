// A page of a Markdown file gives each heading, and each id and name in its
// HTML, the prefix that GitHub.com gives. A URL copied from GitHub.com names
// the place without it, so this scrolls to the prefixed place when the page
// opens at, or moves to, such a fragment.
(() => {
  const PREFIX = 'user-content-';

  const reveal = () => {
    let name;
    try {
      name = decodeURIComponent(location.hash.slice(1));
    } catch {
      return; // A fragment that isn't percent-encoded text names nothing.
    }
    document.getElementById(PREFIX + name)?.scrollIntoView();
  };

  reveal();
  addEventListener('hashchange', reveal);
})();
