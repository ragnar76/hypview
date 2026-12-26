#!/bin/sh
# Write gitvers.h (in the current directory) with the abbreviated commit id.
# usage: gitvers.sh <top source directory>
top=${1:-..}
id=`git -C "$top" rev-parse HEAD 2>/dev/null`
# git may be missing, or refuse a repository owned by another user
if test -z "$id" && test -f "$top/.git/HEAD"; then
	id=`cat "$top/.git/HEAD"`
	case $id in
	"ref: "*)
		ref=${id#ref: }
		if test -f "$top/.git/$ref"; then
			id=`cat "$top/.git/$ref"`
		else
			id=`sed -n "s| $ref\$||p" "$top/.git/packed-refs" 2>/dev/null`
		fi
		;;
	esac
fi
id=`printf '%.6s' "$id"`
echo "#define HYPVIEW_GIT_ID \"${id:-unknown}\"" > gitvers.tmp
# keep the old file if nothing changed, to avoid needless recompiling
if cmp -s gitvers.tmp gitvers.h; then rm gitvers.tmp; else mv gitvers.tmp gitvers.h; fi
