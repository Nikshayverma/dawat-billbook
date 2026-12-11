# Dawat Billbook

A simple payables billbook for Dawat Restaurant: record supplier bills that are due and the payments made against them.

**Open the app:** https://dawat-billbook.web.app (Firebase, shared data, PIN lock)

## What it does

- **Due bills** — every unpaid bill, sorted by due date, marked overdue / due today / due in N days
- **Payments made** — applied to each supplier's oldest bills first
- **Supplier ledgers** — running balance to pay, opening balance, date filter, copyable statement
- **All entries** — filter by date, bills, unpaid bills or payments; download as CSV
- **Print / PDF** — one PDF with a supplier summary, due bills, every supplier's full ledger and payments made

## Where data is saved

- **https://dawat-billbook.web.app** (Firebase): entries are saved online in Firestore and shared by everyone who knows the PIN. The app asks for the 6-digit PIN each time it is opened. Only the PIN account can read or change data (see `firestore.rules`).
- The GitHub Pages copy keeps entries on each device only.

## Updating the Firebase site

In Google Cloud Shell (project `dawat-billbook`):

```
cd ~/dawat-billbook && git pull && bash deploy.sh
```

`setup.sh` is the one-time setup (web app config, Firestore in Mumbai, security rules).
