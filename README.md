# Dawat Billbook

A simple payables billbook for Dawat Restaurant: record supplier bills that are due and the payments made against them.

**Open the app:** https://nikshayverma.github.io/dawat-billbook/

## What it does

- **Due bills** — every unpaid bill, sorted by due date, marked overdue / due today / due in N days
- **Payments made** — applied to each supplier's oldest bills first
- **Supplier ledgers** — running balance to pay, opening balance, date filter, copyable statement
- **All entries** — filter by date, bills, unpaid bills or payments; download as CSV
- **Print / PDF** — one PDF with a supplier summary, due bills, every supplier's full ledger and payments made

## Where data is saved

- On this GitHub Pages site, entries are saved **in the browser on that device only**. Use the same phone or computer each time, and don't clear the browser data.
- The claude.ai version of the app saves to a shared online book, so the owner and manager see the same entries.

The whole app is one file, `index.html`, with no server and no build step.
