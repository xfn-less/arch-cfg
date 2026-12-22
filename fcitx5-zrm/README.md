# 墨然 · Fcitx5 原生码表

仅将墨然简体主表编译成 Fcitx5 原生码表。候选按码表排序，四码唯一时自动上屏，五码顶屏后把新键留给下一字。超过现用方案四码限制的条目会跳过。包内保留原始码表和署名。

简体主表固定在 [墨然上游 2026-12-19 的快照](https://github.com/rimeinn/rime-moran/blob/0a51643c0fb102c1d413128b6f894a8df1d09373/components/fixed/moran_fixed_simp.dict.yaml)。

运行时使用 Fcitx5 和 LibIME。包里带有来自 Arch `fcitx5-chinese-addons` 5.1.16-1 的 `table`、`punctuation` 和 `pinyinhelper` 模块，不包含 Qt 设置界面、网页词库管理器或 Rime。模块源代码见 [Fcitx5 Chinese Addons 5.1.16](https://github.com/fcitx/fcitx5-chinese-addons/tree/5.1.16)。该包与完整版 `fcitx5-chinese-addons` 冲突，因为两者安装同一套码表模块。

在 Arch 安装 `base-devel`、`fcitx5`、`libime` 和 `python` 后，在此目录运行 `makepkg`。用 `sudo pacman -U` 安装生成的包，重启 Fcitx5 后选「墨然（原生码表）」。
