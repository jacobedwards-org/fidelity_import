#include util.awk
#include preamble.awk

BEGIN {
	FS = "	"

	date = 1
	action = 4
	symbol = 5 
	currency = 10
	price = 11
	quantity = 12
	fees = 15
	amount = 17
	settle_date = 18
	ledger_account = 19
	payee_field = 20
	payee_account_field = 21

	fee_account = "expenses:investing:fees"
	ltcg = "income:inv:capital-gains:long"
	stcg = "income:inv:capital-gains:short"

	interest = "income:inv:interest"
	div = "income:inv:dividends"
	uqdiv = div ":unqualified"
	qdiv = div ":qualified"

	c["incomplete_tag"] = "INCOMPLETE"
	c["money_market_symbol"] = "SPAXX|FDRXX"
	c["stock_exchange"] = "NYSE"
	loadmapping(config("settings"), c)
}

NR == 1 {
	next
}

$action ~ /^(YOU SOLD|YOU BOUGHT|REINVESTMENT|PURCHASE INTO CORE ACCOUNT|REDEMPTION FROM CORE ACCOUNT)/ {
	if ($action ~ /YOU SOLD/) {
		act = "sell"
		if ($action ~ /^REDEMPTION FROM/)
			desc = "Sweep out of core position"
		else
			desc = "Sell " $symbol
	} else {
		act = "buy"
		if ($action ~ /^REINVESTMENT/)
			desc = "Reinvestment"
		else if ($action ~ /^PURCHASE INTO/)
			desc = "Sweep to core position"
		else
			desc = "Buy " $symbol
	}

	if (match($symbol, c["money_market_symbol"]))
		payee = $symbol
	else
		payee = c["stock_exchange"]

	preamble($date, payee, desc, act == "sell") # Basis?

	if (act == "buy") {
		printf "\t%s  %s %s\n", $ledger_account, $quantity, $symbol
		printf "\t%s  %s %s\n", $ledger_account, $amount, $currency
	} else {
		printf "\t%s  %s %s\n", $ledger_account, $amount, $currency
		printf "\t%s  %s %s ;{{? %s}}\n", $ledger_account, $quantity, $symbol, $currency
		if ($fees)
			printf ";\t%s  %s %s\n", fee_account, $fees, $currency
		printf ";\t%s  ?\n", stcg
		printf ";\t%s  ?\n", ltcg
	}
	next
}

$action ~ /^DIVIDEND RECEIVED/ {
	payee = $symbol

	if (match($symbol, c["money_market_symbol"])) {
		desc = "Interest"
		income = interest
	} else {
		desc = "Dividend"
		income = div
	}

	preamble($date, payee, desc, 1) # Qualified?
	printf "\t%s  %s %s\n", $ledger_account, $amount, $currency
	printf "\t%s\n", income

	next
}

$action ~ /^DIRECT (DEBIT|DEPOSIT)/ {
	payee = $payee_field
	desc = ""

	preamble($date, payee, desc, payee == "Caring Transitions Orange Coast") # Tax info?

	if ($action ~ /^DIRECT DEBIT/)
		act = "debit"
	else
		act = "deposit"

	if (act == "debit") {
		printf "\t%s  %s %s\n", $payee_account_field, $amount, $currency
		printf "\t%s\n", $ledger_account
	} else {
		printf "\t%s  %s %s\n", $ledger_account, $amount, $currency
		printf "\t%s\n", $payee_account_field
	}

	next
}

1 {
	printf ";\n; :%s:\n; Action not handled: %s\n;\n", c["incomplete_tag"], $action
	status = 1
}

END {
	exit status
}
