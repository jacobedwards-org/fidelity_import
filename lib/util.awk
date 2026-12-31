function loadmapping(file, maps, _, map, count, tmp) {
	while ((getline map < file) > 0) {
		if (split(map, parts, "	") != 2)
			err(sprintf("%s: Tab in value", map))
		maps[parts[1]] = parts[2]
		++count
	}
	close(file)
	return count
}

function err(msg) {
	print msg > "/dev/stderr"
	exit status=1
}

function config(path) {
	return ENVIRON["CONFIG"] "/" path
}
