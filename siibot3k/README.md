# Sii guild add-on for 3Klient

Install `3Klient.mpackage` first, then install `siibot3k.mpackage` in the same profile. The add-on uses 3Klient's round event and MIP vitals to read HP, SP, fortitude, and control. Some legacy guild checks still use the optional plain-text HP-bar triggers. Automatic `assault` also requires a current opponent confirmed by 3Klient. A killing blow to that opponent blocks further casts until the game reports a new engagement.

- `/sii on` enables automatic guild commands for the current connection. `/sii off` disables them. A disconnect clears the opt-in.
- `/healBot` toggles automatic HP recovery while Sii automation is enabled.
- `/startBubble <target> <threshold>` and `/stopBubble` send manual bubble commands. Automatic reapplication requires `/sii on`.
- `/tank <name>` selects the tank. Corpse handling uses the current Mudlet character name.
- Set `Siibot3k.config.wakeTarget` in a profile script if you want automatic alerts to wake a particular character.
- Use the `Siibot3k` namespace for Lua calls, for example `Siibot3k.printEnv()`.

Review the commands and thresholds before enabling automation in a new profile.
