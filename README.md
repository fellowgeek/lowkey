# LowKey

**Think out loud.**

Speak a quick reply, catch a stray idea, or talk through a first draft. LowKey turns spoken English into text at your cursor.

Apple silicon · macOS 26 or later

<p align="center">
  <img src="www/assets/oil-pool.webp" width="560" alt="A reflective black oil pool, from LowKey’s website">
</p>

## Quick start

**[Download for Mac](https://github.com/fellowgeek/lowkey/releases/latest/download/lowkey.dmg)**

**Homebrew**

```sh
brew install --cask fellowgeek/tap/lowkey
```

You can also [build LowKey from source](#build-from-source).

## How it works

1. **Hold Right Option** with your cursor where you want to write.
2. **Speak naturally.** The floating pill can show your transcript as you go.
3. **Release to write.** LowKey inserts the text into the app you’re using.

## Set up LowKey

1. Open **Settings…** from the waveform menu. In **Setup**, the first tab, choose **Low**, **Medium**, or **High** accuracy. High is the default. Select **Download & Use** if prompted. The info button identifies the speech model for the selected level.
2. In **Setup**, enable **Microphone** and **Accessibility**. When either permission is missing, the menu bar waveform shows a warning. Choose **Grant Permissions…** from its menu to open Setup directly. If macOS asks you to reopen the app, open the same bundle again.
3. Focus a text field and try a short dictation. Press **Esc** to cancel while recording.

In **Settings → Dictation → Recording**, choose a microphone under **Audio input**. **System Default** follows your Mac’s input setting. If you choose a specific device, LowKey remembers it and uses the system default for new dictations while it’s disconnected.

In the same section, you can choose **Tap to toggle**, switch the key to **Fn / Globe**, or turn off the live transcript. If macOS assigns its own action to the Globe key, choose **Do Nothing** for it in Keyboard settings.

To open LowKey in the menu bar whenever you sign in, turn on **Start at Login** in **Settings → Setup**.

## Writing profiles

Give an email a clean paragraph break, keep a message conversational, or preserve case-sensitive names when you dictate code.

In **Settings → Dictation**, choose how to clean up text. **Apple Intelligence** applies your writing profile on your Mac. **Basic** removes filler words and formats spoken lists. **Off** inserts the recognized words directly. When Apple Intelligence is unavailable, LowKey uses Basic cleanup.

Click the waveform in the menu bar and choose a **Writing Profile**. A checkmark shows the current selection. **[Automatic](docs/automatic-profiles.md)** picks a profile from the app in focus when you start speaking. Choosing a named profile uses it in every app.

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

## Your voice stays on your Mac

LowKey keeps recorded audio in memory while WhisperKit transcribes it on your Mac. Once your speech model is installed, you can dictate offline.

<p align="center">
  <img src="www/assets/oil-drops.webp" width="224" alt="Reflective black oil droplets, from LowKey’s website">
</p>

LowKey checks the original text field before pasting. In VS Code and the ChatGPT desktop app, it can also verify the focused window and its title when macOS supplies no focused control. LowKey restores the previous clipboard after a paste if it still owns it. If focus has moved or there is no supported destination, it leaves the transcript on the clipboard. The recording bubble shows a message when LowKey captures too little audio or detects no speech.

## Build from source

Open `LowKey.xcodeproj` in Xcode 26 or later, select the **LowKey** scheme and **My Mac**, then choose **Product → Run**. Xcode resolves the pinned WhisperKit dependency and signs the build to run locally. Use **Product → Test** to run `LowKeyTests`.

With Swift 6.2 or later and a macOS 26 or later SDK, `make run` builds and opens `build/LowKey.app`. Use `make app` to build the bundle or `make test` to run the tests.
