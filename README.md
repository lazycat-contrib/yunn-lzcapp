# 韵声 · Yunn for LazyCat

[韵声 Core](https://github.com/ca-x/yunn) 的懒猫微服适配。支持电脑和手机浏览器播放本地音乐、搜索、收藏和歌单。声音从打开网页的设备输出，无需给微服接声卡。本适配未启用原生 TLS 接口和 mDNS 广播。

![电脑端曲库](.github/screenshots/pc-library.png)

## 安装与配对

1. 使用 **懒猫 OS 1.6.3 或更高版本**、amd64 微服。仅管理员可见，每位管理员启动独立的 Core 实例。Host 模式共享宿主网络，每个实例必须填写不同的空闲 TCP 端口（1024–65535，例如 `7878`、`7879`，不加前导零）。需要已发布的 Core 镜像和包含 `web.player` 权益的有效韵声授权凭证；本仓库不提供凭证。
2. 在微服媒体目录创建 `Music` 子目录，放入音乐。安装时允许宿主网络和媒体读取，填写授权凭证，不要填写签名密钥或配对码。音乐以只读方式挂载，默认每 15 分钟刷新一次。
3. 在 `core` 容器终端执行 `yunn-core pin /data/yunn.toml`，从懒猫启动器打开应用，在网页输入一次性配对码。管理设备时请用独立的浏览器配置和 `yunn-core admin-pin /data/yunn.toml`。

保留懒猫网关鉴权，不设置公开路径。首次配对后，同一浏览器会凭设备令牌自动重连，不等同于懒猫账号单点登录。曲库只读挂载，无浏览器文件上传、下载入口。Core 仅绑定 `host.lzcapp` 解析出的 IPv4 地址，网关与 Core 使用相同的部署端口。不要将端口转发至公网。若提示端口占用，请先停用冲突实例并重新配置端口，不要在冲突地址输入凭证。无法启动时检查域名解析、音乐目录可读性和 `/data` 对 UID 10001 的写权限。

每位管理员的数据库、配对记录、缓存与凭证保存在 `/lzcapp/var/core/<部署用户 UID 的 SHA-256>`，音乐源仍是只读的媒体目录。升级前请备份，勿公开上传。旧的单实例数据不会自动迁移。`yunn.toml` 和 `license.token` 启动时由部署参数生成；换证请更新部署参数并重启。详见 [Core 运维说明](https://github.com/ca-x/yunn/blob/main/docs/core.md)。

## 构建与发布

```sh
npx --yes --package=@lazycatcloud/lzc-cli@2.0.9 lzc-cli project lint
mkdir -p dist
npx --yes --package=@lazycatcloud/lzc-cli@2.0.9 lzc-cli project release -o dist/application.lpk
```

本地 LPK 只供核对配置，不内嵌镜像。请先确认 `ghcr.io/ca-x/yunn-core` 的目标稳定版可匿名拉取，在目标微服验证安装、启动、配对、播放、重启及升级数据保留。

在 [LazyCat LPK](https://github.com/lazycat-contrib/yunn-lzcapp/actions/workflows/lazycat.yml) 选择 `main`，默认 `publish=false` 仅预检。确认预检选中的稳定版本与实测版本一致后，设 `publish=true` 才会执行发布。工作流将镜像转存至 `registry.lazycat.cloud`，生成版本化 LPK 和 GitHub Release，提交懒猫官方商店审核并同步喵喵商店。以各商店实际审核与可见状态为准。
