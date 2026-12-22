# 韵声 · Yunn for LazyCat

[韵声 Core](https://github.com/ca-x/yunn) 的懒猫微服适配。支持电脑和手机浏览器播放本地音乐、搜索、收藏和歌单。声音从打开网页的设备输出，无需给微服接声卡。本适配未启用原生 TLS 接口和 mDNS 广播。

![电脑端曲库](.github/screenshots/pc-library.png)

## 安装与登录

从 [Releases](https://github.com/lazycat-contrib/yunn-lzcapp/releases) 或应用商店安装 0.3.2 起的版本。要求 **懒猫 OS 1.6.3 或更高版本**、amd64 微服，仅管理员可见，每人独立实例。请授予宿主网络和文稿读写权限，系统 1.7 及以上需明确授权兼容文稿路径。

| 设置向导 | 默认值 | 说明 |
| --- | --- | --- |
| 音乐库目录（必填） | `music` | 个人网盘内的相对目录，如 `音乐/专辑 1`。每级目录名可用文字、数字、下划线、短横线，非首位还可用空格和点。不要填绝对路径、`.` 或 `..`。 |
| 韵声管理员账号（必填） | `admin` | 1–64 个字符，不含冒号、控制字符或首尾空白。 |
| 韵声管理员密码（必填） | 随机生成 24 位 | 可保留默认值，或自设 12–128 个字符的独立密码，不要复用懒猫系统密码。 |
| 宿主机 TCP 端口（选填） | `7878` | 每个实例需选择不同的空闲端口（1024–65535）。 |

登录懒猫，从启动器打开韵声即可自动登录，无需终端、OIDC 或配对码。标准版免费，每实例支持 2 个 Web 配对（含管理员）。设备满员时选择一台旧设备并确认替换，原设备将失去访问权限。在「Core 管理 → 版本与升级」购买、续期、迁移或导入 `.vk`。专业版上限 10 个客户端，旗舰版不限。升级不会为本适配开启原生 TLS 或 mDNS。

## 曲库扫描

**升级到 0.3.3 前请先停止应用，备份完整的应用数据目录。** 新版本会自动将曲库数据库升级至 v14，回退时需恢复升级前的副本。音乐文件不变。

将音乐放入向导中指定的目录。Core 先提供网页服务，约 5 秒后后台扫描，之后每轮结束 15 分钟再扫描。管理员可在首页「探索曲库」或侧栏「Core 管理 → 音乐目录」点 **扫描曲库**。手机底部入口为「管理」。

0.3.3 起，第一首歌入库后即可浏览。发现文件时显示目录数，枚举结束后显示处理进度。取消或遇到错误不会撤销已提交的批次；检查网盘目录和授权后，再次扫描可跳过未变化的文件。后台扫描不删除暂时无法访问的曲目。

支持 FLAC、APE/CUE，以及 MP3、AAC、M4A（AAC/ALAC）、Ogg Vorbis、Opus、WAV、AIFF。非原生 FLAC 首次播放需要生成缓存，请预留磁盘空间。[查看具体格式限制](https://github.com/ca-x/yunn/blob/main/docs/core.md#本地验证)。

## 部署与凭据

所有页面保留懒猫网关鉴权。只有实例部署者从正确来源发起的 `POST /api/web/session` 才会由网关覆盖并注入 Basic 凭据和实例密钥。Core 同时校验两者。账号密码不写入浏览器脚本；运行清单和服务环境中的 Base64 不是加密，不要公开或转发。Core 使用宿主网络监听，请限制端口仅网关可达，不要转发到公网。无法启动时检查端口冲突、向导参数、个人网盘权限和数据目录写权限。

只将所选音乐目录挂到 `/music`，Core 仅读取音乐文件。数据挂载到 `/data`。Core 在 `/data` 下按部署用户 UID 的 SHA-256 选择子目录，保留原多实例数据库、配对、缓存与凭证。父目录挂载不是容器级用户隔离。旧单实例数据不会自动迁移。详见 [Core 运维说明](https://github.com/ca-x/yunn/blob/main/docs/core.md)。

[官方文件选择器脚本](https://developer.lazycat.cloud/lazycat-injects/lzc-file-chooser-inject.js) 保留上游依赖声明，SHA-256 为 `4da22e7d0b3167de57a63cb5f31af13a2e98292a17c344ca71bce70331d453b5`。发布前在微服上检查本地文件、网盘和共享目录的授权文件读写。

官方商店在未提供向导参数时也会预渲染清单。此时使用 `music`、`admin` 和按实例生成的独立密钥；正常安装仍要求向导中的三个必填项。不要用固定密码作为预渲染默认值。

## 构建与发布

```sh
npx --yes --package=@lazycatcloud/lzc-cli@2.0.9 lzc-cli project lint
mkdir -p dist
npx --yes --package=@lazycatcloud/lzc-cli@2.0.9 lzc-cli project release -o dist/application.lpk
```

本地 LPK 只供核对配置，不内嵌镜像。请先确认 `ghcr.io/ca-x/yunn-core` 的目标稳定版可匿名拉取，在目标微服验证安装、启动、配对、播放、重启及升级数据保留。

[LazyCat LPK](https://github.com/lazycat-contrib/yunn-lzcapp/actions/workflows/lazycat.yml) 每 6 小时（UTC 00:17、06:17、12:17、18:17）检查一次。仅当最新稳定镜像和客户端 Release 版本一致且不是 0.1.0 时，自动转存镜像、生成版本化 LPK 和 GitHub Release，提交懒猫官方审核并同步喵喵商店。相同版本可补交缺失的商店记录。普通推送不发布。手动选择 `main` 默认 `publish=false` 仅预检，勾选才发布。以各商店实际审核与可见状态为准。
