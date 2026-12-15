// Server-only siege director. The round owns the roster, clock and scoring.
global function FS_SiegeStart
global function FS_SiegeStep
global function FS_SiegeStop
global function FS_SiegeConfigure

struct SiegeSlot
{
	entity npc
	int serial
	vector lastPos
	float lastMove
	float retargetAt
	entity target
}

struct
{
	array<SiegeSlot> slots = []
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

void function FS_SiegeStop()
{
	foreach( SiegeSlot slot in siege.slots )
		if( IsValid( slot.npc ) ) { try { slot.npc.Destroy() } catch( e ) {} }
	siege.slots.clear()
	if( IsValid( siege.grade ) ) { try { siege.grade.Destroy() } catch( err ) {} }
	siege.grade = null
}

void function FS_SiegeStart( float startAt )
{
	FS_SiegeStop()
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
	siege.slots.append( slot )
	siege.spawned++
	try { sp.SetLookDistOverride( 8500.0 ) } catch( lookDistErr ) {}
	return true
}

void function SiegeSteer( SiegeSlot slot, array<entity> defenders, array<entity> runners, float now )
{
	entity sp = slot.npc
	if( !IsValid( sp ) || !IsAlive( sp ) ) return
	vector pos = sp.GetOrigin()
	if( !siege.reached && pos.y < 6120.0 )
	{
		siege.reached = true
		printt( format( "[SIEGE] First arrival %.2fs, spawned %d", now - siege.started, siege.spawned ) )
	}
	if( Distance( pos, slot.lastPos ) >= 60.0 )
	{
		slot.lastMove = now
		slot.lastPos = pos
	}
	bool hunting = runners.len() > 0 && ( slot.serial % 5 == 0 || defenders.len() == 0 )
	array<entity> pool = hunting ? runners : defenders
	if( pool.len() == 0 ) return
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
	// Split the approach across the facade before feeding the actual last known position.
	if( !hunting && pos.y > 6560.0 && !stuck )
		goal = <9760.0 + ( ( slot.serial * 5 ) % 9 - 4 ) * 142.0, 6160.0, pos.z>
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
			if( !siege.warned ) printt( "[SIEGE] Steering error", err )
			siege.warned = true
		}
	}
}
