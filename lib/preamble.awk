function preamble(date, payee, desc, incomplete) {
	if (stale)
		printf "\n"
	else
		stale = 1


	printf "%s  %s", date, payee
	if (desc || incomplete) {
		printf "  ;"
		if (desc)
			printf " %s", desc
		if (incomplete)
			printf " :%s:", c["incomplete_tag"]
	}
	printf "\n"
}
