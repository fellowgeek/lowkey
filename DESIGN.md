---
name: LowKey website
description: A monochrome website for Mac dictation, with live words on reflective oil.
colors:
  ink: "#151517"
  graphite: "#19191b"
  white: "#f5f5f3"
  muted: "#bcbcbf"
  line: "#404043"
  paper: "#d4d4d1"
  paper-ink: "#202022"
  paper-muted: "#505052"
  paper-body: "#414143"
  paper-rule: "#a8a8a6"
  pool-white: "#fff"
  profile-selected: "#252527"
typography:
  display:
    fontFamily: '"Rethink Sans", "Helvetica Neue", sans-serif'
    fontSize: "clamp(4.85rem, 7.6vw, 6rem)"
    fontWeight: 450
    lineHeight: 0.95
    letterSpacing: "-.04em"
  headline:
    fontFamily: '"Rethink Sans", "Helvetica Neue", sans-serif'
    fontSize: "clamp(3.4rem, 5vw, 4.9rem)"
    fontWeight: 450
    lineHeight: 0.95
    letterSpacing: "-.04em"
  heading-italic:
    fontFamily: '"Instrument Serif", Georgia, serif'
    fontSize: "1.19em"
    fontWeight: 400
    lineHeight: 0.88
    letterSpacing: "-.025em"
  body:
    fontFamily: '"Rethink Sans", "Helvetica Neue", sans-serif'
    fontSize: "1rem"
    fontWeight: 400
    lineHeight: 1.5
  policy-body:
    fontFamily: '"Rethink Sans", "Helvetica Neue", sans-serif'
    fontSize: "1.025rem"
    fontWeight: 400
    lineHeight: 1.65
  pool-phrase:
    fontFamily: '"Rethink Sans", "Helvetica Neue", sans-serif'
    fontSize: "clamp(1.15rem, 2.1vw, 2.05rem)"
    fontWeight: 450
    lineHeight: 1.22
    letterSpacing: "-.03em"
  spoken-quote:
    fontFamily: '"Instrument Serif", Georgia, serif'
    fontSize: "clamp(1.8rem, 2.65vw, 2.65rem)"
    fontWeight: 400
    lineHeight: 1.1
    letterSpacing: "-.017em"
  written-result:
    fontFamily: '"Rethink Sans", "Helvetica Neue", sans-serif'
    fontSize: "clamp(1.05rem, 1.55vw, 1.36rem)"
    fontWeight: 400
    lineHeight: 1.4
    letterSpacing: "-.02em"
  action:
    fontFamily: '"Rethink Sans", "Helvetica Neue", sans-serif'
    fontSize: ".94rem"
    fontWeight: 550
    lineHeight: 1.5
  text-link:
    fontFamily: '"Rethink Sans", "Helvetica Neue", sans-serif'
    fontSize: ".92rem"
    fontWeight: 500
    lineHeight: 1.5
  tab:
    fontFamily: '"Rethink Sans", "Helvetica Neue", sans-serif'
    fontSize: ".89rem"
    fontWeight: 500
    lineHeight: 1.5
  label:
    fontFamily: '"Rethink Sans", "Helvetica Neue", sans-serif'
    fontSize: ".83rem"
    fontWeight: 550
    lineHeight: 1.5
rounded:
  capsule: "100px"
  circle: "50%"
  result: "1.45rem 1.9rem 1.5rem 1.8rem / 1.6rem 1.5rem 1.85rem 1.45rem"
spacing:
  gutter: "clamp(1.25rem, 6vw, 6.5rem)"
  gutter-narrow: "clamp(1.25rem, 5.6vw, 2.5rem)"
  profile-section: "clamp(4rem, 7vw, 7rem)"
  profile-column: "3rem"
  icon-label: ".5rem"
  example-text: ".65rem"
