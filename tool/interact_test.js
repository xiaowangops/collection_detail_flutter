// 交互测试脚本：用 Puppeteer/Playwright 风格的 CDP 协议，
// 实际点击页面元素并截图，验证「点击值 -> 弹窗 -> 修改」链路可用。
//
// 运行前先启动静态服务器：
//   cd build\web && python -m http.server 8899
// 然后：
//   node tool\interact_test.js
//
// 需要先安装 puppeteer-core 并指向本机 Chrome：
//   npm i puppeteer-core

const puppeteer = require('puppeteer-core');
const path = require('path');
const fs = require('fs');

const CHROME = 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
const URL = process.env.APP_URL || 'http://127.0.0.1:8899/index.html';
const OUT = process.env.OUT_DIR || path.join(process.env.TEMP || '.', 'collection_detail_shots');

(async () => {
  fs.mkdirSync(OUT, { recursive: true });

  const browser = await puppeteer.launch({
    executablePath: CHROME,
    headless: 'new',
    args: ['--no-sandbox', '--disable-gpu', '--window-size=460,1000'],
    defaultViewport: { width: 460, height: 1000 },
  });

  const page = await browser.newPage();
  // 清掉上一轮留下的数据，保证每次都从默认状态开始
  await page.goto(URL, { waitUntil: 'networkidle0' });
  await page.evaluate(() => window.localStorage.clear());
  await page.reload({ waitUntil: 'networkidle0' });
  await new Promise(r => setTimeout(r, 2500));

  console.log('== 1. 养殖场列表页 ==');
  await page.screenshot({ path: path.join(OUT, '01-farm-list.png') });

  console.log('== 2. 点击 + 添加养殖场 ==');
  await page.mouse.click(432, 953);
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: path.join(OUT, '02-add-dialog.png') });

  console.log('== 3. 填写养殖场名称 ==');
  // 「养殖场名称」输入框在弹窗内的位置
  await page.mouse.click(210, 442);
  await new Promise(r => setTimeout(r, 500));
  await page.keyboard.type('新希望养殖场');
  await new Promise(r => setTimeout(r, 500));
  await page.screenshot({ path: path.join(OUT, '03-typed.png') });

  console.log('== 4. 保存 ==');
  // 「保存」按钮
  await page.mouse.click(318, 601);
  await new Promise(r => setTimeout(r, 1500));
  await page.screenshot({ path: path.join(OUT, '04-added.png') });

  console.log('== 5. 点击「新希望养殖场」进入详情 ==');
  // 第二行（新增的养殖场）在 y=173
  await page.mouse.click(90, 173);
  await new Promise(r => setTimeout(r, 2000));
  await page.screenshot({ path: path.join(OUT, '05-detail.png') });

  console.log('== 6. 返回列表 ==');
  await page.mouse.click(20, 25);
  await new Promise(r => setTimeout(r, 1500));
  await page.screenshot({ path: path.join(OUT, '06-back-to-list.png') });

  console.log('== 7. 点击删除（新希望养殖场的删除按钮）==');
  await page.mouse.click(422, 173);
  await new Promise(r => setTimeout(r, 1200));
  await page.screenshot({ path: path.join(OUT, '07-delete-confirm.png') });

  console.log('== 8. 确认删除 ==');
  await page.mouse.click(368, 552);
  await new Promise(r => setTimeout(r, 1500));
  await page.screenshot({ path: path.join(OUT, '08-deleted.png') });

  await browser.close();
  console.log('完成，截图目录：' + OUT);
})().catch(e => {
  console.error('失败：', e);
  process.exit(1);
});
