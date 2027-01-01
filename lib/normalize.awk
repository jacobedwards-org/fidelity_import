#include util.awk

function fixdate(date, _, a) {
	if (split(date, a, "/") != 3)
		err(sprintf("%s: Invalid date", date))
	return sprintf("%s-%s-%s", a[3], a[1], a[2])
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

function f(field) {
	if (!(field in h))
		err(sprintf("%s: Invalid input column", field))
	if (!(n = h[field]))
		return ""
	return $n
}

function of(field, value) {
	if (!(field in omap))
		err(sprintf("%s: Invalid output column", field))
	return o[field] = value
}

function copy(k) {
	of(k, f(k))
}

function clear() {
	for (k in o)
		delete o[k]
}

function commit() {
	for (i = 1; i <= length(omap_index); ++i) {
		if (i > 1)
			printf "\t"
		printf "%s", o[omap_index[i]]
	}
	printf "\n"
	clear()
}

function type(t) {
	if (!(t in types))
		err(sprintf("%s: Not a valid type", t))
	of("type", t)
}

BEGIN {
	FS = OFS = "	"

	# TODO: Consider adding subtypes (deposit/dividend)
	types["debit"] = 1
	types["deposit"] = 1
	types["buy"] = 1
	types["sell"] = 1

	imap["Run Date"] = "date"
	imap["Account"] = "account"
	imap["Account Number"] = "account_number"
	imap["Action"] = "action"
	imap["Symbol"] = "symbol"
	imap["Description"] = "description"
	# Not sure what it's for anyway
	#imap["Type"] = "type"
	imap["Exchange Quantity"] = "exchange_quantity"
	imap["Exchange Currency"] = "exchange_currency"
	imap["Currency"] = "currency"
	imap["Price"] = "price"
	imap["Quantity"] = "quantity"
	imap["Exchange Rate"] = "exchange_rate"
	imap["Commission"] = "commission"
	imap["Fees"] = "fees"
	imap["Accrued Interest"] = "accrued_interest"
	imap["Amount"] = "amount"
	imap["Settlement Date"] = "settlement_date"
	# cc
	# TODO: same destination should be allowed, overwrites should not
	imap["Date"] = "date"
	imap["Transaction"] = "action"
	imap["Memo"] = "memo"
	imap["Name"] = "payee"

	omap["date"] = ++n
	omap["settlement_date"] = ++n
	omap["account"] = ++n
	omap["account_number"] = ++n
	omap["type"] = ++n
	omap["symbol"] = ++n
	omap["description"] = ++n
	omap["exchange_quantity"] = ++n
	omap["exchange_currency"] = ++n
	omap["currency"] = ++n
	omap["price"] = ++n
	omap["quantity"] = ++n
	omap["exchange_rate"] = ++n
	omap["commission"] = ++n
	omap["fees"] = ++n
	omap["accrued_interest"] = ++n
	omap["amount"] = ++n
	omap["payee"] = ++n
	omap["ref"] = ++n
	omap["action"] = ++n

	dont_copy["payee"] = 1
	dont_copy["description"] = 1
	dont_copy["memo"] = 1

	for (k in omap)
		omap_index[omap[k]] = k

	loadmapping(config("settings"), c)
	loadmapping(config("maps/accounts"), accounts)
	loadmapping(config("maps/payees/desc"), payees)
}

NR == 1 {
	for (k in omap)
		h[k] = 0
	for (i = 1; i <= NF; ++i) {
		if (match($i, " [(][$][)]$")) {
			currency = "USD"
			name = substr($i, 1, RSTART - 1)
		} else
			name = $i
		if ((name in imap))
			name = imap[name]
		h[name] = i
	}

	for (i = 1; i <= length(omap_index); ++i) {
		if (i > 1)
			printf "\t"
		printf "%s", omap_index[i]
	}
	printf "\n"

	if (NF == 5 && f("memo")) {
		cc = 1
	}
	next
}

{
	for (k in h) {
		if (!(k in dont_copy) && k in omap)
			copy(k)
	}

	if (currency && !o["currency"])
		of("currency", currency)

	if (cc) {
		copy("date")

		# Not sure what all the fields are for. Some must be for non-USD tx
		if (split(f("memo"), a, "; ") != 6)
			err(sprintf("%s: Expected 6 fields", f("memo")))
		of("account_number", a[4])

		ref = a[1]
		payee = f("payee")
		if (f("action") == "CREDIT") {
			type("deposit")
			sub(".*:", "", payee)
			if (ref == "WEB AUTOMTC")
				ref = ""
		} else if (f("action") == "DEBIT") {
			type("debit")
			of("amount", -f("amount"))
		} else {
			err(sprintf("%s: Expected CREDIT or DEBIT action", f("action")))
		}

		tmp = resolve_regex_map(payee, payees)
		if (!tmp)
			err(sprintf("%s: Payee not mapped", payee))
		payee = tmp

		of("payee", payee)
		of("ref", ref)
		of("payee", payee)
		of("currency", "USD")
		of("description", f("memo"))
	} else {
		of("date", fixdate(f("date")))
		if (length(f("settlement_date")))
			of("settlement_date", fixdate(f("settlement_date")))

		# Really Fidelity?
		if (f("description") != "No Description")
			copy("description")

		if (!f("account_number")) {
			if (!c["default_account"])
				err("No account field and no default account")
			of("account_number", c["default_account"])
		}
		if (f("action") ~ /^DIRECT (DEPOSIT|DEBIT) /) {
			if (!(payee = parse_payee(f("action"))))
				err(sprintf("%s: Unable to parse payee", f("action")))
			of("payee", resolve_regex_map(payee, payees))
			if (!o["payee"])
				err(sprintf("%s: Payee not mapped", payee))
		}

		if (f("action") ~ /^(YOU SOLD|REDEMPTION FROM CORE ACCOUNT) /)
			type("sell")
		else if (f("action") ~ /^(YOU SOLD|YOU BOUGHT|REINVESTMENT|PURCHASE INTO CORE ACCOUNT)/)
			type("buy")
		else if (f("action") ~  /^DIRECT DEBIT /)
			type("debit")
		else if (f("action") ~ /^(DIRECT DEPOSIT|DIVIDEND RECEIVED) /)
			type("deposit")

	}

	commit()
}
