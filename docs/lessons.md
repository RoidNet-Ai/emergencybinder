# What survives this app

He rejected the concept twice: the first build because it did half the job, the
second because the idea and the shape were both wrong. This file is the part worth
keeping, written while the detail is still exact.

## The insight that was probably right, and was not enough

A binder locked inside a phone cannot be opened by the person who needs it. The
useful artifact is a page that leaves the phone: printed, or sent as an image on
WhatsApp. That is why the rebuild put one sheet, five questions, a print-ready PDF
and a shareable image in front of everything else.

It was still rejected. The lesson is narrower than "the idea was wrong": an
artifact that leaves the phone is a good answer to a real problem, and it is not
what he wanted from this app. Do not assume the next order inherits this structure.

## What he said, in order, so it is not re-litigated

- The first build: "the app is bad; the idea overall is bad; in Arabic it is not
  understandable". Restructure, do not polish.
- The second build, after the restructure he had approved: the design is bad, the
  idea is bad, the stages are bad, the way it works is bad, he cannot even judge
  it. That is a rejection of the concept, not of a screen.

## Arabic, measured

The rule he set at 20:10Z - simple, clear, first-read modern standard, short
phrases, no colloquial, no literal translation - was applied to 161 live strings.
Two classes of failure were found and are recorded old-against-new in
`docs/arabic-review.md`: the banned word وثيقة in six keys, and twelve strings that
read as translations rather than as Arabic. That file is the measuring stick for
the next app's Arabic pass.

Also settled for this fleet: Latin digits for every number (phone, date, age), with
Arabic-Indic digits normalised where the value is stored, because a right-to-left
line swaps the groups of a space-separated number and a number someone dials cannot
be ambiguous.

## Competitors, still true

`docs/competitors.md` holds the research with URLs and dates: Paperlock's category
round-up, Parata, Kinline (the closest in shape), Family Ready, InCase, Still Ok,
Life Capsule, Nulia, and the paid document-organiser end of the market at
$1.99-$10 a month. Two things held up across all of them: nobody gives the artifact
away as a print-ready page, and every one of them is a binder of records inside the
phone.

## The delivery lane that works

For any app in this org that needs a build in his hands:

1. `proof_release.yml` in the repo: release mode, arm64 only, obfuscated, test ad
   units, debug signing key. Ads are dark in a release-mode proof build by design.
2. The Telegram step sends the APK as a file and prints the message id. The
   destination comes from the org secret `TELEGRAM_CHAT_ID`; GitHub masks it in the
   log, so the log can never tell you which chat it was.
3. One build in the group at a time: the send step deletes earlier files this
   account sent whose name or caption carries the app's name. Implemented in
   `.github/scripts/send_to_telegram.py` (`TELEGRAM_REPLACE_TAG`).
4. The caption carries the app name, the version from `pubspec.yaml`, and the
   sender's signature with the run id.

## Traps found in this repo's CI, worth not rediscovering

- The shared check workflow runs analyze, tests and Store compliance only on a
  `pull_request` event or a push to the default branch. A `workflow_dispatch` run
  reports success with those jobs skipped, so a green check can mean nothing. Read
  the jobs, not the conclusion.
- Pushing a branch several times in a few minutes made GitHub skip the
  `pull_request` run entirely.
- Capture frames are produced by pumping the app's own widget tree. A second
  `RoidApp` at the same position reuses the screen's State, so a seeded capture
  comes back identical to the previous one; dispose the tree first.
- A step counter of the form `1 / 5` in a right-to-left line is drawn as `5 / 1`.
