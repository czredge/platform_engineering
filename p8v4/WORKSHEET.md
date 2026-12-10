# Worksheet: cost visibility and FinOps basics

**Task:** produce a cost-per-team view and act on one piece of waste.

1. Run `cost.py` with your node's real price. Which team costs most? How much is idle? How much has no owner?
2. Pick the biggest unowned item. Find evidence: labels, age, traffic in the last 24 hours.
3. Act reversibly: scale to zero, with an annotation that says why and when it will be deleted.
4. Give every namespace an owner label, then run `cost.py` again.
5. Explain why the bill didn't change yet, and what would change it.
6. Before cutting a team's requests, look at its peak, not its average.
