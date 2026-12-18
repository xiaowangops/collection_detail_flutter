# 收集详情（CollectionDetail）— Flutter 跨平台版

仿制「收集详情」移动端页面的 **跨平台 App**，一套代码同时产出 **Android APK** 与 **iOS IPA**。

> **完全离线**：App 不做任何网络请求，所有数据保存在本机应用私有目录，不需要部署服务器。

---

## 1. 功能总览

| 区域 | 说明 | 是否可编辑 |
|---|---|---|
| 顶部导航栏 | `‹` 返回 / 居中「收集详情」/ 右侧 `⋯` `✕` 胶囊 | `⋯` 打开功能菜单 |
| 养殖场头部 | 第 1 行**公司/养殖场名称** + `保证` `报12` `收12` 徽章；第 2 行**联系人** + 电话（青色下划线）；第 3 行地址 | ✅ 全部可点击修改 |
| 养殖场户报收详情 | 手风琴分组，默认折叠，点击标题展开/收起 | ✅ |
| 收集详情 | 流水号、死因确认、数量、坐标、时间、备注… | ✅ 点击任意值即可修改 |
| 死畜照片 | 小于50cm / 大于50cm（含）/ 其它，括号内数量**自动跟随照片数变化** | ✅ `+` 选图，点击缩略图删除 |
| 收集员签名 / 审核签名 | 图片占位，可替换 | ✅ 相册选图 或 手写签名板 |
| 审核信息 | 审核状态/意见/人/数量/备注/时间/设备ID/坐标 | ✅ |
| 底部「反审核」 | 红色通栏按钮，点击弹出确认框 | ✅ |

> **公司与联系人是两个独立字段**（`farm_name` / `farm_contact`），互不影响 ——
> 改公司名不会动联系人，改联系人也不会动公司名。

### 参数手动填写方式

1. **点值即改（主）** — 点击页面上任意一个值，弹出输入框；数字类自动切换数字键盘，长文本用大输入框。
2. **日期时间** — 点击「收集时间 / 最后修改时间 / 审核时间」，弹窗里用「选择日期」「选择时间」组合。
3. **批量填写表单** — 点右上角 `⋯` → 「批量填写表单」，一页填完全部字段，底部「保存全部」一次性写入。
4. **照片** — 照片分组右侧的 `+` 打开系统相册选择器，选中图片会**复制进 App 内部目录**，断网/重启后依然显示。
5. **签名** — 点击签名区域 → 选择「从相册选择图片」或「手写签名」（Canvas 笔迹，导出 PNG）。
6. **电话** — 点击青色电话号直接调起系统拨号盘。

### 右上角 `⋯` 菜单

- 批量填写表单
- 导出数据 (JSON) — 查看并复制当前全部数据
- 导入数据 (JSON) — 粘贴 JSON 覆盖当前数据
- 恢复默认示例数据 — 还原为截图中的初始值

所有修改都会**自动写入本地**（`collection_detail.json`），杀进程、重启 App 后依然保留。

---

## 2. 环境

| 组件 | 版本 |
|---|---|
| Flutter | 3.50.3 (stable) |
| Dart | 3.14.3 |
| Android Gradle Plugin | 9.3.1 |
| Gradle | 9.7.1 |
| Kotlin | 2.4.20 |
| 依赖 | `image_picker` `url_launcher` `path_provider` |

---

## 3. 构建与运行

### Android

```powershell
# 环境变量（一次性）
$env:Path = "$env:USERPROFILE\dev\flutter\bin;$env:Path"

cd C:\Users\xiaowang\dev\collection_detail_flutter

# 打包 debug APK
flutter build apk --debug
# 产物：build\app\outputs\flutter-apk\app-debug.apk

# 打包 release APK（正式签名，见下方"正式签名"）
flutter build apk --release
# 产物：build\app\outputs\flutter-apk\app-release.apk

# 安装到已连接的设备
flutter install
```

#### 正式签名（Release）

`android/app/build.gradle.kts` 已支持正式签名，签名参数从 `android/key.properties` 读取。

**配置步骤**

1. 生成 keystore（若还没有）：

   ```powershell
   keytool -genkeypair -v -keystore android\collection-detail-release.jks `
     -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 `
     -alias collectiondetail
   ```

2. 创建 `android/key.properties`（**不要提交到 Git**）：

   ```properties
   storePassword=你的keystore密码
   keyPassword=你的key密码
   keyAlias=collectiondetail
   storeFile=collection-detail-release.jks
   ```

3. 重新构建即可。

> `android/.gitignore` 已包含 `key.properties` 和 `**/*.jks`，密钥不会被误提交。
>
> **没有 `key.properties` 时会自动回退到 debug 签名**，保证 CI 和新克隆仓库仍能正常构建 —— 但这种包**不能上架应用市场**。

**验证签名是否生效**

```powershell
$env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk"
& "$env:ANDROID_HOME\build-tools\36.0.0\apksigner.bat" verify --print-certs `
  build\app\outputs\flutter-apk\app-release.apk
