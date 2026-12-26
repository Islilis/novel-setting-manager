# HANDOFF · NSM（小说设定管理器）v1.3.0 交接

> 撰写日期：2026-12-26（Asia/Shanghai）
> 项目目录：`D:\ysqjl\NSM\app`（Git 仓库根目录；`小说库/使用教程.json` 是仓库内唯一书籍数据）
> 主要工作日志：`D:\ysqjl\NSM\更新日志\2026-12-19_2106_后续更新与修复.md`
> **安装器专项总结：`D:\ysqjl\NSM\更新日志\安装器问题总结_2026-12-26.md`（先读这份）**
> 旧 v1.2.0 交接已归档：`D:\ysqjl\NSM\历代版本\HANDOFF-v1.2.0.md`（原 git 版本亦在 `aa06190`）。
> **GitHub 发布（2026-12-26 已核对）**：源码 `main` 已推送（`ae67dc0 release: v1.3.0`，随后 `6b6d568 Update CHANGELOG.md`）；Release `v1.3.0` 已发布：<https://github.com/Islilis/novel-setting-manager/releases/tag/v1.3.0>，附件 `novel-setting-manager.Setup.1.3.0.exe`，82,883,002字节，SHA-256 `7BC9D9E424A7A8682358180FBC7216BE8C28ABB439CFE9E61FC24F6A5F921027`（与本地完整包一致）。本文件上一条提交后只追加了“已发布状态 + README附件名”的小修订，见第7节。

## 0. 一句话现状

**业务代码 v1.3.0 已完成并发布：** 用户已验收 QA v12 的应用功能；安装器由 WorkBuddy（2026-12-26 20:27）定位并构建成功，GitHub Release `v1.3.0` 已上传并经助手 API 核对（tag、完整附件、大小与 SHA-256 均正确）。`app\dist\小说设定管理器 Setup 1.3.0.exe` 是 82,883,002 字节完整成品；正式安装目录仍是手动恢复的1.3且缺少卸载器/注册（见第0/4/5节），**本机必须先把安装包复制到 `app` 目录树外再双击运行**；最终用户正常下载安装不受 app 目录 ACL 影响。

## 1. 当前版本、技术栈、路径

- **版本**：`package.json`、`package-lock.json`、帮助页脚均已是 **1.3.0**；`CHANGELOG.md` 顶部新增 v1.3.0 摘要。
- **技术栈**：Electron 28.3.3 + 原生 HTML/CSS/JS（无前端框架）。`main.js` 主进程、`preload.js` 白名单、`renderer.js` 业务、`index.html` 帮助/结构、`style.css`。
- **Node/npm**：本机 `D:\ruanjian\nodejs\node.exe`、`npm.cmd`（Node 24）。`ELECTRON_RUN_AS_NODE` 不能设置（否则 Electron 启动成 Node）。
- **Git**：`main`，HEAD `aa06190`（原 v1.2.0 交接 + 文档提交），本地领先 `origin/main` 3 个文档提交。**所有本轮改动未提交、未推送。**
- **构建工具版本（已改变）**：`devDependencies.electron-builder` 已从 `^24.9.1`（实际24.13.3）升级到 **`^26.18.0`**；`build.toolsets.nsis = "1.2.1"`（NSIS 3.12 工具集）。`node_modules` / `package-lock.json` 已由 npm 更新。`package.json.bak`、`package-lock.json.bak` 是升级前手动备份（忽略文件）。
- **当前真实已安装程序（重要）**：`D:\ysqjl\小说设定管理器\novel-setting-manager` 里有手动恢复的 **1.3.0.0** 程序文件 + 完整原书库；**没有 `Uninstall 小说设定管理器.exe`，没有 HKCU 卸载/应用注册表项**，不是正常安装状态。WorkBuddy 的新安装器已做隔离验收但**尚未**用它恢复正式目录（需先备份书库再干净安装）。不要把这个当正式安装范例。
  该目录的 `小说库` 有 5 个文件（仙历录.json、朝天阙.json、示例.json、莲花今世_今世莲.json、使用教程.json），与升级前备份 SHA-256 一致。**不要删除或覆盖这些书。**
