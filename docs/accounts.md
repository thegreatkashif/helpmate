# Optional device accounts

All local tools work without registering. Open **Device account** to create a device-bound account. Helpmate stores a random credential in platform secure storage. There is no email or password. Save the recovery key privately in a password manager. Clear any old installation before restoring on another device. Anyone with the key controls the registration. If lost, there is no reset. Restore clears the latest activity date and starts with reporting off. The key is not rotated. A previous device can still report if left active. To delete, use the app or the [web deletion form](https://helpmate-accounts-k19.netlify.app/#delete) with your saved key. Otherwise a registration can remain indefinitely.

The app sends that credential over HTTPS to the Helpmate Netlify project. The service stores its hash and UTC signup date. Hosting and abuse prevention can process IP addresses and request metadata. The account service receives no document, transcript, audio or model content.

**Share activity date** starts off. Enabling it records the UTC date and updates it on subsequent launches at most once per UTC day after a successful sync. Only the latest activity date is kept. Turning it off stops local reporting and requests removal of that date. If disconnected, retry online to finish removal or deletion. Previous aggregate counts remain.

## Reading the numbers

In Netlify open **helpmate-accounts-k19 → Blobs → daily-counts** and select a UTC date. The scheduled counts function runs at 01:00 UTC (06:30 IST). Its logs also include the aggregate. The first snapshot appears after the first successful scheduled run.

- registered counts current registrations, excluding deletions.
- reporting counts registrations with a retained activity date.
- active7 and active30 count reports today or in the previous six or 29 UTC days respectively.

These are estimates for registered installations. Guests, offline launches and people who decline reporting are absent from usage counts. Multiple devices, abandoned registrations and scripted requests can distort totals. The IP rate limit reduces abuse. Monitor function runtime and storage as volume grows.

To self-host, deploy backend/ as a Netlify project using npm ci and change the host in app/lib/account.dart before building. Keep the stores private and never log bearer credentials.
