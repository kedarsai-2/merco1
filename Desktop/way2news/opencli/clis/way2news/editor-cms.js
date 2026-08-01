import { cli, Strategy } from '@jackwener/opencli/registry';

cli({
  site: 'way2news',
  name: 'editor-cms',

  access: 'read',
  description: 'Smoke-test Way2News Editor CMS pending queue and editorial shell',

  domain: 'localhost',
  strategy: Strategy.UI,
  browser: true,

  columns: ['title', 'heading', 'story_cards', 'nav_count', 'url'],

  func: async (page, args) => {
    const baseUrl = String(args?.[0] ?? 'http://localhost:4174').replace(/\/$/, '');
    await page.goto(`${baseUrl}/pending`);
    await page.wait(2);

    const result = await page.evaluate(`
      (() => {
        const heading = document.querySelector('h1')?.textContent?.trim() ?? '';
        const navLinks = document.querySelectorAll('aside nav a').length;
        const storyCards = document.querySelectorAll('main h3, main article, main .rounded-3xl').length;
        return {
          title: document.title,
          heading,
          story_cards: storyCards,
          nav_count: navLinks,
          url: location.href,
        };
      })()
    `);

    if (!result.heading || result.nav_count < 5) {
      throw new Error(`Editor CMS smoke failed: heading="${result.heading}" nav=${result.nav_count}`);
    }

    return [result];
  },
});
