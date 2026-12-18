// 专项验证：公司与联系人必须是两个独立字段。
//
// 验证点：
//   1. 列表页新增养殖场时能分别填写「公司/养殖场名称」和「联系人」
//   2. 详情页第 1 行显示公司名、第 2 行显示联系人（不再是同一个字段）
//   3. 改联系人不影响公司名，改公司名不影响联系人
//   4. 列表项同时显示联系人和电话
//
// 运行前先启动静态服务器：
//   cd build\web && python -m http.server 8899
// 然后：node tool\verify_contact.js

const puppeteer = require('puppeteer-core');
const path = require('path');
const fs = require('fs');

const CHROME = 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
const URL = process.env.APP_URL || 'http://127.0.0.1:8899/index.html';
const OUT = process.env.OUT_DIR || path.join(process.env.TEMP || '.', 'collection_detail_shots');

const COMPANY = '郴州市汝城县耀晶生猪养殖有限公司';
const CONTACT = '陈志建';
const PHONE = '18169350116';
const ADDRESS = '濂头乡丰坑村岭足组';

const sleep = ms => new Promise(r => setTimeout(r, ms));

// Flutter Web 用 canvas 渲染，DOM 里查不到文字，这里从画布像素无法直接读文本。
// 改为用 Flutter 的语义树（语义树开启后可访问 aria-label）。
async function enableSemantics(page) {
  // Flutter Web 的语义树开关是一个不可见的按钮
  await page.evaluate(() => {
    const el = document.querySelector('flt-semantics-placeholder');
    if (el) el.click();
  });
  await sleep(1200);
}

