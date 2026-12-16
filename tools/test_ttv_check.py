from pathlib import Path
import os
import tempfile
import unittest
from ttv_check import summarize


class LocalCheck(unittest.TestCase):
    def test_recent_only(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self.assertIn("не найдены", summarize(root)[-1])
            for i in [1, 2]:
                path = root / "logs" / str(i) / "server.log"
                path.parent.mkdir(parents=True)
                path.write_bytes(b"SERVER SCRIPT COMPILE ERROR secret-name\n"
                                 b"AI node graph 'maps/graphs/mp_rr_desertlands_holiday.ain' is out of date\n")
                os.utime(path, (i, i))
            report = "\n".join(summarize(root))
            self.assertNotIn("secret-name", report)
            self.assertIn("граф holiday — 1", report)
            self.assertIn("компиляции сервера — 1", report)


class SiegeScripts(unittest.TestCase):
    def test_front_and_routes(self):
        path = Path(__file__).resolve().parents[1] / "scripts/vscripts/gamemodes/fs_tdm/_fs_siege.nut"
        script = path.read_text(encoding="utf-8")
        spawn = script.split("bool function SiegeSpawn(")[1].split("bool function SiegeFlank(")[0]
        self.assertIn("slot.entry = SiegeNearest( slot.spawnPos, true, false )", script)
        self.assertNotIn("SiegeSideRoute", script)
        self.assertIn("if( band == 0 ) depth += 420.0", spawn)
        self.assertNotIn("slot.orderUntil", script)
        self.assertIn("SiegeCheckFace( entry, ignore )", script)
        self.assertIn("pos.z - slot.sampleZ", script)
        self.assertIn("if( siege.capture ) SiegeReadMotion()", script)
        self.assertIn("sp.GetCurrentSequenceName()", script)
        self.assertNotIn("NPC_DISABLE_SENSING", script)
        self.assertNotIn("SiegeWaypoint(", spawn)
        self.assertIn("siege.climbed[slot.band]++", script)
        self.assertIn("siege.visible[slot.band]++", script)
        self.assertIn("slot.onRoof = true", script)
        self.assertNotIn("slot.patrol", script)
        self.assertNotIn("wing", spawn)
        self.assertNotIn("sp.SetVelocity(", script)
        self.assertNotIn("sp.SetOrigin(", script)
        self.assertIn("siege.descended++", script)


class SoloDiagnostics(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.root = Path(__file__).resolve().parents[1]
        cls.main = (cls.root / "scripts/vscripts/gamemodes/fs_tdm/_gamemode_fsdm.nut").read_text(encoding="utf-8")

    def routine(self, name):
        return self.main.split(" function " + name + "(", 1)[1].split("\n}", 1)[0]

    def test_installation(self):
        # No local logs are needed to check the installation.
        with tempfile.TemporaryDirectory() as tmp:
            scripts = Path(tmp) / "scripts/vscripts"
            target = scripts / "gamemodes/fs_tdm"
            target.mkdir(parents=True)
            for name in ("_gamemode_fsdm.nut", "_fs_siege.nut", "_fs_showroom.nut", "_fs_spider_lab.nut"):
                (target / name).write_bytes((self.root / "scripts/vscripts/gamemodes/fs_tdm" / name).read_bytes())
            (scripts / "scripts.rson").write_bytes((self.root / "scripts/vscripts/scripts.rson").read_bytes())
            report = "\n".join(summarize(Path(tmp)))
            self.assertEqual(report.count("UTF-8 без BOM"), 4)
            self.assertIn("все четыре", report)
            self.assertNotIn("отсутствует", report)
            (target / "_fs_showroom.nut").write_bytes(b"\xef\xbb\xbf//old")
            stale = "\n".join(summarize(Path(tmp)))
            self.assertIn("обнаружен BOM", stale)
            self.assertIn("отсутствует признак v6", stale)

    def test_log_positions_are_filtered(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "logs/run/native.log"
            path.parent.mkdir(parents=True)
            path.write_bytes(b"private-string _gamemode_fsdm.nut line [123] column [4]\n_private.nut line [43]")
            result = "\n".join(summarize(Path(tmp)))
            self.assertIn("_gamemode_fsdm.nut, строка 123", result)
            self.assertNotIn("private", result)

    def test_camera_and_combat_share_path(self):
        close = self.routine("FS_ZipCloseView")
        self.assertLess(close.index("st.needsCodeRespawn = true"), close.index("p.StopObserverMode()"))
        for name in ("FS_ProbeTick", "FS_Zip1v1_StartBout"):
            self.assertIn("FS_ZipPrepareFighter(", self.routine(name))
        enter = self.routine("FS_ZipPrepareFighter")
        self.assertLess(enter.index("st.zip1v1InQueue = false"), enter.index("_HandleRespawn( p )"))
        self.assertIn("st.needsCodeRespawn", enter)
        self.assertIn("FS_ForceCombatReadyFor1v1", enter)
        self.assertIn("!st.needsCodeRespawn", self.routine("FS_ZipReturn"))
        self.assertIn("st.zipViewSession != session", self.routine("FS_ZipShowView"))

    def test_sample_is_solo_and_restores_health(self):
        sample = self.routine("FS_ProbeSample")
        for guard in ("!FS_IsOwner( p )", "GetPlayerArray().len() != 1", "hp < 50", "st.inFairSpawn"):
            self.assertLess(sample.index(guard), sample.index("p.TakeDamage("))
        self.assertIn("p.SetHealth( hp )", sample)
        self.assertIn("p.SetShieldHealth( shield )", sample)
        self.assertIn("GetPlayerArray().len() != 1", self.routine("FS_ProbeTick"))
        self.assertIn("FS_ProbeEndZip()", self.routine("FS_ProbeFinish"))
        self.assertIn("FS_Duel_FreeRealmSlot", self.routine("FS_ProbeEndZip"))
        self.assertIn("FS_EndZip1v1Event( false )", self.routine("FS_ProbeEndZip"))

    def test_zip_auto_windows_and_recheck(self):
        self.assertIn("bool autoZipEnabled = true", self.main)
        scheduler = self.routine("FS_TickAutoRoundEvents")
        self.assertIn("bool canZip = s_custom.autoZipEnabled &&", scheduler)
        self.assertIn("s_custom.zipRuns < 2 && zipEligibleN >= 8 && gapZip", scheduler)
        self.assertIn("float durZip = 120.0", scheduler)
        self.assertIn("s_custom.autoZipPending = true", scheduler)
        pending = scheduler.split("if( s_custom.autoZipPending )")[1].split("else FS_StartZip1v1Event")[0]
        self.assertLess(pending.index("eligible < 8"), pending.index("FS_StartZip1v1Event"))
        self.assertIn("if( s_custom.zip1v1Active ) s_custom.zipRuns++", pending)
        self.assertIn('!s_custom.autoEventsEnabled || s_custom.pendingLongEvent != ""', scheduler)

    def test_search_hud_precedes_view_and_closes_even_for_instant_pairs(self):
        enter = self.routine("FS_Zip1v1_EnqueuePlayer")
        self.assertEqual(enter.count('eMsgUI.WAVE, "SEARCHING...", ""'), 1)
        self.assertLess(enter.index("now < s_custom.zip1v1EndTime"), enter.index("SEARCHING..."))
        self.assertLess(enter.index("SEARCHING..."), enter.index("thread FS_ZipShowView"))
        self.assertIn("st.zip1v1RespawnUntil", enter)
        self.assertIn("readyAt - Time()", self.routine("FS_ZipShowView"))
        self.assertNotIn("LocalEventMsg", self.routine("FS_ZipShowView"))
        close = self.routine("FS_ZipCloseView")
        self.assertLess(close.index("eMsgUI.QUICK"), close.index("if( st.zipViewActive )"))
        self.assertNotIn("Queued. Next duel", self.main)

    def test_zip_command_routing(self):
        chat = self.routine("FS_ProcessChatCommand")
        self.assertLess(chat.index("FS_ZipCombatCommand("), chat.index('if( cmd == "active" )'))
        self.assertIn("if( leavingZip ) FS_Zip1v1_HandlePlayerLeave( player, false )", chat)
        route = self.routine("FS_ZipCombatCommand")
        for cmd in "fight dm back unrest active rest chill peace afk leave quit exit end".split():
            self.assertIn(f'cmd == "{cmd}"', route)
        for token in ("!s_custom.zip1v1Active", "st.zip1v1InQueue || st.zip1v1Realm != -1",
                      "Time() >= s_custom.zip1v1EndTime", "FS_TDM_HandlePlayerLeave(", "FS_Duel_HandlePlayerLeave(",
                      "FS_SetPlayerContentsPeaceful( player, false )", "FS_Zip1v1_IsEligible("):
            self.assertLess(route.index(token), route.index("FS_Zip1v1_EnqueuePlayer("))
        for token in ("GrantSpawnImmunity", "_HandleRespawn(", "TpPlayerToSpawnPoint("):
            self.assertNotIn(token, route)
        self.assertIn("if( !s_custom.zip1v1Active ) FS_TDM_TickQueue", self.main)

    def test_no_chat_output(self):
        for name in ("FS_ProbeCommand", "FS_ProbeRow", "FS_ProbeTick", "FS_PadSample", "ClientCommand_CheckCollision"):
            for unwanted in ("GetPlayerName(", "GetPlatformUID(", "printt(", "SendServerTextMessage(", "FS_RelayPlayerChat("):
                self.assertNotIn(unwanted, self.routine(name))

    def test_delayed_jump_and_camera_cancel(self):
        bg = self.routine("FS_TTV_BackgroundThread")
        self.assertLess(bg.index("lifeSerial != flightLife"), bg.index("FS_LaunchPlayerFromJumpPad"))
        self.assertIn("usingJumpPad = false", self.routine("FS_TTV_OnCodePlayerRespawned"))
        self.assertIn("st.zipViewSession++", self.routine("FS_ZipCloseView"))

    def test_survey_and_countdown(self):
        self.assertIn('option == "survey"', self.routine("FS_ProbeCommand"))
        self.assertIn('FS_ScanTick( p, now )', self.routine("FS_ProbeTick"))
        self.assertIn('page == 3', self.routine("FS_ScanTick"))
        self.assertIn('digit != s_custom.siegeDigit', self.routine("FS_TickSiege"))
        self.assertIn('eMsgUI.QUICK', self.routine("FS_TickSiege"))
        self.assertNotIn('flowstate_DMStartTime', self.routine("FS_StartSiege"))

    def test_wave_advances_while_frozen(self):
        start = self.routine("FS_StartSiege")
        self.assertIn("FS_SiegeStart( Time(),", start)
        self.assertIn("s_custom.siegeStart = Time() + 5.0", start)
        self.assertIn("s_custom.siegeStart + 30.0", start)
        tick = self.routine("FS_TickSiege")
        frozen, active = tick.split("if( !s_custom.siegeReleased )")
        self.assertIn("FS_SiegeStep(", frozen.split("if( now < s_custom.siegeStart )")[1])
        self.assertIn("FS_SiegeStep(", active)
        self.assertIn("!s_custom.siegeReleased || Time() < s_custom.siegeStart", self.routine("FS_Custom_OnPlayerDamaged"))

    def test_r5_find_returns_an_integer(self):
        folder = self.root / "scripts/vscripts/gamemodes/fs_tdm"
        for name in ("_gamemode_fsdm.nut", "_fs_spider_lab.nut", "_fs_siege.nut", "_fs_showroom.nut"):
            with self.subTest(script=name):
                source = (folder / name).read_text(encoding="utf-8")
                for number, line in enumerate(source.splitlines(), 1):
                    if ".find" in line:
                        self.assertNotRegex(line, r"\.find\s*\([^;]*?\)\s*[!=]=\s*null\b", f"{name}:{number}")

    def test_spider_lab_is_opt_in_and_solo(self):
        cmd = self.routine("FS_ProbeCommand")
        start = cmd.index("FS_SpiderLabStart( p, quickView )")
        for guard in ("!FS_IsOwner( p )", "GetPlayerArray().len() != 1", 'option == "spiders"', "!FS_SpiderSoloReady( p )"):
            self.assertLess(cmd.index(guard), start)
        self.assertIn('option == "stop"', cmd)
        self.assertIn('st.adminObs && st.adminNoclip', self.routine("FS_SpiderSoloReady"))
        self.assertIn("FS_SpiderSoloReady(", self.routine("FS_TTV_BackgroundThread"))
        for callback in ("FS_TTV_OnPlayerConnected", "FS_TTV_OnPlayerDisconnected", "FS_TTV_OnRoundCleanup", "FS_StartSiege"):
            self.assertIn("FS_SpiderLabStop(", self.routine(callback))

    def test_spider_lab_cleanup_and_results(self):
        lab = (self.root / "scripts/vscripts/gamemodes/fs_tdm/_fs_spider_lab.nut").read_text()
        for token in ("GetPlayerArray().len() != 1", "GetNPCArray().len() + 5 > cap", "a.body.Destroy()",
                      "a.mover.Destroy()", "p.SetOrigin( slab.savedPos )", "p.SnapEyeAngles( slab.savedAngles )",
                      "spider_lab.txt", "a.stable >= 3", "a.matched > 0", "slab.stage <= SL_RUN",
                      "slab.stage == SL_REPEAT && slab.bestMode < 0", "slab.stage == SL_LINK"):
            self.assertIn(token, lab)
        for token in ("MakeInvincible", "SetPhysics(", "FreezeControls", "SetHealth(", "EndRound(", "SendServerTextMessage", "GetPlatformUID", "sp.SetOrigin("):
            self.assertNotIn(token, lab)
        self.assertLess(lab.index("if( a.mode == SL_PROXY || !a.nav ) return"), lab.index("a.landed = true"))

    def test_wall_run_follows_measured_geometry_and_rejects_false_positives(self):
        lab = (self.root / "scripts/vscripts/gamemodes/fs_tdm/_fs_spider_lab.nut").read_text()
        fit = lab.split("bool function SpiderLabFitWall(")[1].split("\n}", 1)[0]
        self.assertIn("face.endPos.y", fit)
        self.assertIn("lip.endPos.z", fit)
        self.assertNotIn("a.high = top + <0,0,96>", lab)
        self.assertIn("SpiderLabFree( a.foot, a.outer", fit)
        self.assertIn("SpiderLabFree( a.outer, a.high", fit)
        self.assertLess(lab.index("sp.SetAngles( a.heading )\n\ta.mover"), lab.index("sp.SetParent( a.mover )"))
        self.assertIn("sp.SetLocalAngles( <0,0,0> )", lab)
        self.assertIn("SpiderLabCheckWall( a, pos, facing )", lab)
        self.assertIn("&& SpiderLabWallPassed( a )", lab)
        self.assertIn("a.nearWall * 2 >= a.wallSamples", lab)
        self.assertIn("a.aligned * 4 >= a.wallSamples * 3", lab)
        self.assertLess(lab.index("if( a.fence )"), lab.index("sp.Anim_ScriptedPlayWithRefPoint("))
        self.assertIn("delta.Length2D()", lab)
        self.assertIn("slab.quick && slab.stage == SL_DOWN", lab)

    def test_lab_visibility_includes_actors_and_carriers(self):
        lab = (self.root / "scripts/vscripts/gamemodes/fs_tdm/_fs_spider_lab.nut").read_text()
        self.assertIn("array<int> realms = p.GetRealms()", lab)
        self.assertIn("obj.AddToRealm( slab.realm )", lab)
        self.assertNotIn("p.RemoveFromAllRealms()", lab)
        self.assertLess(lab.index("DispatchSpawn( a.body )"), lab.index("SpiderLabBind( a.body )"))
        self.assertLess(lab.index("SpiderLabBind( a.mover )"), lab.index("sp.SetParent( a.mover )"))
        self.assertIn("a.body.DoesShareRealms( p )", lab)
        self.assertIn("SpiderLabOpenRay( eye, point", lab)
        self.assertIn("p.SetAngles( slab.savedBodyAngles )", lab)
        self.assertIn("if( slab.quick && slab.stage == -1 ) slab.stage = SL_RUN", lab)
        self.assertIn('option == "spidersfull"', self.routine("FS_ProbeCommand"))
