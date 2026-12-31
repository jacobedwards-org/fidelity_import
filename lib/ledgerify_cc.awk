#include util.awk
#include preamble.awk

BEGIN {
	FS = "	"

	f["date"] = 1
	f["account"] = 2
	f["action"] = 3
	f["amount"] = 4
	f["currency"] = 5
	f["ref"] = 6
	f["payee"] = 7

	loadmapping(config("settings"), rc)
	# override defaults
	loadmapping(config("cc/settings"), rc)

	# "I did in in normalize before!" I know
	loadmapping(config("cc/maps/accounts"), accounts)

	loadmapping(config("cc/maps/payees/desc"), payees)
	loadmapping(config("cc/maps/payees/debit"), debit_payees)
	loadmapping(config("cc/maps/payees/deposit"), deposit_payees)
}

NR == 1 { next }

function map_payee(payee, maps, _, matched) {
	for (k in maps) {
		if (match(payee, k) == 1 && RLENGTH == length(payee)) {
			if (matched)
				err("%s: %s and %s match payee", payee, k, matched)
			matched = k
		}
	}
	if (!matched)
		return ""
	return maps[matched]
}

{
	payee = map_payee($f["payee"], payees)
	if (!payee)
		err(sprintf("%s: Payee not mapped", $f["payee"]))

	preamble($f["date"], payee)
	if (rc["ref_tag"] && $f["ref"])
		printf("\t; :%s=%s:\n", rc["ref_tag"], $f["ref"])

	card_account = $f["account"]
	if (!(card_account in accounts))
		err(sprintf("%s: Account not mapped", card_account))
	card_account = accounts[card_account]
}

$f["action"] == "DEBIT" {
	if (!(payee in debit_payees))
		err(sprintf("%s: No debit payee account", payee))
	account1 = debit_payees[payee]
	account2 = card_account
}

$f["action"] == "CREDIT" {
	if (!(payee in deposit_payees))
		err(sprintf("%s: No deposit payee account", payee))
	account1 = card_account
	account2 = deposit_payees[payee]
}

{
	printf "\t%s  %s %s\n", account1, $f["amount"], $f["currency"]
	printf "\t%s\n", account2
}
