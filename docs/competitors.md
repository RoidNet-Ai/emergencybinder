# Competitors, prices, and what this app sells for

Read on 30 December 2026, from the public store pages listed at the bottom. Every
number below is copied from the page on that date; nothing here is estimated.
Prices are US store prices.

## What exists

The category is crowded with young, small apps and a few established ones. The
established end is a subscription or a high one-time price; the young end is a
free app with a small one-time unlock.

| App | Store | Rating | Price model (as shown on the page) |
| --- | --- | --- | --- |
| Trustworthy – The Family OS | App Store | 4.3, 119 ratings | In-app purchases: Gold $249.99, Silver $119.99, First Responders $119.99, Concierge $690.00 / $479.99 |
| Parata – Emergency Binder | App Store | no rating shown | In-app purchases: Parata Cloud monthly $1.99, yearly $12.99, Parata Plus $9.99 |
| HarborKeep – Emergency Info & Family Vault | App Store | 5.0, 1 rating | One-time: Secure Import & Export $3.99, "no subscription" |
| Emergency Binder – Offline Document Safe | App Store | no rating shown | Free, no in-app purchases listed |
| Family Emergency Binder | App Store | no rating shown | Free, "contains advertising" |
| Nestbound, HeirBinder, Provisum, Legacyfolio, InCase | App Store | 1 rating or none | Free with in-app purchases |
| Trusty – The Estate Binder App | Google Play | — | listed |
| Afterme, Vaultzy, My Legacy, Quicken LifeHub, SideDrawer, KinLine, My Life Capsule | Google Play | — | listed |

## What that says about price

- The established product in the category sells at **$119.99–$249.99**. That is
  a service, not a binder: Trustworthy bundles human help and document review.
- The closest comparable utility sells a **$12.99 yearly cloud tier** and a
  **$9.99 plus tier** (Parata), and a small independent app sells a **$3.99
  one-time** add-on (HarborKeep).
- Everything below those is free with ads, and the free apps are the ones with
  one rating or none.

So the honest price for a one-time, offline, no-account binder sits between the
$3.99 add-on and the $12.99 yearly tier. Charging a subscription would put this
app in a market where the subscription buys a service it does not provide, and
would be rent on the household's own records.

## What this app sells, and why

- **Free**: every area, the whole checklist, search, expiry alerts, and twelve
  documents, with ads. That is the whole app; the limit is the number of
  documents, and it is stated in the app and on the store page.
- **Pro, one-time, $7.99** (`pro_lifetime`): removes the ads and lifts the
  twelve-document limit. One payment, no renewal. It undercuts Parata's yearly
  tier by about 38% and is the same order of magnitude as HarborKeep's one-time
  add-on, while being the whole unlock rather than an add-on.
- **First-day offer, one-time, $3.99** (`pro_lifetime_launch`): the same unlock
  at half price, shown once, when the paywall is closed the first time. $3.99 is
  HarborKeep's one-time price, so the offer is a real discount against a price
  people already pay in this category rather than a number invented for a
  countdown.

Both products exist in RevenueCat (project "Emergency File", entitlement `pro`,
offering `default`, packages `$rc_lifetime` and `$rc_custom_launch`). The store
prices themselves can only be set once the Play and App Store records exist,
which they do not yet: see the issue reply.

## Sources

- https://apps.apple.com/us/app/trustworthy-the-family-os/id1544087640
- https://apps.apple.com/us/app/parata-emergency-binder/id6791521863
- https://apps.apple.com/us/app/harborkeep/id6742726120
- https://apps.apple.com/us/app/emergency-binder/id6754441366
- https://apps.apple.com/us/app/family-emergency-binder/id6807728987
- https://apps.apple.com/us/app/nestbound-emergency-binder/id6803916541
- https://apps.apple.com/us/app/heirbinder-family-vault-map/id6852032047
- https://apps.apple.com/us/app/provisum-important-documents/id6814971530
- https://apps.apple.com/na/app/legacyfolio-emergency-folder/id6822587264
- https://apps.apple.com/us/app/incase-emergency-info/id6790412258
- https://play.google.com/store/apps/details?id=com.loadedapp
- https://play.google.com/store/apps/details?id=com.afterme.app
- https://play.google.com/store/apps/details?id=ai.vaultzy.vaultzy
- https://play.google.com/store/apps/details?id=ai.mylegacy

## Still to gather, and said plainly

The negative-review pass is not finished. One review was read in full (Trustworthy,
a 2022 five-star review about organising family paperwork); the recurring-complaint
analysis needs the review sections of the Play pages above read properly, which the
page fetch returns only in part. Until that is done, the feature list in this app
rests on the brief and on what the competitors' own descriptions promise, not on a
complaint analysis.
