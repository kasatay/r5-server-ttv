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
	float nextGoal = 0.0
	float nextJump = 0.0
	float lastProgress = 0.0
	float remaining = 99999.0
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
	int corrections = 0
	int vaults = 0
	int boosts = 0
	int releases = 0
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
	string text = format( "TTV siege v2 | cap %d | approach %d | tried %d | spawned %d | peak %d\n", siege.cap, siege.approach, siege.probes, siege.spawned, siege.peak )
	text += format( "valid entries %d | prop pass %d | slices checked %d\n", siege.entries.len(), siege.propEntries, siege.surveyIndex )
	text += format( "first wall %.2fs | first roof %.2fs | steering errors %d\n", siege.arrivalTime, siege.roofTime, siege.errors )
	text += format( "course corrections %d | vault attempts %d | climb assists %d | timeouts %d\n", siege.corrections, siege.vaults, siege.boosts, siege.releases )
	text += "time | live | approaching | at wall | reached roof | live X span\n" + siege.samples
	text += "entry | wall X Y Z | roof X Y Z | assignments | nearest wall arrivals | nearest roof arrivals\n"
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
	siege.corrections = 0
	siege.vaults = 0
	siege.boosts = 0
	siege.releases = 0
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

// Permute columns to fill the whole front even with a small NPC budget.
// +Y points from the elevator shaft toward the holiday tree.
bool function SiegeSpawn( float now )
{
	int index = siege.probes++ % 184
	int col = ( index * 7 ) % 23
	int row = index / 23
	float x = 9760.0 + ( col - 11 ) * 112.0 + ( row % 2 ) * 48.0 + RandomFloatRange( -15.0, 15.0 )
	float y = 6020.0 + siege.approach + row * 116.0 + RandomFloatRange( -18.0, 18.0 )
	TraceResults ground = TraceLine( <x,y,-3740>, <x,y,-5500>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
	if( ground.startSolid || ground.fraction >= 1.0 || ground.surfaceNormal.z < 0.65 ) return false
	vector pos = ground.endPos + <0,0,12>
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
	slot.lastProgress = now
	slot.entry = SiegeNearest( pos, true, false )
	if( slot.entry >= 0 )
	{
		siege.entries[slot.entry].assigned++
		try
		{
			sp.EnableNPCFlag( NPC_DISABLE_SENSING )
			slot.guided = true
			sp.ClearEnemy()
			vector offset = siege.entries[slot.entry].foot - pos
			sp.AssaultPoint( pos + Normalize( <offset.x,offset.y,0> ) * 360.0 )
			sp.AssaultSetGoalRadius( 40 )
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

// Short, terrain-relative goals keep the nav solver from choosing one distant doorway.
// A velocity impulse still uses engine collision and gravity. Never warp a live NPC.
void function SiegeApproach( SiegeSlot slot, SiegeEntry entry, vector pos, float now )
{
	entity sp = slot.npc
	float dist = Distance2D( pos, entry.foot )
	bool climbing = dist < 210.0
	float remaining = dist + max( 0.0, entry.roof.z - pos.z )
	if( remaining < slot.remaining - 38.0 )
	{
		slot.remaining = remaining
		slot.lastProgress = now
	}
	bool stalled = now - slot.lastProgress > 0.85
	vector aim = climbing ? entry.roof : entry.foot
	vector delta = aim - pos
	vector flat = <delta.x,delta.y,0>
	float gap = flat.Length2D()
	vector dir = gap > 2.0 ? Normalize( flat ) : entry.outward * -1.0
	vector velocity = sp.GetVelocity()
	float forward = DotProduct( velocity, dir )

	if( ( now >= slot.nextGoal || stalled ) && !( climbing && velocity.z > 155.0 ) )
	{
		slot.nextGoal = now + ( climbing ? 1.25 : 0.78 )
		vector stepGoal = aim
		if( !climbing && dist > 440.0 )
		{
			vector front = pos + dir * 360.0 + <0,0,110>
			TraceResults floorHit = TraceLine( front, front - <0,0,350>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
			if( !floorHit.startSolid && floorHit.fraction < 1.0 && floorHit.surfaceNormal.z > 0.65 )
				stepGoal = floorHit.endPos + <0,0,8>
		}
		sp.AssaultPoint( stepGoal )
		sp.AssaultSetGoalRadius( 36 )
		if( stalled ) slot.lastProgress = now
	}
	if( now < slot.nextJump || velocity.z > 155.0 ) return
	vector start = pos + <0,0,22>
	float look = climbing ? 112.0 : 220.0
	TraceResults ahead = TraceHull( start, start + dir * look, <-12,-12,0>, <12,12,24>, sp, TRACE_MASK_NPCSOLID, TRACE_COLLISION_GROUP_NONE )
	if( IsValid( ahead.hitEnt ) && ( ahead.hitEnt.IsPlayer() || ahead.hitEnt.IsNPC() ) )
		ahead = TraceHull( start, start + dir * look, <-12,-12,0>, <12,12,24>, sp, TRACE_MASK_NPCSOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
	bool wall = !ahead.startSolid && ahead.fraction < 1.0 && fabs( ahead.surfaceNormal.z ) < 0.65
	if( wall )
	{
		vector high = start + <0,0,152>
		TraceResults up = TraceHull( start, high, <-16,-16,0>, <16,16,30>, sp, TRACE_MASK_NPCSOLID, TRACE_COLLISION_GROUP_NONE )
		if( up.startSolid || up.fraction < 1.0 ) return
		if( climbing )
		{
			// Assist upward against the wall immediately in front of this spider.
			if( velocity.z < 80.0 && ( stalled || forward < 95.0 ) )
			{
				sp.SetVelocity( ahead.surfaceNormal * -95.0 + <0,0,485> )
				slot.nextJump = now + 0.42
				siege.boosts++
			}
			return
		}
		TraceResults over = TraceHull( high, high + dir * 265.0, <-18,-18,0>, <18,18,40>, sp, TRACE_MASK_NPCSOLID, TRACE_COLLISION_GROUP_NONE )
		if( !over.startSolid && over.fraction >= 1.0 && fabs( velocity.z ) < 110.0 )
		{
			sp.SetVelocity( dir * 305.0 + <0,0,525> )
			slot.nextJump = now + 0.95
			siege.vaults++
		}
		return
	}
	if( !ahead.startSolid && ahead.fraction >= 1.0 && !climbing && ( stalled || forward < 80.0 || forward < velocity.Length2D() * 0.65 ) && fabs( velocity.z ) < 90.0 )
	{
		sp.SetVelocity( dir * 330.0 + <0,0,velocity.z> )
		slot.nextJump = now + 0.18
		siege.corrections++
	}
}

void function SiegeSteer( SiegeSlot slot, array<entity> defenders, array<entity> runners, float now )
{
	entity sp = slot.npc
	if( !IsValid( sp ) || !IsAlive( sp ) ) return
	vector pos = sp.GetOrigin()
	bool hunting = runners.len() > 0 && ( slot.serial % 5 == 0 || defenders.len() == 0 )
	array<entity> pool = hunting ? runners : defenders
	if( pool.len() == 0 ) return
	if( slot.entry >= 0 && !slot.onRoof )
	{
		SiegeEntry planned = siege.entries[slot.entry]
		float rangeToFoot = Distance2D( pos, planned.foot )
		// Once close to the facade prefer the physically nearest wall to crossing lanes.
		if( rangeToFoot < 530.0 || pos.y < 6500.0 )
		{
			int nearby = SiegeNearest( pos, false, false )
			if( nearby >= 0 && Distance2D( pos, siege.entries[nearby].foot ) + 65.0 < rangeToFoot )
			{
				slot.entry = nearby
				slot.nextGoal = 0.0
				slot.remaining = 99999.0
			}
		}
		SiegeEntry lane = siege.entries[slot.entry]
		if( !slot.atWall && Distance2D( pos, lane.foot ) < 210.0 && pos.z < lane.roof.z - 36.0 )
		{
			slot.atWall = true
			slot.nextGoal = 0.0
			int wallIndex = SiegeNearest( pos, false, false )
			siege.entries[wallIndex].arrivals++
			if( !siege.reached )
			{
				siege.reached = true
				siege.arrivalTime = now - siege.started
				printt( format( "[SIEGE] First arrival %.2fs, spawned %d", siege.arrivalTime, siege.spawned ) )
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
		if( !slot.released && !slot.onRoof && !hunting )
		{
			bool closeEnemy = false
			foreach( entity defender in defenders )
			{
				vector enemyPos = defender.GetOrigin()
				if( fabs( pos.z - enemyPos.z ) < 90.0 && Distance( pos, enemyPos ) < 260.0 )
				{
					closeEnemy = true
					break
				}
			}
			if( !closeEnemy && now - slot.born < 14.0 )
			{
				SiegeApproach( slot, lane, pos, now )
				return
			}
			if( !closeEnemy ) siege.releases++
		}
	}
	if( !slot.released )
	{
		SiegeRelease( slot )
		slot.lastMove = now
		slot.lastPos = pos
	}
	if( Distance( pos, slot.lastPos ) >= 60.0 )
	{
		slot.lastMove = now
		slot.lastPos = pos
	}
	bool stuck = now - slot.lastMove > 2.0
	if( stuck || now >= slot.retargetAt || !pool.contains( slot.target ) )
	{
		int seed = hunting ? slot.serial / 5 : slot.serial
		slot.target = pool[ ( seed + ( stuck ? RandomInt( pool.len() ) : 0 ) ) % pool.len() ]
		slot.retargetAt = now + 2.5 + ( slot.serial % 7 ) * 0.17
		sp.SetEnemy( slot.target )
	}
	if( !IsValid( slot.target ) ) return
	vector goal = slot.target.GetOrigin()
	sp.SetEnemyLKP( slot.target, goal )
	if( stuck )
	{
		slot.lastMove = now
		sp.AssaultPoint( goal )
	}
}

void function FS_SiegeStep( array<entity> alive, int safeCap, float now )
{
	if( now < siege.started || alive.len() == 0 ) return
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
		int budget = minint( 5, cap - maxint( siege.slots.len(), GetNPCArray().len() ) )
		for( int attempt = 0; attempt < 10 && budget > 0; attempt++ )
		{
			if( SiegeSpawn( now ) ) budget--
		}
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
		float low = 999999.0
		float high = -999999.0
		foreach( SiegeSlot sample in siege.slots )
		{
			if( !IsValid( sample.npc ) || !IsAlive( sample.npc ) ) continue
			live++
			float x = sample.npc.GetOrigin().x
			low = min( low, x )
			high = max( high, x )
			if( sample.onRoof ) roofs++
			else if( sample.atWall ) walls++
			else approaching++
		}
		siege.samples += format( "%.2f | %d | %d | %d | %d | %.0f\n", now - siege.started, live, approaching, walls, roofs, max( 0.0, high - low ) )
	}
	if( now < siege.nextSteer || siege.slots.len() == 0 ) return
	siege.nextSteer = now + 0.05
	array<entity> defenders = []
	array<entity> runners = []
	foreach( entity p in alive )
	{
		if( Distance2D( p.GetOrigin(), <9760,5396,-3694> ) > 1250.0 ) runners.append( p )
		else defenders.append( p )
	}
	int batch = minint( 12, siege.slots.len() )
	for( int k = 0; k < batch; k++ )
	{
		if( siege.cursor >= siege.slots.len() ) siege.cursor = 0
		SiegeSlot slot = siege.slots[siege.cursor++]
		try { SiegeSteer( slot, defenders, runners, now ) }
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
