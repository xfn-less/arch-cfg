# arch-cfg

裸 Git 仓库在 `~/.cfg`，工作区是家目录 `~`，远端是 `git@github.com:xfn-less/arch-cfg.git`。`cfg` 是 `~/.bashrc` 里的别名。下面带路径的 Git 命令从 `~` 执行，路径都相对于家目录。`status.showUntrackedFiles no` 只是让状态列表不显示未跟踪文件，**并没有忽略它们**。

## 日常工作流

用户配置直接编辑正在使用的文件，不用复制或运行安装脚本：

```sh
cd ~
cfg status -sb
cfg diff
cfg add -u                 # 只暂存已跟踪文件的修改和删除
cfg diff --cached         # 提交前检查暂存内容
cfg commit -m '说明这次修改'
cfg push
```

第一次纳入新文件：`cfg add .config/app/config.toml`。临时查看某目录下隐藏的未跟踪文件：`cfg status -uall -- .config/app/`。工作区是整个家目录，**不要使用不带具体路径的 `cfg add .` 或 `cfg add -A`**，以免加入无关文件。

批量暂存固定清单：把相对家目录的文件或文件夹路径逐行写入 `~/arch-cfg/cfg-track.list`（支持 `#` 注释），然后运行 `cfgadd`（函数定义在 `~/.bashrc`，任意目录下均可执行）。它会对清单内所有路径执行 `cfg add`（新文件、修改、删除都会暂存），并打印当前暂存区统计；注意不要加入含缓存、日志等杂物的目录。

移动已跟踪文件用 `cfg mv 旧路径 新路径`，移动和暂存一步完成。如果已经用普通 `mv` 移动，**提交前**执行 `cfg add -A -- 旧路径 新路径`；如果先用了 `cfg add -u` 暂存旧路径的删除，还要 `cfg add 新路径`。若删除已经提交，就另行提交新路径。移动脚本后，记得更新脚本内的相对路径及本文中的命令。

`cfg ls-files` 列出所有已跟踪文件；普通 `tree` 默认显示隐藏文件并跳过 `.git`。`cd -` 可以切回上一个目录，再运行一次会切回来。交互式 Bash 中 `cp`、`mv` 默认带 `-iv`（覆盖前询问、显示动作），`rm` 默认带 `-i`（删除前询问）；这些别名不影响脚本和 `sudo cp` 等命令。旧仓库的 `backup-push.sh` 不会备份这个裸仓库。

## 日常命令行工具

交互式 Bash 中 `ls` 使用 eza：默认显示隐藏文件、目录优先、隐藏 `.git`；`ld` 看详细列表，`ls2`、`ls3` 分别看两层、三层目录树。`ls -R` 可不限制层数地递归列出。需要原版 `ls` 时用 `command ls`。这些别名只在交互式 Bash 中生效，不会改变脚本里的 `ls`。

筛选输出用管道 `|`，例如 `ls -1 | rg -i 'png'`；将结果保存到新文件用 `> 文件`，追加用 `>> 文件`。Bash 已开启 `noclobber`，`>` 不会覆盖已有文件；确实要覆盖时用 `>| 文件`。树形输出带线条，不适合当作可供脚本处理的路径列表。

常用的 `rg`（搜索文本）、`fzf`（模糊选择）已安装。不要为了“替换”而把 `grep`、`find`、`cat` 等全局改成别名：参数和输出不完全兼容，尤其容易影响复制来的命令。新工具可以先用自己的名字熟悉，再决定是否需要快捷别名。

Emacs 和 Neovim 配置从旧仓库 `8317e4b` 恢复到 `~/.config/emacs/`、`~/.config/nvim/`，由本裸仓库直接跟踪；已安装 `emacs-wayland` 和 `neovim`。Neovim 首次启动会联网安装插件；Emacs 缺少插件时先使用内置功能，不在启动时自动联网，需联网后自行安装所需包（尤其 `pinyinlib`）。格式化器和语言服务器也需按需安装。

## 系统配置

`/etc` 等需要 root 权限的位置仍需保留一份源文件。源文件集中在 `~/arch-cfg/`，由家目录裸仓库跟踪；修改后只重跑对应的脚本，**脚本不会自动执行**：

```sh
sh ~/arch-cfg/privacy/apply-privacy.sh  # 摄像头规则和 WirePlumber 麦克风规则；驱动黑名单需重启生效
sh ~/arch-cfg/keyd/apply-keyd.sh        # 检查三份键位配置、安装 Vial 规则并重启 keyd；先留好鼠标/触摸板
sh ~/arch-cfg/mihomo/apply-mihomo.sh    # 私有配置仍来自 ~/arch-work/xray-config/
```

运行前需另行安装所需软件包并准备 Mihomo 私有配置。这些脚本不安装整个系统、不创建用户、不管理密钥。键盘现在使用 keyd；`~/arch-cfg/keyd/` 是键位与 Vial 规则的源文件。重装笔记在 `~/arch-cfg/arch-iso-install.md`；msi-fan 资料在 `~/arch-cfg/msi-fan/`。Vis（`~/.config/vis/`）和 Mako（`~/.config/mako/config`）直接跟踪现用文件。
