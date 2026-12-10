# Postmortem: checkout failures (draft)

## Root cause
The engineer deployed new payment retry settings without testing them, which broke payments.

## Actions
- Be more careful when deploying payments.
- Remind the team to test changes.
