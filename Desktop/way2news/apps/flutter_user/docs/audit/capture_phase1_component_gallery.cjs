const fs = require('fs');
const http = require('http');
const path = require('path');
const { chromium } = require('../../e2e/node_modules/playwright');

const rootDir = path.resolve(__dirname, '..', '..');
const webDir = path.join(rootDir, 'build', 'web');
const outDir = path.join(__dirname, 'phase1_component_gallery');
const port = Number(process.env.WEB_PORT || 5181);
const baseUrl = process.env.WEB_BASE_URL || `http://localhost:${port}`;

fs.mkdirSync(outDir, { recursive: true });
for (const file of fs.readdirSync(outDir)) {
  if (file.endsWith('.png')) fs.unlinkSync(path.join(outDir, file));
}

function contentType(filePath) {
  if (filePath.endsWith('.js')) return 'application/javascript';
  if (filePath.endsWith('.css')) return 'text/css';
  if (filePath.endsWith('.json')) return 'application/json';
  if (filePath.endsWith('.png')) return 'image/png';
  if (filePath.endsWith('.wasm')) return 'application/wasm';
  return 'text/html';
}

function startServer() {
  if (process.env.WEB_BASE_URL) return Promise.resolve(null);
  const server = http.createServer((req, res) => {
    const url = new URL(req.url, baseUrl);
    const decodedPath = decodeURIComponent(url.pathname);
    let filePath = path.join(webDir, decodedPath);
    if (!filePath.startsWith(webDir)) {
      res.writeHead(403);
      res.end('Forbidden');
      return;
    }
    if (!fs.existsSync(filePath) || fs.statSync(filePath).isDirectory()) {
      filePath = path.join(webDir, 'index.html');
    }
    res.writeHead(200, { 'Content-Type': contentType(filePath) });
    fs.createReadStream(filePath).pipe(res);
  });
  return new Promise((resolve) => server.listen(port, () => resolve(server)));
}

async function seed(page, { mode, language }) {
  await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
  await page.evaluate(
    ({ mode, language }) => {
      localStorage.clear();
      const pref = (key, value) =>
        localStorage.setItem(`flutter.${key}`, JSON.stringify(value));
      pref('theme_mode', mode);
      pref('language_code', language);
      pref('onboarding_complete', true);
      pref('district', 'Guntur');
    },
    { mode, language },
  );
}

async function waitText(page, text) {
  await page.waitForFunction(
    (needle) =>
      document.body.innerText.includes(needle) ||
      (document.querySelector('flt-semantics-host')?.textContent || '').includes(
        needle,
      ),
    text,
    { timeout: 60000 },
  );
  await page.waitForTimeout(1200);
}

async function shot(page, name) {
  const viewport = page.viewportSize();
  await page.screenshot({
    path: path.join(outDir, `${name}.png`),
    fullPage: false,
    clip: { x: 0, y: 0, width: viewport.width, height: viewport.height },
  });
}

const sections = [
  { key: 'overview', query: '', wait: { en: 'Design system', te: 'డిజైన్ వ్యవస్థ' } },
  { key: 'buttons', query: '?section=buttons', wait: { en: 'Primary button', te: 'Primary button' } },
  { key: 'selection', query: '?section=selection', wait: { en: 'Chips and Badges', te: 'Chips and Badges' } },
  { key: 'fields', query: '?section=fields', wait: { en: 'Text Fields', te: 'Text Fields' } },
  { key: 'banners', query: '?section=banners', wait: { en: 'Banners', te: 'Banners' } },
  { key: 'icons', query: '?section=icons', wait: { en: 'Icon button states', te: 'Icon button states' } },
  { key: 'feedback', query: '?section=feedback', wait: { en: 'Compact loading', te: 'Compact loading' } },
  { key: 'feedback_full', query: '?section=feedbackFull', wait: { en: 'Full-Screen Feedback', te: 'Full-Screen Feedback' } },
];

async function capture(browser, mode, language, width, section) {
  const page = await browser.newPage({
    viewport: { width, height: 844 },
    deviceScaleFactor: 2,
    isMobile: true,
    hasTouch: true,
  });
  await page.emulateMedia({ colorScheme: mode });
  await seed(page, { mode, language });
  await page.goto(`${baseUrl}/internal/component-gallery${section.query}`, {
    waitUntil: 'domcontentloaded',
  });
  await waitText(page, 'Component Gallery');
  await shot(page, `${mode}_${language}_${width}_${section.key}`);
  await page.close();
}

(async () => {
  const server = await startServer();
  const browser = await chromium.launch({ headless: true });
  try {
    for (const width of [320, 360, 390, 430]) {
      for (const mode of ['light', 'dark']) {
        for (const language of ['en', 'te']) {
          for (const section of sections) {
            await capture(browser, mode, language, width, section);
          }
        }
      }
    }
    console.log(`Captured Phase 1 component gallery in ${outDir}`);
  } finally {
    await browser.close();
    if (server) server.close();
  }
})().catch((error) => {
  console.error(error);
  process.exit(1);
});
