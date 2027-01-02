# Farming3k for Mudlet

Install `Farming3k.mpackage` in your 3Kingdoms profile. Use it on one plot at a time.

- Enter `farm` to identify a sprout in the current plot, or `farm <crop name>` to select a recipe directly.
- Enter `farm pause` to suspend treatments and `farm resume` to continue. The crop's growth rounds still count while paused.
- Enter `farm stop` to stop automation and release the claim. A harvest message collects and stashes the crop before releasing the claim. A plant death releases the claim immediately.
- Enter `buysupplies 1`, `buysupplies 2`, or `buysupplies 3` for simple, standard, or complex supplies.

## Experiment mode

Enter `farm experiment on` before starting a crop. Use `farm experiment status` for the current log path and `farm experiment off` to stop logging. Each run gets its own CSV in the Mudlet profile directory. Enabling logging during a run starts a partial log at its current round.

- The CSV records UTC time, event sequence, crop, round, event, source, and value. Round 0 is planting. Each growth, neutral, or shrink message advances the log's round before the next treatments.
- Soil descriptions and instrument replies are recorded as raw text, preserving readout wording and case. The mode listens for readings you or the recipe request. It sends no extra probes.
- The log captures treatment and probe commands sent through Mudlet, including manual commands and the exact `little`, `some`, or `lots` doses. It records mskill scores in the round where they arrive. If a score lands next to a round boundary, use the event sequence to interpret it.
- Pausing the farm keeps logging active. Harvest, death, stopping, and disconnect close the log.

The package includes recipes for green pepper, new potato, and boysenberry. Crop recipes define their startup and growth actions through the shared `Plant` methods.
