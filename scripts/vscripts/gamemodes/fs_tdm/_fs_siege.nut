// Server-only siege director. The round owns the roster, clock and scoring.
global function FS_SiegeStart
global function FS_SiegeStep
global function FS_SiegeSurvey
global function FS_SiegeStop
global function FS_SiegeConfigure

struct SiegeEntry
{
	vector foot
	vector roof
	vector outward
	int assigned = 0
	int arrivals = 0
	int climbs = 0
}

struct SiegeSlot
{
	entity npc
	int serial
	vector lastPos
	float lastMove
	float retargetAt
	entity target
	int entry = -1
	float born = 0.0
	vector gate
	float nextRecovery = 0.0
	int detours = 0
	float flankUntil = 0.0
	int retries = 0
	bool usedSide = false
	bool patrol = false
	float patrolAt = 0.0
	bool chasingLow = false
	bool atWall = false
	bool onRoof = false
	bool released = false
	bool guided = false
}

struct
{
	array<SiegeSlot> slots = []
	array<SiegeEntry> entries = []
	int surveyIndex = 0
	int propEntries = 0
	array<int> surveyed = []
	bool capture = false
	int peak = 0
	int west = 0
	int east = 0
	int patrols = 0
	int redirects = 0
	float leftEdge = 99999.0
	float rightEdge = -99999.0
	int peakNPCs = 0
	int initialLimit = 0
	int gates = 0
	int earlyHunts = 0
	int sideRoutes = 0
	int detours = 0
	int noRoute = 0
	int recoveryBudget = 0
	bool navAvailable = true
	float lastStep = -1.0
	float maxGap = 0.0
	int errors = 0
	float arrivalTime = -1.0
	float roofTime = -1.0
	string samples = ""
	float sampleAt = 0.0
	int spawned = 0
	int probes = 0
	int cursor = 0
	int cap = 144
	int depth = 2450
	int approach = 2450
	float nextBatch = 0.0
	float nextSteer = 0.0
	float started = 0.0
	bool warned = false
	bool reached = false
	entity grade
} siege

void function FS_SiegeConfigure( int cap, int depth )
{
	siege.cap = maxint( 1, minint( 160, cap ) )
	siege.depth = maxint( 800, minint( 3500, depth ) )
}

// No player names, UIDs, chat, arbitrary exception messages or other server data.
void function SiegeReport()
{
	string text = format( "TTV Siege v4 | лимит %d | дистанция %d | попытки %d | создано %d | пик %d\n", siege.cap, siege.approach, siege.probes, siege.spawned, siege.peak )
	text += format( "точек у стен %d | с учётом объектов %d | проверок %d\n", siege.entries.len(), siege.propEntries, siege.surveyIndex )
	text += format( "первая стена %.2f с | крыша %.2f с | ошибок управления %d\n", siege.arrivalTime, siege.roofTime, siege.errors )
	text += format( "начальный лимит NPC %d | пик всех NPC %d | макс. интервал %.3f с\n", siege.initialLimit, siege.peakNPCs, siege.maxGap )
	text += format( "промежуточных целей %d | досрочных погонь %d | боковых маршрутов %d | обходов %d | промахов навигации %d\n", siege.gates, siege.earlyHunts, siege.sideRoutes, siege.detours, siege.noRoute )
	text += format( "Запад %d | восток %d | дозор %d | переключения вниз %d\n", siege.west, siege.east, siege.patrols, siege.redirects )
	text += format( "Размах спавна X %.0f | отброшено точек %d\n", max( 0.0, siege.rightEdge - siege.leftEdge ), siege.probes - siege.spawned )
	text += "время | живы | в пути | у стены | бывали на крыше | ширина X | стоят 2 с | всего NPC\n" + siege.samples
	text += "точка | стена XYZ | крыша XYZ | назначено | подходы к стене | выходы на крышу\n"
	foreach( int i, SiegeEntry lane in siege.entries )
		text += format( "%d | %.0f %.0f %.0f | %.0f %.0f %.0f | %d | %d | %d\n", i, lane.foot.x, lane.foot.y, lane.foot.z, lane.roof.x, lane.roof.y, lane.roof.z, lane.assigned, lane.arrivals, lane.climbs )
	DevTextBufferClear()
	DevTextBufferWrite( text )
	DevTextBufferDumpToFile( "scripts/vscripts/siege_report.txt" )
}

