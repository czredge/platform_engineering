# Worksheet: multi-tenancy

**Task:** prove the isolation between two teams, and fix one gap you find.

1. List the tenants: team labels, quotas, and which namespaces have none.
2. With `kubectl auth can-i --as`, check five things a team member should and shouldn't be able to do.
3. Run more pods than the quota allows. What happens to the extra ones, and where do you see it?
4. From one tenant, try to reach another team's database. Open or blocked?
5. Before blocking, find who legitimately depends on it. Then add the policy and test both: blocked and still working.
6. Put the fix in the template, so the next tenant starts isolated.
