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
    "captures_dir_play": "store/captures_play",
    "captures_commit": "bbe1385",
}

# One entry per frame. capture/offset/bottom take either one value or a dict
# keyed by store, and any of them can be a (en, ar) pair for the two languages.
FRAMES = [
    # The documents list, scrolled so its closing border is inside the frame and
    # the cut lands on the paper below it. The count card says how many, the
    # rows say where each one is and when it was last checked; two rows carry no
    # tick because those two are not confirmed yet.
    dict(
        capture="records_b",
        offset={"apple": (425, 425), "play": (0, 0)},
        bottom={"apple": (2230, 2230), "play": (1920, 1920)},
        cap_en="Each document, where it lives, and when the review is due",
        cap_ar="كل وثيقة، وأين توجد، ومتى موعد مراجعتها",
    ),
    # The binder index: eleven chapters, three of them already part-answered.
    dict(
        capture="library",
        offset={"apple": (395, 330), "play": (0, 0)},
        bottom={"apple": (2340, 2065), "play": (1920, 1920)},
        cap_en="The whole binder in eleven short chapters, and how far you have got",
        cap_ar="الملف كله في أحد عشر فصلاً قصيراً، وإلى أين وصلت",
    ),
    # One chapter open, its first item expanded, three steps ticked: the frame
    # is here to show that an answer stays answered.
    dict(
        capture="chapter",
        offset={"apple": (355, 290), "play": (0, 0)},
        bottom={"apple": (2295, 2150), "play": (1920, 1920)},
        cap_en="Each step is one thing to do, and a tick stays ticked",
        cap_ar="كل خطوة عمل واحد، والعلامة تبقى محفوظة",
    ),
    # The household page. On App Store the frame opens at the top, title and
    # intro included; on Play it opens inside the papers card, because the first
    # card alone is taller than a Play card can show.
    dict(
        capture={"apple": "profile", "play": "profile_b"},
        offset={"apple": (0, 0), "play": (228, 297)},
        # Play stops at 1890 in both languages, in the paper between the last
        # item card and the line below it. The English capture carries the top
        # of that next line on its own last rows (ink 1902-1919), so at 1920 the
        # frame ended with "Where the passwords live" sliced through the glyphs
        # by the card's bottom edge. The Arabic capture has no ink after 1748,
        # so it is cut at the same row and the pair keeps one phone height.
        bottom={"apple": (2030, 1890), "play": (1890, 1890)},
        cap_en="Where every paper lives, and who else could find it",
        cap_ar="أين يوجد كل مستند، ومن غيرك يعرف مكانه",
    ),
    # The start page, which is where a store listing should begin: it says what
    # the app is for and then shows the app doing its job - two review dates
    # past, two documents still unconfirmed. The crop opens below the app's own
    # name line, because the frame's eyebrow already carries the name and a
    # frame does not say it twice, and it stops in the paper below the last card.
    dict(
        capture="home",
        offset={"apple": (100, 100), "play": (0, 0)},
        bottom={"apple": (1940, 1710), "play": (1920, 1920)},
        cap_en="What is missing, and what to fix first",
        cap_ar="ما ينقص في الملف، وما يجب إصلاحه أولاً قبل غيره",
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
