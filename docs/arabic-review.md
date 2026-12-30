# Arabic review against the 20:10Z rule

His rule: simple, clear modern standard that anyone understands on the first read.
Short phrases, common words as real apps use them. No colloquial, no literal
translation, no long explanations, no heavy wording.

Two classes of problem were found in the live strings (the ones the new sheet-first
app actually draws - 161 keys are reachable; the rest of the table belongs to the
screens that were removed and is listed at the end).

## 1. Words he banned, still in the table

| key | now | why it fails | proposed |
| --- | --- | --- | --- |
| documentsCount | وثائق | the banned word وثيقة | أوراق |
| wizardSave | احفظ هذه الوثيقة | same | احفظ هذه الورقة |
| rewardBody | تسجّل اثنتي عشرة وثيقة | same | تحفظ اثنتي عشرة ورقة |
| proBenefit1 | سجلات بلا حد | سجل is office Arabic for this job | أوراق بلا حد |
| freeLimitBody | تحفظ {n} سجلات … لسجلات بلا حد | same | تحفظ {n} ورقة … لأوراق بلا حد |
| freeLeft | {n} من 12 سجلاً مجانياً مستخدمة | same, and the agreement is wrong | استخدمت {n} من 12 ورقة مجاناً |

## 2. Reads as a translation

| key | now | problem | proposed |
| --- | --- | --- | --- |
| expiringTitle | ينتهي بعد ذلك | says nothing; "after that" is a translation of "next" | ينتهي قريباً |
| qCopy | من عنده نسخة غيرك؟ | word order is English | من عنده نسخة من الأوراق غيرك؟ |
| discountBody | نصف السعر لليوم الأول. دفعة واحدة وتبقى لك: بلا إعلانات، وبلا حد لعدد الوثائق التي تسجّلها. | three clauses, and لليوم الأول is not how an offer is said | نصف السعر اليوم فقط. تدفع مرة واحدة، وتبقى لك: بلا إعلانات، وبلا حد لعدد الأوراق. |
| discountCta | خذه بـ {price} | spoken imperative | افتحه بـ {price} |
| discountNo | لا شكراً، أكمل بالنسخة المجانية | missing stop, runs together | لا، شكراً. أكمل بالنسخة المجانية |
| searchEmptyBody | جرّب كلمة أقصر، أو امسح المرشحات أعلاه. | المرشحات is a literal "filters" | جرّب كلمة أقصر، أو امسح التصفية. |
| libraryIntro | مواد مرجعية وقوائم وقوالب تعمل دون إنترنت. | مواد مرجعية is heavy | قوائم وخطوات تعمل دون إنترنت. |
| toolsIntro | كل رقم يُحسب على هذا الهاتف مما تكتبه. | passive and tangled | كل حساب يجري على هذا الهاتف من أرقامك. |
| proRestore | دفعت سابقاً | says "you paid" rather than "you bought" | اشتريت سابقاً |
| binderEntryHint | قوائم الخطوات، إن أردتها. | إن أردتها is a conditional nobody writes on a button row | قوائم الخطوات، لمن يريدها. |
| oldestReviewLine | أقدم مراجعة {date}، {state} | a comma joins two facts that do not belong together | أقدم مراجعة: {date}. {state} |
| gapsNone | كل قسم فيه شيء مسجَّل، ولا تاريخ مراجعة فات. | long, and مسجَّل twice in one sentence with gapsMissing | كل قسم فيه شيء، ولا مراجعة فاتت. |
| inputsMissing | أكمل الحقول لعرض النتيجة | الحقول is form language | أكمل الخانات لتظهر النتيجة. |

## 3. Kept as they are

The five questions, the hero sentence, the line under it, the privacy lines, the
two buttons (أرسلها على واتساب، احفظها PDF), the tabs (ورقتي، كروت أخرى), «ليس الآن»,
«تم», «التالي», «خمسة أسئلة. دقيقتان.», «هذه الورقة تُقرأ في دقيقة.», «جاهزة»,
«آخر تحديث», «من يسكن هنا، ومن نتصل به، والأدوية، وأين الأوراق.»,
«لا يصل شيء لأي شخص غير الذي تختاره.», «محفوظ على هذا الهاتف فقط. بلا حساب وبلا رفع.»,
«ورقة طوارئ بيتنا. احتفظ بها عندك.», «الخطوة {i} من {n}», the five placeholders.

## 4. Not reachable from the new structure

About 120 keys still in the table belong to the removed screens: the intro
carousel, the areas, the records list, the free/pro and reward copy for a record
cap that no longer exists, the tools. They are dead weight, and the free cap they
describe (12 records) contradicts the structure he approved (the sheet is free and
sharing is free). Deleting them is a separate change and I am not doing it without
his word, because the paid tier's wording depends on what the cards end up being.
