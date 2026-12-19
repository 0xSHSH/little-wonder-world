# Store requirements (researched from official pages; re-check before every submission)

## Apple (App Review Guidelines 1.3 Kids Category; developer.apple.com/kids)
- Kids apps must not include links out, purchase opportunities, or other distractions for children unless in a designated area behind a parental gate.
- Kids apps must not send personal or device information to third parties, and must not include third-party advertising or analytics.
- A Kids app must stay compliant in later updates, even if the category is deselected.
- Kids age bands are 5 and under, 6-8, 9-11. We target "5 and under".
- Terms like "For Kids" in app metadata are reserved for the Kids category (guideline 2.3.8).
- A parental gate is not the same thing as parental consent to collect personal data under privacy law.
- A privacy policy is required.
Sources: developer.apple.com/app-store/review/guidelines, developer.apple.com/kids

## Google Play (Families Policy; support.google.com/googleplay/android-developer/answer/9893335)
- If children are in the target audience, the Families Policy Requirements apply.
- Apps that target only children must not contain APIs or SDKs that are not approved for primarily child-directed services.
- Ads, if any, may only come from Families self-certified ads SDKs. We ship no ads.
- Apps that target only children must never transmit certain identifiers (see "Data practices in Families apps").
- Play Console requires the Target audience and content section, an ads declaration and app access instructions.
- A Play Console help page previews July 2026 Families changes (anonymous chat apps barred from targeting children). We have no chat, so none applies, but re-read before submitting.
Sources: the Play Console Help pages "Families Policies", "Data practices in Families apps", "Manage target audience and app content settings".

## NOT verified in this session (NEEDS HUMAN ACTION / legal review)
- Current Play Console testing prerequisites for new developer accounts (closed test requirements).
- Exact Data Safety and App Privacy questionnaire wording.
- COPPA, GDPR/UK GDPR and India DPDP obligations. The design minimises data (see PRIVACY_POLICY_DRAFT.md), but this is not legal advice.
- Whether Apple's age-rating questionnaire changed recently.

## How the design maps to the rules
| Rule | Design response |
|---|---|
| No third-party SDKs that collect data | Only flame, flame_audio, shared_preferences, url_launcher. No analytics, ads, crash SDK or login. |
| No purchases/links for children | v1 has no purchases. Links (privacy/support) exist only inside the parent area, behind the gate. |
| Parental gate | Typed adult-level challenge in words, 3 tries then 30 s lockout, entry needs a 2 s hold. |
| No unnecessary identifiers | Settings and stats live in local storage only. Android AD_ID permission removed (docs/PLATFORM_CONFIG.md). |
| Offline | No INTERNET permission in the release manifest. |
