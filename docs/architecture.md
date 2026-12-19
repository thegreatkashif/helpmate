# Design
Flutter widgets read generated ARB translations. Native platform channels supply device measurements without sending identifiers off-device. Pure Dart selects the largest compatible quantized class from the bundled catalog using total memory and free disk space. Estimates cannot guarantee runtime performance. The local entitlement adapter works without an account or network.

## Local model storage

Android reads a user-selected local document URI via a background method channel in 512 KiB chunks. Windows uses the native file selector and a file stream. The installer checks free space, expected length and basic little-endian GGUF v2/v3 header fields. It streams into a temporary file under the application support models directory, hashes bytes and renames the completed file using its digest. A partial file after a process kill is ignored and cleared on the next import. The digest in the filename records the import result and is not recalculated at startup.

Test fixtures are synthetic. Before release, try a real single-file model on both platforms, compare the displayed digest with the publisher’s checksum, interrupt a copy, retry offline, restart and remove. Verify the original remains intact.

The optional starter download uses the same install path as local imports. It fetches the pinned SmolLM2 135M Instruct Q4_K_M file from bartowski on Hugging Face only after confirmation. The app checks the byte count and SHA-256 before publication. Cancellation and transfer errors remove the partial file. A retry starts over. Android needs INTERNET for this option. No GGUF model is bundled. Local inference begins only on request.

Run `dart run tool/check_model.dart` from app to download a real model into a temporary directory, verify the saved bytes, reopen and remove it. This consumes 105.5 MB of network data. Regular Flutter tests remain offline.

## Document reader

The reader uses the local Android picker or Windows file selector. It checks actual stream length, including when reported size is wrong. Android rasterizes one PDF page at a time with PdfRenderer on a worker queue and unlinks the private temporary PDF after opening it. Tesseract runs on bounded bitmaps. Windows uses a background WinRT worker with Windows.Data.Pdf and Windows.Media.Ocr. When the requested language is unavailable it tries the system profile. No server receives document content. The app stores no reading history. Use trusted files.

Dart selects up to six key lines plus short lists of candidate actions and numbers. This can miss information. The optional model gets a bounded prompt with sentence previews and a grammar permitting only a line index. Raw model output never becomes the explanation. A controlled English and Hindi phrase list simplifies up to four source lines. The original text remains available for comparison. No translation is attempted.

The llama.cpp CPU runtime uses at most four threads, a 2,048-token context and a four-token output budget. The app skips inference for 32-bit ARM or a model file larger than 60% of total RAM. This conservative estimate cannot guarantee adequate free memory. The engine is released after each request. Run `dart run tool/check_explanation.dart /path/to/trusted.gguf` from app to exercise real inference without downloading a model.

### Dependencies

- Android ships English and Hindi [tessdata_fast 4.1.0](https://github.com/tesseract-ocr/tessdata_fast/tree/4.1.0) files and [Tesseract4Android](https://github.com/adaptech-cz/Tesseract4Android) under Apache-2.0. Android builds resolve the OCR library from JitPack.
- [llamadart](https://github.com/leehack/llamadart) and [llama.cpp](https://github.com/ggml-org/llama.cpp) use the MIT license. The build hook fetches pinned native libraries during builds. Windows OCR requires a C++20 toolchain with the Windows SDK.
