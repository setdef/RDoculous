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

// A reader's choice of a color scheme counts on every site at a host that
// RDoculous built, and each can have another theme. Aliki stores the scheme that
// a page first shows as though the reader had chosen it, so a choice that
// somebody made with its button is also stored where the other themes keep
// theirs, and counts here over what Aliki stored.
(() => {
  const KEY = 'rdoculous-color-scheme';
  const button = document.getElementById('theme-toggle');
  if (!button) return;

  const root = document.documentElement;

  const chosen = () => {
    // Where a page can store nothing, each page follows the system.
    try { return localStorage.getItem(KEY); } catch { return null; }
  };

  try {
    const choice = chosen();
    if (choice) {
      // Aliki's script reads this once the page has loaded.
      localStorage.setItem('rdoc-theme', choice);
      root.dataset.theme = choice;
    }
  } catch {
    // As above.
  }

  // A browser keeps a page for the Back button and doesn't run its scripts
  // again. Only a press has Aliki's script change the button's icon and name
  // with the scheme.
  addEventListener('pageshow', () => {
    const choice = chosen();
    if (choice && choice !== root.dataset.theme) button.click();
  });

  // The button's own handler has run by the time the click gets here.
  document.addEventListener('click', ({ target }) => {
    if (!target.closest('#theme-toggle')) return;
    try {
      localStorage.setItem(KEY, root.dataset.theme);
    } catch {
      // As above.
    }
  });
})();

// GitHub.com draws the math and the Mermaid diagrams of a Markdown file in
// the reader's browser, and so does this. The page's HTML marks them, and the
// libraries that draw them are files of the site, in the folder at the path
// in this script's data-libraries attribute, so a reader's browser fetches
// nothing from another server. A page with neither loads neither library, and
// a browser without JavaScript shows their source.
(() => {
  const libraries = new URL(`${document.currentScript.dataset.libraries}/`, location.href);
  const url = (path) => new URL(path, libraries).href;
  const root = document.documentElement;

  // Aliki wraps each block of code in a box with a button that copies it, and
  // the picture takes the whole box's place.
  const place = (source, picture) => (source.closest('.code-block-wrapper') ?? source).replaceWith(picture);

  const mathematics = [...document.querySelectorAll('[data-math-style]')];
  const diagrams = [...document.querySelectorAll('pre[lang="mermaid" i]')];

  const typesetMath = async () => {
    // MathJax reads this object when its script loads. Its default font, New
    // Computer Modern, is under licenses that ask more of a site than keeping
    // their notices, so MathJax draws with its TeX font instead, which it
    // fetches from the folder its `fonts` path names, which would otherwise
    // be a CDN's. Its enrichment, which speech and braille build on, starts a
    // worker that fetches more files from a CDN, so it stays off, and
    // assistive MathML gives a screen reader the math.
    window.MathJax = {
      loader: { paths: { fonts: url('mathjax') }, load: ['a11y/assistive-mml'] },
      output: { font: 'mathjax-tex' },
      options: { menuOptions: { settings: { enrich: false, speech: false, braille: false } } },
      startup: { typeset: false },
    };
    await new Promise((resolve, reject) => {
      const element = Object.assign(document.createElement('script'), { src: url('mathjax/tex-svg-nofont.js'), onload: resolve, onerror: reject });
      document.head.append(element);
    });
    await MathJax.startup.promise;
    document.head.append(MathJax.svgStylesheet());
    for (const element of mathematics) {
      const display = element.dataset.mathStyle === 'display';
      const result = await MathJax.tex2svgPromise(element.textContent, { display });
      place(element, result);
    }
  };

  // A theme can give Mermaid its colors and face as custom properties of the
  // root element. Mermaid computes shades from each color, so it needs the
  // color itself, not a light-dark() pair, and a probe reads the color the
  // pair resolves to in the page's scheme.
  const COLORS = { ground: ['background', 'edgeLabelBackground'], fill: ['primaryColor', 'mainBkg', 'secondaryColor', 'tertiaryColor', 'clusterBkg'], ink: ['primaryTextColor', 'textColor', 'titleColor', 'nodeTextColor'], line: ['lineColor', 'primaryBorderColor', 'nodeBorder', 'clusterBorder'] };
  const themeVariables = () => {
    const probe = document.body.appendChild(document.createElement('span'));
    const variables = {};
    for (const [name, keys] of Object.entries(COLORS)) {
      probe.style.color = '';
      probe.style.color = `var(--rdoculous-diagram-${name})`;
      if (!getComputedStyle(root).getPropertyValue(`--rdoculous-diagram-${name}`).trim()) continue;
      const color = getComputedStyle(probe).color;
      for (const key of keys) variables[key] = color;
    }
    probe.remove();
    const font = getComputedStyle(root).getPropertyValue('--rdoculous-diagram-font').trim();
    if (font) variables.fontFamily = font;
    return Object.keys(variables).length ? variables : null;
  };

  // Mermaid draws in the page's theme, which Aliki's toggle changes by
  // setting data-theme on the root element, so each diagram is drawn again
  // when it changes. A diagram that Mermaid can't parse stays as its source.
  const drawDiagrams = async () => {
    const { default: mermaid } = await import(url('mermaid/mermaid.esm.min.mjs'));
    const drawn = diagrams.map((pre) => ({ pre, source: pre.textContent, element: null }));
    let count = 0;

    const draw = async () => {
      const variables = themeVariables();
      const theme = variables ? 'base' : (root.dataset.theme === 'dark' ? 'dark' : 'default');
      mermaid.initialize({ startOnLoad: false, securityLevel: 'strict', layout: 'dagre', suppressErrorRendering: true, theme, ...(variables && { themeVariables: variables }) });
      for (const diagram of drawn) {
        try {
          const { svg } = await mermaid.render(`rdoculous-diagram-${count++}`, diagram.source);
          const element = diagram.element ?? Object.assign(document.createElement('div'), { className: 'rdoculous-diagram' });
          element.innerHTML = svg;
          // Mermaid gives the picture its own width only as an inline maximum
          // and a width of 100%, so a theme that lets a diagram scroll in its
          // box at that width reads it from --rdoculous-diagram-width.
          const picture = element.querySelector('svg');
          if (picture?.style.maxWidth) picture.style.setProperty('--rdoculous-diagram-width', picture.style.maxWidth);
          if (!diagram.element) place(diagram.pre, element);
          diagram.element = element;
        } catch (error) {
          console.error('RDoculous left a Mermaid diagram as its source:', error);
        }
      }
    };

    await draw();
    new MutationObserver(draw).observe(root, { attributes: true, attributeFilter: ['data-theme'] });
  };

  if (mathematics.length) typesetMath();
  if (diagrams.length) drawDiagrams();
})();