```

输出 `CN=Android Debug` 说明还在用 debug 签名；输出你自己的 CN（如 `CN=CollectionDetail`）说明正式签名已生效。

**离线校验**（确认无网络权限）

```powershell
& "$env:ANDROID_HOME\build-tools\36.0.0\aapt.exe" dump permissions `
  build\app\outputs\flutter-apk\app-release.apk
```

只应出现 `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`，**不应出现 `android.permission.INTERNET`**。

### iOS（没有 Mac 也能测！）

> **iOS 模拟器必须在 macOS 上跑**，Windows 无法运行 iOS 模拟器（Apple 没有提供任何 Windows 版模拟器）。
> 但本项目是跨平台的，**不需要 Mac 也能验证界面和交互**。

#### 方案 A：Web 预览（推荐，本机就能跑，验证 UI + 交互）

Flutter 的界面逻辑在 Web 和移动端是**同一套代码**，所以在浏览器里看到的就是真机效果：

```powershell
cd C:\Users\xiaowang\dev\collection_detail_flutter

# 1) 构建 Web 版
flutter build web

# 2) 起本地服务器并用浏览器打开
cd build\web
python -m http.server 8899
# 浏览器访问 http://127.0.0.1:8899
```

或者用 Flutter 内置服务器（带热重载）：

```powershell
flutter run -d chrome
```

> **Web 预览验证不了的部分**（移动端专属插件）：
> | 功能 | Web 上表现 | 说明 |
> |---|---|---|
> | 相册选图（死畜照片） | 提示「不支持」 | `image_picker` 插件，iOS 上用的是系统 PHPicker |
> | 相册选签名图 | 提示「不支持」 | 同上 |
> | 电话拨号 | 提示「不支持」 | `url_launcher`，iOS 上会调起系统电话 App |
>
> **iOS 上这些功能是能用的**，只是 Web 端没有对应实现。想验证它们必须真机。

#### 方案 B：自动截图核对（无设备时批量出图）

```powershell
flutter build web
.\tool\screenshot.ps1
# 截图输出到 %TEMP%\collection_detail_shots\detail.png
```

#### 方案 C：交互回归测试（验证点击链路）

```powershell
npm i puppeteer-core
cd build\web; python -m http.server 8899   # 另开一个终端
node tool\interact_test.js
# 依次产出：列表页 / 添加弹窗 / 输入中 / 已添加 / 详情页 / 返回列表 / 删除确认 / 已删除
```

#### 方案 D：真机 iOS 测试（云端编译 IPA，无需 Mac）

**这是没有 Mac 时唯一能装到 iPhone 的办法。** 两条路，都已配好文件：

**D1. GitHub Actions（免费无限）✅ 已跑通**

项目里已放好 `.github/workflows/ios-build.yml`，它跑在 GitHub 托管的 macOS 机器上。

> **本仓库已实测成功（run `50069821082`，三个 job 全绿）**，产物为未签名 IPA，约 7 MB。

**关于 runner 标签（踩坑记录）**

GitHub 的 macOS runner 标签变动频繁，且 ARM 机容量紧张容易排不上队：

| 标签 | 架构 | 说明 |
|---|---|---|
| `macos-15-intel` | Intel x64 | ✅ 推荐，可用容量相对充足 |
| `macos-26-intel` | Intel x64 | ✅ 备用 |
| `macos-15` | ARM64 | ⚠️ 容量紧张，可能长时间排队 |
| `macos-13` / `macos-14` | — | ❌ 已下线，会直接报 `The configuration 'macos-14' is not supported` |
| `macos-latest` | ARM64 | ⚠️ 目前指向 ARM，会报 `The job was not acquired by Runner of type hosted` |

因此 workflow 用 **matrix** 同时投 Intel 与 ARM 多个标签，`fail-fast: false`，任意一个成功即算通过。

**另一个坑：`ios/Podfile` 必须入库**

Flutter 只在 macOS 上执行 `flutter build ios` 时才会自动生成 `ios/Podfile`。本项目在 Windows 上开发，所以这个文件**本地根本不存在**，云端 `pod install` 会直接失败（`No 'Podfile' found in the project directory`）。已按官方模板手工补齐并提交。

```powershell
# 1. 推送代码触发构建
cd C:\Users\xiaowang\dev\collection_detail_flutter
git add -A
git commit -m "feat: 更新功能"
git push origin master

# 2. 打开 https://github.com/xiaowangops/collection_detail_flutter/actions 查看进度
#    （也可以本地用脚本盯：.\tool\watch_ios_build.ps1）

# 3. 构建完成后下载产物
gh run download <run_id> --repo xiaowangops/collection_detail_flutter --name ios-build-macos-15-intel
```

产物内容：
- `app-unsigned.ipa` — **未签名 IPA**（约 7 MB），可用重签工具装到真机
- `iphoneos/Runner.app` — 免签名 App 包

支持三种编译模式（在 workflow 页面的 "build_mode" 里选）：
- `app` — **免签名**（默认），出 `.app` + 自动打包未签名 `.ipa`
- `ipa` — 出真机安装包（需要你自己配置证书）
- `simulator` — 出模拟器 `.app`

