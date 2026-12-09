# LowKey

LowKey is a menu bar dictation app for Apple Silicon Macs running macOS 26 or later. WhisperKit transcribes English on your Mac. Captured audio stays in memory.

## Build and run

Open `LowKey.xcodeproj` in Xcode 26 or later, select the **LowKey** scheme and **My Mac**, then choose **Product → Run**. Xcode resolves the pinned WhisperKit dependency and signs the build to run locally. Use **Product → Test** to run `LowKeyTests`.

The command-line workflow is also available. With Swift 6.2 or later and a macOS 26 or later SDK, `make run` builds and opens `build/LowKey.app`. Use `make app` to build the bundle or `make test` to run the tests.

1. Click the waveform in the menu bar and open **Settings…**. Choose **Base English** for the fastest option, **Small English** for better accuracy at a small download size, or **Distil Large v3** for the largest model. Choose **Download & Use** to install the selected model and tokenizer in `~/Library/Application Support/LowKey`. A Distil Large v3 installation from the previous version remains available.
2. Enable Microphone and Accessibility for LowKey from the popover. If macOS asks you to reopen the app, open the same bundle again.
3. Focus a text field and hold **Right Option** while speaking. The bubble shows a rolling preview as words are recognized. Release to transcribe the full recording, clean it up, and insert it. Press **Esc** to cancel. In **Tap to toggle** mode, a short tap starts recording and the next short tap finishes it.
4. Settings also offers **Fn / Globe** and a switch for the live transcript. If macOS assigns its own action to the Globe key, choose **Do Nothing** for it in Keyboard settings to use it for dictation.

In **Settings → Transcript cleanup**, choose **Apple Intelligence** for on-device, app-aware edits, **Basic** for filler removal and explicit list formatting, or **Off** to insert the recognized transcript. Apple Intelligence mode uses Basic cleanup when the system model is unavailable. **Advanced…** lets you edit the main prompt and hints for ChatGPT, technical apps, messages, documents, and other apps. Saved changes apply to the next dictation. **Restore Default** resets the selected template.

Both the main prompt and app hints support `{APP_NAME}`, `{WINDOW_TITLE}`, and `{APP_BUNDLE_ID}`. LowKey fills them with quoted values from the app in focus when dictation starts. Missing values become `"Unavailable"`. To include the window title in the cleanup prompt, add `{WINDOW_TITLE}` to a template.

LowKey checks the original text field before pasting. In VS Code and the ChatGPT desktop app, it can also verify the focused window and its title when macOS supplies no focused control. LowKey restores the previous clipboard after a paste if it still owns it. If focus has moved or there is no supported destination, it leaves the transcript on the clipboard. The recording bubble shows a message when LowKey captures too little audio or detects no speech.

## Roadmap

[The PRD](docs/PRD.md) describes planned custom vocabulary, snippets, and history.
