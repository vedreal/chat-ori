// ChatOri build step (Vercel): generate config.js from environment variables.
// The Supabase URL and anon key NEVER live in this repo. Set them in the
// Vercel dashboard: Project Settings -> Environment Variables.
//   SUPABASE_URL      -> https://xxxx.supabase.co
//   SUPABASE_ANON_KEY -> eyJhbGciOi...
// The build fails loudly if either is missing, so a deploy without them
// can never silently ship an empty config.
const fs = require('fs');

const url = (process.env.SUPABASE_URL || '').trim();
const key = (process.env.SUPABASE_ANON_KEY || '').trim();

if (!url || !key) {
  console.error('Build gagal: set SUPABASE_URL dan SUPABASE_ANON_KEY di Environment Variables Vercel.');
  process.exit(1);
}

const out =
  '// Generated at deploy time from Vercel env vars. Do not edit.\n' +
  'window.CHATORI_CONFIG = {\n' +
  '  url: ' + JSON.stringify(url) + ',\n' +
  '  key: ' + JSON.stringify(key) + '\n' +
  '};\n';

fs.writeFileSync('config.js', out);
console.log('config.js generated from env vars.');
