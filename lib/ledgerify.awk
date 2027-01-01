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

	buy = sell = deposit = debit = 0
	if (istype(f("type"), "buy"))
		buy = 1
	else if (istype(f("type"), "sell"))
		sell = 1
	else if (istype(f("type"), "deposit"))
		deposit = 1
	else if (istype(f("type"), "debit"))
		debit = 1
}

sell || buy {
	if (sell) {
		if (f("action") ~ /^REDEMPTION FROM/)
			desc = "Sweep out of core position"
		else
			desc = "Sell " f("symbol")
	} else {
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

	preamble(f("date"), payee, desc, sell) # Basis?

	if (buy) {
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

deposit && f("action") ~ /^DIVIDEND RECEIVED/ {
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

deposit || debit {
	payee = f("payee")
	desc = ""

	preamble(f("date"), payee, desc, payee == "Caring Transitions Orange Coast") # Tax info?
	if (c["ref_tag"] && f("ref"))
		printf("\t; :%s=%s:\n", c["ref_tag"], f("ref"))

	if (debit) {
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
	printf ";\n; :%s:\n; Type/action not handled: %s (%s)\n;\n", c["incomplete_tag"], f("type"), f("action")
	status = 1
}

END {
	exit status
}
