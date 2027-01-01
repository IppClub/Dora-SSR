# Go UI controller navigation

Go uses Dora's SDL controller names (Xbox-style A/B/X/Y). Controller and touch input
share actions. To switch layouts, press Back/Select, open **Go layout**, select
**Mobile** or **Handheld** with Left/Right and confirm with A. B cancels. Go
remembers the layout independently of Classic UI and the current game.

| Screen | Controls |
| --- | --- |
| Both layouts | LB opens Discover and RB opens Local. Start opens the game index. Back/Select opens settings. X opens Remix, Edit or Source when available. Y opens filters in Discover or creates a project when filters are unavailable. |
| Mobile | D-pad or left stick moves between buttons. A activates the focused button. Press Up at the top or Down at the bottom to browse cards, or use LT/RT. Press the right stick to expand a long description and tilt it to scroll. |
| Handheld | Up/Down selects a game. Left/Right or LT/RT changes pages. A plays or downloads the selected game. Scroll the description with the right stick. In Local, press the left stick (L3) or open **Settings → Manage game** for project actions. |
| Game index | Up/Down moves through games. Left/Right jumps by initial or moves between header buttons. LB/RB cycles through Back, Filter, the list and Refresh when available. From the list, RB jumps directly to Refresh. A activates the focused control. In Discover, X refreshes and Y opens filters. B returns to the library. |
| Filters | Move by row and column with the D-pad or left stick. A toggles a tag or activates the focused button. LB/RB changes pages. Start applies the intersection, X resets the draft and B cancels. Checked tags remain selected when the focus ring moves. |
| Remix and dialogs | D-pad or left stick moves focus. A activates a control or focuses an input. B dismisses the input first, then goes back. The right stick scrolls messages, questions or files. |
| Play | Press Back/Select + Start/Menu to reveal Exit. Repeat while visible to exit. B collapses the control. It also hides after three seconds. |

Only the top visible Go screen handles UI actions. Focus survives redraws and
modal navigation. Hidden and disabled controls are skipped. Left-stick deadzone
is 0.55 with a 0.38-second initial repeat delay and 0.13-second repeat interval.
In dialogs and Remix, LB/RB cycle through the visible controls in either direction.
Disconnect/background clears held navigation. Typing uses the existing platform
IME/system keyboard and clipboard controls, not a new on-screen keyboard.

During play, ordinary buttons never activate Go's exit control. Controller events
are broadcast by Dora, so the running game can also observe the exit chord.

## Testing

Run `xmake test-suite --repo=../Dora-Example --case=go-ui-gamepad` with the native engine and the
Web IDE disconnected. The suite walks the direction and shoulder-button routes
and exercises actions against fixtures. Read `go-ui-gamepad-results.json` under
the app's writable path. Dora-Example's `Test/Mobile/README.md` covers the desktop
SDL virtual controller and additional navigation tests.
