# Helpmate

A free offline helper for documents, voice and writing. Built with Flutter for Android and Windows.

## Local model installation preview

Choose English or Hindi and check which model size could fit your device. Explain a paper, Speak and Write are previews. No model runs or downloads yet.

The Apache-2.0 core stays free forever, including all on-device AI and language packs. Optional Plus and Pro services will fund sync, cloud computing and support. See [tiers](docs/tiers.md).

Follow [Fedora setup](docs/setup-fedora.md), then run `cd app && flutter run -d DEVICE_ID`. See [roadmap](ROADMAP.md) and [contributing](CONTRIBUTING.md).

## Import a model

1. Save a single-file GGUF v2 or v3 model you have permission to use on your device. Allow space for another copy plus 256 MiB.
2. On the home screen open **Local model**. Enter the publisher’s trusted SHA-256 checksum if available, then choose the file.
3. Keep the app open during import. You can cancel while copying. After installation the page shows the size and SHA-256 digest. Reopen the app to check persistence.
4. To change models use **Remove copy**, confirm, then choose a new file. The original stays in place.

This preview checks the header and byte count. Without a publisher checksum it cannot detect all damaged files. It does not validate model compatibility, run inference, include weights or fetch a model from the internet.
