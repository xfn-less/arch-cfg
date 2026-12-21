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
