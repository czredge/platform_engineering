# Capstone brief: build and run a production service on the platform

**Scenario (fictional):** the shop team needs product reviews live before the holiday sale. Leadership asks one question:
"Can our platform take a new production service from nothing to running, observed, recoverable and paid for, without heroics?"

## What "in production" means here
1. **Shipped the platform way:** created from the golden path; code tested, built once, signed, and deployed from Git.
2. **Safe to share:** its own namespace, quota and access; only the network paths it needs; secrets never in Git.
3. **Observed:** metrics scraped, an SLO with a burn-rate alert, a runbook that opens.
4. **Recoverable:** its data in the hourly backup, and a timed restore drill that proves it.
5. **Tested:** load and a game day before launch; findings fixed.
6. **Paid for:** on the shop team's line in the cost view.
7. **Handed over:** the catalog, the runbook and a handover note a teammate can follow.

`check_capstone.sh` checks every one of these against the live system.
