# Arch 系统配置

这是 `~/arch-cfg` 下的普通 Git 仓库。用 `git -C ~/arch-cfg` 或 Bash 的 `cfg` 别名查看和提交。`cfgadd` 会按 `cfg-track.list` 暂存这里的安装文件。

这台机器已经部署了键位、设备隐私规则、zram、Mihomo 服务和 MSI 风扇控制。重装系统、换硬件或改变对应行为时，再运行需要的脚本。

| 用途 | 运行方式 |
| --- | --- |
| 键位和 Vial 规则 | 安装 `keyd` 后运行 `sh keyd/apply-keyd.sh`。 |
| 摄像头与板载麦克风规则 | 运行 `sh privacy/apply-privacy.sh`。摄像头驱动规则重启后生效。 |
| zram 交换空间 | 运行 `sh zram/apply-zram.sh`。 |
| Mihomo 服务 | 安装 `mihomo`、准备本机私有配置后运行 `sh mihomo/apply-mihomo.sh`。 |
| MSI 风扇控制 | 仅适用于 MS-14K2，运行 `sudo sh msi-fan/install.sh`。 |

从仓库根目录运行上述命令。完整重装步骤见 [Arch 安装笔记](arch-iso-install.md)。

日常应用直接读取家目录下的现用设置。旧裸仓库、旧 `arch-config` checkout 和迁移时的配置快照存放在 `~/.local/state/cfg-archive.*`。里面的 `working-tree.diff` 和 `staged.diff` 记录了迁移前的未提交改动。
