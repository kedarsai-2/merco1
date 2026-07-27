const fs = require('fs');
const http = require('http');
const path = require('path');
const zlib = require('zlib');
const { chromium } = require('../../e2e/node_modules/playwright');

const rootDir = path.resolve(__dirname, '..', '..');
const webDir = path.join(rootDir, 'build', 'web');
const outDir = path.join(__dirname, 'phase05_screenshots');
const requestedBaseUrl = process.env.WEB_BASE_URL;
const port = Number(process.env.WEB_PORT || 5175);
const baseUrl = requestedBaseUrl || `http://localhost:${port}`;

let activeScenario = 'success';

fs.mkdirSync(outDir, { recursive: true });
for (const file of fs.readdirSync(outDir)) {
  if (file.endsWith('.png')) fs.unlinkSync(path.join(outDir, file));
}

function contentType(filePath) {
  if (filePath.endsWith('.js')) return 'application/javascript';
  if (filePath.endsWith('.css')) return 'text/css';
  if (filePath.endsWith('.json')) return 'application/json';
  if (filePath.endsWith('.png')) return 'image/png';
  if (filePath.endsWith('.svg')) return 'image/svg+xml';
  if (filePath.endsWith('.wasm')) return 'application/wasm';
  return 'text/html';
}

function article({
  id = 'live-feed-001',
  title = 'Fixture API story confirms live feed loading',
  imageUrl = `${baseUrl}/fixtures/live-image.png`,
} = {}) {
  return {
    id,
    title,
    slug: id,
    excerpt:
      'This story came from the Phase 0.5 fixture API, not local sample fallback content.',
    content:
      'This story came from the Phase 0.5 fixture API. It verifies headline, summary, metadata, image loading and story actions against a successful network response before design-system work begins.\n\nThe baseline uses deterministic data so screenshots can be compared without masking API unavailable states as genuine live news.',
    categoryId: '1',
    categoryName: 'Politics',
    categorySlug: 'politics',
    regionName: 'Guntur',
    imageUrl,
    authorName: 'Phase 0.5 Fixture',
    breaking: true,
    featured: true,
    publishedAt: '2026-07-26T08:30:00.000Z',
    likeCount: 42,
    commentCount: 7,
  };
}

const liveArticles = [
  article(),
  article({
    id: 'live-feed-002',
    title: 'Second fixture story keeps the feed scrollable',
  }),
];

const fixturePng = Buffer.from(
  'iVBORw0KGgoAAAANSUhEUgAAAMgAAABkCAIAAAD2HxkiAAABYklEQVR4nO3SwQnAIBQEQffdhv2nBXvIYITwYGCqp8vM7M7g3j0A8C8BEQQiCEQQiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQAQBiCAQQSCCQASB4QFkTwLthjzJJQAAAABJRU5ErkJggg==',
  'base64',
);

const liveImagePng = createOpaquePng(320, 180);

function createOpaquePng(width, height) {
  const signature = Buffer.from([
    0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a,
  ]);
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(width, 0);
  ihdr.writeUInt32BE(height, 4);
  ihdr[8] = 8;
  ihdr[9] = 2;
  ihdr[10] = 0;
  ihdr[11] = 0;
  ihdr[12] = 0;

  const raw = Buffer.alloc((width * 3 + 1) * height);
  for (let y = 0; y < height; y += 1) {
    const row = y * (width * 3 + 1);
    raw[row] = 0;
    for (let x = 0; x < width; x += 1) {
      const offset = row + 1 + x * 3;
      raw[offset] = 198;
      raw[offset + 1] = Math.round(40 + (x / width) * 110);
      raw[offset + 2] = Math.round(40 + (y / height) * 70);
    }
  }

  return Buffer.concat([
    signature,
    pngChunk('IHDR', ihdr),
    pngChunk('IDAT', zlib.deflateSync(raw)),
    pngChunk('IEND', Buffer.alloc(0)),
  ]);
}

function pngChunk(type, data) {
  const typeBuffer = Buffer.from(type);
  const length = Buffer.alloc(4);
  length.writeUInt32BE(data.length, 0);
  const crc = Buffer.alloc(4);
  crc.writeUInt32BE(crc32(Buffer.concat([typeBuffer, data])), 0);
  return Buffer.concat([length, typeBuffer, data, crc]);
}