void function FS_SiegeStop()
{
	foreach( SiegeSlot slot in siege.slots )
		if( IsValid( slot.npc ) ) { try { slot.npc.Destroy() } catch( e ) {} }
	siege.slots.clear()
	if( IsValid( siege.grade ) ) { try { siege.grade.Destroy() } catch( err ) {} }
	siege.grade = null
	if( siege.capture )
	{
		siege.capture = false
		try { SiegeReport() } catch( reportErr ) { printt( "[SIEGE] Report error", reportErr ) }
	}
	siege.entries.clear()
}

void function FS_SiegeStart( float startAt, bool capture )
{
	FS_SiegeStop()
	siege.capture = capture
	siege.peak = 0
	siege.west = 0
	siege.east = 0
	siege.patrols = 0
	siege.redirects = 0
	siege.leftEdge = 99999.0
	siege.rightEdge = -99999.0
	siege.peakNPCs = 0
	siege.initialLimit = 0
	siege.gates = 0
	siege.earlyHunts = 0
	siege.sideRoutes = 0
	siege.detours = 0
	siege.noRoute = 0
	siege.navAvailable = true
	siege.lastStep = -1.0
	siege.maxGap = 0.0
	siege.errors = 0
	siege.arrivalTime = -1.0
	siege.roofTime = -1.0
	siege.sampleAt = startAt
	siege.samples = ""
	siege.surveyIndex = 0
	siege.propEntries = 0
	siege.surveyed.clear()
	siege.probes = 0
	siege.approach = siege.depth
	siege.spawned = 0
	siege.cursor = 0
	siege.nextBatch = startAt
	siege.started = startAt
	siege.nextSteer = startAt
	siege.warned = false
	siege.reached = false
	try
	{
		entity cc = CreateEntity( "color_correction" )
		siege.grade = cc
		cc.kv.filename = "materials/correction/outside_ring.raw_hdr"
		cc.kv.minfalloff = -1
		cc.kv.maxfalloff = -1
		cc.kv.maxweight = 0.65
		cc.kv.fadeInDuration = 2.5
		cc.kv.fadeOutDuration = 0.6
		DispatchSpawn( cc )
		EntFireByHandle( cc, "Enable", "", 0.0, null, null )
	}
	catch( err ) { printt( "[SIEGE] Color correction unavailable", err ) }
}

// During staging trace one vertical slice per tick, from outside toward the roof.
// Use the actual edge and landing height, including the two adjacent side walls.
void function FS_SiegeSurvey()
{
	if( siege.surveyIndex >= 50 ) return
	try { SiegeTraceEntry() }
	catch( surveyErr )
	{
		siege.surveyIndex = 50
		siege.errors++
		printt( "[SIEGE] Wall scan stopped", surveyErr )
	}
}

void function SiegeTraceEntry()
{
	// Retry missing slices with solid props included. Ignore the frozen lineup.
	bool props = siege.surveyIndex >= 25
	int i = siege.surveyIndex % 25
	siege.surveyIndex++
	if( props && siege.surveyed.contains( i ) ) return
	int mask = props ? TRACE_MASK_PLAYERSOLID : TRACE_MASK_SOLID_BRUSHONLY
	array<entity> ignore = GetPlayerArray()
	vector outside = <9090.0 + i * 75.0,6280,-3500>
	vector normal = <0,1,0>
	if( i >= 15 )
	{
		bool west = i < 20
		float edgeX = west ? 8800.0 : 10400.0
		outside = <edgeX, 5920.0 - ( ( i - 15 ) % 5 ) * 112.0, -3500>
		normal = west ? <-1,0,0> : <1,0,0>
	}
	for( int n = 0; n < 15; n++ )
	{
		vector probe = outside - normal * ( 40.0 * n )
		TraceResults top = TraceLine( probe, probe - <0,0,275>, ignore, mask, TRACE_COLLISION_GROUP_NONE )
		if( top.startSolid || top.fraction >= 1.0 || top.endPos.z < -3740.0 || top.endPos.z > -3620.0 || top.surfaceNormal.z < 0.72 ) continue
		vector lip = top.endPos
		vector apron = lip + normal * 92.0 + <0,0,36>
		TraceResults ground = TraceLine( apron, apron - <0,0,1700>, ignore, mask, TRACE_COLLISION_GROUP_NONE )
		if( ground.startSolid || ground.fraction >= 1.0 || ground.endPos.z > lip.z - 180.0 ) return
		vector above = lip - normal * 52.0 + <0,0,14>
		TraceResults landing = TraceHull( above, above + <0,0,4>, <-22,-22,0>, <22,22,44>, ignore, TRACE_MASK_NPCSOLID, TRACE_COLLISION_GROUP_NONE )
		if( landing.startSolid || landing.fraction < 1.0 ) return
		SiegeEntry entry
		entry.foot = ground.endPos + <0,0,12>
		entry.roof = above
		entry.outward = normal
		siege.entries.append( entry )
		siege.surveyed.append( i )
		if( props ) siege.propEntries++
		return
	}
}

