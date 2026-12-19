# Plans preview

Open **Plans** on the home screen to compare plans in English or Hindi. The list describes where features belong as they ship. Model installation, OCR and local document explanations are available for free. Paid services are still planned. There is no checkout.

| Plan | What's included |
| --- | --- |
| Free forever | Unlimited offline use of all local models and on-device AI, chat, document explanations with OCR, voice input and output, writing help, every language, all community knowledge packs, text and simple PDF export, and GitHub community support. |
| Plus | Everything in Free, encrypted backup and phone–PC sync, Word and PDF export with templates, higher-quality voices, early model access and email support. |
| Pro | Everything in Plus, limited opt-in cloud AI for difficult tasks, batch document processing, shop and team workspaces, invoice and GST helpers, and priority support. |

## How access works

[The bundled catalog](../app/config/tiers.json) is the single source for plan names, estimated INR prices and features. Plus has monthly and annual estimates. Pro has a monthly estimate. The Free price is permanent.

Each ID appears once, under the first plan that provides it. Labels are English followed by Hindi. The parser checks plan order, pricing, duplicate IDs and translations. It builds an immutable minimum-tier map. The local service always returns Free. For example, `canUse('basic_export')` returns true and `canUse('full_export')` returns false. Unknown IDs fail closed. The informational Upgrade widget stays hidden for Free, already available and unknown features.

When changing the catalog, check the [open-core rules](monetization.md) and run `flutter test test/tier_test.dart` from the app directory.
