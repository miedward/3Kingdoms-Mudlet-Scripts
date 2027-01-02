# 3Klient for Mudlet

3Klient adds MIP vitals, guild status, chat, and tells to Mudlet profiles connected to 3Kingdoms. The repository also contains the optional [Sii guild add-on](siibot3k/README.md) and the separate [Farming3k package](farming3k/README.md).

## Install and connect

1. Install `3Klient.mpackage` in your 3Kingdoms profile using Mudlet's Package Manager.
2. Log in or reconnect. The package starts MIP on the 3Kingdoms welcome message. If you install while connected, 3Klient shows a reminder to enter `startMIP` after login. This starts vitals and chat immediately if you were already logged in. Remove the old `dumbFudge` package if you installed it for reconnects.
3. Incoming MIP chat and tells appear in the dockable chat monitor. It filters gold divvy spam and the repeated combat notices that a target looks visibly weaker or more vulnerable. Vitals, guild lines, enemy status, and XP progress appear in the adjustable vitals window. The XP bar sits below the four left-column vitals gauges and shows progress through the current level. 3Kingdoms can suppress the plain-text HP bar while MIP is active.

Use Mudlet 4.20 or later as the target for repository installation. A live 3Kingdoms smoke test on the Mudlet versions you intend to support is part of release verification.

## MIP coverage

The handshake uses the 3Kingdoms `3klient` command and requests line feeds. The receiver checks the current session code and counts the three-letter opcode as part of the frame length. It can reassemble a marker, header, or payload split across multiple Mudlet lines. It hides complete frames for the current session, including opcodes it does not act on, and preserves surrounding game text. The receiver can also recover shortened `HAA` and `HAB` payloads after Mudlet strips ANSI formatting. It leaves foreign frames, invalid headers, and ambiguous fragments visible. Incomplete fragments expire after one second.

| Frames | Behavior |
| --- | --- |
| `FFF` | Merges HP, SP, both guild-point pools, both guild lines, and enemy name and health. Accepts Portal's compact form (for example `A322~B472`) and the alternating field/value form used by this project's earlier parser (`A~322~B~472`). The attacker image identifier is exposed as `vitals.attimg`. The Spellbound extension `N` is exposed as `vitals.roundcount` when the server sends it. |
| `BCA` | Updates `vitals.xpTotal`, `vitals.xpLevelStart`, `vitals.xpNextLevel`, and `vitals.level`. The gauge fills as total XP advances from the current level's XP threshold to the next level's threshold. |
| `CAA`, `BAB` | Displays chat and incoming and outgoing tells while preserving empty fields and the message body. |
| `AAC`, `AAF`, `BAE` | Updates the vitals window title with reboot time, uptime, and lag as each value arrives. |
| `BAH` | Uses the server room ID and short title as the primary room data. If the short includes an exit list, sends the complete room data to the mapper immediately. |
| `BAD`, `DDD` | Older servers can supply a room title and exits separately. A `DDD` frame also supplies exits when a `BAH` short omits its exit list. |

