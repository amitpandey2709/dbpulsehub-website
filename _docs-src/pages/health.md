title: Health scores and recommendations
desc: How DB Pulse Hub calculates health scores and grades, and how to work through recommendations.

Each assessment runs every health check that applies to the instance and turns the results into a score from 0 to 100.

![Health of one instance](img/server-health.webp)

## How the score works

| Category | Weight |
|---|---|
| CPU, memory, disk and I/O | 25% |
| Production best practices | 25% |
| Configuration | 20% |
| Availability and connectivity | 15% |
| Version and compatibility | 15% |

A pass earns full credit, a warning half, and a failure none. More severe checks count for more. **If any critical check fails, the score cannot be higher than 59.**

| Grade | Score |
|---|---|
| A | 90 or more |
| B | 75 to 89 |
| C | 60 to 74 |
| D | 40 to 59 |
| F | Below 40 |

Some checks are stricter for instances marked **production**, so set the environment correctly.

## Assessments

Choose 15 minutes, hourly or manual for each instance. **Re-assess** runs one now. Findings show the current value, the expected value and what to do, and can be exported as CSV.

## Recommendations

**Recommendations** gathers failed health and security checks, index advice, backup gaps and collection problems from every instance.

![The recommendations inbox](img/recommendations.webp)

Mark an item **Resolved** when you have dealt with it, or **Hide** it if you have decided not to.
