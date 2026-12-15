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
	entity owner
	vector savedPos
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

void function FS_SpiderLabStart( entity p )
{
	if( slab.active ) return
	slab.owner = p
	slab.savedPos = p.GetOrigin()
	slab.savedAngles = p.EyeAngles()
	slab.started = Time()
	slab.stageAt = slab.started
	slab.stage = -1
	slab.bestMode = -1
	slab.bestCount = 0
	slab.scan = 0
	slab.inspected = false
	slab.report = "TTV Spider Lab v1 | " + GetMapName() + "\n"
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
	a.high = top + <0,0,96>
	a.outer = <x,low.y,a.high.z>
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
	if( gap )
		a.fence = !SpiderLabFree( low, top, <-16,-16,0>, <16,16,36>, ignore )
	if( a.mode == SL_PROXY )
		a.body = CreatePropDynamic( $"mdl/creatures/spider/spider.rmdl", a.start, a.heading, 0 )
	else
	{
		a.body = CreateSpider( 99, spawnPos, a.heading )
		if( !IsValid( a.body ) ) { a.error = "нет NPC"; return }
		DispatchSpawn( a.body )
	}
	if( !IsValid( a.body ) ) { a.error = "нет модели"; return }
	if( slab.stage == SL_CONTROL && !slab.inspected )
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
	if( !SpiderLabFree( low, a.outer, mins, maxs, ignore ) || !SpiderLabFree( a.outer, a.high, mins, maxs, ignore ) ||
		!SpiderLabFree( a.high, top, mins, maxs, ignore ) ) a.error = "проход занят"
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
	a.operation = "создание платформы"
	a.mover = CreateExpensiveScriptMover( sp.GetOrigin(), a.heading )
	if( !IsValid( a.mover ) ) { a.error = "нет платформы"; return }
	a.operation = "привязка"
	sp.SetParent( a.mover )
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
	float t = age / a.duration
	float turn1 = down ? 0.12 : 0.70
	float turn2 = down ? 0.30 : 0.88
	int leg = t < turn1 ? 0 : ( t < turn2 ? 1 : 2 )
	if( down && leg == 2 && t >= 0.91 && a.segment == 2 )
	{
		a.segment = 3
		a.mover.NonPhysicsRotateTo( a.heading, max( 0.05, a.duration - age ), 0.0, 0.0 )
	}
	if( leg <= a.segment ) return
	a.segment = leg
	vector dest = a.finish
	if( leg == 0 ) dest = down ? a.high : a.outer
	if( leg == 1 ) dest = down ? a.outer : a.high
	float endFrac = leg == 0 ? turn1 : ( leg == 1 ? turn2 : 1.0 )
	float dt = max( 0.08, endFrac * a.duration - age )
	a.mover.NonPhysicsMoveTo( dest, dt, 0.0, 0.0 )
	if( a.mode == SL_CARRY ) return
	vector angles = a.heading
	if( !down && leg == 0 ) angles = <-88,-90,0>
	if( down && leg == 1 ) angles = <88,90,0>
	if( !down || leg == 1 ) a.mover.NonPhysicsRotateTo( angles, min( 0.22, dt ), 0.0, 0.0 )
}

void function SpiderLabRelease( SpiderLabActor a, float now )
{
	a.operation = "отделение"
	a.released = now
	a.endPos = a.body.GetOrigin()
	if( IsValid( a.mover ) )
	{
		a.body.ClearParent()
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
			if( a.mode == SL_CARRY || a.mode == SL_RUN )
			{
				vector cur = sp.GetOrigin()
				if( !SpiderLabFree( cur, a.outer, sp.GetBoundingMins(), sp.GetBoundingMaxs(), [sp,slab.owner] ) )
				{
					a.error = "подход перекрыт"
					return
				}
			}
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
			if( playing == a.anim || ( playing != "" && playing.find( a.anim ) != null ) ) a.matched++
			vector facing = sp.GetAngles()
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
			a.drift < 130.0 && a.matched * 2 >= a.frames && a.matched > 0 && a.jump < 220.0 )
			a.stable++
		else a.stable = 0
		if( a.stable >= 3 ) a.landed = true
	}
	else a.stable = 0
}

void function SpiderLabResult()
{
	int successes = 0
	int direct = 0
	foreach( SpiderLabActor a in slab.actors )
	{
		if( a.error != "" ) { slab.report += format( "X %.0f | пропуск | %s\n", a.start.x, a.error ); continue }
		if( a.crossed && a.drift < 130.0 ) direct++
		if( a.landed ) successes++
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
	slab.stage++
	if( slab.stage == SL_REPEAT && slab.bestMode < 0 )
	{
		slab.report += "Нет подъёма с подтверждённым продолжением движения. Повтор пропущен.\n"
		FS_SpiderLabStop( "ГОТОВО" )
		return
	}
	if( slab.stage > SL_LINK ) { FS_SpiderLabStop( "ГОТОВО" ); return }
	slab.stageAt = now
	bool repeat = slab.stage >= SL_REPEAT
	int mode = repeat ? slab.bestMode : slab.stage
	string title = repeat ? "Repeat - " + slab.titles[mode] : slab.titles[mode]
	if( slab.stage == SL_LINK ) title = "Approach - " + slab.titles[mode]
	slab.report += format( "\nЭтап %d | вариант %d | %.1f с\n", slab.stage + 1, mode + 1, now - slab.started )
	SpiderLabWrite( "В работе" )
	entity p = slab.owner
	bool gap = mode == SL_GAP
	p.SetVelocity( <0,0,0> )
	p.SetOrigin( gap ? <10250,6880,-4010> : <9500,6850,-3880> )
	vector focus = gap ? <9540,6824,-4200> : <9500,6050,-3950>
	p.SnapEyeAngles( VectorToAngles( focus - p.EyePosition() ) )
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
	if( slab.stage == -1 || now - slab.stageAt >= ( slab.stage == SL_LINK ? 12.0 : 9.0 ) )
	{
		if( slab.stage >= 0 ) SpiderLabResult()
		if( GetNPCArray().len() + 5 > cap ) { FS_SpiderLabStop( "Лимит NPC" ); return }
		SpiderLabNext( now )
		return
	}
	foreach( SpiderLabActor a in slab.actors )
	{
		try { SpiderLabSample( a, now ) }
		catch( stepErr )
		{
			a.error = "ошибка | " + a.operation
		}
	}
}
