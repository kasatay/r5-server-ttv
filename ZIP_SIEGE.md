# ZIP and Rooftop Siege — server test build

Use a private session for the first boot. This branch changes server scripts only. Keep the live generated scene file and local server configuration. For a first install, copy the six files below to their matching paths under the server platform directory and restart the dedicated server. When upgrading from `a8fced0`, only the two files labeled unchanged can be skipped.

- `scripts/vscripts/scripts.rson` (unchanged)
- `scripts/vscripts/gamemodes/fs_tdm/_gamemode_fsdm.nut`
- `scripts/vscripts/gamemodes/fs_tdm/_fs_siege.nut`
- `scripts/vscripts/gamemodes/fs_tdm/_fs_showroom.nut` (unchanged)
- `scripts/vscripts/mp/pintelemetry.gnut`
- `scripts/vscripts/mp/tracker/utility.nut`

Keep scripts in UTF-8 without BOM. To roll back, restore the matching scripts and manifest together and restart. The tracker scripts depend on the HUD function in the main script. The monitor is optional.

## Offline playtest log

For an update from `de1ca14` or `5a9dc8e`, update both `_fs_siege.nut` and `_gamemode_fsdm.nut` under `scripts/vscripts/gamemodes/fs_tdm/`. From `0a28eec`, only `_gamemode_fsdm.nut` changes on the server. Restart the server after updating. Open [tools/ttv_checklist.html](tools/ttv_checklist.html) from your local checkout in a browser. The checklist covers 26 solo tests, 22 two-player tests and five larger-session tests. Notes and marks stay in local browser storage where supported. Export a TXT copy before closing. No web server or additional game files are required.

## Test order

1. Check startup for script errors. Test a normal DM death, a shield break with and without stim, kill and assist healing, a saved loadout, a personal duel and a 2v2 countdown. Wait through two quick deaths to check for stale respawns.
2. Run `fun_1v1zip 120 now` from the owner console. Try both inputs, an odd player count and a disconnect. Expect a fixed overhead TTV view across realms with a 30% gray tint. One top banner explains automatic matching and includes the last result and duration. It should stay visible without blinking and disappear when a bout starts. Check the first-person view on both clients. At 120s the queue closes. Finish one fight normally and stall another past 30s of total bout age. Verify personal loadouts and realm assignment. Running the command without arguments stops an active ZIP.
3. Run `/show ttv`, then `/invite <unique nickname prefix>` as owner. The guest must be alive and available in DM or REST. Move the group with `/show con`. Use `/room <message>` for group discussion. Regular chat still follows game chat rules. Guests leave with `/back`. The host's `/back` closes the room. Test both low and high graphics settings with a separate DM client observing the same building.
4. Check the holiday corner before saving. The old built-in display is disabled. A loader filter skips the small 0.2369-scale duplicate, spinning tree, skirt, wreath, coins, glasses and wine inside 105 units of the display. The larger static tree, star and Nessies stay. Back up your live scene before using `!ssave` because saving replaces the selected scene with the currently loaded objects.
5. For a first siege, use `/siege 48 2450` in owner chat and have at least one regular player present. `/siege` toggles a forced finale for this round. **`/siege endround` shortens the current round to about 35 seconds and forces the finale.** Use this last command only when everyone is ready to end the round. The existing `swarm_clear` owner console command stops a running siege and ends the round.
6. Have players in REST, a duel and spectator mode. Verify the roof lineup, five-count, PvP suppression, spider damage, grappling, switching spectator targets and one `/aid` per eliminated player. Late arrivals watch only. Verify early defeat with the owner in admin mode, then a survivor win in another round. Compare the DM scoreboard before and after the siege.
7. Save the first script error with file and line, any `[SIEGE]`, `[ZIP]` or `[BG THREAD ERR]` entries and a short recording from the roof. Check client frame time, server frame time and disconnects before raising the cap.

## Checking the ZIP queue view

- Start `fun_1v1zip 20 now` solo. The console logs the selected camera position as `[ZIP] Queue overview`. Verify chat, the top banner and the return to first person. Test `/rest` and manual cancellation in separate runs.
- With two players, trade wins and check both perspectives. A quick pairing may last less than a second in the queue. The camera must never delay matchmaking. Verify the next duel shows only its own realm and both players are visible, solid and able to move.
- With three players one can watch a live duel. With five, check visibility across two concurrent bouts. Check disconnect, automatic event end and a transition to Siege. Save a screenshot of the view if the roof obscures all action.

## Checking the countdown, chat and routes

