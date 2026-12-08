# 屏幕圆角 · CornerRound

为 **iPhone SE 3（iPhone14,6）/ iOS 15.6 / Dopamine 无根越狱** 做的屏幕圆角插件。

- 主屏幕、App 内、App 切换器（后台）、锁屏、控制中心、设置界面全部生效
- 设置里提供滑块，实时调节圆角半径（0–80，0 = 关闭）
- 默认 30，设置值保存在 `/var/mobile/Library/Preferences/com.xos.cornerround.plist`
- 自带「重启 SpringBoard（Respring）」按钮
- 采用 rootless 打包，安装到 `/var/jb`

> 说明：本机是 Windows 环境，没有 macOS/Theos 工具链，无法在这里直接产出 `.deb`。
> 仓库里已经附好 **GitHub Actions 自动编译**，推到 GitHub 后点一下就能下载 deb，不需要 Mac。

---

## 一、原理

iPhone SE 3 的 LCD 是方角，系统本身不会裁切屏幕四角。插件在 SpringBoard 中创建一个：

- 全屏
- 背景透明
- `userInteractionEnabled = NO`（不拦截触摸）
- `windowLevel = UIWindowLevelStatusBar + 100000`（高于状态栏、弹窗、音量 HUD）

的 `UIWindow`，里面放一个 `CAShapeLayer`。路径由「全屏矩形 + 圆角矩形」组成，使用 even-odd 填充规则，最终只有四个角被填成黑色。黑色和 SE 的黑色边框融为一体，看起来就是圆角屏。

因为窗口挂在 SpringBoard 最上层，所以切到任何 App、进入 App 切换器、锁屏、下拉控制中心，圆角都还在。

### 为什么不会挡住点击

一个盖在所有 App 上面的透明窗口，如果参与触摸命中测试，会把本该给前台 App 的触摸“吃掉”。所以窗口类 `CRPassthroughWindow` 重写了：

```objc
- (BOOL)_ignoresHitTest { return YES; }
- (BOOL)_usesWindowServerHitTesting { return NO; }
```

让系统在窗口服务器层面跳过这个窗口的命中测试，实现真正的点击穿透；同时 `userInteractionEnabled = NO`，并重写 `hitTest:` / `pointInside:` 返回 `NO` 作为兜底。这样在 App 内滑动、点击都不会受到影响。

---

## 二、目录结构

```
CornerRound/
├── Makefile                     # 主工程（rootless）
├── control                      # deb 包信息
├── CornerRound.plist            # MobileSubstrate/ElleKit 过滤器（只注入 SpringBoard）
├── Tweak.m                      # 圆角窗口 + 设置读取 + 实时刷新（纯 ObjC）
├── prefs/
│   ├── Makefile                 # 设置面板 bundle
│   ├── CornerRoundPrefs.m       # PSListController 子类
│   └── Resources/
│       ├── Info.plist           # bundle 信息
│       ├── Root.plist           # 设置界面（滑块 / Respring 按钮）
│       └── icon.png             # 入口图标（bundle 内备份）
├── layout/Library/PreferenceLoader/Preferences/
│   ├── CornerRound.plist        # 设置 App 里的入口
│   └── icon.png                 # 入口图标
└── .github/workflows/build.yml  # GitHub Actions 自动打包
```

---

## 三、构建方式 A：GitHub Actions（推荐，不需要 Mac）

1. 在 GitHub 新建一个仓库（Private 也可以）。
2. 把本目录 **里面的内容** 上传到仓库根目录（保证根目录能直接看到 `Makefile` 和 `.github/`）。
3. 打开仓库的 **Actions** 页 → 左侧 **Build Tweak** → 右侧 **Run workflow** → 运行。
4. 等 5–10 分钟，进入这次运行记录，在页面底部 **Artifacts** 下载 `CornerRound-deb`。
5. 解压得到类似 `com.xos.cornerround_1.0.0_iphoneos-arm64.deb` 的文件。

> 工作流使用 `macos-14`，自动安装 Theos、ldid、dpkg，并从 `theos/sdks` 下载 iOS SDK。

## 构建方式 B：本地 macOS + Theos

```bash
# 只做一次
brew install ldid dpkg xz
export THEOS=~/theos
git clone --recursive https://github.com/theos/theos.git "$THEOS"
# 把 iOS SDK 放进 $THEOS/sdks（例如 iPhoneOS16.5.sdk）

cd CornerRound
make package FINALPACKAGE=1
# 产物在 packages/
```

Linux/WSL 也可以，但需要按 Theos 文档安装 Linux 工具链（`fakeroot`、`ldid` 等）。

