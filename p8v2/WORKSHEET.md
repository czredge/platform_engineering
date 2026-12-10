# Worksheet: self-service templates

**Task:** create a new service from the template, from nothing to a live URL, and time it.

1. Read the template: what does each file replace from the twelve-step list?
2. Run `new-service.sh` with a new name and your team. Note the time.
3. Review the pull request as the platform team would: what would you refuse?
4. Merge it, wait for Argo CD, and open the URL. Note the time again.
5. Which of the six tickets are gone? What would make the wait shorter (hint: Argo CD polls Git)?
6. Change the template. Does the service you just made get the change? What does that mean for keeping templates small?