components:
  demo-button:
    textColor: "{colors.pool-white}"
    typography: "{typography.action}"
    rounded: "{rounded.capsule}"
    padding: ".69rem 1.22rem"
  text-link:
    typography: "{typography.text-link}"
    padding: ".7rem 0"
  primary-navigation:
    backgroundColor: "{colors.graphite}"
    textColor: "{colors.muted}"
  transport-button:
    backgroundColor: "transparent"
    textColor: "#e2e2e3"
    rounded: "{rounded.circle}"
    size: "2rem"
    padding: "0"
  pool-lettering:
    textColor: "{colors.pool-white}"
    typography: "{typography.pool-phrase}"
    width: "55%"
  profile-tab:
    backgroundColor: "transparent"
    textColor: "{colors.paper-body}"
    typography: "{typography.tab}"
    rounded: "{rounded.capsule}"
    padding: ".65rem 1rem"
  profile-tab-selected:
    backgroundColor: "{colors.profile-selected}"
    textColor: "{colors.pool-white}"
  profile-output:
    textColor: "{colors.pool-white}"
    typography: "{typography.written-result}"
    rounded: "{rounded.result}"
    padding: "1.5rem 1.8rem 1.65rem"
---

# LowKey website design system

## Overview

**Creative North Star: "The oil pool"**

These tokens describe the LowKey product and privacy pages in `www/`. The native app supplies the oil silhouette, reflective rim and five listening bars. On the website, the black center holds live white lettering.

Graphite surrounds the demo and the privacy introduction. Pewter gives writing samples and longer policy text a lighter reading surface.

**Key characteristics**

- Silver reflections follow the liquid edge.
- A serif italic phrase completes each display heading.
- Spoken quotations and finished dictation use distinct type treatments.

## Colors

Pool white carries the transcript, profile results and selected controls. On graphite and ink, the softer white carries headings and muted gray carries supporting copy. On pewter, paper ink carries headings, paper body carries reading text, and paper muted carries captions. Each surface has its own divider color.

## Typography

Locally hosted Rethink Sans carries headings, controls and finished text. Instrument Serif italic marks the emphasized line of a heading and the words someone spoke. Spoken quotations span up to 29ch on desktop and 32ch at narrow widths. Privacy paragraphs use a 1.65 line height in a column capped at 44rem.

## Layout

The shared content area is centered and capped at 82rem. The desktop hero divides into 0.86fr of copy and 1.14fr for the 4∶3 oil stage. The writing examples pair a spoken quotation and a result in 1.1fr and 1fr columns.

At 960px and below, the workflow heading moves above its steps and the installation heading moves above the direct download. At 720px and below, the hero and profile examples stack and the privacy index moves from a sticky rail into the reading flow. At 540px and below, the header links move below the wordmark and Get LowKey button. At 460px and below, the workflow steps stack and the sample transport uses the full figure width.

## Elevation & Depth

The photographed rim supplies the brightest reflections. A single inset highlight catches the upper edge of the demo button and the profile result. Thin rules divide the flat workflow and reading surfaces.

## Shapes

The demo button and profile tabs use capsule ends. Sample playback and motion controls are circular. Each corner of the written result has its own horizontal and vertical radius. The five-bar mark and the outline icons use round stroke caps.

## Components

- **Navigation.** The waveform wordmark accompanies three text links, a GitHub icon and a light Get LowKey button. The current page is underlined, including on phones where the writing profiles link shortens to “Profiles.”
- **Installation.** Get LowKey buttons have a brief sheen on hover or keyboard focus when motion is enabled. The graphite install section has a direct download button and a full-width Homebrew row with a copy control beside the command.
- **Dictation sample.** The phrase sits over the center of the oil in live HTML. The seven-second sequence moves through listening, transcription, cleanup and insertion. Its caption reads “Apple Intelligence sample.” Playback and oil motion have independent controls. With reduced motion, the sample advances through the same text on a still surface.
- **Writing profiles.** Five icon-and-text tabs pair a spoken quotation with its result in a dark pool. The selected tab has a solid charcoal fill. Left and Right cycle through profiles, and Home and End select the first and last. All five examples are readable with JavaScript disabled.
- **Links and focus.** Secondary actions pair text with a small arrow and underline on hover. Keyboard focus outlines use the current text color, a 2px stroke and a 5px offset.

## Do's and Don'ts

- **Do** keep the listening bars and the sentence legible against the black center.
- **Do** keep the Apple Intelligence qualification visible beside the sample transport.
- **Don't** bake transcript lettering into the oil artwork.
- **Don't** add an outer shadow beneath the profile result.
