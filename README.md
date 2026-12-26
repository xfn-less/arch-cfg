# Arch 系统配置

基础系统见 [Arch 安装笔记](arch-iso-install.md)。装好后，在仓库根目录按下面的步骤恢复桌面。

## 恢复日常桌面

```sh
sudo pacman -S --needed niri alacritty lf fuzzel firefox \
    ttf-inconsolata wqy-microhei \
    swayidle swaylock swaybg wlsunset brightnessctl grim slurp swappy wl-clipboard wl-clip-persist \
    pipewire-pulse wireplumber xdg-desktop-portal-gtk xdg-utils dconf gnome-themes-extra \
    bash-completion fzf chafa file eza fastfetch openssh vis vis-lexers \
    ripgrep zip unzip 7zip
```

按 [Fcitx5 墨然原生码表](fcitx5-zrm/README.md) 的说明构建并安装码表包。手边已有包时，直接用 `sudo pacman -U` 安装，Pacman 会一并安装 Fcitx5 和 LibIME。

首次启动 Niri 前，按目录复制所需配置。以下命令会覆盖同名文件。

```sh
mkdir -p "$HOME/.config"
cp -a alacritty fcitx5 fontconfig lf niri vis "$HOME/.config/"
cp -a bash/.bashrc bash/.inputrc "$HOME/"
```

需要沿用 Git 身份和设置时，一并复制 [bash/.gitconfig](bash/.gitconfig) 到家目录。Fuzzel 使用默认配置。已有桌面会话时，先退出 Fcitx5，再覆盖它的配置，并重新登录。

Vis 的配置包括系统剪贴板和手动格式化。普通模式下按 `=` 格式化当前文件，前端文件按需安装 `biome`，Go 文件使用 `go` 包里的 `gofmt`。

在 TTY 登录后运行 `niri-session`。**Win+A** 打开 Alacritty，**Win+Enter** 打开 Fuzzel。换电脑时按需调整 Niri 里的屏幕名称、分辨率、缩放和夜间色温位置。

## 按需恢复

- Niri 里的 Helium、Emacs 和 64Gram 快捷键分别对应 `helium-browser-bin`、`emacs-wayland` 和 `64gram-desktop-bin`。备用终端可装 `cool-retro-term`。
- 运行 Android 应用时安装 `waydroid-image`，由它拉入 Waydroid 和容器依赖。
- 需要 Bash 里的 SSH agent 时，运行 `systemctl --user enable --now ssh-agent.socket`。

用 Helium 时，把 [helium/helium-browser-flags.conf](helium/helium-browser-flags.conf) 复制到 `~/.config/`。Helium 启动时会自动加载[笔记填密码插件](helium/note-password-fill/)。仓库移动后，更新配置里的绝对路径。

浏览器资料、SSH 密钥，以及依赖本机脚本的 `xray-backup` 定时器需另行恢复。

## 机器设置

重装或需要改变对应设置时，从仓库根目录运行相应脚本。

| 用途 | 命令 |
| --- | --- |
| 键位和 Vial | `sh keyd/apply-keyd.sh` |
| 摄像头和板载麦克风规则 | `sh privacy/apply-privacy.sh` |
| Mihomo 服务 | `sh mihomo/apply-mihomo.sh` |
| MSI MS-14K2 风扇控制 | `sudo sh msi-fan/install.sh` |

Mihomo 的私有配置需另行准备。
