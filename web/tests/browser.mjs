import {once} from 'node:events';
import {chromium} from 'playwright-core';
import {spawn} from 'node:child_process';
import assert from 'node:assert/strict';

const server = spawn('python3', ['-u','-m','http.server','8364','--bind','127.0.0.1','--directory','build/site']);
let browser;
try {
  await once(server.stdout,'data');
  browser = await chromium.launch({executablePath: process.env.CHROME_PATH || '/usr/bin/google-chrome'});
  const page = await browser.newPage({viewport:{width:1280,height:900}});
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  await page.goto('http://127.0.0.1:8364/');
  const ready = async status => {
    await page.waitForSelector('#status[data-state="'+status+'"]',{timeout:10000});
  };
  await ready('accepted');
  const lines = page.locator('#canvas svg g');
  assert.equal(await lines.count(),4);
  await lines.nth(1).click();
  assert.match(await page.locator('#detail').innerText(),/Forward type raising/);
  const download = page.waitForEvent('download');
  await page.click('#save');
  assert.equal((await download).suggestedFilename(),'derivation.svg');
  const presets = page.locator('#presets button');
  for (let i=1;i<await presets.count();i++) {
    await presets.nth(i).click();
    await ready(i===6 ? 'rejected':'accepted');
  }
  await page.fill('#input','x : S//NP');
  await page.click('#run');
  await ready('invalid');
  assert.equal(await lines.count(),0);
  await page.setViewportSize({width:390,height:840});
  await presets.first().click();
  await ready('accepted');
  assert(await page.evaluate(()=>document.documentElement.scrollWidth <= innerWidth));
  await page.getByRole('link',{name:'Paper'}).click();
  assert(await page.locator('math').count() > 200);
  assert.match(await page.locator('body').innerText(),/Small model/);
  await page.getByRole('link',{name:'Theories'}).click();
  await page.getByText('Tree_Parser',{exact:true}).click();
  assert.match(await page.locator('body').innerText(),/licensed_tree_existence/);
  assert.deepEqual(errors,[]);
  console.log('Browser presets, SVG, input errors, mobile layout and theory links passed.');
} finally {
  await browser?.close();
  server.kill();
}
