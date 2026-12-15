// Temporary props for owner-led previews. No scene records, world lights or colliders.
global function FS_ShowBuild
global function FS_ShowFrame
global function FS_ShowPause
global function FS_ShowClear

struct
{
	array<entity> props = []
	int realm = 0
	float started = 0.0
	int phase = -1
	bool paused = false
} gallery

void function FS_ShowClear()
{
	foreach( entity prop in gallery.props )
		if( IsValid( prop ) ) prop.Destroy()
	gallery.props.clear()
	gallery.realm = 0
	gallery.phase = -1
	gallery.paused = false
}

void function ShowPanel( vector pos, vector ang, float scale )
{
	entity panel = CreateEntity( "prop_dynamic" )
	gallery.props.append( panel )
	panel.SetValueForModelKey( $"mdl/industrial/glass_white_board_wall.rmdl" )
	panel.kv.solid = 0
	panel.kv.disableshadows = 1
	panel.kv.fadedist = 5500
	panel.kv.rendercolor = "135 159 177"
	panel.SetOrigin( pos )
	panel.SetAngles( ang )
	DispatchSpawn( panel )
	panel.RemoveFromAllRealms()
	panel.AddToRealm( gallery.realm )
	panel.NotSolid()
	panel.SetModelScale( scale )
	Highlight_SetNeutralHighlight( panel, "survival_item_common" )
	panel.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 1, <1,0,0> )
}

bool function FS_ShowBuild( int realm )
{
	if( realm == gallery.realm ) return true
	FS_ShowClear()
	gallery.realm = realm
	gallery.started = Time()
	try
	{
		if( realm == 56 )
		{
			// A segmented light column from ground level to the elevator exit.
			for( int k = 0; k < 13; k++ )
			{
				float z = -4264.0 + k * 57.0
				foreach( int side in [ -1, 1 ] )
					ShowPanel( <9864,5396 + side * 49,z>, <0,180,0>, 1.03 )
			}
			for( int k = 0; k < 8; k++ )
				ShowPanel( <9460 + k * 72,5990,-3662>, <0,-90,0>, 0.69 )
		}
		else
		{
			// A pair of staggered chevrons along the construction deck.
			for( int k = 0; k < 12; k++ )
			{
				float y = 4490.0 + k * 104.0
				float z = -3348.0 + ( k % 3 ) * 18.0
				ShowPanel( <1140,y,z>, <0,0,-24>, 0.92 )
				ShowPanel( <2360,y,z>, <0,180,24>, 0.92 )
			}
			for( int k = 0; k < 10; k++ )
				ShowPanel( <1240 + k * 108,5660,-3116>, <0,-90,0>, 1.0 )
		}
		FS_ShowFrame( Time() )
		return true
	}
	catch( err )
	{
		printt( "[SHOW] Build failed", err )
		FS_ShowClear()
		return false
	}
}

void function FS_ShowPause( bool pause )
{
	gallery.paused = pause
	if( !pause ) gallery.started = Time()
}

string function FS_ShowFrame( float now )
{
	if( gallery.realm == 0 || gallery.paused ) return ""
	float elapsed = now - gallery.started
	int phase = int( elapsed / 8.0 ) % 3
	bool changed = phase != gallery.phase
	gallery.phase = phase
	foreach( int idx, entity panel in gallery.props )
	{
		if( !IsValid( panel ) ) continue
		float wave = 0.5 + 0.5 * sin( elapsed * 2.5 - ( idx / 2 ) * 0.85 )
		vector cold = <0.06,0.65,1.0>
		vector hot = <1.0,0.28,0.04>
		if( phase == 1 ) { cold = <0.18,0.04,0.7>; hot = <0.1,1.0,0.52> }
		if( phase == 2 ) { cold = <0.28,0.01,0.01>; hot = <1.0,0.82,0.24> }
		panel.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 0, cold * ( 1.0 - wave ) + hot * wave )
	}
	if( !changed ) return ""
	return phase == 0 ? "Copper / Ice" : ( phase == 1 ? "Aurora" : "Fire alarm" )
}
