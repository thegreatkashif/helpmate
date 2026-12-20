# How Helpmate stays free

The core stays open source under Apache-2.0 forever. Free has no trial period or usage cap. All on-device AI, all languages and every community knowledge pack stay available offline. Basic tools stay free, including voice input and output and text and simple PDF exports.

Only optional services that cost money to run or add convenience can be paid. For example, people can pay for encrypted sync or a formatted Word document while keeping local files and simple exports free. Early model access must never make a released on-device model exclusive to subscribers.

The [plans preview](tiers.md) uses local data. Public checkout is disabled. See the [internal Play testing guide](launch.md). Optional [device accounts](accounts.md) are separate from plans.

## Phase 6 (v0.9.x) checklist for future work

- For Android digital subscriptions in the Play Store app, use Google Play Billing exclusively. Set up subscription products in Play Console, verify receipts on the server, support restoring purchases and handle grace periods. When paid access ends, keep Free intact.
- Build a backend for cloud features and keep operating cost per user below the subscription price.
- Keep cloud AI limited and off by default. Clearly label cloud tasks and get explicit consent before sending any content. Never silently switch an offline task to the cloud.
- Before shipping **any** paid or cloud feature, update the privacy policy and Google Play Data safety form.
