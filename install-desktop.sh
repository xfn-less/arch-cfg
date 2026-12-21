#!/bin/sh
set -eu

if [ "$#" -gt 1 ]; then
    printf '用法: %s [本地码表包.pkg.tar.zst]\n' "$0" >&2
    exit 2
fi

repo=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
package=${1-}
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
cp -a "$repo/home/." "$HOME/"
printf '%s\n' '桌面配置已复制。下次登录 labwc 时会使用墨然原生码表。'
