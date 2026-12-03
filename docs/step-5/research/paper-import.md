# Step 5 research: importing a hand-filled paper checklist on the device

Date of the research: 2026-12-02. Everything below was fetched or measured that day.

Scratch folder (everything is in it, nothing was written in the repository):
`/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/2fb1a8c5-b959-4554-b65a-296d14d353e1/scratchpad/step5/import/` (called `$S` below).

## How to read this file

- **Quotes.** Web pages were read through a fetch tool that answers with a small model. The quotes are the ones it returned as verbatim; a quote that matters for a decision should be re-read on the page before the plan is frozen.
- **Versions and dates of Flutter packages** come from the pub.dev JSON API (`https://pub.dev/api/packages/<name>`, `/score`, `/publisher`), fetched with curl, not from a summary. The raw answers are in `$S/downloads/pubdev/`.
- **Measurements** were made on this Linux machine on the six photos, against `docs/step-2/scans-reference-readings.json`. The limits of that sample are those of `docs/step-2/scanned-checklists-analysis.md`: one diver, one form, one session, every box ticked.
- **Nothing here is a decision.** Recommendations are marked as such.

## 1. Summary

- **One candidate could be measured here and reads most of the handwritten digits:** the PaddleOCR recognition models (PP-OCRv6 "small", 21 MB) run with ONNX Runtime read **28 of the 36 millivolt readings exactly** (30 of 36 if a dash between digits is accepted as a decimal mark) when they are given one table cell at a time.
- **The same models read far fewer values when they have to find the handwriting themselves:** 17 of 36 on the rectified table. Their text detector merges neighbouring cells ("57.6252.2") or misses them. Locating the cells is therefore our job, not the engine's.
- **Locating the cells worked with plain image processing:** the 4 × 4 grid was found on 6 of 6 photos, the 14 tick boxes on 6 of 6, and the sideways orientation on 6 of 6.
- **Tesseract is out on this evidence:** 2 to 4 of 36 millivolt readings, 0 of 6 dates. Its own FAQ says it "is designed for printed text".
- **Google ML Kit Text Recognition v2 could not be measured here** (it needs an Android device). Its documentation makes no claim about handwriting.
- **Gemini Nano through ML Kit GenAI exists but only on a list of recent phones,** and the Flutter plugin says its image input is not functional yet.
- **The engine's confidence does not separate right from wrong well enough to be trusted alone:** flagging every reading under 0.95 catches 7 of the 9 wrong ones and also flags 10 of the 56 right ones.

## 2. Comparison table

"GMS" means Google Play Services at run time. "Not stated" means the page fetched does not say. Sources and quotes are in section 3.

| Candidate | Reads handwriting (own documentation) | Offline | Needs GMS | Size added | Licence | Flutter plugin (version, date, publisher) | iOS | Measured here |
|---|---|---|---|---|---|---|---|---|
| ML Kit Text Recognition v2, bundled | No claim found | Yes, model in the app | Not stated | "About 4 MB size increase per script per architecture" | ML Kit terms (Google APIs Terms of Service), binary SDK; plugin MIT | `google_mlkit_text_recognition` 1.0.3, 2026-11-13, flutter-ml.dev | Yes, Latin only, iOS 15.0 | No, needs a device |
| ML Kit Text Recognition v2, unbundled | No claim found | After the model is downloaded | Yes ("dynamically downloaded via Google Play Services") | "About 260 KB" | Same | Same plugin, with another Gradle dependency | n/a | No |
| ML Kit Document Scanner | Not an OCR: captures, crops, straightens | "operates on-device" | Yes ("delivered using Google Play services") | "Low apk binary size impact" | Same; plugin MIT | `google_mlkit_document_scanner` 0.7.2, 2026-11-10, flutter-ml.dev; also `cunning_document_scanner` 3.1.0, 2026-11-08 | Plugin: "only available for Android". `cunning_document_scanner` uses Apple's document camera on iOS | No |
| ML Kit Digital Ink | Yes, but from pen strokes, not from a photo | "works fully offline" | Not stated | Language packs downloaded | Same; plugin MIT | `google_mlkit_digital_ink_recognition` 1.0.3, 2026-11-13 | Yes | Does not apply |
| Tesseract | "it won't work very well, as Tesseract is designed for printed text" | Yes | No | Not stated (tessdata bundled as assets) | Apache 2.0 (engine), BSD-3-Clause (plugin) | `tesseract_ocr` 0.6.0, 2026-11-14, zuraffa.com | Yes (SwiftyTesseract) | **Yes: 2 to 4 of 36** |
| PaddleOCR PP-OCRv6 / v5 on ONNX Runtime | Handwriting is in the published benchmarks (v6 small: 61.1 on "Handwritten EN") | Yes | No | Measured files: tiny 6.3 MB, small 31.2 MB, medium 138.7 MB (detector + recogniser), plus the runtime | Apache 2.0 (models, PaddleOCR), MIT (ONNX Runtime plugin) | `paddle_ocr_native` 0.1.1, 2026-07-29, dot4.xyz (whole pipeline only); or `flutter_onnxruntime` 1.10.0, 2026-11-29, masic.ai (run the models ourselves) | Yes, iOS 16 | **Yes: 28 of 36 on cell crops** |
| LiteRT (TensorFlow Lite) with a model of our own | Depends on the model; no ready OCR or digit model found in Google's list | Yes | No | Depends on the model | Apache 2.0 | `flutter_litert` 4.3.0, 2026-12-03 (UTC), google.dev | Yes, iOS 15.0 | No, no model to run |
| Gemini Nano (ML Kit GenAI Prompt API, AICore) | Multimodal prompt; no handwriting claim found | "GenAI APIs run entirely on-device" | Needs the AICore system service; only listed devices | None in the app (model managed by the system) | ML Kit GenAI additional terms; plugin MIT | `google_mlkit_genai_prompt` 0.4.2, 2026-11-10, flutter-ml.dev: "still in Alpha", image inference "work-in-progress" | No | No, needs a listed phone |
| Open multimodal models (Gemma 4, SmolVLM2...) through LiteRT-LM | Not checked | Yes after download | No | 0.36 GB to 4.9 GB per model | Gemma: custom terms; others not checked | `flutter_edge_ai` 2.8.0, 2026-11-28, sashadenisov.dev | Yes | No |
| Apple Vision (iOS port) | No claim found | "all of Vision's processing happens on the user's device" | n/a | None (system framework) | Apple system framework | `apple_vision_recognize_text` 0.1.0, 2026-07-25, unverified uploader; several ML Kit + Vision wrappers exist | iOS only | No, needs Apple hardware |

