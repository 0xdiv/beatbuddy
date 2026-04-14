# BeatBuddy - Agent Instructions

## Overview

BeatBuddy is a macOS menu bar app that acts as an FL Studio learning companion. It lives in the macOS status bar and automatically activates when FL Studio is the frontmost application. It guides the user step by step through building songs using a predefined level system, observing the screen via idle detection and speaking guidance through ElevenLabs TTS.

BeatBuddy is a focused fork of [Clicky](https://github.com/0xdiv/clicky) stripped down to the FL Studio tutor use case only. It does not observe other apps and does not have a generic "ask me anything" mode.

All API keys live on a Cloudflare Worker proxy — nothing sensitive ships in the app.

## Architecture

- **App Type**: Menu bar-only (`LSUIElement=true`), no dock icon or main window
- **Framework**: SwiftUI (macOS native) with AppKit bridging for menu bar panel and cursor overlay
- **AI Chat**: Claude (Sonnet 4.6) via Cloudflare Worker proxy with SSE streaming
- **Speech-to-Text**: AssemblyAI real-time streaming, with OpenAI and Apple Speech as fallbacks
- **Text-to-Speech**: ElevenLabs (`eleven_flash_v2_5`) via Cloudflare Worker proxy
- **Screen Capture**: ScreenCaptureKit (macOS 14.2+) — FL Studio focused window only
- **FL Studio Detection**: NSWorkspace notifications. Tutor observations only run while FL Studio is frontmost.
- **Level System**: FLStudioLevel (step data) + TutorLevelManager (state). Student clicks Done to advance.

## Key Files

| File | Purpose |
|------|---------|
| `FLStudioLevel.swift` | Level data — songs, steps, intro text, completion criteria, adaptive hints |
| `TutorLevelManager.swift` | Step state — current step, time tracking, hint tier, system prompt context |
| `YouTubeEmbedView.swift` | WKWebView wrapper for reference video on intro steps |
| `CompanionPanelView.swift` | Panel UI — FL Studio learning view with progress bar, step content, done/back buttons |
| `CompanionManager.swift` | Central state. FL Studio detection, tutor pipeline, push-to-talk, TTS |
| `UserActivityIdleDetector.swift` | Idle detection — triggers tutor observations after 3s inactivity |
| `worker/src/index.ts` | Cloudflare Worker proxy for all API keys |

## Adding a New Level

1. Add a new `FLStudioLevel` static property in `FLStudioLevel.swift`
2. Add it to `FLStudioLevel.allLevels`

## Build & Run

```bash
open leanring-buddy.xcodeproj
# Set signing team, Cmd+R
```

Do NOT run `xcodebuild` from terminal — invalidates TCC permissions.

## Cloudflare Worker

```bash
cd worker && npm install
npx wrangler secret put ANTHROPIC_API_KEY
npx wrangler secret put ASSEMBLYAI_API_KEY
npx wrangler secret put ELEVENLABS_API_KEY
npx wrangler deploy
```
