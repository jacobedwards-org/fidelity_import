# Fidelity CSV importer for h?ledger

Import Fidelity data into ledger/hledger.

## Data

### Activity and Orders CSV export

This data is downloaded from Fidelity's [Activity and
Orders](https://digital.fidelity.com/ftgw/digital/portfolio/activity)
page. To export all data from all accounts, select "All accounts"
in the Accounts tab, disable all filters, and optionally enable
"View settlements in money market funds" if you want to track your
core position. Then select the date range and click the download
button in the top right corner.

Fidelity unfortunately changes the export format based on the data
to be exported. (For example if exporting only one account, the
account column is omitted, and for some reason a running Cash Balance
is added to reports of single accounts that buy and sell stocks,
but not multiple.) It (hopefully) won't be too hard to handle this
when normalizing, but right now, only exports with these columns
in this order are parsed correctly:

1. Run Date
2. Account
3. Account Number
4. Action
5. Symbol
6. Description
7. Type
8. Exchange Quantity
9. Exchange Currency
10. Currency
11. Price
12. Quantity
13. Exchange Rate
14. Commission
15. Fees
16. Accrued Interest
17. Amount
18. Settlement Date

### Credit Card

This data is downloaded from Fidelity's
[Summary](https://digital.fidelity.com/ftgw/digital/portfolio/summary)
page with the credit card account selected. In the "Activity" card
by the transaction search input, there's a link to download
transactions that will take you to the partner bank providing the
card (US Bank I believe) which will prompt you to export the data.
Select a date range and export as CSV (the other formats don't
provide much improvement over CSV in this case, and are more complex).
The CSV should have these columns in this order:

1. Date
2. Transaction
3. Name
4. Memo
5. Amount