// Use proximity in world space. Only the initial choice includes a small load penalty.
// Actual arrivals are classified independently of the lane the NPC was assigned.
int function SiegeNearest( vector pos, bool assign, bool roof )
{
	float best = 99999.0
	int result = -1
	foreach( int i, SiegeEntry entry in siege.entries )
	{
		vector endpoint = roof ? entry.roof : entry.foot
		float cost = Distance2D( pos, endpoint )
		if( assign )
		{
			cost += fabs( pos.x - endpoint.x ) * 0.45 + entry.assigned * 32.0
			if( DotProduct( pos - endpoint, entry.outward ) < 0.0 ) cost += 900.0
		}
		if( cost >= best ) continue
		result = i
		best = cost
	}
	return result
}

// Only choose destinations on this NPC's navigation mesh. The native motor
// owns speed, obstacle traversal, climbing and all transitions between animations.
bool function SiegeWaypoint( SiegeSlot slot, vector wanted, vector bounds )
{
	if( !siege.navAvailable ) return false
	try { return SiegeTryWaypoint( slot, wanted, bounds ) }
	catch( navErr )
	{
		siege.errors++
		siege.navAvailable = false
		printt( "[SIEGE] Using native pursuit for this wave", navErr )
	}
	return false
}

bool function SiegeTryWaypoint( SiegeSlot slot, vector wanted, vector bounds )
{
	entity sp = slot.npc
	vector ornull projected = NavMesh_ClampPointForAIWithExtents( wanted, sp, bounds )
	if( projected == null )
	{
		siege.noRoute++
		return false
	}
	expect vector( projected )
	if( Distance( sp.GetOrigin(), projected ) < 48.0 ) return false
	sp.AssaultPoint( projected )
	sp.AssaultSetGoalRadius( 64 )
	sp.AssaultSetGoalHeight( 80 )
	sp.AssaultSetArrivalTolerance( 48 )
	slot.gate = projected
	return true
}

