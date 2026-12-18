# Design
Flutter widgets read generated ARB translations. Native platform channels supply device measurements without sending identifiers off-device. Pure Dart selects the largest compatible quantized class from the bundled catalog using total memory and free disk space. Estimates cannot guarantee runtime performance. The local entitlement adapter works without an account or network.

## Local model storage

Android reads a user-selected local document URI via a background method channel in 512 KiB chunks. Windows uses the native file selector and a file stream. The installer checks free space, expected length and basic little-endian GGUF v2/v3 header fields. It streams into a temporary file under the application support models directory, hashes bytes and renames the completed file using its digest. A partial file after a process kill is ignored and cleared on the next import. The digest in the filename records the import result and is not recalculated at startup.

Test fixtures are synthetic. Before release, try a real single-file model on both platforms, compare the displayed digest with the publisher’s checksum, interrupt a copy, retry offline, restart and remove. Verify the original remains intact.

The optional starter download uses the same install path as local imports. It fetches the pinned SmolLM2 135M Instruct Q4_K_M file from bartowski on Hugging Face only after confirmation. The app checks the byte count and SHA-256 before publication. Cancellation and transfer errors remove the partial file. A retry starts over. Android needs INTERNET for this option. No model is bundled or executed.

Run `dart run tool/check_model.dart` from app to download a real model into a temporary directory, verify the saved bytes, reopen and remove it. This consumes 105.5 MB of network data. Regular Flutter tests remain offline.
