# LowKey

LowKey is a menu bar dictation app for Apple Silicon Macs running macOS 26 or later. WhisperKit transcribes English on your Mac. Captured audio stays in memory.

## Build and run

Open `LowKey.xcodeproj` in Xcode 26 or later, select the **LowKey** scheme and **My Mac**, then choose **Product → Run**. Xcode resolves the pinned WhisperKit dependency and signs the build to run locally. Use **Product → Test** to run `LowKeyTests`.

The command-line workflow is also available. With Swift 6.2 or later and a macOS 26 or later SDK, `make run` builds and opens `build/LowKey.app`. Use `make app` to build the bundle or `make test` to run the tests.

1. Click the waveform in the menu bar, open **Settings…**, and select **Setup**. Choose **Low**, **Medium**, or **High** accuracy. High is the default. Select **Download & Use** if prompted. The info button identifies the speech model for the selected level.
2. In **Setup**, enable **Microphone** and **Accessibility**. When either permission is missing, the menu bar waveform shows a warning. Choose **Grant Permissions…** from its menu to open Setup directly. If macOS asks you to reopen the app, open the same bundle again.
3. Focus a text field and hold **Right Option** while speaking. Release to insert the transcript, or press **Esc** to cancel. In **Settings → Dictation**, you can choose **Tap to toggle**, switch the key to **Fn / Globe**, or turn off the live transcript. If macOS assigns its own action to the Globe key, choose **Do Nothing** for it in Keyboard settings.

To open LowKey in the menu bar whenever you sign in, turn on **Start at Login** in **Settings → Setup**.

## Writing profiles

In **Settings → Dictation**, choose how to clean up text. **Apple Intelligence** applies your writing profile on your Mac. **Basic** removes filler words and formats spoken lists. **Off** inserts the recognized words directly. When Apple Intelligence is unavailable, LowKey uses Basic cleanup.

Click the waveform in the menu bar and choose a **Writing Profile**. A checkmark shows the current selection. **Automatic** picks a profile from the app in focus when you start speaking. Choosing a named profile uses it in every app.

| Profile | Use it for |
| --- | --- |
| Writing | Documents and email with complete sentences and paragraph breaks |
| Conversation | Messages that keep your conversational tone |
| Coding | Commands, paths, and case-sensitive names |
| AI Prompts | Questions and requests with constraints or examples |
| Everyday | Quick notes with light punctuation, including apps Automatic doesn’t recognize |

Press **Control + Shift + Space** in any app to cycle profiles. The recording pill shows the new profile’s icon and name. Each dictation uses the profile that was selected when recording began.

In **Settings → Advanced**, select a profile to edit its instructions, then choose **Save Changes**. **Restore Default** lets you review the built-in instructions before saving. Previous custom prompts and app hints carry over to their matching profiles.

Built-in profiles clean up the wording first, then format the result. LowKey adds bullets directly when you dictate numbered items. Custom profiles receive the original transcript in one pass. When writing a custom prompt, give it one clear task and use short, direct instructions. [Apple’s on-device prompting guide](https://developer.apple.com/documentation/foundationmodels/prompting-an-on-device-foundation-model)

Use **Insert detail** below the instructions to add the app name, window title, or app bundle ID at the cursor. For example, **Window Title** inserts `{WINDOW_TITLE}`. When you start dictating with the saved profile, LowKey fills in `{APP_NAME}`, `{WINDOW_TITLE}`, and `{APP_BUNDLE_ID}` with quoted values from the app in focus. Missing values become `"Unavailable"`.

LowKey checks the original text field before pasting. In VS Code and the ChatGPT desktop app, it can also verify the focused window and its title when macOS supplies no focused control. LowKey restores the previous clipboard after a paste if it still owns it. If focus has moved or there is no supported destination, it leaves the transcript on the clipboard. The recording bubble shows a message when LowKey captures too little audio or detects no speech.

## Roadmap

[The PRD](docs/PRD.md) describes planned custom vocabulary, snippets, and history.
