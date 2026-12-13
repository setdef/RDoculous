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

  // Mermaid draws in the page's theme, which Aliki's toggle changes by
  // setting data-theme on the root element, so each diagram is drawn again
  // when it changes. A diagram that Mermaid can't parse stays as its source.
  const drawDiagrams = async () => {
    const { default: mermaid } = await import(url('mermaid/mermaid.esm.min.mjs'));
    const drawn = diagrams.map((pre) => ({ pre, source: pre.textContent, element: null }));
    let count = 0;

    const draw = async () => {
      mermaid.initialize({ startOnLoad: false, securityLevel: 'strict', layout: 'dagre', suppressErrorRendering: true, theme: root.dataset.theme === 'dark' ? 'dark' : 'default' });
      for (const diagram of drawn) {
        try {
          const { svg } = await mermaid.render(`rdoculous-diagram-${count++}`, diagram.source);
          const element = diagram.element ?? Object.assign(document.createElement('div'), { className: 'rdoculous-diagram' });
          element.innerHTML = svg;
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