function crc32(buffer) {
  let crc = 0xffffffff;
  for (const byte of buffer) {
    crc ^= byte;
    for (let bit = 0; bit < 8; bit += 1) {
      crc = crc & 1 ? 0xedb88320 ^ (crc >>> 1) : crc >>> 1;
    }
  }
  return (crc ^ 0xffffffff) >>> 0;
}

function writeJson(res, statusCode, body) {
  res.writeHead(statusCode, {
    'Content-Type': 'application/json',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'content-type, authorization',
  });
  res.end(JSON.stringify(body));
}

function handleApi(req, res, url) {
  if (req.method === 'OPTIONS') {
    writeJson(res, 204, {});
    return true;
  }

  if (activeScenario === 'timeout' || activeScenario === 'skeleton') {
    setTimeout(() => writeJson(res, 504, { message: 'Fixture timeout' }), 8000);
    return true;
  }

  if (activeScenario === 'server-error') {
    writeJson(res, 503, { message: 'Fixture API server unavailable' });
    return true;
  }

  if (url.pathname === '/v1/categories') {
    writeJson(res, 200, [{ id: '1', name: 'Politics', slug: 'politics' }]);
    return true;
  }

  if (url.pathname === '/v1/articles') {
    if (activeScenario === 'empty') {
      writeJson(res, 200, { articles: [] });
      return true;
    }
    if (activeScenario === 'failed-image') {
      writeJson(res, 200, {
        articles: [
          article({
            id: 'failed-image-001',
            title: 'Fixture story exercises failed image fallback',
            imageUrl: `${baseUrl}/fixtures/missing-image.png`,
          }),
        ],
      });
      return true;
    }
    writeJson(res, 200, { articles: liveArticles });
    return true;
  }

  if (url.pathname.startsWith('/v1/articles/')) {
    const id = decodeURIComponent(url.pathname.split('/').pop());
    const found =
      liveArticles.find((item) => item.id === id) ||
      (id === 'failed-image-001'
        ? article({
            id,
            title: 'Fixture story exercises failed image fallback',
            imageUrl: `${baseUrl}/fixtures/missing-image.png`,
          })
        : null);
    if (found) writeJson(res, 200, found);
    else writeJson(res, 404, { message: "This story isn't available anymore." });
    return true;
  }

  if (url.pathname === '/v1/search') {
    writeJson(res, 200, { results: liveArticles });
    return true;
  }

  if (url.pathname === '/v1/search/suggestions') {
    writeJson(res, 200, { suggestions: ['Politics', 'Guntur', 'Weather'] });
    return true;
  }

  if (url.pathname === '/v1/notifications') {
    writeJson(res, 200, {
      notifications: [
        {
          id: 'notice-1',
          title: 'Fixture breaking alert',
          body: 'Tap to open the fixture article.',
          articleId: 'live-feed-001',
          isRead: false,
          createdAt: '2026-07-26T08:35:00.000Z',
        },
      ],
    });
    return true;
  }

  writeJson(res, 404, { message: 'Fixture endpoint not found' });
  return true;
}

