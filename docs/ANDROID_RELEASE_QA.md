# Android Release QA Checklist — Parvaz

This checklist is a release gate for the Godot Android build. It is intentionally separate from gameplay code so it can be reviewed without changing the game while another contributor is working on it.

## 1. Automated checks

- [ ] Open the project with the pinned Godot 4.4.1 version.
- [ ] Run the existing headless UI smoke test:
  `godot --headless --path godot --script res://tests/mobile_ui_smoke.gd`
- [ ] Run a headless project startup check and fail the build on script parse errors.
- [ ] Export the Android preset and verify that the APK exists and is non-empty.

## 2. Physical Android device checks

- [ ] Install the APK on a real Android phone; cold-launch it three times.
- [ ] Confirm the first screen is the Persian main menu, not a blank/black screen.
- [ ] Tap every menu item: campaign, hangar, settings, help, achievements, and back.
- [ ] Verify all controls respond to touch, including pause and dash; tapping UI must not steer the aircraft.
- [ ] Start a mission, steer continuously, release the touch, and verify movement stops as intended.
- [ ] Open Android system Back while playing and while viewing each submenu.
- [ ] Background and resume the app; confirm it returns to a valid state without duplicate audio or frozen input.
- [ ] Rotate is not required if the game is portrait-locked; verify the intended orientation is enforced.
- [ ] Test on a smaller screen and a device with a different aspect ratio; check clipping and unreachable buttons.

## 3. Gameplay and persistence

- [ ] Complete a mission and verify stage progression/unlocks.
- [ ] Close and relaunch the app; verify credits, selected aircraft, settings, and campaign progress persist.
- [ ] Verify locked aircraft/stages cannot be selected.
- [ ] Check pause/resume, game-over, victory, and restart flows.
- [ ] Play for at least 10 minutes and watch for frame-rate drops, overheating, memory growth, or audio glitches.

## 4. Release artifact

- [ ] Confirm package ID is `com.abolfazl.neonsurvivor` and app label is `Parvaz`.
- [ ] Confirm the exported APK targets the intended Android architecture(s).
- [ ] Verify the APK installs and launches on the minimum supported Android version.
- [ ] Record the tested commit SHA, Godot version, device model, Android version, and APK artifact link in the release notes.

## Known review item

Pull request #3 proposes Android touch-to-mouse emulation and filtering UI-button touches from gameplay movement. Verify that this fix (or an equivalent implementation) is present in the release commit and test it on a physical device before shipping. Do not assume a successful headless test proves touch behavior works on hardware.
