// Starts a flisk-searx sandbox on E2B whose port link is public, that pauses after 10 idle minutes and wakes on the
// next request (about 1 s), then writes the searx token into it. Prints only the sandbox id and URL.
// Needs: `bunx @e2b/cli auth login` once (it uses that login), `bun add e2b`, and the token in the file named by
// SEARX_TOKEN_FILE (make it with: umask 077; openssl rand -hex 24 > token). See e2b/README.md.
import { Sandbox } from 'e2b';
import { readFileSync } from 'node:fs';
import { homedir } from 'node:os';
const cfg = JSON.parse(readFileSync(`${homedir()}/.e2b/config.json`, 'utf8'));
const auth = { apiHeaders: { Authorization: `Bearer ${cfg.tokens.access_token}`, 'X-Team-ID': cfg.projectId }, ...(cfg.projectDomain ? { domain: cfg.projectDomain } : {}) };
const token = readFileSync(process.env.SEARX_TOKEN_FILE || 'token', 'utf8').trim();
if (token.length < 24) throw new Error('the token file needs 24+ characters');
const sbx = await Sandbox.create('flisk-searx', { ...auth, timeoutMs: 10 * 60_000, network: { allowPublicTraffic: true }, lifecycle: { onTimeout: 'pause', autoResume: true } });
await sbx.files.write('/tmp/.searx-token', token);
await sbx.commands.run('chmod 600 /tmp/.searx-token');
console.log(sbx.sandboxId, `https://${sbx.getHost(8080)}`);
