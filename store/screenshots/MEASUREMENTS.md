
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
