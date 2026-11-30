import { existsSync, readFileSync } from 'node:fs'
import { defineConfig, type Plugin } from 'vite'
import react from '@vitejs/plugin-react'
import { lessonSteps } from './src/lib/lessonAnalytics.ts'

/**
 * Writes the Google tag into index.html itself when VITE_GA_ID is set, so the tag is in the
 * page source on every route (crawlers and tag checkers read the HTML, not the running app).
 * Page views are sent from the router (src/lib/analytics.ts), so the config disables the automatic one.
 */
function googleTag(id: string | undefined): Plugin {
  return {
    name: 'google-tag',
    transformIndexHtml() {
      // Old bookmarks included the pick in the query. Move it into browser history
      // before the Google tag starts, even on direct loads and refreshes.
      const lessonBootstrap = {
        tag: 'script', injectTo: 'head-prepend' as const,
        children: `if (/\\/lesson\\/*$/i.test(location.pathname)) {
          const params = new URLSearchParams(location.search);
          const step = params.get('step');
          const query = ${JSON.stringify(lessonSteps)}.includes(step) ? '?step=' + step +
            (params.get('subject') === 'math' ? '&subject=math' : '') : '';
          const state = history.state || {};
          const choice = params.get('choice');
          if (/^[A-D]$/.test(choice)) state.usr = {...state.usr, choice};
          if (location.search !== query || location.hash) history.replaceState(state, '', location.pathname + query);
        }`,
      }
      if (!id) return [lessonBootstrap]
      return [lessonBootstrap,
        { tag: 'script', attrs: { async: true, src: `https://www.googletagmanager.com/gtag/js?id=${id}` }, injectTo: 'head-prepend' },
        {
          tag: 'script',
          children: `window.dataLayer=window.dataLayer||[];function gtag(){dataLayer.push(arguments);}gtag('js',new Date());gtag('config','${id}',{send_page_view:false});`,
          injectTo: 'head-prepend',
        },
      ]
    },
  }
}

// A custom domain is turned on by adding public/CNAME (GitHub Pages reads the same file): the build then
// serves from the domain root and uses it as the site URL, whatever the workflow passes.
const cname = existsSync('public/CNAME') ? readFileSync('public/CNAME', 'utf8').trim() : ''
if (cname) process.env.VITE_SITE_URL = `https://${cname}`

// VITE_BASE lets the same build run at a sub-path (GitHub Pages: /unlockdrill/) or at the root of a custom domain.
function installedApp(): Plugin {
  return {
    name: 'installed-app-assets',
    transformIndexHtml: {
      order: 'pre',
      handler() {
        return '<!doctype html><html lang="en"><head><meta charset="utf-8"><title>UnlockDrill</title></head>' +
          '<body><script type="module" src="/src/lib/iosServices.ts"></script></body></html>';
      },
    },
    generateBundle() {
      this.emitFile({ type: 'asset', fileName: 'questions.sat.json', source: readFileSync('src/content/questions.sat.json') });

    },
  };
}

export default defineConfig(({ mode }) => ({
  base: cname ? '/' : process.env.VITE_BASE || '/',
  build: { outDir: mode === 'ios' ? 'dist-ios' : 'dist' },
  plugins: [react(), mode !== 'ios' && googleTag(process.env.VITE_GA_ID), mode === 'ios' && installedApp()],
}))