The package acts on eight of the 24 top-level message types in [Portal MIP v9](https://www.gameaxle.com/PortalMIP9.pdf). It silently discards media, download, file-transfer, and editing opcodes. It also hides other unhandled opcodes, including Windows Portal gauge masks and captions.

For party chat, the receiver restores line boundaries inside a split message body, following the newline counting convention observed by the [Spellbound MUSHclient plugin](https://sourceforge.net/p/threekingdoms/code/ci/master/tree/Spellbound/). Other split payloads are joined at the frame's declared length. Complete Slime Event chat can also be recovered when the displayed frame is one byte short.

## Script integration

- Read the current values from `ThreeKlient.mip.vitals` and use `ThreeKlient.mip.hasEnemy()` for combat state. A killing blow to your current target clears it immediately. A repeated MIP report for that target is ignored until the server sends a target clear. A different MIP target can start combat immediately. Cached protocol state clears when connecting, disconnecting, or restarting MIP.
- Subscribe to `ThreeKlientCombatChanged` to receive the current and previous target names. An empty name indicates no active target.
- Subscribe to `ThreeKlientCharVitals` for composite updates, `mip.vitals` for server status, and `ThreeKlientSessionReset` for session resets.
- Subscribe to `ThreeKlientMIPRound` for the first observed server round count and each change, including resets to zero.
- Subscribe to `ThreeKlientCombatRound` for per-round guild actions. Named handlers receive the event name, the positive server round number, the current opponent, and the encounter ID. Duplicate or older counts produce no round event. The event fires after vitals are merged. Use `ThreeKlient.mip.isCurrentCombatRound(round, target, encounterId)` immediately before sending a combat command if the handler can be delayed or interrupted.
- A matching killing blow, an enemy clear, or an `N = 0` update ends the active round sequence immediately. A client timer does not synthesize missing rounds.
- Room data is available as `ThreeKlient.mip.roomId` (the server ID as a string), `ThreeKlient.mip.room` (the short title), and `ThreeKlient.mip.exits` (an array of exit commands). Once a session supplies `BAH`, it takes precedence over legacy titles. For an initialized mapper, 3Klient supplies the room name and exits via `map.prompt` and raises `onNewRoom`.

## Optional gameplay tools

The speedwalker and combat stepper include routes for common 3Kingdoms areas. Use `/dirs` to list travel destinations, `/go <destination>` to travel, and `/home` to use the selected destination's return route when one is available. Starting valid travel stops an active hunt. The stepper starts when you invoke `/hunt` and stops with `/stop` or on disconnect. MIP room shorts and exit frames arm the room scan. The colored room title is a fallback, and the mob and player color checks still identify occupants. The stepper completes one pending room scan on a Mudlet-recognized prompt or the fallback `stepperBot.promptPattern`, which defaults to a line containing only `>` with optional trailing whitespace. Combat pauses the stepper, including when a room listing says a mob is already attacking you. Automatic movement resumes after a matching killing-blow message. If a fight ends without one, use `/hunt` to restart once MIP shows no active opponent. If the game reports that an attack target is missing, it scans the room again and skips that target until it moves or finishes another fight. Set `stepperBot.partyMembers` to the lowercase names of your party members and named followers before using it. The stepper skips rooms containing a player outside that list. Edit `stepperBot.badmobs` to adjust which mobs it skips.

Install the Sii add-on after 3Klient if you play that guild. Its automatic command sending is enabled by default. Enter `/sii off` to disable it. See the [Sii README](siibot3k/README.md) for the controls.

## Damage tracking with the Numbers VAF

If your 3Kingdoms character has the **Numbers VAF** enabled, 3Klient can summarize the damage your character deals. It reads combat lines such as `You hit training dummy 3 times for 1,200 damage.` from the main console. [3Kingdoms VAF rewards](https://3k.org/support/vafs/index.php)

- `/dmg` shows session totals, a session breakdown by target name, and the current fight or most recently completed fight.
- `/dmg reset` clears the session totals and most recent completed fight. Use it before comparing two weapons or setups.

The trigger accepts both `1 time` and plural `times` reports. Each report adds the damage and hit count shown by the game. The **attacks** count is the number of reports. For example, three hits for 1,200 damage on one line contribute one attack and one damage sample of 1,200.

Zero-damage reports count as attempts and are included in the minimum, maximum, average, and population standard deviation. The summary breaks out zero-damage attacks and shows the average on damaging attacks when both kinds are present. These counts reflect the reports Mudlet receives, so an attempt without a matching message is absent.

A matching killing blow or a combat clear starts a one-second window for the final damage report. A new fight closes the previous record sooner. Unrelated kills leave the active damage record open. Session totals stay in memory across reconnects until you reset them or close the profile.

## Build and release

Run `lua5.1 tests/regression.lua` from the repository root. CI checks Lua syntax, runs the regression tests, builds all three `.mpackage` files with Muddler, and uploads them as workflow artifacts. Before releasing, test a fresh Mudlet profile through install, login, reconnect, uninstall, and reinstall. Verify gauges, chat, tells, and a basic Sii session against live 3Kingdoms traffic.

For a release, set the same version in the 3Klient and Sii `mfile` manifests and push the matching `v<version>` tag. GitHub Actions publishes the packages to that tag. The [Mudlet Package Repository](https://github.com/Mudlet/mudlet-package-repository#submit-a-package) accepts the built archive through its upload page or a pull request.

## License

The original 3Kingdoms-Mudlet-Scripts code is available under the [MIT License](LICENSE). Each Mudlet package includes a copy. The bundled Portal MIP specification is provided under its own terms.
