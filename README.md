# 韵声 · Yunn for LazyCat

[韵声 Core](https://github.com/ca-x/yunn) 的懒猫微服适配。支持电脑和手机浏览器播放本地音乐、搜索、收藏和歌单。声音从打开网页的设备输出，无需给微服接声卡。本适配未启用原生 TLS 接口和 mDNS 广播。

![电脑端曲库](.github/screenshots/pc-library.png)

> 当前分支要求包含 `lazycat` 入口的新 Core。清单中的 0.1.0 转存地址是上次发布的基线，不能直接用来安装此分支。等自动跟版更新镜像后，再安装对应的 Release 包。

## 安装与登录

1. 使用 **懒猫 OS 1.6.3 或更高版本**、amd64 微服。仅管理员可见，每人独立实例。Host 模式首个实例默认端口 `7878`，其他实例需选择不同的空闲 TCP 端口（1024–65535）。
2. 授予宿主网络与文稿读写权限。音乐来自个人网盘 `music` 目录，Core 只扫描读取，每 15 分钟刷新。旧版升级前请备份数据，并把原媒体目录 `Music` 的歌曲按原相对路径复制到这里。系统 1.7 及以上需明确授权兼容文稿路径。
3. 登录懒猫，从启动器打开韵声即可自动登录，无需终端或配对码。标准版免费，每实例支持 2 个 Web 配对（含管理员）。设备满员时选择一台旧设备并确认替换，原设备将失去访问权限。
4. 打开「设置 → Core 管理 → 版本与升级」购买、续期、迁移或导入 `.vk`。专业版上限 10 个客户端，旗舰版不限。升级不会为本适配开启原生 TLS 或 mDNS。

所有页面保留懒猫网关鉴权。服务端请求注入检查当前用户、实例和来源，按实例生成登录凭据，不注入到浏览器。Core 使用宿主网络监听，请限制端口仅网关可达，不要转发到公网。无法启动时检查端口冲突、个人网盘权限和数据目录写权限。

音乐和数据分别静态挂载到 `/music`、`/data`。Core 在 `/data` 下按部署用户 UID 的 SHA-256 选择子目录，保留原多实例数据库、配对、缓存与凭证。父目录挂载不是容器级用户隔离。旧单实例数据不会自动迁移。详见 [Core 运维说明](https://github.com/ca-x/yunn/blob/main/docs/core.md)。

[官方文件选择器脚本](https://developer.lazycat.cloud/lazycat-injects/lzc-file-chooser-inject.js) 保留上游依赖声明，SHA-256 为 `4da22e7d0b3167de57a63cb5f31af13a2e98292a17c344ca71bce70331d453b5`。发布前在微服上检查本地文件、网盘和共享目录的授权文件读写。

## 构建与发布

```sh
npx --yes --package=@lazycatcloud/lzc-cli@2.0.9 lzc-cli project lint
mkdir -p dist
npx --yes --package=@lazycatcloud/lzc-cli@2.0.9 lzc-cli project release -o dist/application.lpk
```

本地 LPK 只供核对配置，不内嵌镜像。请先确认 `ghcr.io/ca-x/yunn-core` 的目标稳定版可匿名拉取，在目标微服验证安装、启动、配对、播放、重启及升级数据保留。

[LazyCat LPK](https://github.com/lazycat-contrib/yunn-lzcapp/actions/workflows/lazycat.yml) 每 6 小时（UTC 00:17、06:17、12:17、18:17）检查一次。仅当最新稳定镜像和客户端 Release 版本一致且不是 0.1.0 时，自动转存镜像、生成版本化 LPK 和 GitHub Release，提交懒猫官方审核并同步喵喵商店。相同版本可补交缺失的商店记录。普通推送不发布。手动选择 `main` 默认 `publish=false` 仅预检，勾选才发布。以各商店实际审核与可见状态为准。