## 3. Findings per candidate, with sources

### 3.1 Google ML Kit Text Recognition v2

- **Scripts, no handwriting claim.** "The ML Kit Text Recognition v2 API can recognize text in any Chinese, Devanagari, Japanese, Korean and Latin character set." The overview and the Android page do not contain the word handwriting. Source: https://developers.google.com/ml-kit/vision/text-recognition/v2
- **Google points handwriting to another API, and that API points photos back to this one.** Digital Ink page: "If you need to read text from images taken with the camera, use the Text Recognition API." Source: https://developers.google.com/ml-kit/vision/digital-ink-recognition
- **Bundled against unbundled.** Unbundled: "Model is dynamically downloaded via Google Play Services.", "About 260 KB size increase per script architecture.", "Might have to wait for model to download before first use." Bundled: "Model is statically linked to your app at build time.", "About 4 MB size increase per script per architecture.", "Model is available immediately." Source: https://developers.google.com/ml-kit/vision/text-recognition/v2/android
- **Versions on that page:** `com.google.mlkit:text-recognition:16.0.1` (bundled) and `com.google.android.gms:play-services-mlkit-text-recognition:19.0.2` (unbundled). "This API requires Android API level 23 or above."
- **Input size.** "Ideally, each character should be at least 16x16 pixels." and "There is generally no accuracy benefit for characters to be larger than 24x24 pixels." Same page. On the six photos a row of the worksheet is 76 to 88 pixels high at full resolution (rectified tables of 305 to 353 pixels for four rows) and the digits fill most of it, so the photos can be reduced a lot.
- **Terms.** "These terms incorporate and are subject to the Google APIs Terms of Service."; "processing of the input data (e.g. images, video, text) fully happens on-device"; the APIs "send metrics about the performance and utilization of the APIs in your app to Google"; "you may not reverse engineer or attempt to extract the source code or any related software". Source: https://developers.google.com/ml-kit/terms. The SDK is used as a binary under these terms, not under an open-source licence. REQUIREMENTS.md allows it ("Google Play SDKs can be used"); the application's own code stays Apache 2.0, the ML Kit part does not become so, and the terms ask that users be told about the metrics ("as required by applicable law", per the summary of the page).
- **Flutter plugin.** `google_mlkit_text_recognition` 1.0.3, published 2026-11-13, publisher flutter-ml.dev, MIT, Android and iOS, 413 likes, about 397 000 downloads in 30 days, Dart `^3.12.0`, Flutter `>=3.44.0`. Source: https://pub.dev/api/packages/google_mlkit_text_recognition (and `/score`, `/publisher`).
  - README: "Minimum iOS Deployment Target: 15.0", "minSdkVersion: 21", "by default this package only bundles Latin character recognition.", "on iOS only the Latin character set is currently supported." Source: https://pub.dev/packages/google_mlkit_text_recognition
  - "Using this plugin in production is the responsibility of the developers consuming the plugin, not the authors." The plugin is not maintained by Google. Same page.
  - iOS build: Swift Package Manager; "SwiftPM cannot bundle model files inside `.binaryTarget` frameworks into the main app bundle automatically." (a manual Xcode step). Source: https://raw.githubusercontent.com/flutter-ml/google_ml_kit_flutter/master/packages/google_mlkit_text_recognition/README.md
  - Open issues: the issue list of https://github.com/flutter-ml/google_ml_kit_flutter/issues showed "Open 0 (0)" when fetched. That looks unusual for a plugin of this size; the tracker may be closed or moved. To be re-checked by hand.
- **Version 1.0.0 is four weeks old.** The versions page lists 1.0.0 to 1.0.3 within "27 days" and 0.17.1 "3 months ago". Source: https://pub.dev/packages/google_mlkit_text_recognition/versions

### 3.2 Google ML Kit Document Scanner

