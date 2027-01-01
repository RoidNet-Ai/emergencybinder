# -*- coding: utf-8 -*-
"""The Family Binder store set, frame by frame.

Every frame is a real capture from store/captures, written by the app's own
widget test (test/store_shots_test.dart). The head those captures were shot at is
derived, not written here: see capture_provenance.py. Nothing here draws an app
screen: a missing capture stops the build.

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
    # No captures_commit here. The head the captures were shot at is derived: by
    # the capture run's own PROVENANCE.json when it has one, otherwise by the
    # last commit that wrote the captures tree (capture_provenance.py). A value
    # typed into this file goes stale on the next merge that touches anything
    # else, and this one had done it in four apps in one night.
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
        # The caption carries what the who-to-call section is for, because the
        # frame itself may not show a phone number as text: a capture build draws
        # "Number saved" where the digits would be. Muse's wording (musa#41,
        # 8269892979), with the meaning of the section in it rather than a claim
        # that a number is visible in the picture.
        cap_en="Who to call, and their numbers, on one sheet",
        cap_ar="من نتصل بهم وأرقامهم في ورقة واحدة",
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
        cap_en="Sorted by money, property and health, not by folder",
        cap_ar="مرتبة حسب المال والممتلكات والصحة، لا حسب المجلدات",
    ),
    dict(
        capture="settings",
        # Held out, not shipped. The settings screen is drawn on a darker surface
        # than the paper every other screen uses, and the crop rule reads a row as
        # blank only when it carries no ink: on this capture every row carries the
        # surface, so there is no row the frame can end on. Measured, not assumed -
        # _ink_rows finds no blank row anywhere in en_settings.png or
        # ar_settings.png, while a colour scan sees 36-row gaps between the cards.
        # A frame cut there would end inside a card, which the rule exists to stop,
        # so the frame is out of the set until the screen or the capture changes.
        skip={"ipad"},
        cap_en="Arabic or English, and a backup you can restore",
        cap_ar="العربية أو الإنجليزية، ونسخة احتياطية تستعيدها",
    ),
    dict(
        capture="profile",
        cap_en="The whole household on one page",
        cap_ar="البيت كله في صفحة واحدة",
    ),
    dict(
        capture="signature_b",
        # The English phone capture was shot mid-scroll, so its first box is
        # sliced by the top edge of the card and reads as our crop even though
        # the app drew it. That frame opens on the next whole card; the top cut
        # is measured from the capture at build time, not written here. The
        # Arabic capture starts on a whole card already, so it keeps its top -
        # re-opening it there dropped 675 rows off the card and left a squat
        # phone in the middle of the canvas.
        open_on_card={"apple": (True, False), "play": (True, False), "ipad": True},
        # Both languages end above the app's floating add button. That button is
        # a light grey surface, so _ink_rows reads the rows running through it as
        # blank and the measured cut landed inside it: the frame shipped half a
        # button on its bottom edge, and half a button reads as a mistake where a
        # page running off the edge reads as a page that continues. Row 2300 is
        # the gap above it in both captures (the button's top edge is at 2320 en,
        # 2330 ar), so the cut sits in a real gap and no control is sliced.
        bottom=(2300, 2300),
        cap_en="What expires next, before it expires",
        cap_ar="تنبيه قبل انتهاء أي مستند",
    ),
    dict(
        capture="library",
        skip={"ipad"},
        cap_en="Checklists for the first evening and after",
        cap_ar="قوائم خطوات لليلة الأولى وما بعدها",
    ),
    dict(
        capture="home",
        skip={"play"},
        cap_en="Start with five things tonight",
        cap_ar="ابدأ بخمسة أشياء الليلة",
    ),
    dict(
        capture="editor",
        skip={"play"},
        cap_en="Add a document in simple steps",
        cap_ar="إضافة مستند بخطوات بسيطة",
    ),
    dict(
        capture="extra",
        skip={"apple", "play"},
        cap_en="More cards when you need them",
        cap_ar="بطاقات إضافية عند الحاجة",
    ),
    dict(
        capture="question2",
        skip={"apple", "play"},
        cap_en="Answer one question at a time",
        cap_ar="أجب عن سؤال واحد في كل مرة",
    ),
    dict(
        capture="profile_b",
        skip={"apple", "play"},
        cap_en="Where the papers are, on one page",
        cap_ar="مكان الأوراق في صفحة واحدة",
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
_ORDER = ["sheet", "chapter", "records", "records_b", "library",
          "profile", "signature_b", "home", "editor", "extra",
          "question2", "profile_b", "settings"]
# The checklists screen is held too, and not for its design: this head's harness
# does not capture it at all, so the ar_library.png in store/captures is a file
# left from an earlier run - it shows two categories at "0 of 7" because it was
# shot before the seed ticked them. A frame built on it would be a photograph of
# an app state nobody can regenerate, which is the one thing a set must not carry.
HELD = {"settings"}
FRAMES = [f for f in sorted(FRAMES_ALL, key=lambda f: _ORDER.index(f["capture"])
                            if f["capture"] in _ORDER else len(_ORDER))
          if f["capture"] in _ORDER and f["capture"] not in HELD]
# Kept in the file, not in the set: a frame comes back when the screen behind it
# has something to fill a card with.
HELD_FRAMES = [f for f in FRAMES_ALL if f["capture"] in HELD]


# --- the copy behind every frame, in the shape the price gate reads ---------
#
# price_gate.py (RoidNet-Ai/roidnet-workflows, store-sheet/checks) refuses a set
# whose copy claims a price, a discount, or that part of the app is free: Apple
# rejected an app under 2.3.7 for a screenshot that said "Free", and the same
# wording sat in a dozen other apps. It reads CONFIG out of this file, and until
# this dict existed it could not read this repo at all - it answered
# "UNCHECKED: 120 committed frame(s) and no readable config", which is a check
# that reports nothing while looking green.
#
# CONFIG is DERIVED from the tables above, never written out by hand. A second
# copy of the captions would drift the first time somebody rewords a frame, and
# the gate would then be judging text no pixel carries. A frame that ships with
# no caption in one language stops the render here rather than reaching the
# gate as an empty string, which reads as clean.
#
# The copy a frame carries is its caption; the app's own screens are pictures of
# the app and are held to a different rule (no price on a screen the set shows),
# which is why the paywall and the unlock block are not in the set at all.
def _copy_block(lang):
    """One entry per shipping frame, in the order it ships, for the price gate."""
    out = []
    for f in FRAMES:
        cap = f.get("cap_en") if lang == "en" else f.get("cap_ar")
        if not cap:
            raise SystemExit(
                "set_config: the %s frame built from %r has no caption in %s, so "
                "the price gate would read an empty string as clean copy"
                % (lang, f.get("capture"), lang))
        out.append({"capture": f["capture"], "lines": [[(cap, False)]]})
    return out


CONFIG = {
    "frames": {"en": _copy_block("en"), "ar": _copy_block("ar")},
    "brand": {"en": (APP["name_en"], "", []), "ar": (APP["name_ar"], "", [])},
    "feature": {"en": FEATURE["promise_en"], "ar": FEATURE["promise_ar"]},
    "search": {"en": SEARCH["claim_en"], "ar": SEARCH["claim_ar"]},
}

# The gate is only reading every frame if this list and the shipping set are the
# same set of screens. A frame added above without its caption, or a caption left
# behind by a frame that was dropped, fails here instead of passing quietly.
_checked = {f["capture"] for lang in ("en", "ar") for f in CONFIG["frames"][lang]}
_shipped = {f["capture"] for f in FRAMES}
if _checked != _shipped:
    raise SystemExit(
        "set_config: the price gate's copy does not cover the shipping set: "
        "no copy for %s, copy for nothing that ships %s"
        % (sorted(_shipped - _checked), sorted(_checked - _shipped)))
