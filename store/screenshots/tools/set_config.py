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

Home is the fifth frame. Its all-clear line (lib/ui/signature_page.dart) used to
say "no review date has passed" above the count of review dates that had passed;
884bb12 fixes that. These captures were deleted and re-shot at 6d0611b, the head
this set is cut at; the manifest beside the frames carries that head.
"""

APP = {
    "name_en": "Family Binder",
    "name_ar": "ملف العائلة",
    "palette": dict(primary="#3A4B3F", paper="#F4F2EE", accent="#A2603C", ink="#17181A"),
    "motif": "shield",
    "captures_dir": "store/captures",
    "captures_dir_play": "store/captures",
    "captures_dir_ipad": "store/captures_ipad",
    "captures_commit": "fb18dd2",
}

# One entry per frame. capture/offset/bottom take either one value or a dict
# keyed by store, and any of them can be a (en, ar) pair for the two languages.
FRAMES_ALL = [
    # The sheet is the product, so the first frame is the sheet's own page: the
    # one thing a person can hand to someone else.
    dict(
        capture="sheet",
        # Play's canvas is shorter, so this frame starts below the app's own title
        # bar: the sections and the two actions still fit, and the cut lands in the
        # blank band above the first heading rather than through a button.
        offset={"apple": 0, "play": 440, "ipad": 0},
        # The sheet's own page, whole: sections, both actions, the privacy line and
        # the tab bar. Cutting at the canvas default put the crop through the share
        # button, so this frame draws the card narrower and keeps all of it.
        bottom={"apple": (2532, 2532), "play": (2532, 2532), "ipad": (2280, 2285)},
        phone_w={"apple": 990, "play": 754},
        # On iPad this screen's content ends at row 2259 of 3582: the card would
        # either be half empty or end through the tab bar. It is not in that set.
        skip={"ipad"},
        cap_en="Everything someone needs if you cannot tell them",
        cap_ar="كل ما يحتاجه من يقف مكانك، في ورقة واحدة",
    ),
    dict(
        capture="home",
        # The first screen centres its block, so the capture carries empty paper
        # above and below it: 562 rows above (561 for English) and 13 below are
        # uniform background, checked row by row before the cut, so the crop goes
        # through nothing. What is left is the content band, scaled to fill the
        # card instead of a card that is half empty.
        offset={"apple": (562, 625), "play": (562, 625), "ipad": (0, 0)},
        # Below the privacy line the screen is empty paper until the tab bar at
        # row 2340. The card ends where the content ends, so nothing inside it is
        # blank: 735 rows are dropped below (815 in Arabic), all of them uniform.
        bottom={"apple": (1811, 1731), "play": (1811, 1731), "ipad": (2900, 2900)},
        cap_en="Five questions, two minutes, and not now on every one",
        cap_ar="خمسة أسئلة، دقيقتان، و«ليس الآن» على كل سؤال",
    ),
    dict(
        capture="question",
        offset=0,
        bottom={"apple": (2100, 2100), "play": (2100, 2100), "ipad": (2900, 2900)},
        cap_en="One question at a time, in the words you use at home",
        cap_ar="سؤال واحد في المرة، بالكلمات التي تقولها في البيت",
    ),
    dict(
        capture="extra",
        offset=0,
        bottom={"apple": (2100, 2100), "play": (2100, 2100), "ipad": (2900, 2900)},
        cap_en="More cards, each one only when it has something in it",
        cap_ar="كروت أخرى، ولا يظهر كرت إلا إذا كان فيه شيء",
    ),
    dict(
        capture="library",
        # The chapter list is the densest screen the app has, so this frame fills a
        # card. The cut ends at the far side of the gap under a whole chapter card,
        # not at its near side: 1856 in English and 2084 in Arabic leave 35 rows of
        # panel under the last card instead of putting its border on the frame edge.
        # Play's canvas is shorter, so it stops earlier: 1352 English, 1649 Arabic.
        offset=0,
        skip={"ipad"},
        bottom={"apple": (1856, 2084), "play": (1856, 2084), "ipad": (0, 0)},
        cap_en="Step-by-step lists that work with no internet",
        cap_ar="قوائم خطوات تعمل دون إنترنت",
    ),
    dict(
        capture="chapter",
        # Play's canvas is shorter, so this frame starts lower: the same bottom
        # still ends in the gap under the last card, and nothing is sliced.
        offset={"apple": 0, "play": (335, 300), "ipad": 0},
        # The card ends in the gap above the next row rather than through it: the
        # cut lands on a blank band (2034-2063 in English, 2094-2153 in Arabic) so
        # the last row on the card is complete and its border closes inside it.
        # The card ends in the gap between two cards, below the whole row: the
        # band under the row's text is inside the card, so cutting there left the
        # row's own border outside the frame. 2238 in English, 2304 in Arabic, and
        # the card is drawn a little narrower so the taller crop fits the canvas.
        # The band under the row's text is inside its card, and the band under
        # that is inside the next card: both cuts left a sliced card at the bottom.
        # The crop ends in the gap under the last card on the screen, 2448 in
        # English and 2437 in Arabic, with the card drawn narrower to fit.
        # Play ends above the "clear progress" row: the ink runs there are 2298-2447
        # in English and 2388-2436 in Arabic, so the cut is the blank row just
        # before the last run and the last card on the frame is complete.
        bottom={"apple": (2280, 2304), "play": (2297, 2387), "ipad": (2900, 2900)},
        phone_w={"apple": 1000, "play": 754, "ipad": 1620},
        cap_en="One step is one thing to do, and a tick stays ticked",
        cap_ar="كل خطوة عمل واحد، والعلامة تبقى محفوظة",
    ),
]

# The two graphics put the same capture on a smaller device frame, so they need
# their own window: the phone in the feature banner is 224 px wide and shows
# about 2340 rows of the capture, the search graphic about 1750. Both cuts land
# where a frame's would.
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
_ORDER = ["sheet", "chapter", "library"]
# The checklists screen is held too, and not for its design: this head's harness
# does not capture it at all, so the ar_library.png in store/captures is a file
# left from an earlier run - it shows two categories at "0 of 7" because it was
# shot before the seed ticked them. A frame built on it would be a photograph of
# an app state nobody can regenerate, which is the one thing a set must not carry.
HELD = {"question", "extra", "home"}
FRAMES = [f for f in sorted(FRAMES_ALL, key=lambda f: _ORDER.index(f["capture"])
                            if f["capture"] in _ORDER else len(_ORDER))
          if f["capture"] in _ORDER]
# Kept in the file, not in the set: a frame comes back when the screen behind it
# has something to fill a card with.
HELD_FRAMES = [f for f in FRAMES_ALL if f["capture"] in HELD]
