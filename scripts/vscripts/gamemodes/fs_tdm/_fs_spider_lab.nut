// Owner-only, solo TTV experiment. No round, damage, AI settings or player mode overrides.
global function FS_SpiderLabOwns
global function FS_SpiderLabActive
global function FS_SpiderLabStart
global function FS_SpiderLabStop
global function FS_SpiderLabTick

const int SL_CONTROL = 0
const int SL_ROOT = 1
const int SL_REF = 2
const int SL_CARRY = 3
const int SL_RUN = 4
const int SL_PROXY = 5
const int SL_DOWN = 6
const int SL_GAP = 7
const int SL_REPEAT = 8
const int SL_LINK = 9

struct SpiderLabActor
{
	entity body
	entity mover
	int mode
	vector start
	vector finish
	vector high
	vector outer
	vector foot
	float radius = 0.0
	int wallSamples = 0
	int nearWall = 0
	int aligned = 0
	vector heading
	vector goal
	vector previous
	float began = -1.0
	float released = -1.0
	float duration = 0.0
	float best = 9999.0
	float drift = 0.0
	float jump = 0.0
	float goalDist = 0.0
	float progress = 0.0
	float pitch = 0.0
	int segment = -1
	int frames = 0
	int stable = 0
	bool fence = false
	bool approaching = false
	vector launch
	vector endPos
	int matched = 0
	bool landed = false
	bool crossed = false
	bool nav = false
	string anim = ""
	string error = ""
	string operation = "создание"
}

struct
{
	bool active = false
	bool inspected = false
	bool quick = false
	int realm = 1
	int initialMismatch = 0
	int boundBodies = 0
	int checks = 0
	int sharedSamples = 0
	int inView = 0
	int clearRays = 0
	vector focus
	bool aimAgain = false
	bool viewFailed = false
	entity owner
	vector savedPos
	vector savedBodyAngles
	vector savedAngles
	float started
	float stageAt
	int stage = -1
	int bestMode = -1
	int bestCount = 0
	int scan = 0
	array<int> sight = [0,0,0,0]
	string report = ""
	array<SpiderLabActor> actors = []
	array<string> titles = [ "Native route", "Native up 640", "Aligned up 640", "Guided up 640", "Wall run", "Visual model only", "Wall descent", "Gap 512", "Repeat" ]
} slab

bool function FS_SpiderLabOwns( entity npc )
{
	if( !slab.active ) return false
	foreach( SpiderLabActor a in slab.actors )
		if( a.body == npc ) return true
	return false
}

bool function FS_SpiderLabActive()
{
	return slab.active
}

void function SpiderLabWrite( string status )
{
	DevTextBufferClear()
	DevTextBufferWrite( slab.report + status + "\n" )
	DevTextBufferDumpToFile( "scripts/vscripts/spider_lab.txt" )
}

void function SpiderLabClear()
{
	foreach( SpiderLabActor a in slab.actors )
	{
		if( IsValid( a.body ) && IsValid( a.mover ) )
		{
			try { a.body.ClearParent() } catch( unparentErr ) {}
		}
		if( IsValid( a.body ) )
		{
			try { a.body.Destroy() } catch( bodyErr ) { slab.report += "Ошибка удаления модели\n" }
		}
		if( IsValid( a.mover ) )
		{
			try { a.mover.Destroy() } catch( moverErr ) { slab.report += "Ошибка удаления платформы\n" }
		}
	}
	slab.actors.clear()
}

void function FS_SpiderLabStop( string status )
{
	if( !slab.active ) return
	slab.active = false
	SpiderLabClear()
	entity p = slab.owner
	slab.owner = null
	if( IsValid( p ) && IsAlive( p ) && p.IsNoclipping() )
	{
		try
		{
			p.SetVelocity( <0,0,0> )
			p.SetOrigin( slab.savedPos )
			p.SetAngles( slab.savedBodyAngles )
			p.SnapEyeAngles( slab.savedAngles )
		}
		catch( camErr ) { slab.report += "Не удалось вернуть камеру\n" }
	}
	bool saved = false
	try { SpiderLabWrite( status ); saved = true } catch( saveErr ) {}
	if( IsValid( p ) )
	{
		string msg = status == "ГОТОВО" ? "SPIDER LAB COMPLETE" : "SPIDER LAB STOPPED"
		try { LocalEventMsg( p, "#FS_NULL", saved ? msg + " | spider_lab.txt" : "SPIDER LAB | File write failed", 5.0 ) } catch( hudErr ) {}
	}
}

