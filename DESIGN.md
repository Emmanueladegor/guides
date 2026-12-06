---
name: Gu!des authentication
description: Editorial navy and sky blue account entry
colors:
  auth-blue: "#0540ad"
  auth-accent: "#c4e2ff"
  story-mid: "#0b2e79"
  story-vivid: "#0740df"
  paper: "#faf9f5"
  ink: "#002253"
  white: "#ffffff"
  secondary-text: "#515674"
  field-label: "#363b57"
  muted-text: "#666b80"
  field-border: "#a7abc0"
  soft-border: "#b4bad5"
  primary-hover: "#002253"
  soft-hover: "#e5f1ff"
  story-copy: "#e5f1ff"
  route-track: "#63acf7"
  story-rule: "#3860be"
  note-surface: "#efeee8"
  focus: "#d35927"
typography:
  display:
    fontFamily: '"DM Sans", sans-serif'
    fontSize: "clamp(42px, 5.8vw, 86px)"
    fontWeight: 550
    lineHeight: 1.03
    letterSpacing: "-0.04em"
  form-heading:
    fontFamily: '"DM Sans", sans-serif'
    fontSize: "32px"
    lineHeight: 1.2
    letterSpacing: "-0.025em"
  story-body:
    fontFamily: '"DM Sans", sans-serif'
    fontSize: "17px"
    lineHeight: 1.6
  field-label:
    fontSize: "14px"
  button:
    fontSize: "14px"
    fontWeight: 650
  small:
    fontSize: "12px"
rounded:
  control: "8px"
spacing:
  compact: "12px"
  mobile-gutter: "24px"
  heading-gap: "32px"
components:
  button-primary:
    backgroundColor: "{colors.auth-blue}"
    textColor: "{colors.white}"
    rounded: "{rounded.control}"
    typography: "{typography.button}"
  button-primary-hover:
    backgroundColor: "{colors.primary-hover}"
  button-soft:
    backgroundColor: "transparent"
    textColor: "{colors.auth-blue}"
    rounded: "{rounded.control}"
    typography: "{typography.button}"
  button-soft-hover:
    backgroundColor: "{colors.soft-hover}"
  input:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    rounded: "{rounded.control}"
  development-note:
    backgroundColor: "{colors.note-surface}"
    textColor: "{colors.secondary-text}"
    rounded: "{rounded.control}"
    padding: "12px"
---

# Design System: Gu!des authentication

## Overview

**Creative North Star: "Editorial navy and sky blue"**

Editorial navy and sky blue: a vivid story panel pairs with a quiet paper-colored account form. The route illustration connects current skills to a goal without presenting illustrative milestones as real learner progress. This is a code-led authentication design, using Gamma as a palette reference rather than a layout comp; it records login and signup only.

**Key Characteristics:**
- Large, tightly tracked display type and a restrained form hierarchy.
- Flat contrasting panels, clear labels, and a pale-blue route illustration.
- Decorative movement with stationary account controls and an explicit reduced-motion toggle.

The source of truth is `assets/css/app.css` (auth rules), `assets/js/auth_motion.js`, `Layouts.auth`, and the login and registration LiveViews. PRODUCT.md retains product truth. Earlier review captures are `.impeccable/review/login-desktop.jpg`, `login-mobile.jpg`, `signup-desktop.jpg`, and `signup-mobile.jpg`. Labels, mobile branding, and Heroicon arrows were addressed during review. The manual motion toggle was browser-verified to remove Lenis and animated inline styles, then restore motion. Live operating-system preference switching remains untested, and one unattributed MutationObserver error remains unresolved; this is not a full review pass. The palette refresh is recorded from current CSS; the earlier captures and motion check do not establish a fresh visual review of these colors.

## Colors

