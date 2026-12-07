# Weekly sprints (fork)

A group takes part when it owns the labels `Backlog`, `Available`, `Work in progress`,
`Human review` and `Done`.

- One group milestone per ISO week, named `YY.WW`, from Monday to Sunday.
- `/groups/<group>/-/milestones/current` redirects to the milestone of the week.
- An hourly job creates the current and next milestones, and moves the unfinished issues of
  past weeks to the current one. `Done` and `Backlog` issues stay where they are.
- Adding a status label to an issue removes the other status labels.
- Merging a merge request into the default branch sets the issues it closes to `Done`, and
  leaves them open.