- **数据目录约定**（沿用 v1.2 交接，未改）：打包版书库在 exe 同目录的 `小说库`，源码运行在 `process.cwd()/小说库`；全局偏好是 renderer localStorage（`novel-tool-*`），书库内不含全局设置。书是单个 JSON；`_book_trash.json`、`备份/`、`背景图片缓存/` 都在书库内。

## 2. 本轮 v1.3.0 做了什么（业务代码）

改动文件（当前 `git status` 的核心）：`renderer.js`、`style.css`、`index.html`、`main.js`、`preload.js`、`installer.nsh`、`README.md`、`CHANGELOG.md`、`package.json`、`package-lock.json`。完整阶段记录见工作日志。

- **撤销/重做重做**
  - 画布 `Ctrl+Z / Ctrl+Y`（或 Ctrl+Shift+Z）标准连续撤销；撤回新建/移动/删除等自动定位到相关层级。
  - 详情标题 / 摘要 / 正文 **三个字段各自独立**的自定义文字历史；按每次输入/删除逐步回退；中文输入法组合以自然步骤分组，不记录未上屏拼音；粘贴、跨字段/外部粘贴、拖入、查找替换均主动记快照；光标随撤销恢复。
  - 默认“页面切换时保留撤回历史”关：进详情清画布历史、离开详情清文字历史；开启后分别保留（各字段分别留在内存）。该设置行新增独立“恢复默认”按钮。
  - 编辑词条弹窗保持浏览器原生共享历史（用户明确选择）。
  - **初始化本书不再进 Ctrl+Z**，并同时清空画布与详情三字段历史；独立“重置前快照/恢复上次重置”仍在。
  - 永久删除/清空回收站会写入墓碑并清洗旧快照，不能撤回复活；剪切粘贴沿用原ID，修复“剪切A/B进C→永久删除C→撤销让A/B回来”。
- **回收站**
  - 每次删除独立记录；先删子再删父分为两条；父未恢复时孤儿子项禁用恢复并提示先恢复父；父恢复不带回先前单独删的子项；超过99显示`99+`无省略号。
  - 永久删除不能撤回复活（提示相关词条已彻底删除/没有可撤回内容）。
- **导出/改名/摘要**
  - 书库多选导出重名 → NSM 风格应用内弹窗（覆盖/跳过/取消）；单本系统保存框不变。
  - 导出 Markdown 文件名按当前书名；摘要可逆标记块往返（已有）。
- **外观/启动**
  - 恢复旧亮面毛玻璃标题栏/工具栏，底色自身绘制 + `::before` 承载模糊，以防重启后整栏消失。
  - 修复夜间模式启动时提前 render 导致“渲染出错，请查看控制台”的误报。
- **默认词条背景色（v11 新功能）**
  - 位置：设置→全局设置→“词条背景图默认显示方式”上方。预设含 `#000000` 黑、白和浅色常用色 + 取色器/Hex；只影响设置之后**新建的普通词条**（创建时 `getColor()` 写入，旧词条不改；复制保留原样式；引用词条保留淡蓝；未设置保持原随机柔和色）。有单独“恢复默认”；恢复全部默认/初始化勾选全局恢复时清空。
- **覆盖安装/卸载脚本**
  - `installer.nsh` 已有：升级时先备份旧书库到同级 `.nsm_upgrade_backup`，覆盖后若需恢复；新卸载器询问是否保留书库并复制到 `.nsm_keep` 再删程序。v1.2.0 旧卸载器相关临时绕过实验已全部回滚，**当前 installer.nsh 是实验前那版自定义脚本**（无 DisplayVersion bypass）。
- **帮助/文档**
  - 帮助做了本版最小事实更新（撤销、默认背景色、卡片底色、全局共8项等）；**全面精简重构**仍未做。
  - README/CHANGELOG 已补 v1.3.0；曾加的“ASCII文件名/旧卸载器已修复”语句已删（未经证实/失败）。
- **已知未做/以后可选**：只读 Markdown 第二视图、字体大小、夜间模式自动黑底白字（用户都决定以后再说）；词条固定位置/统一卡片尺寸更早已撤下或未确认。

## 3. 验证状态

