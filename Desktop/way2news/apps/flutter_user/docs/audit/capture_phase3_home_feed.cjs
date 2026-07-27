const fs = require('fs');
const http = require('http');
const path = require('path');
const zlib = require('zlib');
const { chromium } = require('../../e2e/node_modules/playwright');

const rootDir = path.resolve(__dirname, '..', '..');
const webDir = path.join(rootDir, 'build', 'web');
const stage = process.env.PHASE3_STAGE || 'after';
const outDir = path.join(__dirname, 'phase3_home_feed', stage);
const port = Number(process.env.WEB_PORT || 5176);
const baseUrl = process.env.WEB_BASE_URL || `http://localhost:${port}`;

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
  if (filePath.endsWith('.wasm')) return 'application/wasm';
  return 'text/html';
}

function article({
  id = 'live-feed-001',
  title = 'Fixture API story confirms live feed loading',
  imageUrl = `${baseUrl}/fixtures/live-image.png`,
  categoryName = 'Politics',
  categorySlug = 'politics',
} = {}) {
  return {
    id,
    title,
    slug: id,
    excerpt:
      'This story came from the fixture API, not local sample fallback content.',
    content:
      'This story came from the fixture API. It verifies headline, summary, metadata, image loading and story actions against a successful network response.\n\nThe baseline uses deterministic data so screenshots can be compared without masking API unavailable states as genuine live news.',
    categoryId: '1',
    categoryName,
    categorySlug,
    regionName: 'Guntur',
    imageUrl,
    authorName: 'Fixture Reporter',
    breaking: id === 'live-feed-001',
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
    title:
      'Second fixture story has a longer headline to verify four-line wrapping on narrow phones',
    categoryName: 'District',
    categorySlug: 'local',
  }),
];

const liveImagePng = createOpaquePng(640, 360);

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
      raw[offset] = Math.round(20 + (x / width) * 50);
      raw[offset + 1] = Math.round(74 + (y / height) * 80);
      raw[offset + 2] = Math.round(130 + (x / width) * 90);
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
  if (activeScenario === 'timeout') {
    setTimeout(() => writeJson(res, 504, { message: 'Fixture timeout' }), 8000);
    return true;
  }
  if (activeScenario === 'server-error') {
    writeJson(res, 503, { message: 'Fixture API server unavailable' });
    return true;
  }
  if (url.pathname === '/v1/categories') {
    writeJson(res, 200, [
      { id: '1', name: 'Politics', slug: 'politics' },
      { id: '2', name: 'District', slug: 'local' },
    ]);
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
    const found = liveArticles.find((item) => item.id === id);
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
    writeJson(res, 200, { notifications: [] });
    return true;
  }
  writeJson(res, 404, { message: 'Fixture endpoint not found' });
  return true;
}

function startServer() {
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
    const requestedScenario = url.searchParams.get('baselineScenario');
    if (requestedScenario) activeScenario = requestedScenario;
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

async function seed(context, { mode, language = 'en', textScale } = {}) {
  await context.addInitScript(
    ({ mode, language, textScale }) => {
      localStorage.clear();
      sessionStorage.clear();
      const pref = (key, value) =>
        localStorage.setItem(`flutter.${key}`, JSON.stringify(value));
      pref('theme_mode', mode);
      pref('language_code', language);
      pref('onboarding_complete', true);
      pref('district', 'Guntur');
      pref('feed_gesture_coach_seen', true);
      if (textScale) pref('integration_text_scale', textScale);
    },
    { mode, language, textScale },
  );
  return textScale ? `&textScale=${textScale}` : '';
}

async function waitText(page, text, timeout = 45000) {
  await page.waitForFunction(
    (needle) =>
      document.body.innerText.includes(needle) ||
      (document.querySelector('flt-semantics-host')?.textContent || '').includes(
        needle,
      ),
    text,
    { timeout },
  );
  await page.waitForTimeout(1800);
}

async function capture(browser, name, options) {
  const context = await browser.newContext({
    viewport: { width: options.width, height: options.height },
    deviceScaleFactor: 2,
    isMobile: true,
    hasTouch: true,
  });
  const page = await context.newPage();
  await page.emulateMedia({ colorScheme: options.mode });
  const scaleParam = await seed(context, options);
  const connector = options.route.includes('?') ? '&' : '?';
  const targetUrl = `${baseUrl}${options.route}${scaleParam ? connector + scaleParam.slice(1) : ''}`;
  console.log(`Capturing ${name}: ${targetUrl}`);
  await page.goto(targetUrl, {
    waitUntil: 'domcontentloaded',
  });
  if (options.offline) await page.context().setOffline(true);
  if (options.waitFor) {
    await waitText(page, options.waitFor, options.timeout || 30000);
  } else {
    await page.waitForTimeout(options.settleMs || 3000);
  }
  if (options.dragY) {
    await page.mouse.move(options.width / 2, options.height * 0.72);
    await page.mouse.down();
    await page.mouse.move(options.width / 2, options.height * 0.72 - options.dragY, {
      steps: 12,
    });
    await page.mouse.up();
    await page.waitForTimeout(800);
  }
  await page.screenshot({
    path: path.join(outDir, `${name}.png`),
    fullPage: false,
    clip: { x: 0, y: 0, width: options.width, height: options.height },
  });
  await context.close();
}

(async () => {
  const server = await startServer();
  const browser = await chromium.launch({ headless: true });
  try {
    const base = { width: 390, height: 844, mode: 'light', language: 'en' };
    await capture(browser, 'light_390_success', {
      ...base,
      route: '/home?baselineScenario=success',
      waitFor: 'Fixture API story confirms live feed loading',
    });
    await capture(browser, 'dark_390_success', {
      ...base,
      mode: 'dark',
      route: '/home?baselineScenario=success',
      waitFor: 'Fixture API story confirms live feed loading',
    });
    await capture(browser, 'light_320_success', {
      ...base,
      width: 320,
      route: '/home?baselineScenario=success',
      waitFor: 'Fixture API story confirms live feed loading',
    });
    await capture(browser, 'light_430_long_headline', {
      ...base,
      width: 430,
      route: '/home?baselineScenario=success&articleId=live-feed-002',
      waitFor: 'Second fixture story has a longer headline',
    });
    await capture(browser, 'light_390_failed_image', {
      ...base,
      route: '/home?baselineScenario=failed-image',
      settleMs: 5000,
    });
    await capture(browser, 'light_390_empty', {
      ...base,
      route: '/home?baselineScenario=empty',
      settleMs: 5000,
    });
    await capture(browser, 'light_390_timeout', {
      ...base,
      route: '/home?baselineScenario=timeout',
      settleMs: 12000,
    });
    await capture(browser, 'light_390_text_scale_200', {
      ...base,
      route: '/home?baselineScenario=success',
      waitFor: 'Fixture API story confirms live feed loading',
      textScale: 2,
      dragY: 360,
    });
    console.log(`Captured Phase 3 ${stage} home feed screenshots in ${outDir}`);
  } finally {
    await browser.close();
    server.close();
  }
})().catch((error) => {
  console.error(error);
  process.exit(1);
});