void function FS_SpiderLabStart( entity p, bool quick )
{
	if( slab.active ) return
	array<int> realms = p.GetRealms()
	if( realms.len() == 0 )
	{
		LocalEventMsg( p, "#FS_NULL", "No active realm. Rejoin admin noclip.", 4.0 )
		return
	}
	slab.owner = p
	slab.realm = realms[0]
	slab.quick = quick
	slab.savedPos = p.GetOrigin()
	slab.savedBodyAngles = p.GetAngles()
	slab.savedAngles = p.EyeAngles()
	slab.started = Time()
	slab.stageAt = slab.started
	slab.stage = -1
	slab.bestMode = -1
	slab.bestCount = 0
	slab.scan = 0
	slab.inspected = false
	slab.report = format( "TTV Spider Lab v3 | %s | реалм %d | %s\n", GetMapName(), slab.realm, quick ? "просмотр" : "полный" )
	slab.report += "1 погоня к точке, 2 подъём, 3 привязка старта, 4 перенос с подъёмом, 5 бег по стене, 6 только модель, 7 спуск, 8 прыжок, 9 повтор, 10 подход с земли\n"
	slab.active = true
	SpiderLabWrite( "Подготовка" )
}

// Prefer short names used by the loot creep scripts, then the path observed in Siege.
string function SpiderLabSequence( entity body, string name )
{
	if( body.LookupSequence( name ) >= 0 ) return name
	string path = "animseq/creatures/spider/ai_spider_core/" + name + ".rseq"
	if( body.LookupSequence( path ) >= 0 ) return path
	return ""
}

void function SpiderLabInspect( entity body )
{
	array<string> names = [ "spdr_traverse_up_640", "spdr_run_combat", "spdr_traverse_across_512", "spdr_traverse_down_40", "spdr_traverse_down_640", "spdr_traverse_up_40", "spdr_traverse_across_256_down_128", "spdr_traverse_across_512_reverse" ]
	foreach( string name in names )
	{
		try
		{
			string seq = SpiderLabSequence( body, name )
			if( seq == "" ) { slab.report += name + " | нет\n"; continue }
			vector delta = body.GetAnimDeltas( body.LookupSequence( seq ), 0, 1 )
			slab.report += format( "%s | %.2f с | смещение XYZ %.0f %.0f %.0f\n", name, body.GetSequenceDuration( seq ), delta.x, delta.y, delta.z )
		}
		catch( metaErr ) { slab.report += name + " | ошибка чтения\n" }
	}
}

bool function SpiderLabFree( vector fromPos, vector toPos, vector mins, vector maxs, array<entity> ignore )
{
	TraceResults check = TraceHull( fromPos, toPos, mins, maxs, ignore, TRACE_MASK_NPCSOLID, TRACE_COLLISION_GROUP_NONE )
	return !check.startSolid && check.fraction >= 1.0
}

// Keep the viewer in their own realm. A newly created NPC, prop or its
// parent may otherwise remain in the default realm after DispatchSpawn.
void function SpiderLabBind( entity obj )
{
	obj.RemoveFromAllRealms()
	obj.AddToRealm( slab.realm )
}

// Sweep the entire vertical body corridor toward the building. TraceHull returns
// the center path of the hull, so it already includes the NPC's wall clearance.
bool function SpiderLabFitWall( SpiderLabActor a, vector low, vector top, vector mins, vector maxs, array<entity> ignore )
{
	vector tall = <maxs.x,maxs.y,top.z - low.z + maxs.z>
	TraceResults face = TraceHull( low, <low.x,top.y - 80.0,low.z>, mins, tall, ignore, TRACE_MASK_NPCSOLID, TRACE_COLLISION_GROUP_NONE )
	if( face.startSolid || face.fraction >= 1.0 || face.surfaceNormal.y < 0.70 ) return false
	a.radius = fabs( mins.y )
	a.foot = <low.x,face.endPos.y + 3.0,low.z>
	if( a.foot.y <= top.y || a.foot.y > low.y ) return false

	// Sweep down over the full turn. Only a physical lip may raise the path above the landing.
	vector bridge = <maxs.x,maxs.y + a.foot.y - top.y,maxs.z>
	TraceResults lip = TraceHull( top + <0,0,64>, top - <0,0,42>, mins, bridge, ignore, TRACE_MASK_NPCSOLID, TRACE_COLLISION_GROUP_NONE )
	if( lip.startSolid || lip.fraction >= 1.0 || lip.surfaceNormal.z < 0.65 ) return false
	float height = max( top.z, lip.endPos.z + 3.0 )
	if( height > top.z + 48.0 ) return false
	a.high = <top.x,top.y,height>
	a.outer = <low.x,a.foot.y,height>
	return SpiderLabFree( low, a.foot, mins, maxs, ignore ) && SpiderLabFree( a.foot, a.outer, mins, maxs, ignore ) &&
		SpiderLabFree( a.outer, a.high, mins, maxs, ignore ) && SpiderLabFree( a.high, top, mins, maxs, ignore )
}