- The stock TTV client displays its own five-second start timer. Check for one frame with changing digits, then one survival warning. Confirm that text chat and `/room` still work. Check `/help` and `/top` in the HUD. Use `/more` to read additional pages outside Siege.
- To capture one route report, run `/siege 48 2450`, then `/siege endround` in an active private round with over 36 seconds left and P21 enabled. An owner playing normally counts as a participant. Admin observers do not count. The second command cuts the round short. No Python process or `/monitor` is needed.
- After a forced Siege or a Siege started with the monitor on, check the modification time of `scripts/vscripts/siege_report.txt`. Each capture replaces the previous report. This file contains aggregate NPC counts, geometry and timings only. Keep the separate raw monitor feeds and logs private.
- During the freeze the server checks up to 25 wall entries, retrying missing ones with solid props included. Zero entries means native navigation took over. The report compares original assignments with first observed wall and roof positions, grouped by the nearest entry. Samples count currently live spiders by the furthest stage seen. A time of -1 indicates no observation. The v3 director gives a spider at most one ground waypoint before pursuit. It leaves motion, traversal and animation to the native motor. Some spiders start with a side approach using the two walls where the v2 run recorded climbs. Stalled spiders can try another side or a short detour around a nearby player. A projected goal is a candidate on the NPC navigation mesh. It does not guarantee a connected path.
- Compare a short roof recording with the report. Broad assignments followed by concentrated arrivals suggest an approach problem. Broad wall arrivals followed by concentrated roof arrivals suggest a climb problem. The measurements sample positions in batches and can miss brief crossings.

## Load test and interpretation

1. Preserve a new v3 report at 48 and 2450 for comparison. In the previous v2 sample the first wall observation was at 9.0s, the first roof observation at 20.5s, and 15 of 48 live spiders had reached the roof by the last sample. All recorded climbs were on side walls. Compare the same player position before trying the icicles.
2. In separate rounds try `/siege 96 2450`, then `/siege 160 2450`, using `/siege endround` after each setting. The existing limit of 160 minus connected players allows at most 159 total NPCs solo and 158 with two. Other NPCs consume that budget. Stop on frame spikes, disconnections or script errors. Restore `/siege 144 2450` or restart afterward.
3. Save a separate copy of each report before the next test. Compare peak spiders, total NPCs, observed wall and roof times and the number stationary for two seconds. Stationary counts can include attackers. The longest step gap measures game time between director updates. Use the server console for actual frame time and the client for FPS.

## Tuning

- Automatic ZIP draws a start target in each of 13–32% and 58–79% of a round. At least eight eligible players, an available arena, cooldowns and sufficient remaining time are required. Manual runs do not consume automatic slots. A mixed pair requires five seconds of waiting by **both** players. Input type is an estimate based on both axes. Post-bout stats show duration only.
- ZIP KING counts DM kills within 0.95s of dismount while airborne or 0.42s after a quick landing. Riding kills do not count.
- Siege uses P21, a 50% roll, 5s staging and 30s survival. The red grade uses the outside-ring LUT. Client settings control the final appearance and warning text color.
- `/siege <cap> <distance>` changes the next wave settings until a server restart. Defaults are 144 and 2450 map units. Effective total NPC budget is the lower of the chosen cap and the existing dynamic limit. The setting is clamped to 1–160 and distance to 800–3500. Up to five spawns and twelve steering updates run per eligible step. The server counts other NPCs. Never use 180 as a target. NPC navigation, arrival time and stability need live validation.
- Watch `[SIEGE] First arrival` for the first observed arrival near a wall entry. For example, with 2450 units and 6s measured, try 3200 units and measure again. Increase the budget gradually. Guards and queens have larger models and more HP. A queen kill grants five seconds without reloading. The highest spider count among survivors wins. The first survivor in server order wins a tie.
- Showrooms 56 and 57 have independent, non-solid preview panels. The three palettes cycle every eight seconds. They demonstrate surface glow, not dynamic room illumination. The preview does not edit Studio saves.

## Optional local monitor

Python 3.10+ and the standard library are enough. From the platform folder run `python tools/ttv_monitor.py`, then toggle `/monitor` in owner chat. It starts disabled on server boot. The game writes eight rotating local text files under `scripts/vscripts/ttv_feed_*.txt`, about one update every three seconds. They contain account IDs, names and recent public chat. Protect these files and remove them after testing if needed. The companion should run continuously. It cannot recover long gaps from this short buffer.

Run `python tools/ttv_monitor.py --report` for time-normalized exit rates, post-event exits, idle starts, AFK and completed session summaries. The local SQLite database stores observed account hashes, aggregate inputs and exit timing. Session summaries exclude players already online at monitor startup. The first observed join is the start of local history. A server restart or monitor interruption may miss a session. Correlation with an event does not establish a cause.

Alerts are review requests. No automatic penalties are applied. Rules cover 20 DM kills without dying, four distinct chat reporters in 120 seconds, and over 60% eligible hits on at least 120 selected automatic shots during a first observed player's initial five minutes. Close, stationary, non-player and special-event hits are excluded. This conservative ratio differs from weapon accuracy.

By default alert reasons stay on the local console. Only set the process environment variable `TTV_MACRODROID_URL` if you want to send the alert and up to five minutes of observed public chat to your own HTTPS endpoint. The receiver must accept a JSON POST with `time`, `reason` and `chat`. Configure the matching MacroDroid action or relay on your device. Keep the endpoint out of the repository. No delivery retry or historical chat backfill is provided. Run `python -m unittest discover -s tools -v` for offline tests.
