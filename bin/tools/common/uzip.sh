# Return 0 if the zip archive extracts into a single top-level directory,
# 1 if it contains loose files or multiple top-level entries, and 2 if the
# archive cannot be inspected or is empty.
_uzip_inspect_archive() {
	local archive="$1"
	local unzip_rc
	local awk_rc

	case "$archive" in
		-*) archive="./$archive" ;;
	esac

	command unzip -Z1 "$archive" 2>/dev/null | awk '
	{
		line = $0
		sub(/\r$/, "", line)
		while (sub(/^\.\//, "", line)) {}
		if (line == "" || line == ".") {
			next
		}
		if (substr(line, 1, 1) == "/" || line == ".." ||
		    line ~ /^\.\.\// || line ~ /\/\.\.\// || line ~ /\/\.\.$/) {
			unsafe = 1
			total++
			next
		}

		total++
		slash = index(line, "/")
		if (slash > 0) {
			top = substr(line, 1, slash - 1)
			has_dir_syntax = 1
		} else {
			top = line
			has_plain_file = 1
		}

		if (!(top in seen)) {
			seen[top] = 1
			count++
		}
	}
	END {
		if (total == 0) {
			exit 2
		}
		if (!unsafe && count == 1 && !has_plain_file && has_dir_syntax) {
			exit 0
		}
		exit 1
	}'
	set -- "${pipestatus[@]:-${PIPESTATUS[@]}}"
	unzip_rc="${1:-0}"
	awk_rc="${2:-0}"
	if [ "$unzip_rc" -ne 0 ]; then
		return 2
	fi
	return "$awk_rc"
}

_uzip_dest_dir() {
	local archive="$1"
	local base_name
	local dest_dir

	base_name="$(basename -- "$archive")"
	dest_dir="${base_name%.[zZ][iI][pP]}"
	if [ -z "$dest_dir" ]; then
		dest_dir="${base_name}_unzip"
	elif [ "$dest_dir" = "$base_name" ] && [ -e "$dest_dir" ] && [ ! -d "$dest_dir" ]; then
		case "$base_name" in
			*.*) dest_dir="${base_name%.*}" ;;
		esac
	fi
	case "$dest_dir" in
		-*) dest_dir="./$dest_dir" ;;
	esac
	printf '%s\n' "$dest_dir"
}

unalias uzip 2>/dev/null || true

uzip() {
	local archive=""
	local has_dest=0
	local passthrough=0
	local skip_next=0
	local after_dashdash=0
	local arg
	local layout_rc
	local dest_dir

	if [ $# -lt 1 ]; then
		command unzip
		return 1
	fi

	for arg in "$@"; do
		if [ "$skip_next" -eq 1 ]; then
			skip_next=0
			continue
		fi
		if [ "$after_dashdash" -eq 1 ]; then
			if [ -z "$archive" ]; then
				archive="$arg"
			fi
			continue
		fi
		case "$arg" in
			--)
				after_dashdash=1
				;;
			-d)
				has_dest=1
				skip_next=1
				;;
			-d*)
				has_dest=1
				;;
			-O|-I|-P)
				skip_next=1
				;;
			-h|--help|-l|-t|-v|-z|-Z*)
				passthrough=1
				;;
			-*)
				;;
			*)
				if [ -z "$archive" ]; then
					archive="$arg"
				fi
				;;
		esac
	done

	if [ "$has_dest" -eq 1 ] || [ "$passthrough" -eq 1 ] || [ -z "$archive" ]; then
		command unzip "$@"
		return "$?"
	fi

	_uzip_inspect_archive "$archive"
	layout_rc="$?"
	if [ "$layout_rc" -eq 0 ] || [ "$layout_rc" -eq 2 ]; then
		command unzip "$@"
		return "$?"
	fi

	dest_dir="$(_uzip_dest_dir "$archive")"
	if [ -e "$dest_dir" ] && [ ! -d "$dest_dir" ]; then
		echo "uzip: destination '$dest_dir' exists and is not a directory" >&2
		return 1
	fi
	echo "$dest_dir"
	command unzip -d "$dest_dir" "$@"
}
