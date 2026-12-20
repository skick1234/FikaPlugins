import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import { issues, newIssue } from './src/issues.ts';

export default defineConfig({
  site: `https://${process.env.PAGES_HOST || 'fika-plugins.skick.xyz'}`,
  base: process.env.PAGES_BASE_PATH || '/',
  trailingSlash: 'always',
  redirects: {
    '/': '/analytics/setup/',
  },
  integrations: [
    starlight({
      title: 'Fika Plugins',
      favicon: '/favicon.svg',
      logo: { src: './src/assets/analytics.svg', alt: '' },
      customCss: ['./src/styles/docs.css'],
      social: [{ icon: 'github', label: 'GitHub issues', href: issues }],
      components: { EditLink: './src/components/IssueLinks.astro' },
      sidebar: [
        { label: 'FikaAnalytics', items: [{ autogenerate: { directory: 'analytics' } }] },
        { label: 'FikaAdmin', items: [{ autogenerate: { directory: 'admin' } }] },
        { label: 'FikaLeaderboards', items: [{ autogenerate: { directory: 'leaderboards' } }] },
        { label: 'FikaMerchant', items: [{ autogenerate: { directory: 'merchant' } }] },
        { label: 'Report an issue', link: newIssue },
      ],
    }),
  ],
});
