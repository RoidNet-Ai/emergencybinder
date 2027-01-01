# -*- coding: utf-8 -*-
"""Where the captures came from, derived instead of stamped by hand.

A frame is a picture of a capture, and the manifest says which head that
capture was shot at. That head used to be a hand-written value in set_config
(APP["captures_commit"]), and a hand-written value goes stale on the next merge
that touches anything else: it named e6eadd4 while the tree was at 6c6147f, and
it had gone stale the same way in four apps in one night. A number nobody
updates is a number the check around it cannot use.

Two facts replace it, and neither is typed by a person:

  derived_commit(root)
      The commit that last wrote the captures tree - `git log -1 -- <dirs>`.
      A merge that changes the app but not the captures cannot move it, and a
      capture run that commits new frames moves it without anyone remembering.

  provenance file
      PROVENANCE.json, written by the capture job in the same run that wrote the
      PNGs: the commit the run checked out, the run id and attempt, the start
      and end of the run, and the sha256 of every capture it wrote. A frame built
      from a capture the run did not write is the defect this records against.

Usage, in the capture job (the run id and start time come from the runner):

    python3 capture_provenance.py --repo . --write --run "$GITHUB_RUN_ID" \
        --attempt "$GITHUB_RUN_ATTEMPT" --started "$RUN_STARTED_AT"

    python3 capture_provenance.py --repo . --assert-fresh --started "$RUN_STARTED_AT"

and at render time, read rather than stamped:

    python3 capture_provenance.py --repo . --print
"""
import argparse
import datetime
import hashlib
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import set_config as cfg  # noqa: E402

PROVENANCE = "PROVENANCE.json"


def captures_dirs(root):
    """Every directory this set reads captures from, in the order it reads them."""
    out = []
    for key in ("captures_dir", "captures_dir_play", "captures_dir_ipad"):
        rel = cfg.APP.get(key)
        if rel and rel not in out:
            out.append(rel)
    return out


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def git(root, *args):
    p = subprocess.run(["git", "-C", root] + list(args),
                       capture_output=True, text=True)
    return p.stdout.strip() if p.returncode == 0 else ""


def derived_commit(root):
    """The commit that last wrote the captures, or '' when git cannot say.

    Not the head: the head moves on every merge, and the captures do not. This
    is the one commit that is still true after a hundred merges that never
    touched a frame.
    """
    dirs = captures_dirs(root)
    if not dirs:
        return ""
    return git(root, "log", "-1", "--format=%H", "--", *dirs)


def _pngs(root, rel):
    d = os.path.join(root, rel)
    if not os.path.isdir(d):
        return []
    return sorted(fn for fn in os.listdir(d)
                  if fn.lower().endswith(".png") and os.path.isfile(os.path.join(d, fn)))


def write(root, run, attempt, started, ended=None, dirs=None):
    """Record the run that wrote these captures, beside the captures themselves."""
    rows = []
    for rel in (dirs or captures_dirs(root)):
        for fn in _pngs(root, rel):
            p = os.path.join(root, rel, fn)
            rows.append({"dir": rel, "file": fn, "sha256": sha256(p),
                         "mtime": datetime.datetime.fromtimestamp(
                             os.path.getmtime(p)).astimezone().isoformat(
                                 timespec="seconds")})
    doc = {
        "commit": git(root, "rev-parse", "HEAD"),
        "run": run,
        "attempt": attempt,
        "workflow": os.environ.get("GITHUB_WORKFLOW"),
        "started_at": started,
        "ended_at": ended or datetime.datetime.now().astimezone().isoformat(
            timespec="seconds"),
        "files": len(rows),
        "captures": rows,
    }
    written = []
    for rel in captures_dirs(root):
        path = os.path.join(root, rel, PROVENANCE)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        # One file per captures directory, each naming the files in that
        # directory: a single file at the top could not survive the two passes
        # being committed separately.
        sub = dict(doc)
        sub["captures"] = [r for r in rows if r["dir"] == rel]
        sub["files"] = len(sub["captures"])
        with open(path, "w", encoding="utf-8") as f:
            json.dump(sub, f, ensure_ascii=False, indent=2)
            f.write("\n")
        written.append(os.path.relpath(path, root))
    return written, doc


def read(root):
    """The provenance recorded beside the captures, merged across directories."""
    merged = None
    for rel in captures_dirs(root):
        path = os.path.join(root, rel, PROVENANCE)
        if not os.path.isfile(path):
            continue
        try:
            with open(path, encoding="utf-8") as f:
                doc = json.load(f)
        except (OSError, ValueError):
            continue
        if merged is None:
            merged = {"commit": doc.get("commit"), "run": doc.get("run"),
                      "attempt": doc.get("attempt"),
                      "started_at": doc.get("started_at"),
                      "ended_at": doc.get("ended_at"),
                      "dirs": [], "captures": []}
        merged["dirs"].append(rel)
        merged["captures"] += doc.get("captures") or []
    return merged


