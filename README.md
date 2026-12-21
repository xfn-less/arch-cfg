# Arch 系统配置

这是 `~/arch-cfg` 下的普通 Git 仓库。从仓库目录直接用 `git`。

键位、设备隐私规则、zram、Mihomo 和风扇控制已经部署在这台机器上。重装或需要改变对应设置时，从仓库根目录运行相应脚本即可。

| 用途 | 命令 |
| --- | --- |
| 键位和 Vial | `sh keyd/apply-keyd.sh` |
| 摄像头和板载麦克风规则 | `sh privacy/apply-privacy.sh` |
| zram | `sh zram/apply-zram.sh` |
| Mihomo 服务 | `sh mihomo/apply-mihomo.sh` |
| MSI MS-14K2 风扇控制 | `sudo sh msi-fan/install.sh` |

Mihomo 的私有配置需另行准备。完整重装步骤见 [Arch 安装笔记](arch-iso-install.md)。

## 恢复日常桌面

在新系统安装日常应用和 labwc 自启用到的程序：

```sh
sudo pacman -S --needed labwc foot fuzzel firefox vis vis-lexers \
    fcitx5-rime wlr-randr swayidle swaylock wlopm wlsunset \
    ttf-inconsolata wqy-microhei
```

在新用户的家目录还没有同名配置时，从仓库根目录运行 `cp -a home/. "$HOME/"`，然后登录 labwc。`home/` 里的路径与家目录对应，已经包含 labwc、Foot、Fcitx5、Rime 墨然方案和码表、Firefox 网页关联，以及现用 Bash 和 Readline 文件。Vis 和 Fuzzel 使用默认配置。Rime 会在启动时构建词库。

要用齐 Bash 里的命令，再安装 `bash-completion fzf chafa file eza tree fastfetch wl-clipboard openssh`，并按需安装 `paru`。Bash 的 SSH agent 设置使用 `ssh-agent.socket`，重装后可以用 `systemctl --user enable --now ssh-agent.socket` 启用。

labwc 自启里的 `eDP-1`、`1.5×` 缩放和夜间色温的经纬度对应这台机器。换机器时按实际屏幕和地点调整。Git 身份、Firefox 登录数据、Rime 用户历史、SSH 密钥，以及依赖本机脚本的 `xray-backup` 定时器需要另行恢复。
