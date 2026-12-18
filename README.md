# Family Binder: Documents & Wishes

One place that records where each important document is, who holds it, and when it was last checked: identity, insurance, money, property, medical and digital accounts.

ملف العائلة: الوثائق والرغبات

## What it is

Not a will and not legal advice: the map to everything else. For each document it records where the original is, who else knows, and when you last confirmed it, so a family in a hard week is not searching a house for a policy number.

## Build

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Store identity

- Package: `com.roidnet.emergencybinder`
- Repo: `emergencybinder`
- Ads and purchases are wired but inert until their ids exist: an empty id means
  no ad is requested and billing stays unconfigured.
