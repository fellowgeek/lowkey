# **Product Requirements Document (PRD): LowKey (Local AI Voice-to-Text for macOS)**

## **1\. Executive Summary & Vision**

**LowKey** is a native, zero-cloud, privacy-first macOS voice-to-text utility designed for developers, writers, and professionals. It pairs local OpenAI Whisper acoustic transcription with Apple's native on-device **Foundation Models** (Apple Intelligence) framework to transform messy, natural speech into clean, context-aware, properly formatted text directly at the user's cursor.  
Unlike cloud-dependent tools (such as Wispr Flow) that introduce network latency, subscription fees, and privacy risks, LowKey runs 100% locally on Apple Silicon with zero third-party LLM dependencies, leveraging system-level neural models already resident on macOS 26+.

## **2\. Target Audience & Core Value Proposition**

> * **Primary Users:** Software engineers, technical writers, engineering managers, and power users on Apple Silicon Macs (M1–M5) running macOS 26 (Tahoe) or macOS 27\.  
> * **Core Pain Points Solved:**  
  * Native macOS Dictation cuts off after \~30 seconds, lacks developer jargon/casing accuracy, and transcribes every "um" and false start verbatim.  
  * Cloud AI dictation tools require ongoing subscriptions, internet connectivity, and send sensitive code/screen context to external servers.  
  * Local apps that bundle standalone LLMs (like Ollama) consume 4–8 GB of extra RAM and disk space.  
> * **Value Proposition:** Instantaneous push-to-talk or toggle dictation with sub-second local LLM cleanup using Apple's built-in on-device Foundation Models—zero API keys, zero extra LLM downloads, and complete offline functionality.

## **3\. System Requirements & Architecture Overview**

### **3.1 Platform & Hardware Requirements**

> * **OS:** macOS 26.0 (Tahoe) or later (required for FoundationModels framework).  
> * **Hardware:** Apple Silicon (M1 or newer) with Apple Intelligence enabled in System Settings.  
> * **Permissions Required:**  
  * Microphone (Audio capture)  
  * Accessibility (Global hotkey interception, cursor focus detection, and synthetic text insertion)  
  * Apple Intelligence / Foundation Models entitlement

### **3.2 Technical Stack**

> * **Language & UI:** Native Swift 6, AppKit (NSPanel for non-activating HUD), and SwiftUI (for menu bar popover and settings).  
> * **Speech-to-Text Engine:** **WhisperKit** (CoreML/ANE-native Swift package) or whisper.cpp (Metal \+ CoreML) running large-v3-turbo or distil-large-v3 quantized models on the Apple Neural Engine.  
> * **AI Cleanup & Formatting Engine:** Apple's native FoundationModels framework (LanguageModelSession) running on-device.  
> * **Fallback Engine:** Direct raw Whisper output (with regex filler cleanup) if Apple Intelligence is disabled or rate-limited on older/unsupported setups.

## **4\. User Experience & Interface Design**

### **4.1 Menu Bar Presence**

> * Lives strictly as a lightweight menu bar utility (NSStatusItem) with no Dock icon (LSUIElement \= true).  
> * **Menu Bar Popover:** Displays active Whisper model status, Apple Intelligence availability badge, recent dictation history (last 10 transcriptions with one-click copy), active profile/mode, and quick access to Settings.

### **4.2 The Floating Mini Pill Activity Indicator**

A sleek, non-activating floating NSPanel (canBecomeKey \= false, level \= .floating) styled to match macOS hardware/system aesthetics:

