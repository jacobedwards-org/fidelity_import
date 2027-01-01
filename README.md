# Fidelity CSV importer for h?ledger

Import Fidelity data into ledger/hledger.

## Installation & Dependencies

Other than sh, awk, and standard UNIX tools *fidelity_import* only
needs Miller (`mlr`) for csv to tsv conversion.  To install, use
make (as root if necessary):

	$ make install

## Limitations

Fidelity doesn't have very great exports. One of the main issues
is to do with missing tax lots/basis information:

- No basis/capital gains information on sell orders (and especially
  no lot information). This makes it impossible to determine capital
  gains, let alone long-term vs. short.

- No distinction between qualified and unqualified dividends.

Transactions that are likely to need more information are marked
with the incomplete tag defined in the config (default "INCOMPLETE").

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
