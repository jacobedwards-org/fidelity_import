function loadmapping(file, maps, _, map, count, tmp) {
	while ((getline map < file) > 0) {
		# Not allowing comments to start midline right now.
		# It can be added later if it seems like the right call.
		if (map ~ /^#|^[ 	]*$/)
			continue
		if (split(map, parts, "	") != 2)
			err(sprintf("%s: Tab in value", map))
		maps[parts[1]] = parts[2]
		++count
	}
	close(file)
	return count
}

# CAVEAT: Empty mapping values not supported
function resolve_map(k, mapping) {
	if (k in mapping)
		return mapping[k]
	return ""
}

function resolve_regex_map(s, maps, _, matched) {
	for (k in maps) {
		if (match(s, k) == 1 && RLENGTH == length(s)) {
			print "GOOD" > "/dev/stderr"
			if (matched)
				err("%s: %s and %s match", s, k, matched)
			matched = k
		}
	}
	if (!matched)
		return ""
	return maps[matched]
}


function err(msg) {
	print msg > "/dev/stderr"
	exit status=1
}

function config(path) {
	return ENVIRON["CONFIG"] "/" path
}

function istype(type, s, _, types, sparts) {
	if (s == type)
		return 1
	split(type, types, "/")
	if (!index(s, "/") && s == types[1])
		return 1
	return 0
}
