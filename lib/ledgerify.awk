#include util.awk
#include preamble.awk
#include fieldnames.awk

BEGIN {
	FS = "	"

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
	loadmapping(config("maps/accounts"), accounts)
	loadmapping(config("maps/payees/debit"), payee_debit_accounts)
	loadmapping(config("maps/payees/deposit"), payee_deposit_accounts)
}

NR == 1 {
	loadhdr($0)
	next
}

{
	if (!(ledger_account = resolve_map(f("account_number"), accounts)))
		err(sprintf("%s: Account not mapped", f("account_number")))
}

f("action") ~ /^(YOU SOLD|YOU BOUGHT|REINVESTMENT|PURCHASE INTO CORE ACCOUNT|REDEMPTION FROM CORE ACCOUNT)/ {
	if (f("action") ~ /YOU SOLD/) {
		act = "sell"
		if (f("action") ~ /^REDEMPTION FROM/)
			desc = "Sweep out of core position"
		else
			desc = "Sell " f("symbol")
	} else {
		act = "buy"
		if (f("action") ~ /^REINVESTMENT/)
			desc = "Reinvestment"
		else if (f("action") ~ /^PURCHASE INTO/)
			desc = "Sweep to core position"
		else
			desc = "Buy " f("symbol")
	}

	if (match(f("symbol"), c["money_market_symbol"]))
		payee = f("symbol")
	else
		payee = c["stock_exchange"]

	preamble(f("date"), payee, desc, act == "sell") # Basis?

	if (act == "buy") {
		printf "\t%s  %s %s\n", ledger_account, f("quantity"), f("symbol")
		printf "\t%s  %s %s\n", ledger_account, f("amount"), f("currency")
	} else {
		printf "\t%s  %s %s\n", ledger_account, f("amount"), f("currency")
		printf "\t%s  %s %s ;{{? %s}}\n", ledger_account, f("quantity"), f("symbol"), f("currency")
		if (f("fees"))
			printf ";\t%s  %s %s\n", fee_account, f("fees"), f("currency")
		printf ";\t%s  ?\n", stcg
		printf ";\t%s  ?\n", ltcg
	}
	next
}

f("action") ~ /^DIVIDEND RECEIVED/ {
	payee = f("symbol")

	if (match(f("symbol"), c["money_market_symbol"])) {
		desc = "Interest"
		income = interest
	} else {
		desc = "Dividend"
		income = div
	}

	preamble(f("date"), payee, desc, 1) # Qualified?
	printf "\t%s  %s %s\n", ledger_account, f("amount"), f("currency")
	printf "\t%s\n", income

	next
}

f("action") ~ /^DIRECT (DEBIT|DEPOSIT)/ {
	payee = f("payee")
	desc = ""

	preamble(f("date"), payee, desc, payee == "Caring Transitions Orange Coast") # Tax info?

	if (f("action") ~ /^DIRECT DEBIT/)
		act = "debit"
	else
		act = "deposit"

	if (act == "debit") {
		account2 = resolve_map(f("payee"), payee_debit_accounts)
		if (!account2)
			err(sprintf("%s: Payee debit account not mapped", f("payee")))
		
		printf "\t%s  %s %s\n", account2, f("amount"), f("currency")
		printf "\t%s\n", ledger_account
	} else {
		account2 = resolve_map(f("payee"), payee_deposit_accounts)
		if (!account2)
			err(sprintf("%s: Payee deposit account not mapped", f("payee")))
		printf "\t%s  %s %s\n", ledger_account, f("amount"), f("currency")
		printf "\t%s\n", account2
	}

	next
}

1 {
	printf ";\n; :%s:\n; Action not handled: %s\n;\n", c["incomplete_tag"], f("action")
	status = 1
}

END {
	exit status
}
