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

// 扫描 .github/workflows 下所有 workflow
const workflowDir = path.join(root, '.github', 'workflows');
const workflowFiles = fs.existsSync(workflowDir)
  ? fs.readdirSync(workflowDir).filter((f) => f.endsWith('.yml') || f.endsWith('.yaml')).sort()
  : [];

let failed = false;
for (const name of workflowFiles) {
  const wf = check(path.join('.github', 'workflows', name));
  if (!wf) {
    failed = true;
    continue;
  }
  const jobNames = Object.keys(wf.jobs || {});
  console.log('     jobs      : ' + jobNames.join(', '));
  for (const jobName of jobNames) {
    const job = wf.jobs[jobName];
    console.log('     runs-on   : ' + job['runs-on'] + '  (steps: ' + (job.steps || []).length + ')');
  }
  console.log('     triggers  : ' + Object.keys(wf.on || {}).join(', '));
}

const cm = check('codemagic.yaml');
if (cm) {
  console.log('     type      : ' + cm.type);
  console.log('     scripts   : ' + (cm.scripts || []).length);
} else {
  failed = true;
}

// 关键文件存在性检查
const required = [
  'ios/Podfile',
  'ios/Runner/Info.plist',
  'ios/Runner.xcodeproj/project.pbxproj',
];
for (const rel of required) {
  const exists = fs.existsSync(path.join(root, rel));
  console.log((exists ? 'OK  ' : 'MISS') + ' ' + rel);
  if (!exists) failed = true;
}

process.exit(failed ? 1 : 0);
