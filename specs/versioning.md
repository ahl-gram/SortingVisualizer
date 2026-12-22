# Versioning

**How the app's version and build numbers go up, and what the tags and milestones mean.** The
steps and the fastlane lanes that carry these rules out are in `docs/RELEASING.md`.

## The version

**Ruled (2026-12-21).** The version (`MARKETING_VERSION`, what users see) goes up by these rules:

- **Patch** (1.1.**1**): fixes only, with nothing new for users to notice.
- **Minor** (1.**2**.0): a feature users can see, such as Step, counters or new algorithms.
- **Major** (**2**.0): a relaunch, saved for a change big enough to promote.

**Ruled (2026-12-21):** 1.3.0 is a sound release (#16, #17, #21), and it also brings the store listing
credit (#35).

**Ruled (2026-12-22):** 1.4.0 adds six of the original's algorithms (#19), listed in `specs/features.md`.

**Ruled (2026-12-22):** 2.0 is the relaunch. It brings the themes and their sounds (#20), a bigger finish
(#30), more room for the bars (#31) and remembered settings (#94), so the release notes and any promotion have
one big change to point at.

## Milestones

**Ruled (2026-12-21): each version has a GitHub milestone** named for it (for example `1.2.0`),
holding the issues it ships. Putting an issue that `needs ruling` into a milestone rules it: record
the ruling on the issue and in its spec. What's New is written from the milestone's closed issues,
by hand. The milestone closes when the version is released.

## The build number

**Ruled (2026-12-21): the build number (`CURRENT_PROJECT_VERSION`) is never committed.** Each
upload to TestFlight takes the next number after the highest that App Store Connect has seen. A
build run from Xcode shows an old build number in About, and that's expected.

## Tags

**Ruled (2026-12-21).** Both kinds of tag are pushed to GitHub.

- **`build-N`** marks the commit every TestFlight build was made from, from build 13 on, and build 11
  (1.1.0). Build 12 and builds before 11 have no tag.
- **`vX.Y.Z`** marks the build that was released for that version, once it is live.