void function SpiderLabSpawn( SpiderLabActor a, float x )
{
	bool gap = a.mode == SL_GAP
	bool down = a.mode == SL_DOWN
	vector bottomRay = <x,6132,-3740>
	vector topRay = <x,5988,-3500>
	if( gap )
	{
		bottomRay = <x,7080,-3740>
		topRay = <x,6568,-3740>
	}
	array<entity> ignore = [slab.owner]
	TraceResults ground = TraceLine( bottomRay, bottomRay - <0,0,940>, ignore, TRACE_MASK_NPCSOLID, TRACE_COLLISION_GROUP_NONE )
	TraceResults roof = TraceLine( topRay, topRay - <0,0,940>, ignore, TRACE_MASK_NPCSOLID, TRACE_COLLISION_GROUP_NONE )
	if( ground.startSolid || roof.startSolid || ground.fraction >= 1.0 || roof.fraction >= 1.0 ||
		ground.surfaceNormal.z < 0.65 || roof.surfaceNormal.z < 0.65 || ground.endPos.z > -4140.0 ||
		( !gap && ( roof.endPos.z < -3740.0 || roof.endPos.z > -3620.0 ) ) )
	{
		a.error = "поверхность"
		return
	}
	vector low = ground.endPos + <0,0,12>
	vector top = roof.endPos + <0,0,14>
	a.start = down ? top : low
	a.finish = down ? low : top
	a.heading = down ? <0,90,0> : <0,-90,0>
	a.previous = a.start
	vector spawnPos = a.start
	if( slab.stage == SL_LINK )
	{
		TraceResults approach = TraceLine( <x,6470,-3800>, <x,6470,-4490>, ignore, TRACE_MASK_NPCSOLID, TRACE_COLLISION_GROUP_NONE )
		if( approach.startSolid || approach.fraction >= 1.0 || approach.surfaceNormal.z < 0.65 || fabs( approach.endPos.z - ground.endPos.z ) > 48.0 )
		{
			a.error = "нет подхода"
			return
		}
		spawnPos = approach.endPos + <0,0,12>
		a.approaching = true
	}
	if( !SpiderLabFree( spawnPos, spawnPos + <0,0,2>, <-22,-22,0>, <22,22,44>, ignore ) )
	{
		a.error = "старт занят"
		return
	}
	if( a.mode == SL_PROXY )
		a.body = CreatePropDynamic( $"mdl/creatures/spider/spider.rmdl", a.start, a.heading, 0 )
	else
	{
		a.body = CreateSpider( 99, spawnPos, a.heading )
		if( !IsValid( a.body ) ) { a.error = "нет NPC"; return }
		DispatchSpawn( a.body )
	}
	if( !IsValid( a.body ) ) { a.error = "нет модели"; return }
	slab.boundBodies++
	if( !a.body.DoesShareRealms( slab.owner ) ) slab.initialMismatch++
	SpiderLabBind( a.body )
	if( !slab.inspected )
	{
		slab.inspected = true
		SpiderLabInspect( a.body )
	}
	if( a.mode < SL_CARRY || gap ) return
	vector mins = <-22,-22,0>
	vector maxs = <22,22,44>
	if( a.mode != SL_PROXY )
	{
		mins = a.body.GetBoundingMins()
		maxs = a.body.GetBoundingMaxs()
	}
	ignore.append( a.body )
	if( !SpiderLabFitWall( a, low, top, mins, maxs, ignore ) ) a.error = "нет свободного прохода у фасада"
}