// Permute columns to fill the whole front even with a small NPC budget.
// +Y points from the elevator shaft toward the holiday tree.
bool function SiegeSpawn( float now, array<entity> alive )
{
	int index = siege.probes++ % 592
	int col = ( ( index / 2 ) * 13 ) % 37
	int row = index / 74
	float x = 9760.0 + ( col - 18 ) * 140.0 + ( row % 2 ) * 48.0 + RandomFloatRange( -15.0, 15.0 )
	float y = 6020.0 + siege.approach + row * 116.0 + RandomFloatRange( -18.0, 18.0 )
	// The outer field funnels through the same fence. Start half the probes
	// on the building side of the bottleneck, in staggered rows on both flanks.
	int sector = index % 4
	bool wing = sector == 1 || sector == 3
	if( wing )
	{
		float spread = 130.0 * ( ( index / 4 ) % 8 )
		x = ( sector == 1 ? 8910.0 - spread : 10160.0 + spread ) + RandomFloatRange( -15.0, 15.0 )
		y = 4690.0 + ( ( index / 4 * 7 ) % 15 ) * 118.0 + RandomFloatRange( -20.0, 20.0 )
	}
	TraceResults ground = TraceLine( <x,y,-3740>, <x,y,-5500>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
	if( ground.startSolid || ground.fraction >= 1.0 || ground.surfaceNormal.z < 0.65 ) return false
	vector pos = ground.endPos + <0,0,12>
	if( wing && ( pos.z > -3950.0 || pos.z < -4500.0 ) ) return false
	foreach( entity player in alive )
		if( Distance( pos, player.GetOrigin() ) < 340.0 ) return false
	TraceResults clear = TraceHull( pos, pos + <0,0,2>, <-30,-30,0>, <30,30,66>, [], TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_NONE )
	if( clear.startSolid || clear.fraction < 1.0 ) return false
	int serial = siege.spawned
	bool queen = serial % 37 == 15
	bool guard = !queen && serial % 9 == 3
	entity sp = CreateSpider( 99, pos, <0,-90,0> )
	if( !IsValid( sp ) ) return false
	try
	{
		DispatchSpawn( sp )
		sp.RemoveFromAllRealms()
		sp.AddToRealm( 1 )
		int hp = queen ? 240 : ( guard ? 72 : 18 )
		if( queen || guard ) sp.SetModelScale( queen ? 1.90 : 1.38 )
		sp.SetMaxHealth( hp )
		sp.SetHealth( hp )
		sp.SetDeathNotifications( true )
		AddEntityCallback_OnKilled( sp, void function( entity dead, var dmg ) : ( queen ) {
			FS_SiegeKill( InflictorOwner( DamageInfo_GetAttacker( dmg ) ), queen )
		} )
	}
	catch( spawnErr )
	{
		if( IsValid( sp ) ) sp.Destroy()
		throw spawnErr
	}
	SiegeSlot slot
	slot.npc = sp
	slot.serial = serial
	slot.lastPos = pos
	slot.lastMove = now
	slot.retargetAt = 0.0
	slot.target = null
	slot.born = now
	siege.leftEdge = min( siege.leftEdge, pos.x )
	siege.rightEdge = max( siege.rightEdge, pos.x )
	if( sector == 1 ) siege.west++
	if( sector == 3 ) siege.east++
	slot.entry = SiegeNearest( pos, true, false )
	if( slot.entry >= 0 )
	{
		siege.entries[slot.entry].assigned++
		try
		{
			// A single open-ground gate spreads the wave without repeatedly
			// restarting the route. Release before the wall, even on a failed path.
			vector foot = siege.entries[slot.entry].foot
			float gateX = pos.x * 0.84 + foot.x * 0.16
			float gateY = 6610.0 + ( serial % 4 ) * 72.0
			// Keep a small moving screen near the landing zone. It joins
			// pursuit immediately on a drop, or during the final five seconds.
			if( wing && ( index / 4 ) % 3 == 0 && siege.initialLimit >= 12 && now < siege.started + 24.0 )
			{
				sp.EnableNPCFlag( NPC_DISABLE_SENSING )
				slot.guided = true
				slot.patrol = true
				siege.patrols++
			}
			else if( !wing && pos.y > gateY + 240.0 )
			{
				vector probe = <gateX,gateY,-3740>
				TraceResults floorHit = TraceLine( probe, probe - <0,0,1650>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
				if( !floorHit.startSolid && floorHit.fraction < 1.0 && SiegeWaypoint( slot, floorHit.endPos, <155,155,96> ) )
				{
					sp.EnableNPCFlag( NPC_DISABLE_SENSING )
					slot.guided = true
					siege.gates++
				}
			}
		}
		catch( initRouteErr )
		{
			if( !siege.warned ) printt( "[SIEGE] Approach setup", initRouteErr )
			siege.warned = true
			siege.errors++
		}
	}
	siege.slots.append( slot )
	siege.spawned++
	try { sp.SetLookDistOverride( 8500.0 ) } catch( lookDistErr ) {}
	return true
}

void function SiegeRelease( SiegeSlot slot )
{
	if( slot.guided )
	{
		slot.npc.DisableNPCFlag( NPC_DISABLE_SENSING )
		slot.guided = false
	}
	slot.released = true
}

// In the first live run all roof arrivals were on the sides. Prefer the
// nearest visible side of the building and alternate depth to avoid one funnel.
bool function SiegeSideRoute( SiegeSlot slot, vector pos )
{
	bool west = pos.x < 9560.0
	int band = ( slot.serial / 3 ) % 3
	float desiredY = band == 0 ? 5480.0 : ( band == 1 ? 5780.0 : 5920.0 )
	int best = -1
	float bestCost = 99999.0
	foreach( int i, SiegeEntry lane in siege.entries )
	{
		if( west && lane.outward.x > -0.5 ) continue
		if( !west && lane.outward.x < 0.5 ) continue
		float cost = fabs( lane.roof.y - desiredY )
		if( cost >= bestCost ) continue
		bestCost = cost
		best = i
	}
	if( best < 0 ) return false
	SiegeEntry side = siege.entries[best]
	vector inside = side.roof - side.outward * 72.0
	if( !SiegeWaypoint( slot, inside, <128,128,92> ) ) return false
	siege.sideRoutes++
	return true
}

// A player on a thin ledge may have no pathable point directly under them.
// Try alternating shoulders and then a wider approach around the obstruction.
bool function SiegeFlank( SiegeSlot slot, vector pos, vector goal )
{
	vector delta = goal - pos
	vector flat = <delta.x,delta.y,0>
	vector dir = flat.Length2D() > 1.0 ? Normalize( flat ) : <0,1,0>
	vector tangent = <-dir.y,dir.x,0>
	float flankSign = ( slot.serial + slot.detours ) % 2 == 0 ? 1.0 : -1.0
	float radius = slot.detours % 4 < 2 ? 110.0 : 185.0
	slot.detours++
	vector around = goal + tangent * ( flankSign * radius ) + dir * 40.0
	if( !SiegeWaypoint( slot, around, <76,76,125> ) ) return false
	// Give the native motor a short window to round the obstacle before
	// combat can pull it back to the exact same spot.
	slot.flankUntil = Time() + 1.15
	slot.npc.AssaultSetFightRadius( 0 )
	siege.detours++
	return true
}

void function SiegeSteer( SiegeSlot slot, array<entity> defenders, array<entity> runners, array<entity> lower, float now )
{
	entity sp = slot.npc
	if( !IsValid( sp ) || !IsAlive( sp ) ) return
	vector pos = sp.GetOrigin()
	bool hunting = runners.len() > 0 && ( slot.serial % 5 == 0 || defenders.len() == 0 )
	bool intercept = lower.len() > 0 && ( slot.patrol || slot.serial % 4 == 0 || ( defenders.len() == 0 && ( runners.len() == 0 || slot.serial % 2 == 0 ) ) )
	array<entity> pool = intercept ? lower : ( hunting ? runners : defenders )
	if( pool.len() == 0 ) return
	if( Distance( pos, slot.lastPos ) >= 48.0 )
	{
		slot.lastMove = now
		slot.lastPos = pos
	}
	bool stalled = now - slot.lastMove > 1.8
	if( slot.entry >= 0 && !slot.onRoof && pos.y < 6500.0 )
	{
		if( !slot.atWall )
		{
			int wallIndex = SiegeNearest( pos, false, false )
			SiegeEntry lane = siege.entries[wallIndex]
			if( Distance2D( pos, lane.foot ) < 210.0 && pos.z < lane.roof.z - 36.0 )
			{
				slot.atWall = true
				lane.arrivals++
				if( !siege.reached )
				{
					siege.reached = true
					siege.arrivalTime = now - siege.started
					printt( format( "[SIEGE] First arrival %.2fs, spawned %d", siege.arrivalTime, siege.spawned ) )
				}
			}
		}
		if( pos.z >= -3730.0 && pos.y < 6160.0 && pos.y > 4930.0 && pos.x > 8950.0 && pos.x < 10240.0 )
		{
			int nearestRoof = SiegeNearest( pos, false, true )
			SiegeEntry roofLane = siege.entries[nearestRoof]
			if( DotProduct( pos - roofLane.roof, roofLane.outward ) <= 48.0 )
			{
				slot.onRoof = true
				roofLane.climbs++
				if( siege.roofTime < 0.0 ) siege.roofTime = now - siege.started
			}
		}
	}
	if( slot.patrol && !slot.released && !intercept && !hunting && now < siege.started + 25.0 )
	{
		if( now >= slot.patrolAt )
		{
			slot.patrolAt = now + 2.4
			float patrolX = pos.x < 9560.0 ? 8890.0 : 10180.0
			float patrolY = pos.y > 5670.0 ? 5280.0 : 6060.0
			if( SiegeWaypoint( slot, <patrolX,patrolY,pos.z>, <175,155,150> ) ) return
			slot.patrol = false
		}
		else return
	}
	bool startingHunt = !slot.released
	if( startingHunt )
	{
		if( slot.guided && !slot.patrol && !intercept && !slot.atWall && !slot.onRoof && !hunting && !stalled && now - slot.born < 7.0 && Distance2D( pos, slot.gate ) > 190.0 )
			return
		bool hadGate = slot.guided
		SiegeRelease( slot )
		if( hadGate )
		{
			// Retire the ground goal even if the native path never reached it.
			sp.AssaultPoint( pos )
			sp.AssaultSetFightRadius( 8500 )
			if( !slot.patrol && ( stalled || now - slot.born >= 7.0 ) ) siege.earlyHunts++
		}
		slot.lastMove = now
		slot.lastPos = pos
		stalled = false
	}
	bool hasTarget = IsValid( slot.target ) && pool.contains( slot.target )
	if( slot.chasingLow != intercept ) slot.flankUntil = 0.0
	if( slot.flankUntil > 0.0 )
	{
		if( now < slot.flankUntil && hasTarget && Distance2D( pos, slot.gate ) > 72.0 ) return
		slot.flankUntil = 0.0
		sp.AssaultSetFightRadius( 8500 )
	}
	if( !hasTarget || ( stalled && now >= slot.retargetAt && pool.len() > 1 && Distance( pos, slot.target.GetOrigin() ) > 160.0 ) )
	{
		int seed = hunting ? slot.serial / 5 : slot.serial
		if( hasTarget ) slot.retries++
		slot.target = pool[ ( seed + slot.retries ) % pool.len() ]
		slot.retargetAt = now + 3.0
		sp.SetEnemy( slot.target )
	}
	else if( now >= slot.retargetAt && !IsValid( sp.GetEnemy() ) )
	{
		slot.retargetAt = now + 2.0
		sp.SetEnemy( slot.target )
	}
	if( !IsValid( slot.target ) ) return
	vector goal = slot.target.GetOrigin()
	sp.SetEnemyLKP( slot.target, goal )
	// Invalidate an old roof or flank order even when the target entity
	// has not changed. Do this once per transition, never on every tick.
	if( slot.chasingLow != intercept )
	{
		slot.chasingLow = intercept
		slot.nextRecovery = now + 1.0
		slot.usedSide = false
		sp.AssaultSetFightRadius( 8500 )
		sp.SetEnemy( slot.target )
		if( !SiegeWaypoint( slot, goal, <160,160,140> ) ) sp.AssaultPoint( pos )
		if( intercept ) siege.redirects++
		return
	}

	// Keep a direct pursuit group. The wings get one native roof approach.
	// Never redirect a moving climber or insist on a route after reaching the roof.
	bool below = pos.z < -3880.0 && goal.z > -3800.0 && !hunting
	if( startingHunt && below && slot.serial % 3 != 0 && ( pos.y > 6320.0 || pos.x < 9100.0 || pos.x > 10080.0 ) && fabs( sp.GetVelocity().z ) < 60.0 )
	{
		slot.usedSide = SiegeSideRoute( slot, pos )
		slot.nextRecovery = now + 2.5
		return
	}
	if( !stalled || now < slot.nextRecovery || siege.recoveryBudget <= 0 ) return
	if( fabs( sp.GetVelocity().z ) > 60.0 ) return
	float distanceToTarget = Distance( pos, goal )
	if( distanceToTarget < 125.0 && fabs( goal.z - pos.z ) < 55.0 )
	{
		// Avoid interrupting a stationary melee attack with a clear path.
		TraceResults sight = TraceLine( pos + <0,0,12>, goal + <0,0,14>, [ sp, slot.target ], TRACE_MASK_NPCSOLID, TRACE_COLLISION_GROUP_NONE )
		if( !sight.startSolid && sight.fraction >= 1.0 ) { slot.nextRecovery = now + 0.9; return }
	}
	siege.recoveryBudget--
	slot.nextRecovery = now + 2.2 + ( slot.serial % 5 ) * 0.12
	if( below && !slot.usedSide && Distance2D( pos, <9570,5700,-3694> ) < 1400.0 )
	{
		slot.usedSide = SiegeSideRoute( slot, pos )
		if( slot.usedSide ) return
	}
	if( distanceToTarget < 430.0 && fabs( goal.z - pos.z ) < 200.0 )
	{
		if( SiegeFlank( slot, pos, goal ) ) return
	}
	else if( below && slot.usedSide )
	{
		// Move sideways to the neighboring section of wall before trying again.
		if( SiegeFlank( slot, pos, pos + <0,-90,0> ) ) return
	}
	sp.SetEnemy( slot.target )
	SiegeWaypoint( slot, goal, <145,145,128> )
}

void function FS_SiegeStep( array<entity> alive, int safeCap, float now )
{
	if( now < siege.started || alive.len() == 0 ) return
	if( siege.lastStep < 0.0 ) siege.initialLimit = minint( safeCap, siege.cap )
	else siege.maxGap = max( siege.maxGap, now - siege.lastStep )
	siege.lastStep = now
	if( now >= siege.nextBatch )
	{
		if( siege.probes == 0 && siege.spawned == 0 )
			printt( "[SIEGE] Valid wall entries", siege.entries.len(), "of 25. Zero uses native navigation." )
		siege.nextBatch = now + 0.05
		for( int n = siege.slots.len() - 1; n >= 0; n-- )
		{
			entity sp = siege.slots[n].npc
			if( IsValid( sp ) && IsAlive( sp ) ) continue
			if( IsValid( sp ) ) sp.Destroy()
			siege.slots.fastremove( n )
		}
		int cap = minint( safeCap, siege.cap )
		int npcCount = GetNPCArray().len()
		// Split the release into three waves to leave room at narrow passages.
		float phaseAge = now - siege.started
		int waveLimit = cap
		if( phaseAge < 2.0 ) waveLimit = ( cap + 1 ) / 2
		else if( phaseAge < 4.0 ) waveLimit = ( cap * 3 + 3 ) / 4
		int budget = minint( 5, waveLimit - maxint( siege.slots.len(), npcCount ) )
		for( int attempt = 0; attempt < 10 && budget > 0; attempt++ )
		{
			if( SiegeSpawn( now, alive ) ) { budget--; npcCount++ }
		}
		siege.peakNPCs = maxint( siege.peakNPCs, npcCount )
		if( siege.spawned == 0 && siege.probes >= 184 && siege.approach > 800 )
		{
			siege.approach = maxint( 800, siege.approach - 800 )
			siege.probes = 0
			printt( "[SIEGE] Empty sector, moving front to", siege.approach )
		}
		if( siege.spawned == 0 && siege.probes >= 184 && !siege.warned )
		{
			printt( "[SIEGE] No valid ground. Reduce approach distance." )
			siege.warned = true
			throw "No valid ground for siege"
		}
	}
	siege.peak = maxint( siege.peak, siege.slots.len() )
	if( siege.capture && now >= siege.sampleAt )
	{
		siege.sampleAt = now + 1.0
		int approaching = 0
		int walls = 0
		int roofs = 0
		int live = 0
		int stationary = 0
		float low = 999999.0
		float high = -999999.0
		foreach( SiegeSlot sample in siege.slots )
		{
			if( !IsValid( sample.npc ) || !IsAlive( sample.npc ) ) continue
			live++
			if( now - sample.lastMove >= 2.0 && Distance( sample.lastPos, sample.npc.GetOrigin() ) < 48.0 ) stationary++
			float x = sample.npc.GetOrigin().x
			low = min( low, x )
			high = max( high, x )
			if( sample.onRoof ) roofs++
			else if( sample.atWall ) walls++
			else approaching++
		}
		siege.samples += format( "%.2f | %d | %d | %d | %d | %.0f | %d | %d\n", now - siege.started, live, approaching, walls, roofs, max( 0.0, high - low ), stationary, GetNPCArray().len() )
	}
	if( now < siege.nextSteer || siege.slots.len() == 0 ) return
	siege.nextSteer = now + 0.05
	array<entity> defenders = []
	array<entity> runners = []
	array<entity> lower = []
	foreach( entity p in alive )
	{
		vector playerPos = p.GetOrigin()
		if( playerPos.z < -3910.0 ) lower.append( p )
		else if( Distance2D( playerPos, <9760,5396,-3694> ) > 1250.0 ) runners.append( p )
		else defenders.append( p )
	}
	siege.recoveryBudget = 3
	int batch = minint( 12, siege.slots.len() )
	for( int k = 0; k < batch; k++ )
	{
		if( siege.cursor >= siege.slots.len() ) siege.cursor = 0
		SiegeSlot slot = siege.slots[siege.cursor++]
		try { SiegeSteer( slot, defenders, runners, lower, now ) }
		catch( err )
		{
			siege.errors++
			if( IsValid( slot.npc ) && !slot.released )
			{
				try { SiegeRelease( slot ) } catch( releaseErr ) {}
			}
			if( !siege.warned ) printt( "[SIEGE] Steering error", err )
			siege.warned = true
		}
	}
}
