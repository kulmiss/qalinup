@font-face { font-family: Urbanist; src: url("/landing/urbanist-latin-wght-normal.woff2") format("woff2"); font-weight: 100 900; font-display: swap; }
/* Shown until the font is there: about as wide, so the text doesn't jump. */
@font-face { font-family: Almost; src: local("Roboto"), local("Arial"), local("Liberation Sans"); size-adjust: 96%; }
:root {
    color-scheme: light;
    --bg: #fff; --soft: #eef0ff; --card: #fff; --ink: #15143a; --sub: #555b7a; --line: #d9dcf0;
    --blue: #4255ff; --blue-pale: #b9c1ff; --orange: #e8590c; --ice: #0b87b8;
    --brand: #4255ff; --on-brand: #eceeff; --paper: #fff; --sun: #ffcd1f; --night: #0a092d;
}
[data-theme="dark"] {
    color-scheme: dark;
    --brand: #0a092d; --on-brand: #c9ccf0; --paper: #23225c;
    --bg: #13123e; --soft: #1b1a4c; --card: #1f1e52; --ink: #f6f7ff; --sub: #b6bad4; --line: #3b3a72;
    --blue: #7c8aff; --blue-pale: #454b92; --orange: #f0762b; --ice: #5cc4ec;
}
* { box-sizing: border-box; margin: 0; padding: 0; min-width: 0; }
html { scroll-behavior: smooth; scroll-padding-top: 84px; -webkit-text-size-adjust: 100%; }
body { font: 500 1.0625rem/1.55 Urbanist, Almost, system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; background: var(--bg); color: var(--ink); overflow-x: clip; }
a { color: inherit; }
img { display: block; max-width: 100%; height: auto; }
:focus-visible { outline: 3px solid var(--sun); outline-offset: 3px; }
.wrap { max-width: 1200px; margin: 0 auto; padding: 0 clamp(18px, 4vw, 40px); }
h1, h2, h3 { font-weight: 800; line-height: 1.08; letter-spacing: -.02em; text-wrap: balance; }
h3 { font-size: 1.375rem; line-height: 1.25; letter-spacing: -.01em; }

.top { position: sticky; top: 0; z-index: 10; background: var(--brand); color: #fff; }
.nav { display: flex; align-items: center; gap: 28px; height: 80px; }
.logo { display: flex; align-items: center; gap: 10px; font-weight: 900; font-size: 1.5rem; letter-spacing: -.03em; text-decoration: none; }
.logo svg { width: 32px; height: 32px; }
.nav nav { display: flex; gap: 24px; margin-left: auto; font-weight: 700; font-size: 1rem; }
.nav nav a { text-decoration: none; padding: 10px 0; }
.nav nav a:hover { text-decoration: underline; text-underline-offset: 5px; text-decoration-thickness: 2px; }
.btn { display: inline-flex; align-items: center; justify-content: center; gap: 10px; min-height: 58px; padding: 12px 26px; border-radius: 18px; border: 0; cursor: pointer; background: var(--sun); color: #15143a; font: inherit; font-weight: 800; font-size: 1.125rem; line-height: 1.25; text-decoration: none; }
.btn:hover { background: #ffdb5c; }
.btn svg { width: 20px; height: 20px; flex: none; }
.btn.small { min-height: 44px; padding: 8px 18px; border-radius: 13px; font-size: 1rem; white-space: nowrap; }

.foot { background: var(--brand); color: #fff; padding: 48px 0; font-weight: 600; }
.foot .wrap { display: flex; flex-wrap: wrap; gap: 16px 40px; justify-content: space-between; align-items: center; }
.foot ul { display: flex; flex-wrap: wrap; gap: 0 24px; list-style: none; }
.foot li a { display: inline-block; padding: 10px 0; text-decoration: none; }
.foot li a:hover { text-decoration: underline; }
.foot small { color: var(--on-brand); font-size: .9375rem; flex-basis: 100%; }
.theme { display: inline-flex; align-items: center; gap: 8px; min-height: 44px; padding: 8px 16px; border: 1.5px solid #ffffff40; border-radius: 13px; background: none; color: #fff; font: inherit; font-weight: 700; font-size: 1rem; cursor: pointer; }
.theme:hover { border-color: #fff; }
.theme svg { width: 20px; height: 20px; }
[data-theme="light"] .to-light, [data-theme="dark"] .to-dark { display: none; }

@media (max-width: 860px) { .top { position: static; } .nav nav { display: none; } .nav .btn { margin-left: auto; } }
@media (prefers-reduced-motion: reduce) { html { scroll-behavior: auto; } * { transition: none !important; } }

/* Inside the app: its colours, without the website around the text. */
.in-app { --bg: var(--bg-color, #fff); --card: var(--card-bg, #fff); --ink: var(--text-main, #15143a); --sub: var(--text-muted, #555b7a); --line: var(--border-color, #d9dcf0); --blue: var(--primary-color, #4255ff); }
.in-app .top, .in-app .foot, .in-app .get { display: none; }