void function SpiderLabGoal( SpiderLabActor a, vector desired )
{
	vector ornull site = NavMesh_ClampPointForAIWithExtents( desired, a.body, <130,130,100> )
	if( site == null ) return
	expect vector( site )
	a.goal = site
	a.goalDist = Distance2D( a.body.GetOrigin(), site )
	a.body.AssaultPoint( site )
	a.body.AssaultSetGoalRadius( 40 )
	a.body.AssaultSetArrivalTolerance( 30 )
	a.nav = true
}

void function SpiderLabBeginMove( SpiderLabActor a, float now )
{
	a.began = now
	entity sp = a.body
	a.launch = sp.GetOrigin()
	a.previous = a.launch
	a.operation = "цель маршрута"
	if( a.mode == SL_CONTROL )
	{
		SpiderLabGoal( a, a.finish - <0,240,0> )
		if( !a.nav ) a.error = "нет точки на крыше"
		return
	}
	bool carrier = a.mode >= SL_CARRY && a.mode <= SL_DOWN
	string name = a.mode == SL_GAP ? "spdr_traverse_across_512" : ( a.mode <= SL_CARRY ? "spdr_traverse_up_640" : "spdr_run_combat" )
	a.operation = "поиск анимации"
	a.anim = SpiderLabSequence( sp, name )
	if( a.anim == "" ) { a.error = "нет анимации"; return }
	a.operation = "длительность"
	a.duration = sp.GetSequenceDuration( a.anim )
	if( a.duration <= 0.0 || a.duration > 5.0 ) { a.error = "длительность"; return }
	if( Distance( sp.GetOrigin(), a.start ) > 80.0 ) { a.error = "ушёл до старта"; return }
	if( a.mode == SL_GAP )
	{
		// The clip named "512" actually travels about 577 units on this model.
		a.operation = "проверка пролёта"
		vector delta = sp.GetAnimDeltas( sp.LookupSequence( a.anim ), 0, 1 )
		vector landing = a.launch + AnglesToForward( a.heading ) * max( 512.0, delta.Length2D() )
		a.fence = !SpiderLabFree( a.launch, landing, sp.GetBoundingMins(), sp.GetBoundingMaxs(), [sp,slab.owner] )
		if( a.fence ) { a.error = "преграда на пути прыжка"; return }
		sp.SetAngles( a.heading )
	}
	if( !carrier )
	{
		a.operation = "штатный запуск"
		if( a.mode == SL_ROOT ) sp.Anim_ScriptedPlay( a.anim )
		else
		{
			vector startOrigin = sp.GetOrigin()
			a.operation = "опорная точка"
			AnimRefPoint first = sp.Anim_GetStartForRefPoint( a.anim, startOrigin, a.heading )
			vector anchor = startOrigin + ( startOrigin - first.origin )
			a.operation = "запуск от опорной точки"
			sp.Anim_ScriptedPlayWithRefPoint( a.anim, anchor, a.heading, 0.05 )
		}
		return
	}
	a.operation = "проверка подхода"
	vector entry = a.mode == SL_DOWN ? a.high : a.foot
	if( a.mode != SL_PROXY && !SpiderLabFree( a.launch, entry, sp.GetBoundingMins(), sp.GetBoundingMaxs(), [sp,slab.owner] ) )
	{
		a.error = "подход перекрыт"
		return
	}
	a.operation = "создание платформы"
	sp.SetAngles( a.heading )
	a.mover = CreateExpensiveScriptMover( sp.GetOrigin(), a.heading )
	if( !IsValid( a.mover ) ) { a.error = "нет платформы"; return }
	a.operation = "привязка"
	SpiderLabBind( a.mover )
	sp.SetParent( a.mover )
	sp.SetLocalAngles( <0,0,0> )
	if( !sp.DoesShareRealms( slab.owner ) ) SpiderLabBind( sp )
	a.operation = "анимация на платформе"
	if( a.mode == SL_PROXY ) sp.Anim_Play( a.anim )
	else if( a.mode == SL_CARRY ) sp.Anim_ScriptedPlay( a.anim )
	else sp.Anim_PlayOnly( a.anim )
	a.operation = "отключение корневого смещения"
	sp.Anim_DisableUpdatePosition()
	a.duration = a.mode == SL_CARRY ? max( 1.4, a.duration ) : 2.8
}

