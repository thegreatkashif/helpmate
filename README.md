# Helpmate

A free offline helper for documents, voice and writing. Built with Flutter for Android and Windows.

## Local model installation

Choose English or Hindi and check which model size could fit your device. Explain a paper, Speak and Write are previews. Model installation works now. The app does not run inference yet.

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

Local import checks the header and byte count. Without a publisher checksum it cannot detect all damaged files. It does not validate model compatibility, run inference, bundle weights or download anything automatically.