- **What it does.** "Automatic capture with document detection.", "Accurate edge detection for optimal crop results.", "Automatic rotation detection to show documents upright.", "Editing functionalities to crop, apply filters, remove shadows, clean stains". Source: https://developers.google.com/ml-kit/vision/doc-scanner
- **It is a user interface, not a function.** "High-quality and consistent user interface for digitizing physical documents." It returns JPEG or PDF files; it does not recognise text.
- **It needs Google Play Services.** "The UI flow, ML models and other large resources are delivered using Google Play services"; "The models, scanning logic and UI flow are dynamically downloaded by Google Play services." Only the unbundled form exists (https://developers.google.com/ml-kit/tips/installation-paths).
- **Requirements.** `com.google.android.gms:play-services-mlkit-document-scanner:16.0.0`; "this API requires Android API level 21 or above"; it "requires a minimal device total RAM of 1.7GB." Source: https://developers.google.com/ml-kit/vision/doc-scanner/android
- **No camera permission.** "No camera permission is required - the document scanner leverages the Google Play services' camera permission". Gallery import can be switched on or off (`setGalleryImportAllowed`).
- **Flutter plugins.**
  - `google_mlkit_document_scanner` 0.7.2, 2026-11-10, flutter-ml.dev, MIT. README: "still in Beta, and it is only available for Android." Source: https://pub.dev/packages/google_mlkit_document_scanner
  - `cunning_document_scanner` 3.1.0, 2026-11-08, victorcarreras.dev, MIT, Android API 24 and iOS 13.0. "Automatic edge detection is provided by ML Kit on Android and by Vision on iOS." The summary of its page says that devices without Google Play services fall back to a built-in scanner where the user positions the crop area (to be re-read on the page). Source: https://pub.dev/packages/cunning_document_scanner

### 3.3 Google ML Kit Digital Ink Recognition: does not apply to a photo

- **Its input is pen strokes with time, not pixels.** The recogniser takes an `Ink` object: "a sequence of *strokes* , each being a list of coordinates with time information called *touch points*." Source: https://developers.google.com/ml-kit/vision/digital-ink-recognition
- **Google says so itself:** "If you need to read text from images taken with the camera, use the Text Recognition API."
- **Where it could still serve:** as an input method on the review screen (the diver writes a digit with a finger), which is a different feature. "Digital ink recognition works fully offline and is supported on Android and iOS." Plugin: `google_mlkit_digital_ink_recognition` 1.0.3, 2026-11-13.

### 3.4 Tesseract

- **Handwriting.** "You can, but it won't work very well, as Tesseract is designed for printed text." and "Look for projects focused on handwriting recognition." Source: https://tesseract-ocr.github.io/tessdoc/FAQ.html
- **Licence.** "The code in this repository is licensed under the Apache License, Version 2.0." Source: https://github.com/tesseract-ocr/tesseract
- **Android library.** Tesseract4Android: Apache 2.0, "Android 5.0 (API 21) or higher", bundles Tesseract 5.5.1 and Leptonica 1.85.0. Source: https://github.com/adaptech-cz/Tesseract4Android
- **Flutter plugin.** `tesseract_ocr` 0.6.0, 2026-11-14, zuraffa.com, BSD-3-Clause, Android, iOS, Linux, macOS, web. Android uses Tesseract4Android, iOS uses SwiftyTesseract; the page describes the engine as "Tesseract (v4.x)". The `.traineddata` files are bundled as assets. Source: https://pub.dev/packages/tesseract_ocr. `flutter_tesseract_ocr` 0.4.32 is marked discontinued and replaced by `tesseract_ocr` (pub.dev API).
- **Measured here:** see section 5. It reads almost none of the handwriting.

### 3.5 PaddleOCR (PP-OCRv5, PP-OCRv6) on ONNX Runtime

- **Project and licence.** "This project is released under the Apache 2.0 license." Latest release named in the README: "2026.06.11: Release of PaddleOCR 3.7.0". Source: https://github.com/PaddlePaddle/PaddleOCR
- **PP-OCRv6 tiers.** "Three tiers for all scenarios: tiny (1.5M) / small (7.7M) / medium (34.5M) for edge, mobile, and server deployment." and "50 languages unified: Single model covers Chinese, English, Japanese, and 46 Latin-script languages". Same README. Paper: "PP-OCRv6: From 1.5M to 34.5M Parameters, Surpassing Billion-Scale VLMs on OCR Tasks", "Submitted on 11 Jun 2026", https://arxiv.org/abs/2606.13108
- **Handwriting in the published benchmark** (model card, https://huggingface.co/PaddlePaddle/PP-OCRv6_small_rec, "License: apache-2.0", "The model supports 50 languages."). Column "Handwritten EN": medium 67.8, small 61.1, tiny 39.3. Column "Printed EN": 94.1, 93.3, 88.4. These are the authors' own figures on their own benchmark.
- **PP-OCRv5 claims handwriting explicitly:** "upgraded recognition capabilities for challenging scenarios such as complex Chinese and English handwriting". Its table gives, for "Handwritten English" recognition, 0.5806 (server) and 0.4944 (mobile). Source: https://www.paddleocr.ai/latest/en/version3.x/algorithm/PP-OCRv5/PP-OCRv5.html
- **Model sizes.** Not found in megabytes in the official pages. Measured on the files downloaded today (`$S/downloads/rapidocr_models/`): PP-OCRv6 tiny 1.8 MB (detector) + 4.5 MB (recogniser); small 9.9 + 21.2 MB; medium 62.1 + 76.6 MB; PP-OCRv5 mobile 4.8 + 16.6 MB (7.9 MB for the English recogniser); PP-OCRv5 server 88.1 + 84.6 MB.
- **Runtime.** ONNX Runtime; the pub.dev page of `flutter_onnxruntime` states the bundled version 1.28.0 and "ONNX Runtime requires at least iOS 16". The licence of ONNX Runtime itself was not confirmed today (the two GitHub URLs tried returned 404); the Flutter plugin is MIT.
- **Flutter plugins.**
  - `paddle_ocr_native` 0.1.1, 2026-07-29, dot4.xyz (verified), Apache-2.0, Android and iOS, 1 like, 552 downloads in 30 days. It bundles the PP-OCRv6 small detector and recogniser: "The package includes approximately 29 MB of ONNX weights plus recognition configuration and character data." It "runs entirely on device with ONNX Runtime and OpenCV". Android: API 26, "Android currently ships only `arm64-v8a`"; iOS 16, simulator not supported. Its API is one pipeline (`recognize(path)`: "runs PP-OCRv6 detection, crops detected regions, runs recognition"); the README documents no recognition-only call on a crop. It has an "experimental" `PaddleOcrConfig.handwrittenRows()` preset. Repository: 4 commits, 1 star, 1 open issue. Sources: https://pub.dev/packages/paddle_ocr_native and https://github.com/flespark/paddle_ocr_native
  - `flutter_onnxruntime` 1.10.0, 2026-11-29, masic.ai (verified), MIT, Android, iOS, Linux, macOS, web, Windows, 53 likes, about 48 000 downloads in 30 days. A generic runtime: we would load the recognition model and write the pre- and post-processing in Dart. Source: https://pub.dev/packages/flutter_onnxruntime
  - Others seen in the pub.dev search (https://pub.dev/packages?q=ocr+onnx), all small: `image_text_reader` 2.0.1 (2026-08-06, PP-OCRv5, 2 likes), `flutter_paddle_ocr_v5` 0.0.3 (2026-07-02), `paddle_ocr_flutter` 0.0.3 (2026-04-18, Android only), `onnxruntime` 1.4.1 (2024-03-27, not updated for over two years).
- **Why the two plugin routes differ for us:** the measurement (section 5) shows that the recogniser is good on one cell at a time and the full pipeline is not. `paddle_ocr_native` exposes only the full pipeline; the recognition-only route needs `flutter_onnxruntime` (or a change in the plugin).

### 3.6 LiteRT (TensorFlow Lite) with a model of our own

- **Plugin.** `flutter_litert` 4.3.0, published 2026-12-03 (UTC), google.dev, Apache-2.0, Android (minSdk 24), iOS 15.0, desktop and web. It started as a fork of `tflite_flutter`; the `flutter_litert` page says `tflite_flutter` is no longer maintained (`tflite_flutter` 0.12.1, 2025-10-28, tensorflow.org). Native libraries are bundled automatically. Source: https://pub.dev/packages/flutter_litert
- **No ready model found.** Google's list of trained LiteRT models names image classification, object detection, text classification, embeddings and audio; no OCR and no handwritten-digit model. Source: https://developers.google.com/edge/litert/models/trained
- **What it would mean:** training or converting a digit recogniser ourselves, and segmenting digits ourselves. No measurement was possible. It is the route with the most work and the most control (a model that knows only digits, a dot, a dash and "%").

### 3.7 Gemini Nano through ML Kit GenAI (AICore)

- **What it is.** "ML Kit's GenAI APIs harness the power of Gemini Nano to help your apps perform on-device generative AI tasks."; "These APIs are built on top of AICore, an Android system service that manages on-device foundation models"; "GenAI APIs run entirely on-device"; "Functionality remains the same without reliable internet connection". Source: https://developers.google.com/ml-kit/genai
- **Image input.** "Direct model access accepts text or multimodal (image and text) inputs."; status: "This API is offered in beta, and is not subject to any SLA or deprecation policy." Source: https://developers.google.com/ml-kit/genai/prompt/android
- **Requirements.** `com.google.mlkit:genai-prompt:1.0.0-beta4`; "This API requires Android API level 26 or higher."; "ML Kit GenAI APIs rely on the Android AICore app to access Gemini Nano."; "This API is not supported on devices with an unlocked bootloader."; "AICore enforces an inference quota per app." Source: https://developers.google.com/ml-kit/genai/prompt/android/get-started
- **Devices.** "Direct model access and agentic workflows are supported on the following devices:", grouped by Gemini Nano 2, 3 and 4. The fetch tool summarised the lists instead of quoting them: Nano 3 includes the Google Pixel 9 series, Nano 4 the Pixel 10 and 11 series and Samsung Galaxy S25/S26. "Model availability and version may vary depending on the device's RAM configuration, OS version, and AICore update status." Source: https://developers.google.com/ml-kit/genai. The exact list must be read on the page.
- **Android's own page.** "Gemini Nano lets you deliver rich generative AI experiences without needing a network connection or sending data to the cloud."; "it has on-device constraints such as token limits, device hardware limitations, and model capability boundaries". Source: https://developer.android.com/ai/gemini-nano
- **Flutter plugin.** `google_mlkit_genai_prompt` 0.4.2, 2026-11-10, flutter-ml.dev, MIT, 0 likes. README: "This feature is still in Alpha"; Android only; the summary of the README says `runInference` and `runInferenceStreaming` are work-in-progress on Android and return a platform error. Source: https://pub.dev/packages/google_mlkit_genai_prompt. Other wrappers exist (`flutter_gemini_nano` 2.0.0, `gemini_nano_android` 1.3.0, seen in https://pub.dev/packages?q=gemini+nano); not examined.
- **Consequences.** It cannot be the only engine: most phones are not on the list, a Genymotion device will not have it, and nothing was found about emulators. It could be an optional second reader on phones that have it.

### 3.8 Open multimodal models shipped by the application

- **Plugin.** `flutter_edge_ai` 2.8.0, 2026-11-28, sashadenisov.dev, MIT (it replaces `flutter_gemma`, marked discontinued). Runtimes: LiteRT-LM, MediaPipe, llama.cpp, ONNX Runtime. Android minSdk 30 for LiteRT-backed features, arm64-v8a only. Source: https://pub.dev/packages/flutter_edge_ai
- **Sizes of the models with vision.** Gemma 4 E2B 2.6 GB, Gemma 4 E4B 3.7 GB, Gemma3n 3.1 to 4.9 GB, FastVLM 0.5B 1.2 GB, Qwen2-VL 2B 1.8 GB, SmolVLM2 500M 0.36 GB, LLaVA-OneVision 0.5B 0.83 GB. Source: https://flutteredge.ai/docs/models
- **Licence of Gemma.** "Gemma Terms of Use", custom terms with a prohibited use policy; "For Gemma 4 terms, see the Gemma 4 license" (not read). Source: https://gemma.ai/resources/terms/
- **Consequences.** A download of hundreds of megabytes to several gigabytes for one feature; device memory requirements not stated on the pages read. Not measured.

### 3.9 Apple Vision, for the iOS port

- **On-device.** "In all cases, all of Vision's processing happens on the user's device to enhance performance and user privacy." Source: https://developer.apple.com/tutorials/data/documentation/vision/recognizing-text-in-images.json
- **Two paths.** "The accurate path uses a neural network to find text in terms of strings and lines"; "VNRecognizeTextRequest uses the accurate path by default."
- **Handwriting: no statement found** in that article or in the WWDC 2025 session below.
- **Tables.** A newer request recognises document structure: "A table is composed of a 2D array of cells. These cells can be accessed by rows or columns."; "With the ability to recognize text in 26 languages"; "times and dates are detected as calendar events". Source: https://developer.apple.com/videos/play/wwdc2025/272/ (the minimum iOS version was not in the transcript).
- **A caution from Apple's forum:** a developer reports that recognition of single letters got worse between two revisions of the request and pinned the older one. Source: https://developer.apple.com/forums/thread/707594. Behaviour can change with the iOS version.
- **Flutter.** `apple_vision_recognize_text` 0.1.0 (2026-07-25, unverified uploader, iOS and macOS, 8 likes); wrappers that use Vision on iOS and ML Kit on Android: `text_sight` 1.0.1 (2026-11-19), `flutter_native_ocr` 0.1.0 (2025-06-10), `vision_text_recognition` 1.0.2 (2025-05-30). All small. ML Kit and the PaddleOCR route both run on iOS as well, so Apple Vision is an option for the port, not a need.

## 4. The pipeline around the engine

| Step | Published approach or library | Source | Tried here |
|---|---|---|---|
| Edges of the sheet, perspective | ML Kit Document Scanner (needs Play Services, has its own screen); or four corners + a perspective warp in OpenCV | "To find this transformation matrix, you need 4 points on the input image and corresponding points on the output image." then `cv.getPerspectiveTransform`, `cv.warpPerspective` (https://raw.githubusercontent.com/opencv/opencv/4.x/doc/py_tutorials/py_imgproc/py_geometric_transformations/py_geometric_transformations.markdown) | The table was rectified this way on 6 of 6 photos. The whole sheet was not. |
| OpenCV from Flutter | `opencv_dart` 2.3.3, 2026-11-24, rainyl.dev, Apache-2.0, Android (x86_64, arm64-v8a, armeabi-v7a) and iOS; `core`, `imgproc`, `imgcodecs` included by default | https://pub.dev/packages/opencv_dart | No |
| Rotation | ML Kit Document Scanner: "Automatic rotation detection to show documents upright."; or try the four rotations and keep the one where text boxes are wider than tall | https://developers.google.com/ml-kit/vision/doc-scanner | 6 of 6 with the second method |
| Table and cells (ruled table) | Extract horizontal and vertical lines with morphology, then intersect | "Extract horizontal and vertical lines by using morphological operations" (https://raw.githubusercontent.com/opencv/opencv/4.x/doc/tutorials/imgproc/morph_lines_detection/morph_lines_detection.md) | 6 of 6 grids |
| Table and cells (learned) | PP-StructureV3 has a "table structure recognition module" and a "table cell detection module", with "dedicated weights for wired and wireless tables"; "Due to the large size of the default model in the pipeline, the inference speed may be slow." Table Transformer (PubTables-1M). Apple: `RecognizeDocumentsRequest` | https://www.paddleocr.ai/latest/en/version3.x/pipeline_usage/PP-StructureV3.html ; https://arxiv.org/abs/2110.00061 ; https://developer.apple.com/videos/play/wwdc2025/272/ | No. Nothing says these run on a phone. |
| Tick boxes | Contours or line morphology to find near-square outlines, then the share of ink inside. `boxdetect` (Python, MIT) "allows you to easily detect rectangular shapes like character or checkbox boxes on scanned forms" and gives a "simple estimation of the state (checked/unchecked)" from a pixel ratio | https://github.com/karolzak/boxdetect | 14 of 14 boxes found on 6 of 6 photos; the ticked/unticked decision could not be tested (no unticked box in the sample) |
| Pairing labels with values, form unknown | The research name is form understanding: "text detection, optical character recognition", "spatial layout analysis, and entity labeling/linking" (FUNSD, "199 real, fully annotated, scanned forms") | https://arxiv.org/abs/1905.13538 | Only a geometric rule: the value is the handwriting on the same line, to the right of a printed label. It found the battery voltage on 5 of 6 photos. |
| Dates | ML Kit Entity Extraction lists "Date-Time" among its entities (page silent on model size and download); Dart `intl` `DateFormat`: `parseLoose` accepts "some variations from the strict format", `yMd` "varies by locale"; Apple: "times and dates are detected as calendar events" | https://developers.google.com/ml-kit/language/entity-extraction ; https://pub.dev/documentation/intl/latest/intl/DateFormat-class.html | No. See the measurement: the slash is often read as a "1". |
| Decimal points and commas | No library found. It is a rule of ours on the recognised string. | - | Accepting a dash between digits as a decimal mark turns 28 of 36 into 30 of 36. |

**Two things the literature search did not give:** a peer-reviewed reference for tick-box detection (only libraries and tutorials were found), and any published, phone-sized solution for pairing labels and handwritten values on an unknown form.

## 5. Measurements made on this machine

### 5.1 What was run

- **Machine:** Linux x86_64, 32 threads, CPU only. Python 3.14.10, Tesseract 5.5.4 (English data only), ImageMagick. Nothing was installed system-wide.
- **Installed in a virtual environment inside the scratch folder:** `rapidocr` 3.10.0 (PaddleOCR models exported to ONNX, by RapidAI), `onnxruntime` 1.32.0, `opencv-python-headless` 5.1.0.95, `numpy` 2.5.5.
- **Models:** downloaded by RapidOCR from `https://www.modelscope.cn/models/RapidAI/RapidOCR/resolve/v3.10.0/onnx/...` into `$S/downloads/rapidocr_models/`. Only downloads; no image left the machine.
- **Reference:** `docs/step-2/scans-reference-readings.json` (36 millivolt readings, 29 written calculated values, 7 blank cells, 6 dates, 6 battery voltages).

### 5.2 Commands

```bash
S=/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/2fb1a8c5-b959-4554-b65a-296d14d353e1/scratchpad/step5/import
R=/home/arnaud/Code/universal-ccr-checklist/docs/step-2/scans-reference-readings.json
cd $S
# environment
uv venv $S/venv
uv pip install --python $S/venv/bin/python numpy pillow opencv-python-headless onnxruntime rapidocr
# photos: upright, full resolution and 1800 px
cd /home/arnaud/Code/universal-ccr-checklist/input_data/scanned_checklists
for f in *.jpg; do b=${f%.jpg}
  magick "jpeg:$f" -auto-orient -strip -rotate -90 "$S/img/$b.full.png"
  magick "$S/img/$b.full.png" -resize 1800x1800 "$S/img/$b.small.png"; done
cd $S
# 1. full page, default models (PP-OCRv6 small): gives the header words used to seed the grid search
for f in img/*.full.png; do b=$(basename $f .full.png)
  venv/bin/python -I scripts/run_rapidocr.py $f out/$b.rapid_v6small.json 'Global.log_level="warning"'; done
# 2. grid of the worksheet, rectified table and 72 cell crops
for f in img/*.full.png; do b=$(basename $f .full.png)
  venv/bin/python -I scripts/find_cells2.py $f out/$b.rapid_v6small.json cells2 debug2/$b.grid.png; done
# 3. PaddleOCR models on cells, tables and pages (arguments: detector version/size/language, recogniser version/size/language)
P="venv/bin/python -I scripts/bench_rapid2.py"
$P rapid_v6tiny      $S PP-OCRv6 tiny   ch PP-OCRv6 tiny   ch
$P rapid_v6small     $S PP-OCRv6 small  ch PP-OCRv6 small  ch
$P rapid_v6medium    $S PP-OCRv6 medium ch PP-OCRv6 medium ch
$P rapid_v5mobile    $S PP-OCRv5 mobile ch PP-OCRv5 mobile ch
$P rapid_v5mobile_en $S PP-OCRv5 mobile ch PP-OCRv5 mobile en
$P rapid_v5server    $S PP-OCRv5 server ch PP-OCRv5 server ch
# 4. Tesseract on the same cells and pages
venv/bin/python -I scripts/bench_tess.py $S
# 5. scores
venv/bin/python -I scripts/score.py $R $S                      # tables below (copy in out/score_tables.md)
venv/bin/python -I scripts/score.py $R $S --detail "rapid_v6small / cell crop, recognition only"
venv/bin/python -I scripts/confidence.py $R $S rapid_v6small
# 6. orientation and tick boxes
venv/bin/python -I scripts/rotation_test2.py $S
venv/bin/python -I scripts/find_boxes.py $S
```

`scripts/bench_rapid.py` and `scripts/find_cells.py` are earlier, faulty versions (the first one silently switched detection off after the first cell); their output in `res/`, `cells/` and `debug/` must be ignored. The valid outputs are in `res2/`, `cells2/` and `debug2/`.

### 5.3 The worksheet values

Each cell is "exact / lenient". Exact: the recognised string equals the reference after removing spaces. Lenient: also accepts a dash, comma or colon between two digits as the decimal mark, and drops "%" and stray characters at both ends.

| Engine, model, input | mV in air (18) | mV in oxygen (18) | **mV both (36)** | Written calculated values (29) | Digits right, mark ignored (65) | Blank cells left blank (7) |
|---|---|---|---|---|---|---|
| PP-OCRv6 small, one cell, recognition only | 15 / 17 | 13 / 13 | **28 / 30** | 25 / 26 | 57 | 7 |
| PP-OCRv6 medium, one cell, recognition only | 14 / 16 | 14 / 14 | **28 / 30** | 25 / 27 | 58 | 4 |
| PP-OCRv5 mobile English, one cell, recognition only | 15 / 15 | 13 / 13 | **28 / 28** | 24 / 25 | 56 | 7 |
| PP-OCRv5 server, one cell, recognition only | 15 / 15 | 12 / 12 | 27 / 27 | 22 / 24 | 52 | 7 |
| PP-OCRv6 tiny, one cell, recognition only | 12 / 13 | 11 / 11 | 23 / 24 | 22 / 24 | 50 | 7 |
| PP-OCRv5 mobile (Chinese + English), one cell, recognition only | 12 / 12 | 9 / 9 | 21 / 21 | 18 / 19 | 45 | 7 |
| PP-OCRv6 small, whole rectified table, engine finds the text | 12 / 14 | 5 / 5 | 17 / 19 | 10 / 10 | 31 | 7 |
| PP-OCRv5 server, whole rectified table | 12 / 12 | 1 / 1 | 13 / 13 | 8 / 8 | 21 | 7 |
| PP-OCRv6 tiny, whole rectified table | 9 / 9 | 1 / 1 | 10 / 10 | 9 / 10 | 20 | 7 |
| PP-OCRv6 medium, whole rectified table | 6 / 8 | 3 / 3 | 9 / 11 | 2 / 2 | 13 | 7 |
| PP-OCRv5 mobile English, whole rectified table | 5 / 6 | 2 / 2 | 7 / 8 | 3 / 3 | 26 | 7 |
| Tesseract `--psm 8`, digits only, cell interior binarised | 3 / 4 | 1 / 1 | 4 / 5 | 1 / 1 | 6 | 7 |
| Tesseract `--psm 7`, digits only, cell interior binarised | 2 / 3 | 0 / 0 | 2 / 3 | 0 / 0 | 3 | 7 |
| Tesseract, any mode, same padded crop as the others | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 | 0 to 7 |

- **Asking the engine to detect text inside a single cell crop does not work** (0 to 1 of 36 for five of the six models, 17 of 36 for PP-OCRv5 server): the detector finds nothing in so small an image. Recognition only is the right mode for a crop.
- **The medium model invents text in 3 of the 7 blank cells;** the small one leaves all 7 blank.
- **The nine cells PP-OCRv6 small gets wrong** (reference → read): 12.0 → "1200"; 52.8 → "3-2.8"; 51.9 → "51.4"; 59.52 → "54.52"; 0.91 → "0.01"; 51.7 → "5-1.7"; 0.88 → "1.0.88"; 52.3 → "52.8" (the overwritten value); 52.7 → "52.号". Four of them are the confusions the step 2 readers already hesitated on (4 or 9, 3 or 8, a missing decimal mark, the stray dot). Four have a shape a number cannot have (two decimal marks, or a foreign character), so a rule can reject them without knowing the right value; the other five look like valid numbers.
- **Time, on this desktop CPU, not a phone:** 72 cells in 13.5 s (tiny), 22.5 s (small), 60 s (medium), including a second, useless detection pass per cell; six full pages in 4.4 s, 7.5 s and 22 s.

### 5.4 Date and battery voltage, from the full page

The script takes the handwriting on the same line as the printed word "Date" and as the printed "(>1.25V)".

| Engine, model | Date exact as written (6) | Battery voltage right (6) |
|---|---|---|
| PP-OCRv6 medium | 4 | 5 |
| PP-OCRv6 small | 3 | 5 |
| PP-OCRv5 mobile English | 3 (5 with the right digits) | 1 |
| PP-OCRv5 mobile | 2 | 4 |
| PP-OCRv6 tiny | 1 | 4 |
| PP-OCRv5 server | 0 | 2 |
| Tesseract `--psm 3` and `--psm 11` | 0 | 0 |

- **The two ISO dates are read by PP-OCRv6 small and medium and by both PP-OCRv5 mobile models; the slashed dates mostly are not.** The slash is read as a "1": "24/01/26" → "24101/26", "27/02/2026" → "2710212026". The digits themselves are right in those strings.
- **The battery voltage in the margin is found and read on 5 of 6 photos** by PP-OCRv6 small and medium ("1.64V", "(1.64V)", "1.59V"...). The sixth is read "(.65V)" by the small model and not found by the medium one on another sheet.
- **Printed text is read well.** On the sheet whose full output was inspected (2026-01-24), the 14 printed steps came out without a visible error, misspelling of the form included ("coloumn"). This was not scored on the other five.

### 5.5 Can the engine say when it is unsure?

PP-OCRv6 small, one cell at a time, 65 filled cells, lenient scoring (56 right, 9 wrong):

| Rule | Wrong readings flagged | Right readings flagged |
|---|---|---|
| confidence < 0.90 | 3 of 9 | 5 of 56 |
| confidence < 0.95 | 7 of 9 | 10 of 56 |
| confidence < 0.98 | 9 of 9 | 15 of 56 |

Two of the wrong readings have a confidence of 0.969 ("1200" and "5-1.7"). The medium model is worse on this: "1200" at 0.998. The confidence helps to order the review; it does not replace it.

### 5.6 Locating things without machine learning

- **Worksheet grid: 6 of 6.** Morphological line extraction, the outline of the grid as four corners, a perspective warp, then five horizontal and five vertical lines. On one photo the right border was lost by the warp and replaced by the edge of the outline. The search was seeded with the position of the printed words "MV" and "Actual" found by the OCR: that part knows this form. A version for unknown forms would have to start from any grid of lines; not tried.
- **Tick boxes: 14 of 14 on 6 of 6 photos.** Twenty square outlines are found per sheet: the 14 boxes and 6 letters of the logo at the bottom. Keeping the outlines that have a printed line just to their right leaves exactly the 14 boxes on every sheet. Checked by eye on one sheet, by count on the others.
- **Is a box ticked: not measurable.** The share of ink inside the 84 ticked boxes goes from 0.05 to 0.30 (median about 0.15). There is no unticked box in the sample to compare with, and the lowest values (0.05, 0.07) are ticks that are mostly outside their box, as step 2 observed.
- **Orientation: 6 of 6.** The engine reads the sheet in two of the four rotations (upright, and the one where it rotates tall boxes itself); keeping the rotation where confident text boxes are wider than tall gives the upright one every time.

### 5.7 What these numbers do not say

- **Not a phone.** Same models, but desktop ONNX Runtime 1.32.0 and RapidOCR's pre-processing. A Flutter plugin has its own (`paddle_ocr_native`: ONNX Runtime 1.21.1 on Android).
- **Not a camera preview.** The photos are 4624 × 3472 originals read from disk.
- **Six sheets, one hand.** 36 readings. One error is 2.8 points. The ranking of the three models at 28 of 36 means nothing.
- **Tuning on the test set.** The crop margins and thresholds were chosen while looking at these six photos.
- **No other form.** Blanks inside sentences (O2ptima) and two tables (FX CCR) were not tried.

## 6. How to measure the candidates that could not be measured here

### 6.1 On this machine, with what is installed

| Candidate | Possible here | Why |
|---|---|---|
| PaddleOCR models on ONNX Runtime | Done (section 5) | pip install in a virtual environment |
| Tesseract | Done (section 5) | already installed |
| A digits-only decoder on the PP-OCR recogniser | Possible, not done | Restrict the output alphabet to digits, ".", "-", "%", "V", "/" before decoding. It would remove readings such as "52.号". Number: the same 36 readings. |
| A recogniser fine-tuned on handwritten digits | Possible but long, not done | Needs training data and PaddlePaddle; nothing installed. |
| ML Kit, Document Scanner, Gemini Nano | No | Android libraries; ML Kit's terms forbid extracting the models |
| Apple Vision | No | Needs macOS or iOS |

### 6.2 On an Android device: one throwaway harness for all engines

A minimal Flutter application, thrown away afterwards, with one screen and an integration test:

1. The six photos (and the 72 cell crops and six rectified tables produced here) are pushed to the device as files with `adb push`. No camera is involved at this stage, so the engine is measured alone.
2. For each engine, the application runs the recognition on each image and writes one JSON file per image in the same format as `$S/res2/*.json` (text, box, confidence).
3. The files are pulled with `adb pull` and scored with `$S/scripts/score.py`, unchanged.

The number per engine is the same as in section 5.3: share of the 36 millivolt readings read exactly, on cell crops and on the whole table, plus dates and battery voltages out of 6.

| Candidate | Device needed | What to check first |
|---|---|---|
| ML Kit Text Recognition v2, bundled (`google_mlkit_text_recognition` 1.0.3) | Any Android device. Whether it runs without Google Play Services is not stated in the documentation: running it on a generic Genymotion image answers that. | The ABI of the Genymotion device (`adb shell getprop ro.product.cpu.abilist`) against the ABIs the library ships |
| ML Kit, unbundled | The local device with Play Services (`universal-ccr-dev-device`) | Model download on first use ("Requests you make before the download has completed produce no results.") |
| PP-OCR recognition through `flutter_onnxruntime` 1.10.0 | Any Android device | Same ABI check. Expected to reproduce section 5 within a reading or two; a larger gap means the Dart pre-processing differs. |
| `paddle_ocr_native` 0.1.1 | An arm64 device ("ships only `arm64-v8a`") | Whether the Genymotion devices of the project are arm64. If not, this plugin cannot be tested on them. |
| ML Kit Document Scanner | The local device with Play Services | It is a screen, so it is driven by hand or by a UI test; the output JPEG is then fed to the harness. Number: readings out of 36 on its output against the same on our own rectification. |
| Gemini Nano Prompt API | A physical phone of the supported list, locked bootloader | `checkStatus()`: AVAILABLE, DOWNLOADABLE or UNAVAILABLE. Prompt: the cell crop or the table image and "transcribe the digits". Number: the same 36. Not possible on Genymotion as far as the documentation says. |

### 6.3 The camera path, with Genymotion media injection

REQUIREMENTS.md asks that "The OCR is tested with the media injection of Genymotion".

- **What the documentation says.** A widget can use "host webcams, microphones, videos, images or audio files as the device camera and audio input source" (Desktop, from version 3.3.0, paid licence); on Desktop the file is selected as the "front and/or back Camera input", with resize profiles Crop, Keep aspect and Resize. On SaaS the page describes choosing "Custom media" and dropping a file. Source: https://docs.genymotion.com/features/media_injection/
- **What it does not say.** No command line or API (gmsaas, gmtool, adb, Genymotion Shell, HTTP) is mentioned on that page for media injection, and no resolution. A support article found by the search says the Desktop camera resolution is fixed at 1280 × 720 (https://support.genymotion.com/hc/en-us/articles/360008603577-How-can-I-change-the-camera-resolution, seen in search results only, not read).
- **Why the resolution matters.** If the sheet's long side has to fit in 1280 pixels, a worksheet row becomes 21 to 24 pixels high instead of 76 to 88, and the digits are smaller than that. ML Kit's guideline is "at least 16x16 pixels" per character, so the digits would be near that limit. A cheap check on this machine before any device work: reduce the six photos to 1280 pixels on the long side and re-run section 5 (not done).
- **Experiment.** In the throwaway application, add a capture screen (camera plugin), inject each of the six photos as the back camera, capture, and run the same scoring. Number: readings out of 36 through the camera against the same from the file. The difference is the cost of the capture path.

## 7. If handwriting recognition is not good enough: options

Stated as options, not decisions. They combine.

1. **Locate, do not read.** The import finds the fields (ticks, table cells, margin values, date) and shows the crop of the photo next to an empty input for each one. The diver types what is in the crop. Locating worked on 6 of 6 photos here; reading is where the errors are.
2. **Read, and always show the crop.** Every pre-filled value is displayed with its piece of the photo beside it, so a wrong reading is seen at a glance. This is the review screen of REQUIREMENTS.md, made visual.
3. **Pre-fill only what passes a check.** A value is pre-filled when it has the shape of a number, a confidence above a threshold, and, where the calculated column is written, agrees with it. The others are left empty with their crop. Section 5.5 gives the trade-off; step 2 already says the arithmetic check is strong for the readings in air and weak for those in oxygen.
4. **Printed text only.** The engine reads the printed labels (done well by every PaddleOCR model here) to recognise which checklist the sheet is and which steps it has; all handwritten values are typed. The import then saves the diver the ticks and the structure, not the numbers.
5. **Known forms first.** For the forms the application ships, the position of each field is known from the template, which removes the pairing problem; an unknown form falls back to option 1 or 4. This narrows the stated goal ("not to recognize a specific checklist") and would need Arnaud's agreement.
6. **Two readers.** Two engines read each cell (for example PP-OCR and ML Kit, or two PP-OCR models); a value is pre-filled only when they agree. On this sample the three best models do not make exactly the same mistakes, but in four cells at least two of them give the same wrong string ("1200", "3-2.8", "5-1.7", "51.4"), and two of those look like numbers. Agreement is not proof, as step 2 found for the large models. The lists come from `scripts/confidence.py` run on `rapid_v6small`, `rapid_v6medium` and `rapid_v5mobile_en`.
7. **A second, larger reader where the phone has one.** Gemini Nano on the phones that have it, as an extra opinion. Never the only path.
8. **Handwriting on the screen.** ML Kit Digital Ink, to correct a value with a finger. An input method, not an import.

## 8. Recommendation (not a decision)

**Prototype two candidates in the same throwaway harness, in this order.**

1. **PaddleOCR recognition model (PP-OCRv6 small, or PP-OCRv5 mobile English at 7.9 MB) run through `flutter_onnxruntime`, on cells that we locate ourselves with OpenCV (`opencv_dart`).**
   - It is the only candidate with a number: 28 of 36 exact, 30 of 36 lenient, 5 of 6 battery voltages.
   - Fully offline, no Google Play Services, runs on a generic Genymotion image in principle, Apache 2.0 models, iOS possible (iOS 16).
   - Its weakness is known and is ours to solve: it must be given one field at a time.
   - Cost: about 20 to 30 MB of models plus the runtime, and pre- and post-processing written in Dart.
2. **ML Kit Text Recognition v2, bundled, through `google_mlkit_text_recognition`.**
   - The smallest (about 4 MB per architecture) and by far the most used plugin, Android and iOS.
   - Unknown on handwriting: no claim in its documentation, no measurement possible here. One afternoon on a device settles it.
   - If it reads printed labels and boxes well, it may still be the right tool for the printed part even if it loses on digits.

**Not recommended for a first prototype:** Tesseract (measured, and its own FAQ); Gemini Nano (device list, plugin not functional for images); shipping a multimodal model (gigabytes); a model of our own on LiteRT (no model exists yet). The ML Kit Document Scanner is worth a separate, small test for the capture step, knowing it requires Google Play Services and has no iOS side in the flutter-ml plugin.

**Whatever the engine, the plan should assume** that locating the fields is our code, that a share of the values will be wrong or missing (here 6 to 8 readings in 36), and that the review screen shows the photo crop beside each value.

## 9. Not found

- **ML Kit Text Recognition v2 and handwriting.** No statement either way in https://developers.google.com/ml-kit/vision/text-recognition/v2 or its Android page. One web search for an official statement or an issue returned nothing relevant.
- **Bundled ML Kit without Google Play Services.** https://developers.google.com/ml-kit/tips/installation-paths and the Android page do not say whether the bundled library needs Play Services at run time.
- **ML Kit on emulators and x86_64.** https://developers.google.com/ml-kit/known-issues mentions no Android emulator issue; the ABIs shipped were not found.
- **Apple Vision and handwriting.** No statement in the article or the WWDC 2025 session read. The minimum iOS version of `RecognizeDocumentsRequest` was not in the transcript.
- **AICore or Gemini Nano on an emulator.** No official statement; an unanswered question on Google's forum (https://discuss.ai.google.dev/t/is-there-any-official-emulator-simulator-workflow-for-gemini-nano-aicore-prompt-api-testing-on-android/147148, seen in search results only).
- **The verbatim list of devices supporting the Prompt API.** The fetch tool only summarised it.
- **A command line for Genymotion media injection,** and the resolution of the injected camera on SaaS.
- **Whether Genymotion Cloud devices have Google Play Services.** The documentation says "Google Apps (Gmail, Drive, Calendar...) and Google Play services are not included in Genymotion virtual devices by default." (https://docs.genymotion.com/features/opengapps/) and describes an Open GApps installation for Desktop, SaaS and PaaS, with "We assume no liability whatsoever resulting from the download, install and use of Google Play Services".
- **Size of ONNX Runtime in an Android application.** https://onnxruntime.ai/docs/install/ only says "If the pre-built package is too large, you can create a custom build." Its licence was not confirmed today (two GitHub URLs returned 404).
- **PP-OCRv6 model sizes in megabytes** in an official page; the sizes given are those of the downloaded ONNX files.
- **A peer-reviewed source for tick-box detection;** only libraries and tutorials.
- **A phone-sized, published method for pairing labels and handwritten values on an unknown form.**
- **Open issues of `google_ml_kit_flutter`:** the page showed zero open issues, which needs a manual check.
- **The Gemma 4 licence** and the device memory needed by the multimodal models.
- **The advisor review of this work was not available** (rate limit), so this file has had no second reading.

## 10. Questions for Arnaud

1. **Unticked boxes.** All 84 boxes of the six sheets are ticked, so whether the import can tell a ticked box from an empty one cannot be measured. Can you provide photos of sheets with some boxes left empty (real ones, or copies filled for the test and marked as test material)?
2. **Other forms and other writing.** The measurement covers one form and one hand. Can you fill by hand, as test material, one printed copy of another template (for example one with blanks inside sentences and one with two tables), and one sheet with a comma as decimal mark? Without them the plan can only claim the Sidewinder sheet.
3. **Google Play Services on the diver's phone.** The ML Kit Document Scanner and the small ("unbundled") ML Kit models only work with Google Play Services. Is an import that needs Play Services acceptable, or must the import work on a phone without them (the APK on GitHub)?
4. **Application size.** The measured candidate adds about 20 to 30 MB of models, plus its runtime; the more accurate tier adds about 140 MB. Is there a size limit for the application?
5. **Where the photo comes from.** Will the diver take the photo inside the application (with guidance: one sheet, plain surface), pick an existing photo from the gallery, or both? The six photos were taken outside the application.
6. **Which mistake is worse on the review screen:** a pre-filled value that is wrong but plausible (51.4 instead of 51.9), or an empty field the diver has to type? The answer decides whether uncertain readings are pre-filled or left blank.
7. **Narrowing the goal.** If reading an unknown form proves out of reach, is it acceptable that the import knows the layout of the shipped forms and only locates fields (without reading them) on the others?
8. **Media injection in automated tests.** The documentation read describes the media injection widget only. Is there a supported way to inject an image as the back camera from a script (gmsaas, gmtool, an HTTP API), on Cloud and on Desktop, and at what camera resolution?
9. **Genymotion device architecture.** Are the project's Genymotion devices (the Android 16 cloud recipe and the local `universal-ccr-dev-device`) arm64 or x86_64? One plugin ships arm64 only.
10. **A phone for Gemini Nano.** Do you have a phone on Google's list of devices supporting the ML Kit Prompt API (https://developers.google.com/ml-kit/genai), in case we want to measure it as an optional second reader?
11. **Metrics sent by ML Kit.** ML Kit's terms say its APIs "send metrics about the performance and utilization of the APIs in your app to Google", although images stay on the device. Is that acceptable for an application described as offline first?