// Rotate the carrier while the run cycle remains in local space. No per-frame warps.
void function SpiderLabMove( SpiderLabActor a, float age )
{
	bool down = a.mode == SL_DOWN
	bool lip = a.high.z > ( down ? a.start.z : a.finish.z ) + 1.0
	float t = age / a.duration
	float turn1 = down ? ( lip ? 0.10 : 0.0 ) : 0.16
	float turn2 = down ? 0.24 : 0.76
	float turn3 = down ? 0.84 : ( lip ? 0.90 : 1.0 )
	int leg = t < turn1 ? 0 : ( t < turn2 ? 1 : ( t < turn3 ? 2 : 3 ) )
	if( leg <= a.segment ) return
	a.segment = leg
	vector dest = a.finish
	if( leg == 0 ) dest = down ? a.high : a.foot
	if( leg == 1 ) dest = a.outer
	if( leg == 2 ) dest = down ? a.foot : a.high
	float endFrac = leg == 0 ? turn1 : ( leg == 1 ? turn2 : ( leg == 2 ? turn3 : 1.0 ) )
	float dt = max( 0.08, endFrac * a.duration - age )
	a.mover.NonPhysicsMoveTo( dest, dt, 0.0, 0.0 )
	if( a.mode == SL_CARRY ) return
	vector angles = a.heading
	if( !down && leg == 1 ) angles = <-89,-90,0>
	if( down && leg == 2 ) angles = <89,90,0>
	a.mover.NonPhysicsRotateTo( angles, min( 0.18, dt ), 0.0, 0.0 )
}

// Measure the NPC itself, not just the carrier. A window is a missed contact.
void function SpiderLabCheckWall( SpiderLabActor a, vector pos, vector facing )
{
	if( a.mode != SL_RUN && a.mode != SL_DOWN && a.mode != SL_PROXY ) return
	if( pos.z < a.foot.z + 72.0 || pos.z > a.outer.z - 72.0 ) return
	a.wallSamples++
	vector forward = AnglesToForward( facing )
	vector upDir = AnglesToUp( facing )
	if( ( a.mode == SL_DOWN ? -forward.z : forward.z ) >= 0.94 && upDir.y >= 0.85 ) a.aligned++
	TraceResults wall = TraceLine( pos, pos - <0,180,0>, [a.body,a.mover,slab.owner], TRACE_MASK_NPCSOLID, TRACE_COLLISION_GROUP_NONE )
	if( !wall.startSolid && wall.fraction < 1.0 && wall.surfaceNormal.y >= 0.70 && pos.y - wall.endPos.y <= a.radius + 16.0 )
		a.nearWall++
}

bool function SpiderLabWallPassed( SpiderLabActor a )
{
	if( a.mode != SL_RUN && a.mode != SL_DOWN ) return true
	return a.wallSamples >= 3 && a.nearWall * 2 >= a.wallSamples && a.aligned * 4 >= a.wallSamples * 3
}

void function SpiderLabRelease( SpiderLabActor a, float now )
{
	a.operation = "отделение"
	a.released = now
	a.endPos = a.body.GetOrigin()
	if( IsValid( a.mover ) )
	{
		a.body.ClearParent()
		if( !a.body.DoesShareRealms( slab.owner ) ) SpiderLabBind( a.body )
		a.mover.Destroy()
		a.mover = null
	}
	if( a.mode == SL_PROXY ) return
	a.operation = "остановка анимации"
	a.body.Anim_Stop()
	vector follow = a.finish - <0,260,0>
	if( a.mode == SL_DOWN ) follow = a.finish + <0,260,0>
	if( a.mode == SL_GAP ) follow = a.finish - <0,226,0>
	a.operation = "возврат ИИ"
	SpiderLabGoal( a, follow )
}

