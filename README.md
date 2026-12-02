# DBA Portfolio — MySQL & PostgreSQL

A fast, accessible, single-page portfolio for a freelance MySQL & PostgreSQL Database Administrator.
Plain HTML, CSS, and JavaScript — no build step, no dependencies.

```
index.html                    All page content (sections 1–9)
styles.css                    Theme, layout, responsive rules
script.js                     Mobile nav, scroll reveal, form validation/submit
assets/favicon.svg            Site icon
assets/resume-placeholder.pdf Replace with your real resume
```

## Preview locally

Open `index.html` in a browser, or run a tiny local server:

```bash
python -m http.server 8000
# then open http://localhost:8000
```

## Customize

Search `index.html` for these and replace them:

| Find                      | Replace with |
|---------------------------|--------------|
| `[Your Name]`             | Your name (title, meta tags, hero, footer, JSON-LD) |
| `your-domain.com`         | Your real domain (canonical URL, Open Graph) |
| `you@example.com`         | Your email (also `FALLBACK_EMAIL` in `script.js`) |
| `your-profile` / `your-username` | Your LinkedIn, GitHub, Upwork, Freelancer.com handles |
| `[X]+`, `[Cert]`          | Real years of experience, databases managed, certifications — or delete the `.stats` block |
| `[24 hours]`              | Your typical response time |
| `data-placeholder` links  | Real repo / case-study / demo URLs (remove the `data-placeholder` attribute once set) |

### Projects & metrics
Each project card in `#projects` has a metric (`.metric-value`), a description, a **What I Delivered** list,
a **Business Impact** statement, and tech tags. The numbers shown (−70%, 15 min RPO, etc.) are **sample figures**.
Replace them with results you have actually measured — in client work or in a documented lab/home project.
If you remove all sample numbers, also delete the footnote under the grid and the note in the section intro.

Tip: honest lab projects with a public GitHub repo (scripts, runbooks, before/after `EXPLAIN` output)
are very persuasive on Upwork and Freelancer.com.

### Testimonials
Both testimonials are marked **Placeholder testimonial**. Replace them with real client feedback
(with permission) and delete the `<span class="placeholder-badge">` line. Never publish invented reviews.

### Resume
Put your PDF in `assets/` and update the `href` on the **Download Resume** button.

### Colors & fonts
All colors are CSS variables at the top of `styles.css` (`--navy-*`, `--teal-*`, grays).
Fonts are Inter and JetBrains Mono from Google Fonts (linked in `<head>`).

### Social preview image
Add a 1200×630 image at `assets/og-image.png` for nice link previews on LinkedIn, Slack, etc.

## Contact form

The form posts to [Formspree](https://formspree.io) (free tier available):

1. Create a Formspree form and copy its ID.
2. In `index.html`, change `action="https://formspree.io/f/YOUR_FORM_ID"` to your ID.

Until you do this, submitting the form opens the visitor's email app with the message pre-filled
(addressed to `FALLBACK_EMAIL` in `script.js`). Any service that accepts a standard form POST and
returns JSON (Getform, Basin, Netlify Forms with small changes) also works.

## Deploy

It's a static site — any static host works.

- **GitHub Pages:** push to a repo → Settings → Pages → deploy from the `main` branch root.
- **Netlify:** drag the folder onto app.netlify.com/drop, or connect the repo (no build command, publish directory `/`).
- **Vercel:** `vercel` from this folder, or import the repo (framework preset: Other).
- **Cloudflare Pages:** connect the repo, no build command, output directory `/`.

After deploying, update the canonical / Open Graph URLs, and add the site link to your Upwork,
Freelancer.com, LinkedIn, and GitHub profiles.

## Accessibility & performance notes

- Semantic landmarks, one `<h1>`, ordered headings, skip link, visible focus styles.
- Color contrast meets WCAG AA for body text; teal text on white uses the darker `--teal-700`.
- Animations are subtle and disabled for users with `prefers-reduced-motion`.
- No frameworks or images to load beyond two web fonts and inline SVG icons.
