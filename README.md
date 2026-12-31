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

Single account exports only have 13 columns and are not supported
yet. Multi-account exports should have these columns in this order:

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