async function readSemantics(page) {
  return page.evaluate(() => {
    const nodes = [...document.querySelectorAll('flt-semantics')];
    return nodes
      .map(n => (n.getAttribute('aria-label') || n.textContent || '').trim())
      .filter(t => t.length > 0);
  });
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

  console.log('== 1. 默认示例数据：公司名与联系人应各自独立 ==');
  let labels = await readSemantics(page);
  console.log('  语义节点数:', labels.length);
  console.log('  含公司名:', labels.some(t => t.includes('李建华养殖场')));
  console.log('  含联系人:', labels.some(t => t.includes('李建华')));
  await page.screenshot({ path: path.join(OUT, 'c01-default-list.png') });

  console.log('== 2. 进入详情页，检查头部两行 ==');
  // 点击默认养殖场条目
  const clicked = await page.evaluate(() => {
    const nodes = [...document.querySelectorAll('flt-semantics')];
    const hit = nodes.find(n =>
      (n.getAttribute('aria-label') || '').includes('李建华养殖场'));
    if (hit) { hit.click(); return true; }
    return false;
  });
  console.log('  点击条目:', clicked);
  await sleep(2000);
  await enableSemantics(page);

  labels = await readSemantics(page);
  const headerLabels = labels.filter(t =>
    t.includes('李建华') || t.includes('18129351419') || t.includes('濂头乡'));
  console.log('  头部相关节点:', JSON.stringify(headerLabels));
  await page.screenshot({ path: path.join(OUT, 'c02-detail-header.png') });

  // 关键断言：第 2 行应显示联系人，而不是重复公司名
  const nameCount = labels.filter(t => t.trim() === '李建华养殖场').length;
  console.log('  「李建华养殖场」出现次数:', nameCount, '（应为 1，修复前为 2）');
  const hasContact = labels.some(t => t.trim() === '李建华');
  console.log('  独立显示联系人「李建华」:', hasContact, '（应为 true）');

  console.log('== 3. 返回列表，点 + 打开添加弹窗 ==');
  // 返回按钮（顶部左边的箭头）
  await page.mouse.click(22, 26);
  await sleep(1800);
  await enableSemantics(page);
  labels = await readSemantics(page);
  console.log('  已回到列表页:', labels.some(t => t.includes('养殖场')));
  await page.screenshot({ path: path.join(OUT, 'c03-back-to-list.png') });

  // 诊断：打印语义节点的完整信息（含 role / 位置），用于定位 FAB 与输入框
  const diag = await page.evaluate(() => {
    return [...document.querySelectorAll('flt-semantics')].map(n => {
      const r = n.getBoundingClientRect();
      return {
        label: (n.getAttribute('aria-label') || n.textContent || '').trim().slice(0, 30),
        role: n.getAttribute('role') || '',
        tag: n.tagName,
        x: Math.round(r.x), y: Math.round(r.y),
        w: Math.round(r.width), h: Math.round(r.height),
      };
    });
  });
  console.log('  语义节点诊断:');
  diag.forEach(d => console.log('    ', JSON.stringify(d)));

  // FAB 是个图标按钮（无 aria-label），通过语义树里 role=button 且位于右下角的节点定位
  const fabInfo = await page.evaluate(() => {
    const btns = [...document.querySelectorAll('flt-semantics[role="button"]')];
    const fab = btns.find(b => {
      const r = b.getBoundingClientRect();
      return r.x > 350 && r.y > 850;
    });
    if (!fab) return null;
    const r = fab.getBoundingClientRect();
    const x = r.x + r.width / 2, y = r.y + r.height / 2;
    return { x, y, w: r.width, h: r.height };
  });
  console.log('  FAB 位置:', JSON.stringify(fabInfo));
  if (fabInfo) {
    await page.mouse.click(fabInfo.x, fabInfo.y);
  } else {
    await page.mouse.click(416, 956);
  }
  await sleep(1800);
  await enableSemantics(page);
  labels = await readSemantics(page);
  const fieldLabels = labels.filter(t =>
    t.includes('公司') || t.includes('联系人') ||
    t.includes('联系电话') || t.includes('地址'));
  console.log('  弹窗字段标签:', JSON.stringify(fieldLabels));
  await page.screenshot({ path: path.join(OUT, 'c04-add-dialog.png') });

  // Flutter Web 的 TextField 是 <input>，其 placeholder 就是 labelText。
  // 语义树里读不到浮动的 labelText，直接查 DOM 里的 input。
  const inputs = await page.evaluate(() => {
    return [...document.querySelectorAll('input, textarea')].map((n, i) => {
      const r = n.getBoundingClientRect();
      return {
        i,
        label: n.getAttribute('aria-label') || n.placeholder || '',
        value: n.value,
        x: Math.round(r.x), y: Math.round(r.y),
      };
    });
  });
  console.log('  弹窗输入框:', JSON.stringify(inputs));

  const hasCompanyField = inputs.some(t => t.label.includes('公司'));
  const hasContactField = inputs.some(t => t.label.includes('联系人'));
  const hasPhoneField = inputs.some(t => t.label.includes('联系电话'));
  const hasAddressField = inputs.some(t => t.label.includes('地址'));
  console.log('  含「公司/养殖场名称」:', hasCompanyField, '（应为 true）');
  console.log('  含「联系人」:', hasContactField, '（应为 true）');
  console.log('  含「联系电话」:', hasPhoneField, '（应为 true）');
  console.log('  含「养殖场地址」:', hasAddressField, '（应为 true）');

  console.log('== 4. 填写公司名 + 联系人，检查互不干扰 ==');
  // 第 1 个输入框 = 公司名，第 2 个 = 联系人
  const companyInput = inputs.find(t => t.label.includes('公司'));
  const contactInput = inputs.find(t => t.label.includes('联系人'));
  if (companyInput) {
    await page.mouse.click(companyInput.x + 40, companyInput.y + 10);
    await sleep(400);
    await page.keyboard.type(COMPANY);
    await sleep(400);
    console.log('  已填写公司名');
  }
  if (contactInput) {
    await page.mouse.click(contactInput.x + 40, contactInput.y + 10);
    await sleep(400);
    await page.keyboard.type(CONTACT);
    await sleep(400);
    console.log('  已填写联系人');
  }
  await page.screenshot({ path: path.join(OUT, 'c05-typed.png') });

  // 保存按钮：AlertDialog 的 TextButton 在语义树里 role 不一定是 button，
  // 退回到按 aria-label / 文本内容找，找不到就用已知坐标（弹窗右下角）。
  const saveInfo = await page.evaluate(() => {
    const all = [...document.querySelectorAll('flt-semantics')];
    let b = all.find(x => (x.getAttribute('aria-label') || '') === '保存');
    if (!b) b = all.find(x => (x.textContent || '').trim() === '保存');
    if (!b) return null;
    const r = b.getBoundingClientRect();
    return { x: r.x + r.width / 2, y: r.y + r.height / 2, w: r.width, h: r.height };
  });
  console.log('  保存按钮:', JSON.stringify(saveInfo));
  if (saveInfo && saveInfo.w > 0) {
    await page.mouse.click(saveInfo.x, saveInfo.y);
  } else {
    await page.mouse.click(317, 625);
  }
  await sleep(1800);
  await enableSemantics(page);
  labels = await readSemantics(page);
  console.log('  列表中含公司名:', labels.some(t => t.includes('耀晶生猪养殖有限公司')));
  console.log('  列表中含联系人:', labels.some(t => t.trim() === '陈志建'));
  await page.screenshot({ path: path.join(OUT, 'c06-saved-list.png') });

  console.log('== 5. 进入详情页，确认头部两行分别是公司名和联系人 ==');
  const clicked2 = await page.evaluate(() => {
    const nodes = [...document.querySelectorAll('flt-semantics')];
    const hit = nodes.find(n =>
      (n.getAttribute('aria-label') || '').includes('耀晶生猪养殖有限公司'));
    if (hit) { hit.click(); return true; }
    return false;
  });
  console.log('  点击条目:', clicked2);
  await sleep(2000);
  await enableSemantics(page);
  labels = await readSemantics(page);
  console.log('  「耀晶生猪养殖有限公司」出现次数:',
    labels.filter(t => t.includes('耀晶生猪养殖有限公司')).length, '（应为 1）');
  console.log('  独立显示联系人「陈志建」:',
    labels.some(t => t.trim() === '陈志建'), '（应为 true）');
  console.log('  头部电话可见:', labels.some(t => t.includes(PHONE)));
  await page.screenshot({ path: path.join(OUT, 'c07-detail.png') });

  await browser.close();
  console.log('完成，截图目录：' + OUT);
})().catch(e => {
  console.error('失败：', e);
  process.exit(1);
});
