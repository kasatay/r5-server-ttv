global function MpAbility3Dash_Init

global function OnWeaponActivate_ability_3dash
global function OnWeaponPrimaryAttack_ability_3dash
global function OnWeaponChargeBegin_ability_3dash
global function OnWeaponChargeEnd_ability_3dash

const float PHASE_WALK_PRE_TELL_TIME = 1.5
const asset PHASE_WALK_APPEAR_PRE_FX = $"P_phase_dash_pre_end_mdl"

void function MpAbility3Dash_Init()
{
	PrecacheParticleSystem( PHASE_WALK_APPEAR_PRE_FX )
}


void function OnWeaponActivate_ability_3dash( entity weapon )
{
	if (Flowstate_Is4DMode())
		return
	#if SERVER
		entity player = weapon.GetWeaponOwner()
		EmitSoundOnEntityExceptToPlayer(player, player, "Wraith_PhaseGate_Portal_Open")

		if ( player.GetActiveWeapon( eActiveInventorySlot.mainHand ) != player.GetOffhandWeapon( OFFHAND_INVENTORY ) )
			PlayBattleChatterLineToSpeakerAndTeam( player, "bc_skydive" )
	#endif
}


var function OnWeaponPrimaryAttack_ability_3dash( entity weapon, WeaponPrimaryAttackParams attackParams )
{
	entity player = weapon.GetWeaponOwner()
	return weapon.GetWeaponSettingInt( eWeaponVar.ammo_per_shot )
}

bool function OnWeaponChargeBegin_ability_3dash( entity weapon )
{
	entity player = weapon.GetWeaponOwner()
	if ( !IsValid( player ) )
		return false
	if ( weapon.UsesClipsForAmmo() && weapon.GetWeaponPrimaryClipCount() < weapon.GetWeaponSettingInt( eWeaponVar.ammo_min_to_fire ) )
		return false
	float chargeTime = weapon.GetWeaponSettingFloat( eWeaponVar.charge_time )
	#if SERVER
		player.p.last3dashtime = Time()
		thread DashPlayer(player, chargeTime)
		PlayerUsedOffhand( player, weapon )
	#endif
	return true
}

#if SERVER

void function DashPlayer(entity player, float chargeTime)
{
	if ( !IsValid( player ) || !IsAlive( player ) )
		return
	if (Flowstate_Is4DMode())
	{
		if (player.GetOrigin().x > 0)
		{
			player.SetOrigin(player.GetOrigin() - <30000,0,0>)
		}
		else
		{
			player.SetOrigin(player.GetOrigin() + <30000,0,0>)
		}
		return
	}
	player.Zipline_Stop()

	vector eyeFlat = AnglesToForward( < 0, player.EyeAngles().y, 0 > )
	vector viewFwd = player.GetViewForward()
	vector flatFwd = < viewFwd.x, viewFwd.y, 0.0 >
	if ( LengthSqr( flatFwd ) > 0.0001 ) flatFwd = Normalize( flatFwd )
	else flatFwd = eyeFlat

	vector viewRight = player.GetViewRight()
	vector flatRight = < viewRight.x, viewRight.y, 0.0 >
	if ( LengthSqr( flatRight ) > 0.0001 ) flatRight = Normalize( flatRight )
	else flatRight = AnglesToRight( < 0, player.EyeAngles().y, 0 > )

	vector rawDir = player.GetInputAxisForward() * flatFwd + player.GetInputAxisRight() * flatRight
	vector yes
	if ( LengthSqr( rawDir ) > 0.001 )
	{
		yes = Normalize( rawDir )
	}
	else
	{
		vector curVel0 = player.GetVelocity()
		vector flatVel0 = < curVel0.x, curVel0.y, 0.0 >
		if ( LengthSqr( flatVel0 ) > 25.0 ) yes = Normalize( flatVel0 )
		else yes = flatFwd
	}

	vector originalPos = player.GetOrigin()
	vector startHull = originalPos + < 0, 0, 18.0 >
	TraceResults trFwd = TraceHull( startHull, startHull + 260.0 * yes, < -16, -16, 0 >, < 16, 16, 54 >, [player], TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_PLAYER )
	TraceResults trDown = TraceHull( trFwd.endPos, trFwd.endPos - < 0, 0, 22.0 >, < -16, -16, 0 >, < 16, 16, 72 >, [player], TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_PLAYER )
	vector destPos = trDown.endPos

	vector curVel = player.GetVelocity()
	float curAlong = DotProduct( < curVel.x, curVel.y, 0.0 >, yes )
	float targetSpd = min( 560.0, max( 420.0, curAlong * 0.75 + 180.0 ) )
	vector outHoriz = yes * targetSpd
	float keepZ = player.IsOnGround() ? max( curVel.z, 75.0 ) : curVel.z

	player.SetOrigin( destPos )
	if ( PutEntityInSafeSpot( player, null, null, player.GetOrigin(), player.GetOrigin() ) )
	{
		player.SetVelocity( < outHoriz.x, outHoriz.y, keepZ > )
	}
	else
	{
		player.SetOrigin( originalPos )
		player.SetVelocity( < outHoriz.x, outHoriz.y, keepZ > )
	}
}

#endif
void function OnWeaponChargeEnd_ability_3dash( entity weapon )
{
	entity player = weapon.GetWeaponOwner()
	if (Flowstate_Is4DMode())
	{
		weapon.EmitWeaponSound_1p3p( "Pilot_PhaseShift_End_1P", "Pilot_PhaseShift_End_3P" )
	}
	#if SERVER
		foreach ( effect in weapon.w.statusEffects )
		{
			StatusEffect_Stop( player, effect )
		}
		if ( player.IsMantling() || player.IsWallRunning() || player.p.isSkydiving )
			weapon.SetWeaponPrimaryClipCount( 0 ) //Defensive fix for the fact that primary fire isn't triggered when climbing.

	#endif
}