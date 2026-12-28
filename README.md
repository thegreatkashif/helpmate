# Helpmate

A free offline helper for documents, voice and writing. Built with Flutter for Android and Windows.

**[Helpmate 2.0.1 release files](https://github.com/thegreatkashif/helpmate/releases/tag/v2.0.1)** · Windows x64 installer and portable ZIP. The Android bundle is unsigned and cannot be installed directly.

[Privacy, terms and device account deletion](https://helpmate-accounts-k19.netlify.app/) · [Testing and Play release guide](docs/launch.md)

## Text studio

Paste a draft or open a copy from **Explain a paper** or **Write**. Check the word count, clean up extra spaces, undo cleanup, listen with a local voice, copy the result or save an A4 PDF. Review spacing changes in tables. Save before leaving. The editor keeps no history after closing.

In development builds with **Find & replace**, enter the exact text and its replacement to see how many occurrences will change. Leave the replacement empty to remove them. **Undo change** restores the text before the last automated edit. The feature works offline and keeps the existing 16,000-character limit.

Simple ASCII text exports as selectable text. For Hindi, other scripts and long unbroken lines, Helpmate renders pages using system fonts. Those PDFs are image-based. Keep a text copy for searching and screen readers. Use a local folder to keep exports on your device.

## Install on Windows

From the [v2.0.1 release assets](https://github.com/thegreatkashif/helpmate/releases/expanded_assets/v2.0.1), download either `Helpmate-Setup-2.0.1-x64.exe` (per-user installer with a Start menu shortcut) or `Helpmate-Windows-v2.0.1.zip` (portable version), plus `SHA256SUMS.txt`. Before opening either package, run the matching command in PowerShell from your download folder:

```powershell
Get-FileHash .\Helpmate-Setup-2.0.1-x64.exe -Algorithm SHA256
Get-FileHash .\Helpmate-Windows-v2.0.1.zip -Algorithm SHA256
```

Only run the command for the package you downloaded. Compare its full hash with the matching filename in `SHA256SUMS.txt`. If it differs, stop and download again from the release. Both packages are unsigned; a matching hash checks download integrity, not a publisher signature. If your computer restricts unsigned software, contact your administrator. Extract the entire portable ZIP before launching `helpmate.exe`; keep all accompanying files together.

**Android:** v2.0.1 provides `helpmate-unsigned.aab`, a developer bundle, not an installable APK. For local development, see the [Android launch runbook](docs/launch.md) for the debug APK build command. For Play distribution, follow its separately documented signing guidance. Do not attempt to install the unsigned AAB directly.

## Quick offline acceptance test

Run these checks on an installed build after disconnecting Wi-Fi, cellular data or Ethernet. Select English to match the labels below. Do not create an account or download a model for these basic checks.

1. Open **Explain a paper**, select **Try a sample**, and then **Show highlights**. The fictional library notice says the card expires on 30 June, asks for an ID by 25 June, and lists a ₹50 renewal fee. Compare highlighted information with the original; verify dates and amounts rather than treating every highlight as complete or correct.
2. Open **Write**, choose a leave application, enter fictional details, select **Create draft**, edit the draft and use **Save as text (.txt)**. Open the exported file locally and verify that it contains the edits.
3. Open **Text studio**, paste the two lines below, and check that the word count is five. Select **Clean spacing**; repeated spaces should become single spaces while keeping the line break. Select **Undo cleanup** and verify that the original double spaces return. Clean again, select **Save PDF**, and open the exported PDF offline. Check that the two lines and amount are intact.

   ```text
   Library  renewal
   Fee:  INR 50.
   ```

4. Try **Read aloud** only with an installed compatible local voice. If none is available or speech needs network access, record the voice check as blocked, not passed.

If a check fails, [report an issue](https://github.com/thegreatkashif/helpmate/issues) with the app version, OS, steps, expected and actual results, and whether the device was offline. Include only fictional or redacted examples. This checklist is a suggested physical-device test, not a claim that every device has passed.

## Support the project

[Support development with a one-time US$5 payment](https://helpmate-accounts-k19.netlify.app/support). This is optional and grants no extra features. Bug reports, translations and feedback are also welcome.

## Voice and privacy

Open the voice tool or tap **Read aloud** after reviewing a document. Choose playback speed or dictate with installed speech packs. Android dictation requires Android 12+ with an on-device recognizer. Windows needs a compatible local recognizer and voice. Microphone permission is needed for dictation. PDF text is extracted directly when available. Verify scans carefully, especially amounts and dates.

[Optional device accounts and activity reporting](docs/accounts.md) are independent of Free access.

## Explain a paper

1. Choose English or Hindi, continue to home and tap **Explain a paper**. Try the library notice, paste text or open a local file.
2. Choose a PDF page, JPG, PNG or UTF-8 TXT file. Scans and PDFs can be up to 12 MiB. Keep each page or text under 16,000 characters. Android includes English and Hindi OCR. Windows uses the installed OCR language packs.
3. Correct any recognition mistakes. **Show highlights** groups selected original lines, possible actions and numbers. Review the full source before acting.
4. **Explain with local AI** uses a compatible installed GGUF chat model to pick a key line. Helpmate simplifies common phrases in English and Hindi and keeps the document's language. Without a model, basic explanations and highlights still work. This is a short reading aid, not a translation or a complete summary.

Documents stay on your device. The app keeps corrections while you switch pages in the reader. Closing it clears the session. Copying highlights puts them on your system clipboard. **Speak** opens the offline voice tool.

## Write a letter

Open **Write** and choose English or Hindi and a leave, request, complaint, or custom letter. Add the recipient, your name, and the facts you want included. Review and edit the draft, then **Copy letter** or **Save as text (.txt)**. Choose a local folder if you want the exported file to stay on-device.

This uses built-in templates, not an AI model. It does not translate your details, invent dates, upload text, require an account, or save a draft automatically. Copying sends the text to the system clipboard. Closing the tool clears unsaved text.

## Free forever

The Apache-2.0 core includes unlimited offline use of all on-device AI, every language, all community knowledge packs and basic exports. Free has no trial period.

Open **Plans** from the home screen to preview Free, Plus and Pro in English or Hindi. Prices are estimates from the [bundled catalog](app/config/tiers.json). Paid plans are coming soon. No account or purchase is required. See [what each plan includes](docs/tiers.md) and [how Helpmate stays free](docs/monetization.md).

Follow [Fedora setup](docs/setup-fedora.md), then run `cd app && flutter run -d DEVICE_ID`. See [roadmap](ROADMAP.md) and [contributing](CONTRIBUTING.md).

## Install a model

From **Local model**, choose **Download SmolLM2** and confirm the 105.5 MB transfer, or follow the offline instructions below. The optional download comes from [Hugging Face](https://huggingface.co/bartowski/SmolLM2-135M-Instruct-GGUF) and is verified against a pinned SHA-256. It requires internet and shares ordinary connection information with the host. No documents are uploaded.

### Offline import

1. Save a single-file GGUF v2 or v3 model you have permission to use on your device. Allow space for another copy plus 256 MiB.
2. On the home screen open **Local model**. Enter the publisher’s trusted SHA-256 checksum if available, then choose the file.
3. Keep the app open during import. You can cancel while copying. After installation the page shows the size and SHA-256 digest. Reopen the app to check persistence.
4. To change models use **Remove copy**, confirm, then choose a new file. The original stays in place.

Local import checks the header and byte count. Without a publisher checksum it cannot detect all damaged files. Only load trusted models. Header checks cannot establish model compatibility. Local AI requires a supported 64-bit device and a model small enough for available memory. OCR and highlights work independently.
