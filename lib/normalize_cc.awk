BEGIN {
	FS = OFS = "	"
	date = 1
	action = 2
	name = 3
	memo = 4
	amount = 5
}

NR == 1 {
	print "date", "account", "action", "amount", "currency", "ref", "payee"
	next
}

{
        # Not sure what all the fields are for. Some must be for non-USD tx
	if (split($memo, a, "; ") != 6)
		err(sprintf("%s: Expected 6 fields", $memo))
	ref = a[1]
	account = a[4]

	payee = $name
	if ($action == "CREDIT") {
		sub(".*:", "", payee)
		if (ref == "WEB AUTOMTC")
			ref = ""
	}

	if ($action == "DEBIT")
		$amount = -$amount

	print $date, account, $action, $amount, "USD", ref, payee
}
