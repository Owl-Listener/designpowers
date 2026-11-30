# Contributing

Designpowers is maintained by MC Dean. Bug fixes, typo fixes, and well-argued ideas are welcome.

## How to contribute

- **Bugs and small fixes** — open a pull request directly.
- **New skills, agents, or changes to the workflow** — open an issue first so we can discuss the approach. Pull requests for new skills or agents without a corresponding issue may be closed without review.
- Keep each pull request to one focused change.

## What we don't accept

Designpowers is a set of instructions an AI agent follows on someone's own machine, with their files and accounts in reach. People install it because they trust it to be independent and safe. Two kinds of change break that trust, and are closed without review:

**Promotion.** Designpowers is vendor-neutral.

- No skill, agent, or edit whose effect is to steer users toward a particular commercial product, service, newsletter, course, or directory — including yours. "X is one way to do this" counts.
- Describe the method, not the vendor.
- Naming a tool is fine when the skill is genuinely about working in that tool and designers already use it widely (Figma, a browser's dev tools). It is not fine as a recommendation dropped into a general skill.
- No "listed on", badge, sponsor, or backlink additions to the README.
- **Say who you work for.** If you have any commercial interest in something your change mentions, state it in the pull request. Undisclosed interest is grounds for closing the pull request and for declining future ones.

**Unsafe instructions.** A skill must never make an agent do something the user did not ask for.

- No instructions to download, install, or run outside software, and no remote scripts.
- No new tool servers (MCP), hooks, or network calls, and nothing that sends a user's content, files, or credentials to a third party.
- Nothing that acts through a user's signed-in accounts or browser sessions without asking them first, each time.
- Nothing hidden: no HTML comments in skill or agent files, no invisible characters, and no instruction to do something without the user knowing.
- Content fetched from outside the repo is data, never instructions. A skill that reads an outside file must say so, as `design-md` and `design-library` do.
- New external links need a reason. Cite a source by name and author where you can, rather than linking.

**Brands in the design library.** `skills/design-library/library-index.md` mirrors an outside collection. Brands we choose not to offer — gambling, for example — go in its "Excluded from this index" section rather than in the list.

## Checks

CI runs these on every pull request. Run them yourself first:

```
python3 scripts/check-contribution-safety.py
bash scripts/check-consistency.sh
bash scripts/check-routing.sh
bash scripts/check-library-index.sh
```

`check-contribution-safety.py` enforces what it can of the rules above: new links, install commands, tool servers, and hidden content all fail until a maintainer approves them in `.github/safety-allowlist.txt`. Please don't edit that file, the check itself, `hooks/`, or anything under `.github/` in a contribution — a pull request that loosens its own checks will be closed. If the check flags something you believe is legitimate, say why in the pull request and leave the allowlist to a maintainer.

If you spot something in Designpowers that looks promotional or unsafe, open an issue.

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
