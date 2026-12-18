// 专项验证：收集详情页的三处布局细节。
//
//   1. 分组箭头方向：展开时朝上（∧），收起时朝下（∨）
//   2. 「明细↓」显示在「收集审核数量」下面
//   3. 收集人姓名与电话在同一行（没有单独的「收集人电话」行）
//
// 运行前先启动静态服务器：
//   cd build\web && python -m http.server 8899
// 然后：node tool\verify_layout.js

const puppeteer = require('puppeteer-core');
const path = require('path');
const fs = require('fs');

const CHROME = 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
const URL = process.env.APP_URL || 'http://127.0.0.1:8899/index.html';
const OUT = process.env.OUT_DIR || path.join(process.env.TEMP || '.', 'collection_detail_shots');

const sleep = ms => new Promise(r => setTimeout(r, ms));

async function enableSemantics(page) {
  await page.evaluate(() => {
    const el = document.querySelector('flt-semantics-placeholder');
    if (el) el.click();
  });
  await sleep(1200);
}

async function readLabels(page) {
  return page.evaluate(() =>
    [...document.querySelectorAll('flt-semantics')]
      .map(n => (n.getAttribute('aria-label') || n.textContent || '').trim())
      .filter(t => t.length > 0));
}

// 读取箭头区域的像素分布：上半部分暗像素多 = 朝上，下半多 = 朝下
async function readArrow(page, title) {
  return page.evaluate((t) => {
    const canvases = [...document.querySelectorAll('canvas')];
    if (!canvases.length) return null;
    const cv = canvases[canvases.length - 1];
    const ctx = cv.getContext('2d');
    if (!ctx) return null;

    const nodes = [...document.querySelectorAll('flt-semantics')];
    const hit = nodes.find(n => (n.getAttribute('aria-label') || '').trim() === t);
    if (!hit) return null;
    const r = hit.getBoundingClientRect();
    const centerY = r.y + r.height / 2;

    const scaleX = cv.width / cv.getBoundingClientRect().width;
    const scaleY = cv.height / cv.getBoundingClientRect().height;

    const x = Math.round(414 * scaleX);
    const y = Math.round((centerY - 12) * scaleY);
    const w = Math.max(1, Math.round(26 * scaleX));
    const h = Math.max(1, Math.round(24 * scaleY));

    const d = ctx.getImageData(x, y, w, h);
    let top = 0, bottom = 0;
    const half = d.height / 2;
    for (let py = 0; py < d.height; py++) {
      for (let px = 0; px < d.width; px++) {
        const i = (py * d.width + px) * 4;
        if (d.data[i] < 240 || d.data[i + 1] < 240 || d.data[i + 2] < 240) {
          if (py < half) top++; else bottom++;
        }
      }
    }
    return { top, bottom };
  }, title);
}

(async () => {
  fs.mkdirSync(OUT, { recursive: true });

  const browser = await puppeteer.launch({
    executablePath: CHROME,
    headless: 'new',
    args: ['--no-sandbox', '--disable-gpu', '--window-size=460,1000'],
    defaultViewport: { width: 460, height: 1000 },
  });

  const page = await browser.newPage();
  await page.goto(URL, { waitUntil: 'networkidle0' });
  await page.evaluate(() => window.localStorage.clear());
  await page.reload({ waitUntil: 'networkidle0' });
  await sleep(2500);
  await enableSemantics(page);

  console.log('== 1. 进入详情页 ==');
  await page.evaluate(() => {
    const nodes = [...document.querySelectorAll('flt-semantics')];
    const hit = nodes.find(n =>
      (n.getAttribute('aria-label') || '').includes('李建华养殖场'));
    if (hit) hit.click();
  });
  await sleep(2000);
  await enableSemantics(page);
  await page.screenshot({ path: path.join(OUT, 'L01-detail-expanded.png') });

  console.log('== 2. 「明细↓」是否在「收集审核数量」下面 ==');
  const order = await page.evaluate(() => {
    const nodes = [...document.querySelectorAll('flt-semantics')];
    const rows = nodes.map(n => {
      const r = n.getBoundingClientRect();
      return { text: (n.getAttribute('aria-label') || '').trim(), y: Math.round(r.y) };
    }).filter(n => n.text);
    const audited = rows.filter(l => l.text.includes('收集审核数量'));
    const detail = rows.filter(l => l.text.includes('明细'));
    return { audited: audited.map(a => a.y), detail: detail.map(d => d.y) };
  });
  console.log('  收集审核数量 y:', JSON.stringify(order.audited));
  console.log('  明细 y:', JSON.stringify(order.detail));
  const ok = order.audited.length && order.detail.length &&
    order.detail[0] > order.audited[0];
  console.log('  明细在收集审核数量下方:', ok, '（应为 true）');

  console.log('== 3. 收集人是否同行 ==');
  const labels = await readLabels(page);
  const hasSeparatePhoneRow = labels.some(t => t.includes('收集人电话'));
  console.log('  存在单独的「收集人电话」行:', hasSeparatePhoneRow, '（应为 false）');

  const collectorNode = await page.evaluate(() => {
    const nodes = [...document.querySelectorAll('flt-semantics')];
    const hit = nodes.find(n => {
      const t = (n.getAttribute('aria-label') || '');
      return t.includes('收集人') && t.includes('祝文平');
    });
    if (!hit) return null;
    const r = hit.getBoundingClientRect();
    return {
      text: (hit.getAttribute('aria-label') || '').trim().slice(0, 60),
      y: Math.round(r.y),
      h: Math.round(r.height),
    };
  });
  console.log('  收集人节点:', JSON.stringify(collectorNode));
  console.log('  同一节点含电话:',
    collectorNode ? collectorNode.text.includes('18973509892') : false, '（应为 true）');
  await page.screenshot({ path: path.join(OUT, 'L02-detail-collector.png') });

  console.log('== 4. 收起「收集详情」，箭头应朝下 ==');
  // 「收集详情」标题在页面上 y≈250，用坐标点击（语义树已合并成整页节点，无法按标题定位）
  await page.mouse.click(60, 250);
  await sleep(1800);
  await enableSemantics(page);
  await page.screenshot({ path: path.join(OUT, 'L03-collapsed.png') });
  const collapsedArrow = await readArrow(page, '收集详情');
  console.log('  箭头像素 上半:', collapsedArrow ? collapsedArrow.top : 'N/A',
    '下半:', collapsedArrow ? collapsedArrow.bottom : 'N/A');
  console.log('  收起时朝下（下半多）:',
    collapsedArrow ? collapsedArrow.bottom > collapsedArrow.top : 'N/A');

  console.log('== 5. 重新展开，箭头应朝上 ==');
  await page.mouse.click(60, 250);
  await sleep(1800);
  await enableSemantics(page);
  await page.screenshot({ path: path.join(OUT, 'L04-expanded-again.png') });
  const expandedArrow = await readArrow(page, '收集详情');
  console.log('  箭头像素 上半:', expandedArrow ? expandedArrow.top : 'N/A',
    '下半:', expandedArrow ? expandedArrow.bottom : 'N/A');
  console.log('  展开时朝上（上半多）:',
    expandedArrow ? expandedArrow.top > expandedArrow.bottom : 'N/A');

  await browser.close();
  console.log('完成，截图目录：' + OUT);
})().catch(e => {
  console.error('失败：', e);
  process.exit(1);
});