The user-requested palette sampled from [Gamma](https://gamma.app/) supersedes the earlier ultramarine-and-citrus direction. Navy anchors text and button hover, action blue carries controls and links, and the story panel blends navy through deep blue to vivid blue. Sky blue carries the route track. The pale-blue accent is a legibility derivative used for headline emphasis, route ink and selected text; it is not a literal sampled Gamma color. The legacy CSS variable `--auth-lime` now holds this pale-blue accent, not citrus. Warm paper sits behind the form; white fields and dark ink keep account entry readable. Secondary and muted text distinguish explanation from action. The orange focus treatment stays separate from the brand accent. The auth palette is explicitly scoped and does not inherit the generic light/dark theme palettes.

## Typography

DM Sans is self-hosted as a variable WOFF2 face with sans-serif fallback and swap loading. The display uses tight tracking and medium weight; the form heading is smaller and quieter. The desktop wordmark is 38px at weight 750. At the 800px breakpoint the story wordmark becomes 30px, the form's mobile wordmark is 28px, and the story headline becomes 56px. Route labels, notes and utility text use the small role; the story footer becomes 11px on mobile.

## Layout

Desktop uses a full-height two-column grid in a 1.15:1 ratio. The story has 42px 48px 30px padding and a minimum height of 100svh. Its central content uses automatic vertical margins. The form pane uses 64px top padding, fluid horizontal padding `clamp(28px, 5vw, 86px)`, and 28px bottom padding. Form content is centered and capped at 400px with 32px top and 56px bottom padding.

At widths up to 800px, the layout becomes one column and the form is visually placed first. Its padding is 28px 24px, its minimum height is 85svh, and the content padding becomes 24px 0 40px. The story follows with 28px 24px padding and natural height. A mobile wordmark maintains brand context above account entry. This visual reorder does not change the underlying DOM order.

## Elevation & Depth

The authentication surface is flat. The story gradient runs at 155 degrees, with navy at 0%, deep blue at 45%, and vivid blue at 100%. Contrasting panel fills, field borders and a thin story-footer rule provide separation; inputs and buttons explicitly remove box shadows. The three-pixel focus outline with four-pixel offset communicates keyboard focus rather than elevation.

## Shapes

Inputs, buttons and the local development mail notice share gently rounded control corners. Fields and buttons have a minimum height of 50px; this is a minimum, not a fixed height. The route uses rounded bends, round stroke caps and circular milestones, with a thin track beneath the pale-blue line.

## Components

**Account forms.** Signup asks for email and sends confirmation instructions. Login presents email-link entry, a divider, and optional password entry with persistent or single-session choices. Keep these distinct actions and the existing validation semantics. Explicit labels use opaque field-label text. Email uses username autocomplete; password uses current-password autocomplete. The first email field receives focus on mount.

**Buttons.** Primary controls use action blue with white text and a darker hover. The soft single-session button is transparent with blue text and a muted border, then gains a pale blue hover fill. Disabled controls use 0.55 opacity and a not-allowed cursor. Background transitions last 150ms. Login arrows use the Heroicon arrow-right icon, not text glyphs.

**Fields and links.** White fields have a one-pixel border, dark text, and blue caret. Links underline on hover where specified and keep an offset underline. All auth descendants receive the shared visible-focus treatment. The local mail-adapter notice is development-only and must not become marketing content.

**Route and motion.** GSAP registers ScrollTrigger and DrawSVGPlugin; the route draws from zero over 1.6s with expo.out, the story heading enters from 24px below over 0.9s, and the route travels up to 32px upward with scroll, using a 0.4s scrub. Lenis runs from the GSAP ticker with duration 0.85 and anchor support; resize observation refreshes scroll measurement. Form controls do not move.

**The Stationary Controls Rule.** Keep account entry stable; motion belongs to the story heading and route.

**Reduced motion.** The footer toggle stores a manual preference in localStorage and exposes its effective state with aria-pressed. Either manual reduction or the operating-system preference disables the animation setup and leaves native scrolling with static artwork. The hook listens for system preference changes. Reverting its GSAP context removes animated styles; cleanup disconnects the resize observer, ticker and scroll listener, destroys Lenis, and removes listeners on hook destruction. System preference switching is implemented but not yet browser-verified.

## Do's and Don'ts

- Do preserve the Gu!des spelling and the mobile wordmark above the form.
- Do keep labels visible, form controls stationary, and focus outlines unobscured.
- Do keep decorative motion optional and clean it up on LiveView navigation.
- Don't imply illustrative route markers are saved progress or mastery.
- Don't add invented testimonials, adoption metrics, or personal account identifiers.
- Don't apply this auth composition as an approved design for unfinished learning surfaces.


## Learning workspace extension — v0.5
The authenticated workspace extends the Gamma-derived base with a persistent conversation sidebar, roadmap artifact cards, a focused classroom and explicit progress evidence. It does not reuse the authentication story composition.

Light mode uses cream `#faf9f5`, navy `#002253` and action blue `#0540ad`. Dark mode uses canvas `#101b2b`, surface `#152338`, text `#e5efff` and action `#295dc4`. Lemon `#dbf58a` identifies roadmap artifacts; orange `#ffad76` highlights effort. Neither accent implies mastery.

Display choice supports Light, Dark and System. Manual reduced motion respects the system preference and persists locally. LearningMotion owns scoped GSAP entrance, step-marker and photo ScrollTrigger effects; DisplayPreferences owns one Lenis instance with ticker teardown. Keep reading, typing and completion controls stable. Source photography and design references are documented in docs/design-references.md.


## Conversation workspace — v0.6
Keep the existing Gamma-derived palette and motion language. The desktop workspace uses a persistent left rail, a central independently scrolling message history above a stationary composer, and a right learning board. The board contains only saved account data and links to learning artifacts. Profile editing replaces that right panel; drafts remain mounted during switches. Mobile presents one content panel at a time with explicit Conversation, Learning board and Skill profile controls. Native nested scrolling protects message reading and text entry from root smooth scrolling.


## Goals and display controls — v0.7
Goal selection uses native radio choices for role/project/stack and a visible text label. Gap analysis places reviewed requirements beside a compact add form, stacking the form above the list on narrow screens. Status copy distinguishes self-reported coverage from missing or uncertain skills. Use the existing surface and action tokens; orange is reserved for uncertainty. Display mode uses named sun, moon and system icon buttons with persistent aria-pressed state and tooltips, replacing the dropdown.

## Learning pace extension (v0.8)
`/learning-settings` extends the existing Operate surface: shared left navigation, heading and two-column form/explanation layout. Native numeric inputs remain stationary and labelled. The form collapses to one column below 950px; mobile gutters follow the existing 20px rhythm. Saved/unsaved status is visible and announced. Roadmap and progress share a compact pace summary with an adjustment link, using existing theme tokens and LearningMotion lifecycle. Browser review covered desktop light and narrow-screen dark, save and reload; no new animation owner was added.

## Workspace experience refinement (v0.9)
User-directed refinement adds pale navy/sky/orange surface gradients and softened text-field boundaries, preserving focus outlines. The workspace fills more available width. Navigation collapses to a labelled icon rail (scrollable strip on narrow screens). Study rhythm presents one stationary input at a time with a 26px upward GSAP entrance, Back controls and a final review; reduced motion skips it. Classroom uses a 250px outline, flexible reading column and 300px companion on wide displays; outline and lesson navigation remain available while reading. Browser review found and resolved a post-save panel duplication regression; light desktop classroom and dark narrow-screen study flow reviewed.

## Classroom orientation and saved board (v0.10)
The board adds a quiet sky/citrus resume surface tied to actual unfinished work. Conversation and composer use a shared maximum reading width. The classroom outline includes a compact progress bar, self-report label and completed step marks; a lesson position label and section shortcuts make longer lessons easier to navigate. Native anchors preserve access to all content and keyboard focus. Desktop light and narrow-screen dark layouts were reviewed in the browser; completion/reopening updates were verified.

## Classroom recovery (v0.11)
Saved evidence uses compact expandable details with wrapped, bounded code. Restore is a named secondary action that scrolls to and focuses the exercise editor; it never overwrites current work. The board distinguishes unfinished resume from completed-path review. Draft lifetime is stated beside Save; no automatic submission or mastery claim is introduced.

## Borderless fields and left rail (v0.11.1)
User correction supersedes the earlier mobile horizontal strip: navigation remains vertical at every breakpoint. Mobile starts compact, expands over content, and retains labelled controls. Text fields use offset soft shadows with stronger neutral focus shadows, no colored border. Slate-blue actions and pale neutral selected surfaces reduce visual weight.

## Saved-work retrieval (v0.12)
The classroom companion adds a small wrapping group of category buttons with explicit pressed state. Pale selected surfaces use existing tokens. Empty states explain how to add the missing kind of evidence; filtering never changes progress or implies AI review.

## Learning navigation and orientation (v0.15)
One shared navigation component maintains the same order across the workspace, goals, roadmap and progress: conversation/board, skills/goals/path/progress, then preferences. Classroom retains its contextual lesson outline. Header display controls and a compact account disclosure replace repeated horizontal links. Accepted roadmaps surface the next lesson, effort and honest self-reported status; draft revisions show no inherited progress. Existing gradients, typography, shadow-only fields and GSAP/Lenis owners remain. Mobile expanded navigation is viewport-bounded so preferences remain reachable.

## Public product tour (v0.17)
The landing page uses the existing type and slate/navy vocabulary at a larger scale. A pale citrus/sky stage frames an illustrative four-screen application tour; a dark navy closing section anchors the signup action. Tour screens are selected explicitly and contain no fake testimonials, live-response claims or account data. GSAP owns a single entrance sequence, a scroll-linked frame reveal and short scene transitions. DisplayPreferences remains the sole Lenis owner. Sun/moon replaces the three-mode control; visible motion switches are removed while system reduced motion and prior accessibility preferences remain respected.

Finish review: desktop and narrow layouts inspected; tour selection, anchor focus, returning-user navigation and error-free route cleanup verified. No raster assets introduced. Direction achieved for this release; real AI behavior remains subject to API setup and implementation.

## Workspace palette — v0.18
User-selected rich violet actions and aubergine navigation, citrus selection, green progress, and orange highlights. Light reading surfaces stay neutral; dark mode uses plum surfaces. Fields retain borderless soft shadows. Navigation labels and icons communicate selection alongside color.
