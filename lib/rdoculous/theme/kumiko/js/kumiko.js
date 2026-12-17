// Kumiko's behavior beside theme.js's. A page reads and works without it:
// "On this page" then stays open where the page's markup puts it.

// Where a page has no room for "On this page" beside it, the list is a
// closed disclosure under the page's title. A class page's markup puts it
// there; a guide's title is the first heading of its own text, so the
// disclosure moves under that heading, and back to its column when the
// window widens.
(() => {
  const contents = document.querySelector('.kumiko-contents');
  if (!contents) return;

  const home = contents.parentElement;
  const after = contents.previousElementSibling;
  // RDoc writes an anchor of an older id before the title of a page it
  // renders, such as a source file's.
  const title = document.querySelector('.kumiko-reading > :is(h1:first-child, .legacy-anchor:first-child + h1)');
  const narrow = matchMedia('(width < 1240px)');

  const place = () => {
    contents.open = !narrow.matches;
    if (!title) return;
    if (narrow.matches) title.after(contents);
    else if (after) after.after(contents);
    else home.prepend(contents);
  };

  place();
  narrow.addEventListener('change', place);
})();
