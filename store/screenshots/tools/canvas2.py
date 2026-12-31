# -*- coding: utf-8 -*-
"""Canvas layouts per store: Apple 6.7in 1290x2796, Google Play 1080x1920 (9:16)."""
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from framelib import fonts_css, icon, MOTIFS, darken

PROFILES = {
    # Every number of the frame lives here: change a canvas by changing these,
    # never by editing the CSS strings below.
    "apple": dict(W=1290, H=2796, brand_top=104, brand_size=34, dot=64, icon=34, inset=96,
                  head_top=250, steps=(104, 92, 84, 76), sub=44, sub_small=40, sub_w=1000,
                  sub_gap=84, head_gap=110, phone_inset=66, phone_w=1158,
                  phone_scale=2.9242, dot_radius=20, screen_min=700, floor=1700, radius=66, cap_lo=660, cap_hi=1120),
    "play": dict(W=1080, H=1920, brand_top=74, brand_size=26, dot=48, icon=26, inset=70,
                 head_top=170, steps=(84, 74, 68, 62), sub=33, sub_small=29, sub_w=817,
    # THE FIT, because three numbers here have to agree. A Play capture is
    # 1080x1920, drawn at 396 CSS px wide, so it is 704 CSS px tall; at scale s
    # the card is 704*s px. The canvas is 1920 and the phone starts at phone_top
    # 540, so the card has 1380 px before it runs off the bottom edge. Every
    # Play frame here is cut at the capture's own last row, 1920, so the card is
    # the full 704 CSS px: 1380 / 704 = 1.960, and 754/396 = 1.903 puts the card
    # at 1341 px ending at 1881, 39 px of paper below a whole screen. At the old
    # 790 the card was 1404 px and ended at 1944 - the canvas cut the app's last
    # 24 rows on every Play frame.
                 sub_gap=56, head_gap=77, phone_inset=48, phone_w=754,
                 phone_scale=754/396.0, dot_radius=14, screen_min=440, floor=980, radius=46, cap_lo=540, cap_hi=800),
    # The iPad set: 2064x2752 is the 12.9in portrait slot. The card was 1620 wide
    # inside a 2064 canvas, which left 222 px of paper on each side and read as a
    # narrow phone in the middle of a large page. It is 1860 now, so the app fills
    # the frame the way the phone set does, and the capture is drawn at exactly
    # that width (phone_w == screen_w * phone_scale) so no paper shows beside it.
    # The iPad set: 2064x2752 is the 12.9in portrait slot. The card is still 1620
    # wide with 222 px of paper on each side, which reads as a narrow phone in the
    # middle of a large page. Widening it to 1860 with a shorter headline block was
    # tried and does not compose: the card overflows the canvas and the left of the
    # frame comes out unpainted. The width needs a layout fix in canvas_html, not a
    # number here, so this profile is unchanged until that is done.
    "ipad": dict(W=2064, H=2752, brand_top=120, brand_size=44, dot=82, icon=44, inset=150,
                 head_top=190, steps=(118, 104, 96, 88), sub=50, sub_small=44, sub_w=1600,
                 sub_gap=80, head_gap=96, phone_inset=222, phone_w=1620,
                 phone_scale=1620/396.0, dot_radius=26, screen_min=900, floor=2100, radius=56,
                 cap_lo=560, cap_hi=900),
}

def headline_size_for(headline, pr, rtl=False):
    """The size the headline is drawn at, from its length. One definition, so a
    caller measuring the caption and the canvas drawing it cannot disagree."""
    hlen = max(len(headline) * (0.95 if rtl else 1.0), 12)
    steps = pr["steps"]
    if hlen > 56:
        return steps[3]
    if hlen > 44:
        return steps[2]
    if hlen > 34:
        return steps[1]
    return steps[0]


