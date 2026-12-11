// エミュレータ内のアプリ画面（WebView）でJSを実行する（動作確認用）
import { chromium } from 'playwright-core';
const b = await chromium.connectOverCDP('http://localhost:9222');
const page = b.contexts()[0].pages()[0];
console.log(await page.evaluate(process.argv[2] + ';JSON.stringify({run:!!run,mode:cfg.mode,sec:cfg.sec})'));
process.exit(0);