def stale_files(root, prov):
    """Captures whose bytes are not the bytes the run recorded."""
    out = []
    for row in (prov or {}).get("captures") or []:
        p = os.path.join(root, row["dir"], row["file"])
        if not os.path.isfile(p):
            out.append((row["dir"] + "/" + row["file"], "missing"))
        elif sha256(p) != row["sha256"]:
            out.append((row["dir"] + "/" + row["file"], "changed since the run"))
    return out


def assert_fresh(root, started, dirs=None, prefix=None):
    """Every capture in the tree was written by the run that started at [started].

    A capture job that uploads an artifact can carry a file it did not write:
    the harness leaves an existing PNG alone, so a run that failed to re-shoot
    one screen ships the old picture inside a fresh artifact. Two delivered
    frames in this repo were built from captures the run had not written. The
    window is the run's own clock, which is the only evidence that does not
    depend on the harness behaving.
    """
    since = datetime.datetime.fromisoformat(started)
    bad = []
    scope = [d for d in (dirs or captures_dirs(root)) if d]
    for rel in scope:
        for fn in _pngs(root, rel):
            # A job that runs one pass writes one pass's files: the English
            # phone captures and nothing else. Holding it to every capture in
            # the tree would fail on files it was never meant to shoot, and a
            # check that always fails is a check nobody reads.
            if prefix and not fn.startswith(prefix):
                continue
            p = os.path.join(root, rel, fn)
            mtime = datetime.datetime.fromtimestamp(
                os.path.getmtime(p)).astimezone()
            if mtime < since:
                bad.append((rel + "/" + fn, mtime.isoformat(timespec="seconds")))
    prov = read(root)
    if prov:
        for name, why in stale_files(root, prov):
            bad.append((name, why))
    if bad:
        for name, why in bad:
            print("STALE %s: %s" % (name, why))
        print("capture freshness: %d file(s) in the tree were not written by the "
              "run that started at %s" % (len(bad), started))
        return 1
    total = sum(len([f for f in _pngs(root, rel) if not prefix or f.startswith(prefix)])
                for rel in scope)
    if prov:
        print("capture freshness: %d capture(s), every one written after %s and "
              "matching the hashes run %s recorded" % (total, started, prov.get("run")))
    else:
        print("capture freshness: %d capture(s), every one written after %s; no "
              "provenance file, so the window is the only evidence" % (total, started))
    return 0


def summary(root):
    """The one line the manifest and the render print.

    The run's own record wins, because the question is which run wrote these
    frames. The commit that last wrote the captures tree is the fallback, and it
    is also what the answer is checked against: when the two disagree, the
    captures were committed again after the run, and saying so is more useful
    than picking the friendlier of the two.
    """
    prov = read(root)
    derived = derived_commit(root)
    if prov and prov.get("commit"):
        run_commit = prov["commit"]
        if derived and derived != run_commit:
            return run_commit, ("captures_commit %s from capture run %s; the "
                                "captures were last committed in %s"
                                % (run_commit[:7], prov.get("run"), derived[:7]))
        return run_commit, ("captures_commit %s from capture run %s"
                            % (run_commit[:7], prov.get("run")))
    if derived:
        return derived, ("captures_commit %s (last commit to write the captures; "
                         "no provenance file, so the run that shot them is not "
                         "recorded)" % derived[:7])
    return "", "captures_commit unknown: this is not a git checkout"


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default=os.path.abspath(os.path.join(HERE, "..", "..", "..")))
    ap.add_argument("--write", action="store_true")
    ap.add_argument("--run", default="")
    ap.add_argument("--attempt", default="")
    ap.add_argument("--started", default="")
    ap.add_argument("--assert-fresh", action="store_true")
    ap.add_argument("--dirs", default="",
                    help="capture directories to hold to the clock, comma separated; "
                         "default is every directory the set reads")
    ap.add_argument("--prefix", default="",
                    help="only capture files starting with this, for a job that runs "
                         "one pass of the harness")
    ap.add_argument("--print", action="store_true")
    args = ap.parse_args(argv)
    root = os.path.abspath(args.repo)
    if args.write:
        written, doc = write(root, args.run or os.environ.get("GITHUB_RUN_ID", ""),
                             args.attempt or os.environ.get("GITHUB_RUN_ATTEMPT", ""),
                             args.started or datetime.datetime.now().astimezone()
                             .isoformat(timespec="seconds"),
                             dirs=[d.strip() for d in args.dirs.split(",") if d.strip()] or None)
        print("provenance written: %s (%d capture(s) at %s, run %s)"
              % (", ".join(written), doc["files"], doc["commit"][:7], doc["run"]))
    if args.assert_fresh:
        if not args.started:
            sys.exit("--assert-fresh needs --started: the run's own start time is "
                     "the only clock a stale capture can be measured against")
        dirs = [d.strip() for d in args.dirs.split(",") if d.strip()]
        return assert_fresh(root, args.started, dirs=dirs or None,
                            prefix=args.prefix or None)
    if args.print or not (args.write or args.assert_fresh):
        commit, line = summary(root)
        print(line)
    return 0


if __name__ == "__main__":
    sys.exit(main())