def headline_lines(headline, size, width, rtl=False):
    """How many lines the headline wraps to at this size.

    An estimate from the average advance, not a measurement: the browser is the
    one that really lays it out, and asking it would mean rendering the canvas
    before its geometry is decided. The count decides one thing - whether the
    card's top edge clears the caption - and it is deliberately pessimistic, so
    a caption that is one line shorter than this thinks reads as one line too
    tall and the card is placed lower.
    """
    per_line = max(8, int(width / (size * (0.50 if rtl else 0.52))))
    lines = 0
    for para in headline.split("\n"):
        lines += max(1, -(-len(para) // per_line))
    return lines


def caption_bottom(headline, profile="apple", lang="en", headline_size=None):
    """The y the caption's last line ends at, for composing a card under it."""
    pr = PROFILES[profile]
    size = headline_size if headline_size is not None else headline_size_for(
        headline, pr, lang == "ar")
    return pr["head_top"] + int(size * 1.09) * headline_lines(
        headline, size, pr["sub_w"], lang == "ar")


def canvas_html(p, lang, app_name, headline, sub, phone_inner, motif="list",
                phone_top="auto", phone_scale=None, headline_size=None, profile="apple",
                phone_h=None, card_w=None):
    pr = PROFILES[profile]
    W, H = pr["W"], pr["H"]
    # A card whose width is given is centred: a card narrower than the profile is
    # a composition, and a composition that sits 222 px from one edge and 695 from
    # the other is a mistake. The iPad set is built this way.
    if card_w:
        phone_w_css = int(card_w)
        phone_inset_css = int((W - phone_w_css) / 2)
    else:
        phone_w_css = pr["phone_w"]
        phone_inset_css = pr["phone_inset"]
    if phone_scale is None:
        phone_scale = pr["phone_scale"]
    rtl = lang == "ar"
    fam = "'Almarai', sans-serif" if rtl else "'Noto Sans', 'Almarai', sans-serif"
    size = headline_size if headline_size is not None else headline_size_for(headline, pr, rtl)
    sub_size = pr["sub"] if len(sub or "") < 78 else pr["sub_small"]
    nlines = headline.count("\n") + 1
    sub_top = pr["head_top"] + int(size * 1.09) * nlines + int(pr["inset"] * 0.42)
    text_w = pr["sub_w"]
    sub_html = ""
    lines = 0
    if sub:
        per_line = max(16, int(text_w / (sub_size * 0.52)))
        lines = max(1, -(-len(sub) // per_line))
        sub_html = (f"<div class='sub' style='top:{sub_top}px;font-size:{sub_size}px;"
                    f"max-width:{text_w}px;color:rgba(255,255,255,.88)'>{sub}</div>")
    if sub:
        auto_top = sub_top + int(lines * sub_size * 1.38) + pr["sub_gap"]
    else:
        auto_top = pr["head_top"] + int(size * 1.09) * nlines + pr["head_gap"]
    if phone_top == "auto":
        phone_top = min(pr["cap_hi"], max(pr["cap_lo"], auto_top))
    cap = H - phone_top + int(30 * W / 1290)
    # Card height: the build fills this in from a measurement pass. Left as the
    # frame-bottom cap here so the HTML renders sensibly on its own.
    # A requested height is the height of the crop the card holds, so it is used
    # as given. The floor and the cap are what this canvas has room for, and
    # neither may override the crop: the floor left blank paper under the Apple
    # cards, and the cap clipped the bottom fifth off every Play frame in the
    # fleet - real pixels of a screen nobody could see all of. A card that does
    # not fit is a composition error, so it is refused here and the profile's
    # phone width is what has to change.
    if phone_h is None:
        phone_h = cap
    else:
        phone_h = int(phone_h)
        if phone_h > cap:
            raise SystemExit(
                "card height: the crop needs %d px, this canvas has %d at this "
                "caption - narrow the profile's phone_w to %d px"
                % (phone_h, cap, int(pr["phone_w"] * cap / phone_h)))

    k = W / 1290.0
    return f"""<!doctype html><html lang="{lang}" dir="{'rtl' if rtl else 'ltr'}"><head>
<meta charset="utf-8"><style>{fonts_css(rtl)}
*{{box-sizing:border-box;margin:0;padding:0}}
body{{width:{W}px;height:{H}px;overflow:hidden;background:#000}}
.canvas{{position:relative;width:{W}px;height:{H}px;overflow:hidden;
  background:linear-gradient(163deg, {p.primary} 0%, {p.deep} 62%, {darken(p.deep,0.25)} 100%);
  font-family:{fam};color:#fff}}
.glow{{position:absolute;border-radius:50%;
  background:radial-gradient(circle, rgba(255,255,255,.18) 0%, rgba(255,255,255,0) 70%)}}
.brand{{position:absolute;top:{pr['brand_top']}px;inset-inline-start:{pr['inset']}px;
  inset-inline-end:{pr['inset']}px;display:flex;align-items:center;gap:{int(24*k)}px;
  font-size:{pr['brand_size']}px;font-weight:700;letter-spacing:.06em;text-transform:uppercase}}
.brand .dot{{width:{pr['dot']}px;height:{pr['dot']}px;border-radius:{pr['dot_radius']}px;
  display:flex;align-items:center;justify-content:center;flex:0 0 auto}}
.headline{{position:absolute;top:{pr['head_top']}px;inset-inline-start:{pr['inset']}px;
  inset-inline-end:{pr['inset']}px;font-weight:800;line-height:1.09;letter-spacing:-0.01em}}
.sub{{position:absolute;inset-inline-start:{pr['inset']}px;inset-inline-end:{pr['inset']}px;
  font-weight:400;line-height:1.36}}
.phone{{position:absolute;inset-inline-start:{phone_inset_css}px;width:{phone_w_css}px;
  top:{phone_top}px;height:{phone_h}px;border-radius:{pr['radius']}px;overflow:hidden;background:{p.paper};
  box-shadow:0 50px 130px rgba(0,0,0,.34)}}
.scaler{{position:absolute;top:0;left:0;width:396px;transform-origin:top left;transform:scale({phone_scale})}}
.screen{{width:396px;min-height:{pr['screen_min']}px;position:relative}}
</style></head><body data-card-scale="{phone_scale}" data-card-floor="{pr['floor']}" data-card-cap="{cap}"><div class="canvas">
<div class="glow" style="width:{int(1200*k)}px;height:{int(1200*k)}px;top:-{int(520*k)}px;inset-inline-end:-{int(380*k)}px"></div>
<div class="glow" style="width:{int(900*k)}px;height:{int(900*k)}px;top:{int(120*k)}px;inset-inline-start:-{int(420*k)}px;opacity:.55"></div>
<div class="brand" style="color:rgba(255,255,255,.94)">
  <span class="dot" style="background:rgba(255,255,255,.16)">{icon(MOTIFS.get(motif,'list'),pr['icon'],'#fff')}</span>
  <span>{app_name}</span>
</div>
<div class="headline" style="font-size:{size}px">{headline}</div>
{sub_html}
<div class="phone"><div class="scaler">
<div class="screen" style="background:{p.paper}">{phone_inner}</div>
</div></div>
</div>

</body></html>"""
