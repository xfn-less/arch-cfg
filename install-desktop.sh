#!/bin/sh
set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

restore_settings() {
    restart_fcitx=no
    if fcitx5-remote --check >/dev/null 2>&1; then
        fcitx5-remote -e
        attempts=0
        while fcitx5-remote --check >/dev/null 2>&1; do
            if [ "$attempts" -ge 50 ]; then
                printf '%s\n' 'Fcitx5 尚未退出，配置文件还没有覆盖。' >&2
                return 1
            fi
            attempts=$((attempts + 1))
            sleep 0.1
        done
        restart_fcitx=yes
    fi

    if [ "$1" = input ]; then
        config_dir=${XDG_CONFIG_HOME:-$HOME/.config}
        install -Dm600 "$repo/home/.config/fcitx5/profile" "$config_dir/fcitx5/profile"
    else
        cp -a "$repo/home/." "$HOME/"
    fi

    if [ "$restart_fcitx" = yes ] ||
       { [ "$1" = input ] && [ -n "${WAYLAND_DISPLAY:-${DISPLAY:-}}" ] &&
         busctl --user --timeout=3s list >/dev/null 2>&1; }; then
        fcitx5 -d
    fi
}

if [ "$#" -gt 1 ]; then
    printf '用法: %s [本地码表包.pkg.tar.zst | --input-only]\n' "$0" >&2
    exit 2
fi

package=${1-}
if [ "$package" = --input-only ]; then
    pacman -Q fcitx5-moran-native >/dev/null
    restore_settings input
    printf '%s\n' '已将默认中文输入设为墨然原生码表。'
    exit 0
fi

if [ -n "$package" ]; then
    case $package in
        /*) ;;
        *) package=$PWD/$package ;;
    esac
    if [ ! -r "$package" ]; then
        printf '无法读取安装包：%s\n' "$package" >&2
        exit 2
    fi
    if [ "$(pacman -Qp -- "$package" | cut -d ' ' -f 1)" != fcitx5-moran-native ]; then
        printf '需要 fcitx5-moran-native 安装包。\n' >&2
        exit 2
    fi
fi

sudo pacman -S --needed labwc foot fuzzel firefox vis vis-lexers \
    fcitx5 libime wlr-randr swayidle swaylock wlopm wlsunset \
    ttf-inconsolata wqy-microhei xdg-utils

if [ -z "$package" ]; then
    sudo pacman -S --needed base-devel python libarchive
    build_dir=$(mktemp -d)
    trap 'rm -rf -- "$build_dir"' EXIT
    cd "$repo/packages/fcitx5-moran-native"
    export PKGDEST="$build_dir" BUILDDIR="$build_dir/work" SRCDEST="$build_dir/source"
    mkdir -p "$BUILDDIR" "$SRCDEST"
    for cached in /var/cache/pacman/pkg/fcitx5-chinese-addons-*.pkg.tar.zst; do
        if [ -r "$cached" ]; then
            cp -p -- "$cached" "$SRCDEST/"
        fi
    done
    makepkg
    package=$(makepkg --packagelist)
fi

sudo pacman -U --needed -- "$package"
restore_settings desktop
printf '%s\n' '桌面配置已复制。下次登录 labwc 时会使用墨然原生码表。'
