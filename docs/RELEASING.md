# Releasing Sorting Visualizer

How the version and build numbers go up, and what the tags and milestones mean, is decided in `specs/versioning.md`. This file is how to carry it out.

## Steps

Run lanes from the repo root in a normal Terminal (`fastlane <lane>`). Claude's shells don't load `~/.zshrc`, so from a Claude session use `zsh -i -c 'fastlane <lane>'`.

| # | Step | Who |
|---|---|---|
| 1 | Bump `MARKETING_VERSION` on the **SortingVisualizerApp target** (Xcode → target → General → Version) by the rules in `specs/versioning.md`, to the version of the milestone. Commit it. | Manual |
| 2 | Write this version's What's New in `fastlane/release_notes.txt` (en-US, plain text, max 4000 bytes), from the milestone's closed issues. Commit it. | Manual |
| 3 | `fastlane verify_auth`: read-only check of the API key. Shows the next build number. | Automated |
| 4 | `fastlane beta`: pre-flight checks, archives with the next build number, checks the archive carries that number, exports, uploads to TestFlight with the release notes as the changelog, then tags the commit `build-N` and pushes the tag. It changes no file and makes no commit. Run it on `main` for a build you might ship. | Automated |
| 5 | When the build finishes processing, install it from TestFlight and test it on your iPhone: Stop mid-sort and mid-sweep, sound on vs off speed, another app's music keeps playing, sound after a call or headphone change. | Manual |
| 6 | Only after you've decided to ship: `fastlane release build:N`, where N is the build you tested. It builds and uploads nothing. It checks that build N is processed and not expired, sets en-US What's New and **manual release**, attaches build N and submits it for review. | Automated |
| 7 | After Apple approves, press **Release** in App Store Connect. | Manual |
| 8 | `fastlane tag_release`: tags the live version's build commit `vX.Y.Z` and pushes the tag. Run it once App Store Connect shows the version as live. Then close the version's milestone. | Automated, then manual |

`fastlane preflight` runs step 4's checks without building.

## Pre-flight checks
- The git tree must be clean, so the `build-N` tag marks exactly what was built.
- `MARKETING_VERSION` must be greater than the live App Store version. Apple rejects builds for an approved version. The lanes never change the version.
- `fastlane/release_notes.txt` must be non-empty.

If `beta` fails before the upload, just rerun it: the number is recomputed from App Store Connect every time. If it fails after the upload, at the tag, the build is already on TestFlight: tag it by hand with `git tag build-N && git push origin refs/tags/build-N`.

## What `release` changes in App Store Connect
Only en-US **What's New** and the version's **release type** (manual). It also creates or renames the editable version and attaches the build. Name, subtitle, keywords, description, screenshots and App Review info stay hand-maintained. Deliver's metadata upload is deliberately off, because it also deletes App Review attachments.

## Credentials
- **App Store Connect:** one **team** API key with the **App Manager** role. Developer can upload but can't submit. The `.p8` lives outside the repo in `~/.appstoreconnect/private_keys/`.
- The lanes read `ASC_KEY_ID`, `ASC_ISSUER_ID` and `ASC_KEY_PATH`. They're exported in `~/.zshrc` only.
- To create or replace a key, follow `BaseConverterApp/fastlane/SETUP.md` in the BaseConverter repo.
- **Signing:** this Mac has no local distribution key. Export uses `-allowProvisioningUpdates` with the Apple ID signed in under Xcode → Settings → Apple Accounts (cloud-managed Apple Distribution certificate). Xcode may refresh the App Store provisioning profile; that's normal. If export fails with "doesn't include signing certificate", check that sign-in first.

## Gotchas
- **"A required agreement is missing or has expired"** isn't a key problem. Accept the pending agreements in App Store Connect → Business (Account Holder only), then wait about 3 minutes. Happened 2026-12-05.
- **"appStoreVersions ... is not in valid state. This resource cannot be reviewed"** at the end of `release` means App Store Connect wants something answered that the API won't name. The lane has already set What's New and attached the build. Open the version in App Store Connect and click **Add for Review** (not Submit) to see what's missing, fix it there, then rerun `release build:N`. The rerun reuses the empty draft submission. On 2026-12-05 the fix was answering the new age-rating questions.
- **`exportArchive No Accounts` / `No signing certificate "iOS Distribution" found`** at the export step of `beta` means Xcode couldn't read this Mac's Apple ID sign-in from the keychain (the log also shows `missing Xcode-Username`). Nothing has been uploaded or tagged, so after fixing it just rerun `beta`. On 2026-12-21 signing in to App Store Connect in a browser was followed by a working rerun; if it isn't, sign in again under Xcode → Settings → Apple Accounts.
- **Replacing a version that's in review with a newer one** works (done 2026-12-21, 1.1.1 → 1.2.0). Remove the version from review in App Store Connect (the banner's "remove this version from review" link, or Cancel Submission on the App Review page) and wait for **Developer Rejected**. Then run `release build:N` with the newer build: it renames the rejected version to the new `MARKETING_VERSION` instead of creating a second one. Review starts over. The pulled version is never released, so it gets no `vX.Y.Z` tag. If users skip it, add its changes to `release_notes.txt`.
- **Build numbers:** next = max(highest uploaded build, live App Store build, local) + 1. TestFlight builds expire after 90 days, but they still count as uploaded. A TestFlight-only lookup would propose a number Apple rejects.
- **Export compliance:** the app target sets `INFOPLIST_KEY_ITSAppUsesNonExemptEncryption = NO` (there's no Info.plist file; Xcode generates it), which matches `USES_NON_EXEMPT_ENCRYPTION` in the Fastfile. Every past build declared false: the app does no networking. If that ever changes, update both together.
- `fastlane/README.md` isn't generated (`skip_docs`); this file is the documentation.
