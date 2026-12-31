#include util.awk

function fixdate(date, _, a) {
	if (split(date, a, "/") != 3)
		err(sprintf("%s: Invalid date", date))
	return sprintf("%s-%s-%s", a[3], a[1], a[2])
}

BEGIN {
	FS = OFS = "	"
	date = 1
	account_num = 3
	action = 4
	description = 6
	settle_date = 18

	loadmapping(config("maps/accounts"), accounts)
	loadmapping(config("maps/payees/desc"), payees)
	loadmapping(config("maps/payees/debit"), payee_debit_accounts)
	loadmapping(config("maps/payees/deposit"), payee_deposit_accounts)
}

NR == 1 {
	print $0, "Ledger Account", "Payee", "Payee Account"
}


function parse_payee(s) {
	if (s == "")
		return ""

	if (sub("^DIRECT (DEPOSIT|DEBIT) ", "", s) == 0)
		return "" # May want payee for other tx?
	if (s !~ /\(Cash\)$/)
		err(sprintf("%s: Is this important? Not Cash", s))
	if (sub(" [(][^)]+[)]$", "", s) != 1)
		err("internal regex")
	return s
}

NR > 1 {
	$date = fixdate($date)
	if (length($settle_date))
		$settle_date = fixdate($settle_date)
	if (!($account_num in accounts))
		err(sprintf("%s: Account not mapped", $account_num))

	# Really Fidelity?
	if ($description == "No Description")
		$description = ""

	if ($action ~ /^DIRECT DEPOSIT/)
		act = "deposit"
	else if ($action ~ /^DIRECT DEBIT/)
		act = "debit"

	if (act ~ /deposit|debit/ && (payee = parse_payee($action))) {
		if (!(payee in payees))
			err(sprintf("%s: Payee not mapped", payee))
		payee = payees[payee]
		payee_account = ""
		if (act == "debit") {
			if ((payee in payee_debit_accounts))
				payee_account = payee_debit_accounts[payee]
		} else {
			if ((payee in payee_deposit_accounts))
				payee_account = payee_deposit_accounts[payee]
		}
		if (payee_account == "")
			err(sprintf("%s: Payee not mapped to a %s account", payee, act))
	}
	print $0, accounts[$account_num], payee, payee_account
}
