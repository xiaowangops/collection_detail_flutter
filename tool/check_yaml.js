// 校验云构建配置文件的 YAML 语法
const y = require('js-yaml');
const fs = require('fs');
const path = require('path');

const root = path.join(__dirname, '..');

function check(relative) {
  const file = path.join(root, relative);
  try {
    const d = y.load(fs.readFileSync(file, 'utf8'));
    console.log('OK  ' + relative);
    return d;
  } catch (e) {
    console.log('FAIL ' + relative + ' -> ' + e.message);
    return null;
  }
}

const wf = check('.github/workflows/ios-build.yml');
if (wf) {
  console.log('     jobs      : ' + Object.keys(wf.jobs).join(', '));
  console.log('     runs-on   : ' + wf.jobs['build-ios']['runs-on']);
  console.log('     steps     : ' + wf.jobs['build-ios'].steps.length);
  console.log('     triggers  : ' + Object.keys(wf.on).join(', '));
}

const cm = check('codemagic.yaml');
if (cm) {
  console.log('     type      : ' + cm.type);
  console.log('     scripts   : ' + (cm.scripts || []).length);
}
