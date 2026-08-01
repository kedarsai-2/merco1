import { cli, Strategy } from '@jackwener/opencli/registry';

cli({
  site: 'way2news',
  name: 'admin-dashboard',

  access: 'read',
  description: 'Smoke-test Way2News Admin Dashboard shell, navigation, and dashboard metrics',

  domain: 'localhost',
  strategy: Strategy.UI,
  browser: true,

  columns: ['title', 'heading', 'nav_count', 'metric_cards', 'url'],

  func: async (page, args) => {
    const baseUrl = String(args?.[0] ?? 'http://localhost:4173').replace(/\/$/, '');
    await page.goto(`${baseUrl}/dashboard`);
    await page.wait(2);

    const result = await page.evaluate(`
      (() => {
        const heading = document.querySelector('h1')?.textContent?.trim() ?? '';
        const navLinks = document.querySelectorAll('aside nav a').length;
        const metricCards = document.querySelectorAll('main h3, main .text-2xl').length;
        return {
          title: document.title,
          heading,
          nav_count: navLinks,
          metric_cards: metricCards,
          url: location.href,
        };
      })()
    `);

    if (!result.heading || result.nav_count < 5) {
      throw new Error(`Admin dashboard smoke failed: heading="${result.heading}" nav=${result.nav_count}`);
    }

    return [result];
  },
});
