| time (UTC) | who | what |
|---|---|---|
| 21:52:33 | IC | Paged: CheckoutErrorBudgetFastBurn (checkout burning its budget 14x+). Acknowledged. |
| 21:52:33 | IC | Declared SEV2: customers can browse, many checkouts fail. IC: me. Ops: me. Comms: Sam (support). |
| 21:52:46 | ops | Checkout 5xx about 1 in 4 since ~21:50; shop logs: payment failed, payments returns 500. Looking at payments. |
| 21:52:52 | ops | payments changed at 21:49 ("new retry settings"), a minute before errors started. Rolling it back now. |
| 21:53:15 | ops | Rolled back payments to the previous revision. |
| 21:53:24 | comms | Status update 1 sent to #shop and support (update-1.md). |
| 21:57:34 | ops | Checkout errors back to 0% since 21:54. Page resolved 21:57. Watching 15 minutes before closing. |
| 22:12:20 | IC | No checkout errors for 15 minutes (21:54 to 22:12). Resolved. Postmortem owner: me, due in 5 working days. |