- **用户已确认**：v9 的详情逐字撤销/中文粒度/粘贴撤销/连续撤销/光标、初始化、回收站、默认背景色、设置恢复默认按钮等；v12 的收尾项也已测。用户原话“测试完毕，问题已全部解决”（针对 v9 功能态），后续 v10–v12 是数据/默认背景/帮助。
- **最新可运行验收快照**：`D:\ysqjl\NSM\app-test\manual-acceptance-v12\NSM-QA-v12.exe`（旧 builder 的 QA 构建，带自己的书库/偏好；不是正式安装包）。
- **当前 `app\dist\win-unpacked`**：已核对 app.asar 的 renderer/style/index/preload/main/README SHA-256 与当前源码一致、asar package version 1.3.0、无 `QA_USER_DATA_DIR` 重定向；exe FileVersion 1.3.0.0（2026-12-24 23:48）。
- **不要做的事**：直接双击 `app\dist` 里的 Setup（受 ACL+TEMP 组合影响会报错）；先复制到 app 树外再运行。

## 4. 安装器问题（已解决；详细排查见专项总结）

详见 `..\更新日志\安装器问题总结_2026-12-26.md`（开头“最终根因”覆盖历史失败记录）。要点：

1. **根因是 NTFS ACL + TEMP 位置组合**：`D:\ysqjl\NSM\app` 目录树有 `Everyone: DeleteSubdirectoriesAndFiles` 的 Deny + 不可解析 SID 的 Allow；当安装器 exe 位于 `app` 树内且 TEMP 在树外（默认C盘或D:\nsm-temp）时，NSIS stub 弹 `Error writing temporary file`。同文件复制到 app-test/C盘任意TEMP即可运行；或让 TEMP 指到 `app\.tmpbuild`（与exe同树）构建成功。**不是 NSIS 版本/中文文件名/Defender/源码问题；用户从下载目录正常安装不受该 ACL 影响。**
2. electron-builder 26 会先生成约383 KB 的“卸载器提取器”并立即运行来导出 uninstaller；之前的 383,336 字节 Setup 是**中间产物**，不是正式成品。WorkBuddy 最终构建得到 82,883,002 字节完整安装器；旧383KB备份为 `app-test\broken-setup-383k.exe`。
3. 新 NSIS3.12 的 `makensis.cmd` 批处理转发中文 `-D` 参数会被 GBK 弄坏（`line38`），`chcp65001` 无效；用 `ELECTRON_BUILDER_NSIS_DIR=D:\ysqjl\NSM\app-test\nsis312-direct` 直连 `Bin\makensis.exe` 可绕过。最终成功环境：`TEMP=TMP=D:\ysqjl\NSM\app\.tmpbuild` + 上述 NSIS_DIR + 镜像变量 `ELECTRON_MIRROR=https://npmmirror.com/mirrors/electron/`、`ELECTRON_BUILDER_BINARIES_MIRROR=https://registry.npmmirror.com/-/binary/electron-builder-binaries/`，在app下用 `node node_modules\electron-builder\cli.js`。WorkBuddy 报告 `BUILD_EXIT=0`。
4. WorkBuddy 报告隔离安装 `/S /D=...` rc0、程序完整、卸载器与HKCU注册正常；隔离卸载 `/S` rc0、程序/注册清除、测试书库完整保留、无 nsm_keep；正式目录/真实书库未受影响。助手只读复核了成品大小/版本/源码 asar hash/ACL/旧包备份；没有重复做安装验收。
5. **`app\dist\小说设定管理器 Setup 1.3.0.exe` 现为完整成品 82,883,002字节/1.3.0；但本机不要直接在 dist 里双击，先复制到 app 树外（桌面/下载目录/app-test）再运行或上传 Release。**

## 5. 当前这台电脑的清理/备份现场

