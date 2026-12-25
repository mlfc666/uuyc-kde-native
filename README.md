# uuyc-kde-native

网易 UU 远程**官方原生 Linux 客户端**（`uuyc-bin`）在 KDE Plasma Wayland 下的兼容修复包。

不依赖 Wine，不需要 CUDA，全部内容放在用户目录下。

## 内容

`native-linux-kde-fix/` —— 补丁包本体，构建、安装与原理见 [native-linux-kde-fix/README.md](native-linux-kde-fix/README.md)。

## 快速开始

### 方式一：pacman 包（推荐）

从 MlfcRepo 装（系统级，文件由 pacman 管理）：

```sh
yay -S uuyc-kde-native
# 或手动装本仓库 release 里的 .pkg.tar.zst
uuyc-kde setup
```

`uuyc-kde setup` 只处理每用户的部分：启用 systemd 用户单元、拉起官方客户端。首次运行会在 KDE 弹出屏幕共享授权框，勾选「记住」即可。其余命令：`status`、`doctor`、`uninstall`。

### 方式二：源码安装（用户目录）

先装官方客户端（Manjaro/Arch 用 AUR）：

```sh
yay -S uuyc-bin
```

在本目录下，于**已登录的 Plasma Wayland 桌面终端**执行（不要 `sudo`，系统步骤会自动提权）：

```sh
sh native-linux-kde-fix/install.sh
```

安装完成后：

- 屏幕共享与远程输入授权在 KDE 弹出框里勾选「记住」
- 三个用户服务会自动启动并设为开机自启：`uuyc-kde-bridge`、`uuyc-kde-clipboard`、`uuyc-gui`

诊断：

```sh
journalctl --user -u uuyc-kde-bridge -u uuyc-kde-clipboard -n 40 --no-pager
```

## 本仓库相对上游的修复

在 `native-linux-kde-fix` 基础上额外修正了三处：

| 问题 | 现象 | 修法 |
| --- | --- | --- |
| 分数缩放下的指针偏移 | 125% 缩放时鼠标落点系统性偏右下 | `NotifyPointerMotionAbsolute` 转发前按显示器缩放折算到合成器逻辑坐标 |
| 输出查询超时判死 | 插拔显示器或改分辨率后远控永久失效 | `kscreen-doctor` 超时改为退避重试，而非直接判定无显示器 |
| 会话撤销后无法恢复 | `Could not register app ID: Connection already associated with an application ID` | Portal `Register` 只做一次；会话被撤销后异步重新授权（指数退避，最多 5 次） |

随后又修复：

| 问题 | 现象 | 修法 |
| --- | --- | --- |
| 125% 缩放下远控无画面 | 会话和 PipeWire 节点已建立，但 UU 不消费抓屏流、编码器不工作 | 向 UU 上报与 KWin PipeWire 节点一致的物理几何（`Parameters.size` 用物理尺寸，`DisplayConfig` 缩放报 `1.0`）；输入仍按 KScreen 真实缩放折算 |
| 开机时首连失败 | `uuyc.socket` 可能在桥接注册 Mutter 总线名前启动 root 后台 | `uuyc.service` 增加有上限的 `ExecStartPre`，等待 `org.gnome.Mutter.DisplayConfig` 在会话总线出现 |

## 目录结构

```
native-linux-kde-fix/
├── build.sh              构建 bus.so 与剪贴板桥
├── install.sh            用户级安装（服务、drop-in、端点）
├── install-system.sh     系统级步骤（需 root）
├── uninstall.sh          卸载
├── make-dist.sh          打包分发
├── scripts/              桥接与几何转换
├── src/                  C 源码
├── systemd/              用户单元
├── protocols/            ext-data-control-v1
└── tests/                自检
```

## 上游与许可

补丁包来源：[zyk-miao/UUWay](https://github.com/zyk-miao/UUWay) 的 `native-linux-kde-fix/`，设计与更早实现见 [GaryOAO/UUWay](https://github.com/GaryOAO/UUWay)（Wine 方案，与本仓库不同）。

许可证见 [native-linux-kde-fix/LICENSE](native-linux-kde-fix/LICENSE)（AGPL-3.0）。本仓库不包含 UU 客户端本体、账号数据或 Portal 令牌。
