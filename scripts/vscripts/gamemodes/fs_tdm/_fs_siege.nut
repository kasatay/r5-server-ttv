// Server-only siege director. The round owns the roster, clock and scoring.
global function FS_SiegeStatus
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
	vector gate
	float nextRecovery = 0.0
	int detours = 0
	float flankUntil = 0.0
	int retries = 0
	vector spawnPos
	float sampleZ = 0.0
	string lastSeq = ""
	float lipUntil = 0.0
	float dropStart = -1.0
	bool chasingLow = false
	bool atWall = false
	bool onRoof = false
	int band = 0
	bool sampled = false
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
	int reportFailures = 0
	int roofStarts = 0
	int lips = 0
	int descended = 0
	float fastest = -1.0
	int redirects = 0
	float leftEdge = 99999.0
	float rightEdge = -99999.0
	int peakNPCs = 0
	int initialLimit = 0
	array<int> attempts = [0,0,0]
	array<int> created = [0,0,0]
	array<int> visible = [0,0,0]
	array<int> tested = [0,0,0]
	array<int> climbed = [0,0,0]
	array<float> firstRoof = [-1.0,-1.0,-1.0]
	int rising = 0
	int emptyNames = 0
	int openFaces = 0
	string clearance = ""
	bool animFailed = false
	int animSamples = 0
	array<string> sequences = []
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
	int depth = 2700
	int approach = 2700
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
string function FS_SiegeStatus()
{
	return format( "Осада | создано %d | пик %d | ошибок управления %d | ошибок отчёта %d", siege.spawned, siege.peak, siege.errors, siege.reportFailures )
}

void function SiegeReport()
{
	string text = format( "TTV Siege v8 | лимит %d | дистанция %d | попытки %d | создано %d | пик %d\n", siege.cap, siege.approach, siege.probes, siege.spawned, siege.peak )
	text += format( "точек у стен %d | с учётом объектов %d | проверок %d\n", siege.entries.len(), siege.propEntries, siege.surveyIndex )
	text += format( "первая стена %.2f с | крыша %.2f с | ошибок управления %d\n", siege.arrivalTime, siege.roofTime, siege.errors )
	text += format( "начальный лимит NPC %d | пик всех NPC %d | макс. интервал %.3f с\n", siege.initialLimit, siege.peakNPCs, siege.maxGap )
	text += format( "свободных коридоров фасада %d | обходов %d | промахов навигации %d\n", siege.openFaces, siege.detours, siege.noRoute )
	text += format( "Перехваты %d | с крыши %d | целей у края %d | замечены ниже %d | самый быстрый спуск %.2f с\n", siege.redirects, siege.roofStarts, siege.lips, siege.descended, siege.fastest )
	text += format( "Размах спавна X %.0f | отброшено точек %d\n", max( 0.0, siege.rightEdge - siege.leftEdge ), siege.probes - siege.spawned )
	array<string> labels = [ "За дальней", "Средняя", "Дальняя" ]
	foreach( int b, string label in labels )
		text += format( "%s | попыток %d | создано %d | открытый луч на 5 с %d/%d | на крыше %d | первый выход от старта %.2f с\n", label, siege.attempts[b], siege.created[b], siege.visible[b], siege.tested[b], siege.climbed[b], siege.firstRoof[b] )
	text += format( "Замеров %d | рост Z %d | пустых имён %d | ошибок чтения %d\n", siege.animSamples, siege.rising, siege.emptyNames, siege.animFailed ? 1 : 0 )
	text += "Отсчёт времени от телепорта. Разморозка на 5 с.\n"
	text += "время | живы | в пути | у стены | бывали на крыше | ширина X | стоят 2 с | всего NPC\n" + siege.samples
	text += "точка | стена XYZ | крыша XYZ | ближайшая к спавну | подходы к стене | выходы на крышу\n"
	foreach( int i, SiegeEntry lane in siege.entries )
		text += format( "%d | %.0f %.0f %.0f | %.0f %.0f %.0f | %d | %d | %d\n", i, lane.foot.x, lane.foot.y, lane.foot.z, lane.roof.x, lane.roof.y, lane.roof.z, lane.assigned, lane.arrivals, lane.climbs )
	text += "Фасад X | вертикаль | через край | вниз (1 свободно, 0 блок, - пропуск)\n" + siege.clearance
	text += "Анимации выборки и переходы при росте Z\n"
	foreach( string seq in siege.sequences ) text += seq + "\n"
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
		try { SiegeReport() } catch( reportErr ) { siege.reportFailures++ }
	}
	siege.entries.clear()
}

