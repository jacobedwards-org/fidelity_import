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
being exported, so if you're only exporting a single account you
need to set the `default_account` setting (more on this later).
Other than that handling of missing/extra fields should work cleanly.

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