---

## 四、安装

前提（Dopamine 一般已自带，若缺就在 Sileo 里装）：

- `ElleKit`（提供注入）
- `PreferenceLoader`（设置入口）
- `mobilesubstrate` 虚拟依赖（ElleKit 提供）

安装方法任选：

1. 把 `.deb` 传到手机（AirDrop / 文件 App / 爱思等），点开 → 用 **Sileo** 或 **Zebra** 打开 → 安装。
2. 用 **Filza** 找到 deb → 点开 → 安装。
3. SSH/终端：`dpkg -i /var/mobile/.../xxx.deb`（不推荐新手）。

安装完成后 Respring 一次。打开 **设置**，在根列表里能看到 **屏幕圆角** 入口。

---

## 五、使用

设置 → 屏幕圆角：

- **半径**：0–80，默认 30，拖动即时生效（设置界面本身的四角也会跟着变）
- **重启 SpringBoard**：Respring，让 SpringBoard 重新加载插件

建议值：

- 24–30：接近“圆角屏”又不明显影响状态栏
- 32–40：更明显，但左侧时间、右侧电池可能被裁掉一点
- 0：关闭

---

## 六、关于“重启就失效”

这是 **Dopamine 半不完美越狱的正常现象**，不是插件的问题：

- 手机 **完全重启** 后，越狱环境不存在，所有插件（包括本插件）都不会加载；
- 重新打开 **Dopamine** → 点越狱 → 确认 **Load Tweaks** 开启；
- 越狱完成后 SpringBoard 重新注入，插件自动恢复，**半径设置不会丢**。

另外：

- 在 Dopamine 里做 **Userspace Reboot / Respring** 不会丢，插件会重新加载；
- 如果某次 Respring 后没生效，先确认 Dopamine 的 **Load Tweaks** 没有被关掉。

---

## 七、已知限制

1. **状态栏可能被裁切**：SE 的时间/电池本来就贴着屏幕边缘，半径大于 30 时左侧时间或右侧电池可能被黑色圆角切掉一点。把半径调到 24–26 即可。
2. **截图会带黑角**：系统截图截的是整块屏幕，四个黑角会一起进截图。
3. **系统级安全窗口**：Apple Pay 支付界面、部分密码/安全输入界面可能由系统单独合成，插件窗口可能被排除，圆角在这些界面可能不显示，这是正常的。
4. **辅助触控（小白点）**：如果小白点正好停在角落，可能被黑角盖住一部分。
5. **键盘/底部贴边按钮**：底部两角被遮挡后，贴边的按键角落可能被裁掉一点；把半径调到 24 左右即可。
6. 圆角是“视觉遮挡”，不是真正改变 LCD 形状；黑色区域不响应触摸，也不影响手势。

---

## 八、自定义

- 改默认半径：`Tweak.m` 的 `CR_DEFAULT_RADIUS`，以及 `prefs/Resources/Root.plist` 里的 `<real>30</real>`。
- 改包名 / 设置存储域：全局替换 `com.xos.cornerround`（涉及 `control`、`Tweak.m`、`prefs/Resources/Root.plist`、`prefs/CornerRoundPrefs.m`、入口 plist）。
- 改显示名称：`control` 的 `Name`、`prefs/Resources/Root.plist` 的 `title`、`layout/.../CornerRound.plist` 的 `label`。

---

## 九、卸载

Sileo/Zebra 里卸载 **屏幕圆角**，然后 Respring。
如果设置值残留，可删除：

```
/var/mobile/Library/Preferences/com.xos.cornerround.plist
```

---

## 十、排错

| 现象 | 处理 |
| --- | --- |
| 设置里没有入口 | 确认 `PreferenceLoader` 已安装；Respring；确认 deb 是 `iphoneos-arm64` |
| 装完没效果 | 确认 Dopamine 已越狱且 Load Tweaks 开启；看 `/var/jb/Library/MobileSubstrate/DynamicLibraries/CornerRound.dylib` 是否存在 |
| 圆角只在主屏幕有、App 内没有 | 把 `Tweak.m` 里的 `windowLevel` 再调高（如 `UIWindowLevelStatusBar + 200000`）后重新编译 |
| 状态栏被切 | 半径调小到 22–26 |
| 白苹果/安全模式 | 进 Dopamine 关闭 Load Tweaks 后卸载本插件 |

---

## 免责声明

修改系统 UI 有风险，请先确认自己能处理安全模式/重装越狱环境。代码按“尽量少 Hook、只创建一个透明窗口”的思路编写，但仍在真机安装前建议备份重要数据。