// Copies the page's Markdown file, for a reader to paste into a conversation
// with an agent. The copied text starts with the page's address, and each link
// and image in it has its whole address. Beside the button, a link leads to the
// file, and a page has the two in more than one place, of which its style sheet
// shows those that the window has room for.
(() => {
  // A link in the file leads from the file's folder, which the text loses when
  // it is pasted, and code that shows a link has to stay as it is. commonmarker
  // wrote the file and escapes each character of text that Markdown gives a
  // meaning, so reading from the start, what matches first is what it looks
  // like: an escaped character, code, a link's URL, or a tag. A test holds this
  // pattern to commonmarker's reading of what it writes, and Ruby reads it too.
  const PARTS = /\\.|(?<!`)(?<ticks>`+)(?!`)[\s\S]*?(?<!`)\k<ticks>(?!`)|\]\((?<url>(?:\\.|[^\s()\\])*)|<[a-z](?:"[^"]*"|'[^']*'|[^"'>])*>/gi;

  const wholeLinks = (markdown, file) => {
    const whole = (url) => (URL.canParse(url, file) ? new URL(url, file).href : url);
    const wholeInMarkdown = (url) => whole(url.replace(/\\(.)/g, '$1')).replace(/[()]/g, '\\$&');
    const wholeInTag = (tag) => tag.replace(/(\s(?:href|src)=)(["'])(.*?)\2/gi, (_, name, quote, url) => `${name}${quote}${whole(url)}${quote}`);

    return markdown.replace(PARTS, (part, ...rest) => {
      const { url } = rest.at(-1);
      if (url !== undefined) return `](${wholeInMarkdown(url)}`;
      return part.startsWith('<') ? wholeInTag(part) : part;
    });
  };

  const read = async (file) => {
    const response = await fetch(file, { signal: AbortSignal.timeout(10_000) });
    if (!response.ok) throw new Error(`${file} gave the status ${response.status}`);
    const text = `Copied from <${location.origin}${location.pathname}>.\n\n${wholeLinks(await response.text(), file)}`;
    return new Blob([text], { type: 'text/plain' });
  };

  const RESULT_LASTS = 4_000;
  const COPIED = { words: 'Copied', icon: 'M2.5 8.5l3.5 3.5l7.5-8' };
  const FAILED = { words: "Couldn't copy", icon: 'M14.25 8a6.25 6.25 0 1 1-12.5 0a6.25 6.25 0 0 1 12.5 0zM8 4.5v4.25M8 10.75v.75' };
  let said;

  for (const button of document.querySelectorAll('.rdoculous-actions button')) {
    const actions = button.closest('.rdoculous-actions');
    const { href } = actions.querySelector('a[type]');
    const status = actions.querySelector('[role="status"]');
    const words = button.querySelector('span');
    const icon = button.querySelector('path');
    const COPY = { words: words.textContent, icon: icon.getAttribute('d') };
    let copying = false;
    let timer;

    const show = (state) => {
      words.textContent = state.words;
      icon.setAttribute('d', state.icon);
    };

    const report = (result) => {
      show(result);
      // VoiceOver doesn't read a message that is the same as the last one, so a
      // repeated message ends in a space that isn't read.
      said = result.words === said ? `${result.words}\u00A0` : result.words;
      status.textContent = said;
      clearTimeout(timer);
      timer = setTimeout(() => {
        show(COPY);
        status.replaceChildren();
      }, RESULT_LASTS);
    };

    button.addEventListener('click', async () => {
      if (copying) return;

      copying = true;
      try {
        // Safari lets a page write to the clipboard only while it handles the
        // press, so the write starts before the file arrives.
        await navigator.clipboard.write([new ClipboardItem({ 'text/plain': read(href) })]);
        report(COPIED);
      } catch (error) {
        console.error('RDoculous could not copy the page:', error);
        report(FAILED);
      } finally {
        copying = false;
      }
    });
  }
})();
