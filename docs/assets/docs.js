/* vdb docs — shared JavaScript */

(function () {
  'use strict';

  // ── Sidebar toggle (mobile) ───────────────────────────────────────────────
  const sidebar = document.querySelector('.sidebar');
  const toggle  = document.getElementById('sidebarToggle');
  if (toggle && sidebar) {
    toggle.addEventListener('click', () => sidebar.classList.toggle('open'));
    document.addEventListener('click', e => {
      if (sidebar.classList.contains('open') &&
          !sidebar.contains(e.target) &&
          e.target !== toggle) {
        sidebar.classList.remove('open');
      }
    });
  }

  // ── Copy buttons ──────────────────────────────────────────────────────────
  const COPY_SVG = `<svg width="14" height="14" viewBox="0 0 24 24" fill="none"
    stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
    <rect x="9" y="9" width="13" height="13" rx="2"/><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/>
  </svg>`;
  const CHECK_SVG = `<svg width="14" height="14" viewBox="0 0 24 24" fill="none"
    stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
    <polyline points="20 6 9 17 4 12"/>
  </svg>`;

  document.querySelectorAll('pre').forEach(pre => {
    const code = pre.querySelector('code');
    if (!code) return;

    // Language badge
    const lang = [...code.classList]
      .find(c => c.startsWith('language-'))
      ?.replace('language-', '');
    if (lang) {
      const badge = document.createElement('span');
      badge.className = 'lang-badge';
      badge.textContent = lang;
      pre.appendChild(badge);
    }

    // Copy button
    const btn = document.createElement('button');
    btn.className = 'copy-btn';
    btn.title = 'Copy';
    btn.innerHTML = COPY_SVG;
    btn.addEventListener('click', async () => {
      try {
        await navigator.clipboard.writeText(code.innerText.trim());
        btn.innerHTML = CHECK_SVG;
        btn.classList.add('copied');
        setTimeout(() => { btn.innerHTML = COPY_SVG; btn.classList.remove('copied'); }, 2000);
      } catch {}
    });
    pre.appendChild(btn);
  });

  // ── Auto-build TOC ────────────────────────────────────────────────────────
  const tocEl = document.getElementById('toc');
  if (tocEl) {
    const headings = document.querySelectorAll('.content-card h2, .content-card h3');
    headings.forEach(h => {
      if (!h.id) h.id = h.textContent.trim().toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
      const a = document.createElement('a');
      a.href = '#' + h.id;
      a.textContent = h.textContent.replace(/#$/, '').trim();
      if (h.tagName === 'H3') a.classList.add('toc-h3');
      tocEl.appendChild(a);
    });

    // Anchor icons on h2
    document.querySelectorAll('.content-card h2[id]').forEach(h => {
      const icon = document.createElement('a');
      icon.href = '#' + h.id;
      icon.className = 'anchor-icon';
      icon.textContent = '#';
      h.appendChild(icon);
    });

    // Scroll-spy
    const tocLinks = tocEl.querySelectorAll('a');
    const observer = new IntersectionObserver(entries => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          tocLinks.forEach(l => l.classList.remove('active'));
          const active = tocEl.querySelector(`a[href="#${entry.target.id}"]`);
          if (active) active.classList.add('active');
        }
      });
    }, { rootMargin: '-48px 0px -60% 0px', threshold: 0 });

    document.querySelectorAll('.content-card h2[id], .content-card h3[id]')
      .forEach(h => observer.observe(h));
  }

  // ── Highlight.js ─────────────────────────────────────────────────────────
  if (typeof hljs !== 'undefined') hljs.highlightAll();
})();
