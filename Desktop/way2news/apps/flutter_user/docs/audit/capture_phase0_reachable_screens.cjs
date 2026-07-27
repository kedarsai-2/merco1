const { chromium } = require('../../e2e/node_modules/playwright');

const baseUrl = process.env.WEB_BASE_URL || 'http://localhost:5175';
const outDir = 'docs/audit/phase0_screenshots';

async function waitText(page, text, timeout = 30000) {
  await page.waitForFunction(
    (needle) => document.body.innerText.includes(needle) ||
      (document.querySelector('flt-semantics-host')?.textContent || '').includes(needle),
    text,
    { timeout },
  );
  await page.waitForTimeout(700);
}

async function newPage(browser, mode, onboardingComplete) {
  const page = await browser.newPage({
    viewport: { width: 390, height: 844 },
    deviceScaleFactor: 2,
    isMobile: true,
    hasTouch: true,
  });
  await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
  await page.evaluate(({ mode, onboardingComplete }) => {
    localStorage.clear();
    sessionStorage.clear();
    const pref = (key, value) =>
      localStorage.setItem(`flutter.${key}`, JSON.stringify(value));
    pref('theme_mode', mode);
    pref('language_code', 'en');
    pref('feed_gesture_coach_seen', true);
    if (onboardingComplete) {
      pref('onboarding_complete', true);
      pref('district', 'Guntur');
    }
  }, { mode, onboardingComplete });
  await page.reload({ waitUntil: 'domcontentloaded' });
  return page;
}

async function captureOnboarding(browser, mode) {
  const page = await newPage(browser, mode, false);
  await waitText(page, 'Choose your language');
  await page.screenshot({ path: `${outDir}/${mode}_language.png`, fullPage: true });
  await page.getByText('English').first().click();
  await page.waitForTimeout(1200);
  await page.screenshot({ path: `${outDir}/${mode}_district.png`, fullPage: true });
  await page.mouse.click(102, 178);
  await page.waitForTimeout(400);
  await page.mouse.click(195, 808);
  await page.waitForTimeout(1200);
  await page.screenshot({ path: `${outDir}/${mode}_interests.png`, fullPage: true });
  for (const point of [[55, 140], [140, 140], [65, 177]]) {
    await page.mouse.click(point[0], point[1]);
    await page.waitForTimeout(200);
  }
  await page.mouse.click(195, 360);
  await page.waitForTimeout(1200);
  await page.screenshot({ path: `${outDir}/${mode}_onboarding_notifications.png`, fullPage: true });
  await page.close();
}

async function captureShell(browser, mode) {
  const page = await newPage(browser, mode, true);
  await page.waitForTimeout(3500);
  await page.screenshot({ path: `${outDir}/${mode}_home.png`, fullPage: true });

  const tabs = [
    ['Search', 'search'],
    ['Alerts', 'notifications'],
    ['Saved', 'bookmarks'],
    ['Profile', 'profile'],
  ];
  for (const [label, name] of tabs) {
    await page.getByText(label).last().click();
    await page.waitForTimeout(1200);
    await page.screenshot({ path: `${outDir}/${mode}_${name}.png`, fullPage: true });
  }

  await page.mouse.click(370, 28);
  await page.waitForTimeout(1200);
  await page.screenshot({ path: `${outDir}/${mode}_settings.png`, fullPage: true });
  await page.getByText('Appearance').first().click();
  await page.waitForTimeout(1200);
  await page.screenshot({ path: `${outDir}/${mode}_appearance.png`, fullPage: true });
  await page.goBack();
  await page.waitForTimeout(700);
  await page.getByText('Privacy').first().click();
  await page.waitForTimeout(1200);
  await page.screenshot({ path: `${outDir}/${mode}_privacy.png`, fullPage: true });
  await page.goBack();
  await page.waitForTimeout(700);
  await page.getByText('About').first().click();
  await page.waitForTimeout(1200);
  await page.screenshot({ path: `${outDir}/${mode}_about.png`, fullPage: true });
  await page.close();
}

async function captureLogin(browser, mode) {
  const page = await newPage(browser, mode, true);
  await page.waitForTimeout(1500);
  await page.getByText('Profile').last().click();
  await page.waitForTimeout(700);
  await page.getByText('Sign In').first().click();
  await page.waitForTimeout(1200);
  await page.screenshot({ path: `${outDir}/${mode}_login.png`, fullPage: true });
  await page.close();
}

(async () => {
  const browser = await chromium.launch({ headless: true });
  for (const mode of ['light', 'dark']) {
    process.stdout.write(`reachable ${mode} onboarding\n`);
    await captureOnboarding(browser, mode);
    process.stdout.write(`reachable ${mode} shell\n`);
    await captureShell(browser, mode);
    process.stdout.write(`reachable ${mode} login\n`);
    await captureLogin(browser, mode);
  }
  await browser.close();
})().catch((error) => {
  console.error(error);
  process.exit(1);
});
