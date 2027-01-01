# splits on FS
function loadhdr(s, _, a) {
	split(s, a)
	for (i = 1; i <= length(a); ++i)
		__column_names[a[i]] = i
}

function f(name) {
	if (!(name in __column_names))
		err(sprintf("%s: Not a column", name))
	return $__column_names[name]
}
