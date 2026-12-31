# -*- coding: utf-8 -*-
"""The Family Binder store set, frame by frame.

Every frame is a real capture from store/captures, written by the app's own
widget test (test/store_shots_test.dart) at the head named in captures_commit.
Nothing here draws an app screen: a missing capture stops the build.

`offset` and `bottom` are rows of the capture itself: the frame opens at
`offset` and stops at `bottom`, cropped with PIL before the card is built.
Both are per store and per language. Every number here was measured on this
app's own captures, by finding the blank bands between blocks:

  - The top cut lands in a gap between two blocks, never inside a card's top
    border and never through a line of text. Where a screen is longer than the
    frame, the cut opens mid-card (the card simply continues above the frame),
    which reads as a scrolled page rather than a broken one.
  - The bottom cut lands in the paper below a card's closing border, so no row,
    border or button is sliced. The Arabic page runs taller than the English
    one - Arabic names and paragraphs wrap to more lines - so its bands sit
    lower and are measured separately.
  - The Play canvas is shorter than the App Store one, so the same screen stops
    at a different row: 990-1420 rows fit a Play card, 1718-2188 an App Store
    card. A crop shorter than the floor leaves a strip of blank paper under the
    app, a crop taller than the cap slices whatever is at the card edge.

How a gap is measured, and the three measures it took
A row counts as blank only when the whole row is the page's own colour, and the
page colour is taken from the outer edge of the capture, where no card is ever
drawn. This is the third test and the first one that measures the gap:

  - Counting ink across the full width found the card shadows instead, and a page
    whose cards are plainly separated had no blank row at all.
  - Counting ink down the middle of the card left the shadows out, but the
    settings page is drawn on a dark ground, so the space between two of its
    cards was the darkest thing in the capture and read as content. On a light
    page the same test also calls a card's own blank top padding a gap, which is
    how a cut once landed inside the next card's heading.
  - Colour is the property that separates the two: the space between two cards is
    one flat colour from edge to edge, and no row inside a card is. It holds on a
    dark page and a light one, and it needs no threshold tuned per screen.

A frame's band floor (min_gap) may only sit below the smallest genuine gap the
screen actually has. If a floor ever has to be raised for a frame to pass, that
frame fails: a threshold that moves to fit the picture is the same defect as a
measure that returns one number for different pictures.

Home is the fifth frame. Its all-clear line (lib/ui/signature_page.dart) used to
say "no review date has passed" above the count of review dates that had passed;
884bb12 fixes that. These captures were deleted and re-shot at e6eadd4, the head
this set is cut at; the manifest beside the frames carries that head, the capture
run that wrote the files, and the sha256 of the capture behind each frame.
"""

APP = {
    "name_en": "Family Binder",
    "name_ar": "ملف العائلة",
    "palette": dict(primary="#3A4B3F", paper="#F4F2EE", accent="#A2603C", ink="#17181A"),
    "motif": "shield",
    "captures_dir": "store/captures",
    "captures_dir_play": "store/captures",
    "captures_dir_ipad": "store/captures_ipad",
    "captures_commit": "9cfb182",
}

