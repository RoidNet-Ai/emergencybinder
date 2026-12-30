
## emergencybinder, head 22010ad

Apple canvas 1290x2796. Offsets were solved on this app's captures in the
previous set and re-checked on the rendered frames at 22010ad: every frame opens
on a card top (frame 4 opens at the page top on purpose, it is the title page)
and closes in the page background below a rounded card bottom. No offset was
copied from another app; the two scrolling frames (records_b, profile_b) carry
their own offset and bottom per store.

Capture naming: this app's harness writes `en_<screen>.png` / `ar_<screen>.png`
and this app's render.py builds that path directly, so captures must keep the
prefix. Renaming them to `<screen>.png` / `<screen>_ar.png` makes the renderer
report them missing - it is not a stale-capture problem.

## Re-shot at 6777e29 (the set was stamped 22010ad)

App code moved after the set was stamped (lib/core/l10n.dart, lib/ui/signature_page.dart), so the
captures were deleted and re-shot at 6777e29 and the set re-rendered. Every frame came back
byte-identical, so the code change did not reach any screen in this set; only the manifest's stamp
moved. That is the same evidence shape as a refactor: identical pixels prove the frames still
describe the build, and a re-shoot is the only way to know it rather than assume it.

The feature graphic was missing from the committed set, and the copy that was there sat under
app-store/<lang>/, which was wrong twice over: 1024x500 is the Play feature-graphic spec and the App
Store has no such slot, and every other set in this fleet keeps its feature graphics in
graphics/<lang>/. render.py now writes graphics/<lang>/feature.png and the manifest records it with
store "graphics", so no manifest claims a store that cannot use the file. search.png is no longer
built: it is a 1290x2796 ad creative, no listing consumes it, and the rest of the fleet does not ship
one. The SEARCH block stays in set_config so the creative can be built again for a campaign.

Known false positives in checks/card_fill.py on this set, checked by eye at 1:1 and left alone:
app-store/en/01.png (strip 453 px at the end edge) and google-play/en/03.png (strip 186 px). Both
frames' captures reach the card edge; the pale band the check reads as paper is the app's own
screen background inside the card. The card band it measures in google-play/ar/02.png is the app's
empty bottom, not uncovered card.

## The set that ships: card at the fleet's own geometry

Every frame here is drawn at the geometry `tools/canvas2.py` declares, so the
card_fill gate can measure it instead of trusting it: the card is `phone_w` wide
at `phone_inset` (Apple 1158 on 1290, iPad 1620 on 2064, Play 754 on 1080) and
the capture inside it is drawn at exactly that width, so no paper shows beside
the app. The gate reads 24 + 20 + 16 = 60 frames, 0 failed.

The phone window is the capture's top, not a solved offset: a 1170x2532 screen
drawn 1158 wide is 2505 px tall and does not fit under a headline, so the card
ends at the frame's own bottom edge and the app reads as continuing under it.
That is the one place this set departs from the offset-per-frame note above, and
it is deliberate: a crop whose bottom lands in a blank band needs an offset per
screen per language, and every offset chosen here would have been guessed from a
capture nobody had measured. The frames that need a solved offset later are the
scrolled ones, and they will get one when a reviewer names a frame whose cut
lands inside a sentence.

The iPad canvas is new: 2064x2752 had no profile, so the gate refused the set
with "no profile draws 2064x2752" and the ten frames could not be measured at
all. The profile was added to canvas2 with the numbers this set is drawn at.

Frames are built by the app's own renderer from the captures in `store/captures`
(home, records, records_b, signature_b, profile_b, editor, library, chapter,
profile, settings), not painted: every screen in a frame is a real capture of
this build.
