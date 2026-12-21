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

在新系统上，从仓库根目录以普通用户运行：

```sh
sh install-desktop.sh
```

脚本安装桌面程序和字体，再构建并安装 [Fcitx5 墨然原生码表](packages/fcitx5-moran-native/README.md)，最后把 `home/` 复制到家目录。同名文件会被覆盖。手边已有构建好的包时，可以运行 `sh install-desktop.sh /path/to/fcitx5-moran-native.pkg.tar.zst`，跳过构建。

原生包已装好时，可在桌面终端运行 `sh install-desktop.sh --input-only`。这个选项只切换默认中文输入法。若 Fcitx5 正在运行，脚本会等它退出并保存旧设置，再写入新的输入法列表并重启。

`home/` 保存 labwc、Foot、Fcitx5、Bash 和 Readline 设置。Vis 和 Fuzzel 使用默认配置。墨然在仓库里保留原始码表和打包配方，安装后由 Fcitx5 直接使用编译好的码表，运行时无需 Rime 或 Qt WebEngine。

要用齐 Bash 里的命令，再安装 `bash-completion fzf chafa file eza tree fastfetch wl-clipboard openssh`，并按需安装 `paru`。Bash 的 SSH agent 设置使用 `ssh-agent.socket`，重装后可以用 `systemctl --user enable --now ssh-agent.socket` 启用。

labwc 自启里的 `eDP-1`、`1.5×` 缩放和夜间色温的经纬度对应这台机器。换机器时按实际屏幕和地点调整。Git 身份、Firefox 登录数据、Rime 用户历史、SSH 密钥，以及依赖本机脚本的 `xray-backup` 定时器需要另行恢复。
