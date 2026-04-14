//
//  FLStudioLevel.swift
//  leanring-buddy
//
//  Data model for FL Studio learning levels. Each level maps to a song
//  and contains ordered steps with adaptive hints. Content is separate
//  from the state machine (TutorLevelManager) so levels can be edited
//  without touching any logic.
//

import Foundation

/// A single hint shown when the user is stuck. Hints are tiered:
/// tier 1 = nudge, tier 2 = specific, tier 3 = full walkthrough with pointing.
struct FLStudioStepHint {
    /// Minimum seconds on the step before this hint becomes active.
    let minimumSecondsOnStep: TimeInterval
    /// The hint text Clicky delivers.
    let text: String
    /// Whether Claude should aggressively try to point at a UI element for this hint.
    let shouldAggressivelyPoint: Bool
}

/// A single step within a level. Steps are completed in order.
struct FLStudioStep {
    /// 0-based index within the level.
    let index: Int
    /// Short title shown in the progress UI.
    let title: String
    /// What Clicky says when introducing this step for the first time.
    /// Should be engaging and include the "why" — not just "do this".
    let introText: String
    /// Plain-English description of what Claude should look for in the
    /// screenshot to confirm the step is complete.
    let completionCriteria: String
    /// Ordered hints, activated by time thresholds. First hint fires earliest.
    let hints: [FLStudioStepHint]
    /// Optional YouTube embed URL (https://www.youtube.com/embed/VIDEO_ID)
    /// shown in the panel so the student can hear the reference track.
    /// Only used for intro/reference steps where hearing the song matters.
    let referenceVideoURL: String?

    init(
        index: Int,
        title: String,
        introText: String,
        completionCriteria: String,
        hints: [FLStudioStepHint],
        referenceVideoURL: String? = nil
    ) {
        self.index = index
        self.title = title
        self.introText = introText
        self.completionCriteria = completionCriteria
        self.hints = hints
        self.referenceVideoURL = referenceVideoURL
    }
}

/// A full learning level. Maps to one song buildable with FL Studio stock plugins.
struct FLStudioLevel {
    let number: Int
    let title: String
    let artist: String
    let steps: [FLStudioStep]

    static let allLevels: [FLStudioLevel] = [.level1]
}

// MARK: - Level 1: Axel F

