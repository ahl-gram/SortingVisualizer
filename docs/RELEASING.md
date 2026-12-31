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
| 9 | Bring `marketing/landing-page/index.html` in step with the version that is now live, and publish it (Landing page, below). | Manual |

`fastlane preflight` runs step 4's checks without building.

## Pre-flight checks
- The git tree must be clean, so the `build-N` tag marks exactly what was built.
- `MARKETING_VERSION` must be greater than the live App Store version. Apple rejects builds for an approved version. The lanes never change the version.
- `fastlane/release_notes.txt` must be non-empty.

If `beta` fails before the upload, just rerun it: the number is recomputed from App Store Connect every time. If it fails after the upload, at the tag, the build is already on TestFlight: tag it by hand with `git tag build-N && git push origin refs/tags/build-N`.

## What `release` changes in App Store Connect
Only en-US **What's New** and the version's **release type** (manual). It also creates or renames the editable version and attaches the build. Name, subtitle, keywords, description, promotional text, screenshots, header and App Review info stay hand-maintained. Deliver's metadata upload is deliberately off, because it also deletes App Review attachments.

## Store page images
Upload these by hand on the version's page before step 6, because `release` submits in the same run. They're landscape and can't have an alpha channel, which simulator screenshots do have.

| Where | Size | Notes |
|---|---|---|
| Screenshots: iPhone with Dynamic Island (**medium** display) | 2622 × 1206 | The one App Store Connect required for 1.3.0. |
| Screenshots: iPhone with Dynamic Island (**large** display) | 2868 × 1320 | Optional. Filled too, so larger iPhones don't get scaled images. |
| Header | 3840 × 1646, PNG | Optional, shown on iOS 27 and later. Keep the key art inside 1646 × 661 at (1097, 493), because the edges can be cropped. |
| Search Results | | Left empty, so the screenshots show there. |

- **"File dimensions are invalid"** means the images are the wrong size for that slot. View All Sizes (Media Manager) names each slot; Apple's screenshot specifications page lists its sizes.
- Old screenshots stay in their slot until they're deleted, so check every slot when replacing a set.
- The header is reviewed as part of the version, so the App Review page still says "1 Item". fastlane can't see the header: check it on the version's page.
- **iPhone Duo** screenshots will be required from April 2027 for apps built with the iOS 27.1 SDK or later.

To take screenshots, stage the app in a scratch copy of the repo with its sound off, never in this one. Run it on the iPhone 17 Pro Max simulator in dark mode and capture with `xcrun simctl io <device> screenshot --mask=ignored`, which gives the large size. Scale that down for the medium slot. In light mode the Dynamic Island shows up in some captures and not others.

## Landing page
`marketing/landing-page/index.html` is the source of <https://route12b.net/apps/sortingvisualizer.html>, the website link on the App Store listing, so that address must not change. Nothing publishes the page by itself, and it describes what is in the store, so update it once the version is live. Take its wording from the App Store description.

- The page is one file with nothing to upload beside it. The app icon is embedded in it: if the icon changes, scale `AppIcon.appiconset/1024.png` to 288 pixels (`sips -Z 288`), encode it (`base64 -i`) and replace the `data:` address in the page.
- The four screenshots are embedded the same way, from the store's large set. Shrink each with `cwebp -q 80 -resize 1200 0 <screenshot>.png -o <name>.webp` first, which brings it down to 12 to 24 KB.
- It is published as the template `static/apps/sortingvisualizer.html` in the Micro.blog theme of route12b.net. Either paste the file over that template in Micro.blog (Posts → Design → Edit Custom Themes) and press Update Template, or send it through Micro.blog's [Themes API](https://help.micro.blog/t/json-api-themes/4517). The owner's Mac has a script for the second way, `~/CodeProjects/Scripts/microblog/push-template.mjs`, with its own README.
- Saving the template only queues the publish. Afterwards fetch the live page and compare it with the file.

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
- **precheck's "missing copyright year"** is a warning and doesn't block the submission (1.3.0). To clear it, put the year in the version's Copyright field.
- `fastlane/README.md` isn't generated (`skip_docs`); this file is the documentation.
