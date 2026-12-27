# Sii guild add-on for 3Klient

Install `3Klient.mpackage` first, then install `siibot3k.mpackage` in the same profile. The add-on responds to MIP changes in HP, SP, fortitude, and control. It evaluates automatic `assault` once per confirmed server combat round, with the latest SP and control and a live opponent. Some legacy guild checks still use the optional plain-text HP-bar triggers. Automatic `assault` also requires a current opponent confirmed by 3Klient. A killing blow to that opponent blocks further casts until the game reports a new engagement.

- Automatic guild commands are enabled by default. Use `/sii off` to disable them and `/sii on` to re-enable them. Your choice stays in effect across reconnects while the profile is open.
- `/healBot` toggles automatic HP recovery while Sii automation is enabled. The regeneration bands include their lower cutoffs at 99%, 95%, 90%, 85%, and 80%.
- Sii reads `BR:` (Blood Rush) and `R:` (Root) charges from MIP guild lines or the corresponding plain-text status lines when shown. Sii runs its combat-start sequence, including available Blood Rush and Root buffs, on the first confirmed round with automation enabled. If you enable automation during a fight whose opener was skipped, it runs on the next confirmed round. Charges reported after the opener can be used in the next encounter.
- When automation is enabled, fortitude below 100 triggers emergency recovery in or out of combat. A reading of at least 100 re-arms recovery. Current fortitude is enough to run the check when MIP has yet to report a maximum.
- `/startBubble <target> <threshold>` and `/stopBubble` send manual bubble commands. Automatic reapplication requires Sii automation to be enabled.
- `/tank <name>` selects the tank. Corpse handling uses the current Mudlet character name.
- Set `Siibot3k.config.wakeTarget` in a profile script if you want automatic alerts to wake a particular character.
- Use the `Siibot3k` namespace for Lua calls, for example `Siibot3k.printEnv()`.

Review the commands and thresholds before enabling automation in a new profile.