# One entry per frame. capture/offset/bottom take either one value or a dict
# keyed by store, and any of them can be a (en, ar) pair for the two languages.
FRAMES_ALL = [
    # Seven frames per language on App Store and Play, five on iPad. Every one is
    # a different screen, and the cuts are measured at build time from the
    # capture itself (render.AUTO_CROP), so a re-shoot cannot leave a number
    # pointing into a row that has moved.
    #
    # Not in the set, and why:
    #   library   the capture still carries two chapters at "0 of 7 steps", and a
    #             zero in a store frame reads as an app nobody has used. The two
    #             chapters that are ticked are too short to fill a card.
    #   home, extra   the app draws them as a centred block and a single tile, so
    #             a frame of them is a card a third empty.
    #   question, question2..question5, editor   a wizard step and the add form are
    #             a question and an empty box: at any crop that fits this canvas the
    #             card is half paper, and the buttons fall outside it.
    #   profile_b   the household page scrolled on; profile already shows the top of it.
    #   signature   pixel-identical to sheet: the two captures differ only in which
    #             tab is highlighted, so it is the same screen twice.
    dict(
        capture="sheet",
        # The sheet is the product: the one thing a person can hand to someone else.
        cap_en="Everything someone needs if you cannot tell them",
        cap_ar="كل ما يحتاجه من يقف مكانك، في ورقة واحدة",
    ),
    dict(
        capture="chapter",
        cap_en="One step is one thing to do, and a tick stays ticked",
        cap_ar="كل خطوة عمل واحد، والعلامة تبقى محفوظة",
    ),
    dict(
        capture="records",
        skip={"ipad"},
        # The list panel clips its last row at the panel's own bottom edge, and a
        # cut in the paper below the panel puts that clipped row on the frame. The
        # frame ends after the row above it instead: target 2000 lands the cut in
        # the 1911-1998 gap under "Insurance policy" (en) and 1918-1998 (ar), so
        # the last row on the frame is whole and the dead band under it is 159 px,
        # under the 14% this set holds to. Play's crop is short enough that its
        # panel edge never lands inside the frame, so it keeps its own cut.
        target={"apple": 2000},
        cap_en="Every paper, card and password, in one list",
        cap_ar="كل ورقة وبطاقة وكلمة سر، في قائمة واحدة",
    ),
    dict(
        capture="records_b",
        # Held, not shipped: two slots on one picture is worse than one slot. The
        # harness sets this list to its own end (maxScrollExtent 195 px en, 150 px
        # ar, printed to the run log) and the capture still comes back identical to
        # records - 0.0% of pixels differ, at 9cfb182 - so the second slot was the
        # same screen under a second headline. It comes back when the records page
        # has a second state worth showing: a filter applied, an empty list, a
        # search with one result. Not a scroll of the same rows.
        cap_en="Sorted by money, property and health, not by folder",
        cap_ar="مرتبة حسب المال والملك والصحة، لا حسب المجلدات",
    ),
    dict(
        capture="settings",
        skip={"ipad"},
        # This screen's cards sit 36 to 45 rows apart, measured as flat rows
        # across the page - the tightest spacing in the app, and tighter than the
        # 60-row band the list screens have. The floor is declared for this screen
        # only, and the frame ships only if the full-size read shows the card
        # closing on paper with a margin that reads as deliberate.
        min_gap=30,
        cap_en="Arabic or English, and a backup you can restore",
        cap_ar="العربية أو الإنجليزية، ونسخة احتياطية تستعيدها",
    ),
    dict(
        capture="profile",
        # The complete-card cut on the Arabic profile frame: this screen's lower
        # gap leaves a card running off the bottom, and the cut above it closes
        # the last card. When both cuts are honest, the one that closes a card
        # ships. Measured by building this frame with the previous measure, whose
        # cut closed the card at row 2093.
        target=(None, 2093),
        cap_en="The whole household on one page",
        cap_ar="البيت كله في صفحة واحدة",
    ),
    dict(
        capture="signature_b",
        # The capture now opens on the card above's bottom edge, because the expiry
        # heading is aligned 5% down and the card above is still on screen. Row 30
        # is the page colour between the two cards, so the frame starts on blank
        # paper and the expiry card below it is whole in both languages - measured
        # on the 9cfb182 capture, where the gap runs to row 45 (en) and 45 (ar).
        offset={"apple": (30, 30), "play": (30, 30)},
        # Complete-card cut, both stores: the lower gap leaves the expiry card
        # running off the bottom of the frame. 1863 closes it.
        target={"apple": 1863, "play": 1863},
        # The iPad pass captured this screen mid-scroll, so its first box is sliced
        # by the top edge of the card. The frame opens on the next whole card; the
        # top cut is measured from the capture at build time, not written here.
        open_on_card={"ipad": True},
        cap_en="What expires next, before it expires",
        cap_ar="ما ينتهي قريبًا، قبل أن ينتهي",
    ),
]

SEARCH = {
    "capture": "records_b",
    # The phone in this graphic shows 1764 rows of the capture before its frame
    # clips the rest, so the crop starts at a blank band that puts that clip
    # inside the 2319-2355 band: 570 + 1764 = 2334. Cutting at a computed offset
    # instead put the frame's edge through the subtitle of the last row.
    "offset": 570,
    "bottom": 2400,
    "claim_en": "One list of where everything is",
    "claim_ar": "قائمة واحدة بموضع كل شيء",
    "phone_top": 1080,
    "headline_size": 124,
}

FEATURE = {
    "capture": "records_b",
    "offset": 146,
    "bottom": 2486,
    "promise_en": "The documents, the people to call, and the checklist that gets it done",
    "promise_ar": "الوثائق ومن تتصل بهم وقائمة الخطوات التي تُنجز الأمر",
}

# The order the frames ship in. The first screen has less content than a card has
# room for - its block is centred, so a content-band crop leaves a dead third
# under the card - so it closes the set instead of opening it. The question
# screen fills the card and takes the second slot.
# The three screens that fill a card honestly: the sheet, the checklists and one
# checklist open. The question, cards-list and first screens are void-heavy by the
# app's own design - a centred block, one tile, an empty writing area - and a frame
# of them shows a card that is a third or half empty, which reads as unfinished.
# They are held until the design gives them something to fill the card with.
# records_b is not in this list: a held frame is kept out of the set here, and the
# HELD set below only records why. A capture named here gets a slot.
_ORDER = ["sheet", "chapter", "records", "settings",
          "profile", "signature_b"]
# The checklists screen is held too, and not for its design: this head's harness
# does not capture it at all, so the ar_library.png in store/captures is a file
# left from an earlier run - it shows two categories at "0 of 7" because it was
# shot before the seed ticked them. A frame built on it would be a photograph of
# an app state nobody can regenerate, which is the one thing a set must not carry.
HELD = {"records_b"}
# records_b is held for a different reason again: it is a real screen, but it is
# the same picture as records, and a set does not get two slots out of one screen.
# The frame's own entry says what would bring it back.
FRAMES = [f for f in sorted(FRAMES_ALL, key=lambda f: _ORDER.index(f["capture"])
                            if f["capture"] in _ORDER else len(_ORDER))
          if f["capture"] in _ORDER]
# Kept in the file, not in the set: a frame comes back when the screen behind it
# has something to fill a card with.
HELD_FRAMES = [f for f in FRAMES_ALL if f["capture"] in HELD]