void function SpiderLabSample( SpiderLabActor a, float now )
{
	if( a.error != "" ) return
	entity sp = a.body
	if( !IsValid( sp ) || ( a.mode != SL_PROXY && !IsAlive( sp ) ) ) { a.error = "объект исчез"; return }
	if( a.began < 0.0 )
	{
		if( now < slab.stageAt + 0.35 ) return
		a.operation = "подход"
		if( a.approaching )
		{
			if( !a.nav )
			{
				SpiderLabGoal( a, a.start )
				if( !a.nav ) a.error = "нет навигации у стены"
				return
			}
			if( now > slab.stageAt + 4.5 ) { a.error = "не подошёл"; return }
			if( Distance( sp.GetOrigin(), a.start ) > 75.0 ) return
			a.approaching = false
			a.nav = false
		}
		SpiderLabBeginMove( a, now )
		return
	}
	a.operation = "замер позиции"
	float age = now - a.began
	vector pos = sp.GetOrigin()
	float miss = Distance( pos, a.finish )
	a.best = min( a.best, miss )
	if( !a.crossed ) a.drift = max( a.drift, fabs( pos.x - a.start.x ) )
	a.jump = max( a.jump, Distance( pos, a.previous ) )
	a.previous = pos
	if( a.released < 0.0 && fabs( pos.z - a.finish.z ) < 60.0 && Distance2D( pos, a.finish ) < 92.0 ) a.crossed = true
	if( a.mode == SL_CONTROL ) { a.endPos = pos; return }
	if( a.released < 0.0 )
	{
		if( age < a.duration )
		{
			a.operation = "движение платформы"
			if( IsValid( a.mover ) ) SpiderLabMove( a, age )
			a.operation = "чтение анимации"
			a.frames++
			string playing = sp.GetCurrentSequenceName()
			if( playing == a.anim || ( playing != "" && playing.find( a.anim ) != -1 ) ) a.matched++
			vector facing = sp.GetAngles()
			if( IsValid( a.mover ) ) SpiderLabCheckWall( a, pos, facing )
			a.pitch = max( a.pitch, fabs( facing.x > 180.0 ? facing.x - 360.0 : facing.x ) )
		}
		else SpiderLabRelease( a, now )
		return
	}
	if( a.mode == SL_PROXY || !a.nav ) return
	if( fabs( pos.z - a.finish.z ) < 75.0 )
	{
		a.progress = max( a.progress, a.goalDist - Distance2D( pos, a.goal ) )
		if( now - a.released > 0.6 && a.crossed && a.goalDist - Distance2D( pos, a.goal ) >= 85.0 &&
			a.drift < 130.0 && a.matched * 2 >= a.frames && a.matched > 0 && a.jump < 220.0 && SpiderLabWallPassed( a ) )
			a.stable++
		else a.stable = 0
		if( a.stable >= 3 ) a.landed = true
	}
	else a.stable = 0
}

// Eye angles can still refer to the previous position on the teleport tick.
// Set them again on the next tick, then leave the view under the owner's control.
void function SpiderLabAim()
{
	entity p = slab.owner
	vector diff = slab.focus - p.EyePosition()
	float yaw = atan2( diff.y, diff.x ) * 57.2957795
	float pitch = atan2( -diff.z, max( 1.0, diff.Length2D() ) ) * 57.2957795
	p.SetAngles( <0,yaw,0> )
	p.SnapEyeAngles( <pitch,yaw,0> )
}

bool function SpiderLabOpenRay( vector eye, vector point, array<entity> ignore )
{
	TraceResults ray = TraceLine( eye, point, ignore, TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_NONE )
	return !ray.startSolid && ray.fraction >= 1.0
}

void function SpiderLabCamera( bool gap )
{
	entity p = slab.owner
	vector offset = p.EyePosition() - p.GetOrigin()
	slab.focus = gap ? <9530,6820,-4160> : <9480,6070,-3950>
	array<vector> eyes = [ <9480,6900,-3950>, <9480,7020,-3840>, <9200,6940,-3910>, <9780,6940,-3900> ]
	if( gap ) eyes = [ <10250,6880,-3890>, <8770,6820,-3860>, <9490,7490,-3830> ]
	array<entity> ignore = [p]
	foreach( SpiderLabActor actor in slab.actors )
		if( IsValid( actor.body ) ) ignore.append( actor.body )
	int bestScore = -1
	vector chosen = eyes[0]
	foreach( vector eye in eyes )
	{
		int score = 0
		foreach( SpiderLabActor a in slab.actors )
		{
			if( !IsValid( a.body ) || a.error != "" ) continue
			if( SpiderLabOpenRay( eye, a.body.GetOrigin() + <0,0,18>, ignore ) ) score += 2
			if( SpiderLabOpenRay( eye, ( a.start + a.finish ) * 0.5 + <0,72,16>, ignore ) ) score++
			if( SpiderLabOpenRay( eye, a.finish + <0,0,22>, ignore ) ) score++
		}
		if( score > bestScore ) { bestScore = score; chosen = eye }
	}
	p.SetVelocity( <0,0,0> )
	p.SetOrigin( chosen - offset )
	SpiderLabAim()
	slab.aimAgain = true
	slab.viewFailed = false
}