> * **Dimensions & Visuals:** Compact pill shape (\~120px × 32px, corner radius 16px), matte obsidian black (\#111113 at 92% opacity) with a subtle 1px inner hairline border (rgba(255, 255, 255, 0.14)) and soft ambient drop shadow.  
> * **Positioning:** Centered horizontally near the bottom of the active screen (above the Dock) or optionally anchored near the active text caret via Accessibility bounds.  
> * **State Animations:**  
  1. **Idle:** Completely hidden from screen.  
  2. **Listening (Recording):** Appears with a spring scale-in (150ms). Displays a live, 5-bar symmetrical audio waveform reactive to microphone RMS amplitude in real time, plus a subtle recording timer dot.  
  3. **Processing (Whisper \+ Apple Intelligence):** Waveform smoothly morphs into a compact, fluid pulsing shimmer / indeterminate pill wave while local inference runs.  
  4. **Done / Error:** Brief 250ms green checkmark flash (or amber warning icon on empty audio/error) before fading out cleanly.

## **5\. Core Functional Specifications**

### **5.1 Hotkey Trigger System**

> * **Global Hotkey Engine:** Uses low-level CGEventTap or NSEvent.addGlobalMonitorForEvents to capture modifier-only keys (e.g., Right Option, Fn/Globe, or custom key combos like Cmd \+ Shift \+ Space) without interfering with system shortcuts.  
> * **Dual Trigger Modes:**  
  * **Hold-to-Talk (Push-to-Talk):** Hold hotkey to record; release to transcribe, refine, and paste.  
  * **Tap-to-Toggle (Hands-Free):** Tap hotkey once to start recording; tap again to finish. (Includes a quick-tap debounce threshold of \<250ms so accidental taps don't misfire).  
  * **Cancel Shortcut:** Pressing Esc while the pill is active immediately aborts recording/processing and dismisses the pill without inserting text.

### **5.2 Audio Capture & Acoustic Transcription (Whisper)**

> * **Audio Pipeline:** AVAudioEngine capturing 16kHz mono PCM audio buffers directly in memory (zero disk writes for audio privacy).  
> * **Voice Activity Detection (VAD):** Silero VAD or energy-based trim to strip leading/trailing silence before inference, cutting Whisper latency by 30–50%.  
> * **Model Management:** Built-in downloader supporting:  
  * *Fast (base.en / small.en):* \~150–450 MB, sub-200ms transcription.  
  * *Balanced (distil-large-v3):* \~750 MB, optimal speed/accuracy ratio on M-series Neural Engine.  
  * *Max Accuracy (large-v3-turbo):* \~1.5 GB, multilingual \+ heavy technical jargon.

### **5.3 Apple Intelligence Post-Processing Pipeline**

Once Whisper outputs raw text, it is passed to an on-device LanguageModelSession (FoundationModels framework) with a pre-warmed session to minimize cold-start latency:

> * **System Instructions (Prompt Engineering):**  
  * Strip filler words ("um", "uh", "you know", "like") and stutters.  
  * Resolve mid-sentence self-corrections (e.g., *"Send it to Sarah, actually no, send it to Marcus"* → *"Send it to Marcus."*).  
  * Apply proper capitalization, punctuation, and paragraph/list formatting based on spoken structure.  
  * Preserve technical identifiers (camelCase, snake\_case, CLI flags, file extensions) accurately.  
  * **Strict Guardrail:** Output *only* the cleaned text—never conversational filler like *"Here is your corrected text:"*.  
> * **Context-Aware Modes (Auto-Detected via NSWorkspace.shared.frontmostApplication):**  
  * **Code / IDE Mode** (Xcode, VS Code, Cursor, Terminal, iTerm2): Preserves technical syntax, formats spoken symbols/flags, avoids turning code identifiers into prose.  
  * **Messaging Mode** (Slack, Discord, Messages): Keeps tone natural and concise; omits overly formal trailing periods on single-line messages if preferred.  
  * **Document / Email Mode** (Mail, Notion, Notes, Safari): Full grammatical polish, structured bullet points, and formal punctuation.  
> * **Custom Vocabulary & Snippets:**  
  * User-editable dictionary of proper nouns, project names, and acronyms passed into both Whisper's prompt token bias and Apple Intelligence's system instructions.  
  * Voice Snippets: Exact phrase triggers (e.g., *"insert calendar link"*) replaced deterministically before or after LLM cleanup.

### **5.4 Text Insertion at Cursor**

> 1. **Primary Method (Clipboard \+ Synthetic Paste):**  
   * Save current NSPasteboard.general contents (all pasteboard types/items).  
   * Write refined text to NSPasteboard.general.  
   * Synthesize Cmd \+ V (kVK\_ANSI\_V with .maskCommand) via CGEvent posted to the focused process.  
   * Restore original clipboard contents after a 150ms delay so the user's clipboard history remains intact.  
> 2. **Fallback Method (Accessibility API):**  
   * If paste fails or is blocked in a secure field, attempt direct AXUIElementSetAttributeValue on kAXSelectedTextAttribute for the focused AXUIElement.

## **6\. Non-Functional Requirements & Performance Targets**

| Metric | Target | Notes |
| :---- | :---- | :---- |
| **Hotkey-to-Pill Latency** | \< 50 ms | Instant visual confirmation upon keypress. |
| **Whisper Inference Time** | \< 400 ms | For a 10-second utterance on M1–M5 using ANE/Metal. |
| **Apple Intelligence Cleanup** | \< 350 ms | Using persistent, pre-warmed LanguageModelSession. |
| **End-to-End Turnaround** | \< 800 ms | From hotkey release to text appearing at cursor. |
| **Idle Memory Footprint** | \< 100 MB | Models dynamically unloaded after 5 minutes of inactivity. |
| **Network Traffic** | 0 bytes | 100% offline execution (excluding optional model downloads). |

## **7\. Edge Cases & Error Handling**

> * **Apple Intelligence Disabled / Unavailable:** Check SystemLanguageModel.default.availability on launch. If unavailable or disabled by user, show a clear onboarding banner with a deep link to *System Settings \> Apple Intelligence & Siri*, and automatically fall back to Whisper-only mode.  
> * **Apple Intelligence Guardrail Triggered:** Because Apple's on-device model includes built-in safety classifiers that can occasionally throw guardrail errors on benign technical terms (e.g., "kill process", "master/slave", "execute daemon"), catch LanguageModelSession.GenerationError.guardrailViolation and seamlessly fall back to the raw Whisper transcript so the user never loses their dictation.  
> * **No Focused Text Input:** If the user triggers dictation while focused on the Desktop or a non-editable window, insert via clipboard fallback and show a brief pill badge: *"Copied to clipboard"*.  
> * **Microphone Silence / Accidental Tap:** If audio duration is under 0.4 seconds or RMS energy stays below noise floor, dismiss the pill silently without running inference.

## **8\. Phased Implementation Roadmap**

### **Phase 1: Core Pipeline (MVP)**

> * Menu bar app shell \+ global hotkey listener (Fn / Option hold & toggle).  
> * AVAudioEngine 16kHz capture \+ **WhisperKit** (distil-large-v3) transcription.  
> * Floating black pill HUD with live audio amplitude bars.  
> * Clipboard-preserving Cmd \+ V insertion at cursor.

### **Phase 2: Apple Intelligence Integration**

> * Integrate FoundationModels LanguageModelSession with pre-warmed context caching.  
> * Implement system instructions for filler removal, self-correction resolution, and guardrail fallback.  
> * Add app-bundle detection (frontmostApplication) for IDE vs. Chat vs. Prose formatting profiles.

### **Phase 3: Power-User & Developer Polish**

> * Custom vocabulary editor and voice-triggered text snippets.  
> * **Edit-Selection Mode:** Highlight existing text, hold hotkey, and speak a command (e.g., *"turn this into a bulleted list"* or *"fix grammar"*) to replace the selection in place using Apple Intelligence.  
> * Transcription history drawer and launch-at-login support.