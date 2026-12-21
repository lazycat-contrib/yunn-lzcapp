# 韵声 · Yunn for LazyCat

[韵声 Core](https://github.com/ca-x/yunn) 的懒猫微服适配。支持电脑和手机浏览器播放本地音乐、搜索、收藏和歌单。声音从打开网页的设备输出，无需给微服接声卡。本适配未启用原生 TLS 接口和 mDNS 广播。

![电脑端曲库](.github/screenshots/pc-library.png)

## 安装与配对

1. 使用 **懒猫 OS 1.6.3 或更高版本**、amd64 微服。确认宿主网络的 TCP 7878 端口空闲。需要已发布的 Core 镜像和包含 `web.player` 权益的有效韵声授权凭证；本仓库不提供凭证。
2. 在微服媒体目录创建 `Music` 子目录，放入音乐。安装时允许宿主网络和媒体读取，填写授权凭证，不要填写签名密钥或配对码。音乐以只读方式挂载，默认每 15 分钟刷新一次。
3. 在 `core` 容器终端执行 `yunn-core pin /data/yunn.toml`，从懒猫启动器打开应用，在网页输入一次性配对码。管理设备时请用独立的浏览器配置和 `yunn-core admin-pin /data/yunn.toml`。

保留懒猫网关鉴权。Core 使用 Host 网络，仅绑定 `host.lzcapp` 解析出的 IPv4 地址，网关转发至 `http://host.lzcapp:7878/`。不要将端口转发至公网。无法启动时检查域名解析、端口占用、音乐目录可读性和 `/data` 对 UID 10001 的写权限。

状态保存在 `/lzcapp/var/core`，包含敏感凭证。升级前请备份，勿公开上传。`yunn.toml` 和 `license.token` 启动时由部署参数生成；换证请更新部署参数并重启。详见 [Core 运维说明](https://github.com/ca-x/yunn/blob/main/docs/core.md)。

## 构建与发布

```sh
npx --yes --package=@lazycatcloud/lzc-cli@2.0.9 lzc-cli project lint
mkdir -p dist
npx --yes --package=@lazycatcloud/lzc-cli@2.0.9 lzc-cli project release -o dist/application.lpk
```

本地 LPK 只供核对配置，不内嵌镜像。请先确认 `ghcr.io/ca-x/yunn-core` 的目标稳定版可匿名拉取，在目标微服验证安装、启动、配对、播放、重启及升级数据保留。

在 [LazyCat LPK](https://github.com/lazycat-contrib/yunn-lzcapp/actions/workflows/lazycat.yml) 选择 `main`，默认 `publish=false` 仅预检。确认预检选中的稳定版本与实测版本一致后，设 `publish=true` 才会执行发布。工作流将镜像转存至 `registry.lazycat.cloud`，生成版本化 LPK 和 GitHub Release，提交懒猫官方商店审核并同步喵喵商店。以各商店实际审核与可见状态为准。