**D2. Codemagic（更省事，带图形界面）**

项目里已放好 `codemagic.yaml`：

1. 打开 <https://codemagic.io> 注册（免费额度每月 500 分钟，够用几十次构建）
2. 把项目推到 GitHub
3. Codemagic → **Add new app** → 选你的仓库 → 选 `codemagic.yaml`
4. 点 **Start build**
5. 构建完在 **Artifacts** 里下载 ipa

#### 方案 E：拿到 IPA 后怎么装到 iPhone

本仓库云构建产出的是 **未签名 IPA**（`app-unsigned.ipa`），必须先重签才能装。

| 工具 | 说明 |
|---|---|
| **爱思助手 / 爱思 PC 版** | Windows 上能给 iPhone 装未越狱的 ipa，免费，适合内部测试。导入上面的 `app-unsigned.ipa` 即可 |
| **Sideloadly** | 免费开源的重签工具，Windows/Mac 都支持，可直接导入未签名 IPA 重签 |
| **AltStore / SideStore** | 用自己的 Apple ID 侧载，7 天有效期但可自动续签 |
| **Apple Configurator 2** | 苹果官方工具，Windows 可用 |
| **TestFlight** | 最正规。需 Apple 开发者账号（￥688/年），上传 IPA 到 App Store Connect 后用 TestFlight 装 |

> ⚠️ 用免费账号（无 Apple 开发者账号）装的包**有效期 7 天**，过期需重签。
>
> 若要长期使用，需要配置 Apple 开发者证书：
> 在 workflow 里加 `flutter build ipa --release`（`build_mode=ipa`），
> 并把证书、描述文件存成 GitHub Secrets 后在 `ios/Runner.xcodeproj` 中配置 Provisioning Profile。

#### 方案 F：如果以后要真正开发 iOS

| 需求 | 建议 |
|---|---|
| 一次性看效果、验证 UI | **方案 A（Web）** 就够，零成本 |
| 要在真 iPhone 上跑一遍 | **方案 D 云编译 + 爱思助手** |
| 要长期做 iOS 开发 | 买一台二手 Mac mini（M1 约 1500 元起）或 MacStadium 云 Mac |

### 常用命令

```powershell
flutter pub get          # 拉取依赖
flutter analyze          # 静态分析
flutter test             # 单元测试（24 项）
flutter run              # 真机/模拟器/浏览器运行
flutter build web        # 构建 Web 版
flutter build apk        # 构建 Android 包
```

---

## 4. 代码结构

```
lib/
├─ main.dart                      入口 + 主题
├─ theme.dart                     配色
├─ models/
│  ├─ detail_models.dart          行/小标题/照片块/签名块/分组
│  ├─ detail_data.dart            数据模型 + JSON 序列化
│  └─ detail_content.dart         字段、默认值与页面结构（与截图一一对应）
├─ state/
│  └─ detail_controller.dart      状态管理、编辑、持久化
├─ storage/
│  ├─ detail_repository.dart      仓库接口（按平台条件导入实现）
│  ├─ detail_repository_io.dart   移动端：应用私有目录
│  ├─ detail_repository_web.dart  Web：localStorage（预览用）
│  └─ detail_repository_stub.dart 占位实现
├─ screens/
│  └─ detail_screen.dart          主页面装配
├─ widgets/
│  ├─ common.dart                 明细行、徽章、手风琴标题
│  ├─ top_bar.dart                顶部导航栏
│  ├─ farm_header.dart            养殖场头部
│  ├─ bottom_action_bar.dart      底部「反审核」按钮
│  ├─ detail_blocks.dart          区块渲染
│  ├─ image_blocks.dart           图片加载 + 自绘猪只/签名占位图
│  ├─ local_image.dart            跨平台图片组件（条件导入）
│  ├─ edit_dialogs.dart           文本编辑弹窗 + 日期解析
│  ├─ date_time_dialog.dart       日期时间选择
│  ├─ batch_edit_sheet.dart       批量填写表单
│  ├─ signature_pad.dart          手写签名板
│  └─ extra_dialogs.dart          签名方式、JSON 导入导出、确认框
└─ tool/
   ├─ screenshot.ps1              自动截图（无设备时核对 UI）
   └─ interact_test.js            交互回归测试（Puppeteer）
```

---

## 5. 已知取舍

- 截图中的**真实照片与手写签名**无法获取，内置为**自绘占位图**（猪只照片、签名笔迹），可在 App 内一键替换成真图。
- App **不联网**，「反审核」按钮只在本机弹出确认并给出提示，不会上传任何数据。
- 状态栏使用**系统原生状态栏**（未仿制截图里的时钟/信号/电量）。
- 未做平板/横屏适配，布局按手机竖屏设计。

---

## 6. 隐私

- 无网络请求，不申请网络权限。
- 数据全部存放在应用私有目录，卸载即清除。
- 相册使用系统 Photo Picker，**不需要存储权限**，App 只会把用户选中的图片复制一份到内部目录。
