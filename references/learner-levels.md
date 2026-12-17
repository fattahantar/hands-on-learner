# Learner Levels

The level decides what you build, so settle it before outlining labs. Three levels: **Beginner**, **Intermediate**, **Expert**.

## Asking

Ask the level as its own question, before the lab outline. Use your agent's question tool (or plain chat) with the three levels as options. Give each a one-line description from the table below, so the learner can pick without guessing. Do not infer the level from how the request is worded.

Then ask one short follow-up about prior knowledge, tailored to the topic. Name the two or three prerequisite skills this technology builds on. Examples: "Have you used Kubernetes before?", "Do you know what DNS records are?" A learner who calls themselves Intermediate but lacks a key prerequisite should get a short "Lab 00: prerequisites" lab, not a different level.

If the learner is unsure or does not answer, default to Beginner. Say so in the plan, and tell them that Lab 01 is quick to skip.

If the learner says "expert" or "advanced", treat it as Expert.

Record the level in the learning repo `README.md` (the `LEVEL` token) and in the plan.

## What each level means

| | Beginner | Intermediate | Expert |
|---|---|---|---|
| Who | New to the technology and maybe its prerequisites | Knows the basics, wants real-world workflows | Uses it already, wants internals, scale, failure modes |
| Labs | 5 to 6, small steps | 4 to 5 | 3 to 4, deeper |
| Start at | `01` hello-world with every step explained | Skip hello-world. Start with a realistic setup in a single lab | Start from a working baseline you provide, then change it |
| Explanations | Define each term on first use. Explain why for every command | Explain why only for non-obvious choices. Link to docs for basics | Assume the basics. Explain trade-offs and internals |
| Commands | Full commands, one at a time, with expected output | Grouped commands, expected output for key steps | Minimal commands. The learner works out the details |
| Challenges | Small and guided. Each has a **Hint** section | Open-ended. Hints on request in the README | Open problems, such as break it, tune it, or extend it. No hints, but a way to check the result |
| Failure labs | One simple "break and fix" lab | Two or three common failures | Realistic failures: partial outages, bad config, scale or timing issues |
| Docs | `00_architecture.md` is a gentle overview with a glossary | Architecture plus design decisions | Architecture, internals, source-code pointers, alternatives |
| Lab time | 10 to 20 minutes | 20 to 40 minutes | 30 to 60 minutes |
| Runtime | Lightest option that works. Single cluster or container | Realistic option where it matters | Full topology, for example multiple clusters, when the topic needs it |

## Applying it

- **Same skeleton, different depth.** Keep the lab structure from `example-design.md` at every level. What changes is how much you explain, how much you scaffold, and how hard the challenges are.
- **Beginner labs** include a `## Hints` section after "Try this", and a "Stuck?" line listing the most likely mistake.
- **Expert labs** replace step-by-step instructions with a goal, constraints and a `verify.sh` that proves the result. Provide a reference solution in a separate file, such as `solution.md`, that the learner opens only when stuck.
- **Do not pad.** A short Expert curriculum is correct. Do not add labs to reach a count.
- **Keep the dashboard in sync.** Lab order, titles and the README curriculum table must match the chosen level.
- **Offer a way up.** In the final report, tell the learner they can ask for the next level, and what that would add. This regenerates labs only, not the infrastructure.