// Server estimates only. Do not equate an unobstructed ray with client rendering.
void function SpiderLabViewSample( SpiderLabActor a )
{
	if( slab.viewFailed || !IsValid( a.body ) || a.error != "" || a.released >= 0.0 ) return
	entity p = slab.owner
	slab.checks++
	if( !a.body.DoesShareRealms( p ) )
	{
		if( IsValid( a.mover ) ) SpiderLabBind( a.mover )
		SpiderLabBind( a.body )
		return
	}
	slab.sharedSamples++
	vector eye = p.EyePosition()
	vector point = a.body.GetOrigin() + <0,0,18>
	if( DotProduct( AnglesToForward( p.EyeAngles() ), Normalize( point - eye ) ) < 0.80 ) return
	slab.inView++
	if( SpiderLabOpenRay( eye, point, [p,a.body] ) ) slab.clearRays++
}

void function SpiderLabResult()
{
	slab.report += format( "Обзор камеры %d | без общего реалма до привязки %d/%d | замеров %d | общий реалм %d | в секторе %d | открытый луч %d\n", slab.stage + 1, slab.initialMismatch, slab.boundBodies, slab.checks, slab.sharedSamples, slab.inView, slab.clearRays )
	if( slab.viewFailed ) slab.report += "Ошибка замера камеры\n"
	int successes = 0
	int direct = 0
	foreach( SpiderLabActor a in slab.actors )
	{
		if( a.error != "" ) { slab.report += format( "X %.0f | пропуск | %s\n", a.start.x, a.error ); continue }
		if( a.crossed && a.drift < 130.0 ) direct++
		if( a.landed ) successes++
		if( a.mode == SL_RUN || a.mode == SL_DOWN || a.mode == SL_PROXY )
		{
			float roofZ = a.mode == SL_DOWN ? a.start.z : a.finish.z
			slab.report += format( "Фасад X %.0f | ось Y %.0f | выше посадки %.0f | у стены %d/%d | вдоль пути %d/%d\n", a.start.x, a.foot.y, a.high.z - roofZ, a.nearWall, a.wallSamples, a.aligned, a.wallSamples )
		}
		vector delta = a.endPos - a.launch
		slab.report += format( "Сдвиг XYZ %.0f %.0f %.0f | преграда %d | зачёт %d\n", delta.x, delta.y, delta.z, a.fence ? 1 : 0, a.landed ? 1 : 0 )
		slab.report += format( "X %.0f | мин. до цели %.0f | снос X %.0f | шаг %.0f | наклон %.0f | анимация %d/%d | навигация %d | прошёл сам %.0f\n", a.start.x, a.best, a.drift, a.jump, a.pitch, a.matched, a.frames, a.nav ? 1 : 0, a.progress )
	}
	string resumeText = slab.stage == SL_CONTROL || slab.stage == SL_PROXY ? "н/п" : format( "%d", successes )
	slab.report += format( "Итог %d | у цели напрямую %d/%d | движение после %s\n", slab.stage + 1, direct, slab.actors.len(), resumeText )
	if( slab.stage >= SL_ROOT && slab.stage <= SL_RUN && successes > slab.bestCount )
	{
		slab.bestCount = successes
		slab.bestMode = slab.stage
	}
}