extension FLStudioLevel {
    static let level1 = FLStudioLevel(
        number: 1,
        title: "Axel F",
        artist: "Harold Faltermeyer",
        steps: [
            // Step 1 — Introduction
            FLStudioStep(
                index: 0,
                title: "Introduction",
                introText: """
                welcome to level one. you're building axel f — the opening riff from beverly hills cop, 1984. harold faltermeyer wrote it in a single afternoon on a prophet-5 synthesizer that cost five thousand dollars back then. it went on to become one of the most streamed songs of the eighties on spotify. the whole thing is built from one lead synth, a bass, and drums — which is exactly what you're going to make today. open fl studio when you're ready.
                """,
                completionCriteria: "FL Studio application is visible and open on screen.",
                hints: [
                    FLStudioStepHint(
                        minimumSecondsOnStep: 15,
                        text: "open fl studio from your applications folder or dock to get started",
                        shouldAggressivelyPoint: false
                    )
                ],
                // Replace VIDEO_ID with the actual YouTube video ID for Axel F.
                // Embed format: https://www.youtube.com/embed/VIDEO_ID?rel=0
                referenceVideoURL: "https://www.youtube.com/embed/Qx2gvHjNhQ0?rel=0"
            ),

            // Step 2 — New Project + BPM
            FLStudioStep(
                index: 1,
                title: "New Project + BPM 125",
                introText: """
                start a new project. first thing: set the BPM to 125. BPM is beats per minute — the heartbeat of your track. axel f runs at 125, which is right in the sweet spot between energetic and cinematic. too slow and it loses urgency, too fast and it stops feeling like a cop thriller. always set your BPM before placing a single note — everything you build will anchor to it. the BPM box is at the top center of fl studio.
                """,
                completionCriteria: "FL Studio is showing an empty channel rack or new project, and the BPM display at the top reads 125.",
                hints: [
                    FLStudioStepHint(
                        minimumSecondsOnStep: 30,
                        text: "the BPM box is at the very top center of fl studio — it shows your current tempo as a number",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 75,
                        text: "right-click the BPM number and hit 'type in value', then enter 125 and press enter",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 150,
                        text: "click once on the BPM display to highlight it, then type 125 directly, or right-click it for the 'type in value' option",
                        shouldAggressivelyPoint: true
                    )
                ]
            ),

            // Step 3 — Add 3xOsc Lead
            FLStudioStep(
                index: 2,
                title: "Add 3xOsc Lead",
                introText: """
                in the channel rack, hit the plus button and add 3xOsc. rename it Lead. 3xOsc has been in fl studio since version one in 1997 — it's the original fl synth, and it's still the go-to for leads and basses. the name means three oscillators: three separate sound generators you can tune and blend. most classic fl studio tracks from the early 2000s — think early kanye beats — were made almost entirely with 3xOsc. simple tool, huge ceiling.
                """,
                completionCriteria: "The Channel Rack shows a channel with 3xOsc, ideally renamed 'Lead'.",
                hints: [
                    FLStudioStepHint(
                        minimumSecondsOnStep: 30,
                        text: "look for the plus button at the top of the channel rack — click it and 3xOsc should be in the list",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 75,
                        text: "after adding 3xOsc, right-click its name in the channel rack to rename it Lead",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 150,
                        text: "click the plus at the top of the channel rack, choose 'More plugins' if you don't see 3xOsc, search for it, then double-click to add it. right-click the channel name to rename.",
                        shouldAggressivelyPoint: true
                    )
                ]
            ),

            // Step 4 — Shape the Sound
            FLStudioStep(
                index: 3,
                title: "Shape the Lead Sound",
                introText: """
                open 3xOsc by clicking the channel name. set all three oscillators to sawtooth wave — the shark-fin shape, third icon from the left on each oscillator row. the sawtooth is the richest waveform: it contains every harmonic at once, which is why it sounds bright and full. that's the core of the 80s synth lead sound. now detune: set OSC2 to plus seven cents and OSC3 to minus seven cents. detuning means the oscillators are very slightly out of tune with each other — when two close frequencies play together, they create a beating effect, a warm shimmer. that's the thickness you hear in the original. the prophet-5 faltermeyer used worked the same way.
                """,
                completionCriteria: "The 3xOsc plugin window is open, showing sawtooth wave selected on all three oscillators. OSC2 and OSC3 show some detune offset.",
                hints: [
                    FLStudioStepHint(
                        minimumSecondsOnStep: 45,
                        text: "click the channel name in the channel rack to open the 3xOsc plugin. the sawtooth icon is the third wave shape from the left — looks like a diagonal ramp",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 90,
                        text: "set the same sawtooth wave on all three oscillator rows. for detune, look for a small knob labeled CRS or FINE below each oscillator — right-click it to type a value directly",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 150,
                        text: "each oscillator row has: wave shape buttons, a volume knob, and detune knobs. click the shark-fin (third shape) on OSC1, OSC2, and OSC3. then right-click the CRS knob on OSC2 and enter 7, and on OSC3 enter -7",
                        shouldAggressivelyPoint: true
                    )
                ]
            ),

            // Step 5 — Open Piano Roll
            FLStudioStep(
                index: 4,
                title: "Open Piano Roll",
                introText: """
                right-click the Lead pattern button in the channel rack and open the piano roll. the piano roll is fl studio's biggest strength — it's why producers switched from hardware sequencers to fl in the early 2000s. you draw notes on a grid: horizontal position is when the note plays, vertical position is which note it is. the keyboard runs down the left side — click any key to preview a note before placing it. shortcut: press F7 with the channel selected. before placing anything, spend a moment clicking around on the left keyboard to get your ears oriented.
                """,
                completionCriteria: "The piano roll window is open and visible, showing an empty grid.",
                hints: [
                    FLStudioStepHint(
                        minimumSecondsOnStep: 20,
                        text: "right-click the small green pattern block next to the Lead channel name in the channel rack, then choose piano roll",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 45,
                        text: "or click the Lead channel to select it, then press F7 on your keyboard to open the piano roll directly",
                        shouldAggressivelyPoint: false
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 90,
                        text: "in the channel rack, find the small colored block to the left of the Lead channel name — right-click that block, not the channel name itself, and select piano roll from the menu",
                        shouldAggressivelyPoint: true
                    )
                ]
            ),

            // Step 6 — Enter Phrase 1
            FLStudioStep(
                index: 5,
                title: "Enter Phrase 1 (Main Riff)",
                introText: """
                press D to switch to the pencil tool. you're entering the main riff — eight notes, all one-eighth length: F4, A-flat-4, F4, F4, B-flat-4, F4, E-flat-4, F4. these notes are all in F minor. the A-flat and E-flat are the dark notes in the scale — they're what give axel f that cinematic, slightly tense feeling instead of sounding happy. the rhythm is syncopated — the notes push and pull around the beat instead of all landing exactly on it, which is what makes it feel alive. start by clicking F4 on the left keyboard to hear it before placing anything. F is the white key between the group of two black keys.
                """,
                completionCriteria: "The piano roll shows at least 8 notes placed, including notes at or near F4, Ab4, and Bb4 positions across one bar.",
                hints: [
                    FLStudioStepHint(
                        minimumSecondsOnStep: 45,
                        text: "find F4 on the left keyboard — F is always the white key just below the two-black-key group. click it to hear the note before placing it",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 90,
                        text: "A-flat is the black key directly above G. E-flat is the black key directly above D. make sure your snap is set to 1/8 at the top of the piano roll so all notes are the same length",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 180,
                        text: "place notes left to right in this order: F4, then up to Ab4 (black key), back to F4, F4 again, up to Bb4 (black key above A), F4, down slightly to Eb4 (black key above D), F4. all notes the same length at 1/8 snap",
                        shouldAggressivelyPoint: true
                    )
                ]
            ),

            // Step 7 — Enter Phrase 2
            FLStudioStep(
                index: 6,
                title: "Enter Phrase 2",
                introText: """
                continuing right after: C5 as a quarter note, then A-flat-4, G4, F4 as eighth notes to close the bar. this is call and response — phrase one poses a question, phrase two answers it. the C5 is the answer note: it's higher than anything in phrase one and lands with a sense of arrival. almost every pop melody ever written uses this structure. phrase one creates tension, phrase two releases it. you've now written a complete melodic idea.
                """,
                completionCriteria: "The piano roll shows notes continuing after the first 8-note phrase, including a higher note (C5 area) followed by descending notes ending around F4.",
                hints: [
                    FLStudioStepHint(
                        minimumSecondsOnStep: 45,
                        text: "C5 is one octave above middle C — look for it above the notes you already placed, it's a distinctly higher and brighter pitch",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 90,
                        text: "temporarily switch snap to 1/4 for the C5 note, then back to 1/8 for Ab4, G4, F4. G4 is the white key between F and A — one key above the F where you started",
                        shouldAggressivelyPoint: false
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 180,
                        text: "place C5 right after where your last F4 ends — make it a quarter note (twice the length of the others). then immediately follow with Ab4, G4, F4 each as eighth notes to finish the bar",
                        shouldAggressivelyPoint: true
                    )
                ]
            ),

            // Step 8 — Add Bass Channel
            FLStudioStep(
                index: 7,
                title: "Add Bass Channel",
                introText: """
                back in the channel rack, add another 3xOsc, rename it Bass. open it and set OSC1 only to sine wave — the smooth S-curve shape. then in the channel settings, drop the pitch by two octaves, which is minus 24 semitones. here's why sine for bass: unlike sawtooth which has tons of harmonics, a sine wave is a pure single frequency. in the low end, extra harmonics create muddiness and fight with your kick drum. you want clean, round, deep. F2 — the note you're about to use — sits at 87 hertz, right in the body-feeling bass range you can actually feel in your chest at volume.
                """,
                completionCriteria: "The channel rack shows a second channel named 'Bass'. If open, the 3xOsc plugin shows sine wave on OSC1.",
                hints: [
                    FLStudioStepHint(
                        minimumSecondsOnStep: 30,
                        text: "click the plus button in the channel rack to add another 3xOsc. rename it Bass by right-clicking the channel name",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 75,
                        text: "sine wave is the smooth curved S-shape icon — first or second from the left in the wave options. click it only on OSC1, leave OSC2 and OSC3 off",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 150,
                        text: "to drop pitch by 2 octaves: in the channel settings panel (click the channel name), find the main pitch or transpose knob. right-click it and type -24. alternatively look for a transpose or pitch offset field in 3xOsc's master section",
                        shouldAggressivelyPoint: true
                    )
                ]
            ),

            // Step 9 — Bass Pattern
            FLStudioStep(
                index: 8,
                title: "Bass Pattern",
                introText: """
                open the Bass piano roll. enter F2 as four quarter notes — one on every beat across the bar. this is called a pedal point: you lock the bass to one root note while the melody moves freely above it. it creates harmonic stability and lets the lead riff be the star. the pattern is also called four on the floor in the bass world — it drives the rhythm forward without complicating things. simple bass always beats clever bass. resist the urge to make it interesting.
                """,
                completionCriteria: "The Bass piano roll shows four notes at F2 position, evenly spaced across one bar as quarter notes.",
                hints: [
                    FLStudioStepHint(
                        minimumSecondsOnStep: 45,
                        text: "F2 is much lower on the piano roll keyboard than the lead notes — scroll down the left keyboard to find it",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 90,
                        text: "switch the snap setting at the top of the piano roll to 1/4 so each note automatically fills exactly one beat. place four notes across the bar",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 150,
                        text: "set snap to 1/4 at the top. click F2 on the left keyboard to confirm you have the right note — it should sound very low. then click four times in the piano roll grid, one click per beat position",
                        shouldAggressivelyPoint: true
                    )
                ]
            ),

            // Step 10 — Add FPC + Kick
            FLStudioStep(
                index: 9,
                title: "Add FPC + Kick Pattern",
                introText: """
                add FPC from the channel rack plus menu. FPC is fl studio's built-in drum machine — it works like a classic MPC: 16 steps, each step is a sixteenth note, one full bar. it loads with a default kit which is perfect for now. the kick drum on steps 1 and 9 puts it on beats one and three — the standard kick placement for pop and rock. beat one establishes the downbeat, beat three keeps momentum going. this pattern is so universal that your brain already expects it before you even hear it — which is exactly why it works.
                """,
                completionCriteria: "An FPC channel is visible in the channel rack. The step sequencer shows the kick drum pattern active on steps 1 and 9.",
                hints: [
                    FLStudioStepHint(
                        minimumSecondsOnStep: 30,
                        text: "add FPC the same way you added 3xOsc — click the plus button in the channel rack and look for FPC in the list",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 75,
                        text: "after adding FPC, click on it to open the step sequencer. the 16 squares represent 16 sixteenth notes in a bar. step 1 is the leftmost square, step 9 is the one halfway across",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 150,
                        text: "in the FPC window, find the row labeled Kick or BD (bass drum). click the first square (step 1) and the ninth square (step 9) to light them up green. those two lit squares are your kick pattern",
                        shouldAggressivelyPoint: true
                    )
                ]
            ),

            // Step 11 — Snare + Hi-hats
            FLStudioStep(
                index: 10,
                title: "Snare + Hi-hats",
                introText: """
                snare on steps 5 and 13 — that's beats two and four, the backbeat. the backbeat snare is the single most common pattern in all of popular music going back to the 1950s. people literally nod their head on beats two and four without realizing it — it's wired into us. hi-hats on every even step: 2, 4, 6, 8, 10, 12, 14, 16 — that's eighth notes, the driving hi-hat pulse you hear in everything from michael jackson to the terminator soundtrack. kick plus backbeat snare plus eighth-note hats is the pattern behind probably 70 percent of pop songs ever made. it's the drum version of three chord songs.
                """,
                completionCriteria: "In FPC, the snare row has steps 5 and 13 active. The hi-hat row has all 8 even steps (2, 4, 6, 8, 10, 12, 14, 16) active.",
                hints: [
                    FLStudioStepHint(
                        minimumSecondsOnStep: 45,
                        text: "find the Snare row in FPC and click steps 5 and 13. count carefully: step 5 is the fifth square from the left, step 13 is the thirteenth",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 90,
                        text: "scroll down in the FPC window to see all the drum rows. each row is a different drum sound. for hi-hats, find the HH or Hi-hat row and click every other square starting from step 2",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 150,
                        text: "snare: click squares 5 and 13 in the snare row. hi-hat: click squares 2, 4, 6, 8, 10, 12, 14, 16 — every even number. that's 8 hi-hat steps total, evenly spaced across the bar",
                        shouldAggressivelyPoint: true
                    )
                ]
            ),

            // Step 12 — Arrange in Playlist
            FLStudioStep(
                index: 11,
                title: "Arrange in Playlist",
                introText: """
                press F5 to open the playlist. this is where your song takes shape. fl studio's playlist is block-based — each pattern is a reusable brick. drag the Lead, Bass, and Drums patterns from the channel rack into the playlist and ctrl-drag each block to fill 8 bars. one thing that trips people up at first: changing a pattern in the channel rack changes every instance of it in the playlist. that's by design — once your riff is right, you can place it across a whole three-minute track and it stays in sync automatically. it's a different mental model from most DAWs but it's incredibly efficient once it clicks.
                """,
                completionCriteria: "The playlist (F5 window) is open and shows at least 3 tracks (Lead, Bass, Drums), each with pattern blocks spanning roughly 8 bars.",
                hints: [
                    FLStudioStepHint(
                        minimumSecondsOnStep: 45,
                        text: "press F5 to open the playlist, or look for the song button at the top of fl studio. the playlist is the large grid view",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 90,
                        text: "drag each channel's pattern from the left side of the playlist into its track row. to extend a block across 8 bars, hold ctrl and drag the right edge of the block to the right",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 150,
                        text: "in the playlist, click in the track rows to place pattern blocks — one click places a block. hold ctrl and drag right to extend it. place all three: Lead, Bass, and Drums. drag each one to cover 8 bars",
                        shouldAggressivelyPoint: true
                    )
                ]
            ),

            // Step 13 — Intro Build + Complete
            FLStudioStep(
                index: 12,
                title: "Intro Build + Play",
                introText: """
                last step: delete the Lead pattern from bars one through four. you want drums and bass only for the first four bars, then the melody kicks in at bar five. this technique is called a stripped intro — you give the listener the groove first, build their expectation, then the riff arrives and it feels earned. every house and techno track works this way. deadmau5, daft punk, avicii — all of them strip down the intro because the drop hits harder when the listener has been waiting for it. right-click pattern blocks in the playlist to delete them. then press play.
                """,
                completionCriteria: "In the playlist, the Lead track pattern starts at bar 5 (not bar 1). The Bass and Drums tracks run from bar 1. Ideally the transport is playing.",
                hints: [
                    FLStudioStepHint(
                        minimumSecondsOnStep: 45,
                        text: "right-click any pattern block in the playlist to delete just that section. you want to remove Lead from bars 1-4 only, keeping it from bar 5 onward",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 90,
                        text: "hold ctrl while clicking a block to select it, then press delete. or right-click and choose delete. remove Lead blocks from bars 1, 2, 3, and 4 — leave them from bar 5 to the end",
                        shouldAggressivelyPoint: true
                    ),
                    FLStudioStepHint(
                        minimumSecondsOnStep: 150,
                        text: "right-click each Lead block in bars 1 through 4 and delete them one by one. the Lead track should show empty space for the first 4 bars, then blocks starting at bar 5. once done, hit the play button at the top",
                        shouldAggressivelyPoint: true
                    )
                ]
            )
        ]
    )
}
