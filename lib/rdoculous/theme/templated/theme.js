// The behavior of every theme of its own templates. Every page reads and
// works without it: the scheme follows the system, the contents list the
// members, and the version list opens as a disclosure. A theme's templates
// mark what it reads: data-scheme-toggle on the toggle, data-contents on
// "On this page", data-headings on the prose whose headings it lists, and
// data-stays on a part that stays in view over others, besides the actions.

// A page follows the system until the reader presses the toggle, which shows the
// other scheme and stores it. That choice counts until the next press, also
// when it is the system's scheme. The inline script in the head applies the
// stored choice before the page paints, and data-theme tells rdoculous.js which
// scheme to draw diagrams in.
(() => {
  const KEY = 'rdoculous-color-scheme';
  const meta = document.querySelector('meta[name="color-scheme"]');
  const system = matchMedia('(prefers-color-scheme: dark)');
  const root = document.documentElement;

  const stored = () => {
    try { return localStorage.getItem(KEY); } catch { return null; }
  };
  const systemScheme = () => (system.matches ? 'dark' : 'light');
  const shown = () => (meta.content === 'light dark' ? systemScheme() : meta.content);

  const apply = (choice) => {
    meta.content = choice ?? 'light dark';
    root.dataset.theme = shown();
  };

  const toggle = () => {
    const choice = shown() === 'dark' ? 'light' : 'dark';
    try {
      localStorage.setItem(KEY, choice);
    } catch {
      // Without storage the choice lasts until the reader leaves the page.
    }
    apply(choice);
  };

  apply(stored());
  system.addEventListener('change', () => apply(stored()));
  // A browser keeps a page for the Back button and doesn't run its scripts
  // again. Chromium sends it the storage events that it missed, and Firefox and
  // WebKit don't.
  addEventListener('pageshow', () => apply(stored()));
  addEventListener('storage', (event) => { if (event.key === KEY) apply(event.newValue); });
  document.querySelector('[data-scheme-toggle]')?.addEventListener('click', toggle);
})();

// Aliki's search, from Aliki's scripts and the index RDoc writes, shown in a
// list under the field. The slash key moves to the field, as on Aliki's pages.
(() => {
  const input = document.getElementById('search-field');
  const results = document.getElementById('search-results');
  if (!input || !results || typeof SearchController === 'undefined' || typeof search_data === 'undefined') return;

  const search = new SearchController(search_data, input, results);
  const escape = (text) => search.escapeHTML(text);
  const labels = { class: 'class', module: 'module', constant: 'constant', instance_method: 'method', class_method: 'method' };

  search.renderItem = function (result) {
    const item = document.createElement('li');
    item.innerHTML = `<p class="search-match"><a href="${index_rel_prefix}${escape(result.path)}">${this.hlt(result.title)}${result.params ? `<span class="params">${result.params}</span>` : ''}</a><span class="search-type">${labels[result.type] ?? escape(result.type ?? '')}</span></p>${result.snippet ? `<div class="search-snippet">${result.snippet}</div>` : ''}`;
    return item;
  };
  search.select = (result) => { location.href = result.firstChild.firstChild.href; };

  const sync = () => {
    const open = results.getAttribute('aria-expanded') === 'true' && results.childElementCount > 0;
    results.hidden = !open;
    input.setAttribute('aria-expanded', String(open));
  };
  new MutationObserver(sync).observe(results, { attributes: true, attributeFilter: ['aria-expanded'], childList: true });

  input.form.addEventListener('submit', (event) => event.preventDefault());
  input.addEventListener('focus', () => { if (input.value.trim()) search.show(); });
  document.addEventListener('click', (event) => { if (!input.closest('[data-search-container]').contains(event.target)) search.hide(); });
  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape' && document.activeElement === input) { search.hide(); input.blur(); }
    if (event.key === '/' && !event.target.closest('input, textarea, select, [contenteditable]')) { event.preventDefault(); input.focus(); }
  });

  const query = new URLSearchParams(location.search).get('q');
  if (query) { input.value = query; search.search(query, false); }
})();

// "On this page" lists the prose's headings, which only a rendered page
// holds, ahead of the members that a class page lists without a script.
(() => {
  const contents = document.querySelector('[data-contents]');
  const prose = document.querySelector('[data-headings]');
  if (!contents || !prose) return;

  const list = contents.querySelector('ol');
  const headings = [...prose.querySelectorAll('h2, h3')].map((heading) => ({ heading, id: heading.id || heading.querySelector('[id]')?.id })).filter(({ id }) => id);
  const items = headings.map(({ heading, id }) => {
    const item = document.createElement('li');
    if (heading.localName === 'h3') item.className = 'rdoculous-subheading';
    const link = Object.assign(document.createElement('a'), { href: `#${encodeURIComponent(id)}`, textContent: heading.textContent.trim() });
    item.append(link);
    return item;
  });
  list.prepend(...items);
  if (list.childElementCount) contents.hidden = false;
})();

// Marks the reader's section in "On this page": the last one whose top has
// passed a line near the top of the window, or the last of all once the page
// can scroll no further. Nothing moves, so reduced motion changes nothing.
(() => {
  const links = [...document.querySelectorAll('[data-contents] a[href^="#"]')];
  if (!links.length) return;

  const targets = links.map((link) => [link, document.getElementById(decodeURIComponent(link.hash.slice(1)))]).filter(([, target]) => target);
  const LINE = 96;

  const update = () => {
    const atEnd = innerHeight + scrollY >= document.documentElement.scrollHeight - 2;
    const passed = targets.filter(([, target]) => target.getBoundingClientRect().top <= LINE);
    const current = atEnd ? targets.at(-1) : passed.at(-1);
    for (const [link] of targets) link.toggleAttribute('aria-current', false);
    current?.[0].setAttribute('aria-current', 'location');
  };

  let pending = false;
  addEventListener('scroll', () => {
    if (pending) return;
    pending = true;
    requestAnimationFrame(() => { pending = false; update(); });
  }, { passive: true });
  addEventListener('resize', update);
  update();
})();

// What a keyboard reaches behind a part that stays in view scrolls out from
// behind it. Firefox takes a link that is only covered for one in view, and
// doesn't scroll to it, whatever its scroll margin.
document.addEventListener('focusin', ({ target }) => requestAnimationFrame(() => {
  const { left, top } = target.getBoundingClientRect();
  const over = document.elementFromPoint(left + 1, top + 1);
  const cover = over?.closest('[data-stays]') ?? over?.closest('.rdoculous-actions');
  if (cover && !cover.contains(target)) scrollBy({ top: top - cover.getBoundingClientRect().bottom - 12, behavior: 'instant' });
}));

// A table wider than the column scrolls in a region of its own, which a
// keyboard can reach and a screen reader names.
(() => {
  document.querySelectorAll('main table').forEach((table, index) => {
    const region = Object.assign(document.createElement('div'), { className: 'rdoculous-table', tabIndex: 0 });
    region.setAttribute('role', 'region');
    const caption = table.querySelector('caption');
    if (caption) {
      caption.id ||= `rdoculous-table-${index}`;
      region.setAttribute('aria-labelledby', caption.id);
    } else {
      region.setAttribute('aria-label', 'Table');
    }
    table.replaceWith(region);
    region.append(table);
  });
})();