void function FS_SiegeStart( float startAt, bool capture )
{
	FS_SiegeStop()
	siege.capture = capture
	siege.peak = 0
	siege.roofStarts = 0
	siege.lips = 0
	siege.descended = 0
	siege.fastest = -1.0
	siege.redirects = 0
	siege.leftEdge = 99999.0
	siege.rightEdge = -99999.0
	siege.peakNPCs = 0
	siege.initialLimit = 0
	siege.attempts = [0,0,0]
	siege.created = [0,0,0]
	siege.visible = [0,0,0]
	siege.tested = [0,0,0]
	siege.climbed = [0,0,0]
	siege.firstRoof = [-1.0,-1.0,-1.0]
	siege.rising = 0
	siege.emptyNames = 0
	siege.openFaces = 0
	siege.clearance = ""
	siege.animFailed = false
	siege.animSamples = 0
	siege.sequences.clear()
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
	catch( err ) { siege.errors++ }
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
	}
}

// Probe an ordinary-size hull, without moving any NPC or changing navigation.
void function SiegeCheckFace( SiegeEntry entry, array<entity> ignore )
{
	vector high = entry.roof + <0,0,96>
	vector outer = <entry.foot.x,entry.foot.y,high.z>
	array<vector> pts = [entry.foot,outer,high,entry.roof]
	string row = format( "%.0f", entry.foot.x )
	bool clearPath = true
	for( int k = 0; k < 3; k++ )
	{
		if( !clearPath ) { row += " | -"; continue }
		TraceResults tr = TraceHull( pts[k], pts[k+1], <-22,-22,0>, <22,22,44>, ignore, TRACE_MASK_NPCSOLID, TRACE_COLLISION_GROUP_NONE )
		clearPath = !tr.startSolid && tr.fraction >= 1.0
		row += ( clearPath ? " | 1" : " | 0" )
	}
	if( clearPath ) siege.openFaces++
	siege.clearance += row + "\n"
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
		if( siege.capture && normal.y > 0.5 ) SiegeCheckFace( entry, ignore )
		siege.entries.append( entry )
		siege.surveyed.append( i )
		if( props ) siege.propEntries++
		return
	}
}

