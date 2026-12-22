lfcd() {
	local file directory status=0
	file=$(mktemp -t lf-cwd.XXXXXX) || return
	command lf -last-dir-path "$file" "$@" || status=$?
	directory=$(<"$file")
	unlink -- "$file"
	if (( status != 0 )); then
		return "$status"
	fi
	if [[ -n $directory && $directory != "$PWD" ]]; then
		builtin cd -- "$directory" || return
	fi
}
alias lf=lfcd
