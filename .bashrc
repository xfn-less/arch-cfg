# 命令路径：Go 安装位置和用户脚本目录；已在 PATH 中就不重复添加。
export GOPATH="$HOME/.local/share/go"
case ":$PATH:" in
	*":$HOME/.local/bin:"*) ;;
	*) PATH="$HOME/.local/bin:$PATH" ;;
esac
case ":$PATH:" in
	*":$GOPATH/bin:"*) ;;
	*) PATH="$GOPATH/bin:$PATH" ;;
esac
export PATH

# 下面只给交互式 Bash 用；非交互脚本仍继承上面的 PATH。
[[ $- == *i* ]] || return

# 提示符：时间、完整工作目录；\[ \] 不计入光标列宽。
PS1='\[\e[1m\]\A \w \$ \[\e[0m\]'

# Bash 命令补全，以及 fzf 快捷键：Ctrl+T 文件、Alt+C 目录、Ctrl+R 历史。
. /usr/share/bash-completion/bash_completion
eval "$(fzf --bash)"

# fzf 通用外观：精确匹配、候选在上、右侧预览。
export FZF_DEFAULT_OPTS='--style minimal --layout reverse --info inline --exact --preview-window=right,50%,wrap'
# Ctrl+T 和 Tab 补全的预览：图片转字符图，目录列内容，文本读前 120 行。
_fzf_preview='
	case $(file --mime-type -b {}) in
		image/*) chafa -f symbols -s "${FZF_PREVIEW_COLUMNS}x${FZF_PREVIEW_LINES}" {} ;;
		inode/directory) ls -la --color=always {} ;;
		text/*|*/xml|*/json|*/javascript) sed -n "1,120p" {} ;;
		*) file {} ;;
	esac
'
# Ctrl+T 支持 Tab 多选；路径用 **<Tab> 调出 fzf 模糊补全。
export FZF_CTRL_T_OPTS="--preview '$_fzf_preview' --preview-window right,50%,noborder"
export FZF_COMPLETION_OPTS="--preview '$_fzf_preview' --preview-window right,50%,noborder"
export FZF_ALT_C_OPTS="--preview 'ls -la --color=always {}' --preview-window right,50%,noborder"
# 历史搜索时 Ctrl+Y 复制选中命令到 Wayland 剪贴板。
export FZF_CTRL_R_OPTS="--bind 'ctrl-y:execute-silent(printf %s {2..} | wl-copy)+abort'"
unset _fzf_preview

# 阻止 > 意外覆盖已有文件（需要覆盖时用 >|）。
set -o noclobber

# 默认文本编辑器和常用短命令。
export EDITOR=vis VISUAL=vis

# 交互式文件操作：覆盖/删除前询问；复制、移动时显示实际动作。
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -i'
# 显示隐藏文件，但不展开 Git 元数据目录。
alias tree='tree -a -I .git'

# 日常列表显示隐藏文件、目录优先，跳过 .git；eza 的 -T/-R 可递归显示。
alias ls='eza -a -I .git --group-directories-first'
alias ld='ls -l'
alias ls2='ls -T -L 2'
alias ls3='ls -T -L 3'
alias gl='git clone --depth=1'
alias cfg='git --git-dir="$HOME/.cfg" --work-tree="$HOME"'

# 批量暂存清单（~/arch-cfg/cfg-track.list）里的文件/文件夹；路径相对家目录，每行一个。
cfgadd() {
	local list="$HOME/arch-cfg/cfg-track.list" p
	local -a paths=()
	[[ -f $list ]] || { printf 'cfgadd: 清单不存在: %s\n' "$list" >&2; return 1; }
	while IFS= read -r p || [[ -n $p ]]; do
		[[ $p =~ ^[[:space:]]*(#|$) ]] && continue
		if [[ -e $HOME/$p ]]; then
			paths+=("$HOME/$p")
		else
			printf 'cfgadd: 跳过不存在的路径: %s\n' "$p" >&2
		fi
	done <"$list"
	((${#paths[@]})) || { printf 'cfgadd: 清单为空\n'; return 0; }
	cfg add -- "${paths[@]}" &&
		printf '\n已暂存清单中的 %d 项，当前暂存区：\n' "${#paths[@]}" &&
		cfg diff --cached --stat
}

# 包管理选择器：Tab 多选、Enter 确认、Esc 取消；已装的包标 *。
# pacs 从官方/archlinuxcn 仓库选包安装，parus 额外包含 AUR。
pacs() {
	pacman -Sl core extra multilib archlinuxcn |
		awk '{
			r = $1
			if (r == "core") r = "co"
			else if (r == "extra") r = "ex"
			else if (r == "multilib") r = "ml"
			else if (r == "archlinuxcn") r = "cn"
			mark = ($NF == "[installed]") ? "*" : " "
			printf "%-3s %s %s\n", r, $2, mark
		}' |
		fzf -m --preview 'pacman -Si {2}' |
		awk '{print $2}' |
		xargs -r -o sudo pacman -S --needed --
}

parus() {
	# paru -Sl 已含 aur；不要再拼 -Sla，否则 AUR 整表翻倍
	paru -Sl |
		awk '{
			r = $1
			if (r == "core") r = "co"
			else if (r == "extra") r = "ex"
			else if (r == "archlinuxcn") r = "cn"
			else if (r == "multilib") r = "ml"
			mark = ($NF == "[installed]") ? "*" : " "
			printf "%-3s %s %s\n", r, $2, mark
		}' |
		fzf -m --preview 'paru -Si {2}' |
		awk '{print $2}' |
		xargs -r -o paru -S --needed --
}

# 删除包：pacr 只列显式安装的包，paca 列所有已装包；paco 清理孤儿。
alias pacr='pacman -Qqe | fzf -m --preview "pacman -Qi {1}" | xargs -r -o sudo pacman -Rns --'
alias paca='pacman -Qq | fzf -m --preview "pacman -Qi {1}" | xargs -r -o sudo pacman -Rns --'
alias paco='sudo pacman -Rns $(pacman -Qdtq)'

# 历史记录：保留较多条目，多个终端共享追加写入。
HISTSIZE=100000
HISTFILESIZE=200000
# erasedups: 写入时清掉历史里同命令；不要 ignorespace，行首空格也会记
HISTCONTROL=erasedups
shopt -s histappend lithist

# 每条命令后写入历史；保留此前已有的 PROMPT_COMMAND。
PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# OpenSSH agent (systemd --user ssh-agent.socket)
export SSH_AUTH_SOCK="${XDG_RUNTIME_DIR}/ssh-agent.socket"

# 每个交互终端启动时显示系统摘要。
fastfetch
