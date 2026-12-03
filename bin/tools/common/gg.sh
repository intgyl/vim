_gg_run() {
	local caller="$1"
	local flags="$2"
	shift 2
	local pattern="$*"
	local grep_bin
	local color_opt
	local perl_color
	local grep_rc
	local perl_rc

	if [ -z "$pattern" ]; then
		echo "Usage: $caller <pattern>" >&2
		return 1
	fi

	if command -v ggrep >/dev/null 2>&1; then
		grep_bin="ggrep"
	else
		grep_bin="grep"
	fi

	color_opt="--color=never"
	perl_color=""
	if [ -t 1 ]; then
		color_opt="--color=always"
		perl_color="1"
	fi

	command "$grep_bin" "$color_opt" -Z "$flags" -e "$pattern" ./ |
		_GG_COLOR="$perl_color" perl -pe '
			$|=1;
			my $color = $ENV{_GG_COLOR};
			my $plus = $color ? " \e[36m\e[K+\e[m\e[K" : " +";
			if (s/\x00((?:\e\[[0-9;]*[mK])*\d+(?:\e\[[0-9;]*[mK])*)\K:/ /) {
				s/\x00/$plus/;
			} elsif (s/^([^:\x00\n]+):((?:\e\[[0-9;]*[mK])*\d+(?:\e\[[0-9;]*[mK])*):/
				($color && $1 !~ m{\e} ? "\e[35m\e[K$1\e[m\e[K" : $1) .
				$plus .
				($color && $2 !~ m{\e} ? "\e[32m\e[K$2\e[m\e[K" : $2) .
				($color ? "\e[36m\e[K \e[m\e[K" : " ")
			/e) {
			}
		'
	set -- "${pipestatus[@]:-${PIPESTATUS[@]}}"
	grep_rc="${1:-0}"
	perl_rc="${2:-0}"
	if [ "$grep_rc" -eq 0 ] && [ "$perl_rc" -ne 0 ] && [ "$perl_rc" -ne 141 ]; then
		return "$perl_rc"
	fi
	return "$grep_rc"
}

unalias gg ggw 2>/dev/null || true

gg() {
	_gg_run gg -inrH "$@"
}

ggw() {
	_gg_run ggw -inrHw "$@"
}
