# Open Source Policy

License: MIT (see LICENSE)

## Contribution Guidelines
- Use conventional commits (feat, fix, docs, chore, refactor, test)
- Open an issue before large changes
- Add basic tests for user-facing logic
- Keep code and comments in English (docs may be FR/EN)
- No secrets or proprietary assets in PRs

## Security
- Report vulnerabilities privately (SECURITY.md)
- Avoid disabling RLS policies in production
- Use minimal scopes for tokens/keys in CI

## Code Style
- Dart: flutter_lints
- SQL: readable CTEs, RLS policies documented in migrations
- Deno: deno fmt + deno lint

## Review Process
- 1 reviewer minimum for non-trivial changes
- CI must pass (lint, build, tests)
- Squash merge recommended for feature branches
