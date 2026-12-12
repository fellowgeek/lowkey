# Automatic writing profiles

When **Automatic** is selected, LowKey chooses a profile from the macOS bundle ID of the app in focus when dictation starts. Apple Intelligence cleanup applies the selected profile when available.

| Mac app | Profile | Bundle ID |
| --- | --- | --- |
| ChatGPT for Mac | AI Prompts | `com.openai.chat` |
| Codex | AI Prompts | `com.openai.codex` |
| Discord | Conversation | `com.hnc.Discord` |
| [Grok Build (formerly Cursor)](https://forum.cursor.com/t/cursor-is-now-grok-build/179623) | Coding | `com.todesktop.230313mzl4w4u92` |
| iTerm2 | Coding | `com.googlecode.iterm2` |
| Mail | Writing | `com.apple.mail` |
| Messages | Conversation | `com.apple.MobileSMS` |
| Microsoft Teams | Conversation | `com.microsoft.teams2` |
| Microsoft Word | Writing | `com.microsoft.Word` |
| Notes | Writing | `com.apple.Notes` |
| Pages | Writing | `com.apple.iWork.Pages` |
| Slack | Conversation | `com.tinyspeck.slackmacgap` |
| Terminal | Coding | `com.apple.Terminal` |
| TextEdit | Writing | `com.apple.TextEdit` |
| Visual Studio Code | Coding | `com.microsoft.VSCode` |
| Visual Studio Code Insiders | Coding | `com.microsoft.VSCodeInsiders` |
| Xcode | Coding | `com.apple.dt.Xcode` |

LowKey uses **Everyday** when the bundle ID is unlisted or unavailable.

[Matching rules in LowKey’s source](../Sources/LowKey/WritingProfile.swift) · [Back to writing profiles](../README.md#writing-profiles)
