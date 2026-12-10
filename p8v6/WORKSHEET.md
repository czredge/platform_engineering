# Worksheet: GPU scheduling concepts

**Task:** schedule GPU work so it lands only where GPUs are, never overbooks them, and stays within a team's budget.

1. Advertise two stand-in GPUs and label the node. What changed in the node's capacity?
2. Start three one-GPU pods. What happens to the third, and what does the event say?
3. Ask for half a GPU. What does the API say, and what are the real ways to share a GPU?
4. Taint the node. Which pods can still land there, and why would you do this on a real GPU node?
5. Give the team a quota of one GPU. Show the second pod refused.
6. Remove the stand-in. Then write down what you'd measure to know whether your GPUs are actually busy.
