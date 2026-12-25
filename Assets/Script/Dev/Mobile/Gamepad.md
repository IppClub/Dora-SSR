# Go UI controller navigation

Uses Dora's SDL-mapped controller names (Xbox-style A/B/X/Y). Gamepad navigation
shares the existing touch actions; it does not generate mouse events or send LLM
requests independently.

| Screen | Controls |
| --- | --- |
| Feed | D-pad or left stick: focus buttons; press Up again at the top or Down again at the bottom to browse cards; LT/RT: previous/next card; A: activate; X: Remix; Y: filters in Discover or new project in Local; LB/RB: Discover/Local; Start: game index; Back/Select: settings; press the right stick to expand/collapse a long description and tilt it to scroll; B: close open menu or return to traditional UI |
| Discover game index | Y opens filters. Move with the D-pad or stick, toggle a tag with A and switch pages with LB/RB. Start applies the intersection and B cancels. X restores all games. Selected tags keep a checkmark while the thin focus ring follows the controller. |
| Remix and dialogs | D-pad/left stick: move focus; A: activate/focus input; B: dismiss input first, then return/close; right stick up/down: scroll messages, questionnaire options, or workspace lists |
| Play | Back/Select + Start/Menu: reveal exit; repeat while visible to exit; B: collapse; auto-hides after 3 seconds |

Only the top visible Go screen handles UI actions. Focus survives redraws and
modal navigation; hidden and disabled controls are skipped. Left-stick deadzone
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
