import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import { issues, newIssue } from './src/issues.ts';

const guides = (label, directory) => ({
  label,
  collapsed: true,
  items: [{ autogenerate: { directory } }],
});

export default defineConfig({
  site: `https://${process.env.PAGES_HOST || 'fika-plugins.skick.xyz'}`,
  base: process.env.PAGES_BASE_PATH || '/',
  trailingSlash: 'always',
  integrations: [
    starlight({
      title: 'Fika Plugins',
      favicon: '/fika.svg',
      logo: { src: './public/fika.svg', alt: '' },
      head: [{ tag: 'meta', attrs: { name: 'color-scheme', content: 'light dark' } }],
      customCss: ['./src/styles/docs.css'],
      social: [{ icon: 'github', label: 'GitHub issues', href: issues }],
      components: { EditLink: './src/components/IssueLinks.astro' },
      sidebar: [
        { slug: 'index' },
        guides('FikaAnalytics', 'analytics'),
        guides('FikaLeaderboards', 'leaderboards'),
        guides('FikaIntegrations', 'integrations'),
        guides('FikaAdmin', 'admin'),
        guides('FikaMerchant', 'merchant'),
        guides('Developer API', 'developers'),
        { slug: 'releases' },
        { label: 'Report an issue', link: newIssue },
      ],
    }),
  ],
});