// Use proximity in world space. The initial lane is a reference for the report.
// Actual arrivals are classified independently of the lane the NPC was assigned.
int function SiegeNearest( vector pos, bool assign, bool roof )
{
	float best = 99999.0
	int result = -1
	foreach( int i, SiegeEntry entry in siege.entries )
	{
		vector endpoint = roof ? entry.roof : entry.foot
		float cost = Distance2D( pos, endpoint )
		if( assign && DotProduct( pos - endpoint, entry.outward ) < 0.0 ) cost += 900.0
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
	// All rows advance during the freeze. Half of attempts use the visible
	// middle field. The former courtyard row now starts behind the far row.
	int probe = siege.probes++
	int band = probe % 2 == 0 ? 1 : ( probe % 4 == 1 ? 2 : 0 )
	if( now - siege.started >= 8.0 ) band = 1
	int index = siege.attempts[band]
	siege.attempts[band]++
	int columns = 29
	int col = ( index * 11 ) % columns
	int row = ( index / columns ) % 5
	float spacing = 110.0
	float center = 9660.0
	float depth = band == 1 ? min( 1170.0, siege.approach * 0.5 ) : float( siege.approach )
	if( band == 0 ) depth += 420.0
	float x = center + ( col - columns / 2 ) * spacing + ( row % 2 ) * 32.0 + RandomFloatRange( -7.0, 7.0 )
	float y = 6020.0 + depth + row * 84.0 + RandomFloatRange( -7.0, 7.0 )
	TraceResults ground = TraceLine( <x,y,-3740>, <x,y,-5500>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
	if( ground.startSolid || ground.fraction >= 1.0 || ground.surfaceNormal.z < 0.65 ) return false
	if( ground.endPos.z < -4470.0 || ground.endPos.z > -4140.0 ) return false
	vector pos = ground.endPos + <0,0,12>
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
		if( queen || guard ) sp.SetModelScale( queen ? 3.10 : 1.75 )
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
	siege.leftEdge = min( siege.leftEdge, pos.x )
	siege.rightEdge = max( siege.rightEdge, pos.x )
	slot.spawnPos = pos
	slot.sampleZ = pos.z
	slot.band = band
	siege.created[band]++
	siege.slots.append( slot )
	siege.spawned++
	try { sp.SetLookDistOverride( 8500.0 ) } catch( lookDistErr ) {}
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
	// One geometry sample per NPC, spread across the steering batches.
	if( siege.capture && !slot.sampled && now >= siege.started + 4.5 && now < siege.started + 6.5 && defenders.len() > 0 )
	{
		slot.sampled = true
		entity observer = defenders[0]
		TraceResults viewRay = TraceLine( observer.EyePosition(), pos + <0,0,18>, [observer, sp], TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_NONE )
		siege.tested[slot.band]++
		if( !viewRay.startSolid && viewRay.fraction >= 1.0 ) siege.visible[slot.band]++
	}
	// Observe the height change independently of any order or enemy switch.
	if( slot.dropStart >= 0.0 && pos.z < -3910.0 )
	{
		float elapsed = now - slot.dropStart
		siege.descended++
		if( siege.fastest < 0.0 || elapsed < siege.fastest ) siege.fastest = elapsed
		slot.dropStart = -1.0
	}
	bool hunting = runners.len() > 0 && ( slot.serial % 5 == 0 || defenders.len() == 0 )
	bool intercept = lower.len() > 0 && ( slot.serial % 4 == 0 || ( defenders.len() == 0 && ( runners.len() == 0 || slot.serial % 2 == 0 ) ) )
	array<entity> pool = intercept ? lower : ( hunting ? runners : defenders )
	if( pool.len() == 0 ) return
	if( Distance( pos, slot.lastPos ) >= 48.0 )
	{
		slot.lastMove = now
		slot.lastPos = pos
	}
	bool stalled = now - slot.lastMove > 1.8
	// The first spiders spawn before the roof survey is complete.
	if( slot.entry < 0 && siege.entries.len() > 0 && ( siege.surveyIndex >= 25 || pos.y < 6500.0 ) )
	{
		slot.entry = SiegeNearest( slot.spawnPos, true, false )
		if( slot.entry >= 0 ) siege.entries[slot.entry].assigned++
	}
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
				siege.climbed[slot.band]++
				if( siege.firstRoof[slot.band] < 0.0 ) siege.firstRoof[slot.band] = now - siege.started
				if( siege.roofTime < 0.0 ) siege.roofTime = now - siege.started
			}
		}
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
		sp.AssaultSetFightRadius( 8500 )
		sp.SetEnemy( slot.target )
		slot.lipUntil = 0.0
		slot.dropStart = -1.0
		if( intercept )
		{
			siege.redirects++
			if( slot.onRoof && pos.z >= -3770.0 && siege.entries.len() > 0 )
			{
				siege.roofStarts++
				slot.dropStart = now
				// Approach the landing side on the roof mesh before switching floors.
				SiegeEntry edge = siege.entries[SiegeNearest( goal, false, false )]
				vector tangent = <edge.outward.y,-edge.outward.x,0>
				vector lip = edge.roof + tangent * ( ( slot.serial % 5 ) - 2 ) * 42.0
				if( Distance2D( pos, lip ) > 110.0 && SiegeWaypoint( slot, lip, <96,96,60> ) )
				{
					siege.lips++
					slot.lipUntil = now + 1.5
					return
				}
			}
		}
		if( !SiegeWaypoint( slot, goal, <160,160,140> ) ) sp.AssaultPoint( pos )
		return
	}
	if( slot.lipUntil > 0.0 )
	{
		if( now < slot.lipUntil && pos.z >= -3770.0 && Distance2D( pos, slot.gate ) > 100.0 && hasTarget ) return
		slot.lipUntil = 0.0
		sp.SetEnemy( slot.target )
		if( !SiegeWaypoint( slot, goal, <160,160,140> ) ) sp.AssaultPoint( pos )
		return
	}

	// Recover stalled NPCs locally, without assigning a side of the tower.
	bool below = pos.z < -3880.0 && goal.z > -3800.0 && !hunting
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
	if( distanceToTarget < 430.0 && fabs( goal.z - pos.z ) < 200.0 )
	{
		if( SiegeFlank( slot, pos, goal ) ) return
	}
	else if( below )
	{
		// Move sideways to the neighboring section of wall before trying again.
		if( SiegeFlank( slot, pos, pos + <0,-90,0> ) ) return
	}
	sp.SetEnemy( slot.target )
	SiegeWaypoint( slot, goal, <145,145,128> )
}