void function SpiderLabNext( float now )
{
	SpiderLabClear()
	if( slab.quick && slab.stage == -1 ) slab.stage = SL_RUN
	else if( slab.quick && slab.stage == SL_RUN ) slab.stage = SL_DOWN
	else if( slab.quick && slab.stage == SL_DOWN ) slab.stage = SL_REPEAT
	else slab.stage++
	if( slab.stage == SL_REPEAT && slab.bestMode < 0 )
	{
		slab.report += "Нет подъёма с подтверждённым продолжением движения. Повтор пропущен.\n"
		FS_SpiderLabStop( "ГОТОВО" )
		return
	}
	if( slab.quick && slab.stage == SL_REPEAT ) slab.stage = SL_LINK
	if( slab.stage > SL_LINK ) { FS_SpiderLabStop( "ГОТОВО" ); return }
	slab.initialMismatch = 0
	slab.boundBodies = 0
	slab.checks = 0
	slab.sharedSamples = 0
	slab.inView = 0
	slab.clearRays = 0
	slab.stageAt = now
	bool repeat = slab.stage >= SL_REPEAT
	int mode = repeat ? slab.bestMode : slab.stage
	string title = repeat ? "Repeat - " + slab.titles[mode] : slab.titles[mode]
	if( slab.stage == SL_LINK ) title = "Approach - " + slab.titles[mode]
	slab.report += format( "\nЭтап %d | вариант %d | %.1f с\n", slab.stage + 1, mode + 1, now - slab.started )
	SpiderLabWrite( "В работе" )
	entity p = slab.owner
	LocalEventMsg( p, "#FS_NULL", format( "SPIDER LAB %d | %s", slab.stage + 1, title ), 2.5 )
	array<float> lanes = [9165.0,9540.0,9765.0]
	if( repeat ) lanes = [9165.0,9390.0,9510.0,9630.0,9765.0]
	foreach( float x in lanes )
	{
		SpiderLabActor a
		a.mode = mode
		a.start = <x,0,0>
		slab.actors.append( a )
		try { SpiderLabSpawn( a, x ) }
		catch( spawnErr ) { a.error = "ошибка создания" }
	}
	SpiderLabCamera( mode == SL_GAP )
}

// Compare static sightlines independently of AI timing. One column per tick.
void function SpiderLabSight()
{
	array<float> depths = [600.0,900.0,1170.0,1600.0,2100.0,2700.0,3120.0]
	int row = slab.scan / 13
	int col = slab.scan % 13
	slab.scan++
	if( col == 0 ) slab.sight = [0,0,0,0]
	float x = 9660.0 + ( col - 6 ) * 240.0
	float y = 6020.0 + depths[row]
	array<entity> ignore = [slab.owner]
	foreach( SpiderLabActor a in slab.actors )
		if( IsValid( a.body ) ) ignore.append( a.body )
	TraceResults ground = TraceLine( <x,y,-3740>, <x,y,-4470>, ignore, TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_NONE )
	if( !ground.startSolid && ground.fraction < 1.0 && ground.surfaceNormal.z >= 0.65 && ground.endPos.z <= -4140.0 )
	{
		slab.sight[0]++
		array<vector> eyes = [ <9625,5965,-3632>, <9625,5990,-3632>, <9625,5965,-3572> ]
		foreach( int j, vector eye in eyes )
		{
			TraceResults ray = TraceLine( eye, ground.endPos + <0,0,30>, ignore, TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_NONE )
			if( !ray.startSolid && ray.fraction >= 1.0 ) slab.sight[j+1]++
		}
	}
	if( col == 12 )
		slab.report += format( "Обзор %.0f | земля %d | сейчас %d | вперёд 25 ед. %d | выше 60 ед. %d\n", depths[row], slab.sight[0], slab.sight[1], slab.sight[2], slab.sight[3] )
}

void function FS_SpiderLabTick( float now, bool allowed, int cap )
{
	if( !slab.active ) return
	if( !allowed || !IsValid( slab.owner ) || !IsAlive( slab.owner ) || !slab.owner.IsNoclipping() ||
		GetPlayerArray().len() != 1 || now - slab.started > 100.0 )
	{
		FS_SpiderLabStop( "ПРЕРВАНО" )
		return
	}
	if( slab.scan < 91 )
	{
		try { SpiderLabSight() }
		catch( sightErr ) { slab.scan = 91; slab.report += "Ошибка замера обзора\n" }
	}
	float stageLength = slab.stage == SL_LINK ? 12.0 : ( slab.quick ? 6.0 : 9.0 )
	if( slab.stage == -1 || now - slab.stageAt >= stageLength )
	{
		if( slab.stage >= 0 ) SpiderLabResult()
		if( GetNPCArray().len() + 5 > cap ) { FS_SpiderLabStop( "Лимит NPC" ); return }
		SpiderLabNext( now )
		return
	}
	if( slab.aimAgain )
	{
		slab.aimAgain = false
		SpiderLabAim()
	}
	foreach( SpiderLabActor a in slab.actors )
	{
		try { SpiderLabViewSample( a ) } catch( viewErr ) { slab.viewFailed = true }
		try { SpiderLabSample( a, now ) }
		catch( stepErr )
		{
			a.error = "ошибка | " + a.operation
		}
	}
}
