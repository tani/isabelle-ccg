import {once} from 'node:events';
import {chromium} from 'playwright-core';
import {serve} from '../serve.mjs';
import assert from 'node:assert/strict';

const server = serve();
let browser;
try {
  await once(server,'listening');
  browser = await chromium.launch({executablePath: process.env.CHROME_PATH || '/usr/bin/google-chrome'});
  const page = await browser.newPage({viewport:{width:1280,height:900}});
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  await page.goto('http://127.0.0.1:' + server.address().port + '/');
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
  await page.waitForURL('**/article.html');
  assert(await page.locator('svg.typst-frame').count() > 200);
  assert(await page.evaluate(()=>document.documentElement.scrollWidth <= innerWidth));
  const facts = page.locator('.theorem');
  for (const name of ['subformula_property', 'harmonic_vocabulary', 'small_model_property',
    'Cgt', 'Cgtb', 'Cgtbbx', 'tree_existence', 'licensed_tree_existence',
    'parse_tree_sound', 'tree_parser_correct', 'decide_iff']) {
    const fact = facts.filter({hasText: new RegExp('\\b' + name + '\\b')});
    assert.equal(await fact.locator('svg.typst-frame').count(), 1, name);
  }
  assert.equal(await page.locator('a[href^="#thm-"]').count(), 3);
  for (const link of await page.locator('a[href^="#thm-"]').all()) {
    const target = await link.getAttribute('href');
    await link.click();
    assert.equal(await page.locator(target).count(), 1);
    assert.equal(new URL(page.url()).hash, target);
  }
  const pdf = await page.request.get(new URL(await page.getByRole('link',{name:'PDF'}).getAttribute('href'),page.url()).href);
  assert.equal((await pdf.body()).subarray(0,5).toString(), '%PDF-');
  assert.match(await page.locator('body').innerText(),/Small model/);
  await page.getByRole('link',{name:'Theories'}).click();
  await page.getByText('Tree_Parser',{exact:true}).click();
  await page.waitForURL('**/Tree_Parser.html');
  assert.match(await page.locator('body').innerText(),/licensed_tree_existence/);
  assert.deepEqual(errors,[]);
  console.log('Browser presets, SVG, input errors, mobile layout, Typst paper, PDF and theory links passed.');
} finally {
  await browser?.close();
  server.close();
}
