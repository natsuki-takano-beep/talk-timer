// エミュレータ内のアプリ画面（WebView）でJSを実行する（動作確認用、CDPを直接使う）
const list = await (await fetch('http://localhost:9222/json')).json();
const pg = list.find(p => p.type === 'page') || list[0];
const ws = new WebSocket(pg.webSocketDebuggerUrl);
await new Promise(r => ws.addEventListener('open', r, { once: true }));
const B = t => `[...document.querySelectorAll('button')].filter(b=>b.offsetParent&&b.textContent.replace(/\\s/g,'').includes('${t}'))[0].click()`;
const acts = { start30: `document.getElementById('tabS').click();${B('30秒')};document.getElementById('go').click()`, noaudio: `window.AudioContext=undefined;window.webkitAudioContext=undefined`, tabS: `document.getElementById('tabS').click()`, reset: `localStorage.removeItem('tt_run');location.reload()` };
const expr = (acts[process.argv[2]] || process.argv[2]) + ';JSON.stringify({vis:document.visibilityState,text:document.body.innerText.slice(0,120)})';
ws.send(JSON.stringify({ id: 1, method: 'Runtime.evaluate', params: { expression: expr, awaitPromise: true, returnByValue: true } }));
ws.addEventListener('message', e => { const m = JSON.parse(e.data); if (m.id === 1) { console.log(JSON.stringify(m.result)); process.exit(0); } });
setTimeout(() => { console.log('timeout'); process.exit(1); }, 10000);