- **业务代码目录 `app`**：源码、图标、`node_modules`、`docs`、本次10个改动文件；用户手动备份 `package.json.bak`、`package-lock.json.bak`；`.tmpbuild`/日志曾清过又被构建重新产生（以实际目录为准）。
- **`D:\ysqjl\NSM\更新日志\`**：主工作日志、`安装器问题总结_2026-12-26.md`、旧的评估文档等。
- **`D:\ysqjl\NSM\历代版本\`**：`小说设定管理器 v0.1.8`、`v1.0.0`、`v1.2.0`、旧 icon、`HANDOFF-v1.2.0.md`。v1.2.0文件夹内是旧安装包/win-unpacked。
- **`app-test\manual-acceptance-v3…v12`**：10个QA快照（各自完整运行时+测试书库，不是正式版）。保留v12即可；旧的可归档/清理。`open-manual-test.cmd`仍指v12；`人工验收清单.md`是v12说明。
- **`app-test`额外残留（安装器排查用）**：`official-v12-library-backup`（原正式书库5文件备份，**先留着**）、`v12/v13-uninstall-reg-backup.reg`、`installer.nsh.custom-backup`、`old-setup-ascii.exe`（旧1.2安装器的英文副本）、`installed-oldfresh-test`（旧1.2测试安装）、`nsis312-direct`（新版NSIS直接exe测试目录，**最终构建仍依赖它**）、`broken-setup-383k.exe`（修复前383KB中间包备份）、`workbuddy_final.txt`（WorkBuddy结论）、`build_*.log`。这些都不是发布内容。
- **全局 electron-builder 缓存**：`C:\Users\ysqjl\AppData\Local\electron-builder\Cache\nsis@1.2.1\nsis-bundle-3.12-196fv\makensis.cmd` 被助手加过 `chcp 65001 >nul`，原版在 `makensis.cmd.orig`；新NSIS测试目录引用了此缓存。恢复缓存可拷回 `.orig`（或删缓存重新下载）。
- **真正个人正式目录**是 `D:\ysqjl\小说设定管理器\novel-setting-manager`（不是 `app\小说库`）。不要删除其 `小说库`；现在程序是手动恢复的1.3.0但无卸载器/注册。备份确认前不要清理。

## 6. 现在怎么运行/交付

### 立即可用（推荐）
- 直接运行 `D:\ysqjl\NSM\app\dist\win-unpacked\小说设定管理器.exe`；或把整个 `win-unpacked` 文件夹压缩成 `NSM-1.3.0-win-x64-portable.zip` 上传 GitHub Release。若用户需要旧书，把他们的 `小说库` 文件夹整个复制到解压目录 `win-unpacked\小说库`（此目录在开发构建中没有书，只有运行后生成）。不要删源数据。
- GitHub 上不建议上传散落的 `win-unpacked` 单文件；zip 更完整。

### 以后重新构建安装器（本机已实测成功）
- 在 `D:\ysqjl\NSM\app` 目录下设置这些进程环境变量（只影响当前窗口）：
  ```
  TEMP=TMP=D:\ysqjl\NSM\app\.tmpbuild
  ELECTRON_BUILDER_NSIS_DIR=D:\ysqjl\NSM\app-test\nsis312-direct
  CSC_IDENTITY_AUTO_DISCOVERY=false
  ELECTRON_MIRROR=https://npmmirror.com/mirrors/electron/
  ELECTRON_BUILDER_BINARIES_MIRROR=https://registry.npmmirror.com/-/binary/electron-builder-binaries/
  ```
确保 `.tmpbuild` 存在，然后运行 `node node_modules\electron-builder\cli.js`（`npm.ps1` 可能被 PowerShell 执行策略阻止，用 cmd 或直接 node cli）。WorkBuddy 已用此组合 `BUILD_EXIT=0` 生成完整 82.8MB 安装器。否则会因 ACL+TEMP 在 383KB 中间提取器阶段失败。
- 构建后**先将 Setup 复制到 app 目录树外**（如 `app-test` 或下载目录）再运行验证/上传；本机直接在 `dist` 里运行仍会命中ACL问题。最终用户正常安装不受影响。
- 新成品已由 WorkBuddy 在隔离目录做安装+卸载验收通过；正式书库/正式目录尚未用新安装器恢复。若要做，先备份书库、安装到正式目录，并核对5个书文件 SHA-256。
- 恢复/升级 `installer.nsh` 的旧书库备份逻辑要保留；被回滚的 v1.2.0 bypass 已删。若真机覆盖升级从旧1.2.0仍失败，再考虑另案处理（当前正式目录已无旧卸载器注册）。

## 7. Git / GitHub 发布状态（已完成）

- 已提交并推送：`ae67dc0 release: v1.3.0`（12个文件：原10修改文件 + 新 HANDOFF + .gitignore中 `.tmpbuild/` 规则）；随后 `6b6d568 Update CHANGELOG.md`。本地 `main` 与 `origin/main` 在检查时均在 `6b6d568`（干净）。
- **已发布 Release**：<https://github.com/Islilis/novel-setting-manager/releases/tag/v1.3.0>，tag `v1.3.0`、target main、非草稿/非预发布；附件 `novel-setting-manager.Setup.1.3.0.exe`，size 82,883,002，GitHub API digest sha256=`7bc9d9e424a7a8682358180fbc7216be8c28abb439cfe9e61fc24f6a5f921027`，与本地完整 Setup 包/WorkBuddy产物一致（助手2026-12-26核对）。附件下载 HTTP 200。
- Release body 已包含修正后的“页面切换时保留撤回历史”新增说明与后续更新计划。
- **README/HANDOFF 在本文件撰写后又有一个小 docs 修订未提交**：README 把下载附件名示例改成实际的 `novel-setting-manager.Setup.x.y.z.exe`；本 HANDOFF 补上“已发布状态 + 最终附件校验和”。`git status` 应只有 `HANDOFF.md`、`README.md` 两个修改，提交并 push 即可（建议说明 `docs: record v1.3.0 release`）。`dist/`、`package*.bak` 被忽略；`.tmpbuild/` 已加入 `.gitignore`，不入库。
- **不要提交**：`dist/`、`node_modules/`、`app-test/`、`小说库`里的非教程内容、`.tmp*`、构建日志、测试注册表备份等。Release 不要上传旧383KB备份或 `.nsis.7z` 中间包。

## 8. 可能踩的坑（继承 v1.2 交接且本轮新增）

- `app\小说库` 只跟踪 `使用教程.json`；其它真实书在正式安装目录，不在仓库。任何清理先备份，别递归 `rmdir 小说库`。
- 运行源码/构建前确认 `ELECTRON_RUN_AS_NODE` 未设置；否则 Electron 变 Node 退出。用 Node 路径 `D:\ruanjian\nodejs`。
- `electron-builder` 26 对 Node/网络/新工具集有下载需求；镜像环境变量只对当前进程窗口有效。
- 中文 `makensis.cmd` 参数 bug 的绕过 `app-test\nsis312-direct` 是测试/构建辅助目录，不属于项目源码、不要进 Release；但本机重新构建仍依赖它和 `.tmpbuild` TEMP。
- **本机 `app` 目录带特殊 ACL（Everyone 拒绝删除子目录/文件等）**：安装器/构建临时文件在 app 树内时要将 TEMP 指到 `app\.tmpbuild`；成品要复制到 app 树外运行。这只影响这台机器的源码目录，不是用户环境问题。
- 帮助完整版仍有旧式长文/少量过时细节；本版只修了事实错误，全面精简未做。
- 默认文字颜色行为：新建时固化当时默认；从未写过 `textColor` 的旧词条会跟随当前默认（背景色不同，只对未来新建，不改旧）。如果以后统一要谨慎。
- 详情撤销实现是自定义 DOM 快照 + 每字段栈，输入法/粘贴路径经过用户实测；改这里必须重跑手工与自动用例，别回归“整段撤销/拼音中间态/光标不跟随”。
- 所有具体历史断言和测试记录见主工作日志；本文件是状态交接，不替代日志。

## 9. 下一步待办优先级

1. **发布已完成**：GitHub源码+Release v1.3.0+完整安装包已上传并核对。仅剩把本次 README/HANDOFF 两个小 docs 修订 commit/push（见第7节）。可选：再复制到 app树外自行安装验收一次，或做 portable zip。
2. 清理/恢复安装状态（用户确认后）：先备份正式目录书库，再用新成品干净安装（可保留5个书文件）；或者继续用当前手动恢复的1.3/便携版。勿删书库。正式目录当前无卸载器/注册，WorkBuddy新安装器已能生成这些。
3. git 两次提交已完成；本地现在只有 README/HANDOFF 的已发布状态修订待提交（第7节）。
4. 以后版本：只读 Markdown 视图、字体大小、夜间自动黑底白字（可选）、帮助全面重构。可继续评估 electron-builder 26 的 NSIS 中文 cmd 参数问题是否需永久修（当前绕过为本机 staging 目录）。
