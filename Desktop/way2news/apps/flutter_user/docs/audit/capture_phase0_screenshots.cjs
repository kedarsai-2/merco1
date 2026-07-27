const { chromium } = require('../../e2e/node_modules/playwright');

const baseUrl = process.env.WEB_BASE_URL || 'http://localhost:5175';
const outDir = 'docs/audit/phase0_screenshots';

const screens = [
  { name: 'language', route: '/language', onboarding: false, wait: 'Choose your language' },
  { name: 'district', route: '/district', onboarding: false, wait: 'Select your district' },
  { name: 'interests', route: '/interests', onboarding: false, wait: 'Choose your interests' },
  { name: 'onboarding_notifications', route: '/onboarding/notifications', onboarding: false, wait: 'Get breaking news alerts' },
  { name: 'login', route: '/login', onboarding: true, wait: 'Sign in' },
  { name: 'home', route: '/home', onboarding: true, wait: 'Way2News' },
  { name: 'search', route: '/search', onboarding: true, wait: 'Search' },
  { name: 'notifications', route: '/notifications', onboarding: true, wait: 'Sign in for alerts' },
  { name: 'bookmarks', route: '/bookmarks', onboarding: true, wait: 'Saved Stories' },
  { name: 'profile', route: '/profile', onboarding: true, wait: 'Profile' },
  { name: 'settings', route: '/settings', onboarding: true, wait: 'Settings' },
  { name: 'appearance', route: '/appearance', onboarding: true, wait: 'Appearance' },
  { name: 'privacy', route: '/privacy', onboarding: true, wait: 'Privacy' },
  { name: 'about', route: '/about', onboarding: true, wait: 'About' },
  { name: 'article_detail', route: '/article/art-001', onboarding: true, wait: 'irrigation package' },
  { name: 'comments', route: '/comments/art-001', onboarding: true, wait: 'Comments' },
];

async function waitForFlutter(page, waitText) {
  await page.waitForSelector('flt-semantics-host', {
    timeout: 60000,
    state: 'attached',
  });
  try {
    await page.waitForFunction(
      (needle) => document.body.innerText.includes(needle) ||
        (document.querySelector('flt-semantics-host')?.textContent || '').includes(needle),
      waitText,
      { timeout: 8000 },
    );
  } catch (error) {
    process.stdout.write(`missing wait text: ${waitText}\n`);
  }
  await page.waitForTimeout(1800);
}

async function capture(mode, screen) {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage({
    viewport: { width: 390, height: 844 },
    deviceScaleFactor: 2,
    isMobile: true,
    hasTouch: true,
  });
  await page.route('**/*', async (route) => {
    if (route.request().isNavigationRequest()) {
      await route.fulfill({
        path: 'build/web/index.html',
        contentType: 'text/html',
      });
      return;
    }
    await route.continue();
  });

  await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
  await page.evaluate(({ mode, onboarding }) => {
    localStorage.clear();
    sessionStorage.clear();
    const pref = (key, value) =>
      localStorage.setItem(`flutter.${key}`, JSON.stringify(value));
    pref('theme_mode', mode);
    pref('language_code', 'en');
    pref('onboarding_complete', onboarding);
    pref('feed_gesture_coach_seen', true);
  }, { mode, onboarding: screen.onboarding });

  await page.goto(`${baseUrl}${screen.route}`, { waitUntil: 'domcontentloaded' });
  await waitForFlutter(page, screen.wait);
  await page.screenshot({ path: `${outDir}/${mode}_${screen.name}.png`, fullPage: true });
  await browser.close();
}

(async () => {
  for (const mode of ['light', 'dark']) {
    for (const screen of screens) {
      process.stdout.write(`capture ${mode} ${screen.name}\n`);
      await capture(mode, screen);
    }
  }
})().catch((error) => {
  console.error(error);
  process.exit(1);
});