function startServer() {
  if (requestedBaseUrl) return Promise.resolve(null);
  const server = http.createServer((req, res) => {
    const url = new URL(req.url, baseUrl);

    if (url.pathname === '/fixtures/live-image.png') {
      res.writeHead(200, {
        'Content-Type': 'image/png',
        'Access-Control-Allow-Origin': '*',
        'Content-Length': liveImagePng.length,
      });
      res.end(liveImagePng);
      return;
    }
    if (url.pathname === '/fixtures/missing-image.png') {
      res.writeHead(404, { 'Content-Type': 'text/plain' });
      res.end('missing image');
      return;
    }
    if (url.pathname.startsWith('/v1/')) {
      handleApi(req, res, url);
      return;
    }

    const scenario = url.searchParams.get('baselineScenario');
    if (scenario) activeScenario = scenario;
    else if (!url.pathname.includes('.')) activeScenario = 'success';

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
  return new Promise((resolve) => {
    server.listen(port, () => resolve(server));
  });
}

function device() {
  return {
    viewport: { width: 390, height: 844 },
    deviceScaleFactor: 2,
    isMobile: true,
    hasTouch: true,
  };
}

async function textContent(page) {
  return page.evaluate(
    () =>
      document.body.innerText ||
      document.querySelector('flt-semantics-host')?.textContent ||
      '',
  );
}

async function waitText(page, text, timeout = 30000) {
  try {
    await page.waitForFunction(
      (needle) =>
        document.body.innerText.includes(needle) ||
        (document.querySelector('flt-semantics-host')?.textContent || '').includes(
          needle,
        ),
      text,
      { timeout },
    );
  } catch (error) {
    console.error(`waitText failed for "${text}" at ${page.url()}`);
    console.error((await textContent(page)).slice(0, 700));
    throw error;
  }
  await page.waitForTimeout(2500);
}

async function seed(page, { mode, language = 'en', onboarding = true, otpEmail }) {
  await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
  await page.evaluate(
    ({ mode, language, onboarding, otpEmail }) => {
      localStorage.clear();
      sessionStorage.clear();
      const pref = (key, value) =>
        localStorage.setItem(`flutter.${key}`, JSON.stringify(value));
      pref('theme_mode', mode);
      pref('language_code', language);
      pref('feed_gesture_coach_seen', true);
      if (onboarding) {
        pref('onboarding_complete', true);
        pref('district', 'Guntur');
      }
      if (otpEmail) {
        pref('pending_otp_email', otpEmail);
      }
    },
    { mode, language, onboarding, otpEmail },
  );
}

async function openSeeded(page, route, seedOptions, waitFor) {
  await seed(page, seedOptions);
  await page.goto(`${baseUrl}${route}`, { waitUntil: 'domcontentloaded' });
  if (waitFor) await waitText(page, waitFor);
}

async function shot(page, name) {
  const viewport = page.viewportSize();
  await page.screenshot({
    path: path.join(outDir, `${name}.png`),
    fullPage: false,
    clip: {
      x: 0,
      y: 0,
      width: viewport.width,
      height: viewport.height,
    },
  });
}

async function assertNoHorizontalGutter(page, label) {
  const dims = await page.evaluate(() => {
    const offenders = Array.from(document.querySelectorAll('body *'))
      .map((element) => {
        const rect = element.getBoundingClientRect();
        return {
          tag: element.tagName,
          id: element.id,
          className: element.className?.toString(),
          left: Math.round(rect.left),
          right: Math.round(rect.right),
          width: Math.round(rect.width),
        };
      })
      .filter((rect) => rect.right > window.innerWidth + 2)
      .filter((rect) => !(rect.tag === 'P' && rect.width > 10000))
      .filter((rect) => !rect.tag.startsWith('FLT-SEMANTICS'))
      .slice(0, 10);
    return {
      innerWidth: window.innerWidth,
      clientWidth: document.documentElement.clientWidth,
      docScrollWidth: document.documentElement.scrollWidth,
      bodyScrollWidth: document.body.scrollWidth,
      offenders,
    };
  });
  if (
    dims.docScrollWidth > dims.innerWidth + 2 ||
    dims.clientWidth > dims.innerWidth + 2 ||
    dims.offenders.length > 0
  ) {
    throw new Error(`${label} overflows viewport: ${JSON.stringify(dims)}`);
  }
}

async function captureOnboarding(browser, mode) {
  const page = await browser.newPage(device());
  await page.emulateMedia({ colorScheme: mode });
  await openSeeded(page, '/language', { mode, onboarding: false }, 'Select Language');
  await shot(page, `${mode}_language`);

  await page.getByText('English').first().click();
  await waitText(page, 'Select District');
  await shot(page, `${mode}_district`);

  await page.getByText('Guntur').first().click();
  await page.getByText('Continue').first().click();
  await waitText(page, 'Select Your Interests');
  await shot(page, `${mode}_interests`);

  for (const point of [
    [55, 165],
    [140, 165],
    [70, 204],
  ]) {
    await page.mouse.click(point[0], point[1]);
    await page.waitForTimeout(200);
  }
  await page.getByText('Continue').first().click();
  await waitText(page, 'Stay Updated');
  await shot(page, `${mode}_notification_onboarding`);
  await page.close();
}

async function captureMain(browser, mode) {
  const page = await browser.newPage(device());
  await page.emulateMedia({ colorScheme: mode });
  const seeded = { mode, onboarding: true };

  const routes = [
    ['login', '/login', 'Sign in'],
    ['otp', '/otp', 'Verify code', { ...seeded, otpEmail: 'baseline@example.com' }],
    ['home', '/home', 'Fixture API story confirms live feed loading'],
    ['search', '/search', 'Search'],
    ['alerts', '/notifications', 'Sign in for alerts'],
    ['saved_stories', '/bookmarks', 'Saved Stories'],
    ['profile', '/profile', 'Profile'],
    ['settings', '/settings', 'Settings'],
    ['appearance', '/appearance', 'Appearance'],
    ['privacy', '/privacy', 'Privacy'],
    ['about', '/about', 'About'],
    ['article_loaded', '/article/live-feed-001', 'Fixture API story confirms live feed loading'],
    ['article_error_offline', '/article/offline-article?baselineScenario=server-error', 'Network request timed out'],
  ];

  for (const [name, route, waitFor, customSeed] of routes) {
    console.log(`capture ${mode}_${name}`);
    await openSeeded(page, route, customSeed || seeded, waitFor);
    await assertNoHorizontalGutter(page, `${mode}_${name}`);
    await shot(page, `${mode}_${name}`);
  }
  await page.close();
}

async function captureFeedStates(browser) {
  const page = await browser.newPage(device());
  await page.emulateMedia({ colorScheme: 'light' });
  const seeded = { mode: 'light', onboarding: true };

  await seed(page, seeded);
  await page.goto(`${baseUrl}/home?baselineScenario=skeleton`, {
    waitUntil: 'domcontentloaded',
  });
  await page.waitForTimeout(500);
  await shot(page, 'feed_skeleton_loading');

  await openSeeded(page, '/home?baselineScenario=success', seeded, 'Fixture API story confirms live feed loading');
  await shot(page, 'feed_success_story_and_image');

  await openSeeded(page, '/home?baselineScenario=failed-image', seeded, 'Fixture story exercises failed image fallback');
  await page.waitForTimeout(1800);
  await shot(page, 'feed_failed_image_fallback');

  await openSeeded(page, '/home?baselineScenario=timeout', seeded, 'API timeout - showing sample stories');
  await shot(page, 'feed_api_timeout');

  await page.context().setOffline(true);
  await waitText(page, 'Offline');
  await shot(page, 'feed_offline_state');
  await page.context().setOffline(false);

  await openSeeded(page, '/home?baselineScenario=empty', seeded, 'No stories yet');
  await shot(page, 'feed_empty_state');

  await page.close();
}

async function captureLocaleAndScale(browser) {
  const page = await browser.newPage(device());
  await openSeeded(page, '/home', { mode: 'light', language: 'en' }, 'Fixture API story confirms live feed loading');
  await shot(page, 'english_default_text_home');

  await openSeeded(page, '/language', { mode: 'light', language: 'te', onboarding: false }, 'భాషను ఎంచుకోండి');
  await page.getByText('తెలుగు').first().click();
  await waitText(page, 'జిల్లా ఎంచుకోండి');
  await shot(page, 'telugu_default_text_onboarding');

  await openSeeded(page, '/article/live-feed-001', { mode: 'light', language: 'te' }, 'Fixture API story confirms live feed loading');
  await shot(page, 'telugu_default_text_article');

  await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
  const persistedLanguage = await page.evaluate(() =>
    JSON.parse(localStorage.getItem('flutter.language_code') || 'null'),
  );
  if (persistedLanguage !== 'te') {
    throw new Error(`Telugu preference did not persist: ${persistedLanguage}`);
  }

  await openSeeded(page, '/article/live-feed-001?textScale=2.0', { mode: 'light', language: 'en' }, 'Fixture API story confirms live feed loading');
  await shot(page, 'text_scale_200_article');
  await page.close();
}

async function verifyViewportWidths(browser) {
  for (const width of [360, 390, 430]) {
    for (const route of ['/home', '/profile']) {
      const page = await browser.newPage({
        viewport: { width, height: 844 },
        deviceScaleFactor: 2,
        isMobile: true,
        hasTouch: true,
      });
      await page.emulateMedia({ colorScheme: 'dark' });
      await openSeeded(
        page,
        route,
        { mode: 'dark', onboarding: true },
        route === '/home' ? 'Fixture API story confirms live feed loading' : 'Profile',
      );
      await assertNoHorizontalGutter(page, `dark_${route}_${width}`);
      await page.close();
    }
  }
}

(async () => {
  const server = await startServer();
  const browser = await chromium.launch({ headless: true });
  try {
    for (const mode of ['light', 'dark']) {
      await captureOnboarding(browser, mode);
      await captureMain(browser, mode);
    }
    await captureFeedStates(browser);
    await captureLocaleAndScale(browser);
    await verifyViewportWidths(browser);
    console.log(`Captured Phase 0.5 screenshots in ${outDir}`);
  } finally {
    await browser.close();
    if (server) server.close();
  }
})().catch((error) => {
  console.error(error);
  process.exit(1);
});