// Follow the same small sample every tick. Root motion can change position
// with zero reported velocity. Record both sides of each upward transition.
void function SiegeReadMotion()
{
	int limit = minint( 8, siege.slots.len() )
	for( int n = 0; n < limit; n++ )
	{
		SiegeSlot slot = siege.slots[n]
		entity sp = slot.npc
		if( !IsValid( sp ) || !IsAlive( sp ) ) continue
		vector pos = sp.GetOrigin()
		bool up = pos.z - slot.sampleZ > 6.0
		slot.sampleZ = pos.z
		if( up ) siege.rising++
		if( siege.animFailed ) continue
		try
		{
			string seq = sp.GetCurrentSequenceName()
			siege.animSamples++
			if( seq.len() == 0 || seq.len() > 192 ) { siege.emptyNames++; continue }
			string line = up ? "Вверх | " + slot.lastSeq + " -> " + seq : "Прочее | " + seq
			if( siege.sequences.len() < 24 && !siege.sequences.contains( line ) ) siege.sequences.append( line )
			slot.lastSeq = seq
		}
		catch( animErr ) { siege.animFailed = true }
	}
}

void function FS_SiegeStep( array<entity> alive, int safeCap, float now )
{
	if( now < siege.started || alive.len() == 0 ) return
	if( siege.lastStep < 0.0 ) siege.initialLimit = minint( safeCap, siege.cap )
	else siege.maxGap = max( siege.maxGap, now - siege.lastStep )
	siege.lastStep = now
	if( now >= siege.nextBatch )
	{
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
		// Keep the per-tick cap, but do not hold back the rear ranks.
		int budget = minint( 5, cap - maxint( siege.slots.len(), npcCount ) )
		for( int attempt = 0; attempt < 10 && budget > 0; attempt++ )
		{
			if( SiegeSpawn( now, alive ) ) { budget--; npcCount++ }
		}
		siege.peakNPCs = maxint( siege.peakNPCs, npcCount )
		if( siege.spawned == 0 && siege.probes >= 184 && siege.approach > 800 )
		{
			siege.approach = maxint( 800, siege.approach - 800 )
			siege.probes = 0
		}
		if( siege.spawned == 0 && siege.probes >= 184 && !siege.warned )
		{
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
	if( siege.capture ) SiegeReadMotion()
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
			siege.warned = true
		}
	}
}
