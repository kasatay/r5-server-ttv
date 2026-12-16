//TODO: Abstract gamemode specific logic into each gamemodes own file 
//		and make logic in this script modular ( template-like ) by setting up
//		callback systems and allowing logic to be defined outside of this file

global function FS_SiegeKill
global function FS_TTV_Notice
global function _CustomTDM_Init
global function _RegisterLocation
global function CharSelect
global function CreateAnimatedLegend
global function Message
global function shuffleArray
global function WpnAutoReloadOnKill
global function GetTDMState
global function SetTdmStateToNextRound
global function SetTdmStateToInProgress
global function SetFallTriggersStatus
global function CreateShipRoomFallTriggers
global function GiveFlowstateOvershield
global function IsAdmin
global function Flowstate_ServerSaveChat
global function GetWhiteListedWeapons
global function GetWhiteListedAbilities
global function GiveRandomPrimaryWeaponMetagame
global function GiveRandomSecondaryWeaponMetagame
global function LoadCustomWeapon
global function getkd

global function ClientCommand_SpectateEnemies
global function	ClientCommand_RebalanceTeams
global function	ClientCommand_FlowstateKick
global function	ClientCommand_ShowLatency
global function WpnPulloutOnRespawn
global function ReCheckGodMode
global function GetBestPlayer
global function SendScoreboardToClient
global function GetMainRingBoundary
global function GetScoreboardShowingState
global function is1v1EnabledAndAllowed
global function ForceSaveOgSkyboxOrigin

//cool stuff
global function SpawnCyberdyne
global function SpawnLockout
global function SpawnChill
global function GiveRandomPrimaryWeaponHalo
global function GiveRandomSecondaryWeaponHalo
global function GetServerPropsInDmFile

global function HaloMod_Cyberdyne_CreateFanPusher
global function HisWattsons_HaloModFFA_KillStreakAnnounce
global function SetupInfiniteAmmoForWeapon
global function FSDM_GetSelectedLocation
global function Flowstate_GrantSpawnImmunity
global function GetBlackListedWeapons
global function DM__OnEntitiesDidLoad
global function DissolveItem

//R5R.DEV Tracker
global function ReturnChatArray //not really used yet
global function GetCurrentRound 
global function Tracker_SetChampionOnPersistenceLoad
global float g_fCurrentRoundEndTime
global function GetChampionShowingState
global function SetChampionShowingState
global function WaitForChampionToFinish
global const float SHORT_CHAMPION_CARD_TIME = 7.0
global function FS_ResetMapLighting
global function PrintKillHistoryFor
global function _GetAppropriateSpawnLocation
global function Flowstate_IsRealisticMode
global function Halo_GotoNextPlaylist
global function HaloMod_HandlePlayerModel
global function EndRound
global function PrimaryWeaponMetagame_Init
global function FS_GiveRandomMelee
global function IsHeirloomRegistered
global function Flowstate_ForceMapChange
#if DEVELOPER
	global function DEV_NextRound
#endif

global function AddCallback_OnTdmStateEnter_InProgress
global function AddCallback_OnTdmStateEnter_EndGame
global function SetFSCallback_ShouldTimerEnd
global function AddFSCallback_OnRespawned

global function Message_New //deprecated, use LocalEventMsg() ~mkos
global function ServerMsgToBox //not used

global function SetPlayerCustomModel
global function ResetLoadedWeapons //tracker override

global function ClientCommand_SaveCurrentWeapons
global function ClientCommand_GiveWeapon

global function ValidateWeaponTgiveSettings
global function GetCommunityHeirlooms
global function FS_InitCommunityHeirlooms

global function CreateFlowStateDeathBoxForPlayer


const string WHITE_SHIELD = "armor_pickup_lv1"
const string BLUE_SHIELD = "armor_pickup_lv2"
const string PURPLE_SHIELD = "armor_pickup_lv3"

global const int FLOWSTATE_START_TIME_DELAY = 2
bool debugging = false
global bool VOTING_PHASE_ENABLE = true
global bool SCOREBOARD_ENABLE = true

global table<string,string> weaponlist
global table<string,string> skilllist
global array<int> characterslist = [0,4,5,6,7,8,9,10]

global bool isBrightWaterByZer0 = false
global const float KILLLEADER_STREAK_ANNOUNCE_TIME = 5
table playersInfo

global function CheckForObservedTarget
global function FS_Hack_CreateBulletsCollisionVolume

const float STATIC_WAIT_TIME = 1.0

global struct Heirloom
{
	string melee
	string primary
	int id
}

struct 
{
	string scriptversion = ""
    int tdmState = eTDMState.NEXT_ROUND_NOW
    int nextMapIndex = 0
	bool mapIndexChanged = true
	array<entity> playerSpawnedProps
	int SameKillerStoredKills=0
	array<string> blacklistedWeapons
	array<string> blacklistedAbilities
	array<LocationSettings> locationSettings
    LocationSettings& selectedLocation
	array<vector> thisroundDroppodSpawns
    entity ringBoundary
	entity previousChampion
	entity previousChallenger
	int maxPlayers
	int maxTeams
	int currentRound = 1

	array<string> mAdmins
	int randomprimary
    int randomsecondary
    int randomult
    int randomtac

    entity supercooldropship
	bool isshipalive = false
	array<LocationSettings> droplocationSettings
    LocationSettings& dropselectedLocation
	
	array< int > haloModAvailableColors = [ 0, 1, 2, 3, 4, 5, 6, 7 ]

	bool FallTriggersEnabled = false
	bool mapSkyToggle = false
	array<string> allChatLines
	array<string> battlelog
	string authkey = "1234"
	bool isLoadingCustomMap = false
	vector ogSkyboxOrigin
	int winnerTeam
	
	array< void functionref() > tdmStateInProgressCallbacks
	array< void functionref() > tdmStateEndGameCallbacks
	array< void functionref( entity ) > flowstateOnRespawnedCallbacks
	
	bool bIsChampionShowing
	table<string, LocationSettings> locationSettingsMap = {}
	
	array< string > metagameWeaponsPrimary
	array< string > metagameWeaponsSecondary
	
	bool is1v1GameType
	
	array<Heirloom> heirlooms
	array<ItemFlavor> characters
	
	bool functionref( int ) ShouldTimerEnd = null
	int __communityHeirloomRegisterID = 0

} file

struct
{
    array<entity> votedPlayers
    bool votingtime = false
	bool scoreboardShowing = false
    bool votestied = false
    array<int> mapVotes
    array<int> mapIds
    int mappicked = 0
	bool forceRoundMapChange = false
} FS_DM

struct 
{
	bool ForceCharacter
	bool is_halo_gamemode
	bool RandomCharacterOnSpawn
	bool GiveAllOpticsToPlayer
	bool hackersVsPros
	bool enable_afk_thread
	bool enable_ping_kick
	bool BattleLogEnable
	bool BattleLog_Linux
	bool ChatLogEnable
	bool end_match_message
	bool rotate_map
	bool flowstate_1v1mode
	bool enable_oddball_gamemode
	bool patch_waiting_area
	bool ReloadTacticalOnRespawn
	bool ReloadUltimateOnRespawn
	bool RandomHaloGuns
	bool DroppodsOnPlayerConnected
	bool EndlessFFAorTDM
	bool enable_global_chat
	bool allow_cfgs
	bool fs_lgduels_1v1
	bool give_random_custom_models_toall
	bool bIs1v1ModeEnabled
	bool show_short_champion_screen
	bool bIsRealisticMode
	bool bEnableHelmets
	bool flowstate_givecharms_weapons
	
	string custom_match_ending_title
	string custom_match_ending_message
	string maplist
	string Admins
	
	int endgame_delay
	int give_weapon_stack_count_amount
	
	float aimassist_magnet_pc
	float ring_radius_padding
	float default_ibmm_wait
} flowstateSettings

struct TrackerRecap
{
	string uid
	int kills 
	int damage 
	int score
}

void function InitializePlaylistSettings()
{
	flowstateSettings.ForceCharacter 						= GetCurrentPlaylistVarBool( "flowstateForceCharacter", false )
	flowstateSettings.is_halo_gamemode 						= GetCurrentPlaylistVarBool( "is_halo_gamemode", false )
	flowstateSettings.RandomCharacterOnSpawn 				= GetCurrentPlaylistVarBool( "flowstateRandomCharacterOnSpawn", false )
	flowstateSettings.GiveAllOpticsToPlayer 				= GetCurrentPlaylistVarBool( "flowstateGiveAllOpticsToPlayer", false )
	flowstateSettings.hackersVsPros 						= GetCurrentPlaylistVarBool( "flowstate_hackersVsPros", false )
	flowstateSettings.enable_afk_thread 					= GetCurrentPlaylistVarBool( "enable_afk_thread", false )
	flowstateSettings.enable_ping_kick 						= GetCurrentPlaylistVarBool( "enable_ping_kick", false )
	flowstateSettings.aimassist_magnet_pc 					= GetCurrentPlaylistVarFloat( "aimassist_magnet_pc", 0.0 )
	flowstateSettings.BattleLogEnable 						= GetCurrentPlaylistVarBool( "flowstateBattleLogEnable", false )
	flowstateSettings.BattleLog_Linux 						= GetCurrentPlaylistVarBool( "flowstateBattleLog_Linux", false )
	flowstateSettings.ChatLogEnable 						= GetCurrentPlaylistVarBool( "flowstateChatLogEnable", false )
	flowstateSettings.custom_match_ending_title 			= GetCurrentPlaylistVarString( "custom_match_ending_title", "Server clean up incoming" )
	flowstateSettings.custom_match_ending_message 			= GetCurrentPlaylistVarString( "custom_match_ending_message", "Don't leave. Server is going to reload to avoid lag." )
	flowstateSettings.end_match_message 					= GetCurrentPlaylistVarBool( "end_match_message",true )
	flowstateSettings.rotate_map 							= GetCurrentPlaylistVarBool( "rotate_map", false )
	flowstateSettings.maplist 								= GetCurrentPlaylistVarString( "maplist", "" )
	flowstateSettings.ring_radius_padding 					= GetCurrentPlaylistVarFloat( "ring_radius_padding", 800 )
	flowstateSettings.Admins 								= GetCurrentPlaylistVarString( "Admins", "" )
	flowstateSettings.flowstate_1v1mode 					= GetCurrentPlaylistVarBool( "flowstate_1v1mode", false )
	flowstateSettings.enable_oddball_gamemode 				= GetCurrentPlaylistVarBool( "enable_oddball_gamemode", false )
	flowstateSettings.default_ibmm_wait 					= GetCurrentPlaylistVarFloat( "default_ibmm_wait", 0 )
	flowstateSettings.ReloadTacticalOnRespawn 				= GetCurrentPlaylistVarBool( "flowstateReloadTacticalOnRespawn", false )
	flowstateSettings.ReloadUltimateOnRespawn 				= GetCurrentPlaylistVarBool( "flowstateReloadUltimateOnRespawn", false )
	flowstateSettings.RandomHaloGuns 						= GetCurrentPlaylistVarBool( "flowstateRandomHaloGuns", false )
	flowstateSettings.DroppodsOnPlayerConnected 			= GetCurrentPlaylistVarBool( "flowstateDroppodsOnPlayerConnected", false )
	flowstateSettings.EndlessFFAorTDM 						= GetCurrentPlaylistVarBool( "flowstateEndlessFFAorTDM", false )
	flowstateSettings.endgame_delay 						= GetCurrentPlaylistVarInt( "endgame_delay", 6 )
	flowstateSettings.enable_global_chat 					= GetCurrentPlaylistVarBool( "enable_global_chat", true)
	flowstateSettings.allow_cfgs 							= GetCurrentPlaylistVarBool( "flowstate_allow_cfgs", false )					
	flowstateSettings.give_random_custom_models_toall		= GetCurrentPlaylistVarBool( "flowstate_give_random_custom_models_toall", false )
	flowstateSettings.show_short_champion_screen			= GetCurrentPlaylistVarBool( "show_short_champion_screen", true )
	flowstateSettings.bIsRealisticMode 						= GetCurrentPlaylistVarBool( "realistic_mode", false )
	flowstateSettings.give_weapon_stack_count_amount		= GetCurrentPlaylistVarInt( "give_weapon_stack_count_amount", 0 )
	flowstateSettings.bEnableHelmets						= GetCurrentPlaylistVarBool( "enable_helmets", false )
	flowstateSettings.flowstate_givecharms_weapons			= GetCurrentPlaylistVarBool( "flowstate_givecharms_weapons", false )
}

void function SetFSCallback_ShouldTimerEnd( bool functionref( int ) callbackFunc )
{
	if( file.ShouldTimerEnd != null )
		mAssert( 0, "Tried to add callback %s with %s but it was already set as %s", string( callbackFunc ), FUNC_NAME(), string( file.ShouldTimerEnd ) )
	file.ShouldTimerEnd = callbackFunc
}

void function AddFSCallback_OnRespawned( void functionref( entity ) callbackFunc )
{
	mAssert( !file.flowstateOnRespawnedCallbacks.contains( callbackFunc ), "Tried to add callbackfunc %s() with AddFSCallback_OnRespawned more than once", string( callbackFunc ) )
	file.flowstateOnRespawnedCallbacks.append( callbackFunc )
}

bool function Flowstate_IsRealisticMode() { return flowstateSettings.bIsRealisticMode }
void function ResetLoadedWeapons( entity player ) { FS_GetState( player ).randomAllGuns = false
		ClientCommand_ResetSavedWeapons( player, [] ) }
bool function Flowstate_ForceMapChange( bool ornull setting = null ) { if( setting != null ) FS_DM.forceRoundMapChange = expect bool ( setting ); return FS_DM.forceRoundMapChange }
array<string> function ReturnChatArray() { return file.allChatLines }
int function GetCurrentRound() { return file.currentRound }

bool function bIs1v1Mode()
{
	if ( !flowstateSettings.flowstate_1v1mode && !isScenariosMode() ) return false
	if( GetCurrentPlaylistMapsCount() == 0 ) return false
	if( GetPlaylistMaps( GetCurrentPlaylistName() ).contains( GetMapName() ) ) return true
	return false
}

void function _CustomTDM_Init()
{
	InitializePlaylistSettings()
	file.scriptversion = FLOWSTATE_VERSION
	file.is1v1GameType = g_bIs1v1GameType()
	
	RegisterSignal( "EndScriptedPropsThread" )
	RegisterSignal( "FS_WaitForBlackScreen" )
	RegisterSignal( "FS_ForceDestroyAllLifts" )
	RegisterSignal( "FSOnRespawned" )
	
	if( FlowState_RandomGunsMetagame() )
	{
		PrimaryWeaponMetagame_Init()
		SecondaryWeaponMetagame_Init()
	}
	
	flowstateSettings.bIs1v1ModeEnabled = bIs1v1Mode()
	if( flowstateSettings.enable_global_chat ) SetConVarBool("sv_forceChatToTeamOnly", false)
	else SetConVarBool("sv_forceChatToTeamOnly", true)
	
	try{
		if( flowstateSettings.allow_cfgs ) SetConVarInt( "sv_quota_scriptExecsPerSecond", 20 )
		else SetConVarInt( "sv_quota_scriptExecsPerSecond", 4 )
	}catch(e)

	if ( !Flowstate_IsMovementGym() ) SurvivalFreefall_Init()
	if (Flowstate_Is4DMode()) Precache4D4Room()
	
	if( !is1v1EnabledAndAllowed() && Playlist() != ePlaylists.fs_scenarios )
	{
		PrecacheCustomMapsProps()
		de_NCanals_precache()
		PrecacheZeesMapProps()
		PrecacheDEAFPSMapProps()
	}
	
	if( flowstateSettings.is_halo_gamemode )
	{
		PrecacheCyberdyne(); PrecacheLockout(); PrecacheBeavercreek(); PrecacheChill()
		if( MapName() == eMaps.mp_rr_arena_empty ) VOTING_PHASE_ENABLE = false
	}

	if( flowstateSettings.enable_oddball_gamemode ) { VOTING_PHASE_ENABLE = false; SCOREBOARD_ENABLE = false }
	if ( Flowstate_IsMovementGym() ) { VOTING_PHASE_ENABLE = false; SCOREBOARD_ENABLE = false; PrecacheMovementGymProps() }
	if( flowstateSettings.flowstate_1v1mode || FlowState_LockPOI() ) { VOTING_PHASE_ENABLE = false; SCOREBOARD_ENABLE = true }

    __InitAdmins()
	if( Playlist() == ePlaylists.fs_grapples_n_guns ) GrapplesNGunsInit()

    AddCallback_EntitiesDidLoad( DM__OnEntitiesDidLoad )
    AddCallback_OnClientConnected( void function(entity player) {
        if (FlowState_SURF()) _OnPlayerConnectedSURF(player)
        else thread _OnPlayerConnected(player)
        UpdatePlayerCounts()		
    })

    AddCallback_OnPlayerKilled( void function( entity victim, entity attacker, var damageInfo ) {
		if ( FlowState_SURF() ) thread _OnPlayerDiedSURF( victim, attacker, damageInfo )
		else if ( !is1v1EnabledAndAllowed() ) thread _OnPlayerDied( victim, attacker, damageInfo )
	})

	if ( FlowState_SURF() ) FS_RegAdminCmd("next_round", ClientCommand_NextRoundSURF)
	else
	{
		if( !Flowstate_IsMovementGym() && !Flowstate_IsFS1v1() && !Flowstate_IsLGDuels() )
			FS_RegAdminCmd("spectate", ClientCommand_SpectateEnemies)
		FS_RegAdminCmd("teambal", ClientCommand_RebalanceTeams)
		FS_RegAdminCmd("circlenow", ClientCommand_CircleNow)
		FS_RegAdminCmd("god", ClientCommand_God)
		FS_RegAdminCmd("ungod", ClientCommand_UnGod)
		FS_RegAdminCmd("next_round", ClientCommand_NextRound)
		if( !Flowstate_IsMovementGym() && Playlist() != ePlaylists.fs_scenarios && !Flowstate_IsFastInstaGib() )
			FS_RegAdminCmd("tgive", ClientCommand_GiveWeapon)
	}

	AddClientCommandCallback("adminlogin", ClientCommand_adminlogin)
    AddClientCommandCallback("VoteForMap", ClientCommand_VoteForMap)
	
	if( !FlowState_AdminTgive() && !Flowstate_IsMovementGym() )
	{
		AddClientCommandCallback("saveguns", ClientCommand_SaveCurrentWeapons)
		AddClientCommandCallback("saveskills", ClientCommand_Maki_SaveCurSkill)
		AddClientCommandCallback("resetskills", ClientCommand_Maki_ResetSkills)
	}
	if( !Flowstate_IsMovementGym() ) AddClientCommandCallback("resetguns", ClientCommand_ResetSavedWeapons)
	if( flowstateSettings.hackersVsPros ) { AddClientCommandCallback("startcameraman", ClientCommand_setspecplayer ); AddClientCommandCallback("becomepro", ClientCommand_BecomePro ) }
		
	for(int i = 0; GetCurrentPlaylistVarString("blacklisted_weapon_" + i.tostring(), "~~none~~") != "~~none~~"; i++)
		file.blacklistedWeapons.append(GetCurrentPlaylistVarString("blacklisted_weapon_" + i.tostring(), "~~none~~"))
	for(int i = 0; GetCurrentPlaylistVarString("blacklisted_ability_" + i.tostring(), "~~none~~") != "~~none~~"; i++)
		file.blacklistedAbilities.append(GetCurrentPlaylistVarString("blacklisted_ability_" + i.tostring(), "~~none~~"))
	
	if( FlowState_SURF() )
	{
		PrecacheModel( $"mdl/thunderdome/thunderdome_cage_ceiling_256x256_06.rmdl" )
		PrecacheModel( $"mdl/thunderdome/thunderdome_cage_wall_256x256_01.rmdl" )
		thread RunSURF()
	} else thread RunTDM()
		
	if( flowstateSettings.enable_oddball_gamemode ) FsOddballInit()
	if( !isScenariosMode() ) AddSpawnCallback( "prop_survival", Common_DissolveDropable )
			
	if( Flowstate_IsRealisticMode() )
		RealisticMode_Init()
	else if( !FlowState_AdminTgive() )
	{
		AddClientCommandCallback( "CC_MenuGiveAimTrainerWeapon", FS_EventChecked_MenuGiveWeapon )
		// [PATCH P03 BEGIN]
		AddClientCommandCallback( "CC_AimTrainer_SelectWeaponSlot", FS_EventChecked_SelectWeaponSlot )
		AddClientCommandCallback( "CC_AimTrainer_WeaponSelectorClose", FS_EventChecked_CloseWeaponSelector )
		// [PATCH P03 END]
		AddCallback_OnPlayerWeaponAttachmentChanged( FSDM_OnAttachmentChanged )
	}
	
	if( is1v1EnabledAndAllowed() ) Gamemode1v1_Init( MapName() )
	if( flowstateSettings.hackersVsPros ) SetFSCallback_ShouldTimerEnd( HackerVsProsTimerFunc )
	if( flowstateSettings.enable_oddball_gamemode ) { SetFSCallback_ShouldTimerEnd( HaloOddballTimerFunc ); AddCallback_OnTdmStateEnter_EndGame( OnRoundEndOddball ) }
	if( flowstateSettings.is_halo_gamemode ) SetFSCallback_ShouldTimerEnd( HaloPlayAnnounce )

	FS_TTV_Init()
}

void function __OnEntitiesDidLoadCTF()
{
	switch( MapName() ) { case eMaps.mp_rr_arena_empty: entity skyboxCamera = GetEnt( "skybox_cam_level" ); file.ogSkyboxOrigin = skyboxCamera.GetOrigin(); break }
}

void function DM__OnEntitiesDidLoad()
{
	file.characters = clone GetAllCharacters()
	FS_InitCharacterNameMap()
	if( Gamemode() == eGamemodes.CUSTOM_CTF && Flowstate_IsHaloMode() ) { __OnEntitiesDidLoadCTF(); return }
	if( Flowstate_IsHaloMode() ) HaloAssets()
	switch( MapName() )
    {
    	case eMaps.mp_rr_canyonlands_staging: if( !Flowstate_IsLGDuels() && !is1v1EnabledAndAllowed() ) SpawnMapPropsFR(); break
		case eMaps.mp_rr_arena_empty: entity skyboxCamera = GetEnt( "skybox_cam_level" ); file.ogSkyboxOrigin = skyboxCamera.GetOrigin(); break
    }
}

void function _RegisterLocation(LocationSettings locationSettings)
{
	int index = file.locationSettings.len() 
	locationSettings.index = index
    file.locationSettings.append( locationSettings )	
	file.locationSettingsMap[ locationSettings.name ] <- locationSettings	
    file.droplocationSettings.append(locationSettings)
}

int function DetermineLockedPOI()
{ 
	int potentialPOI = GetLocationSettingsIndexByName( GetCurrentPlaylistVarString( "locked_poi_name", "" ) )
	return potentialPOI > -1 ? potentialPOI : FlowState_LockedPOI() 
}

int function GetLocationSettingsIndexByName( string name )
{
	if( name in file.locationSettingsMap ) return file.locationSettingsMap[ name ].index
	return -1
}

LocPair function _GetVotingLocation()
{
    switch( MapName() )
    {
        case eMaps.mp_rr_aqueduct: return NewLocPair(<4885, -4076, 400>, <0, -157, 0>)
        case eMaps.mp_rr_canyonlands_64k_x_64k:
        case eMaps.mp_rr_canyonlands_mu1:
        case eMaps.mp_rr_canyonlands_mu1_night: return NewLocPair(<-19459, 2127, 18404>, <0, 180, 0>)
        case eMaps.mp_rr_desertlands_holiday:
        case eMaps.mp_rr_desertlands_64k_x_64k:
        case eMaps.mp_rr_desertlands_64k_x_64k_nx: return NewLocPair(<-19459, 2127, 6404>, <0, 180, 0>)
        case eMaps.mp_rr_arena_composite: return NewLocPair(<0, 4780, 220>, <0, -90, 0>)
		case eMaps.mp_rr_desertlands_64k_x_64k_tt: return NewLocPair(<-25197, -4278, -2138>, <0, -34, 0>)
		case eMaps.mp_rr_party_crasher: return NewLocPair(<1729.17407, -3585.65137, 581.736206>, <0, 103.168709, 0>)
		case eMaps.mp_rr_arena_empty: return NewLocPair(<0,0,0>, <0, -179.447098, 0>)
		case eMaps.mp_rr_olympus:
		case eMaps.mp_rr_olympus_tt: return NewLocPair( <7008.73047, 7627.40234, -4623.99805>, <0,63,0> )
        default: mAssert(false, "No voting location for the map!")
    }
    unreachable
}

void function _OnPropDynamicSpawned(entity prop) { file.playerSpawnedProps.append(prop) }
array<entity> function GetServerPropsInDmFile() { return file.playerSpawnedProps }
int function GetTDMState() { return file.tdmState }
const array<int> IGNORE_FSDM_GAMESTATE = [ eGamemodes.fs_prophunt ]

void function SetTdmStateToNextRound()
{
	SetGlobalNetTime( "flowstate_DMRoundEndTime", -1 )
	file.tdmState = eTDMState.NEXT_ROUND_NOW
	if( !IGNORE_FSDM_GAMESTATE.contains( Gamemode() ) ) SetGlobalNetInt( "FSDM_GameState", file.tdmState )
}

void function SetTdmStateToInProgress()
{
	file.tdmState = eTDMState.IN_PROGRESS
	if( !IGNORE_FSDM_GAMESTATE.contains( Gamemode() ) ) SetGlobalNetInt( "FSDM_GameState", file.tdmState )
	foreach( callbackFunc in file.tdmStateInProgressCallbacks ) callbackFunc()
}

void function RunRoundEndCallbacks() { foreach( callbackFunc in file.tdmStateEndGameCallbacks ) callbackFunc() }
void function AddCallback_OnTdmStateEnter_InProgress( void functionref() callbackFunc ) { file.tdmStateInProgressCallbacks.append( callbackFunc ) }
void function AddCallback_OnTdmStateEnter_EndGame( void functionref() callbackFunc ) { file.tdmStateEndGameCallbacks.append( callbackFunc ) }

void function Flowstate_ServerSaveChat()
{
	if(file.allChatLines.len() == 0) return
	DevTextBufferClear()
	DevTextBufferWrite("=== Flowstate DM server - CHAT #" + GetUnixTimestamp() + " ===\n")
	int i = 0
	foreach(line in file.allChatLines) { DevTextBufferWrite(line + "\n"); i++ }
	file.allChatLines.clear()
	Warning("[!] CHAT WAS SAVED in /r5reloaded/platform/, CHAT LINES: " + i)
}

void function SetFallTriggersStatus(bool status){ file.FallTriggersEnabled = status }

LocPair function _GetAppropriateSpawnLocation( entity player )
{
	switch( GetGameState() )
    {
        case eGameState.MapVoting: return _GetVotingLocation()
        case eGameState.Playing: return FS_TTV_GetSpawnForPlayer( player )
    }
	return _GetVotingLocation()
}

struct FS_SpawnPickResult
{
	bool foundStrict = false
	vector origin = <0, 0, 0>
	vector angles = <0, 0, 0>
}

void function FS_RecordSpawnCooldown( int realm, vector pos, vector ang )
{
	float now = Time()
	for( int i = s_custom.recentSpawns.len() - 1; i >= 0; i-- )
	{
		if( ( now - s_custom.recentSpawns[ i ].time ) >= 5.0 )
			s_custom.recentSpawns.remove( i )
	}
	FS_RecentSpawn rec
	rec.realm = realm
	rec.origin = pos
	rec.angles = ang
	rec.time = now
	s_custom.recentSpawns.append( rec )
}

bool function FS_IsSpawnPosSafeForTallLegend( vector pos )
{
	string key = format( "%.0f_%.0f_%.0f", pos.x, pos.y, pos.z )
	if( key in s_custom.tallSafeCache ) return s_custom.tallSafeCache[ key ]
	// [PATCH P01 BEGIN]
	array<entity> ign = []
	if( FS_PatchOn( 1 ) )
	{
		foreach( entity ent in ArrayEntSphere( pos, 100.0 ) )
		{
			if( IsValid( ent ) && ( ent.IsPlayer() || ent.IsNPC() ) )
				ign.append( ent )
		}
	}
	TraceResults htr = TraceHull( pos + <0, 0, 4.0>, pos + <0, 0, 6.0>, <-18, -18, 0>, <18, 18, 78>, ign, TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_PLAYER )
	// [PATCH P01 END]
	bool ok = !htr.startSolid
	if( ok )
	{
		TraceResults utr = TraceLine( pos + <0, 0, 4.0>, pos + <0, 0, 80.0>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
		if( utr.fraction < 0.99 ) ok = false
	}
	s_custom.tallSafeCache[ key ] <- ok
	return ok
}

bool function FS_IsSpawnAngleBlocked20Deg( vector posA, vector angA, vector posB, vector angB, array<entity> ignoreEnts )
{
	if( fabs( posA.z - posB.z ) > 140.0 ) return false
	float d2 = Distance2D( posA, posB )
	if( d2 <= 10.0 || d2 > 2600.0 ) return false

	vector diff2D = < posB.x - posA.x, posB.y - posA.y, 0.0 >
	vector dirAB = Normalize( diff2D )
	vector fA = AnglesToForward( angA )
	vector fA2D = < fA.x, fA.y, 0.0 >
	vector fB = AnglesToForward( angB )
	vector fB2D = < fB.x, fB.y, 0.0 >
	if( LengthSqr( fA2D ) < 0.001 || LengthSqr( fB2D ) < 0.001 ) return false

	bool aLooksAtB = ( DotProduct( Normalize( fA2D ), dirAB ) >= 0.93969 )
	bool bLooksAtA = ( DotProduct( Normalize( fB2D ), -dirAB ) >= 0.93969 )
	if( !aLooksAtB && !bLooksAtA ) return false

	TraceResults tr = TraceLine( posA + <0, 0, 56.0>, posB + <0, 0, 56.0>, ignoreEnts, TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
	return ( tr.fraction >= 0.98 )
}

FS_SpawnPickResult function FS_PickBestInPoolEx( array<LocPair> pool, array<entity> aliveEnemies, entity player, float minClearDist, bool commitChoice )
{
	FS_SpawnPickResult res
	if( pool.len() == 0 )
	{
		LocPair vLoc = _GetVotingLocation()
		res.origin = vLoc.origin
		res.angles = vLoc.angles
		return res
	}

	int realm = IsValid( player ) ? FS_GetSafeAISpawnRealm( player ) : 1
	float now = Time()
	for( int i = s_custom.recentSpawns.len() - 1; i >= 0; i-- )
	{
		if( ( now - s_custom.recentSpawns[ i ].time ) >= 5.0 )
			s_custom.recentSpawns.remove( i )
	}

	vector lastOrg = <0,0,0>
	bool hasLast = false
	if( IsValid( player ) )
	{
		FS_PlayerState pst = FS_GetState( player )
		if( LengthSqr( pst.lastSpawnOrigin ) > 1.0 ) { lastOrg = pst.lastSpawnOrigin; hasLast = true }
	}

	float minClearEff = max( minClearDist, 600.0 )
	array<entity> baseIgn = []
	if( IsValid( player ) ) baseIgn.append( player )

	table<LocPair, float> dist2DMap = {}
	table<LocPair, float> sumDistMap = {}
	table<LocPair, bool> sameLastMap = {}
	array<LocPair> strictCands = []
	array<LocPair> tier1 = []
	array<LocPair> tier2 = []
	array<LocPair> tier3 = []
	array<LocPair> allScored = []

	foreach( LocPair sp in pool )
	{
		bool sameAsLast = hasLast && ( Distance( sp.origin, lastOrg ) <= 64.0 )
		float minEff = 999999.0
		float sumEff = 0.0
		foreach( entity enemy in aliveEnemies )
		{
			vector eo = enemy.GetOrigin()
			float d2 = Distance2D( eo, sp.origin )
			float dz = fabs( eo.z - sp.origin.z )
			float eff = ( dz >= 110.0 ) ? ( d2 + dz * 1.15 ) : d2
			if( eff < minEff ) minEff = eff
			sumEff += eff
		}
		if( aliveEnemies.len() == 0 ) sumEff = 999999.0

		dist2DMap[ sp ] <- minEff
		sumDistMap[ sp ] <- sumEff
		sameLastMap[ sp ] <- sameAsLast
		allScored.append( sp )
		if( minEff >= minClearEff ) strictCands.append( sp )
	}

	if( strictCands.len() > 0 )
	{
		strictCands.sort( int function( LocPair a, LocPair b ) : ( dist2DMap, sumDistMap ) {
			if( dist2DMap[ a ] > dist2DMap[ b ] + 1.0 ) return -1
			if( dist2DMap[ a ] + 1.0 < dist2DMap[ b ] ) return 1
			if( sumDistMap[ a ] > sumDistMap[ b ] ) return -1
			if( sumDistMap[ a ] < sumDistMap[ b ] ) return 1
			return 0
		})
		int maxCheck = minint( strictCands.len(), 12 )
		for( int idxC = 0; idxC < maxCheck; idxC++ )
		{
			LocPair sp = strictCands[ idxC ]
			if( tier1.len() >= 3 && dist2DMap[ sp ] < dist2DMap[ tier1[ 0 ] ] * 0.85 ) break
			bool sameAsLast = sameLastMap[ sp ]
			bool tallSafe = FS_IsSpawnPosSafeForTallLegend( sp.origin )
			if( tallSafe && !sameAsLast )
			{
				bool angBlocked = false
				foreach( entity enemy in aliveEnemies )
				{
					array<entity> ign = clone baseIgn
					ign.append( enemy )
					if( FS_IsSpawnAngleBlocked20Deg( sp.origin, sp.angles, enemy.GetOrigin(), enemy.EyeAngles(), ign ) )
					{
						angBlocked = true
						break
					}
				}
				if( !angBlocked )
				{
					foreach( FS_RecentSpawn rs in s_custom.recentSpawns )
					{
						if( rs.realm != realm ) continue
						if( FS_IsSpawnAngleBlocked20Deg( sp.origin, sp.angles, rs.origin, rs.angles, baseIgn ) )
						{
							angBlocked = true
							break
						}
					}
				}
				if( !angBlocked ) tier1.append( sp )
				tier2.append( sp )
			}
			tier3.append( sp )
		}
	}

	vector chosenOrg = pool[ 0 ].origin
	vector chosenAng = pool[ 0 ].angles
	if( tier1.len() > 0 )
	{
		tier1.sort( int function( LocPair a, LocPair b ) : ( dist2DMap, sumDistMap ) {
			if( dist2DMap[ a ] > dist2DMap[ b ] + 1.0 ) return -1
			if( dist2DMap[ a ] + 1.0 < dist2DMap[ b ] ) return 1
			if( sumDistMap[ a ] > sumDistMap[ b ] ) return -1
			if( sumDistMap[ a ] < sumDistMap[ b ] ) return 1
			return 0
		})
		float bestD = dist2DMap[ tier1[ 0 ] ]
		array<LocPair> farPool = []
		int lim1 = minint( tier1.len(), 3 )
		for( int i = 0; i < lim1; i++ ) { if( dist2DMap[ tier1[ i ] ] >= bestD * 0.85 ) farPool.append( tier1[ i ] ) }
		if( farPool.len() == 0 ) farPool.append( tier1[ 0 ] )
		LocPair p1 = farPool.getrandom()
		chosenOrg = p1.origin
		chosenAng = p1.angles
		res.foundStrict = true
	}
	else if( tier2.len() > 0 )
	{
		tier2.sort( int function( LocPair a, LocPair b ) : ( dist2DMap, sumDistMap ) {
			if( dist2DMap[ a ] > dist2DMap[ b ] + 1.0 ) return -1
			if( dist2DMap[ a ] + 1.0 < dist2DMap[ b ] ) return 1
			if( sumDistMap[ a ] > sumDistMap[ b ] ) return -1
			if( sumDistMap[ a ] < sumDistMap[ b ] ) return 1
			return 0
		})
		float bestD2 = dist2DMap[ tier2[ 0 ] ]
		array<LocPair> farPool2 = []
		int lim2 = minint( tier2.len(), 2 )
		for( int i = 0; i < lim2; i++ ) { if( dist2DMap[ tier2[ i ] ] >= bestD2 * 0.85 ) farPool2.append( tier2[ i ] ) }
		if( farPool2.len() == 0 ) farPool2.append( tier2[ 0 ] )
		LocPair p2 = farPool2.getrandom()
		chosenOrg = p2.origin
		chosenAng = p2.angles
		res.foundStrict = true
	}
	else if( tier3.len() > 0 )
	{
		tier3.sort( int function( LocPair a, LocPair b ) : ( dist2DMap, sumDistMap ) {
			if( dist2DMap[ a ] > dist2DMap[ b ] + 1.0 ) return -1
			if( dist2DMap[ a ] + 1.0 < dist2DMap[ b ] ) return 1
			if( sumDistMap[ a ] > sumDistMap[ b ] ) return -1
			if( sumDistMap[ a ] < sumDistMap[ b ] ) return 1
			return 0
		})
		LocPair p3 = tier3[ 0 ]
		chosenOrg = p3.origin
		chosenAng = p3.angles
		res.foundStrict = true
	}
	else
	{
		allScored.sort( int function( LocPair a, LocPair b ) : ( dist2DMap, sumDistMap ) {
			if( dist2DMap[ a ] > dist2DMap[ b ] + 1.0 ) return -1
			if( dist2DMap[ a ] + 1.0 < dist2DMap[ b ] ) return 1
			if( sumDistMap[ a ] > sumDistMap[ b ] ) return -1
			if( sumDistMap[ a ] < sumDistMap[ b ] ) return 1
			return 0
		})
		float bestFb = dist2DMap[ allScored[ 0 ] ]
		array<LocPair> fbList = []
		int lim = minint( allScored.len(), 3 )
		for( int i = 0; i < lim; i++ )
		{
			if( dist2DMap[ allScored[ i ] ] < bestFb * 0.85 ) continue
			if( !hasLast || allScored.len() == 1 || Distance( allScored[i].origin, lastOrg ) > 64.0 )
				fbList.append( allScored[i] )
		}
		if( fbList.len() > 0 )
		{
			LocPair pFb = fbList.getrandom()
			chosenOrg = pFb.origin
			chosenAng = pFb.angles
		}
		else
		{
			chosenOrg = allScored[0].origin
			chosenAng = allScored[0].angles
		}
		res.foundStrict = false
	}

	res.origin = chosenOrg
	res.angles = chosenAng
	if( commitChoice )
	{
		if( IsValid( player ) ) FS_GetState( player ).lastSpawnOrigin = chosenOrg
		FS_RecordSpawnCooldown( realm, chosenOrg, chosenAng )
	}
	return res
}

LocPair function FS_PickBestRandomFromPool( array<LocPair> pool, array<entity> aliveEnemies, entity player, float minClearDist )
{
	FS_SpawnPickResult r = FS_PickBestInPoolEx( pool, aliveEnemies, player, minClearDist, true )
	return NewLocPair( r.origin, r.angles )
}

LocPair function Flowstate_GetBestSpawnPointFFA( entity player = null )
{
	array<entity> aliveEnemies = []
	foreach( entity other in GetPlayerArray_Alive() )
	{
		if( IsValid( player ) )
		{
			if( other == player || other.p.isSpectating ) continue
			if( !other.DoesShareRealms( player ) ) continue
			if( FS_IsPlayerExcludedFromRealms( other ) || FS_IsPlayerInRest( other ) ) continue
		}
		aliveEnemies.append( other )
	}

	int realm = IsValid( player ) ? FS_GetSafeAISpawnRealm( player ) : 1

	if( s_custom.activeArena == "ttv" && !s_custom.bIsZoneBig && !s_custom.bHasCustomZoneCenter )
	{
		array<LocPair> indoorPool = FS_TTV_GetTTVIndoorSpawns()
		if( indoorPool.len() > 0 )
		{
			FS_SpawnPickResult inRes = FS_PickBestInPoolEx( indoorPool, aliveEnemies, player, 600.0, false )
			if( inRes.foundStrict )
			{
				if( IsValid( player ) ) FS_GetState( player ).lastSpawnOrigin = inRes.origin
				FS_RecordSpawnCooldown( realm, inRes.origin, inRes.angles )
				return NewLocPair( inRes.origin, inRes.angles )
			}
		}
		array<LocPair> combinedTTV = clone indoorPool
		combinedTTV.extend( FS_TTV_GetTTVOutdoorSpawns() )
		if( combinedTTV.len() > 0 )
			return FS_PickBestRandomFromPool( combinedTTV, aliveEnemies, player, 550.0 )
	}

	if( s_custom.activeArena == "construction" && !s_custom.bIsZoneBig && !s_custom.bHasCustomZoneCenter )
	{
		bool wantRoof = ( RandomIntRange( 1, 100 ) <= 6 )
		if( wantRoof )
		{
			array<LocPair> roofPool = FS_TTV_GetConstructionRoofSpawns()
			if( roofPool.len() > 0 )
			{
				FS_SpawnPickResult rRes = FS_PickBestInPoolEx( roofPool, aliveEnemies, player, 650.0, false )
				if( rRes.foundStrict )
				{
					if( IsValid( player ) ) FS_GetState( player ).lastSpawnOrigin = rRes.origin
					FS_RecordSpawnCooldown( realm, rRes.origin, rRes.angles )
					return NewLocPair( rRes.origin, rRes.angles )
				}
			}
		}
		array<LocPair> conIn = FS_TTV_GetConstructionIndoorSpawns()
		if( conIn.len() > 0 )
		{
			FS_SpawnPickResult cRes = FS_PickBestInPoolEx( conIn, aliveEnemies, player, 650.0, false )
			if( cRes.foundStrict )
			{
				if( IsValid( player ) ) FS_GetState( player ).lastSpawnOrigin = cRes.origin
				FS_RecordSpawnCooldown( realm, cRes.origin, cRes.angles )
				return NewLocPair( cRes.origin, cRes.angles )
			}
			return FS_PickBestRandomFromPool( conIn, aliveEnemies, player, 450.0 )
		}
	}

	if( s_custom.bHasCustomZoneCenter )
	{
		if( s_custom.customZoneIndoorSpawns.len() > 0 )
		{
			FS_SpawnPickResult zRes = FS_PickBestInPoolEx( s_custom.customZoneIndoorSpawns, aliveEnemies, player, 550.0, false )
			if( zRes.foundStrict )
			{
				if( IsValid( player ) ) FS_GetState( player ).lastSpawnOrigin = zRes.origin
				FS_RecordSpawnCooldown( realm, zRes.origin, zRes.angles )
				return NewLocPair( zRes.origin, zRes.angles )
			}
			return FS_PickBestRandomFromPool( s_custom.customZoneIndoorSpawns, aliveEnemies, player, 320.0 )
		}
		array<LocPair> inZoneLocs = []
		foreach( LocPair sp in file.selectedLocation.spawns )
		{
			if( Distance2D( sp.origin, s_custom.customZoneCenter ) <= ( s_custom.customZoneRadius - 120.0 ) )
				inZoneLocs.append( sp )
		}
		if( inZoneLocs.len() > 0 )
			return FS_PickBestRandomFromPool( inZoneLocs, aliveEnemies, player, 350.0 )
		return FS_GetNearSpawnLocation( player )
	}

	if( file.selectedLocation.spawns.len() == 0 ) return _GetVotingLocation()
	return FS_PickBestRandomFromPool( file.selectedLocation.spawns, aliveEnemies, player, 550.0 )
}

vector function GetClosestEnemyToOrigin(vector origin, int ourTeam)
{
    float minDist = -1; vector enemyOrigin = <0, 0, 0>
    foreach(player in GetPlayerArray_Alive())
    {
        if(player.GetTeam() == ourTeam) continue
        float dist = Distance(player.GetOrigin(), origin)
        if(dist < minDist || minDist < 0) { minDist = dist; enemyOrigin = player.GetOrigin() }
    }
    return enemyOrigin
}

void function DestroyPlayerProps()
{
	Signal(svGlobal.levelEnt, "EndScriptedPropsThread")
    foreach(prop in file.playerSpawnedProps) if(IsValid(prop)) prop.Destroy()
    file.playerSpawnedProps.clear()
}

void function HaloMod_Cyberdyne_CreateFanPusher(vector origin, vector angles2)
{
	EndSignal(svGlobal.levelEnt, "EndScriptedPropsThread")
	entity rotator = CreateEntity( "script_mover_lightweight" )
	rotator.kv.solid = SOLID_VPHYSICS; rotator.SetValueForModelKey( $"mdl/dev/empty_model.rmdl" ); rotator.kv.fadedist = -1; rotator.kv.SpawnAsPhysicsMover = 0; rotator.e.isDoorBlocker = true
	rotator.SetOrigin(origin); rotator.SetAngles(angles2); rotator.SetScriptName("FanPusher"); DispatchSpawn( rotator ); file.playerSpawnedProps.append(rotator)
	EmitSoundOnEntity(rotator, "HoverTank_Emit_EdgeWind")
	entity fx = StartParticleEffectInWorld_ReturnEntity( GetParticleSystemIndex( $"P_s2s_flap_wind" ), origin, Vector( angles2.x, 0, angles2.y ) ); fx.SetParent(rotator)
	entity fx2 = StartParticleEffectInWorld_ReturnEntity( GetParticleSystemIndex( $"P_s2s_flap_wind" ), origin, Vector( angles2.x, 90, angles2.y ) ); fx2.SetParent(rotator)
}

void function DissolveItem( entity prop )
{
	thread( void function( entity prop ) {
		if( !IsValid( prop ) ) return
		if( !flowstateSettings.is_halo_gamemode ) wait 4; else WaitFrame()
		if( !IsValid( prop ) ) return
		entity par = prop.GetParent()
		if( IsValid( par ) && par.GetClassName() == "prop_physics" ) prop.Dissolve( ENTITY_DISSOLVE_CORE, <0,0,0>, 200 )
	})( prop )
}

void function _OnPlayerConnected(entity player)
{
	float startTime = Time()
	while( IsDisconnected( player ) ) { WaitFrame(); if( Time() - startTime >= 3 ) break }
    if ( !IsValid( player ) ) return

	if( FS_IsSessionBanned( player ) )
	{
		Warning( "[Flowstate] -> Auto-kicking session-banned UID: " + player.GetPlayerName() + ":" + player.GetPlatformUID() )
		KickPlayerById( player.GetPlatformUID(), "You are banned from this server" )
		UpdatePlayerCounts()
		return
	}

	Survival_OnClientConnected( player )
	FS_TTV_OnPlayerConnected( player )
	
	if( flowstateSettings.hackersVsPros ) AssignCharacter(player, characterslist.getrandom())
	if( MapName() == eMaps.mp_rr_aqueduct ) {
	    CreatePanelText( player, "Flowstate", "", <3705.10547, -4487.96484, 470.03302>, <0, 190, 0>, false, 2 )
	    CreatePanelText( player, "Flowstate", "", <1111.36584, -5447.26221, 655.479858>, <0, -90, 0>, false, 2 )
	}

	player.p.lastTgiveUsedTime = Time()
	player.p.lastRestUsedTime = Time()
	
	if (FlowState_EnableMovementGym()) { _MG_OnPlayerConnected( player ); _HandleRespawn(player); return } 

	if(IsValid(player))
	{
		switch(GetGameState())
		{
			case eGameState.MapVoting:
			case eGameState.WaitingForPlayers:
			    player.FreezeControlsOnServer()
				break
			case eGameState.Playing:
				{
					player.UnfreezeControlsOnServer()
					if( file.tdmState == eTDMState.NEXT_ROUND_NOW ) break

                    array<string> InValidMaps = [ "mp_rr_canyonlands_staging", "Overflow", "Drop-Off" ]
					bool DropPodOnSpawn = flowstateSettings.DroppodsOnPlayerConnected
					bool IsStaging = InValidMaps.find( GetMapName() ) != -1
					bool IsMapValid = InValidMaps.find(file.selectedLocation.name) != -1
					
					if(file.tdmState == eTDMState.NEXT_ROUND_NOW || !DropPodOnSpawn || IsStaging || IsMapValid )
						_HandleRespawn(player)
					else
					{
						if(file.thisroundDroppodSpawns.len() > 0){
							player.p.isPlayerSpawningInDroppod = true
							thread AirDropFireteam( file.thisroundDroppodSpawns[RandomIntRangeInclusive(0, file.thisroundDroppodSpawns.len()-1)] + <0,0,15000>, <0,180,0>, "idle", 0, "droppod_fireteam", player )
							_HandleRespawn(player, true)
							player.SetAngles( <0,180,0> )
						} else _HandleRespawn(player)
					}

					if( !FS_IsPlayerProtectedAdmin( player ) && !FS_IsPlayerInRest( player ) ) FS_ForceClearInvincible( player )
					if( FS_IsOwner( player ) && FS_IsPlayerInAdminObs( player ) )
					{
						FS_PlayerState owSt = FS_GetState( player )
						FS_TTV_EnterAdminObs( player, owSt.adminNoclip, owSt.adminWatchAll, owSt.adminInvis )
						Message( player, "NOCLIP + INVIS GOD ON", "Auto admin-obs! '-' to show, 'p' to exit in place, 'play' to join.", 4 )
					}
					if(FlowState_RandomGunsEverydie()) UpgradeShields(player, true)
					if( flowstateSettings.hackersVsPros ) { SetTeam(player, TEAM_IMC); BecomeHacker(player) }
					if( MapName() == eMaps.mp_rr_arena_empty ) Remote_CallFunction_ByRef( player, "Minimap_DisableDraw_Internal" )
					if( IsValid( file.ringBoundary ) ) file.ringBoundary.Minimap_AlwaysShow( 0, player )
				}
				break
			default: break
		}
	}

	if( !flowstateSettings.hackersVsPros ) thread __HighPingCheck( player )
	if( Playlist() == ePlaylists.fs_vamp_1v1 ) { AddEntityCallback_OnDamaged( player, Vamp_OnPlayerDamaged ); AddCallback_OnWeaponAttack( Vamp_OnWeaponAttack ) }
	if( Flowstate_IsFastInstaGib() ) AddEntityCallback_OnDamaged( player, FS_Instagib_OnPlayerDamaged )
	if( is1v1EnabledAndAllowed() ) Gamemode1v1_SetPlayerGamestate( player, e1v1State.MATCH_START )
}

bool function is1v1EnabledAndAllowed() { return flowstateSettings.bIs1v1ModeEnabled }

void function __HighPingCheck(entity player)
{
	wait 12
    if( !IsValid(player) || IsAdmin(player) ) return
	if( flowstateSettings.enable_ping_kick && FlowState_KickHighPingPlayer() && (int(player.GetLatency()* 1000) - 40) > FlowState_MaxPingAllowed() )
	{
		player.FreezeControlsOnServer(); player.ForceStand(); HolsterAndDisableWeapons( player )
		LocalVarMsg( player, "#FS_AFK_KICK", eMsgUI.VAR_EVENT, 5, FlowState_MaxPingAllowed(), (int(player.GetLatency()* 1000) - 40) )
		wait 5
		if ( !IsValid( player ) ) return
		KickPlayerById( player.GetPlatformUID(), "Your ping is too high for admin limit" )
		UpdatePlayerCounts()
	}
}

void function Flowstate_AppendBattleLogEvent(entity killer, entity victim) {}
void function Flowstate_SaveBattleLogToFile() {}
void function Flowstate_SaveBattleLogToFile_Linux() {}

void function _OnPlayerDied( entity victim, entity attacker, var damageInfo )
{
	if( !IsValid( victim ) ) return
	int despawnSrc = DamageInfo_GetDamageSourceIdentifier( damageInfo )
	if( despawnSrc == eDamageSourceId.damagedef_despawn || ( victim.IsPlayer() && FS_GetState( victim ).silentDespawning ) )
		return
	bool zipDeath = s_custom.zip1v1Active && FS_GetState( victim ).zip1v1Realm != -1
	if( s_custom.endRoundSpidersActive )
	{
		FS_GetState( victim ).siegeOut = true
		FS_DetachObserversOfTarget( victim, true )
		return
	}
	FS_DetachObserversOfTarget( victim, true )
	if ( FlowState_RandomGunsEverydie() && FlowState_FIESTADeathboxes() ) CreateFlowStateDeathBoxForPlayer( victim, attacker, damageInfo )
	if( victim.p.isSpectating ) return

	bool canIdleHide = false
	vector deathPos = victim.GetOrigin()
	vector deathAng = victim.GetAngles()

	if( GetGameState() == eGameState.Playing )
	{
		FS_PlayerState vStDie = FS_GetState( victim )
        // [PATCH P33 & P43 BEGIN]
        float idleHideThresh = FS_PatchOn( 43 ) ? 5.0 : 10.0
        if( FS_PatchOn( 33 ) )
            canIdleHide = ( !s_custom.zip1v1Active && s_custom.activeEvent != "chaos" && victim.IsPlayer() && vStDie.mode == MODE_DM && !vStDie.adminObs && !vStDie.adminGod && !vStDie.idleHidden && !s_custom.funFreezeActive && ( Time() - vStDie.lastActiveInputTime >= idleHideThresh ) )
        else
            canIdleHide = ( !s_custom.zip1v1Active && victim.IsPlayer() && vStDie.mode == MODE_DM && !vStDie.adminObs && !vStDie.adminGod && !vStDie.idleHidden && !s_custom.funFreezeActive && ( Time() - vStDie.lastActiveInputTime >= idleHideThresh ) )
        // [PATCH P33 & P43 END]
		FS_SavePlayerDeathLocation( victim )
		FS_TTV_OnPlayerKilled( victim, attacker, damageInfo )
	}

	switch( GetGameState() )
    {
        case eGameState.Playing:
            int deathSerial = FS_GetState( victim ).lifeSerial
            void functionref() victimHandleFunc = void function() : ( victim, attacker, damageInfo, canIdleHide, deathPos, deathAng, deathSerial )
			{
				float decidedWaitTime = 0.0
				bool bShouldShowReplay = false
				if( false && !canIdleHide && Spectator_GetReplayIsEnabled() && IsValid( attacker ) && attacker.IsPlayer() && attacker != victim && !Flowstate_IsFastInstaGib() )
				{
					if( ShouldSetObserverTarget( attacker ) ) { decidedWaitTime = Spectator_GetReplayDelay(); bShouldShowReplay = true }
					else decidedWaitTime = Deathmatch_GetRespawnDelay()
				}
				else 
				{
					decidedWaitTime = canIdleHide ? 0.25 : Deathmatch_GetRespawnDelay()
					if( !canIdleHide && Flowstate_IsFastInstaGib() ) decidedWaitTime = STATIC_WAIT_TIME
				}

				Remote_CallFunction_ByRef( victim, "ForceScoreboardLoseFocus" )
				if( !canIdleHide ) Remote_CallFunction_NonReplay( victim, "Flowstate_ShowRespawnTimeUI", int( 0.25 + decidedWaitTime ) )

				if( !IsValid( victim ) ) return
				entity weapon = victim.GetActiveWeapon( eActiveInventorySlot.mainHand )
				if( IsValid( weapon ) && weapon.w.isInAdsCustom ) weapon.w.isInAdsCustom = false

				wait 0.25

				if( file.tdmState == eTDMState.NEXT_ROUND_NOW || !IsValid( victim ) ) return
				if( FS_GetState( victim ).lifeSerial != deathSerial || s_custom.endRoundSpidersActive || FS_GetState( victim ).zip1v1InQueue ) return

                if( canIdleHide )
                {
                    FS_PlayerState stChk = FS_GetState( victim )
                    float idleChkThresh = FS_PatchOn( 43 ) ? 5.0 : 10.0
                    if( stChk.mode == MODE_DM && !stChk.adminObs && !stChk.adminGod && ( Time() - stChk.lastActiveInputTime >= idleChkThresh ) )
                    {
                        FS_EnterIdleHiddenInPlace( victim, deathPos, deathAng )
                        return
                    }
                }

	    		if( !bShouldShowReplay )
				{
					int lifeAtDeath = FS_GetState( victim ).lifeSerial
					thread function () : ( victim, lifeAtDeath )
					{
						if( !Flowstate_IsFastInstaGib() ) wait Deathmatch_GetRespawnDelay()
						else wait STATIC_WAIT_TIME
						if( file.tdmState != eTDMState.IN_PROGRESS || !IsValid( victim ) ) return
						if( IsAlive( victim ) ) return
						FS_PlayerState stResp = FS_GetState( victim )
						if( stResp.lifeSerial != lifeAtDeath || stResp.mode == MODE_TDM || s_custom.endRoundSpidersActive ) return
						if( stResp.idleHidden || victim.p.isSpectating ) return
						if( s_custom.zip1v1Active && ( stResp.zip1v1Realm != -1 || stResp.zip1v1InQueue || stResp.zip1v1RespawnUntil > Time() ) ) return

						FS_TTV_PreRespawnCleanup( victim )
						_HandleRespawn( victim )
						if( !FS_IsPlayerProtectedAdmin( victim ) && !FS_IsPlayerInRest( victim ) && !FS_GetState( victim ).idleHidden ) FS_ForceClearInvincible( victim )
					}()
					return
				}

	    		if( file.tdmState != eTDMState.NEXT_ROUND_NOW && bShouldShowReplay && IsValid( attacker) && ShouldSetObserverTarget( attacker ) )
				{
					FS_PlayerState krSt = FS_GetState( victim )
					krSt.needsCodeRespawn = true
					krSt.needsCodeRespawnSince = Time()
					victim.FreezeControlsOnServer(); victim.SetObserverTarget( attacker ); victim.SetSpecReplayDelay( Spectator_GetReplayDelay() )
	    			victim.StartObserverMode( OBS_MODE_IN_EYE ); Remote_CallFunction_ByRef( victim, "ServerCallback_KillReplayHud_Activate" ); thread CheckForObservedTarget(victim)
	    		}

	    		if( file.tdmState != eTDMState.NEXT_ROUND_NOW && bShouldShowReplay )
				{
					if( !Flowstate_IsFastInstaGib() ) wait Spectator_GetReplayDelay(); else wait STATIC_WAIT_TIME
				}
				if( !IsValid( victim ) ) return
				if( !IsAlive( victim ) ) { FS_TTV_PreRespawnCleanup( victim ); _HandleRespawn( victim ) }
				if( !FS_IsPlayerProtectedAdmin( victim ) && !FS_IsPlayerInRest( victim ) && !FS_GetState( victim ).idleHidden ) FS_ForceClearInvincible( victim )
	    	}

            void functionref() attackerHandleFunc = void function() : (victim, attacker, damageInfo)
	    	{
	    		if(IsValid(attacker) && attacker.IsPlayer() && IsAlive(attacker) && attacker != victim)
                {
	    			bool inTDM = FS_IsPlayerInActiveTDM( attacker ) || FS_IsPlayerInActiveTDM( victim )
	    			// [PATCH P13 BEGIN]
	    			bool blockHeal = false
	    			if( FS_PatchOn( 13 ) )
	    			{
	    				bool isJugBoss = ( s_custom.activeEvent == "juggernaut" && attacker == s_custom.juggernautEnt )
	    				blockHeal = inTDM || s_custom.modVamp || ( s_custom.activeEvent == "vamp" ) || ( s_custom.activeEvent == "dodgeball" ) || isJugBoss
	    			}
	    			else
	    			{
	    				blockHeal = inTDM || FS_HasAnyActiveFun()
	    			}
	    			// [PATCH P13 END]
	    			if( !blockHeal )
	    			{
						if( flowstateSettings.bIsRealisticMode ) RealisticMode_GivePlayerBonusHeals( attacker )
						else PlayerRestoreHP( attacker, 100, Equipment_GetDefaultShieldHP() )
	    			}

	    			if(FlowState_KillshotEnabled())
					{
	    			    DamageInfo_AddCustomDamageType( damageInfo, DF_KILLSHOT )
	    			    thread EmitSoundOnEntityOnlyToPlayer( attacker, attacker, "flesh_bulletimpact_downedshot_1p_vs_3p" )
	    			}
					if( !flowstateSettings.bIsRealisticMode && !inTDM && s_custom.activeEvent != "onebullet" && s_custom.activeEvent != "jumppad" ) WpnAutoReloadOnKill( attacker )
	    			GameRules_SetTeamScore(attacker.GetTeam(), GameRules_GetTeamScore(attacker.GetTeam()) + 1)

					if( !flowstateSettings.bIsRealisticMode && !blockHeal )
					{
						array<entity> healedAssisters = []
						foreach( DamageHistoryStruct history in victim.e.recentDamageHistory )
						{
							if( Time() - history.time > 5.0 ) continue
							entity assister = history.attacker
							if( !IsValid( assister ) || !assister.IsPlayer() || !IsAlive( assister ) ) continue
							if( assister == victim || assister == attacker || healedAssisters.contains( assister ) ) continue
							if( FS_IsPlayerInActiveTDM( assister ) || FS_IsPlayerInRest( assister ) ) continue

							healedAssisters.append( assister )
							PlayerRestoreHP( assister, 100, Equipment_GetDefaultShieldHP() )
							WpnAutoReloadOnKill( assister )
							assister.SetPlayerNetInt( "assists", assister.GetPlayerNetInt( "assists" ) + 1 )
						}
					}
				}
            }
            if( !zipDeath ) thread victimHandleFunc()
            thread attackerHandleFunc()
        break
        default: _HandleRespawn(victim); break
	}
	UpdatePlayerCounts()
}

void function PlayerKillStreakAnnounce( entity attacker, string doubleKill, string tripleKill ) {}

void function FS_ClearObservedTargetCounter( entity player )
{
	if( !IsValid( player ) ) return
	if( IsValid( player.p.lastFrameObservedTarget ) )
	{
		player.p.lastFrameObservedTarget.SetPlayerNetInt( "playerObservedCount", maxint( 0, player.p.lastFrameObservedTarget.GetPlayerNetInt( "playerObservedCount" ) - 1 ) )
		player.p.lastFrameObservedTarget = null
	}
}

void function FS_SpecInputExit( entity player )
{
	if( !IsValid( player ) || !player.p.isSpectating ) return
	if( s_custom.endRoundSpidersActive ) return
	string uid = player.GetPlatformUID()
	if( !( uid in s_custom.playersByUID ) ) return
	FS_PlayerState st = s_custom.playersByUID[ uid ]
	if( ( Time() - st.specEnteredAt ) < 0.40 ) return
	if( st.specSwitchingRealm )
		st.specPendingAction = "exit"
	else
		FS_ExitSpectateSafe( player, true )
}

void function FS_SpecInputNext( entity player )
{
	if( !IsValid( player ) || !player.p.isSpectating ) return
	string uid = player.GetPlatformUID()
	if( !( uid in s_custom.playersByUID ) ) return
	FS_PlayerState st = s_custom.playersByUID[ uid ]
	if( st.specSwitchingRealm )
	{
		if( st.specPendingAction != "exit" ) st.specPendingAction = "next"
		return
	}
	FS_SpectateStepTarget( player, 1, false )
}

void function FS_SpecInputPrev( entity player )
{
	if( !IsValid( player ) || !player.p.isSpectating ) return
	string uid = player.GetPlatformUID()
	if( !( uid in s_custom.playersByUID ) ) return
	FS_PlayerState st = s_custom.playersByUID[ uid ]
	if( st.specSwitchingRealm )
	{
		if( st.specPendingAction != "exit" ) st.specPendingAction = "prev"
		return
	}
	FS_SpectateStepTarget( player, -1, false )
}

void function FS_AddSpecInputCallbacks( entity player )
{
	if( !IsValid( player ) ) return
	try { AddOptionalButtonPressedPlayerInputCallback( player, IN_JUMP, FS_SpecInputExit ) } catch( eA1 ) {}
	try { AddOptionalButtonPressedPlayerInputCallback( player, IN_ATTACK, FS_SpecInputNext ) } catch( eA2 ) {}
	try { AddOptionalButtonPressedPlayerInputCallback( player, IN_ZOOM, FS_SpecInputPrev ) } catch( eA3 ) {}
	try { AddOptionalButtonPressedPlayerInputCallback( player, IN_ZOOM_TOGGLE, FS_SpecInputPrev ) } catch( eA4 ) {}
	try { player.SetSendInputCallbacks( true ) } catch( eSic ) {}
}

void function FS_RemoveSpecInputCallbacks( entity player )
{
	if( !IsValid( player ) ) return
	try { RemoveButtonPressedPlayerInputCallback( player, IN_JUMP, FS_SpecInputExit ) } catch( eI1 ) {}
	try { RemoveButtonPressedPlayerInputCallback( player, IN_ATTACK, FS_SpecInputNext ) } catch( eI2 ) {}
	try { RemoveButtonPressedPlayerInputCallback( player, IN_ZOOM, FS_SpecInputPrev ) } catch( eI3 ) {}
	try { RemoveButtonPressedPlayerInputCallback( player, IN_ZOOM_TOGGLE, FS_SpecInputPrev ) } catch( eI4 ) {}
}

void function FS_PreparePlayerForSpectate( entity player )
{
	if( !IsValid( player ) ) return
	FS_PlayerState prepSt = FS_GetState( player )
	prepSt.needsCodeRespawn = true
	prepSt.needsCodeRespawnSince = Time()
	try {
		if( player.IsZiplining() || player.IsMountingZipline() )
			player.Zipline_Stop()
	} catch( eZip ) {}
	try { player.GrappleDetach() } catch( eGrp ) {}
	try {
		if( player.IsPhaseShifted() )
		{
			player.Signal( "ForceStopPhaseShift" )
			player.DisablePhaseShiftFlags()
		}
	} catch( ePhs ) {}
	try {
		if( player.GetParent() != null )
			player.ClearParent()
	} catch( ePar ) {}
	try { player.ClearHitboxAttachedChildren() } catch( eHb ) {}
	try {
		foreach( entity w in player.GetMainWeapons() )
		{
			if( IsValid( w ) && w.w.isInAdsCustom )
				w.w.isInAdsCustom = false
		}
	} catch( eAds ) {}
	FS_ClearAkimboForPlayer( player )
	player.Signal( "FS_CancelFairSpawn" )
	FS_TTV_SetFairSpawnActive( player, false, 0.0 )
	try { player.UnfreezeControlsOnServer() } catch( eUf ) {}
	try { player.SetVelocity( <0, 0, 0> ) } catch( eVl ) {}
	try { player.MakeInvisible() } catch( eIv ) {}
	FS_ForceMakeInvincible( player )
	try { player.SetPlayerNetBool( "hasDeathFieldImmunity", true ) } catch( eDf ) {}
	FS_SetAdminNoTarget( player, true )
	try { player.NotSolid() } catch( eNs ) {}
	FS_SetPlayerContentsPeaceful( player, true )
	FS_ClearAdminHighlight( player )
	try { player.SetPhysics( MOVETYPE_WALK ) } catch( ePhW ) {}
}

void function FS_RestorePlayerAfterSpectate( entity player )
{
	if( !IsValid( player ) ) return
	string uid = player.GetPlatformUID()
	if( !( uid in s_custom.playersByUID ) ) return
	FS_PlayerState st = s_custom.playersByUID[ uid ]
	st.specSwitchingRealm = false
	st.specSwitchStartedAt = 0.0
	if( st.adminObs ) return
	if( !st.adminGod )
	{
		FS_ForceClearInvincible( player )
		try { FS_SetAdminNoTarget( player, false ) } catch( eC4 ) {}
		try { player.e.noOwnerFriendlyFire = false } catch( eNf ) {}
		try { player.SetPlayerNetBool( "hasDeathFieldImmunity", ( st.mode == MODE_REST || st.mode == MODE_TDM || st.mode == MODE_DUEL ) ) } catch( eDfr ) {}
	}
	if( !st.adminInvis ) { try { player.MakeVisible() } catch( eC5 ) {} }
	if( !player.IsPhaseShifted() ) { try { player.Solid() } catch( eSol ) {} }
	if( st.mode != MODE_REST )
	{
		if( !s_custom.adminNoCollision )
		{
			try { EnablePlayerCollision( player ) } catch( eEp ) {}
			try { FS_SetPlayerContentsPeaceful( player, false ) } catch( eC6 ) {}
		}
		else
		{
			try { DisablePlayerCollision( player ) } catch( eDp ) {}
		}
	}
	else
	{
		try { FS_SetPlayerContentsPeaceful( player, true ) } catch( eC6r ) {}
	}
	while( player.GetMeleeDisabled() > 0 ) { try { player.ClearMeleeDisabled() } catch( eMc ) { break } }
	try { player.UnlockWeaponChange() } catch( eUc ) {}
	try { player.Server_TurnOffhandWeaponsDisabledOff() } catch( eOc ) {}
	player.p.holsterAndDisableWeaponCount = 0
	try { DeployAndEnableWeapons_Raw( player ) } catch( eDw ) {}
	try { player.UnforceStand() } catch( eUfs ) {}
	try { player.MovementEnable() } catch( eMe ) {}
	try { player.UnfreezeControlsOnServer() } catch( eUf2 ) {}
	if( !st.adminNoclip ) { try { player.SetPhysics( MOVETYPE_WALK ) } catch( eC7 ) {} }
}

void function FS_SilentDespawnForCodeRespawn( entity player )
{
	if( !IsValid( player ) || !player.IsPlayer() ) return
	FS_PlayerState st = FS_GetState( player )
	if( !IsAlive( player ) )
	{
		st.silentDespawning = false
		return
	}

	st.silentDespawning = true
	player.Signal( "FS_CancelFairSpawn" )
	FS_TTV_SetFairSpawnActive( player, false, 0.0 )

	if( player.IsObserver() )
	{
		player.SetSpecReplayDelay( 0.0 )
		try { player.SetObserverTarget( null ) } catch( eOt ) {}
		try { player.StopObserverMode() } catch( eOs ) {}
	}
	try {
		if( player.IsZiplining() || player.IsMountingZipline() )
			player.Zipline_Stop()
	} catch( eZp ) {}
	try { player.GrappleDetach() } catch( eGr ) {}
	try {
		if( player.IsPhaseShifted() )
		{
			player.Signal( "ForceStopPhaseShift" )
			player.DisablePhaseShiftFlags()
		}
	} catch( ePh ) {}
	try {
		if( player.GetParent() != null )
			player.ClearParent()
	} catch( ePr ) {}
	try { DisableDemigod( player ) } catch( eDg ) {}
	if( player.GetTeam() <= TEAM_SPECTATOR )
		SetTeam( player, st.soloTeam )

	int savedDeaths = player.GetPlayerGameStat( PGS_DEATHS )
	int savedNetDeaths = player.GetPlayerNetInt( "deaths" )

	try { TakeAllWeapons( player ) } catch( eTw ) {}
	try { SetPlayerInventory( player, [] ) } catch( eIv ) {}
	FS_ForceClearInvincible( player )
	try { player.SetShieldHealth( 0 ) } catch( eSh ) {}
	try { player.SetHealth( 1 ) } catch( eHp ) {}

	entity ws = IsValid( svGlobal.worldspawn ) ? svGlobal.worldspawn : player
	int despawnFlags = DF_BYPASS_SHIELD | DF_SKIPS_DOOMED_STATE | DF_DOOMED_HEALTH_LOSS
	try {
		player.Die( ws, ws, { scriptType = despawnFlags, damageSourceId = eDamageSourceId.damagedef_despawn } )
	} catch( eDie1 ) {}
	if( IsAlive( player ) )
	{
		FS_ForceClearInvincible( player )
		try { player.SetShieldHealth( 0 ) } catch( eSh2 ) {}
		try { player.SetHealth( 1 ) } catch( eHp2 ) {}
		try {
			player.Die( player, player, { scriptType = despawnFlags, damageSourceId = eDamageSourceId.damagedef_despawn } )
		} catch( eDie2 ) {}
	}

	try {
		player.SetPlayerGameStat( PGS_DEATHS, savedDeaths )
		player.SetPlayerNetInt( "deaths", savedNetDeaths )
	} catch( eSt ) {}
	st.silentDespawning = false
}

void function FS_ExitSpectateSafe( entity player, bool shouldRespawn, bool fromDisconnect = false )
{
    if( !IsValid( player ) ) return
    if( shouldRespawn && !fromDisconnect && s_custom.endRoundSpidersActive && FS_GetState( player ).siegeOut ) return
    string uid = player.GetPlatformUID()
    int exitSess = -1
    bool hadSpecOrObs = FS_IsPlayerSpectating( player )
    if( uid in s_custom.playersByUID )
    {
        FS_PlayerState st = s_custom.playersByUID[ uid ]
        st.specSessionId++
        exitSess = st.specSessionId
        st.specSwitchingRealm = false
        st.specSwitchStartedAt = 0.0
        st.specPendingAction = ""
        if( !fromDisconnect && ( hadSpecOrObs || st.needsCodeRespawn ) )
        {
            st.needsCodeRespawn = true
            st.needsCodeRespawnSince = Time()
            st.wasInSpectate = !FS_IsPlayerInAdminObs( player )
        }
        else if( fromDisconnect )
        {
            st.wasInSpectate = false
        }
    }
    player.Signal( "FS_StopSpecWatch" )
    FS_RemoveSpecInputCallbacks( player )
    FS_ClearObservedTargetCounter( player )
    player.SetPlayerNetInt( "spectatorTargetCount", 0 )
    player.SetSpecReplayDelay( 0.0 )
    try { player.SetPlayerCanToggleObserverMode( true ) } catch( eObsEx ) {}
    try { player.SetObserverTarget( null ) } catch( eObsT ) {}
    try { player.StopObserverMode() } catch( eObsS ) {}

    player.p.isSpectating = false
    if( fromDisconnect ) return

    Remote_CallFunction_ByRef( player, "ServerCallback_KillReplayHud_Deactivate" )
    player.p.lastTimeSpectateUsed = Time()
    FS_RestorePlayerAfterSpectate( player )
    if( shouldRespawn && GetGameState() == eGameState.Playing && file.tdmState != eTDMState.NEXT_ROUND_NOW )
    {
        if( uid in s_custom.playersByUID )
        {
            FS_PlayerState stEx = s_custom.playersByUID[ uid ]
            if( stEx.mode == MODE_REST )
            {
                FS_SetRealmForPlayer( player, REALM_REST )
                FS_EnsureRealmDoors( REALM_REST )
            }
            else if( stEx.mode == MODE_SHADOWBAN )
            {
                FS_SetRealmForPlayer( player, REALM_SHADOWBAN )
                FS_EnsureRealmDoors( REALM_SHADOWBAN )
            }
            else if( stEx.mode == MODE_DM )
            {
                if( s_custom.zip1v1Active && stEx.zip1v1Realm != -1 )
                {
                    FS_SetRealmForPlayer( player, stEx.zip1v1Realm )
                    FS_EnsureRealmDoors( stEx.zip1v1Realm, "ttv" )
                }
                else
                {
                    int targetR = ( s_custom.activeEvent == "jumppad" || s_custom.activeEvent == "chaos" ) ? 1 : stEx.desiredCombatRealm
                    if( targetR < 1 || targetR > MAX_COMBAT_REALMS ) targetR = 1
                    stEx.combatRealm = targetR
                    FS_SetRealmForPlayer( player, stEx.combatRealm )
                    FS_EnsureRealmDoors( stEx.combatRealm )
                }
            }
        }
        thread function() : ( player, uid, exitSess ) {
            if( !IsValid( player ) ) return
            player.EndSignal( "OnDestroy" )
            WaitFrame()
            if( !IsValid( player ) || player.p.isSpectating || FS_IsPlayerInAdminObs( player ) ) return
            if( !( uid in s_custom.playersByUID ) ) return
            FS_PlayerState stEx2 = s_custom.playersByUID[ uid ]
            if( exitSess != -1 && stEx2.specSessionId != exitSess ) return
            if( stEx2.mode == MODE_DUEL || ( s_custom.zip1v1Active && stEx2.zip1v1Realm != -1 ) ) return
            if( GetGameState() != eGameState.Playing || file.tdmState == eTDMState.NEXT_ROUND_NOW ) return
            _HandleRespawn( player )
        }()
    }
}

void function FS_SpectateAutoStepAfterDetach( entity obs, entity oldTarget, int mySession )
{
	if( !IsValid( obs ) ) return
	obs.EndSignal( "FS_StopSpecWatch" )
	obs.EndSignal( "OnDestroy" )
	WaitFrame()
	if( !IsValid( obs ) || !obs.p.isSpectating ) return
	string uid = obs.GetPlatformUID()
	if( !( uid in s_custom.playersByUID ) ) return
	FS_PlayerState ost = s_custom.playersByUID[ uid ]
	if( ost.specSessionId != mySession || ost.adminObs ) return
	if( GetGameState() != eGameState.Playing || file.tdmState == eTDMState.NEXT_ROUND_NOW )
	{
		FS_ExitSpectateSafe( obs, false )
		return
	}

	array<entity> pool = FS_GetSpectatePool( obs, oldTarget )
	if( pool.len() == 0 )
	{
		if( s_custom.zip1v1Active && ost.zip1v1InQueue )
		{
			FS_ExitSpectateSafe( obs, false )
			return
		}
		Message( obs, "SPECTATE ENDED", "No active players left to spectate.", 3.0 )
		FS_ExitSpectateSafe( obs, true )
		return
	}

	entity nextTarget = null
	foreach( entity cand in pool )
	{
		if( cand.DoesShareRealms( obs ) ) { nextTarget = cand; break }
	}
	if( !IsValid( nextTarget ) ) nextTarget = pool[ 0 ]
	thread FS_SpectateAttachThread( obs, nextTarget, mySession, false )
}

void function FS_DetachObserversOfTarget( entity target, bool tryAutoStep = true )
{
	if( !IsValid( target ) ) return
	foreach( entity obs in GetPlayerArray() )
	{
		if( !IsValid( obs ) || obs == target ) continue
		bool isWatchingTarget = ( obs.IsObserver() && obs.GetObserverTarget() == target ) || ( obs.p.lastFrameObservedTarget == target )
		if( !isWatchingTarget ) continue

		string obsUid = obs.GetPlatformUID()
		if( !( obsUid in s_custom.playersByUID ) )
		{
			FS_ClearObservedTargetCounter( obs )
			obs.SetPlayerNetInt( "spectatorTargetCount", 0 )
			obs.SetSpecReplayDelay( 0.0 )
			try { obs.SetPlayerCanToggleObserverMode( true ) } catch( eObsU ) {}
			try { obs.SetObserverTarget( null ); obs.StopObserverMode() } catch( eObsStopU ) {}
			continue
		}

		FS_PlayerState ost = s_custom.playersByUID[ obsUid ]
		if( obs.p.isSpectating && !ost.adminObs )
		{
			ost.specSessionId++
			int sess = ost.specSessionId
			ost.specSwitchingRealm = true
			ost.specSwitchStartedAt = Time()
			obs.Signal( "FS_StopSpecWatch" )
			FS_ClearObservedTargetCounter( obs )
			obs.SetSpecReplayDelay( 0.0 )
			try { obs.SetObserverTarget( null ); obs.StopObserverMode() } catch( eDetS ) {}
			if( tryAutoStep && GetGameState() == eGameState.Playing && file.tdmState != eTDMState.NEXT_ROUND_NOW )
				thread FS_SpectateAutoStepAfterDetach( obs, target, sess )
			else
				FS_ExitSpectateSafe( obs, true )
		}
		else if( obs.IsObserver() )
		{
			FS_ClearObservedTargetCounter( obs )
			obs.SetPlayerNetInt( "spectatorTargetCount", 0 )
			obs.SetSpecReplayDelay( 0.0 )
			try { obs.SetPlayerCanToggleObserverMode( true ) } catch( eObsAd ) {}
			try { obs.SetObserverTarget( null ); obs.StopObserverMode() } catch( eDetA ) {}
			if( ost.adminObs )
				Message( obs, "ADMIN SPEC", "Target left/died - returned to admin free mode.", 3.0 )
		}
	}
}

void function CheckForObservedTarget( entity player, int mySession = -1 )
{
	if( !IsValid( player ) ) return
	player.EndSignal( "FS_StopSpecWatch" )
	player.EndSignal( "OnDestroy" )
	OnThreadEnd( function() : ( player, mySession ) {
		if( !IsValid( player ) ) return
		FS_ClearObservedTargetCounter( player )
		string uid = player.GetPlatformUID()
		if( !( uid in s_custom.playersByUID ) ) return
		FS_PlayerState endSt = s_custom.playersByUID[ uid ]
		if( endSt.specSwitchingRealm ) return
		if( mySession != -1 && endSt.specSessionId != mySession ) return
		FS_RemoveSpecInputCallbacks( player )
		if( player.p.isSpectating && !endSt.adminObs )
			FS_ExitSpectateSafe( player, GetGameState() == eGameState.Playing && file.tdmState != eTDMState.NEXT_ROUND_NOW )
	})
	WaitFrame()
	WaitFrame()
	if( !IsValid( player ) || !player.p.isSpectating ) return
	string uid = player.GetPlatformUID()
	if( !( uid in s_custom.playersByUID ) ) return
	FS_PlayerState specSt = s_custom.playersByUID[ uid ]
	if( mySession != -1 && specSt.specSessionId != mySession ) return

	bool wasAtk = player.IsInputCommandHeld( IN_ATTACK )
	bool wasZoom = ( player.IsInputCommandHeld( IN_ZOOM ) || player.IsInputCommandHeld( IN_ZOOM_TOGGLE ) )
	bool wasJump = player.IsInputCommandHeld( IN_JUMP )
	bool sawInEye = false
	float nextPoolSyncAt = Time() + 0.5
	entity observerTarget
	while( IsValid( player ) && player.p.isSpectating && ( mySession == -1 || specSt.specSessionId == mySession ) )
	{
		if( specSt.specSwitchingRealm )
		{
			WaitFrame()
			continue
		}
		if( GetGameState() != eGameState.Playing || file.tdmState == eTDMState.NEXT_ROUND_NOW )
			break

		observerTarget = player.IsObserver() ? player.GetObserverTarget() : null
		if( observerTarget != player.p.lastFrameObservedTarget )
		{
			if( IsValid( player.p.lastFrameObservedTarget ) )
				player.p.lastFrameObservedTarget.SetPlayerNetInt( "playerObservedCount", maxint( 0, player.p.lastFrameObservedTarget.GetPlayerNetInt( "playerObservedCount" ) - 1 ) )
			if( IsValid( observerTarget ) )
				observerTarget.SetPlayerNetInt( "playerObservedCount", observerTarget.GetPlayerNetInt( "playerObservedCount" ) + 1 )
			player.p.lastFrameObservedTarget = observerTarget
		}

		if( !player.IsObserver() || !FS_IsValidSpectateTarget( player, observerTarget ) || !observerTarget.DoesShareRealms( player ) )
		{
			FS_SpectateStepTarget( player, 1, true )
			WaitFrame()
			continue
		}

		int obsMode = player.GetObserverMode()
		if( obsMode == OBS_MODE_IN_EYE )
			sawInEye = true
		else if( sawInEye )
		{
			if( !s_custom.endRoundSpidersActive && !( s_custom.zip1v1Active && specSt.zip1v1InQueue ) && ( Time() - specSt.specEnteredAt ) >= 0.40 )
			{
				FS_ExitSpectateSafe( player, true )
				return
			}
			specSt.needsCodeRespawn = true
			specSt.needsCodeRespawnSince = Time()
			player.SetSpecReplayDelay( FIRST_PERSON_SPECTATOR_DELAY )
			player.StartObserverMode( OBS_MODE_IN_EYE )
		}

		if( Time() >= nextPoolSyncAt )
		{
			nextPoolSyncAt = Time() + 0.5
			player.SetPlayerNetInt( "spectatorTargetCount", maxint( 1, FS_GetSpectatePool( player ).len() ) )
		}

		string act = specSt.specPendingAction
		specSt.specPendingAction = ""
		if( act == "exit" && ( Time() - specSt.specEnteredAt ) >= 0.40 && !s_custom.endRoundSpidersActive && !( s_custom.zip1v1Active && specSt.zip1v1InQueue ) )
		{
			FS_ExitSpectateSafe( player, true )
			return
		}
		else if( act == "next" )
		{
			FS_SpectateStepTarget( player, 1, false )
			if( !IsValid( player ) || !player.p.isSpectating || specSt.specSwitchingRealm ) return
		}
		else if( act == "prev" )
		{
			FS_SpectateStepTarget( player, -1, false )
			if( !IsValid( player ) || !player.p.isSpectating || specSt.specSwitchingRealm ) return
		}

		bool nowAtk = player.IsInputCommandHeld( IN_ATTACK )
		bool nowZoom = ( player.IsInputCommandHeld( IN_ZOOM ) || player.IsInputCommandHeld( IN_ZOOM_TOGGLE ) )
		bool nowJump = player.IsInputCommandHeld( IN_JUMP )

		if( act == "" )
		{
			if( nowJump && !wasJump && ( Time() - specSt.specEnteredAt ) >= 0.40 && !s_custom.endRoundSpidersActive && !( s_custom.zip1v1Active && specSt.zip1v1InQueue ) )
			{
				FS_ExitSpectateSafe( player, true )
				return
			}
			if( nowAtk && !wasAtk )
				FS_SpectateStepTarget( player, 1, false )
			else if( nowZoom && !wasZoom )
				FS_SpectateStepTarget( player, -1, false )
		}

		wasAtk = nowAtk
		wasZoom = nowZoom
		wasJump = nowJump
		WaitFrame()
	}
}

void function _HandleRespawn( entity player, bool isDroppodSpawn = false )
{
    if ( !IsValid( player ) || !player.IsPlayer() ) return
	if( s_custom.endRoundSpidersActive && !s_custom.siegeStaging && !FS_IsPlayerProtectedAdmin( player ) ) return
	if( s_custom.zip1v1Active && FS_GetState( player ).zip1v1InQueue ) return
	if( player.p.isSpectating ) return

	if( player.IsObserver() )
    {
		player.SetSpecReplayDelay( 0 ); player.SetObserverTarget( null ); player.StopObserverMode()
        Remote_CallFunction_ByRef( player, "ServerCallback_KillReplayHud_Deactivate" )
    }

	if( MapName() == eMaps.mp_rr_arena_empty ) Remote_CallFunction_ByRef( player, "Minimap_DisableDraw_Internal" )
	else Remote_CallFunction_ByRef( player, "Minimap_EnableDraw_Internal" )

	bool wasAlive = IsAlive( player )
	bool isObs = FS_IsPlayerInAdminObs( player )
	if( isObs && wasAlive )
	{
		FS_TTV_OnPostRespawn( player )
		return
	}

	if( flowstateSettings.ForceCharacter || flowstateSettings.is_halo_gamemode )
	{
		CharSelect( player )
		player.SetPlayerNetBool( "hasLockedInCharacter", true )
	}

	FS_PlayerState hSt = FS_GetState( player )
	bool forceSpecRespawn = ( hSt.wasInSpectate || hSt.needsCodeRespawn )
	hSt.wasInSpectate = false
	if( forceSpecRespawn && IsAlive( player ) )
		FS_SilentDespawnForCodeRespawn( player )

	if( !IsAlive( player ) )
    {
		if( flowstateSettings.RandomCharacterOnSpawn && !flowstateSettings.ForceCharacter && !player.GetPlayerNetBool( "hasLockedInCharacter" ) )
		{
			GivePlayerRandomCharacter( player ); player.SetPlayerNetBool( "hasLockedInCharacter", true)
		}

		if( Equipment_GetRespawnKitEnabled() && !FlowState_Gungame() )
		{
			DecideRespawnPlayer( player, false )
			player.TakeOffhandWeapon( OFFHAND_TACTICAL )
			player.TakeOffhandWeapon( OFFHAND_ULTIMATE )
			array<StoredWeapon> weapons = [ Equipment_GetRespawnKit_PrimaryWeapon(), Equipment_GetRespawnKit_SecondaryWeapon(), Equipment_GetRespawnKit_Tactical(), Equipment_GetRespawnKit_Ultimate() ]
			foreach ( storedWeapon in weapons )
			{
				if ( storedWeapon.name == "" ) continue
				if( storedWeapon.weaponType == eStoredWeaponType.main ) { try { entity givenWeapon = player.GiveWeapon( storedWeapon.name, storedWeapon.inventoryIndex, storedWeapon.mods ); SetupInfiniteAmmoForWeapon( player, givenWeapon ) } catch( e420 ) {} }
				else { try { if( !PlayerHasWeapon( player, storedWeapon.name ) ) player.GiveOffhandWeapon( storedWeapon.name, storedWeapon.inventoryIndex, storedWeapon.mods ) } catch( e420 ){} }
			}
			if( !IsValid( player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_2 ) ) ) FS_GiveRandomMelee( player )
		}
        else
        {
            if( !player.p.storedWeapons.len() ) DecideRespawnPlayer( player, !g_bIs1v1GameType() )
            else { DecideRespawnPlayer( player, false ); GiveWeaponsFromStoredArray( player, player.p.storedWeapons ) }
        }

		if( IsValid( player ) && !isObs )
		{
			if( hSt.mode == MODE_REST ) { FS_SetRealmForPlayer( player, REALM_REST ); SetTeam( player, hSt.soloTeam ) }
			else if( hSt.mode == MODE_SHADOWBAN ) { FS_SetRealmForPlayer( player, REALM_SHADOWBAN ); SetTeam( player, hSt.soloTeam ) }
			else if( hSt.mode == MODE_DUEL && ( hSt.activeDuelId in s_custom.activeDuels ) ) { FS_SetRealmForPlayer( player, s_custom.activeDuels[ hSt.activeDuelId ].realm ); SetTeam( player, hSt.soloTeam ) }
			else if( hSt.mode == MODE_TDM && ( hSt.activeTdmId in s_custom.activeTdmMatches ) ) { FS_SetRealmForPlayer( player, s_custom.activeTdmMatches[ hSt.activeTdmId ].realm ); SetTeam( player, hSt.activeTdmTeam ) }
			else if( s_custom.zip1v1Active && hSt.zip1v1Realm != -1 ) { FS_SetRealmForPlayer( player, hSt.zip1v1Realm ); SetTeam( player, hSt.soloTeam ) }
			else if( !hSt.adminGod && !hSt.adminInvis && !hSt.adminWatchAll ) { FS_SetRealmForPlayer( player, hSt.combatRealm ); SetTeam( player, hSt.soloTeam ) }
		}
    }

	if( isObs && !wasAlive && IsValid( player ) && IsAlive( player ) )
	{
		array<LocPair> ttvSp = FS_TTV_GetCoreSpawns()
		if( ttvSp.len() > 0 )
		{
			player.SetVelocity( <0, 0, 0> )
			player.SetOrigin( ttvSp[ 0 ].origin + <0, 0, 80> )
			player.SetAngles( ttvSp[ 0 ].angles )
		}
		player.UnfreezeControlsOnServer()
		FS_PlayerState obsSt = FS_GetState( player )
		if( obsSt.adminInvis ) player.MakeInvisible(); else player.MakeVisible()
		FS_ForceMakeInvincible( player )
		player.SetPlayerNetBool( "hasDeathFieldImmunity", true )
		FS_SetAdminNoTarget( player, true )
		if( obsSt.adminNoclip ) player.SetPhysics( MOVETYPE_NOCLIP )
	}

	if( IsValid( player ) && IsAlive( player ) && !isObs )
	{
		if( FS_GetState( player ).zip1v1Realm == -1 && !s_custom.endRoundSpidersActive && !isDroppodSpawn && !is1v1EnabledAndAllowed() && !FS_IsPlayerInActiveTDM( player ) )
		    TpPlayerToSpawnPoint(player)

		player.UnfreezeControlsOnServer()
		FS_ClearAkimboForPlayer( player )

		if( !isScenariosMode() && !file.is1v1GameType )
			PlayerRestoreHP(player, 100, Equipment_GetDefaultShieldHP())

		if( FlowState_RandomGunsMetagame() )
		{
			try
			{
				player.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 )
				player.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
                // [PATCH P04 & P41 BEGIN]
                FS_PlayerState gSt = FS_GetState( player )
                if( FS_PatchOn( 41 ) && s_custom.zip1v1Active && FS_Zip1v1_IsEligible( player ) )
                {
                    if( gSt.zip1v1BoutPrimIdx >= 0 && file.metagameWeaponsPrimary.len() > 0 )
                        __GiveWeapon( player, clone file.metagameWeaponsPrimary, WEAPON_INVENTORY_SLOT_PRIMARY_0, gSt.zip1v1BoutPrimIdx % file.metagameWeaponsPrimary.len() )
                    else
                        GiveRandomPrimaryWeaponMetagame( player )
                    if( gSt.zip1v1BoutSecIdx >= 0 && file.metagameWeaponsSecondary.len() > 0 )
                        __GiveWeapon( player, clone file.metagameWeaponsSecondary, WEAPON_INVENTORY_SLOT_PRIMARY_1, gSt.zip1v1BoutSecIdx % file.metagameWeaponsSecondary.len() )
                    else
                        GiveRandomSecondaryWeaponMetagame( player )
                }
                else if( gSt.randomAllGuns )
                {
                    FS_GiveTrueRandomGuns( player )
                }
                else if( !FS_PatchOn( 4 ) || !( player.GetPlatformUID() in weaponlist ) )
                {
                    GiveRandomPrimaryWeaponMetagame(player)
                    GiveRandomSecondaryWeaponMetagame(player)
                }
                // [PATCH P04 & P41 END]
				FS_GiveRandomMelee(player)
			} catch (e420) {}
		}
		else if ( FlowState_RandomGuns() )
		{
			try
			{
				player.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 )
				player.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
				GiveRandomPrimaryWeapon(player)
				GiveRandomSecondaryWeapon(player)
				FS_GiveRandomMelee(player)
			} catch (e420) {}
		}
	}

	FS_StripAutoRegenPassives( player )

	player.TakeOffhandWeapon( OFFHAND_SLOT_FOR_CONSUMABLES )
	Survival_SetInventoryEnabled( player, true )
	SetPlayerInventory( player, [] )

	if( !isObs && !player.p.isSpectating && !FS_GetState( player ).idleHidden )
	{
		if( !player.IsPhaseShifted() ) { try { player.Solid() } catch( eSr ) {} }
		FS_SetPlayerContentsPeaceful( player, FS_IsPlayerInRest( player ) )
		if( !FS_IsPlayerProtectedAdmin( player ) ) FS_SetAdminNoTarget( player, false )
		try { player.e.noOwnerFriendlyFire = false } catch( eNf ) {}
	}

	if( !isObs && !FS_IsPlayerInRest( player ) && !FS_IsPlayerInActiveTDM( player ) && !FS_IsPlayerInActiveDuel( player ) && !s_custom.funFreezeActive && !FS_GetState( player ).idleHidden && !( s_custom.zip1v1Active && FS_Zip1v1_IsEligible( player ) ) )
		thread Flowstate_GrantSpawnImmunity( player, 5.0 )
	else if( !isObs && !FS_IsPlayerProtectedAdmin( player ) && !player.p.isSpectating && !FS_GetState( player ).idleHidden )
		FS_ForceClearInvincible( player )

	thread function () : ( player )
	{
		if( !IsValid( player ) ) return
		EndSignal( player, "OnDestroy" )
		EndSignal( player, "OnDeath" )

		if( !FS_IsPlayerInAdminObs( player ) && !player.p.isSpectating && !FS_GetState( player ).idleHidden )
		{
			Inventory_SetPlayerEquipment( player, "backpack_pickup_lv3", "backpack")
			LoadCustomWeapon( player )
			LoadCustomSkill( player )
			WpnPulloutOnRespawn( player, 0 )
			player.ClearFirstDeployForAllWeapons()

			entity primary = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 )
			entity secondary = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
			if(IsValid(secondary) && secondary.UsesClipsForAmmo()) secondary.SetWeaponPrimaryClipCount( secondary.GetWeaponPrimaryClipCountMax())
			if(IsValid(primary) && primary.UsesClipsForAmmo()) { primary.SetWeaponPrimaryClipCount(primary.GetWeaponPrimaryClipCountMax()); player.SetActiveWeaponBySlot(eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_0) }
		}

		if( !IsValid( player ) || !IsAlive( player ) || player.p.isSpectating || FS_GetState( player ).idleHidden ) return
		FS_TTV_OnPostRespawn( player )
		foreach( callbackFunc in file.flowstateOnRespawnedCallbacks ) callbackFunc( player )
		player.Signal( "FSOnRespawned" )
	}()
}

void function SetPlayerCustomModel( entity player, int index )
{
	switch( index )
	{
		case 12: player.SetBodyModelOverride( $"mdl/Humans/pilots/w_phantom.rmdl" ); player.SetArmsModelOverride( $"mdl/Humans/pilots/ptpov_phantom.rmdl" ); break
		case 14: player.SetBodyModelOverride( $"mdl/Humans/pilots/w_rhapsody.rmdl" ); player.SetArmsModelOverride( $"mdl/Humans/pilots/ptpov_rhapsody.rmdl" ); break
		case 19: player.SetBodyModelOverride( $"mdl/Humans/pilots/ballistic_base_w.rmdl" ); player.SetArmsModelOverride( $"mdl/Humans/pilots/ballistic_base_v.rmdl" ); break
		case 20: player.SetBodyModelOverride( $"mdl/flowstate_custom/w_marvin.rmdl" ); player.SetArmsModelOverride( $"mdl/Humans/pilots/ptpov_amogino.rmdl" ); break
		case 21: player.SetBodyModelOverride( $"mdl/flowstate_custom/w_pete_mri.rmdl" ); player.SetArmsModelOverride( $"mdl/flowstate_custom/ptpov_pete_mri.rmdl" ); break
	}	
}

void function FS_ForceMakeInvincible( entity p )
{
	if( !IsValid( p ) || !IsAlive( p ) ) return
	if( !IsInvincible( p ) )
	{
		try { MakeInvincible( p ) } catch( eMi ) {}
	}
	try { p.SetTakeDamageType( DAMAGE_NO ) } catch( eTd ) {}
}

void function FS_ForceClearInvincible( entity p )
{
	if( !IsValid( p ) ) return
	for( int i = 0; i < 32 && IsInvincible( p ); i++ )
	{
		try { ClearInvincible( p ) } catch( eCi ) { break }
	}
	try { p.SetTakeDamageType( DAMAGE_YES ) } catch( eTd ) {}
}

void function ReCheckGodMode(entity player)
{
	wait 0.1
	if( !IsValid( player ) || !IsAlive( player ) ) return
	if( FS_IsPlayerProtectedAdmin( player ) ) return
	player.MakeVisible(); FS_ForceClearInvincible( player )
	if( !flowstateSettings.hackersVsPros ) Highlight_ClearEnemyHighlight( player )
}

void function TpPlayerToSpawnPoint(entity player)
{
	if( FS_IsPlayerInAdminObs( player ) ) return
	LocPair loc = _GetAppropriateSpawnLocation(player)
	if ( !IsValid( player ) ) return
	player.SetVelocity( <0, 0, 0> )
	player.kv.gravity = 1.0
	player.SetOrigin(loc.origin); player.SetAngles(loc.angles)
}

void function Flowstate_GrantSpawnImmunity( entity player, float duration )
{
	if( !IsValid( player ) || !player.IsPlayer() || is1v1EnabledAndAllowed() ) return
	FS_PlayerState gst = FS_GetState( player )
	if( s_custom.endRoundSpidersActive ) return
	if( FS_IsPlayerProtectedAdmin( player ) || FS_IsPlayerInRest( player ) || FS_IsPlayerInActiveTDM( player ) || FS_IsPlayerInActiveDuel( player ) || ( s_custom.zip1v1Active && FS_Zip1v1_IsEligible( player ) ) || player.p.isSpectating || gst.idleHidden ) return

	player.Signal( "FS_CancelFairSpawn" )
	player.EndSignal( "OnDestroy" )
	player.EndSignal( "OnDeath" )
	player.EndSignal( "FS_CancelFairSpawn" )

	EmitSoundOnEntityOnlyToPlayer( player, player, "PhaseGate_Enter_1p" )
	EmitSoundOnEntityExceptToPlayer( player, player, "PhaseGate_Enter_3p" )

	StatusEffect_AddTimed( player, eStatusEffect.adrenaline_visuals, 1.0, duration, duration )
	StatusEffect_AddTimed( player, eStatusEffect.speed_boost, 0.3, duration, duration )
	StatusEffect_AddTimed( player, eStatusEffect.drone_healing, 1.0, duration, duration )
	StatusEffect_AddTimed( player, eStatusEffect.stim_visual_effect, 1.0, duration, duration )

	FS_ForceMakeInvincible( player )
	FS_TTV_SetFairSpawnActive( player, true, duration )

	OnThreadEnd( void function() : ( player ) {
		if( !IsValid( player ) ) return
		FS_TTV_SetFairSpawnActive( player, false, 0.0 )
		FS_PlayerState endSt = FS_GetState( player )
		if( !FS_IsPlayerProtectedAdmin( player ) && !player.p.isSpectating && !endSt.idleHidden && endSt.mode != MODE_REST )
		{
			FS_ForceClearInvincible( player )
			if( !endSt.adminInvis ) player.MakeVisible()
		}
		StatusEffect_StopAllOfType( player, eStatusEffect.adrenaline_visuals )
		StatusEffect_StopAllOfType( player, eStatusEffect.speed_boost )
		StatusEffect_StopAllOfType( player, eStatusEffect.drone_healing )
		StatusEffect_StopAllOfType( player, eStatusEffect.stim_visual_effect )
		if( FS_TTV_HasActiveSpeedEvent() && IsAlive( player ) ) FS_ApplyEventToPlayer( player )
	})

	wait 0.15
	float endTime = Time() + ( duration - 0.15 )
	while( IsValid( player ) && IsAlive( player ) && Time() < endTime )
	{
		if( s_custom.endRoundSpidersActive ) break
		if( FS_IsPlayerInActiveDuel( player ) || ( s_custom.zip1v1Active && FS_Zip1v1_IsEligible( player ) ) ) break
		if( player.IsInputCommandHeld( IN_FORWARD ) || player.IsInputCommandHeld( IN_BACK ) ||
			player.IsInputCommandHeld( IN_MOVELEFT ) || player.IsInputCommandHeld( IN_MOVERIGHT ) ||
			player.IsInputCommandHeld( IN_JUMP ) || player.IsInputCommandHeld( IN_ATTACK ) ||
			player.GetVelocity().Length2D() > 45.0 )
			break
		WaitFrame()
	}
}

const array<string> FS_CHARMS_TO_USE = [ "SAID00701640565", "SAID01451752993", "SAID01334887835", "SAID01993399691", "SAID00095078608", "SAID01439033541", "SAID00510535756", "SAID00985605729" ]
void function WpnPulloutOnRespawn( entity player, float duration )
{
	if( !IsValid( player ) || !IsAlive( player ) ) return
	player.ClearFirstDeployForAllWeapons()
	if( flowstateSettings.ReloadTacticalOnRespawn )
	{
		entity tactical = player.GetOffhandWeapon( OFFHAND_TACTICAL )
		if ( IsValid( tactical ) ) tactical.SetWeaponPrimaryClipCount( tactical.GetWeaponPrimaryClipCountMax() )
	}
	if( flowstateSettings.ReloadUltimateOnRespawn )
	{
		entity ultimate = player.GetOffhandWeapon( OFFHAND_ULTIMATE )
		if ( IsValid( ultimate ) ) ultimate.SetWeaponPrimaryClipCount( ultimate.GetWeaponPrimaryClipCountMax() )
	}	
	if( IsValid( player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 ) ) )
	{
		entity weapon = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
		if( flowstateSettings.flowstate_givecharms_weapons && weapon.LookupAttachment( "CHARM" ) != 0 )
			WeaponCosmetics_Apply( weapon, null, GetItemFlavorByGUID( ConvertItemFlavorGUIDStringToGUID( FS_CHARMS_TO_USE.getrandom() ) ) )
	}
	if( IsValid( player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 ) ) )
	{
		entity weapon = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 )
		if( flowstateSettings.flowstate_givecharms_weapons && weapon.LookupAttachment( "CHARM" ) != 0 )
			WeaponCosmetics_Apply( weapon, null, GetItemFlavorByGUID( ConvertItemFlavorGUIDStringToGUID( FS_CHARMS_TO_USE.getrandom() ) ) )
		player.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_0 )
	}
	player.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_1 )
	player.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_0 )
}

void function WpnAutoReloadOnKill( entity player )
{
	entity primary = player.GetLatestPrimaryWeapon( eActiveInventorySlot.mainHand )
	entity sec = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
	if (primary == sec) sec = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 )

	if (FlowState_AutoreloadOnKillPrimary() && IsValid(primary) && primary.GetWeaponClassName() != "mp_weapon_melee_survival") {
		if(primary.UsesClipsForAmmo()) primary.SetWeaponPrimaryClipCount(primary.GetWeaponPrimaryClipCountMax())
		else { int ammoType = primary.GetWeaponAmmoPoolType(); player.AmmoPool_SetCapacity( 999 ); player.AmmoPool_SetCount( ammoType, 999) }
	}
	if (FlowState_AutoreloadOnKillSecondary() && IsValid(sec)) {
		if(sec.UsesClipsForAmmo()) sec.SetWeaponPrimaryClipCount(sec.GetWeaponPrimaryClipCountMax())
		else { int ammoType = sec.GetWeaponAmmoPoolType(); player.AmmoPool_SetCapacity( 999 ); player.AmmoPool_SetCount( ammoType, 999) }
	}
	entity d0 = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_DUALPRIMARY_0 )
	if( IsValid( d0 ) && d0.UsesClipsForAmmo() ) d0.SetWeaponPrimaryClipCount( d0.GetWeaponPrimaryClipCountMax() )
	entity d1 = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_DUALPRIMARY_1 )
	if( IsValid( d1 ) && d1.UsesClipsForAmmo() ) d1.SetWeaponPrimaryClipCount( d1.GetWeaponPrimaryClipCountMax() )
}

void function SummonPlayersInACircle( entity player0 )
{
	vector probe = player0.EyePosition()
	TraceResults tr = TraceLine( probe, probe - <0, 0, 6000>, [ player0 ], TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
	vector pos = ( tr.fraction < 1.0 ) ? ( tr.endPos + <0, 0, 8> ) : player0.GetOrigin()
	if( FS_IsPlayerInAdminObs( player0 ) && tr.fraction >= 1.0 ) pos = <9789, 5363, -3476>

	int targetRealm = 1
	if( !FS_IsPlayerInAdminObs( player0 ) ) targetRealm = FS_GetSafeAISpawnRealm( player0 )
	else
	{
		FS_PlayerState cst = FS_GetState( player0 )
		if( !cst.adminWatchAll && cst.combatRealm >= 1 && cst.combatRealm <= MAX_COMBAT_REALMS ) targetRealm = cst.combatRealm
	}
	FS_EnsureRealmDoors( targetRealm )

	array<entity> fighters = []
	foreach( entity p in GetPlayerArray_Alive() )
	{
		if( !IsValid( p ) || p.p.isSpectating || FS_IsPlayerExcludedFromRealms( p ) || FS_IsPlayerInRest( p ) ) continue
		fighters.append( p )
	}
	if( fighters.len() == 0 ) { Message( player0, "CIRCLE", "No active players to summon!", 3 ); return }

	float rad = clamp( float( fighters.len() ) * 36.0, 150.0, 280.0 )
	Message( player0, "CIRCLE FIGHT NOW!", format( "%d players -> Realm #%d", fighters.len(), targetRealm ), 4 )
	foreach( int i, entity p in fighters )
	{
		FS_PlayerState pst = FS_GetState( p )
		if( pst.mode == MODE_DM ) { pst.combatRealm = targetRealm; pst.desiredCombatRealm = targetRealm }
		FS_DetachObserversOfTarget( p, true )
		FS_SetRealmForPlayer( p, targetRealm )

		float r = ( float( i ) / float( fighters.len() ) ) * 2.0 * PI
		vector cand = pos + < sin( r ) * rad, cos( r ) * rad, 0.0 >
		TraceResults gtr = TraceLine( cand + <0, 0, 180>, cand - <0, 0, 360>, p, TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
		vector finalPos = ( gtr.fraction < 1.0 ) ? ( gtr.endPos + <0, 0, 6> ) : ( pos + < sin( r ) * 110.0, cos( r ) * 110.0, 6.0 > )
		vector ang = < 0, VectorToAngles( pos - finalPos ).y, 0 >
		p.SetVelocity( <0, 0, 0> )
		p.SetOrigin( finalPos )
		p.SetAngles( ang )
		EmitSoundOnEntityOnlyToPlayer( p, p, "PhaseGate_Enter_1p" )
		Message( p, "CIRCLE FIGHT NOW!", "", 4 )
	}
}

void function __GiveWeapon( entity player, array<string> WeaponData, int slot, int select, bool isGungame = false)
{
	array<string> Data = split(WeaponData[select], " ")
	if ( Data.len() == 0 ) return 
	string weaponclass = Data[0]
	if( weaponclass == "tgive") return
	array<string> Mods
	foreach( string mod in Data ) { string m = strip( mod ); if( m != "" && m != weaponclass) Mods.append( m ) }
	
	try{
		if(IsValid(player))
		{
			entity weaponNew = null
			try { weaponNew = player.GiveWeapon( weaponclass, slot, [], false ) } catch( eBase ) {}
			if( !IsValid( weaponNew ) ) return

			if( Mods.len() > 0 && !weaponNew.IsWeaponOffhand() )
			{
				string lockedClass = GetWeaponClassNameWithLockedSet( weaponNew )
				foreach( string modToAdd in Mods )
				{
					if( modToAdd == "barrel_stabilizer_l4_flash_hider" ) modToAdd = "barrel_stabilizer_l3"
					if( modToAdd == "noauto" && weaponclass == "mp_weapon_lightninggun" )
					{
						try { weaponNew.AddMod( "noauto" ) } catch( eLg ) {}
						continue
					}
					if( modToAdd == "energized" && weaponclass == "mp_weapon_sentinel" )
					{
						try { weaponNew.AddMod( "energized" ) } catch( eSen ) {}
						continue
					}
					if( modToAdd == "9k" && weaponclass == "mp_weapon_sniper" )
					{
						try { weaponNew.AddMod( "9k" ) } catch( e9k ) {}
						continue
					}
					if( !IsValidAttachment( modToAdd ) || !SURVIVAL_Loot_IsRefValid( modToAdd ) ) continue
					string pt = GetAttachPointForAttachmentOnWeapon( lockedClass, modToAdd )
					if( pt == "" ) continue
					string existing = GetInstalledWeaponAttachmentForPoint( weaponNew, pt )
					if( SURVIVAL_Loot_IsRefValid( existing ) ) weaponNew.RemoveMod( existing )
					try { weaponNew.AddMod( modToAdd ) } catch( eM ) {}
				}
			}

			if( !isGungame ) FS_AutoFillMaxAttachments( weaponNew )
			if( weaponclass == "mp_weapon_sentinel" ) { try { weaponNew.AddMod( "energized" ) } catch( eS2 ) {} }

			SetupInfiniteAmmoForWeapon( player, weaponNew )
			if( weaponNew.UsesClipsForAmmo() ) weaponNew.SetWeaponPrimaryClipCount( weaponNew.GetWeaponPrimaryClipCountMax() )
			player.DeployWeapon()

			array<string> fsCharmsToUse = [ "SAID00701640565", "SAID01451752993", "SAID01334887835", "SAID01993399691", "SAID00095078608", "SAID01439033541", "SAID00510535756", "SAID00985605729" ]
			int chosenCharm = ConvertItemFlavorGUIDStringToGUID( fsCharmsToUse.getrandom() )
			ItemFlavor ornull weaponCharmOrNull = flowstateSettings.flowstate_givecharms_weapons ? GetItemFlavorByGUID( chosenCharm ) : null
			FS_ApplyWeaponSkinForPlayer( player, weaponNew, weaponCharmOrNull )
			if( weaponclass == "mp_weapon_lightninggun" && Flowstate_IsFastInstaGib() ) weaponNew.AddMod( "noauto" )
			if( weaponNew.GetWeaponClassName() == "mp_weapon_sniper" && Playlist() == ePlaylists.fs_9k ) weaponNew.AddMod("9k")
		}
	}catch(e420){}
}

void function GiveRandomPrimaryWeaponHalo(entity player) {}
void function GiveRandomSecondaryWeaponHalo(entity player) {}

void function SetupInfiniteAmmoForWeapon( entity player, entity weapon )
{
	if( !IsValid( weapon ) ) return
	if( !InfiniteAmmoEnabled() )
	{
		if( flowstateSettings.give_weapon_stack_count_amount != 0 )
		{
			player.AmmoPool_SetCapacity( SURVIVAL_MAX_AMMO_PICKUPS )
			SetupPlayerReserveAmmo( player, weapon )
			player.ClearFirstDeployForAllWeapons(); player.DeployWeapon()
			if( weapon.UsesClipsForAmmo() ) weapon.SetWeaponPrimaryClipCount( weapon.GetWeaponPrimaryClipCountMax() )	
		}
		return
	}
	if( weapon.UsesClipsForAmmo() )
	{
		int maxClipSize = weapon.GetWeaponSettingInt( eWeaponVar.ammo_clip_size )
		int ammoType = weapon.GetWeaponAmmoPoolType()
		string ammoRef = AmmoType_GetRefFromIndex( ammoType )
		int currentAmmo = weapon.GetWeaponPrimaryClipCount()
		int requiredAmmo = maxClipSize - currentAmmo
		int ammoInInventory = SURVIVAL_CountItemsInInventory( player, ammoRef )
		player.AmmoPool_SetCapacity( 65535 )
		player.AmmoPool_SetCount( ammoType, ammoInInventory + requiredAmmo + maxClipSize )
		weapon.SetWeaponPrimaryClipCount( weapon.GetWeaponPrimaryClipCountMax() )
	}
	else { player.AmmoPool_SetCapacity( 65535 ); player.AmmoPool_SetCount( weapon.GetWeaponAmmoPoolType(), 65535 ) }
}

void function PrimaryWeaponMetagame_Init()
{
	array<string> Weapons
	switch( Playlist() )
	{
		case ePlaylists.fs_realistic_ttv:
			Weapons = [
				"mp_weapon_wingman optic_cq_hcog_classic sniper_mag_l3 hopup_headshot_dmg",
				"mp_weapon_r97 optic_cq_hcog_classic bullets_mag_l3 stock_tactical_l3 laser_sight_l3",
				"mp_weapon_vinson optic_cq_hcog_classic stock_tactical_l3 highcal_mag_l3",
				"mp_weapon_rspn101 optic_cq_hcog_classic barrel_stabilizer_l3 stock_tactical_l3 bullets_mag_l3",
				"mp_weapon_volt_smg optic_cq_hcog_classic laser_sight_l3 energy_mag_l3 stock_tactical_l3",
				"mp_weapon_pdw optic_cq_hcog_classic laser_sight_l3 highcal_mag_l3 stock_tactical_l3",
				"mp_weapon_alternator_smg optic_cq_hcog_classic laser_sight_l3 bullets_mag_l3 stock_tactical_l3",
				"mp_weapon_energy_ar optic_cq_hcog_classic energy_mag_l3 stock_tactical_l3 hopup_turbocharger",
				"mp_weapon_lmg optic_cq_hcog_classic barrel_stabilizer_l3 stock_tactical_l3 highcal_mag_l3"
			]
		break 
		default:
			Weapons = [
				"mp_weapon_rspn101 barrel_stabilizer_l2 optic_cq_hcog_bruiser stock_tactical_l2 bullets_mag_l2",
				"mp_weapon_vinson optic_cq_hcog_bruiser stock_tactical_l2 highcal_mag_l2",
				"mp_weapon_energy_ar optic_cq_hcog_bruiser energy_mag_l2 stock_tactical_l2 hopup_turbocharger",
				"mp_weapon_hemlok barrel_stabilizer_l2 optic_cq_hcog_bruiser stock_tactical_l2 highcal_mag_l2"
			]
	}
	ValidateBlacklistedWeapons( Weapons )
	file.metagameWeaponsPrimary = Weapons
}
void function GiveRandomPrimaryWeaponMetagame(entity player) { __GiveWeapon( player, clone file.metagameWeaponsPrimary, WEAPON_INVENTORY_SLOT_PRIMARY_0, RandomIntRangeInclusive( 0, file.metagameWeaponsPrimary.len() - 1 ) ) }

void function SecondaryWeaponMetagame_Init()
{
	array<string> Weapons
	switch( Playlist() )
	{
		case ePlaylists.fs_realistic_ttv:
			Weapons = []
			// Shotguns weight 10 each; Sentinel (permanently energized) & Triple Take weight 1 each (10x rarer!)
			for( int i = 0; i < 10; i++ )
			{
				Weapons.append( "mp_weapon_energy_shotgun optic_cq_hcog_classic shotgun_bolt_l3 stock_tactical_l3" )
				Weapons.append( "mp_weapon_mastiff optic_cq_hcog_classic shotgun_bolt_l3 stock_tactical_l3" )
				Weapons.append( "mp_weapon_shotgun optic_cq_hcog_classic shotgun_bolt_l3 stock_tactical_l3" )
			}
			Weapons.append( "mp_weapon_sentinel optic_cq_hcog_classic sniper_mag_l3 stock_sniper_l3 energized" )
			Weapons.append( "mp_weapon_doubletake optic_cq_hcog_classic sniper_mag_l3 stock_sniper_l3 hopup_energy_choke" )
		break 
		default:
			Weapons = [
				"mp_weapon_volt_smg laser_sight_l2 optic_cq_hcog_classic energy_mag_l2 stock_tactical_l2",
				"mp_weapon_r97 laser_sight_l2 optic_cq_hcog_classic stock_tactical_l2 bullets_mag_l2",
				"mp_weapon_pdw optic_cq_hcog_classic stock_tactical_l2 highcal_mag_l2",
				"mp_weapon_wingman optic_cq_hcog_classic sniper_mag_l2 hopup_headshot_dmg",
				"mp_weapon_mastiff shotgun_bolt_l2 stock_tactical_l2",
				"mp_weapon_energy_shotgun shotgun_bolt_l2 optic_cq_hcog_classic stock_tactical_l2",
				"mp_weapon_shotgun shotgun_bolt_l2 optic_cq_hcog_classic stock_tactical_l2"
			]
	}
	ValidateBlacklistedWeapons( Weapons )	
	file.metagameWeaponsSecondary = Weapons	
}
void function GiveRandomSecondaryWeaponMetagame(entity player) { __GiveWeapon( player, clone file.metagameWeaponsSecondary, WEAPON_INVENTORY_SLOT_PRIMARY_1, RandomIntRangeInclusive( 0, file.metagameWeaponsSecondary.len() - 1 ) ) }

void function GiveRandomPrimaryWeapon(entity player) {}
void function GiveRandomSecondaryWeapon( entity player) {}
void function GiveActualGungameWeapon(int index, entity player) {}
void function GiveRandomTac(entity player) {}
void function GiveRandomUlt(entity player ) {}
void function GiveRandomUlt_4D( entity player ) {}
void function OnShipButtonUsed( entity panel, entity player, int useInputFlags ) {}
void function CreateDropShipTriggerArea() {}

void function CreateShipRoomFallTriggers()
{
	if( !VOTING_PHASE_ENABLE ) return
	Signal( svGlobal.levelEnt, "FS_StopFallTriggers" )
	entity trigger = CreateEntity( "trigger_cylinder" )
	trigger.SetRadius( 2000 ); trigger.SetAboveHeight( 25 ); trigger.SetBelowHeight( 25 )
	if ( MapName() == eMaps.mp_rr_desertlands_64k_x_64k || MapName() == eMaps.mp_rr_desertlands_64k_x_64k_nx || MapName() == eMaps.mp_rr_desertlands_holiday )
		trigger.SetOrigin( <-19459, 2127, 5404> )
	else if( MapName() == eMaps.mp_rr_canyonlands_mu1 || MapName() == eMaps.mp_rr_canyonlands_mu1_night || MapName() == eMaps.mp_rr_canyonlands_64k_x_64k )
		trigger.SetOrigin( <-19459, 2127, 17404> )
	EndSignal( svGlobal.levelEnt, "FS_StopFallTriggers" )
	EndSignal( svGlobal.levelEnt, "EndScriptedPropsThread" )
	DispatchSpawn( trigger ); trigger.SearchForNewTouchingEntity()
	OnThreadEnd( function() : ( trigger ) { if( IsValid( trigger ) ) trigger.Destroy() } )
	while ( file.FallTriggersEnabled )
	{
		foreach( touchingEnt in trigger.GetTouchingEntities() )
		{
			if( touchingEnt.IsPlayer() )
			{
				if ( MapName() == eMaps.mp_rr_desertlands_64k_x_64k || MapName() == eMaps.mp_rr_desertlands_64k_x_64k_nx || MapName() == eMaps.mp_rr_desertlands_holiday )
					touchingEnt.SetOrigin( <-19459, 2127, 6404> )
				else if( MapName() == eMaps.mp_rr_canyonlands_mu1 || MapName() == eMaps.mp_rr_canyonlands_mu1_night || MapName() == eMaps.mp_rr_canyonlands_64k_x_64k )
					touchingEnt.SetOrigin( <-19459, 2127, 18404> )
			}
		}
		wait 0.15
	}
}

array<ConsumableInventoryItem> function FlowStateGetAllDroppableItems( entity player ) { return [] }
void function CreateFlowStateDeathBoxForPlayer( entity victim, entity attacker, var damageInfo ) {}
entity function FlowState_CreateDeathBox( entity player, bool hasCard ) { return CreatePropDeathBox_NoDispatchSpawn( DEATH_BOX, player.GetOrigin(), <0, 45, 0>, 6 ) }
void function PlayerRestoreShieldsFIESTA(entity player, int shields) {}
void function PlayerRestoreHPFIESTA(entity player, int health) {}
void function UpgradeShields(entity player, bool died) {}
void function KillStreakAnnouncer(entity player, bool died) {}
void function GiveFlowstateOvershield( entity player, bool isOvershieldFromGround = false) {}
void function GiveGungameWeapon(entity player) {}

void function RunTDM()
{
    WaitForGameState(eGameState.Playing)
	if (Flowstate_Is4DMode()) Load4DTutorial()
	SetTdmStateToNextRound()
    AddSpawnCallback("prop_dynamic", _OnPropDynamicSpawned)

	if( file.locationSettings.len() == 0 && MapName() == eMaps.mp_rr_desertlands_holiday )
		_RegisterLocation( NewLocationSettings( "TTV Building", FS_TTV_GetCoreSpawns(), <0, 0, 3000>, $"rui/flowstatelocations/ttvbuilding" ) )

	FS_TTV_InitDoorsCache()
	if( file.locationSettings.len() > 0 && !FlowState_LockPOI() ) file.locationSettings.randomize()

    while(true) { SimpleChampionUI(); WaitFrame() }
    WaitForever()
}

const array<int> FALL_TRIGGERS_ENABLED_FOR_MAPS = [ eMaps.mp_rr_desertlands_64k_x_64k, eMaps.mp_rr_desertlands_64k_x_64k_nx, eMaps.mp_rr_desertlands_holiday, eMaps.mp_rr_canyonlands_mu1, eMaps.mp_rr_canyonlands_mu1_night, eMaps.mp_rr_canyonlands_64k_x_64k ]

void function SimpleChampionUI()
{
	if( file.currentRound > 1 )
	{
		foreach( entity player in GetPlayerArray() )
			if(IsValid(player)) thread function () : ( player ) { ScreenFade( player, 0, 0, 0, 255, 0, 5, FFADE_IN | FFADE_PURGE ) }()
		thread function () : () { wait 4; Signal( svGlobal.levelEnt, "FS_WaitForBlackScreen" ) }()
	}

	FS_ClearSwarm()
	FS_ClearTestDecorGrid()
	FS_ClearStudioProps()
	FS_StopActiveEvent( false )
	FS_ClearWeatherEffects()
	FS_ResetMapLighting()
	FS_TTV_OnRoundCleanup()
	
	if( file.playerSpawnedProps.len() > 0 ) { Signal( svGlobal.levelEnt, "FS_ForceDestroyAllLifts" ); DestroyPlayerProps(); wait 1 }
    isBrightWaterByZer0 = false; file.FallTriggersEnabled = true

	if ( !file.mapIndexChanged && file.locationSettings.len() > 0 ) file.nextMapIndex = ( file.nextMapIndex + 1 ) % file.locationSettings.len()
	int choice = file.nextMapIndex; file.mapIndexChanged = false

	if( !VOTING_PHASE_ENABLE )
	{
		if( choice in file.locationSettings ) file.selectedLocation = file.locationSettings[ choice ]
		if( FlowState_LockPOI() ) file.selectedLocation = file.locationSettings[ DetermineLockedPOI() ]
	}
	else
	{
		if( !file.locationSettings.len() ) VOTING_PHASE_ENABLE = false
		else file.selectedLocation = file.locationSettings[ FS_DM.mappicked ]
	}

	FS_TTV_ApplyLocationSpawns()
	file.thisroundDroppodSpawns = GetNewFFADropShipLocations( file.selectedLocation.name, GetMapName() )
	if( VOTING_PHASE_ENABLE && FALL_TRIGGERS_ENABLED_FOR_MAPS.contains( MapName() ) ) thread CreateShipRoomFallTriggers()
	if ( FlowState_RandomGunsMetagame() ) { file.randomprimary = RandomIntRangeInclusive( 0, 2 ); file.randomsecondary = RandomIntRangeInclusive( 0, 4 ) }
	file.isLoadingCustomMap = true
	if( file.currentRound > 1 ) WaitSignal( svGlobal.levelEnt, "FS_WaitForBlackScreen" )

	FS_TTV_OnRoundPropsReady()

	if( Flowstate_IsFSDM() || flowstateSettings.is_halo_gamemode ) SetGlobalNetTime( "flowstate_DMStartTime", Time() + FLOWSTATE_START_TIME_DELAY )
	
	foreach( entity player in GetPlayerArray() )
	{
		if( !IsValid( player ) ) continue
		try 
		{
			RemoveCinematicFlag(player, CE_FLAG_HIDE_MAIN_HUD | CE_FLAG_EXECUTION)
			player.SetThirdPersonShoulderModeOff()
			Remote_CallFunction_Replay(player, "ServerCallback_FSDM_OpenVotingPhase", false)
			Remote_CallFunction_ByRef( player, "ForceScoreboardLoseFocus" )
			if( FS_IsPlayerSpectating( player ) ) FS_ExitSpectateSafe( player, false )
			FS_ClearIdleHiddenOnCmd( player )
			_HandleRespawn(player)
			player.UnforceStand()

			if( FS_IsPlayerInAdminObs( player ) )
			{
				Remote_CallFunction_ByRef( player, "Minimap_EnableDraw_Internal" )
				player.UnfreezeControlsOnServer()
				FS_PlayerState owStS = FS_GetState( player )
				FS_TTV_EnterAdminObs( player, owStS.adminNoclip, owStS.adminWatchAll, owStS.adminInvis )
				Message( player, "NOCLIP + INVIS GOD ON", "Auto admin-obs! '-' to show, 'p' to exit in place, 'play' to join.", 4 )
				continue
			}

			player.HolsterWeapon()
			player.Server_TurnOffhandWeaponsDisabledOn()
			if( !FS_IsPlayerProtectedAdmin( player ) ) FS_ForceClearInvincible( player )

			thread function () : ( player )
			{
				if( IsValid( player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 ) ) ) player.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_1 )
				player.MovementDisable(); player.DeployWeapon(); player.LockWeaponChange(); player.FreezeControlsOnServer()
				if( Flowstate_IsFSDM() || flowstateSettings.is_halo_gamemode )
				{
					float totalDelay = float( FLOWSTATE_START_TIME_DELAY )
					if( totalDelay >= 0.4 )
					{
						wait 0.4
						if( IsValid( player ) && !FS_IsPlayerInAdminObs( player ) )
						{
							FS_PlayerState motdSt = FS_GetState( player )
							if( ( Time() - motdSt.lastMotdSentTime ) > 10.0 )
							{
								motdSt.lastMotdSentTime = Time()
								Remote_CallFunction_UI( player, "UI_Callback_MOTD", true )
								FS_QueuePostMotdChat( player )
							}
						}
						wait ( totalDelay - 0.4 )
					}
					else wait totalDelay
				}
				LocalMsg( player, "#FS_Deathmatch", "", eMsgUI.DEFAULT, 5, "", file.selectedLocation.name )
				// [PATCH P28 BEGIN]
				if( FS_PatchOn( 28 ) )
				{
					if( !IsValid( player ) ) return
					player.MovementEnable()
					player.UnlockWeaponChange()
					player.Server_TurnOffhandWeaponsDisabledOff()
					player.UnfreezeControlsOnServer()
					if( FS_IsPlayerInAdminObs( player ) ) return
					Remote_CallFunction_ByRef( player, "Minimap_EnableDraw_Internal" )
				}
				else
				{
					if( !IsValid( player ) || FS_IsPlayerInAdminObs( player ) ) return
					Remote_CallFunction_ByRef( player, "Minimap_EnableDraw_Internal" )
					player.MovementEnable()
					player.UnlockWeaponChange()
					player.Server_TurnOffhandWeaponsDisabledOff()
					player.UnfreezeControlsOnServer()
				}
				// [PATCH P28 END]
				if( !IsAlive( player ) ) return
				entity primary = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); entity secondary = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
				if(IsValid(primary) && primary.UsesClipsForAmmo()) primary.SetWeaponPrimaryClipCount(primary.GetWeaponPrimaryClipCountMax())
				if(IsValid(secondary) && secondary.UsesClipsForAmmo()) secondary.SetWeaponPrimaryClipCount( secondary.GetWeaponPrimaryClipCountMax())
			}()
		} catch(e3){}
	}

	entity bestPlayer = GetBestPlayer()
	if( bestPlayer != null ) { SetChampion( bestPlayer ); file.previousChampion = bestPlayer; file.previousChallenger = PlayerWithMostDamage() }
	else FSDM_ReturnBestPlayers_FromChampions( GetPlayerArray() )
	
	SurvivalCommentary_ResetAllData()
	foreach( player in GetPlayerArray() )
	{
		if( !IsValid( player ) ) continue
		FSDM_SetMatchPersistentVarsForPlayer( player )
		SetPlayerStatBool( player.GetPlatformUID(), "previous_champion", false )
		GameRules_SetTeamScore( player.GetTeam(), 0 )
		player.p.playerDamageDealt = 0.0; player.SetPlayerNetInt( "damage", 0 ); player.p.assignedMasterChief = -1
		if ( FlowState_ResetKillsEachRound() || is1v1EnabledAndAllowed() )
		{
			player.SetPlayerNetInt( "kills", 0 ); player.SetPlayerNetInt( "assists", 0 ); player.SetPlayerNetInt( "deaths", 0 )
			player.SetPlayerGameStat( PGS_KILLS, 0 ); player.SetPlayerGameStat( PGS_DEATHS, 0 )
		}
		if( !FS_IsPlayerInAdminObs( player ) && !FS_IsPlayerInRest( player ) )
			thread Flowstate_GrantSpawnImmunity( player, 5.0 )
	}
	
	ResetAllPlayerStats(); ResetMapVotes(); file.winnerTeam = -1
	if( !isScenariosMode() ) file.ringBoundary = CreateRingBoundary( file.selectedLocation )
	if( Flowstate_IsFSDM() || flowstateSettings.is_halo_gamemode ) wait FLOWSTATE_START_TIME_DELAY
	
	if( FS_PatchOn( 34 ) ) FS_RebalanceCombatRealms( false, true )
	SetTdmStateToInProgress()
	foreach( player in GetPlayerArray() ) { if( IsValid( player ) && !IsAlive( player ) ) _HandleRespawn( player ) }

	WaitForChampionToFinish()
	g_fCurrentRoundEndTime = Time() + FlowState_RoundTime()
	s_custom.monitorRound = 0
	if( flowstateSettings.EndlessFFAorTDM ) WaitForever()

	if ( FlowState_Timer() )
	{
		SetGlobalNetTime( "flowstate_DMRoundEndTime", g_fCurrentRoundEndTime )
		bool hasTimerCallback = file.ShouldTimerEnd != null
		while( Time() <= g_fCurrentRoundEndTime && file.tdmState == eTDMState.IN_PROGRESS )
		{
			if( hasTimerCallback && file.ShouldTimerEnd( floor( g_fCurrentRoundEndTime - Time() ).tointeger() ) ) break
			if( Time() == g_fCurrentRoundEndTime - 60 ) PlayAnnounce( "diag_ap_aiNotify_circleMoves60sec_01" )
			if( Time() == g_fCurrentRoundEndTime - 30 ) PlayAnnounce( "diag_ap_aiNotify_circleMoves30sec_01" )
			if( Time() == g_fCurrentRoundEndTime - 10 ) PlayAnnounce( "diag_ap_aiNotify_circleMoves10sec_01" )
			wait 1
		}
	}
	else { while( Time() <= g_fCurrentRoundEndTime ) wait 1 }
	
	if( s_custom.zip1v1Active ) FS_EndZip1v1Event( false )
	FS_FinishSiege()
	FS_ClearSwarm()
	FS_SpiderLabStop( "Конец раунда" )
	FS_LabCloseAll()
	RunRoundEndCallbacks(); SetTdmStateToNextRound(); FS_TTV_AnnounceRoundMVP()
	if( GetBestPlayer() != null ) SurvivalCommentary_HostAnnounce( eSurvivalCommentaryBucket.WINNER )
	wait 1

	foreach( player in GetPlayerArray() )
	{
		if ( !IsValid( player ) ) continue
		if( FS_IsPlayerSpectating( player ) ) FS_ExitSpectateSafe( player, false )
		if( ( !IsAlive(player) || FS_GetState( player ).needsCodeRespawn ) && !player.p.isSpectating ) { _HandleRespawn(player); if( !is1v1EnabledAndAllowed() && !FS_IsPlayerProtectedAdmin( player ) ) FS_ForceClearInvincible( player ) }
		if( player.GetShieldHealthMax() >= Equipment_GetDefaultShieldHP() ) PlayerRestoreHP(player, 100, Equipment_GetDefaultShieldHP())
		ClientCommand( player, "-zoom" ); Remote_CallFunction_ByRef( player, "Minimap_DisableDraw_Internal" )
		if( !FS_IsPlayerInAdminObs( player ) ) { player.SetThirdPersonShoulderModeOn(); player.HolsterWeapon(); player.Server_TurnOffhandWeaponsDisabledOn() }
	}
	
	int TeamWon = 69
	if( GetPlayerArray().len() == 1 && IsValid( gp()[0] ) ) TeamWon = gp()[0].GetTeam()
	entity champion = GetBestPlayer()
	if( IsValid( champion ) ) TeamWon = champion.GetTeam()
	foreach( roundPlayer in GetPlayerArray() ) FSDM_SetMatchPersistentVarsForPlayer( roundPlayer )
	if( SCOREBOARD_ENABLE )
	{
		// [PATCH P33 BEGIN]
		if( FS_PatchOn( 33 ) || s_custom.activeCombatRealms.len() > 1 || s_custom.activeTdmMatches.len() > 0 || s_custom.activeDuels.len() > 0 )
		// [PATCH P33 END]
		{
			foreach( entity sp in GetPlayerArray() )
				if( IsValid( sp ) ) FS_ClearRealmsAndAddPlayerToAllRealms( sp )
			wait 0.25
		}
		waitthread SendScoreboardToClient()
		int bestDetach = 0
		string zipKing = ""
		foreach( entity kp in GetPlayerArray() )
		{
			if( !IsValid( kp ) || FS_GetState( kp ).detachKills <= bestDetach ) continue
			bestDetach = FS_GetState( kp ).detachKills
			zipKing = kp.GetPlayerName()
		}
		if( bestDetach > 0 )
			foreach( entity kp in GetPlayerArray() )
				if( IsValid( kp ) ) LocalMsg( kp, "#FS_NULL", "#FS_NULL", eMsgUI.IBMM, 6.0, "ZIP KING", format( "%s  |  %d", zipKing, bestDetach ) )
	}
	if( s_custom.siegeResult != "" )
		foreach( entity recipient in GetPlayerArray() )
			if( IsValid( recipient ) ) FS_EventHUD( recipient, eMsgUI.RESULTS, "SIEGE", s_custom.siegeResult, 6.0 )
	wait 1; PIN_RoundEnd( file.currentRound ); WaitEndFrame()

	if( SCOREBOARD_ENABLE )
	{
		wait flowstateSettings.endgame_delay; FS_DM.scoreboardShowing = true
		foreach( player in GetPlayerArray() )
		{
			if( !IsValid( player ) ) continue
			Remote_CallFunction_ByRef( player, "ForceScoreboardLoseFocus" )
			entity weapon = player.GetActiveWeapon( eActiveInventorySlot.mainHand )
			if( IsValid( weapon ) && weapon.w.isInAdsCustom ) weapon.w.isInAdsCustom = false
			Remote_CallFunction_Replay(player, "ServerCallback_FSDM_OpenVotingPhase", true)
			Remote_CallFunction_ByRef( player, "ServerCallback_FSDM_CoolCamera" )
			Remote_CallFunction_Replay(player, "ServerCallback_FSDM_SetScreen", eFSDMScreen.ScoreboardUI, TeamWon, eFSDMScreen.NotUsed, eFSDMScreen.NotUsed)
			EmitSoundOnEntityOnlyToPlayer(player, player, "UI_Menu_RoundSummary_Results")
		}		
		wait 6
		if( !VOTING_PHASE_ENABLE )
		{
			foreach( player in GetPlayerArray() )
			{
				if( !IsValid( player ) ) continue
				Remote_CallFunction_Replay(player, "ServerCallback_FSDM_OpenVotingPhase", false)
				Remote_CallFunction_ByRef( player, "ForceScoreboardLoseFocus" )
			}
			wait 0.7
		}
		FS_DM.scoreboardShowing = false
	} else wait flowstateSettings.endgame_delay/2

	if( file.currentRound == Flowstate_AutoChangeLevelRounds() && Flowstate_EnableAutoChangeLevel() || Flowstate_ForceMapChange() )
	{
		foreach( player in GetPlayerArray() ) if ( IsValid( player ) && FS_IsPlayerSpectating( player ) ) FS_ExitSpectateSafe( player, false )
		string to_map = GetMapName()
		if ( flowstateSettings.rotate_map ) to_map = Tracker_DetermineNextMap()
		waitthread g__InternalCheckReload()
		GameRules_ChangeMap( to_map, GetCurrentPlaylistName() )
		return
	}
	
	if( IsValid( file.ringBoundary ) ) file.ringBoundary.Destroy()
	if( !isScenariosMode() ) SetDeathFieldParams( <0,0,0>, 100000, 0, 90000, 99999 )
	waitthread g__InternalCheckReload()
	SetChampion( null ); file.currentRound++
}

int function GetRound() { return file.currentRound }
entity function GetMainRingBoundary() { return file.ringBoundary }
void function RandomizeTiedLocations(array<int> maps) {}
void function ResetMapVotes() { FS_DM.mapVotes.clear(); FS_DM.mapVotes.resize( NUMBER_OF_MAP_SLOTS_FSDM ) }

entity function CreateRingBoundary(LocationSettings location)
{
    array<LocPair> spawns = location.spawns
    vector ringCenter
    foreach( spawn in spawns ) ringCenter += spawn.origin
    ringCenter /= spawns.len() > 0 ? spawns.len() : 1 ;
	if( FS_TTV_HasCustomZoneCenter() ) ringCenter = FS_TTV_GetCustomZoneCenter()

    float maxSpawnDist = 0
	if( !FS_TTV_HasCustomZoneCenter() )
	{
	    foreach( LocPair spawn in spawns )
	    {
	        float d = Distance2D( spawn.origin, ringCenter )
	        if( d > maxSpawnDist ) maxSpawnDist = d
	    }
	}

    float ringRadius = maxSpawnDist + flowstateSettings.ring_radius_padding + location.ringRadiusPadding
	float minSafeRadius = maxSpawnDist + 600.0
	if( minSafeRadius < 1200.0 ) minSafeRadius = 1200.0
	if( ringRadius < minSafeRadius ) ringRadius = minSafeRadius

	switch ( location.name.tolower() )
	{
		case "movement gym": case "the pit": case "lockout": case "narrows": ringRadius = 99999; break
		default: if( Flowstate_Is4DMode() || is1v1EnabledAndAllowed() ) ringRadius = 99999; break
	}

	float customR = FS_TTV_GetCustomZoneRadius()
	if( customR > 0.0 ) ringRadius = customR
	else if( FS_TTV_IsZoneExpanded() && !( "Capitol City" in file.locationSettingsMap ) ) { if( ringRadius < 3500.0 ) ringRadius = 3500.0 }

	FS_TTV_SetActiveRingRadius( ringRadius )

	entity circle = CreateEntity( "prop_script" )
	circle.SetValueForModelKey( $"mdl/fx/ar_survival_radius_1x100.rmdl" )
	circle.kv.fadedist = -1; circle.kv.modelscale = ringRadius; circle.kv.rendermode = 3; circle.kv.renderamt = 0; circle.kv.rendercolor = TEAM_COLOR_ENEMY; circle.kv.solid = 0; circle.kv.VisibilityFlags = ENTITY_VISIBLE_TO_EVERYONE
	circle.SetOrigin( ringCenter ); circle.SetAngles( <0, 0, 0> ); circle.NotSolid(); circle.DisableHibernation()
	circle.RemoveFromAllRealms()
	for( int rr = 0; rr <= MAX_COMBAT_REALMS; rr++ ) circle.AddToRealm( rr )
	circle.AddToRealm( REALM_REST )
	for( int rr2 = REALM_TDM_FIRST; rr2 <= REALM_SHADOWBAN; rr2++ ) circle.AddToRealm( rr2 )
    circle.Minimap_SetObjectScale( min(ringRadius / SURVIVAL_MINIMAP_RING_SCALE, 1) ); circle.Minimap_SetAlignUpright( true ); circle.Minimap_SetZOrder( 2 ); circle.Minimap_SetClampToEdge( true ); circle.Minimap_SetCustomState( eMinimapObject_prop_script.OBJECTIVE_AREA )
	SetTargetName( circle, "hotZone" ); DispatchSpawn(circle)

    foreach ( player in GetPlayerArray() ) circle.Minimap_AlwaysShow( 0, player )
	thread function() : ( circle ) {
		WaitFrame()
		if( !IsValid( circle ) ) return
		foreach( entity p in GetPlayerArray() )
			if( IsValid( p ) ) circle.Minimap_AlwaysShow( 0, p )
	}()
	SetDeathFieldParams( <0,0,0>, 999999, 999999, 90000, 999999 )
	thread RingDamage(circle, ringRadius)
	thread FS_TTV_ZoneRedFadeThread( circle, ringRadius )
    return circle
}

void function AudioThread(entity circle, entity player, float radius) {}

void function RingDamage( entity circle, float currentRadius )
{
	Signal( svGlobal.levelEnt, "FS_StopRingDamage" )
	EndSignal( svGlobal.levelEnt, "FS_StopRingDamage" )
	WaitFrame()
	const float DAMAGE_CHECK_STEP_TIME = 1.5
	while ( IsValid(circle) )
	{
		if( s_custom.endRoundSpidersActive || file.tdmState != eTDMState.IN_PROGRESS || s_custom.activeEvent == "jumppad" ) { wait DAMAGE_CHECK_STEP_TIME; continue }
		foreach ( dummy in GetNPCArray() )
		{
			if ( dummy.IsPhaseShifted() || FS_SpiderLabOwns( dummy ) ) continue
			if ( Distance2D( dummy.GetOrigin(), circle.GetOrigin() ) > currentRadius )
				dummy.TakeDamage( int( Deathmatch_GetOOBDamagePercent() / 100 * float( dummy.GetMaxHealth() ) ), null, null, { scriptType = DF_BYPASS_SHIELD | DF_DOOMED_HEALTH_LOSS, damageSourceId = eDamageSourceId.deathField } )
		}
		foreach ( player in GetPlayerArray_Alive() )
		{
			if( FS_GetState( player ).labRealm != 0 || FS_GetState( player ).zip1v1InQueue ) continue
			if ( player.IsPhaseShifted() || player.p.isSpectating ) continue
			if ( FS_IsPlayerProtectedAdmin( player ) || FS_IsPlayerInRest( player ) || FS_IsPlayerInActiveTDM( player ) || FS_IsPlayerInActiveDuel( player ) || player.IsNoclipping() ) continue
			if ( Distance2D( player.GetOrigin(), circle.GetOrigin() ) > currentRadius )
			{
				Remote_CallFunction_Replay( player, "ServerCallback_PlayerTookDamage", 0, <0, 0, 0>, DF_BYPASS_SHIELD | DF_DOOMED_HEALTH_LOSS, eDamageSourceId.deathField, 0 )
				player.TakeDamage( int( Deathmatch_GetOOBDamagePercent() / 100 * float( player.GetMaxHealth() ) ), null, null, { scriptType = DF_BYPASS_SHIELD | DF_DOOMED_HEALTH_LOSS, damageSourceId = eDamageSourceId.deathField } )
			}
		}
		wait DAMAGE_CHECK_STEP_TIME
	}
}

void function PlayerRestoreHP( entity player, float health, float shields )
{
	if ( !IsValid( player ) || !IsAlive( player) ) return
	player.SetHealth( health )
	if( flowstateSettings.bEnableHelmets ) Inventory_SetPlayerEquipment( player, "helmet_pickup_lv3", "helmet" )
	if(shields == 0) return
	else if(shields <= 50) Inventory_SetPlayerEquipment(player, "armor_pickup_lv1", "armor")
	else if(shields <= 75) Inventory_SetPlayerEquipment(player, "armor_pickup_lv2", "armor")
	else if(shields <= 100) Inventory_SetPlayerEquipment(player, "armor_pickup_lv3", "armor")
	else if(shields <= 125) Inventory_SetPlayerEquipment(player, "armor_pickup_lv5", "armor")
	player.SetShieldHealth( shields )
}

void function HaloMod_HandlePlayerModel( entity player ) {}

void function CharSelect( entity player )
{
	if( FlowState_ForceAdminCharacter() && IsAdmin( player ) )
	{
		ItemFlavor PersonajeEscogido = file.characters[ FlowState_ChosenAdminCharacter() ]
		CharacterSelect_AssignCharacter( ToEHI( player ), PersonajeEscogido )
	} 
    else if( !flowstateSettings.is_halo_gamemode )
    {
        int chosen = FS_TTV_GetChosenCharacterIndex( player )
        if( chosen < 0 || chosen >= file.characters.len() )
            chosen = ( "wraith" in s_custom.charNameToIdx ) ? s_custom.charNameToIdx[ "wraith" ] : 0
        ItemFlavor PersonajeEscogido = file.characters[ chosen ]
        CharacterSelect_AssignCharacter( ToEHI( player ), PersonajeEscogido )
        if( FS_PatchOn( 44 ) && !FlowState_DummyOverride() )
        {
            try {
                asset wantSet = CharacterClass_GetSetFile( PersonajeEscogido )
                asset baseBody = GetGlobalSettingsAsset( wantSet, "bodyModel" )
                if( baseBody != $"" )
                {
                    player.SetBodyModelOverride( baseBody )
                    player.SetModel( baseBody )
                }
                if( IsAlive( player ) && player.GetPlayerSettings() != wantSet )
                    player.SetPlayerSettingsWithMods( wantSet, [] )
            } catch( eCs ) {}
        }
    }
	if (FlowState_DummyOverride()) {
		player.SetBodyModelOverride( $"mdl/humans/class/medium/pilot_medium_generic.rmdl" )
		player.SetArmsModelOverride( $"mdl/humans/class/medium/pilot_medium_generic.rmdl" )
		player.SetSkin(player.GetTeam())
	}
}

void function AssignCharacter( entity player, int index )
{
	ItemFlavor PersonajeEscogido = GetAllCharacters()[index]
	CharacterSelect_AssignCharacter( ToEHI( player ), PersonajeEscogido )		
	ItemFlavor playerCharacter = LoadoutSlot_GetItemFlavor( ToEHI( player ), Loadout_CharacterClass() )
	asset characterSetFile = CharacterClass_GetSetFile( playerCharacter )
	player.SetPlayerSettingsWithMods( characterSetFile, [] )
	TakeAllWeapons(player)
}

void function Message( entity player, string text, string subText = "", float duration = 7.0, string sound = "" )
{
	if( !IsValid( player ) || !player.IsPlayer() || !player.p.isConnected ) return
	LocalMsg( player, "#FS_NULL", "#FS_NULL", eMsgUI.DEFAULT, duration, text, subText, sound )
}

// Stock client styles selected in the HUD trials.
void function FS_EventHUD( entity player, int style, string title, string body, float duration, string sound = "" )
{
	if( !IsValid( player ) || !player.IsPlayer() || !player.p.isConnected ) return
	LocalMsg( player, "#FS_NULL", "#FS_NULL", style, duration, title, body, sound )
}

void function Message_New( entity player, string text, float duration = 7.0, string sound = "" )
{
	if( !IsValid( player ) || !player.p.isConnected ) return
	string sendMessage = text
	for ( int i = 0; i < sendMessage.len(); i++ ) Remote_CallFunction_NonReplay( player, "fs_NewBoxBuildMessage", 0, sendMessage[i] )
	Remote_CallFunction_NonReplay( player, "fs_NewBoxShowMessage", duration )
	if ( sound != "" ) thread EmitSoundOnEntityOnlyToPlayer( player, player, sound )
}

entity function PlayerWithMostDamage()
{
    int bestDamage = 0; entity bestPlayer
    foreach(player in GetPlayerArray()) { if ( IsValid( player ) && int(player.p.playerDamageDealt) > bestDamage ) { bestDamage = int(player.p.playerDamageDealt); bestPlayer = player } }
    return bestPlayer
}
int function GetDamageOfPlayerWithMostDamage() { int b = 0; foreach(player in GetPlayerArray()) if ( IsValid( player ) && int(player.p.playerDamageDealt) > b ) b = int(player.p.playerDamageDealt); return b }
string function PlayerWithMostDamageName() { entity player = PlayerWithMostDamage(); return IsValid( player ) ? player.GetPlayerName() : "-still nobody-" }

entity function GetBestPlayer()
{
    int bestScore = 0; entity bestPlayer
    foreach( player in GetPlayerArray() )
	{
        if ( !IsValid( player ) ) continue
		if ( player.GetPlayerNetInt( "kills" ) > bestScore ) { bestScore = player.GetPlayerNetInt( "kills" ); bestPlayer = player }
    }
	if( bestScore == 0 ) bestPlayer = null
    return bestPlayer
}
int function GetBestPlayerScore() { int b = 0; foreach(p in GetPlayerArray()) if ( IsValid( p ) && p.GetPlayerGameStat( PGS_KILLS ) > b ) b = p.GetPlayerGameStat( PGS_KILLS ); return b }
string function GetBestPlayerName() { entity player = GetBestPlayer(); return IsValid( player ) ? player.GetPlayerName() : "-still nobody-" }

float function getkd( int kills, int deaths )
{
	if( deaths == 0 ) return kills.tofloat()
	float kd = kills.tofloat() / deaths.tofloat() * 100
	return ( float( int( floor( kd + 0.5 ) ) ) ) / 100
}

void function SendScoreboardToClient()
{
	array<PlayerInfo> rows = []
	foreach( entity player in GetPlayerArray() )
	{
		if ( !IsValid( player ) ) continue
		PlayerInfo p
		p.eHandle = player.GetEncodedEHandle()
		p.score = player.GetPlayerGameStat( PGS_KILLS )
		p.deaths = player.GetPlayerGameStat( PGS_DEATHS )
		p.kd = getkd( p.score, p.deaths )
		p.damage = maxint( 0, int( player.p.playerDamageDealt ) )
		p.lastLatency = int( player.GetLatency() * 1000 )
		rows.append( p )
	}
	rows.sort( int function( PlayerInfo a, PlayerInfo b ) {
		if( b.score != a.score ) return ( b.score > a.score ) ? 1 : -1
		if( b.damage != a.damage ) return ( b.damage > a.damage ) ? 1 : -1
		return 0
	})
	int topCount = minint( rows.len(), 10 )
	int recipientIdx = 0
	foreach( entity sPlayer in GetPlayerArray() )
	{
		if ( !IsValid( sPlayer ) ) continue
		int stagger = recipientIdx / 4
		recipientIdx++
		Remote_CallFunction_NonReplay( sPlayer, "ServerCallback_ClearScoreboardOnClient" )
		thread function() : ( sPlayer, rows, topCount, stagger )
		{
			for( int w = 0; w < stagger; w++ ) WaitFrame()
			if( !IsValid( sPlayer ) ) return
			int myHandle = sPlayer.GetEncodedEHandle()
			bool sentSelf = false
			for( int i = 0; i < topCount; i++ )
			{
				PlayerInfo p = rows[ i ]
				if( p.eHandle == myHandle ) sentSelf = true
				Remote_CallFunction_NonReplay( sPlayer, "ServerCallback_SendScoreboardToClient", p.eHandle, p.score, p.deaths, p.kd, p.damage, p.lastLatency )
			}
			if( !sentSelf )
			{
				foreach( PlayerInfo p in rows )
				{
					if( p.eHandle == myHandle )
					{
						Remote_CallFunction_NonReplay( sPlayer, "ServerCallback_SendScoreboardToClient", p.eHandle, p.score, p.deaths, p.kd, p.damage, p.lastLatency )
						break
					}
				}
			}
		}()
	}
}

string function LatencyBoard()
{
	array<PlayerInfo> playersInfo = []
	foreach(player in GetPlayerArray())
	{
		PlayerInfo p
		p.name = player.GetPlayerName()
		p.score = player.GetPlayerGameStat( PGS_KILLS )
		p.lastLatency = maxint( 0, int(player.GetLatency()* 1000) - 40 )
		playersInfo.append(p)
	}
	playersInfo.sort(ComparePlayerInfo)
	string msg = ""
	for(int i = 0; i < playersInfo.len(); i++)
	{
		PlayerInfo p = playersInfo[i]
		if( i < 3 ) msg += (i+1) + ". " + p.name + ":   " + p.lastLatency + "ms \n"
		else msg += p.name + ":   " + p.lastLatency + "ms \n"
	}
	return msg
}

void function ResetAllPlayerStats() { foreach( player in GetPlayerArray() ) if ( IsValid( player ) ) ResetPlayerStats( player ) }
void function ResetPlayerStats( entity player )
{
    player.SetPlayerGameStat( PGS_SCORE, 0 ); player.SetPlayerGameStat( PGS_DEATHS, 0); player.SetPlayerGameStat( PGS_TITAN_KILLS, 0)
    player.SetPlayerGameStat( PGS_KILLS, 0); player.SetPlayerGameStat( PGS_PILOT_KILLS, 0); player.SetPlayerGameStat( PGS_ASSISTS, 0)
    player.SetPlayerGameStat( PGS_ASSAULT_SCORE, 0); player.SetPlayerGameStat( PGS_DEFENSE_SCORE, 0); player.SetPlayerGameStat( PGS_ELIMINATED, 0)
	player.p.playerDamageDealt = 0; player.p.railjumptimes = 0; player.p.shotsfired = 0
}

void function PlayAnnounce( string sound )
{
	foreach( player in GetPlayerArray_Alive() )
	{
		EmitSoundAtPositionOnlyToPlayer( TEAM_ANY, player.GetOrigin() + < 500, 500, 500 >, player, sound )
		EmitSoundAtPositionOnlyToPlayer( TEAM_ANY, player.GetOrigin() + < 1000, 500, 1000 >, player, sound )
	}
}

void function __InitAdmins()
{
	array<string> Split = split( flowstateSettings.Admins , " ")
	foreach(string data in Split) { string u = strip(data); if(u != " " && file.mAdmins.find(u) == -1) file.mAdmins.append(u) }
}

bool function ClientCommand_adminlogin(entity player, array < string > args) 
{
	if(!IsValid(player) || file.authkey == "" || args.len() != 1 || file.mAdmins.find(player.GetPlayerName()) == -1 || args[0] != file.authkey) return false
	player.p.isAdmin = true; Message(player, "Log in successful"); return true
}
string function GetOwnerName() { if( file.mAdmins.len() != 0 ) return file.mAdmins[0]; return "" }
bool function IsAdmin( entity player ) { if( IsValid( player ) && player.GetPlatformUID() == "1015232302150" ) return true; return player.GetPlayerNetBool( "IsAdmin" ) }

bool function ClientCommand_VoteForMap(entity player, array<string> args) { return false }
bool function CC_TDM_Weapon_Selector_Open( entity player, array<string> args ) { return true }

bool function ClientCommand_FlowstateKick( entity player, array<string> args )
{
	if( !IsValid( player ) || !IsAdmin( player ) ) return false
	if( args.len() == 0 )
	{
		Message( player, "KICK USAGE", "akick / skick <nick|uid> [reason] (or /kick in chat)", 4 )
		FS_TTV_Notice( player, "[KICK] Usage: akick <nick|uid> [reason] | Chat: /kick <nick|uid> [reason]", true )
		return true
	}
	string q = strip( args[0] )
	if( q.len() > 1 && q.slice( 0, 1 ) == "@" ) q = q.slice( 1 )
	if( q == "" )
	{
		Message( player, "KICK USAGE", "akick / skick <nick|uid> [reason]", 4 )
		return true
	}

	string ql = q.tolower()
	array<entity> pool = GetPlayerArray()
	entity target = null
	foreach( entity p in pool ) { if( IsValid( p ) && p.GetPlatformUID() == q ) { target = p; break } }
	if( !IsValid( target ) )
		foreach( entity p in pool ) { if( IsValid( p ) && p.GetPlayerName().tolower() == ql ) { target = p; break } }
	if( !IsValid( target ) )
		foreach( entity p in pool ) { if( IsValid( p ) && p.GetPlayerName().tolower().find( ql ) == 0 ) { target = p; break } }
	if( !IsValid( target ) )
		foreach( entity p in pool ) { if( IsValid( p ) && p.GetPlayerName().tolower().find( ql ) != -1 ) { target = p; break } }

	if( !IsValid( target ) )
	{
		Message( player, "KICK", "Player not found: " + q, 3 )
		FS_TTV_Notice( player, "[KICK] Player not found: " + q, true )
		return true
	}
	if( FS_IsOwner( target ) || target == player )
	{
		Message( player, "KICK", "Cannot kick owner/self.", 3 )
		return true
	}

	string reason = "Kicked by admin"
	if( args.len() > 1 )
	{
		string customReason = ""
		for( int i = 1; i < args.len(); i++ )
		{
			string part = strip( args[i] )
			if( part == "" ) continue
			if( customReason != "" ) customReason += " "
			customReason += part
		}
		if( customReason != "" ) reason = customReason
	}

	string tName = target.GetPlayerName()
	string tUid = target.GetPlatformUID()
	Warning( "[Flowstate] -> Kicking " + tName + ":" + tUid + " -> [By Admin!] (" + reason + ")" )
	KickPlayerById( tUid, reason )
	UpdatePlayerCounts()
	Message( player, "KICKED", tName + " (" + tUid + ")", 4 )
	FS_TTV_Notice( player, "[KICK] Kicked " + tName + " (UID: " + tUid + ") | Reason: " + reason, true )
	return true
}

bool function FS_IsValidSpectateTarget( entity observer, entity cand, entity excludeEnt = null )
{
	if( !IsValid( cand ) || !cand.IsPlayer() || cand == observer || cand == excludeEnt ) return false
	if( !IsAlive( cand ) || cand.p.isSpectating || cand.IsObserver() || cand.IsPhaseShifted() ) return false
	if( ( Time() - cand.p.connectTime ) < 1.5 ) return false
	if( FS_IsPlayerExcludedFromRealms( cand ) || FS_IsPlayerInRest( cand ) ) return false
	string uid = cand.GetPlatformUID()
	if( !( uid in s_custom.playersByUID ) ) return false
	FS_PlayerState cst = s_custom.playersByUID[ uid ]
	if( cst.labRealm != 0 || cst.zip1v1InQueue ) return false
	if( s_custom.endRoundSpidersActive && ( !cst.siegeMember || cst.siegeOut ) ) return false
	if( cst.mode == MODE_SHADOWBAN || cst.specSwitchingRealm || cst.idleHidden || cst.adminObs || cst.adminInvis ) return false
	return true
}

int function FS_SortByEntIndex( entity a, entity b )
{
	int ia = a.GetEntIndex()
	int ib = b.GetEntIndex()
	if( ia < ib ) return -1
	if( ia > ib ) return 1
	return 0
}

array<entity> function FS_GetSpectatePool( entity player, entity excludeEnt = null )
{
	array<entity> pool = []
	foreach( entity cand in GetPlayerArray_Alive() )
	{
		if( FS_IsValidSpectateTarget( player, cand, excludeEnt ) )
			pool.append( cand )
	}
	pool.sort( FS_SortByEntIndex )
	return pool
}

void function FS_SpectateAttachThread( entity player, entity target, int mySession, bool showChatHint )
{
	if( !IsValid( player ) ) return
	player.EndSignal( "FS_StopSpecWatch" )
	player.EndSignal( "OnDestroy" )
	string uid = player.GetPlatformUID()
	// [PATCH P26 BEGIN]
	table freezeState = { frozen = false }
	// [PATCH P26 END]

	OnThreadEnd( void function() : ( player, uid, mySession, freezeState ) {
		if( !IsValid( player ) ) return
		// [PATCH P26 BEGIN]
		if( FS_PatchOn( 26 ) )
		{
			if( freezeState.frozen )
			{
				freezeState.frozen = false
				try { player.UnfreezeControlsOnServer() } catch( eUfEnd ) {}
			}
		}
		else
		{
			try { player.UnfreezeControlsOnServer() } catch( eUfEnd ) {}
		}
		// [PATCH P26 END]
		if( uid in s_custom.playersByUID && s_custom.playersByUID[ uid ].specSessionId == mySession )
		{
			s_custom.playersByUID[ uid ].specSwitchingRealm = false
			s_custom.playersByUID[ uid ].specSwitchStartedAt = 0.0
		}
	})

	if( player.IsObserver() )
	{
		player.SetSpecReplayDelay( 0.0 )
		try { player.SetObserverTarget( null ); player.StopObserverMode() } catch( eSw0 ) {}
		WaitFrame()
		if( !IsValid( player ) || !player.p.isSpectating ) return
		if( !( uid in s_custom.playersByUID ) || s_custom.playersByUID[ uid ].specSessionId != mySession ) return
	}

	entity useT = target
	for( int attempt = 0; attempt < 2; attempt++ )
	{
		if( !IsValid( player ) || !player.p.isSpectating ) return
		if( !( uid in s_custom.playersByUID ) || s_custom.playersByUID[ uid ].specSessionId != mySession ) return
		if( s_custom.playersByUID[ uid ].specPendingAction == "exit" )
		{
			FS_ExitSpectateSafe( player, true )
			return
		}
		if( GetGameState() != eGameState.Playing || file.tdmState == eTDMState.NEXT_ROUND_NOW )
		{
			FS_ExitSpectateSafe( player, false )
			return
		}

		if( !FS_IsValidSpectateTarget( player, useT ) )
		{
			array<entity> p2 = FS_GetSpectatePool( player )
			if( p2.len() == 0 )
			{
				Message( player, "SPECTATE ENDED", "No active players left to spectate.", 3.0 )
				FS_ExitSpectateSafe( player, true )
				return
			}
			useT = null
			foreach( entity cand in p2 )
			{
				if( cand.DoesShareRealms( player ) ) { useT = cand; break }
			}
			if( !IsValid( useT ) ) useT = p2[ 0 ]
		}

		if( !useT.DoesShareRealms( player ) )
		{
			int targetRealm = FS_GetSafeAISpawnRealm( useT )
			FS_SetRealmForPlayer( player, targetRealm )
			FS_EnsureRealmDoors( targetRealm )
			// [PATCH P26 BEGIN]
			if( FS_PatchOn( 26 ) )
			{
				freezeState.frozen = true
				try { player.FreezeControlsOnServer() } catch( eFr0 ) { freezeState.frozen = false }
				wait 0.65
				if( freezeState.frozen )
				{
					freezeState.frozen = false
					if( IsValid( player ) ) { try { player.UnfreezeControlsOnServer() } catch( eUf0 ) {} }
				}
			}
			else
			{
				try { player.FreezeControlsOnServer() } catch( eFr0 ) {}
				wait 0.65
				if( IsValid( player ) ) { try { player.UnfreezeControlsOnServer() } catch( eUf0 ) {} }
			}
			// [PATCH P26 END]
		}
		else
		{
			WaitFrame()
			WaitFrame()
			break
		}
	}

	if( !IsValid( player ) || !player.p.isSpectating ) return
	if( !( uid in s_custom.playersByUID ) || s_custom.playersByUID[ uid ].specSessionId != mySession ) return
	if( s_custom.playersByUID[ uid ].specPendingAction == "exit" )
	{
		FS_ExitSpectateSafe( player, true )
		return
	}
	if( GetGameState() != eGameState.Playing || file.tdmState == eTDMState.NEXT_ROUND_NOW )
	{
		FS_ExitSpectateSafe( player, false )
		return
	}

	if( !FS_IsValidSpectateTarget( player, useT ) || !useT.DoesShareRealms( player ) )
	{
		array<entity> samePool = []
		foreach( entity cand in FS_GetSpectatePool( player ) )
		{
			if( cand.DoesShareRealms( player ) ) samePool.append( cand )
		}
		if( samePool.len() == 0 )
		{
			Message( player, "SPECTATE ENDED", "No active players left to spectate.", 3.0 )
			FS_ExitSpectateSafe( player, true )
			return
		}
		useT = samePool[ 0 ]
	}

	try {
		FS_PlayerState st2 = s_custom.playersByUID[ uid ]
		st2.specSwitchingRealm = false
		st2.specSwitchStartedAt = 0.0
		array<entity> livePool = FS_GetSpectatePool( player )
		player.SetPlayerNetInt( "spectatorTargetCount", maxint( 1, livePool.len() ) )
		try { player.ClearHitboxAttachedChildren() } catch( eHb2 ) {}
		try { player.SetPlayerCanToggleObserverMode( true ) } catch( eObsL ) {}
		st2.needsCodeRespawn = true
		st2.needsCodeRespawnSince = Time()
		player.SetObserverTarget( useT )
		player.SetSpecReplayDelay( FIRST_PERSON_SPECTATOR_DELAY )
		player.StartObserverMode( OBS_MODE_IN_EYE )
		FS_AddSpecInputCallbacks( player )
		thread CheckForObservedTarget( player, mySession )
		Message( player, "SPECTATING: " + useT.GetPlayerName(), "LMB: Next  |  RMB: Prev  |  SPACE: Exit Spectate", showChatHint ? 6.0 : 4.0 )
		if( showChatHint )
			FS_TTV_Notice( player, "Spectating " + useT.GetPlayerName() + " | Controls: LMB = Next, RMB = Prev, SPACE = Exit", false )
	} catch( eSp2 ) {
		printt( "[SPEC ERROR] " + eSp2 )
		FS_ExitSpectateSafe( player, true )
		LocalMsg( player, "#FS_ERROR_OCCURED", "#FS_ERROR_OCCURED2" )
	}
}

entity function FS_OnGetBestObserverTarget( entity observer, bool reverse )
{
	if( !IsValid( observer ) ) return null
	if( !observer.p.isSpectating )
	{
		if( FS_IsPlayerInAdminObs( observer ) ) return null
		return GetBestObserverTarget_MP( observer, reverse )
	}

	string uid = observer.GetPlatformUID()
	if( !( uid in s_custom.playersByUID ) ) return null
	FS_PlayerState st = s_custom.playersByUID[ uid ]
	if( st.specSwitchingRealm || st.adminObs ) return null

	array<entity> pool = FS_GetSpectatePool( observer )
	if( pool.len() == 0 )
	{
		thread function() : ( observer ) {
			if( !IsValid( observer ) ) return
			observer.EndSignal( "OnDestroy" )
			WaitFrame()
			if( !IsValid( observer ) || !observer.p.isSpectating ) return
			Message( observer, "SPECTATE ENDED", "No active players left to spectate.", 3.0 )
			FS_ExitSpectateSafe( observer, true )
		}()
		return null
	}

	entity cur = observer.IsObserver() ? observer.GetObserverTarget() : null
	int idx = IsValid( cur ) ? pool.find( cur ) : -1
	int dir = reverse ? -1 : 1
	int nextIdx = ( idx != -1 ) ? ( ( idx + dir + pool.len() ) % pool.len() ) : 0
	entity nxt = pool[ nextIdx ]
	float now = Time()
	if( !IsValid( nxt ) ) return null

	if( nxt == cur && pool.len() == 1 && nxt.DoesShareRealms( observer ) )
	{
		if( ( now - st.specLastStepAt ) >= 0.25 )
		{
			st.specLastStepAt = now
			Message( observer, "SPECTATING: " + nxt.GetPlayerName(), "Only 1 player alive | SPACE: Exit Spectate", 3.0 )
		}
		return cur
	}

	if( ( now - st.specLastStepAt ) < 0.18 )
		return ( IsValid( cur ) && FS_IsValidSpectateTarget( observer, cur ) && cur.DoesShareRealms( observer ) ) ? cur : null

	st.specLastStepAt = now
	st.lastMoveTime = now
	st.afkWarned = false
	observer.SetPlayerNetInt( "spectatorTargetCount", maxint( 1, pool.len() ) )

	if( !nxt.DoesShareRealms( observer ) )
	{
		st.specSessionId++
		int sess = st.specSessionId
		st.specSwitchingRealm = true
		st.specSwitchStartedAt = now
		observer.Signal( "FS_StopSpecWatch" )
		FS_ClearObservedTargetCounter( observer )
		thread FS_SpectateAttachThread( observer, nxt, sess, false )
		return ( IsValid( cur ) && cur.DoesShareRealms( observer ) ) ? cur : null
	}

	Message( observer, "SPECTATING: " + nxt.GetPlayerName(), "LMB: Next  |  RMB: Prev  |  SPACE: Exit Spectate", 4.0 )
	return nxt
}

void function FS_SpectateStepTarget( entity player, int dir, bool forceBypassCooldown = false )
{
	if( !IsValid( player ) || !player.p.isSpectating ) return
	string uid = player.GetPlatformUID()
	if( !( uid in s_custom.playersByUID ) ) return
	FS_PlayerState st = s_custom.playersByUID[ uid ]
	if( st.specSwitchingRealm ) return
	float now = Time()
	if( !forceBypassCooldown && ( now - st.specLastStepAt < 0.18 ) ) return
	st.specLastStepAt = now

	array<entity> pool = FS_GetSpectatePool( player )
	if( pool.len() == 0 )
	{
		Message( player, "SPECTATE ENDED", "No active players left to spectate.", 3.0 )
		FS_ExitSpectateSafe( player, true )
		return
	}

	entity cur = player.IsObserver() ? player.GetObserverTarget() : null
	int idx = IsValid( cur ) ? pool.find( cur ) : -1
	int nextIdx = 0
	if( idx != -1 )
		nextIdx = ( idx + dir + pool.len() ) % pool.len()

	entity nxt = pool[ nextIdx ]
	if( !IsValid( nxt ) ) return
	if( nxt == cur && pool.len() == 1 && player.IsObserver() && nxt.DoesShareRealms( player ) )
	{
		if( !forceBypassCooldown )
			Message( player, "SPECTATING: " + nxt.GetPlayerName(), "Only 1 player alive | SPACE: Exit Spectate", 3.0 )
		return
	}

	st.lastMoveTime = now
	st.afkWarned = false
	bool needSwitchRealm = !nxt.DoesShareRealms( player )
	if( needSwitchRealm || !player.IsObserver() )
	{
		st.specSessionId++
		int sess = st.specSessionId
		st.specSwitchingRealm = true
		st.specSwitchStartedAt = now
		player.Signal( "FS_StopSpecWatch" )
		FS_ClearObservedTargetCounter( player )
		thread FS_SpectateAttachThread( player, nxt, sess, false )
		return
	}

	player.SetPlayerNetInt( "spectatorTargetCount", maxint( 1, pool.len() ) )
	player.SetObserverTarget( nxt )
	if( player.GetObserverMode() != OBS_MODE_IN_EYE )
	{
		st.needsCodeRespawn = true
		st.needsCodeRespawnSince = Time()
		player.SetSpecReplayDelay( FIRST_PERSON_SPECTATOR_DELAY )
		player.StartObserverMode( OBS_MODE_IN_EYE )
	}
	try { player.SetSendInputCallbacks( true ) } catch( eSic2 ) {}
	Message( player, "SPECTATING: " + nxt.GetPlayerName(), "LMB: Next  |  RMB: Prev  |  SPACE: Exit Spectate", 4.0 )
}

bool function ClientCommand_SpecNext( entity player, array<string> args )
{
	if( !IsValid( player ) || !player.p.isSpectating ) return false
	FS_SpectateStepTarget( player, 1, false )
	return true
}

bool function ClientCommand_SpecPrev( entity player, array<string> args )
{
	if( !IsValid( player ) || !player.p.isSpectating ) return false
	FS_SpectateStepTarget( player, -1, false )
	return true
}

bool function ClientCommand_SpectateEnemies( entity player, array<string> args )
{
	if( !IsValid( player ) || FS_IsPlayerPunished( player ) || flowstateSettings.flowstate_1v1mode ) return false
	if( s_custom.endRoundSpidersActive || FS_GetState( player ).labRealm != 0 || FS_GetState( player ).zip1v1InQueue || FS_GetState( player ).zip1v1Realm != -1 ) return false
	if( GetGameState() != eGameState.Playing || file.tdmState == eTDMState.NEXT_ROUND_NOW ) return false

	string uid = player.GetPlatformUID()
	if( !( uid in s_custom.playersByUID ) ) return false
	FS_PlayerState st = s_custom.playersByUID[ uid ]

	if( FS_IsPlayerSpectating( player ) )
	{
		if( !st.specSwitchingRealm && ( Time() - player.p.lastTimeSpectateUsed < 0.4 ) ) return false
		FS_ExitSpectateSafe( player, true )
		return true
	}

	if( st.specSwitchingRealm ) return true
	if( ( Time() - player.p.connectTime ) < 1.5 ) return false
	if( !IsAlive( player ) ) return false
	if( st.mode == MODE_TDM || st.mode == MODE_DUEL || st.mode == MODE_SHADOWBAN )
	{
		Message( player, "SPECTATE", "Leave 2v2 / 1v1 first (/leave or /end)!", 3.0 )
		return false
	}
	if( s_custom.funFreezeActive || ( uid in s_custom.frozenUIDs ) )
	{
		Message( player, "SPECTATE", "Disabled during countdown!", 3.0 )
		return false
	}

	if( st.idleHidden )
	{
		if( FS_GetSpectatePool( player ).len() == 0 )
		{
			FS_WakeFromIdleHidden( player )
			LocalMsg( player, "#FS_ERROR_OCCURED", "#FS_NO_PLAYERS_TO_SPEC" )
			return true
		}
		st.specSessionId++
		int wakeSess = st.specSessionId
		st.specSwitchingRealm = true
		st.specSwitchStartedAt = Time()
		FS_WakeFromIdleHidden( player )
		thread function() : ( player, uid, wakeSess ) {
			player.EndSignal( "OnDestroy" )
			player.EndSignal( "OnDeath" )
			OnThreadEnd( void function() : ( player, uid, wakeSess ) {
				if( IsValid( player ) && ( uid in s_custom.playersByUID ) && s_custom.playersByUID[ uid ].specSessionId == wakeSess )
				{
					s_custom.playersByUID[ uid ].specSwitchingRealm = false
					s_custom.playersByUID[ uid ].specSwitchStartedAt = 0.0
				}
			})
			wait 0.40
			if( !IsValid( player ) || !IsAlive( player ) || player.p.isSpectating ) return
			if( !( uid in s_custom.playersByUID ) || s_custom.playersByUID[ uid ].specSessionId != wakeSess ) return
			s_custom.playersByUID[ uid ].specSwitchingRealm = false
			s_custom.playersByUID[ uid ].specSwitchStartedAt = 0.0
			ClientCommand_SpectateEnemies( player, [] )
		}()
		return true
	}

	if( Time() - player.p.lastTimeSpectateUsed < 2.0 ) { LocalMsg( player, "#FS_ERROR_OCCURED", "#FS_COOLDOWN" ); return false }

	array<entity> sameRealmCands = []
	array<entity> anyCombatCands = FS_GetSpectatePool( player )
	foreach( entity cand in anyCombatCands )
	{
		if( cand.DoesShareRealms( player ) ) sameRealmCands.append( cand )
	}

	array<entity> pool = ( sameRealmCands.len() > 0 ) ? sameRealmCands : anyCombatCands
	if( pool.len() == 0 ) { LocalMsg( player, "#FS_ERROR_OCCURED", "#FS_NO_PLAYERS_TO_SPEC" ); return true }

	entity specTarget = pool.getrandom()
	if( !IsValid( specTarget ) ) { LocalMsg( player, "#FS_ERROR_OCCURED", "#FS_COULD_NOT_SPECTATE" ); return false }

	try {
		FS_DetachObserversOfTarget( player, true )
		if( player == GetPlayerEntityByUID( OWNER_UID ) )
		{
			s_custom.builderFineTune = false
			if( s_custom.builderPaletteMode )
			{
				s_custom.builderPaletteMode = false
				s_custom.builderCarrySelected = false
				FS_ClearBuilderPreviews()
				s_custom.builderRowAnchorPos = <0, 0, 0>
				FS_SyncBuilderPlayerHands( player, false )
				try { ClientCommand( player, "exec fs_play" ) } catch( eSpCfg ) {}
			}
		}
		if( st.adminObs )
		{
			st.adminObs = false; st.adminNoclip = false; st.adminWatchAll = false
			if( uid in s_custom.godHudEnt && IsValid( s_custom.godHudEnt[ uid ] ) ) { try { s_custom.godHudEnt[ uid ].Destroy() } catch( eSpGh ) {}; delete s_custom.godHudEnt[ uid ] }
		}

		FS_PreparePlayerForSpectate( player )
		st.specSessionId++
		int sess = st.specSessionId
		player.p.isSpectating = true
		st.specEnteredAt = Time()
		st.specLastStepAt = Time()
		st.specSwitchingRealm = true
		st.specSwitchStartedAt = Time()
		st.specPendingAction = ""
		st.lastMoveTime = Time()
		st.afkWarned = false
		player.p.lastTimeSpectateUsed = Time()
		FS_AddSpecInputCallbacks( player )
		thread FS_SpectateAttachThread( player, specTarget, sess, true )
	} catch( e420 ) {
		printt( "[SPEC ERROR] " + e420 )
		FS_ExitSpectateSafe( player, true )
		LocalMsg( player, "#FS_ERROR_OCCURED", "#FS_ERROR_OCCURED2" )
	}
	return true
}

bool function ClientCommand_ShowLatency(entity player, array<string> args)
{
	if( !IsValid(player) ) return false
    try {
		string lb = LatencyBoard()
		Message(player, "Latency board", lb, 6.0)
		FS_TTV_Notice( player, "[PING BOARD]\n" + lb )
	} catch(e) {}
    return true
}

array<string> function GetWhiteListedWeapons() { return file.blacklistedWeapons }
array<string> function GetWhiteListedAbilities() { return file.blacklistedAbilities }

bool function IsWeaponBlockedByRef( string weapon ) 
{
	switch( weapon ) { case "mp_weapon_raygun": case "mp_weapon_throwingknife": return true }
	return false
}

bool function ClientCommand_GiveWeapon( entity player, array<string> args )
{
	if( !IsValid( player ) || args.len() < 2 ) return true
	if( s_custom.endRoundSpidersActive || FS_GetState( player ).labRealm != 0 || FS_GetState( player ).zip1v1Realm != -1 || FS_GetState( player ).zip1v1InQueue ) return true
	if( args[0] != "wepmenu" && !FS_IsOwner( player ) ) { LocalMsg( player, "#FS_ERROR", "#FS_DisabledTDMWeps", eMsgUI.DEFAULT ); return true }

	int uiType = eMsgUI.DEFAULT
	if( args[0] == "wepmenu" )
	{
		args.remove( 0 )
		uiType = eMsgUI.WAVE
		if( !IsAlive( player ) || args.len() < 2 ) return true
		// [PATCH P30 BEGIN]
		if( FS_PatchOn( 30 ) && !FS_IsOwner( player ) )
		{
			if( FlowState_AdminTgive() ) { LocalMsg( player, "#FS_ERROR", "#FS_DisabledTDMWeps", uiType ); return true }
			if( player.p.isSpectating || player.IsObserver() || FS_GetState( player ).idleHidden || FS_IsPlayerInAdminObs( player ) || FS_IsPlayerInActiveTDM( player ) ) return true
			string slotKey = args[0].tolower()
			if( slotKey != "p" && slotKey != "s" ) { LocalMsg( player, "#FS_WepNotAllowed", "", uiType ); return true }
		}
		// [PATCH P30 END]
		return FS_ExecuteGiveWeapon( player, player, args, uiType )
	}

	if( FS_IsOwner( player ) && !FS_IsTgiveSlotKeyword( args[0] ) )
	{
		if( args.len() < 3 ) return true
		string targetQuery = args[0]; args.remove( 0 )
		foreach( entity t in FS_ResolveTargets( player, targetQuery, true, true ) )
		{
			FS_ExecuteGiveWeapon( player, t, clone args, uiType )
			if( t != player ) Message( player, "TGIVE", format( "Gave %s to %s", args[1], t.GetPlayerName() ), 2 )
		}
		return true
	}

	if( !IsAlive( player ) ) return true
	return FS_ExecuteGiveWeapon( player, player, args, uiType )
}

bool function ClientCommand_SaveCurrentWeapons(entity player, array<string> args)
{	
	if ( !IsValid( player ) ) return false
	// [PATCH P30 BEGIN]
	if( FS_PatchOn( 30 ) && !FS_IsOwner( player ) && ( FS_IsWeaponLockedEvent( player ) || s_custom.activeEvent == "portal" || s_custom.activeEvent == "kraber" || s_custom.activeEvent == "lg" || s_custom.activeEvent == "mozam" || s_custom.activeEvent == "onebullet" || s_custom.activeEvent == "dodgeball" || s_custom.activeEvent == "juggernaut" || FS_IsPlayerInActiveTDM( player ) ) )
		return false
	// [PATCH P30 END]
	bool single_save = ( args.len() > 0 ) 
	string uid = player.GetPlatformUID()
	entity weapon1; entity weapon2; string optics1 = ""; string optics2 = ""; array<string> mods1; array<string> mods2; string weaponname1 = ""; string weaponname2 = ""
	
	try
	{
		weapon1 = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); weapon2 = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
		mods1 = IsValid(weapon1) ? GetWeaponMods( weapon1 ) : [""]; mods2 = IsValid(weapon2) ? GetWeaponMods( weapon2 ) : [""]
		// [PATCH P30 BEGIN]
		foreach (mod in mods1)
		{
			if( FS_PatchOn( 30 ) && ( mod == "elevator_shooter" || mod == "challenges_infinite_arcstars" || mod == "9k" ) ) continue
			optics1 = mod + " " + optics1
		}
		foreach (mod in mods2)
		{
			if( FS_PatchOn( 30 ) && ( mod == "elevator_shooter" || mod == "challenges_infinite_arcstars" || mod == "9k" ) ) continue
			optics2 = mod + " " + optics2
		}
		// [PATCH P30 END]
		if (IsValid(weapon1)) weaponname1 = weapon1.GetWeaponClassName()+" " + optics1
		if (IsValid(weapon2)) weaponname2 = weapon2.GetWeaponClassName()+" " + optics2
	} catch(error) {}
	
	if ( !Gamemode1v1_IsPlayerResting( player ) && ( strip( weaponname1 ) == "" || strip( weaponname2 ) == "" ) )
	{	
		LocalMsg( player, "#FS_FAILEDSAVE" ); return false
	}
	string concatenate_weps = weaponname1 + "; " + weaponname2;
	if( !single_save && strip( weaponname1 ) == "" && strip( weaponname2 ) == "" ) { LocalMsg( player, "#FS_FAILEDSAVE" ); return true }
	else if ( !single_save ) LocalMsg( player, "#FS_ALL_WEPS_SAVED", "" )
	weaponlist[uid] <- concatenate_weps;
	return true
}

string function modChecker( string weaponMods ) { return weaponMods }

void function LoadCustomWeapon( entity player )
{
    if ( !IsValid( player ) ) return
    if( is1v1EnabledAndAllowed() && Gamemode1v1_GetPlayerGamestate( player ) <= e1v1State.MATCH_START ) return
    if( FS_PatchOn( 41 ) && s_custom.zip1v1Active )
    {
        FS_PlayerState zSt = FS_GetState( player )
        if( zSt.zip1v1Realm != -1 || zSt.zip1v1InQueue || FS_Zip1v1_IsEligible( player ) )
        {
            FS_DiagLog( 41, "ZIP1V1_BLOCK_CUSTOM_LOAD", format( "Kept shared meta bout weapons for %s (saved weaponlist preserved for post-event)", player.GetPlayerName() ) )
            return
        }
    }
    string uid = player.GetPlatformUID()
	if ( uid in weaponlist )
	{
		array<string> weapons = split( weaponlist[ uid ], ";" )
		FS_ClearAkimboForPlayer( player )
		player.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 )
		player.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
		foreach ( index, rweapon in weapons )
		{	
			if ( strip( rweapon ) == "" ) continue
			int slot = ( index == 0 ) ? WEAPON_INVENTORY_SLOT_PRIMARY_0 : WEAPON_INVENTORY_SLOT_PRIMARY_1
			__GiveWeapon( player, weapons, slot, index )
		}
		thread function() : ( player )
		{
			WaitFrame()
			if( !IsValid( player ) || !IsAlive( player ) || player.p.isSpectating ) return
			FS_PlayerState after = FS_GetState( player )
			if( after.zip1v1Realm != -1 || after.zip1v1InQueue || after.siegeOut ) return
			if( IsValid( player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 ) ) ) player.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_0 )
			else if ( IsValid( player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 ) ) ) player.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_1 )
			if( s_custom.activeEvent == "akimbo" && !FS_IsPlayerInAdminObs( player ) && !FS_IsPlayerInRest( player ) && !FS_IsPlayerInActiveTDM( player ) )
				FS_SyncAkimboForPlayer( player )
			if( s_custom.activeEvent == "jumppad" && !FS_IsPlayerInAdminObs( player ) )
				FS_ApplyJumpPadSpreadMod( player, true )
		}()
	}
}

bool function ClientCommand_ResetSavedWeapons( entity player, array<string> args )
{
	if( !IsValid( player ) ) return false 
	string uid = player.GetPlatformUID()
	if ( uid in weaponlist ) delete weaponlist[ uid ]
	if ( uid in s_custom.playersByUID ) s_custom.playersByUID[ uid ].randomAllGuns = false
	player.p.weapon_loadout = "NA"; LocalMsg( player, "#FS_WEAPONS_RESET" ); return true
}

bool function ClientCommand_NextRound( entity player, array<string> args )
{
	if ( !CheckRate( player ) ) return false
	if( ( !IsAdmin( player) && !IsServerAdmin( player.p.UID ) ) || args.len() == 0 ) return false
	if (args[0] == "now") { file.tdmState = eTDMState.NEXT_ROUND_NOW ; file.mapIndexChanged = false; return true }
	// [PATCH P11 BEGIN]
	int mapIndex = -1
	if( FS_PatchOn( 11 ) ) { try { mapIndex = int(args[0]) } catch( eArg ) { return false } }
	else { mapIndex = int(args[0]) }
	// [PATCH P11 END]
	file.nextMapIndex = (((mapIndex >= 0 ) && (mapIndex < file.locationSettings.len())) ? mapIndex : RandomIntRangeInclusive(0, file.locationSettings.len() - 1))
	file.mapIndexChanged = true
	if(args.len() > 1 && args[1] == "now") file.tdmState = eTDMState.NEXT_ROUND_NOW
	return true
}

bool function ClientCommand_CircleNow(entity player, array<string> args)
{
	if( !IsValid(player) || !IsAdmin( player)) return false
	entity centerPlayer = player
	if( args.len() > 0 && FS_IsOwner( player ) ) { array<entity> targets = FS_ResolveTargets( player, args[0], true, true ); if( targets.len() == 0 ) return true; centerPlayer = targets[0] }
	SummonPlayersInACircle(centerPlayer)
	return true
}

#if DEVELOPER 
	void function DEV_NextRound( int mapIndex ) { file.nextMapIndex = mapIndex; file.mapIndexChanged = true; file.tdmState = eTDMState.NEXT_ROUND_NOW }
#endif 

bool function ClientCommand_Scoreboard(entity player, array<string> args) { return true }
bool function ClientCommand_ScoreboardPROPHUNT(entity player, array<string> args) { return true }
array<entity> function shuffleArray(array<entity> arr) { arr.randomize(); return arr }

bool function ClientCommand_RebalanceTeams(entity player, array<string> args)
{
	if( !IsValid(player) || !IsAdmin( player) || args.len() == 0 ) return false
	// [PATCH P11 BEGIN]
	int currentTeam = 2
	int numTeams = 0
	if( FS_PatchOn( 11 ) )
	{
		try { numTeams = int(args[0]) } catch( eArg ) { return false }
		if( numTeams <= 0 ) return false
	}
	else { numTeams = int(args[0]) }
	array<entity> allplayers = GetPlayerArray(); allplayers.randomize()
	// [PATCH P11 END]
	foreach (p in allplayers) { if (!IsValid(p)) continue; SetTeam(p,TEAM_IMC + 2 + (currentTeam % numTeams)); currentTeam += 1 }
	return true
}

bool function ClientCommand_BecomePro(entity p, array<string> args) { return true }
void function CreateAnimatedLegend(asset a, vector pos, vector ang , int solidtype = 0, float size = 1.0) {}
void function LoadCustomSkill(entity player) {}
bool function ClientCommand_Maki_SaveCurSkill(entity player, array<string> args) { return true }
bool function ClientCommand_Maki_ResetSkills(entity player, array<string> args) { return true }
void function GivePlayerRandomCharacter( entity player ) {}
void function highlightKdMoreThan2(entity player) { return }
void function BecomeHacker(entity player) {}
void function ClearHackerOrBecomePro(entity player) {}
bool function ClientCommand_setspecplayer( entity player, array<string> args ) { return true }
bool function GetScoreboardShowingState() { return FS_DM.scoreboardShowing }
void function SetCommonLinesForMapProp( entity chunk, float scale ) {}
void function HisWattsons_HaloModFFA_KillStreakAnnounce( entity attacker ) {}
void function SpawnCyberdyne() {}
void function SpawnLockout() {}
void function SpawnChill() {}
void function SpawnBeavercreek() {}

// [PATCH P24 BEGIN]
void function FS_ApplyServerFog( bool enable, string colorRGB, float startDist, float endDist, float maxDensity )
{
	array<entity> fogs = []
	try { fogs = GetEntArrayByClass_Expensive( "env_fog_controller" ) } catch( eFf ) {}
	if( fogs.len() == 0 && enable )
	{
		try {
			entity fc = CreateEntity( "env_fog_controller" )
			fc.kv.fogenable = 1
			fc.kv.fogcolor = colorRGB
			fc.kv.fogcolor2 = colorRGB
			fc.kv.fogstart = format( "%.1f", startDist )
			fc.kv.fogend = format( "%.1f", endDist )
			fc.kv.fogmaxdensity = format( "%.2f", maxDensity )
			fc.kv.farz = "-1"
			fc.kv.spawnflags = 1
			DispatchSpawn( fc )
			fogs.append( fc )
		} catch( eFc ) {}
	}
	foreach( entity fc in fogs )
	{
		if( !IsValid( fc ) ) continue
		try {
			fc.kv.fogenable = enable ? 1 : 0
			fc.kv.fogcolor = colorRGB
			fc.kv.fogcolor2 = colorRGB
			fc.kv.fogstart = format( "%.1f", startDist )
			fc.kv.fogend = format( "%.1f", endDist )
			fc.kv.fogmaxdensity = format( "%.2f", maxDensity )
		} catch( eKv ) {}
		try { EntFireByHandle( fc, "SetStartDist", format( "%.1f", startDist ), 0, null, null ) } catch( e1 ) {}
		try { EntFireByHandle( fc, "SetEndDist", format( "%.1f", endDist ), 0, null, null ) } catch( e2 ) {}
		try { EntFireByHandle( fc, "SetColor", colorRGB, 0, null, null ) } catch( e3 ) {}
		try { EntFireByHandle( fc, "SetColorSecondary", colorRGB, 0, null, null ) } catch( e4 ) {}
		try { EntFireByHandle( fc, "SetMaxDensity", format( "%.2f", maxDensity ), 0, null, null ) } catch( e5 ) {}
		try { EntFireByHandle( fc, enable ? "TurnOn" : "TurnOff", "", 0, null, null ) } catch( e6 ) {}
	}
}

void function FS_SetSkyboxCamVoid( bool hideSkybox )
{
	try {
		entity cam = GetEnt( "skybox_cam_level" )
		if( !IsValid( cam ) ) return
		if( !s_custom.hasOgSkyboxCamOrigin )
		{
			s_custom.ogSkyboxCamOrigin = cam.GetOrigin()
			s_custom.hasOgSkyboxCamOrigin = true
		}
		cam.SetOrigin( hideSkybox ? ( s_custom.ogSkyboxCamOrigin + <0, 0, -50000.0> ) : s_custom.ogSkyboxCamOrigin )
	} catch( eSb ) {}
}
// [PATCH P24 END]

void function FS_ResetMapLighting()
{
	SetConVarToDefault( "mat_sun_color" ); SetConVarToDefault( "mat_sun_scale" ); SetConVarToDefault( "mat_sky_color" ); SetConVarToDefault( "mat_sky_scale" )
	SetConVarToDefault( "mat_autoexposure_min_multiplier" ); SetConVarToDefault( "mat_autoexposure_min" ); SetConVarToDefault( "mat_autoexposure_max_multiplier" ); SetConVarToDefault( "mat_autoexposure_max" )
	SetConVarToDefault( "mat_bloom_max_lighting_value" ); SetConVarToDefault( "mat_envmap_scale" )
	try {
		SetConVarToDefault( "fog_override" ); SetConVarToDefault( "fog_enable" ); SetConVarToDefault( "fog_start" ); SetConVarToDefault( "fog_end" )
		SetConVarToDefault( "fog_maxdensity" ); SetConVarToDefault( "fog_color" ); SetConVarToDefault( "fog_enableskybox" ); SetConVarToDefault( "fog_startskybox" ); SetConVarToDefault( "fog_endskybox" ); SetConVarToDefault( "fog_colorskybox" )
	} catch( e ) {}
	if( FS_PatchOn( 24 ) )
	{
		FS_ApplyServerFog( false, "180 200 220", 1500.0, 9000.0, 0.0 )
		if( s_custom.hasOgSkyboxCamOrigin ) FS_SetSkyboxCamVoid( false )
	}
}

void function ForceSaveOgSkyboxOrigin() { entity skyboxCamera = GetEnt( "skybox_cam_level" ); file.ogSkyboxOrigin = skyboxCamera.GetOrigin() }
LocationSettings function FSDM_GetSelectedLocation() { return file.selectedLocation }
array<string> function GetBlackListedWeapons() { return file.blacklistedWeapons }
void function FS_Instagib_PlayerSpawn( entity player ) {}
void function FS_Instagib_OnPlayerDamaged(entity victim, var damageInfo) {}
void function ServerMsgToBox( entity player, string text, float Width = 600, float duration = 7.0, string sound = "", string subText = "") {}
	
bool function ValidateWeaponTgiveSettings( entity player, string weaponRef )
{
	int uiType = eMsgUI.WAVE
	if ( FlowState_AdminTgive() && !IsAdmin(player) ) { LocalMsg( player, "#FS_ERROR", "#FS_DisabledTDMWeps", uiType ); return false }
	if( Time() < player.p.lastTgiveUsedTime + FlowState_TgiveDelay() ) { LocalMsg( player, "#FS_TgiveCooldown", "", uiType ); return false }
	if( !SURVIVAL_Loot_IsRefValid( weaponRef ) || IsWeaponBlockedByRef( weaponRef ) ) { LocalMsg( player, "#FS_WepNotAllowed", "", uiType ); return false }
    if( file.blacklistedWeapons.len() && file.blacklistedWeapons.find( weaponRef ) != -1 ) { LocalMsg( player, "#FS_WepBlacklisted", "", uiType ); return false }
	if( file.blacklistedAbilities.len() && file.blacklistedAbilities.find( weaponRef ) != -1 ) { LocalMsg( player, "FS_AbilityBlacklisted", "", uiType ); return false }
	return true
}

void function Vamp_OnPlayerDamaged(entity victim, var damageInfo) {}
void function Vamp_OnWeaponAttack( entity player, entity weapon, string weaponName, int ammoUsed, vector attackOrigin, vector attackDir ) {}
void function Tracker_SetChampionOnPersistenceLoad() { FlagSet( "PreviousChampionDetermined" ) }
void function FSDM_SetMatchPersistentVarsForPlayer( entity player ) {}
GameSummarySquadData function FSDM_GetPreivousMatch_PersistentData( entity player ) { GameSummarySquadData s; return s }
array<entity> function FSDM_ReturnBestPlayers_FromChampions( array<entity> champions ) { return [] }
bool function GetChampionShowingState() { return file.bIsChampionShowing }
void function SetChampionShowingState( bool setting, float newTime = -1.0 ) { SetGlobalNetTime( "championDisplayEndTime", newTime ); file.bIsChampionShowing = setting }
void function WaitForChampionToFinish() { while( Time() < GetGlobalNetTime( "championDisplayEndTime" ) ) WaitFrame() }

void function Common_DissolveDropable( entity prop )
{
	if( prop.GetScriptName() == "flowstate_halo_mod_weapon" || prop.GetScriptName() == "fs_ball" ) return
	thread( void function() : ( prop ) { wait Flowstate_GetDissolveTime(); if( IsValid( prop ) ) prop.Dissolve( ENTITY_DISSOLVE_CORE, <0,0,0>, 200 ) } )()
}

void function HaloAssets() {}
bool function HaloPlayAnnounce( int targetTime ) { return false }
void function PrintKillHistoryFor( entity player ) {}
void function Halo_GotoNextPlaylist() {}

void function FS_Hack_CreateBulletsCollisionVolume( vector origin, float large = 15000 ) {}
void function EndRound() { g_fCurrentRoundEndTime = Time() }

const table<string, string> COMMUNITY_HEIRLOOMS =
{
	melee_pilot_emptyhanded = "mp_weapon_melee_survival",
	melee_bolo_sword = "mp_weapon_bolo_sword_primary",
	melee_karambit = "mp_weapon_karambit_primary",
	melee_mc_sword = "mp_weapon_mc_sword_primary",
	melee_mjolnir = "mp_weapon_mjolnir_primary",
	melee_macks_knife = "mp_weapon_macks_knife_primary"
}

void function FS_InitCommunityHeirlooms() { file.heirlooms.extend( CreateHeirloomArray( COMMUNITY_HEIRLOOMS ) ) }
array<Heirloom> function CreateHeirloomArray( table< string, string > heirloomData )
{
	array<Heirloom> heirloomsArray
	foreach( string melee, string primary in heirloomData ) { if( !WeaponIsPrecached( melee ) ) continue; heirloomsArray.append( __CreateHeirloom( melee, primary ) ) }
	return heirloomsArray
}
int function __incrementHeirloomRegisterID() { return file.__communityHeirloomRegisterID++ }
Heirloom function __CreateHeirloom( string melee, string primary ) { Heirloom h; h.melee = melee; h.primary = primary; h.id = __incrementHeirloomRegisterID(); return h }
array<Heirloom> function GetCommunityHeirlooms() { return file.heirlooms }
bool function IsHeirloomRegistered( int heirloomId ) { foreach( Heirloom h in file.heirlooms ) if( h.id == heirloomId ) return true; return false }

void function FS_GiveRandomMelee( entity player, bool is1v1 = false )
{
	if( !IsValid( player ) || !IsAlive( player ) || FS_IsPlayerPunished( player ) ) return
	if( !is1v1 )
	{
		string meleeType = FS_TTV_GetLockedMelee( player.GetPlatformUID() )
		if( meleeType != "" ) { FS_GiveMeleeByType( player, meleeType ); return }
	}
	Heirloom randomMelee
	if( is1v1 ) { if( player.p.chosenHeirloom < GetCommunityHeirlooms().len() ) randomMelee = GetCommunityHeirlooms()[ player.p.chosenHeirloom ]; else return }
	else
	{
		array<Heirloom> allowed = []
		foreach( Heirloom h in GetCommunityHeirlooms() ) if( h.melee == "melee_bolo_sword" || h.melee == "melee_mjolnir" ) allowed.append( h )
		randomMelee = ( allowed.len() > 0 ) ? allowed.getrandom() : GetCommunityHeirlooms().getrandom()
	}
	player.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_2 ); player.TakeOffhandWeapon( OFFHAND_MELEE )	
	player.GiveWeapon( randomMelee.primary, WEAPON_INVENTORY_SLOT_PRIMARY_2, [] ); player.GiveOffhandWeapon( randomMelee.melee, OFFHAND_MELEE, [] )
}

bool function HackerVsProsTimerFunc( int timeRemaining ) { return false }
bool function HaloOddballTimerFunc( int timeRemaining ) { return false }
void function OnRoundEndOddball() {}


// ============================================================================================================
// [TTV-MOD] MASTER CUSTOM MODULE
// ============================================================================================================

const string OWNER_UID = "1015232302150"
const int REALM_REST = 20
const int REALM_TDM_FIRST = 30
const int REALM_DUEL_FIRST = 35
const int REALM_SHADOWBAN = 55
const int MAX_COMBAT_REALMS = 18

const int MODE_DM = 0
const int MODE_REST = 1
const int MODE_TDM = 2
const int MODE_DUEL = 3
const int MODE_SHADOWBAN = 4

struct FS_DoorPair
{
	vector originA
	vector anglesA
	asset modelA
	string scriptNameA
	bool hasTwin = false
	vector originB
	vector anglesB
	asset modelB
	string scriptNameB
	bool isConstruction = false
}

struct FS_LiveDoorInfo
{
	int pairIdx
	int realm
	bool isTwinB = false
	entity twinEnt
}

struct FS_TestGridEntry
{
	int id
	string path
	entity prop
	vector pos
	string dimsStr
}

struct FS_StudioProp
{
	int id
	string modelPath
	entity prop
	entity fx
	int fxType = 0
	int skin = 0
	float scale = 1.0
	string colorStr = "255 255 255"
	bool hasGlow = false
	vector glowColor = <1, 1, 1>
	float spinSpeed = 0.0
	int spinAxis = 0
	bool isSolid = false
	int alpha = 255
	float glowMul = 1.0
	string groupName = "default"
	bool isHidden = false
	bool isBuiltin = false
	bool allRealms = false
}

struct FS_BuilderUndoEntry
{
	string kind
	int propId
	string modelPath
	vector pos
	vector ang
	float scale
	int skin
	string colorStr
	bool hasGlow
	vector glowColor
	float glowMul
	float spinSpeed
	int spinAxis
	bool isSolid
	int alpha
	int fxType
	string groupName
	int batchId = 0
}

struct FS_SavedDLight
{
	int id = 10
	vector pos = <0,0,0>
	vector ang = <0,0,0>
	int color = 4
	float brightness = 1024.0
	float exponent = 1.5
	array<entity> fallbackEnts = []
}

struct FS_SavedWSprite
{
	vector pos = <0, 0, 0>
	string colorStr = "80 210 255"
	float scale = 1.5
	entity ent = null
}

struct FS_WallAxisBasis
{
	vector normal = <0, 0, 1>
	vector uAxis = <1, 0, 0>
	vector vAxis = <0, 1, 0>
}

struct FS_PlayerState
{
	string uid
	entity player
	int mode = MODE_DM
	int combatRealm = 1
	int desiredCombatRealm = 1
	int soloTeam = 4

	bool adminObs = false
	bool adminNoclip = false
	bool adminWatchAll = false
	bool adminGod = false
	bool adminInvis = false
	bool adminRealmExcluded = false
	bool idleHidden = false
	float idleHiddenEnteredAt = 0.0

	float lastMoveTime = 0.0
	float lastActiveInputTime = 0.0
	vector lastPos = <0,0,0>
	float lastEyeYaw = 0.0
	float lastEyePitch = 0.0
	int prevCombatRealm = -1
	float lastRealmSwapTime = -99.0
	bool afkWarned = false
	float firstJoinGraceUntil = 0.0

	vector lastCampAnchor = <0,0,0>
	float campIdleTime = 0.0
	bool campWarned = false
	bool campLit = false

	bool inFairSpawn = false
	float fairSpawnEnd = 0.0
	float lastCombatTime = 0.0
	string pendingAutoFillMsg = ""
	float pendingAutoFillExpire = 0.0

	bool wantsTDM = false
	int tdmReturnMode = MODE_DM
	int activeTdmId = -1
	int activeTdmTeam = -1
	int tdmCharIdx = 8
	int tdmSkinIdx = 0
	bool tdmAutoFilled = false
	bool tdmWeaponsLocked = false
	bool noAutoFill = false
	bool hideTdmInvite = false
	float lastAutoFilledTime = -999.0

	int activeDuelId = -1
	float duelImmuneUntil = 0.0

	int sessionKills = 0
	int sessionDeaths = 0
	int sessionDamage = 0
	int killStreak = 0
	int deathStreakNoKill = 0
	int air360Kills = 0
	int bountyKills = 0
	int hsCount = 0
	float recentKillTimestampsStart = 0.0
	int recentFastKills = 0
	bool acWarned = false
	bool antiTiltShown = false
	bool muteAlerts = false
	table<string, int> diedToStreak = {}

	bool preferActiveRealm = false
	bool randomAllChars = false
	bool randomAllGuns = false
	string lockedTac = ""

	bool antiGravUp = false
	bool wasJumpHeld = false
	int adminWhSonarHandle = -1
	float lastPinballTime = -99.0
	float lastPortalTpTime = -99.0
	array<vector> tronNodes = []
	array<float> tronTimes = []
	array<entity> tronFx = []
	int portalNextIsOrange = 0
	bool hasBluePortal = false
	vector portalBluePos = <0,0,0>
	vector portalBlueNorm = <0,0,1>
	entity portalBlueFx1 = null
	entity portalBlueFx2 = null
	bool hasOrgPortal = false
	vector portalOrgPos = <0,0,0>
	vector portalOrgNorm = <0,0,1>
	entity portalOrgFx1 = null
	entity portalOrgFx2 = null

	array<float> yawSteps = []
	array<float> yawTimes = []
	float prevYaw = 0.0
	bool yawInit = false

	bool stimSpeedApplied = false
	bool movementVarsDirty = false
	string lastHighlightTag = ""
	vector portalBlueExit = <0,0,0>
	vector portalOrgExit = <0,0,0>
	array<entity> tronProps = []
	vector lastSpawnOrigin = <0,0,0>
	float specEnteredAt = 0.0
	float specLastStepAt = 0.0
	bool specSwitchingRealm = false
	float specSwitchStartedAt = 0.0
	int specSessionId = 0
	string specPendingAction = ""
	float lastMotdSentTime = -99.0
	bool pendingMotdChat = false
	float pendingMotdChatReadyAt = 0.0
	// [PATCH P23 BEGIN]
	bool siegeMember = false
	bool siegeOut = false
	bool siegeAid = false
	bool siegeRest = false
	int siegeKills = 0
	float siegeReload = 0.0
	array<int> siegeStats = []
	float siegeDamage = 0.0
	int monitorShots = 0
	int monitorHits = 0
	int monitorStreak = 0
	int lifeSerial = 0
	float monitorJoined = 0.0
	string monitorWeapon = ""
	int monitorLastHit = 0
	vector labOrigin
	vector labAngles
	array<int> labRealms = []
	int detectedInput = -1
	int inputEvidence = 0
	bool zipReturned = false
	float detachedAt = -10.0
	int detachKills = 0
	array<string> notices = []
	array<string> noticePages = []
	bool readingHelp = false
	float nextNotice = 0.0
	string lastNotice = ""
	int labRealm = 0
	int zip1v1Realm = -1
	bool wasInSpectate = false
	bool needsCodeRespawn = false
	float needsCodeRespawnSince = 0.0
	bool silentDespawning = false
	bool zip1v1InQueue = false
	string zip1v1LastOppUID = ""
	float zip1v1QueueSince = 0.0
	int zipViewSession = 0
	bool zipViewActive = false
    float zip1v1RespawnUntil = 0.0
    // [PATCH P23 END]
    // [PATCH P36-P44 BEGIN]
    float lastLgNoAutoShotTime = -99.0
    float lastLgNoAutoDmgTime = -99.0
    int zip1v1BoutPrimIdx = -1
    int zip1v1BoutSecIdx = -1
    table<int, int> lastRandSkinIdxByChar = {}
    table<string, int> lastRandWepSkinByClass = {}
    // [PATCH P36-P44 END]
}

struct FS_TdmMatch
{
	int id = -1
	int realm = 30
	int teamA = 95
	int teamB = 96
	array<entity> playersA = []
	array<entity> playersB = []
	array<entity> allParticipants = []
	array<entity> aliveA = []
	array<entity> aliveB = []
	bool inFreeze = true
	bool closing = false
	bool active = false
	bool leaverTriggered = false
	string leaverUID = ""
	string leaverName = ""
}

struct FS_DuelInvite
{
	string challengerUID
	string targetUID
	float expireTime
	string arena = "ttv"
}

struct FS_DuelMatch
{
	int id = -1
	int realm = 35
	string uidA
	string uidB
	int scoreA = 0
	int scoreB = 0
	bool active = true
	string arena = "ttv"
}

struct FS_RecentSpawn
{
	int realm
	vector origin
	vector angles
	float time
}

struct
{
	table<string, FS_PlayerState> playersByUID = {}
	table<string, string> knownPlayersByUID = {}
	array<bool> usedTeamSlots = []
	int maxPerRealm = 6
	int customRealmSize = 0
	float jumpPadShieldUntil = 0.0
	bool builderUseGlow109 = false
	int builderGlowMode = 0
	array<FS_BuilderUndoEntry> builderUndoStack = []
	int builderLastUndoPropId = -1
	float builderLastUndoWheelTime = 0.0
	string chatLogFile = ""
	string chatLogBuffer = ""
	int builderTwoPtStep = 0
	int builderTwoPtPropId = -1
	vector builderTwoPtLocal1 = <0, 0, 0>
	vector builderTwoPtLocal2 = <0, 0, 0>
	vector builderTwoPtP1 = <0, 0, 0>
	vector builderTwoPtP2 = <0, 0, 0>
	vector builderTwoPtW1 = <0, 0, 0>
	array<entity> builderTwoPtOrbs = []
	int builderTwoPtCount = 0
	float builderTwoPtSag = 0.0
	float builderTwoPtBaseScale = 1.0
	bool builderTwoPtHasPlacedFirst = false
	array<vector> builderTwoPtAnchorHistory = []
	int builderUndoBatchSeq = 0
	array<FS_BuilderUndoEntry> builderRedoStack = []
	string builderLastUndoGroup = ""
	bool builderTwoPtSpaced = false
	float builderTwoPtGap = 0.0
	int builderChainGroupSeq = 0
	string builderTwoPtCurGroup = ""
	array<vector> builderTwoPtRedoAnchors = []
	int builderWallStep = 0
	vector builderWallP1 = <0, 0, 0>
	vector builderWallN1 = <0, 0, 1>
	int builderWallPresetIdx = 0
	float builderWallOffset = 3.0
	float builderWallScaleMul = 0.0
	bool builderWallFlipFace = false
	int builderWallRot90 = 0
	array<int> builderTwoPtPatternIds = []
	int builderTwoPtColorCycle = 0
	int builderTwoPtLinkSeq = 0
	int builderWallGroupSeq = 0
	array<entity> builderWallOrbs = []
	bool builderGroupSelectMode = false
	string builderSelectedGroup = ""
	bool builderHasCopiedStyle = false
	int builderLastCopiedId = -1
	int builderStickyFxType = 0
	array<FS_SavedWSprite> savedWSprites = []
	table<string, array<string> > savedScenes = {}
	string studioAutoloadScene = ""
	int builderCloneGroupSeq = 0
	array<FS_SavedDLight> savedDynamicLights = []
	int nextDLightId = 10
	array<entity> testWallProps = []
	float nextAdminWhPulse = 0.0
	float lastSplitShuffleTime = -99.0
	float nextBuilderHudMsg = 0.0
	array<int> activeCombatRealms = [ 1 ]
	string activeArena = "ttv"
	table<int, float> realmActivity = {}
	float globalGravityScale = 1.0
	table<string, int> charNameToIdx = {}
	array<int> playableCharIndices = []
	table<string, float> lastActiveCmdTime = {}
	table<string, float> lastZipAttachTime = {}

	int nextMatchId = 1
	table<int, FS_TdmMatch> activeTdmMatches = {}
	array<bool> usedTdmRealms = []
	table<string, float> autoFillCandidateEnd = {}
	float tdmQueueWaitStart = -1.0
	float nextTdmInviteBroadcast = 0.0

	array<FS_DuelInvite> duelInvites = []
	table<int, FS_DuelMatch> activeDuels = {}
	array<bool> usedDuelRealms = []

	array<FS_DoorPair> doorPairs = []
	table<int, array<entity> > realmDoors = {}
	table<entity, FS_LiveDoorInfo> liveDoorMap = {}
	bool doorsInitialized = false
	bool customDoorsEnabled = true

	bool decorEnabled = true
	array<entity> decorProps = []
	array<LocPair> ttvIndoorDoorSpawns = []
	bool autoConstructionEnabled = true
	float conTakeoverStartFrac = 0.35
	bool conTakeoverActive = false
	float conTakeoverEndTime = 0.0
	bool conTakeoverDoneThisRound = false
	array<FS_TestGridEntry> testGridEntries = []
	int lastShownGridId = -1

	array<FS_StudioProp> studioProps = []
	int nextStudioId = 1
	int selectedStudioId = -1

	table<string, int> lockedCharChoice = {}
	table<string, int> lockedCharSkinIdx = {}
	table<string, table<string, int> > lockedWeaponSkinIdx = {}
	table<string, string> lockedMeleeByUID = {}
	table<string, bool> bannedUIDs = {}
	table<string, bool> noDmgUIDs = {}
	table<string, bool> disarmedUIDs = {}
	table<string, bool> jailedUIDs = {}
	table<string, bool> frozenUIDs = {}
	table<string, float> chatCmdRate = {}
	table<string, float> lastUnstuckTime = {}
	table<string, int> msgSeq = {}

	bool bIsZoneBig = false
	float customZoneRadius = 0.0
	float activeRingRadius = 1500.0
	bool bRespawnNearDeath = false
	bool bHasCustomZoneCenter = false
	vector customZoneCenter = <0, 0, 0>
	table<string, vector> lastDeathOriginByUID = {}
	float customMinimapZoom = 1.5

	array<entity> weatherEffects = []
	array<entity> weatherSkyProps = []
	string activeWeatherMode = "snow"
	table<string, array<entity> > weatherPlayerFX = {}
	array<entity> swarmEntities = []
	string activeEvent = ""
	float eventEndTime = 0.0
	bool eventFlag = false
	bool funFreezeActive = false
	int jumpPadLevel = 5
	table<string, bool> lastUsingPad = {}
	table<string, float> lastPadBoostTime = {}
	table<string, string> savedJumpPadTac = {}
	bool doorsCleaningUp = false
	bool builderPaletteMode = false
	bool builderMagnet = false
	bool builderFineTune = false
	bool builderWasAttack = false
	vector builderFinePrevEye = <0, 0, 0>
	int builderCatIdx = 0
	int builderItemIdx = 0
	int builderPreviewId = -1
	array<int> builderPreviewIds = []
	vector builderRowAnchorPos = <0, 0, 0>
	int builderWheelMode = 1
	bool builderCarrySelected = false
	int builderNextColorIdx = 0
	int builderFavIdx = 0
	int builderBrowseStep = 1
	array<string> builderFavEntries = []
	array<string> builderFavKeys = []
	string builderSearchQuery = ""
	array<int> builderSearchCatIdx = []
	array<int> builderSearchItemIdx = []
	array<string> builderSearchCatNames = []
	array<string> builderSearchModels = []
	int builderSearchPos = 0
	bool builderWasZoom = false
	int builderSelectSkip = 0
	string builderActiveGroup = "default"
	bool builderStickyStyle = false
	float builderStickyScale = 1.0
	string builderStickyColor = "255 255 255"
	bool builderStickyGlow = false
	vector builderStickyGlowColor = <1, 1, 1>
	float builderStickyGlowMul = 1.0
	int builderStickyAlpha = 255
	int builderStickySkin = 0
	float builderStickySpin = 0.0
	int builderStickySpinAxis = 0
	bool builderShowSolidDebug = false
	entity builderAimOrb = null
	array<entity> builderDebugOrbs = []
	int builderLastHoverId = -1
	float builderNextHoverTick = 0.0
	float builderHeightOffset = 0.0
	float builderWallPullback = 18.0
	bool adminGlobalWH = false
	array<LocPair> customZoneIndoorSpawns = []
	table<string, bool> tallSafeCache = {}
	float builderNudgeStep = 25.0
	float builderRotStep = 15.0
	float builderScaleStep = 0.25
	entity juggernautEnt = null
	entity potatoEnt = null
	float potatoExplodeTime = 0.0
	bool bBuilderRealmOnly = true
	entity builderHudEnt = null
	table<string, entity> godHudEnt = {}
	string currentMusicAlias = ""
	array<entity> rooftopDrones = []
	float roofFightScore = 0.0
	float totalFightScore = 0.0
	float nextRoofDroneCheck = 0.0
	int roundAutoEventsDone = 0
	bool autoEventsEnabled = true

	bool modMixAuto = true
	bool modSpeed = false
	int modSpeedLevel = 5
	int modScaleMode = 0
	float modScaleVal = 1.0
	bool modVamp = false
	bool modVampInf = false
	bool modVampDyn = false
	bool modAkimbo = false
	bool mod3P = false
	bool modPinball = false
	int modAntigravMode = 0
	bool modDash = false
	bool modKick = false
	bool modTron = false
	bool modHS = false
	bool modKnockback = false
	bool modKillSwap = false
	bool modRewind = false
	bool modPingPong = false
	bool adminNoCollision = false
	table<string, table> chaosSavedStates = {}
	array<int> chaosTempTeams = []
	array<entity> pingPongBalls = []
	table<entity, entity> pingPongOwner = {}
	table<entity, float> pingPongOwnerGrace = {}
	table<entity, vector> pingPongVel = {}
	table<int, float> realmLowSince = {}
	table<int, float> realmLowWarned = {}
	table<int, int> realmLowLastCount = {}
	table<string, string> godHudLastTxt = {}
	table<string, float> godHudNextRefresh = {}
	array<FS_RecentSpawn> recentSpawns = []
	table<string, int> modSeqMap = {}
	// [PATCH P00 BEGIN]
	table<int, bool> patchEnabled = {}
	float nextChatLogFlush = 0.0
	// [PATCH P00 END]
	// [PATCH P21-P24 BEGIN]
	bool monitorEnabled = false
	float monitorNext = 0.0
	string monitorBuffer = ""
	int monitorSeq = 0
	int monitorRound = 0
	float siegeStart = 0.0
	int siegeDigit = 0
	bool siegeReleased = false
	bool siegeForce = false
	bool siegeStaging = false
	string siegeResult = ""
	int labActive = 0
	bool endRoundSpidersChecked = false
	bool endRoundSpidersActive = false
	float roundActualStartTime = 0.0
	float lastLongEventEndTime = 0.0
	float lastLongEventDuration = 0.0
	float con1EndTime = 0.0
	float con1Duration = 0.0
	bool con1DoneThisRound = false
	bool con2DoneThisRound = false
	int zipRuns = 0
	float zipWindowA = 0.0
	float zipWindowB = 0.0
	bool autoZipEnabled = true
	bool autoZipPending = false
	int firstLongEventChoice = 0
	float conTakeoverStartTime = 0.0
	int conTakeoverWhich = 0
	bool zip1v1Active = false
	float zip1v1StartTime = 0.0
	float zip1v1EndTime = 0.0
	array<string> zip1v1Queue = []
	table<int, array<string> > zip1v1Bouts = {}
	table<int, float> zip1v1BoutStart = {}
	table<int, bool> zip1v1BoutWhOff = {}
	array<LocPair> zip1v1FloorSpawns = []
	vector zipViewOrigin = <0,0,0>
	vector zipViewAngles
	float checkNext = 0.0
	int checkWritesFailed = 0
	int checkZip = 0
	int checkSiege = 0
	int checkBG = 0
	int checkMonitor = 0
	int checkViews = 0
	int checkViewRebuilds = 0
	int checkZipFromRest = 0
	int checkZipFromDuel = 0
	int checkZipFromTdm = 0
	int checkZipToRest = 0
	int checkZipContacts = 0
	int checkZipAllowed = 0
	int checkZipBlocked = 0
	int checkZipTeams = 0
	int checkZipRealms = 0
	int checkZipObserver = 0
	int checkZipShield = 0
	int checkZipShots = 0
	int checkPadStarts = 0
	int checkPadBoosts = 0
	int checkPadRealms = 0
	bool probeRunning = false
	bool probeZip = false
	bool probeCancel = false
	bool probeHit = false
	int probeCallbacks = 0
	int probeFailures = 0
	int probeSamples = 0
	int probeRealm = -1
	string probeText = ""
	bool probeFull = false
	bool probeSurvey = false
	array<LocPair> scanSpawns = []
	int scanPage = 0
	int scanIndex = 0
	int scanConstruction = 0
	int scanZip = 0
	float scanLast = 0.0
	float scanMaxGap = 0.0
	string scanText = ""
	array<string> probePaths = []
	array<string> probeMarks = []
	int probeStage = 0
	int probeLife = 0
	float probeDue = 0.0
	float probeDeadline = 0.0
	float probePriorEnd = 0.0
	float probePriorDuration = 0.0
	float probeHudNext = 0.0
	string padText = ""
	float padSample = 0.0
	float padFlush = 0.0
	int checkStatic = 0
	int checkViewErrors = 0
	int checkMotd = 0
	int checkHelp = 0
	table<int, int> checkPatches = {}
    vector ogSkyboxCamOrigin = <0,0,0>
    bool hasOgSkyboxCamOrigin = false
    // [PATCH P21-P24 END]
    // [PATCH P36-P44 BEGIN]
    bool diagLogsEnabled = true
    bool diagChatToOwner = false
    string pendingLongEvent = ""
    float pendingLongEventStartAt = 0.0
    float pendingLongEventDur = 0.0
    int pendingLongEventConWhich = 0
    bool zip1v1EndWarned = false
    bool conEndWarned = false
    // [PATCH P36-P44 END]
} s_custom

const array<asset> FS_WALL_PRECACHE_LIST = [
	$"mdl/industrial/glass_white_board_wall.rmdl",
	$"mdl/domestic/whiteboard_restaurant_01.rmdl",
	$"mdl/desertlands/wall_city_panel_concrete_128_01.rmdl",
	$"mdl/desertlands/desertlands_city_train_station_panel_01.rmdl",
	$"mdl/desertlands/desertlands_plantroom_floor_piece_01.rmdl",
	$"mdl/desertlands/highrise_square_block_01.rmdl",
	$"mdl/desertlands/highrise_square_block_02.rmdl",
	$"mdl/desertlands/highrise_square_block_03.rmdl",
	$"mdl/imc_base/imc_tech_panel_64_01.rmdl",
	$"mdl/homestead/homestead_floor_panel_01.rmdl",
	$"mdl/desertlands/desertlands_ceiling_tile_01.rmdl",
	$"mdl/desertlands/desertlands_apartments_rug_01.rmdl",
	$"mdl/domestic/floor_rug_red.rmdl",
	$"mdl/beacon/construction_plastic_mat_black_01.rmdl",
	$"mdl/beacon/construction_plastic_mat_white_01.rmdl"
]

const array<asset> FS_DECOR_PRECACHE_LIST = [
	$"mdl/desertlands/desertlands_ice_mod_01.rmdl",
	$"mdl/desertlands/desertlands_ice_mod_03.rmdl",
	$"mdl/desertlands/desertlands_ice_mod_04.rmdl",
	$"mdl/lamps/warning_light_ON_red.rmdl",
	$"mdl/lamps/industrial_wall_light_on_blue.rmdl"
]

// Page 1 (#1..): Holiday Exclusives (mp_rr_desertlands_holiday.rpak) + All Icicles & Ice
const array<asset> FS_GRID_PAGE_HOLIDAY = [
	$"mdl/foliage/desertlands_holiday_tree_01.rmdl",
	$"mdl/foliage/desertlands_holiday_tree_skirt_01.rmdl",
	$"mdl/foliage/desertlands_holiday_garland_01.rmdl",
	$"mdl/foliage/desertlands_holiday_lights_01.rmdl",
	$"mdl/foliage/desertlands_holiday_lights_02.rmdl",
	$"mdl/foliage/desertlands_holiday_wreath_01.rmdl",
	$"mdl/foliage/desertlands_holiday_ribbon_01.rmdl",
	$"mdl/foliage/desertlands_holiday_snowflake_01.rmdl",
	$"mdl/foliage/desertlands_holiday_snowflake_02.rmdl",
	$"mdl/foliage/desertlands_holiday_snowflake_hanger_01.rmdl",
	$"mdl/desertlands/desertlands_train_front_01_holiday.rmdl",
	$"mdl/desertlands/desertlands_train_track_curve_r2992_holiday.rmdl"
]

const array<asset> FS_GRID_PAGE_1_BASE = [
	$"mdl/desertlands/desrtlands_icicles_01.rmdl",
	$"mdl/desertlands/desrtlands_icicles_02.rmdl",
	$"mdl/desertlands/desrtlands_icicles_03.rmdl",
	$"mdl/desertlands/desrtlands_icicles_04.rmdl",
	$"mdl/desertlands/desrtlands_icicles_05.rmdl",
	$"mdl/desertlands/desrtlands_icicles_06.rmdl",
	$"mdl/desertlands/desertlands_ice_mod_01.rmdl",
	$"mdl/desertlands/desertlands_ice_mod_03.rmdl",
	$"mdl/desertlands/desertlands_ice_mod_04.rmdl",
	$"mdl/desertlands/desertlands_ice_explosion_mod_01.rmdl",
	$"mdl/desertlands/desertlands_ice_explosion_mod_02.rmdl",
	$"mdl/desertlands/desertlands_ice_explosion_mod_03.rmdl",
	$"mdl/desertlands/desertlands_ice_explosion_mod_04.rmdl",
	$"mdl/desertlands/desertlands_building_ice_02.rmdl",
	$"mdl/desertlands/desertlands_building_ice_03.rmdl",
	$"mdl/desertlands/desertlands_building_ice_04.rmdl",
	$"mdl/desertlands/desertlands_building_ice_05.rmdl",
	$"mdl/desertlands/desertlands_building_ice_06.rmdl",
	$"mdl/desertlands/building_ice_b2t_01.rmdl",
	$"mdl/desertlands/building_ice_b2t_02.rmdl",
	$"mdl/desertlands/building_ice_b2t_03.rmdl",
	$"mdl/desertlands/building_ice_b2t_04.rmdl"
]

// Page 2 (#35..): Exotic FX Spheres, Crystals, Ornaments, Presents, Holograms, Party & Cozy
const array<asset> FS_GRID_PAGE_2 = [
	$"mdl/fx/plasma_sphere_01.rmdl",
	$"mdl/fx/ar_edge_sphere_512.rmdl",
	$"mdl/lamps/warning_light_ON_red.rmdl",
	$"mdl/fx/holo_branthium_crystal.rmdl",
	$"mdl/fx/holo_branthium_structure.rmdl",
	$"mdl/fx/holo_branthium_01.rmdl",
	$"mdl/fx/holo_branthium_02.rmdl",
	$"mdl/fx/holo_branthium_03.rmdl",
	$"mdl/fx/harvester_beam_mu1.rmdl",
	$"mdl/signs/numbers/sign_number_lit_0.rmdl",
	$"mdl/signs/numbers/sign_number_lit_7.rmdl",
	$"mdl/domestic/nessy_doll.rmdl",
	$"mdl/props/charm/charm_nessy.rmdl",
	$"mdl/flowstate_custom/charm_hiswattson.rmdl",
	$"mdl/currency/crafting/currency_crafting_epic.rmdl",
	$"mdl/menu/coin.rmdl",
	$"mdl/menu/xp_badge.rmdl",
	$"mdl/props/skull/skull_gladcard.rmdl",
	$"mdl/props/octane_wrench/octane_wrench_menu_static.rmdl",
	$"mdl/colony/farmland_crate_plastic_01_red.rmdl",
	$"mdl/colony/farmland_crate_plastic_yellow_01.rmdl",
	$"mdl/containers/slums_plastic_crate_red_01.rmdl",
	$"mdl/containers/slums_plastic_crate_blue_01.rmdl",
	$"mdl/containers/slums_plastic_crate_orange_01.rmdl",
	$"mdl/containers/box_shrinkwrapped.rmdl",
	$"mdl/industrial/bottle_wine.rmdl",
	$"mdl/industrial/dive_bar_beer_glass_01_a.rmdl",
	$"mdl/industrial/dive_bar_beer_glass_01_b.rmdl",
	$"mdl/industrial/cafe_coffe_machine.rmdl",
	$"mdl/industrial/dart_board.rmdl",
	$"mdl/angel_city/toy_dispenser_01.rmdl",
	$"mdl/domestic/floor_rug_red.rmdl",
	$"mdl/domestic/picture_dog_yuki_memorial_02.rmdl",
	$"mdl/Humans/class/medium/pilot_medium_holo.rmdl",
	$"mdl/Humans/pilots/w_master_chief.rmdl",
	$"mdl/Humans/pilots/w_master_chief_blue.rmdl",
	$"mdl/Humans/pilots/w_master_chief_red.rmdl",
	$"mdl/Humans/pilots/w_master_chief_pink.rmdl",
	$"mdl/Humans/pilots/w_master_chief_yellow.rmdl"
]

// Page 3 (#74..): Lamps, Stasis Lights, Godrays, Lit Signs & Clean Platforms
const array<asset> FS_GRID_PAGE_3 = [
	$"mdl/lamps/industrial_wall_light_on_blue.rmdl",
	$"mdl/lamps/industrial_wall_light_02_on_blue.rmdl",
	$"mdl/lamps/industrial_wall_light_02_on.rmdl",
	$"mdl/lamps/industrial_wall_light_on.rmdl",
	$"mdl/lamps/light_florescenet_modern.rmdl",
	$"mdl/lamps/floor_standing_ambient_light.rmdl",
	$"mdl/lamps/office_desk_lamp.rmdl",
	$"mdl/lamps/security_light_01_on.rmdl",
	$"mdl/lamps/halogen_light_ceiling_blueish.rmdl",
	$"mdl/imc_base/light_wall_imc_01_on.rmdl",
	$"mdl/fixtures/stasis_light_01.rmdl",
	$"mdl/fixtures/stasis_light_01_warm.rmdl",
	$"mdl/fixtures/stasis_light_01_red.rmdl",
	$"mdl/industrial/city_light.rmdl",
	$"mdl/refinery/light_tower.rmdl",
	$"mdl/levels_terrain/mp_rr_desertlands/desertlands_halogen_light_godray_blue_01.rmdl",
	$"mdl/levels_terrain/mp_rr_desertlands/desertlands_halogen_light_godray_orange_01.rmdl",
	$"mdl/signs/sign_market_01_on.rmdl",
	$"mdl/signs/restaurant_sign.rmdl",
	$"mdl/signs/scrolling_sign_scan.rmdl",
	$"mdl/signs/desertlands_city_newdawn_sign_01.rmdl",
	$"mdl/signs/desertlands_city_streetsign_01.rmdl",
	$"mdl/signs/building_sign_lit_standing_02.rmdl",
	$"mdl/signs/numbers/sign_number_lit_1.rmdl",
	$"mdl/signs/numbers/sign_number_lit_2.rmdl",
	$"mdl/signs/numbers/sign_number_lit_3.rmdl",
	$"mdl/industrial/exit_sign_03.rmdl",
	$"mdl/signs/coffee_menu_01.rmdl",
	$"mdl/props/loot_bin/loot_bin_02_animated.rmdl",
	$"mdl/beacon/construction_plastic_mat_white_01.rmdl",
	$"mdl/rocks/desertlands_victory_platform.rmdl"
]

// Page 4 (#105..): Winter Nature, Trees, Snowdrifts, Flags, Turrets, Screens, Loot/Props
const array<asset> FS_GRID_PAGE_4 = [
	$"mdl/foliage/desertlands_alien_tree_02.rmdl",
	$"mdl/foliage/desertlands_alien_tree_large_01.rmdl",
	$"mdl/foliage/tree_acacia_small_01.rmdl",
	$"mdl/foliage/tree_acacia_small_02.rmdl",
	$"mdl/foliage/tree_acacia_small_03.rmdl",
	$"mdl/foliage/tree_brush_yellow_large_01.rmdl",
	$"mdl/haven/haven_bamboo_tree_02.rmdl",
	$"mdl/rocks/icelandic_moss_rock_01.rmdl",
	$"mdl/rocks/icelandic_rockcluster_01.rmdl",
	$"mdl/rocks/icelandic_rockcluster_02.rmdl",
	$"mdl/rocks/icelandic_rockcluster_03.rmdl",
	$"mdl/desertlands/icelandic_moss_mod_01.rmdl",
	$"mdl/desertlands/icelandic_moss_mod_02.rmdl",
	$"mdl/desertlands/icelandic_moss_mod_04.rmdl",
	$"mdl/foliage/icelandic_ground_plant_01.rmdl",
	$"mdl/foliage/icelandic_ground_plant_02.rmdl",
	$"mdl/foliage/icelandic_moss_grass_01.rmdl",
	$"mdl/beacon/beacon_construction_flag_animated.rmdl",
	$"mdl/thunderdome/survival_modular_flexscreens_04.rmdl",
	$"mdl/thunderdome/thunderdome_screen_tower_01.rmdl",
	$"mdl/thunderdome/thunderdome_hanging_pilot_helmets_04.rmdl",
	$"mdl/robotics_r2/turret_plasma/plasma_turret_pc_1.rmdl",
	$"mdl/robotics_r2/turret_plasma/plasma_turret_pc_2.rmdl",
	$"mdl/robotics_r2/turret_plasma/plasma_turret_pc_3.rmdl",
	$"mdl/props/zipline_balloon/zipline_balloon.rmdl",
	$"mdl/props/pathfinder_beacon_radar/pathfinder_beacon_radar_animated.rmdl",
	$"mdl/props/death_box/death_box_02.rmdl",
	$"mdl/desertlands/desertlands_apartments_planter_01.rmdl",
	$"mdl/desertlands/desertlands_apartments_planter_02.rmdl",
	$"mdl/desertlands/desertlands_lobby_wall_art_01.rmdl",
	$"mdl/desertlands/desertlands_lobby_wall_art_02.rmdl"
]

struct FS_GridCatalog
{
	array<asset> all = []
	int page1Offset = 1
	int page2Offset = 1
	int page3Offset = 1
	int page4Offset = 1
}

FS_GridCatalog function FS_GetGridCatalog()
{
	array<asset> p1 = []
	if( MapName() == eMaps.mp_rr_desertlands_holiday ) p1.extend( FS_GRID_PAGE_HOLIDAY )
	p1.extend( FS_GRID_PAGE_1_BASE )

	FS_GridCatalog cat
	cat.page1Offset = 1
	cat.page2Offset = cat.page1Offset + p1.len()
	cat.page3Offset = cat.page2Offset + FS_GRID_PAGE_2.len()
	cat.page4Offset = cat.page3Offset + FS_GRID_PAGE_3.len()

	cat.all.extend( p1 )
	cat.all.extend( FS_GRID_PAGE_2 )
	cat.all.extend( FS_GRID_PAGE_3 )
	cat.all.extend( FS_GRID_PAGE_4 )
	return cat
}
void function FS_RegAdminCmd( string cmd, bool functionref( entity, array<string> ) fn )
{
	string lo = cmd.tolower()
	string up = cmd.toupper()
	AddClientCommandCallback( lo, fn )
	if( up != lo ) AddClientCommandCallback( up, fn )
}

// [PATCH P00 BEGIN]
void function FS_InitPatches()
{
    for( int i = 1; i <= 44; i++ )
        s_custom.patchEnabled[i] <- true
}

bool function FS_PatchOn( int id )
{
    return ( id in s_custom.patchEnabled ) ? s_custom.patchEnabled[id] : true
}

void function FS_DiagLog( int patchId, string tag, string msg, bool forceOwnerChat = false )
{
    if( !s_custom.diagLogsEnabled ) return
    string line = format( "[DIAG P%02d %s] (t=%.2f) %s", patchId, tag, Time(), msg )
    if( !( patchId in s_custom.checkPatches ) ) s_custom.checkPatches[patchId] <- 0
    s_custom.checkPatches[patchId]++
    if( forceOwnerChat || s_custom.diagChatToOwner )
    {
        entity owner = GetPlayerEntityByUID( OWNER_UID )
        if( IsValid( owner ) ) FS_TTV_Notice( owner, line, true )
    }
}

string function FS_GetPatchName( int id )
{
    switch( id )
    {
        case 1: return "P01_SpawnCacheIgnoreNearbyEnts"
        case 2: return "P02_NoDuplicatePlayerSpawnedProps"
        case 3: return "P03_WeaponMenuFreezeExploitGuard"
        case 4: return "P04_NoDoubleWeaponSpawnOnRespawn"
        case 5: return "P05_WatchdogSafeParentAndNoThrow"
        case 6: return "P06_ChatLogBatchedDiskFlush"
        case 7: return "P07_TdmCountdownGodAndDuelAutoFillFix"
        case 8: return "P08_RealmShuffleMinKeepGuard"
        case 9: return "P09_RoundEndCleanupActiveMatches"
        case 10: return "P10_EventSelfDmgAndDoorTraceFix"
        case 11: return "P11_ConsoleCmdSafeArgParsing"
        case 12: return "P12_BuilderUndoPreviewAndRealmFix"
        case 13: return "P13_AllowKillHealDuringNormalFunEvents"
        case 14: return "P14_NoDoubleWeaponSpawnOnEventEndAndAdminExit"
        case 15: return "P15_ProtectRestAndExcludedAdminsFromEvents"
        case 16: return "P16_NoMidCombatRealmMergeTeleport"
        case 17: return "P17_DoorScanDedupAndAmmoGravityOpt"
        case 18: return "P18_AcAlertEventFilterAndDisconnectCleanup"
        case 19: return "P19_NemesisAndStreakThresholdsFix"
        case 20: return "P20_ChalArenaSelection"
        case 21: return "P21_AutoFunEventsFullPoolAndEndSpiders"
        case 22: return "P22_LongEventsSchedulerAndConScaling"
        case 23: return "P23_Zip1v1ArenaEvent"
        case 24: return "P24_ServerFogVoidAndWeatherFix"
        case 25: return "P25_SmoothSpinDlightAirAndSceneOpt"
        case 26: return "P26_SpectateExitAndFreezeStackFix"
        case 27: return "P27_Zip1v1QueueRespawnAndLoadoutRaceFix"
        case 28: return "P28_DisarmJailAssertAndCountdownUnlockFix"
        case 29: return "P29_PingPongTronImmunityAndCmdTryCatchFix"
        case 30: return "P30_TgiveWepmenuAndSavegunsExploitFix"
        case 31: return "P31_DamageCallbackFairSpawnAnd999CapFix"
        case 32: return "P32_EndSpidersRealmLockAndLongEventGapFix"
        case 33: return "P33_TdmLaunchSafetyAndScoreboardEhiSyncFix"
        case 34: return "P34_RealmDeathcamObsAndRoundStartFix"
        case 36: return "P36_SpeedbugStimAndClassVarResetFix"
        case 37: return "P37_LgNoAuto10DmgAnd9CpsCap"
        case 38: return "P38_Zip1v1CameraPitchAnd2sWallhackFix"
        case 39: return "P39_HideShuffleBalanceHudKeepSplitMerge"
        case 40: return "P40_ConstructionMin7PlayersGate"
        case 41: return "P41_Zip1v1SharedMetaGunsAndRestore"
        case 42: return "P42_LongEvents5sWarningAndStartEndAlerts"
        case 43: return "P43_IdleHidden5sMovementOnly"
        case 44: return "P44_CharAndSkinRandomizationFix"
    }
    return "UNKNOWN"
}

bool function ClientCommand_FSPatch( entity player, array<string> args )
{
    if( !FS_IsOwner( player ) ) return false
    if( args.len() == 0 || args[0].tolower() == "list" )
    {
        string msg = "[PATCH STATUS] (/patch <1..44|on|off|diag>)\n"
        for( int i = 1; i <= 44; i++ )
        {
            string pName = FS_GetPatchName( i )
            if( pName == "UNKNOWN" ) continue
            msg += format( "#%02d [%s] %s\n", i, FS_PatchOn( i ) ? "ON " : "OFF", pName )
        }
        printt( msg )
        FS_TTV_Notice( player, msg, true )
        return true
    }
    string a0 = args[0].tolower()
    if( a0 == "diag" )
    {
        s_custom.diagChatToOwner = !s_custom.diagChatToOwner
        string dSt = s_custom.diagChatToOwner ? "ON (Console + Admin HUD)" : "CONSOLE ONLY"
        Message( player, "DIAG LOGS", dSt, 3.0 )
        FS_TTV_Notice( player, "[DIAG] Diagnostic logs mode: " + dSt, true )
        return true
    }
    if( a0 == "on" || a0 == "all_on" )
    {
        for( int i = 1; i <= 44; i++ ) s_custom.patchEnabled[i] <- true
        s_custom.tallSafeCache.clear()
        Message( player, "ALL PATCHES ON", "P01..P44 enabled", 3 )
        FS_TTV_Notice( player, "[PATCH] All patches P01..P44 ENABLED.", true )
        return true
    }
    if( a0 == "off" || a0 == "all_off" )
    {
        for( int i = 1; i <= 44; i++ ) s_custom.patchEnabled[i] <- false
        s_custom.tallSafeCache.clear()
        Message( player, "ALL PATCHES OFF", "Reverted to legacy behavior", 3 )
        FS_TTV_Notice( player, "[PATCH] All patches P01..P44 DISABLED.", true )
        return true
    }
    try
    {
        int pid = a0.tointeger()
        if( pid >= 1 && pid <= 44 )
        {
            s_custom.patchEnabled[pid] <- !FS_PatchOn( pid )
            if( pid == 1 ) s_custom.tallSafeCache.clear()
            string st = FS_PatchOn( pid ) ? "ENABLED" : "DISABLED"
            Message( player, format( "PATCH #%02d %s", pid, st ), FS_GetPatchName( pid ), 3.5 )
            FS_TTV_Notice( player, format( "[PATCH] #%02d %s -> %s", pid, FS_GetPatchName( pid ), st ), true )
        }
    } catch( eP ) {}
    return true
}
// [PATCH P00 END]

void function FS_TTV_Init()
{
	RegisterSignal( "FS_StopWeatherThread" )
	RegisterSignal( "FS_StopFunEvent" )
	RegisterSignal( "FS_StopSwarmSpawn" )
	RegisterSignal( "FS_StopRealmDoorThreads" )
	RegisterSignal( "FS_CancelFairSpawn" )
	RegisterSignal( "FS_StopZipSoundWatch" )
	RegisterSignal( "FS_StopSpecWatch" )
	RegisterSignal( "FS_StopFallTriggers" )
	RegisterSignal( "FS_StopBgThread" )
	RegisterSignal( "FS_StopSpinThread" )
	RegisterSignal( "FS_StopRingDamage" )
	RegisterSignal( "FS_StopRingFade" )
	RegisterSignal( "FS_WakeIdleHidden" )

	PrecacheParticleSystem( $"P_wpn_muzzleflash_epg" )
	PrecacheParticleSystem( $"P_snow_atmo_512" )
	PrecacheParticleSystem( $"P_s2s_flap_wind" )
	PrecacheParticleSystem( $"xo_spark_bolt" )
	PrecacheParticleSystem( $"P_grenade_thermite_trail" )
	PrecacheParticleSystem( $"P_item_bluelion" )
	PrecacheParticleSystem( $"P_chamber_celebration" )
	PrecacheParticleSystem( $"P_LL_med_drone_jet_ctr_loop" )
	PrecacheParticleSystem( $"P_impact_shieldbreaker_sparks" )
	PrecacheParticleSystem( $"P_phasegate_portal" )
	PrecacheParticleSystem( $"P_ar_ping_ground_CP" )
	PrecacheParticleSystem( $"P_skydive_trail_CP" )
	try { PrecacheParticleSystem( $"P_env_room_fog_512" ) } catch( eP0 ) {}
	try { PrecacheParticleSystem( $"veh_interior_Dlight_red" ) } catch( eP1 ) {}
	try { PrecacheParticleSystem( $"interior_Dlight_blue_MED" ) } catch( eP2 ) {}
	try { PrecacheParticleSystem( $"xo_cockpit_dlight" ) } catch( eP3 ) {}
	PrecacheModel( $"mdl/fx/medic_shield_wall.rmdl" )
	try { PrecacheModel( $"mdl/fx/ar_edge_sphere_512.rmdl" ) } catch( eArSp ) {}
	try { PrecacheModel( $"mdl/fx/plasma_sphere_01.rmdl" ) } catch( ePlSp ) {}
	try { PrecacheModel( $"mdl/dev/empty_model.rmdl" ) } catch( eEm ) {}

	foreach( asset mdl in FS_DECOR_PRECACHE_LIST ) { try { PrecacheModel( mdl ) } catch( e ) {} }
	foreach( asset wmdl in FS_WALL_PRECACHE_LIST ) { try { PrecacheModel( wmdl ) } catch( eW ) {} }
	foreach( FS_BuilderCat cat in FS_GetBuilderCategories() )
		foreach( asset mdl in cat.models ) { try { PrecacheModel( mdl ) } catch( eB ) {} }

	s_custom.usedTeamSlots.resize( 125 )
	s_custom.usedTdmRealms.resize( 5 )
	s_custom.usedDuelRealms.resize( 16 )

	// [PATCH P00 BEGIN]
	FS_InitPatches()
	FS_RegAdminCmd( "fs_patch", ClientCommand_FSPatch )
	// [PATCH P00 END]

	FS_RegAdminCmd( "weather", ClientCommand_AdminWeather )
	FS_RegAdminCmd( "mapzoom", ClientCommand_AdminMapZoom )
	FS_RegAdminCmd( "uids", ClientCommand_AdminUIDs )
	FS_RegAdminCmd( "sban", ClientCommand_AdminSessionBan )
	FS_RegAdminCmd( "sunban", ClientCommand_AdminSessionUnban )
	FS_RegAdminCmd( "nodmg", ClientCommand_AdminNoDmg )
	FS_RegAdminCmd( "disarm", ClientCommand_AdminDisarm )
	FS_RegAdminCmd( "jail", ClientCommand_AdminJail )
	FS_RegAdminCmd( "3p", ClientCommand_Admin3P )
	FS_RegAdminCmd( "toss", ClientCommand_AdminToss )
	FS_RegAdminCmd( "grav", ClientCommand_AdminGrav )
	FS_RegAdminCmd( "tp", ClientCommand_AdminTP )
	FS_RegAdminCmd( "bring", ClientCommand_AdminBring )
	FS_RegAdminCmd( "slay", ClientCommand_AdminKill )
	FS_RegAdminCmd( "akill", ClientCommand_AdminKill )
	FS_RegAdminCmd( "killme", ClientCommand_AdminKill )
	FS_RegAdminCmd( "selfkill", ClientCommand_AdminKill )
	FS_RegAdminCmd( "suicide", ClientCommand_AdminKill )
	FS_RegAdminCmd( "die", ClientCommand_AdminKill )
	FS_RegAdminCmd( "kick", ClientCommand_FlowstateKick )
	FS_RegAdminCmd( "akick", ClientCommand_FlowstateKick )
	FS_RegAdminCmd( "skick", ClientCommand_FlowstateKick )
	FS_RegAdminCmd( "adminnoclip", ClientCommand_adminnoclip )
	FS_RegAdminCmd( "nc", ClientCommand_adminnoclip )

	FS_RegAdminCmd( "zone", ClientCommand_AdminZoneToggle )
	FS_RegAdminCmd( "zone_big", ClientCommand_AdminZoneBig )
	FS_RegAdminCmd( "zone_small", ClientCommand_AdminZoneSmall )
	FS_RegAdminCmd( "zone_here", ClientCommand_AdminZoneHere )
	FS_RegAdminCmd( "nearspawn", ClientCommand_AdminNearSpawn )

	FS_RegAdminCmd( "spawnbot", ClientCommand_SpawnBot )
	FS_RegAdminCmd( "spawndummy", ClientCommand_SpawnDummy )
	FS_RegAdminCmd( "spawndrone", ClientCommand_SpawnDrone )
	FS_RegAdminCmd( "spawngunship", ClientCommand_SpawnGunship )
	FS_RegAdminCmd( "swarm_gunship", ClientCommand_SwarmGunship )
	FS_RegAdminCmd( "swarm_bot", ClientCommand_SwarmBot )
	FS_RegAdminCmd( "swarm_drone", ClientCommand_SwarmDrone )
	FS_RegAdminCmd( "swarm_tick", ClientCommand_SwarmTick )
	FS_RegAdminCmd( "swarm_spider", ClientCommand_SwarmSpider )
	FS_RegAdminCmd( "swarm_clear", ClientCommand_SwarmClear )

	FS_RegAdminCmd( "fun_stop", ClientCommand_FunStop )
	FS_RegAdminCmd( "fun_vamp", ClientCommand_FunVamp )
	FS_RegAdminCmd( "fun_lg", ClientCommand_FunLG )
	FS_RegAdminCmd( "fun_kraber", ClientCommand_FunKraber )
	FS_RegAdminCmd( "fun_mozam", ClientCommand_FunMozam )
	FS_RegAdminCmd( "fun_melee", ClientCommand_FunMelee )
	FS_RegAdminCmd( "fun_speed", ClientCommand_FunSpeed )
	FS_RegAdminCmd( "fun_jumppad", ClientCommand_FunJumpPad )
	for( int lvl = 2; lvl <= 10; lvl++ )
	{
		int padLvl = lvl
		FS_RegAdminCmd( "fun_jumppad_" + padLvl, bool function( entity player, array<string> args ) : ( padLvl ) {
			if( !FS_IsOwner( player ) ) return false
			float dur = 60.0
			if( args.len() > 0 ) { try { dur = clamp( args[0].tofloat(), 10.0, 600.0 ) } catch( e ) {} }
			FS_StartJumpPadEvent( padLvl, dur )
			return true
		})
	}
	FS_RegAdminCmd( "fun_akimbo", ClientCommand_FunAkimbo )
	FS_RegAdminCmd( "fun_swap", ClientCommand_FunSwap )
	FS_RegAdminCmd( "troll", ClientCommand_FunTroll )
	FS_RegAdminCmd( "freeze", ClientCommand_FunFreeze )
	FS_RegAdminCmd( "fun_lowgrav", ClientCommand_FunLowGrav )
	FS_RegAdminCmd( "fun_hs", ClientCommand_FunHS )
	// fun_onebullet removed
	FS_RegAdminCmd( "fun_knockback", ClientCommand_FunKnockback )
	FS_RegAdminCmd( "fun_juggernaut", ClientCommand_FunJuggernaut )
	FS_RegAdminCmd( "fun_hotpotato", ClientCommand_FunHotPotato )
	FS_RegAdminCmd( "fun_dodgeball", ClientCommand_FunDodgeball )
	FS_RegAdminCmd( "fun_3p", ClientCommand_Fun3P )
	FS_RegAdminCmd( "fun_rewind", ClientCommand_FunRewind )
	FS_RegAdminCmd( "fun_killswap", ClientCommand_FunKillSwap )
	FS_RegAdminCmd( "fun_chaos", ClientCommand_FunChaos )
	FS_RegAdminCmd( "fun_teams", ClientCommand_FunChaos )
	FS_RegAdminCmd( "fun_small", ClientCommand_FunSmall )
	FS_RegAdminCmd( "fun_big", ClientCommand_FunBig )
	FS_RegAdminCmd( "fun_pinball", ClientCommand_FunPinball )
	FS_RegAdminCmd( "fun_antigrav", ClientCommand_FunAntiGrav )
	FS_RegAdminCmd( "fun_flappy", ClientCommand_FunFlappy )
	FS_RegAdminCmd( "fun_dash", ClientCommand_FunDash )
	FS_RegAdminCmd( "fun_pingpong", ClientCommand_FunPingPong )
	FS_RegAdminCmd( "fun_kick", ClientCommand_FunKick )
	FS_RegAdminCmd( "fun_tron", ClientCommand_FunTron )
	FS_RegAdminCmd( "fun_portal", ClientCommand_FunPortal )
	FS_RegAdminCmd( "fun_1v1zip", ClientCommand_Fun1v1Zip )
	FS_RegAdminCmd( "fun_mix", ClientCommand_FunMix )
	FS_RegAdminCmd( "auto_events", ClientCommand_AutoEvents )

	FS_RegAdminCmd( "realmsize", ClientCommand_AdminRealmSize )
	FS_RegAdminCmd( "realm", ClientCommand_AdminRealmGoto )
	FS_RegAdminCmd( "realms", ClientCommand_AdminRealms )
	FS_RegAdminCmd( "construction", ClientCommand_AdminConstruction )
	FS_RegAdminCmd( "ttv", ClientCommand_AdminTTV )
	FS_RegAdminCmd( "gravity_low", ClientCommand_FunLowGrav )
	FS_RegAdminCmd( "gravity_high", ClientCommand_AdminHighGrav )
	FS_RegAdminCmd( "music", ClientCommand_AdminMusic )
	FS_RegAdminCmd( "sfx", ClientCommand_AdminSFX )
	FS_RegAdminCmd( "watchall", ClientCommand_AdminWatchAll )
	FS_RegAdminCmd( "afk", ClientCommand_AdminAFK )
	FS_RegAdminCmd( "play", ClientCommand_AdminPlay )
	FS_RegAdminCmd( "admplay", ClientCommand_AdminPlay )
	FS_RegAdminCmd( "backdm", ClientCommand_AdminPlay )
	FS_RegAdminCmd( "normal", ClientCommand_AdminPlay )
	FS_RegAdminCmd( "noadmin", ClientCommand_AdminPlay )
	FS_RegAdminCmd( "forcetdm", ClientCommand_AdminForceTDM )
	FS_RegAdminCmd( "adminspec", ClientCommand_AdminSpec )
	FS_RegAdminCmd( "inspect", ClientCommand_AdminInspect )
	FS_RegAdminCmd( "warn", ClientCommand_AdminWarn )
	FS_RegAdminCmd( "slap", ClientCommand_AdminSlap )
	FS_RegAdminCmd( "blind", ClientCommand_AdminBlind )
	FS_RegAdminCmd( "announce", ClientCommand_AdminAnnounce )
	FS_RegAdminCmd( "shadowban", ClientCommand_AdminShadowban )
	FS_RegAdminCmd( "decor", ClientCommand_AdminDecor )
	FS_RegAdminCmd( "doors", ClientCommand_AdminDoors )
	FS_RegAdminCmd( "mypos", ClientCommand_GetPos )
	FS_RegAdminCmd( "savepos", ClientCommand_GetPos )
	FS_RegAdminCmd( "commands", ClientCommand_AdminHelp )
	FS_RegAdminCmd( "cmds", ClientCommand_AdminHelp )
	FS_RegAdminCmd( "acmds", ClientCommand_AdminHelp )
	FS_RegAdminCmd( "ahelp", ClientCommand_AdminHelp )

	// Test Grid + Live Decor Studio
	FS_RegAdminCmd( "test_decor_grid", ClientCommand_TestDecorGrid )
	FS_RegAdminCmd( "test_decor_clear", ClientCommand_TestDecorClear )
	FS_RegAdminCmd( "test_decor_info", ClientCommand_TestDecorInfo )
	FS_RegAdminCmd( "d_spawn", ClientCommand_StudioSpawn )
	FS_RegAdminCmd( "d_sel", ClientCommand_StudioSelect )
	FS_RegAdminCmd( "d_move", ClientCommand_StudioMove )
	FS_RegAdminCmd( "d_nudge", ClientCommand_StudioNudge )
	FS_RegAdminCmd( "d_here", ClientCommand_StudioHere )
	FS_RegAdminCmd( "d_rot", ClientCommand_StudioRot )
	FS_RegAdminCmd( "d_scale", ClientCommand_StudioScale )
	FS_RegAdminCmd( "d_color", ClientCommand_StudioColor )
	FS_RegAdminCmd( "d_glow", ClientCommand_StudioGlow )
	FS_RegAdminCmd( "d_skin", ClientCommand_StudioSkin )
	FS_RegAdminCmd( "d_spin", ClientCommand_StudioSpin )
	FS_RegAdminCmd( "d_solid", ClientCommand_StudioSolid )
	FS_RegAdminCmd( "d_fx", ClientCommand_StudioFX )
	FS_RegAdminCmd( "d_dup", ClientCommand_StudioDup )
	FS_RegAdminCmd( "d_del", ClientCommand_StudioDel )
	FS_RegAdminCmd( "d_clear", ClientCommand_StudioClear )
	FS_RegAdminCmd( "d_list", ClientCommand_StudioList )
	FS_RegAdminCmd( "d_export", ClientCommand_StudioExport )
	FS_RegAdminCmd( "d_savefile", ClientCommand_StudioSaveFile )
	FS_RegAdminCmd( "fs_key", ClientCommand_FSKey )
	FS_RegAdminCmd( "bfind", ClientCommand_BuilderFind )
	FS_RegAdminCmd( "bnext", ClientCommand_BuilderFindNext )
	FS_RegAdminCmd( "bprev", ClientCommand_BuilderFindPrev )
	FS_RegAdminCmd( "bfav", ClientCommand_BuilderFavSave )
	FS_RegAdminCmd( "d_group", ClientCommand_BuilderGroup )
	FS_RegAdminCmd( "d_groups", ClientCommand_BuilderGroupsList )
	FS_RegAdminCmd( "d_group_del", ClientCommand_BuilderGroupDel )
	FS_RegAdminCmd( "d_group_vis", ClientCommand_BuilderGroupVis )
	FS_RegAdminCmd( "d_group_move", ClientCommand_BuilderGroupMove )
	FS_RegAdminCmd( "d_group_rgb", ClientCommand_BuilderGroupRGB )
	FS_RegAdminCmd( "d_group_glow", ClientCommand_BuilderGroupGlow )
	FS_RegAdminCmd( "d_group_shift", ClientCommand_BuilderGroupShift )
	FS_RegAdminCmd( "d_group_scale", ClientCommand_BuilderGroupScale )
	FS_RegAdminCmd( "d_group_rot", ClientCommand_BuilderGroupRot )
	FS_RegAdminCmd( "d_group_sel", ClientCommand_BuilderGroupSelect )
	FS_RegAdminCmd( "studio_save", ClientCommand_StudioSaveScene )
	FS_RegAdminCmd( "studio_load", ClientCommand_StudioLoadScene )
	FS_RegAdminCmd( "studio_autoload", ClientCommand_StudioAutoloadScene )
	FS_RegAdminCmd( "studio_scenes", ClientCommand_StudioScenesList )
	FS_RegAdminCmd( "studio_del_scene", ClientCommand_StudioDelScene )
	FS_RegAdminCmd( "bwall_test", ClientCommand_WallTestShowcase )
	FS_RegAdminCmd( "bheight", ClientCommand_BuilderHeight )
	FS_RegAdminCmd( "bdist", ClientCommand_BuilderWallDist )
	FS_RegAdminCmd( "wh", ClientCommand_AdminWH )
	FS_RegAdminCmd( "dlight_air", ClientCommand_DLightAir )
	FS_RegAdminCmd( "chkcol", ClientCommand_CheckCollision )
	FS_RegAdminCmd( "col", ClientCommand_AdminCollision )

	AddClientCommandCallback( "realistic_mode_spectate", ClientCommand_SpectateEnemies )
	AddClientCommandCallback( "spec_next", ClientCommand_SpecNext )
	AddClientCommandCallback( "spec_prev", ClientCommand_SpecPrev )
	SetDefaultObserverBehavior( FS_OnGetBestObserverTarget )
	AddCallback_OnDoorInteraction( FS_OnRealmDoorInteraction )
	AddClientCommandCallback( "say", FSDM_OnSayCallback )
	AddClientCommandCallback( "say_team", FSDM_OnSayTeamCallback )
	AddCallback_OnWeaponAttack( FS_Custom_OnWeaponAttack )
	AddCallback_OnPlayerRespawned( FS_TTV_OnCodePlayerRespawned )
	AddCallback_OnPreClientDisconnected( FS_TTV_OnPlayerDisconnected )
	AddCallback_ZiplineStart( FS_TTV_OnZiplineStart )
	AddCallback_ZiplineStop( FS_TTV_OnZiplineStop )

	s_custom.studioAutoloadScene = FS_Persisted_GetAutoload()
	s_custom.savedScenes = FS_Persisted_GetSceneMap()
	thread FS_TTV_BackgroundThread()
	thread FS_StudioSpinThread()
}

void function FS_TTV_OnCodePlayerRespawned( entity player )
{
	if( !IsValid( player ) ) return
	string uid = player.GetPlatformUID()
	if( uid in s_custom.playersByUID )
	{
		s_custom.playersByUID[ uid ].lifeSerial++
		// Native JumpPad_GiveDoubleJump can end on death during its 0.1s wait
		// before its cleanup is registered. Don't inherit a previous flight.
		player.p.usingJumpPad = false
		player.p.playerEnteredJumppadCrouching = false
		if( uid in s_custom.lastUsingPad ) delete s_custom.lastUsingPad[ uid ]
		if( uid in s_custom.lastPadBoostTime ) delete s_custom.lastPadBoostTime[ uid ]
		s_custom.playersByUID[ uid ].needsCodeRespawn = false
		s_custom.playersByUID[ uid ].needsCodeRespawnSince = 0.0
		s_custom.playersByUID[ uid ].silentDespawning = false
	}
}

void function FS_InitCharacterNameMap()
{
	if( file.characters.len() == 0 ) file.characters = clone GetAllCharacters()
	s_custom.charNameToIdx.clear()
	s_custom.playableCharIndices.clear()
	array<string> knownNames = [ "bangalore", "bloodhound", "caustic", "gibraltar", "lifeline", "mirage", "octane", "pathfinder", "wraith", "wattson", "crypto", "revenant", "loba", "rampart" ]
	for( int i = 0; i < file.characters.len(); i++ )
	{
		string ref = ""
		try { ref = ItemFlavor_GetHumanReadableRef( file.characters[ i ] ).tolower() } catch( e ) {}
		if( ref.find( "dummie" ) != -1 || ref.find( "random" ) != -1 ) continue
		foreach( string k in knownNames )
		{
			if( ref.find( k ) != -1 )
			{
				s_custom.charNameToIdx[ k ] <- i
				s_custom.playableCharIndices.append( i )
				break
			}
		}
	}
}

bool function FS_IsOwner( entity player ) { return ( IsValid( player ) && player.GetPlatformUID() == OWNER_UID ) }
bool function FS_IsSessionBanned( entity player ) { return ( !FS_IsOwner( player ) && ( player.GetPlatformUID() in s_custom.bannedUIDs ) ) }
bool function FS_IsPlayerPunished( entity player ) { if( !IsValid( player ) ) return false; string u = player.GetPlatformUID(); return ( u in s_custom.jailedUIDs || u in s_custom.disarmedUIDs ) }

void function FS_RelayPlayerChat( entity player, string line, bool bAdmin, string senderPrefix )
{
	const int MAX_CHUNK = 140
	string rem = strip( line )
	while( rem.len() > MAX_CHUNK )
	{
		int cut = -1
		for( int i = MAX_CHUNK; i >= 60; i-- )
		{
			string ch = rem.slice( i, i + 1 )
			if( ch == "|" || ch == " " || ch == "," ) { cut = i; break }
		}
		if( cut == -1 ) cut = MAX_CHUNK
		string part = strip( rem.slice( 0, cut ) )
		if( part != "" )
		{
			try {
				if( player == null ) BroadcastServerTextMessage( senderPrefix, part, bAdmin )
				else player.SendServerTextMessage( senderPrefix, part, bAdmin )
			} catch( e1 ) {}
		}
		rem = strip( rem.slice( cut ) )
	}
	if( rem != "" )
	{
		try {
			if( player == null ) BroadcastServerTextMessage( senderPrefix, rem, bAdmin )
			else player.SendServerTextMessage( senderPrefix, rem, bAdmin )
		} catch( e2 ) {}
	}
}

// Only the private post-MOTD reminder shares the player chat transport.
void function FS_ReadNoticePage( entity player, FS_PlayerState st )
{
	if( st.noticePages.len() == 0 )
	{
		if( st.zip1v1InQueue ) Message( player, "TTV", "No more pages.", 2.0 )
		else LocalEventMsg( player, "#FS_NULL", "No more pages.", 2.0 )
		return
	}
	string page = st.noticePages[0]
	st.noticePages.remove( 0 )
	string title = st.noticePages.len() > 0 ? format( "TTV  |  /more for next page (%d left)", st.noticePages.len() ) : "TTV"
	if( st.readingHelp )
	{
		string nextPage = st.noticePages.len() > 0 ? "  |  /more" : ""
		st.nextNotice = Time() + 18.0
		FS_EventHUD( player, eMsgUI.RESULTS, "HELP" + nextPage, page, 18.0 )
		return
	}
	FS_EventHUD( player, eMsgUI.RESULTS, title, page, 12.0 )
}

void function FS_TTV_Notice( entity player, string text, bool bAdmin = false )
{
	if( !IsValid( player ) || !player.IsPlayer() || !player.p.isConnected ) return
	string clean = strip( text )
	if( clean == "" ) return
	string uid = player.GetPlatformUID()
	if( !( uid in s_custom.playersByUID ) )
	{
		LocalEventMsg( player, "#FS_NULL", clean.slice( 0, minint( clean.len(), 80 ) ), 3.5 )
		return
	}
	FS_PlayerState st = s_custom.playersByUID[uid]
	if( clean.len() > 96 || split( clean, "\n" ).len() > 2 )
	{
		// Detailed command output is paged on demand, never streamed into combat.
		st.readingHelp = false
		st.noticePages.clear()
		array<string> rows = []
		foreach( string raw in split( clean, "\n" ) )
		{
			string rest = strip( raw )
			while( rest.len() > 0 )
			{
				int cut = minint( 74, rest.len() )
				if( rest.len() > cut )
				{
					for( int n = cut; n >= 36; n-- )
						if( rest.slice( n, n + 1 ) == " " ) { cut = n; break }
				}
				// Avoid splitting a multibyte player name or punctuation across pages.
				while( cut > 0 && cut < rest.len() )
				{
					int byteValue = expect int( rest[cut] )
					if( ( byteValue & 192 ) != 128 ) break
					cut--
				}
				if( cut == 0 ) cut = minint( 74, rest.len() )
				rows.append( rest.slice( 0, cut ) )
				rest = cut == rest.len() ? "" : strip( rest.slice( cut ) )
				if( rows.len() == 4 ) { st.noticePages.append( rows.join( "\n" ) ); rows.clear() }
			}
		}
		if( rows.len() > 0 ) st.noticePages.append( rows.join( "\n" ) )
		FS_ReadNoticePage( player, st )
		return
	}
	if( st.notices.contains( clean ) || ( clean == st.lastNotice && Time() < st.nextNotice ) ) return
	if( st.notices.len() >= 3 ) st.notices.remove( 0 )
	if( bAdmin ) st.notices.insert( 0, clean )
	else st.notices.append( clean )
}

void function FS_TickNotices( array<entity> players, float now )
{
	foreach( entity p in players )
	{
		if( !IsValid( p ) || !p.p.isConnected ) continue
		string uid = p.GetPlatformUID()
		if( !( uid in s_custom.playersByUID ) ) continue
		FS_PlayerState st = s_custom.playersByUID[uid]
		if( st.zip1v1InQueue || st.notices.len() == 0 || now < st.nextNotice ) continue
		st.lastNotice = st.notices[0]
		st.notices.remove( 0 )
		st.nextNotice = now + 3.2
		LocalEventMsg( p, "#FS_NULL", st.lastNotice, 3.0 )
	}
}
void function FS_SendPostMotdChatNow( entity player )
{
	if( !IsValid( player ) || !player.IsPlayer() ) return
	FS_PlayerState st = FS_GetState( player )
	if( !st.pendingMotdChat ) return
	st.pendingMotdChat = false
	FS_RelayPlayerChat( player, "Reopen ESC > SERVER MOTD for modes, commands & skins. Change guns in ESC > WEAPONS MENU. Try /chal <name> or /rest.", false, "TTV" )
	s_custom.checkMotd++
}

void function FS_QueuePostMotdChat( entity player )
{
	if( !IsValid( player ) || !player.IsPlayer() ) return
	FS_PlayerState st = FS_GetState( player )
	float stamp = st.lastMotdSentTime
	st.pendingMotdChat = true
	st.pendingMotdChatReadyAt = Time() + 0.5
	thread function() : ( player, stamp )
	{
		if( !IsValid( player ) ) return
		player.EndSignal( "OnDestroy" )
		wait 0.55
		float deadline = Time() + 90.0
		while( IsValid( player ) && Time() < deadline )
		{
			FS_PlayerState cur = FS_GetState( player )
			if( !cur.pendingMotdChat || cur.lastMotdSentTime != stamp ) return
			if( cur.lastActiveInputTime >= cur.pendingMotdChatReadyAt )
			{
				FS_SendPostMotdChatNow( player )
				return
			}
			wait 0.25
		}
	}()
}

FS_PlayerState function FS_GetState( entity player )
{
	string uid = player.GetPlatformUID()
	if( !( uid in s_custom.playersByUID ) )
	{
FS_PlayerState st; st.uid = uid; st.player = player; st.soloTeam = FS_AllocTeamSlot(); st.lastMoveTime = Time(); st.lastActiveInputTime = Time(); st.lastCombatTime = Time(); st.firstJoinGraceUntil = Time() + 25.0
		s_custom.playersByUID[ uid ] <- st
	}
	else s_custom.playersByUID[ uid ].player = player
	return s_custom.playersByUID[ uid ]
}

bool function FS_IsPlayerInAdminObs( entity player ) { if( !IsValid( player ) ) return false; string u = player.GetPlatformUID(); return ( u in s_custom.playersByUID ) && s_custom.playersByUID[ u ].adminObs }
bool function FS_IsPlayerInAdminGod( entity player ) { if( !IsValid( player ) ) return false; string u = player.GetPlatformUID(); return ( u in s_custom.playersByUID ) && s_custom.playersByUID[ u ].adminGod }
bool function FS_IsPlayerProtectedAdmin( entity player ) { return FS_IsPlayerInAdminObs( player ) || FS_IsPlayerInAdminGod( player ) }
bool function FS_IsPlayerExcludedFromRealms( entity player ) { if( !IsValid( player ) ) return false; string u = player.GetPlatformUID(); if( !( u in s_custom.playersByUID ) ) return false; FS_PlayerState st = s_custom.playersByUID[ u ]; return st.labRealm != 0 || st.adminObs || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded || st.idleHidden }
bool function FS_IsPlayerSpectating( entity player )
{
	if( !IsValid( player ) || !player.IsPlayer() ) return false
	if( player.p.isSpectating ) return true
	if( !FS_PatchOn( 34 ) ) return player.IsObserver()
	return IsAlive( player ) && player.IsObserver()
}
bool function FS_IsPlayerInRest( entity player ) { if( !IsValid( player ) ) return false; string u = player.GetPlatformUID(); return ( u in s_custom.playersByUID ) && s_custom.playersByUID[ u ].mode == MODE_REST }
bool function FS_IsPlayerInActiveTDM( entity player ) { if( !IsValid( player ) ) return false; string u = player.GetPlatformUID(); return ( u in s_custom.playersByUID ) && s_custom.playersByUID[ u ].mode == MODE_TDM }
bool function FS_IsPlayerInActiveDuel( entity player ) { if( !IsValid( player ) ) return false; string u = player.GetPlatformUID(); return ( u in s_custom.playersByUID ) && s_custom.playersByUID[ u ].mode == MODE_DUEL }
bool function FS_TTV_HasActiveSpeedEvent() { return s_custom.activeEvent == "speed" || s_custom.activeEvent == "dodgeball" }

int function FS_AllocTeamSlot()
{
	for( int i = 4; i < 124; i++ )
	{
		if( !s_custom.usedTeamSlots[ i ] && GetPlayerArrayOfTeam( i ).len() == 0 )
		{
			s_custom.usedTeamSlots[ i ] = true
			return i
		}
	}
	for( int j = 4; j < 124; j++ )
	{
		if( GetPlayerArrayOfTeam( j ).len() == 0 )
		{
			s_custom.usedTeamSlots[ j ] = true
			return j
		}
	}
	return 4
}
void function FS_FreeTeamSlot( int t ) { if( t >= 4 && t < 124 ) s_custom.usedTeamSlots[ t ] = false }
string function FS_TTV_GetLockedMelee( string uid ) { return ( uid in s_custom.lockedMeleeByUID ) ? s_custom.lockedMeleeByUID[ uid ] : "" }

int function FS_TTV_GetChosenCharacterIndex( entity player )
{
	string uid = player.GetPlatformUID()
	if( uid in s_custom.playersByUID )
	{
		FS_PlayerState st = s_custom.playersByUID[ uid ]
		if( st.mode == MODE_TDM && ( st.tdmCharIdx == 8 || st.tdmCharIdx == 4 ) ) return st.tdmCharIdx
		if( st.randomAllChars && s_custom.playableCharIndices.len() > 0 ) return s_custom.playableCharIndices.getrandom()
	}
	if( uid in s_custom.lockedCharChoice ) return s_custom.lockedCharChoice[ uid ]
	return CoinFlip() ? 8 : 4
}

const array<string> FS_ALL_RANDOM_GUNS = [
    "mp_weapon_rspn101", "mp_weapon_r97", "mp_weapon_vinson", "mp_weapon_volt_smg",
    "mp_weapon_pdw", "mp_weapon_alternator_smg", "mp_weapon_hemlok",
    "mp_weapon_g2", "mp_weapon_energy_ar",
    "mp_weapon_lmg", "mp_weapon_esaw", "mp_weapon_lstar",
    "mp_weapon_wingman", "mp_weapon_autopistol", "mp_weapon_semipistol",
    "mp_weapon_energy_shotgun", "mp_weapon_mastiff", "mp_weapon_shotgun",
    "mp_weapon_shotgun_pistol", "mp_weapon_doubletake", "mp_weapon_sentinel",
    "mp_weapon_dmr", "mp_weapon_defender", "mp_weapon_sniper",
    "mp_weapon_epg", "mp_weapon_smr", "mp_weapon_softball", "mp_weapon_smart_pistol",
    "mp_weapon_lightninggun"
]

bool function FS_GiveWeaponClassWithMaxMods( entity player, string wClass, int slot, array<string> extraMods = [] )
{
    if( !IsValid( player ) || !IsAlive( player ) ) return false
    try {
        player.TakeNormalWeaponByIndexNow( slot )
        entity w = player.GiveWeapon( wClass, slot, [], false )
        if( !IsValid( w ) ) return false
        foreach( string em in extraMods ) { try { w.AddMod( em ) } catch( eM ) {} }
        FS_AutoFillMaxAttachments( w )
        if( wClass == "mp_weapon_sentinel" ) { try { w.AddMod( "energized" ) } catch( eS ) {} }
        SetupInfiniteAmmoForWeapon( player, w )
        if( w.UsesClipsForAmmo() ) w.SetWeaponPrimaryClipCount( w.GetWeaponPrimaryClipCountMax() )
        FS_ApplyWeaponSkinForPlayer( player, w, null )
        return true
    } catch( e ) {}
    return false
}

void function FS_GiveTrueRandomGuns( entity player )
{
    if( !IsValid( player ) || !IsAlive( player ) ) return
    string g1 = ""
    for( int try0 = 0; try0 < 6; try0++ )
    {
        g1 = FS_ALL_RANDOM_GUNS.getrandom()
        array<string> m1 = []
        if( g1 == "mp_weapon_lightninggun" && CoinFlip() ) m1.append( "noauto" )
        if( FS_GiveWeaponClassWithMaxMods( player, g1, WEAPON_INVENTORY_SLOT_PRIMARY_0, m1 ) ) break
    }
    if( !IsValid( player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 ) ) )
        GiveRandomPrimaryWeaponMetagame( player )

    for( int try1 = 0; try1 < 6; try1++ )
    {
        string g2 = FS_ALL_RANDOM_GUNS.getrandom()
        for( int t = 0; t < 4 && g2 == g1; t++ ) g2 = FS_ALL_RANDOM_GUNS.getrandom()
        array<string> m2 = []
        if( g2 == "mp_weapon_lightninggun" && CoinFlip() ) m2.append( "noauto" )
        if( FS_GiveWeaponClassWithMaxMods( player, g2, WEAPON_INVENTORY_SLOT_PRIMARY_1, m2 ) ) break
    }
    if( !IsValid( player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 ) ) )
        GiveRandomSecondaryWeaponMetagame( player )
}

void function FS_ApplyChosenTactical( entity player )
{
	if( !IsValid( player ) || !IsAlive( player ) ) return
	FS_PlayerState st = FS_GetState( player )
	if( st.adminObs || st.mode == MODE_TDM ) return
	if( s_custom.modDash || s_custom.modRewind || s_custom.activeEvent == "lowgrav" ) return
	if( s_custom.activeEvent == "jumppad" && s_custom.funFreezeActive ) return
	string tac = ( st.lockedTac != "" ) ? st.lockedTac : "mp_ability_grapple"
	player.TakeOffhandWeapon( OFFHAND_TACTICAL )
	try { player.GiveOffhandWeapon( tac, OFFHAND_TACTICAL, [] ) } catch( e ) { player.GiveOffhandWeapon( "mp_ability_grapple", OFFHAND_TACTICAL, [] ) }
	entity t = player.GetOffhandWeapon( OFFHAND_TACTICAL )
	if( IsValid( t ) && t.UsesClipsForAmmo() ) t.SetWeaponPrimaryClipCount( t.GetWeaponPrimaryClipCountMax() )
}

array<entity> function FS_ResolveTargets( entity caller, string query, bool onlyAlive = true, bool includeCallerInAll = true )
{
	array<entity> pool = onlyAlive ? GetPlayerArray_Alive() : GetPlayerArray()
	array<entity> result = []
	string q = strip( query ).tolower()
	if( q.len() > 1 && q.slice( 0, 1 ) == "@" ) q = q.slice( 1 )
	if( q == "" ) return result

	if( q == "all" || q == "*" )
	{
		foreach( entity p in pool ) { if( !IsValid( p ) ) continue; if( !includeCallerInAll && p == caller ) continue; result.append( p ) }
		return result
	}
	if( q == "me" || q == "self" ) { if( IsValid( caller ) && ( !onlyAlive || IsAlive( caller ) ) ) result.append( caller ); return result }
	foreach( entity p in pool ) { if( IsValid( p ) && p.GetPlayerName().tolower() == q ) { result.append( p ); return result } }
	foreach( entity p in pool ) { if( IsValid( p ) && p.GetPlayerName().tolower().find( q ) == 0 ) { result.append( p ); return result } }
	if( IsValid( caller ) ) Message( caller, "TARGET NOT FOUND", format( "No %splayer starting with '%s'", onlyAlive ? "alive " : "", query ), 3 )
	return result
}

void function FS_LongMessage( entity player, string title, string body, float totalDuration )
{
	if( !IsValid( player ) || !player.IsPlayer() ) return
	string uid = player.GetPlatformUID()
	if( !( uid in s_custom.msgSeq ) ) s_custom.msgSeq[ uid ] <- 0
	int seq = ++s_custom.msgSeq[ uid ]

	thread function() : ( player, uid, seq, title, body, totalDuration )
	{
		float endT = Time() + totalDuration
		while( IsValid( player ) && ( uid in s_custom.msgSeq ) && s_custom.msgSeq[ uid ] == seq && Time() < endT )
		{
			float chunk = min( 4.0, endT - Time() )
			Message( player, title, body, max( 1.5, chunk ) )
			wait 3.5
		}
	}()
}

string function FS_DLightColorIdToRGB( int colorId )
{
	switch( colorId )
	{
		case 0: return "255 255 255"
		case 1: return "255 45 45"
		case 2: return "50 255 90"
		case 3: return "35 90 255"
		case 4: return "90 200 255"
		case 5: return "255 215 45"
		case 6: return "195 55 255"
		case 7: return "45 255 235"
		case 8: return "145 255 145"
		case 9: return "255 150 45"
	}
	return "255 255 255"
}

array<entity> function FS_SpawnAirLightFallback( vector pos, int colorId, float radius, float exponent, entity ownerOrNull )
{
	array<entity> ents = []
	string rgbStr = FS_DLightColorIdToRGB( colorId )
	try {
		entity spr = CreateEntity( "env_sprite" )
		spr.SetScriptName( "fs_air_dlight_spr" )
		spr.kv.rendermode = 5
		spr.kv.origin = pos
		spr.kv.angles = <0,0,0>
		spr.kv.fadedist = -1
		spr.kv.rendercolor = rgbStr
		spr.kv.renderamt = 255
		spr.kv.framerate = "10.0"
		spr.SetValueForModelKey( $"sprites/glow_05.vmt" )
		spr.kv.scale = format( "%.2f", clamp( radius / 320.0, 0.5, 14.0 ) )
		spr.kv.spawnflags = 1
		spr.kv.GlowProxySize = 32.0
		spr.kv.HDRColorScale = format( "%.2f", clamp( 2.6 / max( 0.4, exponent ), 0.6, 5.0 ) )
		DispatchSpawn( spr )
		EntFireByHandle( spr, "ShowSprite", "", 0, null, null )
		spr.RemoveFromAllRealms()
		for( int rr = 0; rr <= 55; rr++ ) spr.AddToRealm( rr )
		ents.append( spr )
	} catch( eSpr ) {}

	asset fxAsset = $"xo_cockpit_dlight"
	if( colorId == 1 || colorId == 9 ) fxAsset = $"veh_interior_Dlight_red"
	else if( colorId == 3 || colorId == 4 || colorId == 6 || colorId == 7 ) fxAsset = $"interior_Dlight_blue_MED"
	try {
		entity fxEnt = StartParticleEffectInWorld_ReturnEntity( GetParticleSystemIndex( fxAsset ), pos, <0,0,0> )
		if( IsValid( fxEnt ) )
		{
			fxEnt.RemoveFromAllRealms()
			for( int rr = 0; rr <= 55; rr++ ) fxEnt.AddToRealm( rr )
			ents.append( fxEnt )
		}
	} catch( eFx ) {}
	return ents
}

void function FS_SendDynamicLightsToPlayer( entity p )
{
	if( !IsValid( p ) ) return
	bool is1v1Rpc = false
	try { is1v1Rpc = g_bIs1v1GameType() && Playlist() != ePlaylists.fs_scenarios } catch( eC ) {}
	if( !is1v1Rpc ) return
	foreach( FS_SavedDLight dl in s_custom.savedDynamicLights )
	{
		try { Remote_CallFunction_NonReplay( p, "ServerCallback_SpawnOrModifyClientSideDynamicLight", dl.pos, dl.ang, dl.color, dl.brightness, dl.exponent, clamp( dl.id, 0, 100 ).tointeger() ) }
		catch( eDl ) { printt( "[DLIGHT SEND ERR] id=" + dl.id + " -> " + eDl ) }
	}
}

bool function FS_BroadcastDynamicLight( FS_SavedDLight dl )
{
	bool is1v1Rpc = false
	try { is1v1Rpc = g_bIs1v1GameType() && Playlist() != ePlaylists.fs_scenarios } catch( eC ) {}
	bool rpcOk = false
	if( is1v1Rpc )
	{
		foreach( entity p in GetPlayerArray() )
		{
			if( !IsValid( p ) ) continue
			try {
				Remote_CallFunction_NonReplay( p, "ServerCallback_SpawnOrModifyClientSideDynamicLight", dl.pos, dl.ang, dl.color, dl.brightness, dl.exponent, clamp( dl.id, 0, 100 ).tointeger() )
				rpcOk = true
			}
			catch( eDl ) { printt( "[DLIGHT BCAST ERR] id=" + dl.id + " -> " + eDl ) }
		}
	}
	if( !rpcOk )
	{
		if( dl.brightness > 0.0 )
		{
			if( dl.fallbackEnts.len() == 0 )
				dl.fallbackEnts = FS_SpawnAirLightFallback( dl.pos, dl.color, dl.brightness, dl.exponent, null )
		}
		else
		{
			foreach( entity fe in dl.fallbackEnts ) if( IsValid( fe ) ) { try { fe.Destroy() } catch( eDf ) {} }
			dl.fallbackEnts.clear()
		}
	}
	return rpcOk
}

void function FS_TTV_OnPlayerConnected( entity player )
{
	FS_SpiderLabStop( "Подключение игрока" )
	player.SetMinimapZoomScale( s_custom.customMinimapZoom, 0.5 )
	string uid = player.GetPlatformUID()
	s_custom.knownPlayersByUID[ uid ] <- player.GetPlayerName()
	FS_PlayerState st = FS_GetState( player )
	st.monitorJoined = Time()
	st.monitorShots = 0
	st.monitorHits = 0
	st.monitorLastHit = 0
	st.monitorStreak = 0
	FS_MonitorRecord( "JOIN", player, FS_MonitorClean( player.GetPlayerName() ) )
	st.firstJoinGraceUntil = Time() + 25.0
	st.lastMotdSentTime = -99.0
	st.pendingMotdChat = false
	st.pendingMotdChatReadyAt = 0.0
	st.idleHidden = false
	st.specSwitchingRealm = false

	AddEntityCallback_OnDamaged( player, FS_Custom_OnPlayerDamaged )
	AddPlayerPressedForwardCallback( player, FS_TTV_OnMoveInput, 1 )
	AddPlayerPressedBackCallback( player, FS_TTV_OnMoveInput, 1 )
	AddPlayerPressedLeftCallback( player, FS_TTV_OnMoveInput, 1 )
	AddPlayerPressedRightCallback( player, FS_TTV_OnMoveInput, 1 )

	if( FS_IsOwner( player ) )
	{
		st.adminObs = true
		st.adminNoclip = true
		st.adminWatchAll = false
		st.adminGod = false
		st.adminInvis = true
		st.adminRealmExcluded = true
		st.combatRealm = 1
		st.desiredCombatRealm = 1
		FS_SetRealmForPlayer( player, 1 )
		FS_EnsureRealmDoors( 1 )
		SetTeam( player, st.soloTeam )
		FS_TTV_EnterAdminObs( player, true, false, true )
	}
	else
	{
		if( s_custom.endRoundSpidersActive )
		{
			st.siegeMember = false
			st.siegeOut = true
			st.mode = MODE_DM
			FS_SetRealmForPlayer( player, 1 )
			return
		}
		st.adminObs = false; st.adminNoclip = false; st.adminWatchAll = false; st.adminGod = false; st.adminInvis = false
		st.adminRealmExcluded = false
		FS_ForceClearInvincible( player )
		FS_SetAdminNoTarget( player, false )
		try { player.e.noOwnerFriendlyFire = false } catch( eNfC ) {}
		if( !player.IsPhaseShifted() ) { try { player.Solid() } catch( eSolC ) {} }
		try { EnablePlayerCollision( player ) } catch( eEc ) {}
		FS_SetPlayerContentsPeaceful( player, false )

		if( s_custom.activeEvent == "jumppad" || s_custom.activeEvent == "chaos" ) { st.combatRealm = 1; st.desiredCombatRealm = 1 }
		else
		{
			int prevRealmCnt = s_custom.activeCombatRealms.len()
			int joinR = FS_PickPopulatedRealmForNewcomer( st.preferActiveRealm )
			st.combatRealm = joinR
			st.desiredCombatRealm = joinR
			bool earlyRoundBurst = FS_PatchOn( 34 ) && ( GetGameState() < eGameState.Playing || file.tdmState != eTDMState.IN_PROGRESS || ( s_custom.roundActualStartTime > 0.0 && ( Time() - s_custom.roundActualStartTime ) <= 35.0 ) )
			FS_RebalanceCombatRealms( false )
			if( earlyRoundBurst && s_custom.activeCombatRealms.len() > prevRealmCnt )
				FS_RebalanceCombatRealms( false, true )
		}
		FS_SetRealmForPlayer( player, st.combatRealm )
		FS_EnsureRealmDoors( st.combatRealm )
		SetTeam( player, st.soloTeam )
	}

	thread function() : ( player )
	{
		if( !IsValid( player ) ) return
		player.EndSignal( "OnDestroy" )
		wait 1.2
		if( !IsValid( player ) ) return
		FS_SendDynamicLightsToPlayer( player )
		FS_PlayerState motdSt = FS_GetState( player )
		if( ( Time() - motdSt.lastMotdSentTime ) > 10.0 )
		{
			motdSt.lastMotdSentTime = Time()
			Remote_CallFunction_UI( player, "UI_Callback_MOTD", true )
			FS_QueuePostMotdChat( player )
		}
	}()
}

void function FS_TTV_OnMoveInput( entity player )
{
	if( !IsValid( player ) ) return
	string uid = player.GetPlatformUID()
	if( uid in s_custom.playersByUID )
	{
		FS_PlayerState st = s_custom.playersByUID[ uid ]
		float now = Time()
		st.lastActiveInputTime = now
		st.lastMoveTime = now
		st.afkWarned = false
		if( st.pendingMotdChat && now >= st.pendingMotdChatReadyAt )
			FS_SendPostMotdChatNow( player )
		if( st.idleHidden && ( now - st.idleHiddenEnteredAt >= 0.25 ) )
			thread FS_WakeFromIdleHidden( player )
	}
}

void function FS_TTV_OnPlayerDisconnected( entity player )
{
	FS_SpiderLabStop( "Отключение игрока" )
	if( !IsValid( player ) ) return
	if( s_custom.monitorEnabled ) FS_MonitorRecord( "LEAVE", player, FS_MonitorMode( player ) )
	if( FS_IsOwner( player ) && s_custom.labActive != 0 ) FS_LabCloseAll()
	FS_GetState( player ).labRealm = 0
	if( s_custom.endRoundSpidersActive ) FS_GetState( player ).siegeOut = true
	if( FS_IsPlayerSpectating( player ) )
		FS_ExitSpectateSafe( player, false, true )
	FS_DetachObserversOfTarget( player, true )
	string uid = player.GetPlatformUID()
	if( uid == OWNER_UID && s_custom.adminGlobalWH )
		s_custom.adminGlobalWH = false
	FS_TDM_HandlePlayerLeave( player, true )
	FS_Duel_HandlePlayerLeave( player, true )
	if( s_custom.zip1v1Active ) FS_Zip1v1_HandlePlayerLeave( player, true )
	FS_CleanupPlayerWeather( uid )
	if( uid in s_custom.playersByUID )
	{
		FS_PlayerState dst = s_custom.playersByUID[ uid ]
		FS_ClearPlayerTronAndPortals( dst )
	}

	if( uid in s_custom.playersByUID ) { FS_FreeTeamSlot( s_custom.playersByUID[ uid ].soloTeam ); delete s_custom.playersByUID[ uid ] }
	if( uid in weaponlist ) delete weaponlist[ uid ]
	if( uid in skilllist ) delete skilllist[ uid ]
	if( uid in s_custom.lockedCharChoice ) delete s_custom.lockedCharChoice[ uid ]
	if( uid in s_custom.lockedCharSkinIdx ) delete s_custom.lockedCharSkinIdx[ uid ]
	if( uid in s_custom.lockedWeaponSkinIdx ) delete s_custom.lockedWeaponSkinIdx[ uid ]
	if( uid in s_custom.lockedMeleeByUID ) delete s_custom.lockedMeleeByUID[ uid ]
	if( uid in s_custom.lastDeathOriginByUID ) delete s_custom.lastDeathOriginByUID[ uid ]
	if( uid in s_custom.autoFillCandidateEnd ) delete s_custom.autoFillCandidateEnd[ uid ]
	if( uid in s_custom.chatCmdRate ) delete s_custom.chatCmdRate[ uid ]
	if( uid in s_custom.frozenUIDs ) delete s_custom.frozenUIDs[ uid ]
	if( uid in s_custom.lastUnstuckTime ) delete s_custom.lastUnstuckTime[ uid ]
	if( uid in s_custom.msgSeq ) delete s_custom.msgSeq[ uid ]
	if( uid in s_custom.lastUsingPad ) delete s_custom.lastUsingPad[ uid ]
	if( uid in s_custom.lastPadBoostTime ) delete s_custom.lastPadBoostTime[ uid ]
	// [PATCH P18 BEGIN]
	if( FS_PatchOn( 18 ) )
	{
		if( uid in s_custom.lastActiveCmdTime ) delete s_custom.lastActiveCmdTime[ uid ]
		if( uid in s_custom.lastZipAttachTime ) delete s_custom.lastZipAttachTime[ uid ]
		if( uid in s_custom.savedJumpPadTac ) delete s_custom.savedJumpPadTac[ uid ]
		if( uid in s_custom.chaosSavedStates ) delete s_custom.chaosSavedStates[ uid ]
	}
	// [PATCH P18 END]

	FS_RebalanceCombatRealms( true )
}

array<LocPair> function FS_TTV_GetConstructionIndoorSpawns()
{
	return [
		NewLocPair(<2252.6, 5764.9, -3408.0>, <0, -156.9, 0>),
		NewLocPair(<1187.4, 4628.0, -3408.0>, <0, 49.5, 0>),
		NewLocPair(<1160.2, 4492.5, -3408.0>, <0, 2.8, 0>),
		NewLocPair(<2246.9, 4399.0, -3408.0>, <0, 134.7, 0>),
		NewLocPair(<2379.6, 4628.0, -3408.0>, <0, 134.0, 0>),
		NewLocPair(<2338.9, 5651.2, -3408.0>, <0, -177.7, 0>),
		NewLocPair(<1200.0, 5551.0, -3408.0>, <0, -58.8, 0>),
		NewLocPair(<1155, 5460, -3552>, <0, -62, 0>),
		NewLocPair(<2262, 4710, -3552>, <0, 60, 0>),
		NewLocPair(<1142, 5067, -3351>, <0, 18, 0>)
	]
}

array<LocPair> function FS_TTV_GetConstructionRoofSpawns()
{
	return [
		NewLocPair(<1233, 5027, -3152>, <0, 55, 0>),
		NewLocPair(<1552, 5547, -3151>, <0, -166, 0>),
		NewLocPair(<1313, 4450, -2990>, <0, 50, 0>)
	]
}

array<LocPair> function FS_TTV_GetConstructionSpawns()
{
	array<LocPair> list = FS_TTV_GetConstructionIndoorSpawns()
	list.extend( FS_TTV_GetConstructionRoofSpawns() )
	return list
}

array<LocPair> function FS_TTV_GetTTVIndoorSpawns()
{
	array<LocPair> list = [
		NewLocPair(<9420, 5528, -4236>, <0, 90, 0>),
		NewLocPair(<9762, 5399, -4295>, <0, 180, 0>),
		NewLocPair(<9448, 5804, -4000>, <0, 0, 0>),
		NewLocPair(<9862, 5561, -3832>, <0, 180, 0>),
		NewLocPair(<9652, 5982, -3696>, <0, -90, 0>),
		NewLocPair(<9761, 5975, -3696>, <0, -135, 0>),
		NewLocPair(<9808, 5893, -3696>, <0, -160, 0>),
		NewLocPair(<9977.2, 5367.9, -4296.0>, <0, 117.1, 0>),
		NewLocPair(<9398.7, 5567.6, -4296.0>, <0, 105.0, 0>),
		NewLocPair(<9205.4, 5142.1, -4096.0>, <0, 72.4, 0>),
		NewLocPair(<9371.0, 5730.1, -4096.0>, <0, -0.3, 0>),
		NewLocPair(<9842.9, 5872.5, -3896.0>, <0, -161.2, 0>)
	]
	if( s_custom.ttvIndoorDoorSpawns.len() > 0 ) list.extend( s_custom.ttvIndoorDoorSpawns )
	return list
}

array<LocPair> function FS_TTV_GetTTVOutdoorSpawns()
{
	return [
		NewLocPair(<9864, 5498, -3568>, <0, 180, 0>),
		NewLocPair(<9800, 5347, -3507>, <0, 134, 0>),
		NewLocPair(<9761, 5980, -4250>, <0, 135, 0>),
		NewLocPair(<9043, 5866, -4171>, <0, 90, 0>),
		NewLocPair(<9420, 5040, -4236>, <0, 90, 0>),
		NewLocPair(<10120, 5580, -4236>, <0, 180, 0>)
	]
}

array<LocPair> function FS_TTV_GetCoreSpawns()
{
	if( s_custom.activeArena == "construction" ) return FS_TTV_GetConstructionSpawns()
	array<LocPair> all = FS_TTV_GetTTVIndoorSpawns()
	all.extend( FS_TTV_GetTTVOutdoorSpawns() )
	return all
}

void function FS_TTV_ApplyLocationSpawns()
{
	if( file.selectedLocation.name == "TTV Building" )
	{
		if( s_custom.bIsZoneBig && ( "Capitol City" in file.locationSettingsMap ) )
			file.selectedLocation.spawns = clone file.locationSettingsMap[ "Capitol City" ].spawns
		else
			file.selectedLocation.spawns = FS_TTV_GetCoreSpawns()
	}
}

LocPair function FS_TTV_GetSpawnForPlayer( entity player )
{
	if( IsValid( player ) )
	{
		FS_PlayerState st = FS_GetState( player )
		if( st.mode == MODE_REST ) return FS_TTV_GetCoreSpawns().getrandom()
		if( st.mode == MODE_DUEL )
		{
			// [PATCH P20 BEGIN]
			if( FS_PatchOn( 20 ) && ( st.activeDuelId in s_custom.activeDuels ) )
			{
				if( s_custom.activeDuels[ st.activeDuelId ].arena == "construction" )
					return FS_TTV_GetConstructionSpawns().getrandom()
				return FS_TTV_GetTTVIndoorSpawns().getrandom()
			}
			// [PATCH P20 END]
			return FS_TTV_GetCoreSpawns().getrandom()
		}
		if( s_custom.bRespawnNearDeath && FS_IsZoneExpanded() ) return FS_GetNearSpawnLocation( player )
	}
	return Flowstate_GetBestSpawnPointFFA( player )
}

int function FS_CountDMPlayersInRealm( int realm, entity excludePlayer = null )
{
	int c = 0
	foreach( string uid, FS_PlayerState st in s_custom.playersByUID )
	{
		if( !IsValid( st.player ) || st.player == excludePlayer ) continue
		if( st.adminObs || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded || st.idleHidden || FS_IsPlayerSpectating( st.player ) ) continue
		if( st.mode == MODE_DM && st.combatRealm == realm ) c++
	}
	return c
}

void function FS_TTV_PreRespawnCleanup( entity player )
{
	if( !IsValid( player ) ) return
	if( FS_IsPlayerSpectating( player ) ) return
	FS_PlayerState st = FS_GetState( player )
	if( st.adminObs || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded || st.idleHidden ) return
	if( st.mode != MODE_DM || s_custom.activeEvent == "jumppad" || s_custom.activeEvent == "chaos" || s_custom.zip1v1Active ) return
	// [PATCH P32 BEGIN]
	if( FS_PatchOn( 32 ) && s_custom.endRoundSpidersActive ) return
	// [PATCH P32 END]

	FS_RebalanceCombatRealms( false )
	int rCount = s_custom.activeCombatRealms.len()
	if( rCount <= 1 )
	{
		int soleR = ( rCount == 1 ) ? s_custom.activeCombatRealms[ 0 ] : 1
		if( st.combatRealm != soleR )
		{
			st.prevCombatRealm = st.combatRealm
			st.lastRealmSwapTime = Time()
			st.combatRealm = soleR; st.desiredCombatRealm = soleR
			FS_DetachObserversOfTarget( player, true )
			FS_SetRealmForPlayer( player, soleR ); FS_EnsureRealmDoors( soleR )
		}
		return
	}

	bool isCon = ( s_custom.activeArena == "construction" )
	int minKeep = isCon ? 4 : 3
	int idealMax = isCon ? 9 : 6
	if( s_custom.customRealmSize > 0 )
	{
		int maxP = clamp( s_custom.customRealmSize, 3, 15 ).tointeger()
		idealMax = maxP + 1
		minKeep = maxint( 2, minint( 3, maxP / 2 ) )
	}

	table<int, int> liveC = {}
	int minPopC = 999
	int minPopR = -1
	int emptyR = -1
	array<int> minPopRealms = []
	foreach( int r in s_custom.activeCombatRealms )
	{
		int c = FS_CountDMPlayersInRealm( r, player )
		liveC[ r ] <- c
		if( c == 0 && emptyR == -1 ) emptyR = r
		if( c > 0 )
		{
			if( c < minPopC ) { minPopC = c; minPopRealms = [ r ] }
			else if( c == minPopC ) { minPopRealms.append( r ) }
		}
	}
	if( minPopRealms.len() > 0 ) minPopR = minPopRealms.getrandom()

	int curR = st.combatRealm
	int curC = ( curR in liveC ) ? liveC[ curR ] : 0
	int curTotal = curC + 1
	int targetR = -1
	string moveTitle = "LOBBY BALANCED"
	float now = Time()

	if( !( curR in liveC ) )
	{
		if( minPopR != -1 && minPopR != curR ) targetR = minPopR
		else if( s_custom.activeCombatRealms[ 0 ] != curR ) targetR = s_custom.activeCombatRealms[ 0 ]
	}
	else if( curC == 0 )
	{
		if( minPopR != -1 && minPopR != curR ) targetR = minPopR
	}
	else if( minPopR != -1 && minPopR != curR && minPopC < minKeep && curC >= minKeep )
	{
		targetR = minPopR
	}
	else if( emptyR != -1 && emptyR != curR && curC >= minKeep )
	{
		targetR = emptyR
	}
	else if( st.desiredCombatRealm != curR && ( st.desiredCombatRealm in liveC ) && curC >= minKeep )
	{
		targetR = st.desiredCombatRealm
	}

	if( targetR == -1 && minPopR != -1 && minPopR != curR && ( curTotal >= minPopC + 2 ) )
		targetR = minPopR

	if( targetR == -1 && ( now - st.lastRealmSwapTime >= 16.0 ) && RandomIntRange( 1, 100 ) <= 55 )
	{
		if( curC >= minKeep )
		{
			array<int> swapCands = []
			array<int> freshCands = []
			foreach( int r in s_custom.activeCombatRealms )
			{
				if( r == curR ) continue
				int rc = liveC[ r ]
				if( rc > 0 && rc <= minint( idealMax - 1, curTotal ) )
				{
					swapCands.append( r )
					if( r != st.prevCombatRealm ) freshCands.append( r )
				}
			}
			if( freshCands.len() > 0 ) swapCands = freshCands
			if( swapCands.len() > 0 )
			{
				targetR = swapCands.getrandom()
				moveTitle = "REALM SHUFFLE"
			}
		}
		// [PATCH P08 BEGIN]
		else if( !FS_PatchOn( 8 ) && curTotal == minKeep && minPopC >= minKeep && ( now - s_custom.lastSplitShuffleTime >= 10.0 ) )
		// [PATCH P08 END]
		{
			array<int> swapRealms = []
			array<int> freshRealms = []
			foreach( int r in s_custom.activeCombatRealms )
			{
				if( r != curR && liveC[ r ] >= minKeep && liveC[ r ] < idealMax )
				{
					swapRealms.append( r )
					if( r != st.prevCombatRealm ) freshRealms.append( r )
				}
			}
			if( freshRealms.len() > 0 ) swapRealms = freshRealms
			if( swapRealms.len() > 0 )
			{
				s_custom.lastSplitShuffleTime = now
				targetR = swapRealms.getrandom()
				moveTitle = "REALM SHUFFLE"
			}
		}
	}

	if( targetR == -1 || targetR == curR ) return

    st.prevCombatRealm = curR
    st.lastRealmSwapTime = now
    st.combatRealm = targetR
    st.desiredCombatRealm = targetR
    FS_DetachObserversOfTarget( player, true )
    FS_SetRealmForPlayer( player, targetR )
    FS_EnsureRealmDoors( targetR )
    if( FS_PatchOn( 39 ) )
    {
        FS_DiagLog( 39, "REALM_SILENT_MOVE", format( "%s moved R#%d -> R#%d (%s, HUD suppressed)", player.GetPlayerName(), curR, targetR, moveTitle ) )
    }
    else
    {
        FS_EventHUD( player, eMsgUI.BIG, moveTitle, format( "Moved to Combat Realm #%d", targetR ), 2.5 )
    }
}

void function FS_StripAutoRegenPassives( entity player )
{
	if( !IsValid( player ) || !player.IsPlayer() ) return
	foreach( int pas in [ ePassives.PAS_PILOT_BLOOD, ePassives.PAS_OCTANE, ePassives.PAS_BATTERY_POWERED ] )
	{
		if( player.HasPassive( pas ) )
		{
			try { TakePassive( player, pas ) } catch( ePas ) {}
		}
	}
}

void function FS_TTV_OnPostRespawn( entity player )
{
	if( !IsValid( player ) ) return
	FS_StripAutoRegenPassives( player )
	FS_PlayerState st = FS_GetState( player )

    st.stimSpeedApplied = false
    if( !( s_custom.zip1v1Active && st.zip1v1Realm != -1 && st.lastHighlightTag == "zip_wh" ) )
        st.lastHighlightTag = ""
    if( st.movementVarsDirty && !s_custom.modSpeed && !s_custom.modVampDyn && s_custom.activeEvent != "jumppad" )
    {
        if( FS_PatchOn( 36 ) ) FS_ResetPlayerSettingsSafe( player )
        else FS_ClearMovementClassVars( player )
    }

	if( st.adminObs )
	{
		FS_ClearAkimboForPlayer( player )
		if( st.adminInvis ) player.MakeInvisible(); else player.MakeVisible()
		FS_ForceMakeInvincible( player )
		player.SetPlayerNetBool( "hasDeathFieldImmunity", true )
		FS_SetAdminNoTarget( player, true ); FS_ClearAdminHighlight( player ); FS_GiveAdminEmptyHands( player )
		if( st.adminNoclip ) player.SetPhysics( MOVETYPE_NOCLIP )
		if( st.adminWatchAll ) FS_ClearRealmsAndAddPlayerToAllRealms( player )
		player.SetMinimapZoomScale( s_custom.customMinimapZoom, 0.5 )
		player.Signal( "FSOnRespawned" )
		return
	}

	if( st.idleHidden || player.p.isSpectating )
	{
		player.Signal( "FSOnRespawned" )
		return
	}

	bool in1v1Post = ( st.mode == MODE_DUEL ) || ( s_custom.zip1v1Active && st.zip1v1Realm != -1 )
	if( st.adminGod )
	{
		FS_ForceMakeInvincible( player )
		player.SetPlayerNetBool( "hasDeathFieldImmunity", true )
		FS_SetAdminNoTarget( player, true )
		if( st.adminInvis ) player.MakeInvisible(); else player.MakeVisible()
	}
	else
	{
		if( in1v1Post )
		{
			player.Signal( "FS_CancelFairSpawn" )
			st.inFairSpawn = false; st.fairSpawnEnd = 0.0
			FS_ForceClearInvincible( player )
		}
		else
		{
			if( st.inFairSpawn && Time() > st.fairSpawnEnd ) { st.inFairSpawn = false; st.fairSpawnEnd = 0.0 }
			if( !st.inFairSpawn && st.mode != MODE_REST ) FS_ForceClearInvincible( player )
		}
		FS_SetAdminNoTarget( player, false )
		try { player.e.noOwnerFriendlyFire = false } catch( eNf ) {}
		player.SetPlayerNetBool( "hasDeathFieldImmunity", ( st.mode == MODE_REST || st.mode == MODE_TDM || st.mode == MODE_DUEL || player.IsNoclipping() ) )
	}

	if( st.mode != MODE_REST )
	{
		if( !player.IsPhaseShifted() ) { try { player.Solid() } catch( eSp ) {} }
	}

	if( st.mode == MODE_TDM && st.activeTdmId in s_custom.activeTdmMatches )
	{
		FS_TdmMatch m = s_custom.activeTdmMatches[ st.activeTdmId ]
		FS_SetRealmForPlayer( player, m.realm ); SetTeam( player, st.activeTdmTeam )
		try { EnablePlayerCollision( player ) } catch( eEpT ) {}
		FS_SetPlayerContentsPeaceful( player, false )
	}
	else if( st.mode == MODE_DUEL && st.activeDuelId in s_custom.activeDuels )
	{
		FS_DuelMatch d = s_custom.activeDuels[ st.activeDuelId ]
		FS_SetRealmForPlayer( player, d.realm ); SetTeam( player, st.soloTeam )
		try { EnablePlayerCollision( player ) } catch( eEpD ) {}
		FS_SetPlayerContentsPeaceful( player, false )
	}
	else if( st.mode == MODE_REST )
	{
		FS_SetRealmForPlayer( player, REALM_REST ); SetTeam( player, st.soloTeam ); FS_SetPlayerContentsPeaceful( player, true )
	}
	else if( st.mode == MODE_SHADOWBAN )
	{
		FS_SetRealmForPlayer( player, REALM_SHADOWBAN ); SetTeam( player, st.soloTeam ); FS_SetPlayerContentsPeaceful( player, false )
	}
	else if( s_custom.zip1v1Active && st.zip1v1Realm != -1 )
	{
		FS_SetRealmForPlayer( player, st.zip1v1Realm )
		FS_EnsureRealmDoors( st.zip1v1Realm, "ttv" )
		SetTeam( player, st.soloTeam )
		try { EnablePlayerCollision( player ) } catch( eEpZ ) {}
		FS_SetPlayerContentsPeaceful( player, false )
	}
	else
	{
		// [PATCH P32 BEGIN]
		if( ( s_custom.activeEvent == "jumppad" || ( FS_PatchOn( 32 ) && s_custom.endRoundSpidersActive ) ) && !st.adminGod && !st.adminInvis && !st.adminNoclip && !st.adminRealmExcluded ) st.combatRealm = 1
		// [PATCH P32 END]
		if( !st.adminGod && !st.adminInvis && !st.adminWatchAll ) FS_SetRealmForPlayer( player, st.combatRealm )
		SetTeam( player, st.soloTeam )
		if( s_custom.adminNoCollision || s_custom.activeEvent == "jumppad" || s_custom.activeEvent == "chaos" || s_custom.modPinball || s_custom.modKick || s_custom.modPingPong )
			DisablePlayerCollision( player )
		else
		{
			try { EnablePlayerCollision( player ) } catch( eEp ) {}
			FS_SetPlayerContentsPeaceful( player, false )
		}
	}

    if( LoadoutSlot_IsReady( ToEHI( player ), Loadout_CharacterClass() ) )
    {
        ItemFlavor currentChar = LoadoutSlot_GetItemFlavor( ToEHI( player ), Loadout_CharacterClass() )
        array<ItemFlavor> legSkins = FS_ReturnAllLegendarySkinsForCharacter( currentChar )
        if( legSkins.len() > 0 )
        {
            string uid = player.GetPlatformUID()
            int skinIdx = RandomInt( legSkins.len() )
            if( st.mode == MODE_TDM ) skinIdx = st.tdmSkinIdx % legSkins.len()
            else if( uid in s_custom.lockedCharSkinIdx && s_custom.lockedCharSkinIdx[ uid ] >= 0 ) skinIdx = s_custom.lockedCharSkinIdx[ uid ] % legSkins.len()
            else if( FS_PatchOn( 44 ) && legSkins.len() > 1 )
            {
                int cIdx = file.characters.find( currentChar )
                if( ( cIdx in st.lastRandSkinIdxByChar ) && skinIdx == st.lastRandSkinIdxByChar[ cIdx ] )
                    skinIdx = ( skinIdx + RandomIntRange( 1, legSkins.len() ) ) % legSkins.len()
                st.lastRandSkinIdxByChar[ cIdx ] <- skinIdx
            }
            FS_ApplyCharacterSkinFixed( player, legSkins[ skinIdx ] )
        }
    }

    if( FS_PatchOn( 38 ) && s_custom.zip1v1Active && st.zip1v1Realm != -1 && ( st.zip1v1Realm in s_custom.zip1v1BoutWhOff ) && !s_custom.zip1v1BoutWhOff[ st.zip1v1Realm ] )
        FS_RefreshPlayerHighlight( player )

    if( FlowState_ChosenCharacter() > 10 && !flowstateSettings.give_random_custom_models_toall ) SetPlayerCustomModel( player, FlowState_ChosenCharacter() )
    FS_ApplyChosenTactical( player )
	if( FS_HasAnyActiveFun() && st.mode != MODE_TDM && ( st.mode != MODE_REST || s_custom.activeEvent == "chaos" ) ) FS_ApplyEventToPlayer( player )
	else if( s_custom.globalGravityScale != 1.0 && !st.adminObs ) FS_ApplyGravityScaleToPlayer( player, s_custom.globalGravityScale )

	FS_ApplyPunishmentsOnPlayer( player )
	player.SetMinimapZoomScale( s_custom.customMinimapZoom, 0.5 )
	st.lastPos = player.GetOrigin(); st.lastEyeYaw = player.EyeAngles().y; st.lastEyePitch = player.EyeAngles().x
	st.lastCampAnchor = player.GetOrigin(); st.campIdleTime = 0.0; st.campWarned = false; st.campLit = false; st.lastCombatTime = Time()
	player.Signal( "FSOnRespawned" )
}

void function FS_SetPlayerContentsPeaceful( entity player, bool peaceful )
{
	if( !IsValid( player ) ) return
	if( peaceful || s_custom.adminNoCollision ) player.kv.contents = CONTENTS_BULLETCLIP | CONTENTS_MONSTERCLIP | CONTENTS_HITBOX | CONTENTS_BLOCKLOS | CONTENTS_PHYSICSCLIP
	else player.kv.contents = CONTENTS_PLAYERCLIP | CONTENTS_BULLETCLIP | CONTENTS_MONSTERCLIP | CONTENTS_HITBOX | CONTENTS_BLOCKLOS | CONTENTS_PHYSICSCLIP
}

// ============================================================================
// REALM BALANCER & SOFT SBMM
// ============================================================================
float function FS_GetSBMMScore( FS_PlayerState st )
{
	int fights = st.sessionKills + st.sessionDeaths
	if( fights < 3 ) return 100.0
	float kd = getkd( st.sessionKills, st.sessionDeaths )
	float avgDmg = float( st.sessionDamage ) / float( maxint( 1, st.sessionDeaths + 1 ) )
	return kd * 100.0 + avgDmg * 0.1
}

int function FS_SortFightersSBMM( FS_PlayerState a, FS_PlayerState b )
{
	float sa = FS_GetSBMMScore( a ); float sb = FS_GetSBMMScore( b )
	if( sa > sb ) return -1; if( sa < sb ) return 1; return 0
}

int function FS_GetHottestCombatRealm()
{
	int bestR = 1
	float bestScore = -1.0
	foreach( int r in s_custom.activeCombatRealms )
	{
		float act = ( r in s_custom.realmActivity ) ? s_custom.realmActivity[ r ] : 0.0
		int cnt = FS_CountDMPlayersInRealm( r )
		float sc = act + float( cnt ) * 2.5
		if( sc > bestScore ) { bestScore = sc; bestR = r }
	}
	return bestR
}

int function FS_PickPopulatedRealmForNewcomer( bool preferHot )
{
	array<int> populated = []
	foreach( int r in s_custom.activeCombatRealms )
	{
		if( FS_CountDMPlayersInRealm( r ) > 0 ) populated.append( r )
	}
	if( populated.len() == 0 ) return 1
	if( preferHot )
	{
		int bestR = populated[ 0 ]
		float bestSc = -1.0
		foreach( int r in populated )
		{
			float act = ( r in s_custom.realmActivity ) ? s_custom.realmActivity[ r ] : 0.0
			float sc = act + float( FS_CountDMPlayersInRealm( r ) ) * 2.5
			if( sc > bestSc ) { bestSc = sc; bestR = r }
		}
		return bestR
	}
	int minR = populated[ 0 ]
	int minC = 999
	foreach( int r in populated )
	{
		int c = FS_CountDMPlayersInRealm( r )
		if( c < minC ) { minC = c; minR = r }
	}
	return minR
}

void function FS_CheckAndMergeSmallRealms( float now )
{
	if( s_custom.activeEvent == "jumppad" || s_custom.activeEvent == "chaos" || s_custom.zip1v1Active ) return
	// [PATCH P32 BEGIN]
	if( FS_PatchOn( 32 ) && s_custom.endRoundSpidersActive ) return
	// [PATCH P32 END]

	bool isCon = ( s_custom.activeArena == "construction" )
	int minKeep = isCon ? 4 : 3
	if( s_custom.customRealmSize > 0 ) minKeep = maxint( 2, minint( s_custom.customRealmSize / 2 + 1, minKeep ) )

	table<int, bool> activeSet = {}
	foreach( int ar in s_custom.activeCombatRealms ) activeSet[ ar ] <- true
	int fallbackR = ( s_custom.activeCombatRealms.len() > 0 ) ? s_custom.activeCombatRealms[ 0 ] : 1

	table<int, array<FS_PlayerState> > liveByRealm = {}
	foreach( string uid, FS_PlayerState st in s_custom.playersByUID )
	{
		if( st.labRealm != 0 || !IsValid( st.player ) || st.adminObs || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded || st.idleHidden || FS_IsPlayerSpectating( st.player ) ) continue
		if( st.mode != MODE_DM ) continue
		if( !( st.combatRealm in liveByRealm ) ) liveByRealm[ st.combatRealm ] <- []
		liveByRealm[ st.combatRealm ].append( st )
	}

	array<int> popRealms = []
	foreach( int r, array<FS_PlayerState> lst in liveByRealm )
		if( lst.len() > 0 ) popRealms.append( r )

	bool hasOutOfActive = false
	bool hasOverPop = false
	foreach( int r in popRealms )
	{
		if( !( r in activeSet ) ) hasOutOfActive = true
		else if( liveByRealm[ r ].len() >= ( minKeep + 1 ) ) hasOverPop = true
	}

	array<int> staleKeys = []
	foreach( int r, float t0 in s_custom.realmLowSince )
	{
		bool inAct = ( r in activeSet )
		bool validLow = ( r in liveByRealm ) && ( liveByRealm[ r ].len() > 0 ) && ( !inAct || ( popRealms.len() > 1 && liveByRealm[ r ].len() < minKeep ) )
		if( !validLow ) staleKeys.append( r )
	}
	foreach( int r in staleKeys )
	{
		if( r in s_custom.realmLowSince ) delete s_custom.realmLowSince[ r ]
		if( r in s_custom.realmLowWarned ) delete s_custom.realmLowWarned[ r ]
		if( r in s_custom.realmLowLastCount ) delete s_custom.realmLowLastCount[ r ]
	}

	if( popRealms.len() <= 1 && !hasOutOfActive ) return

	foreach( int r, array<FS_PlayerState> lst in liveByRealm )
	{
		int cnt = lst.len()
		bool inAct = ( r in activeSet )
		if( cnt <= 0 ) continue
		if( inAct && ( popRealms.len() <= 1 || cnt >= minKeep ) ) continue

		int dstR = -1
		int bestDstC = 999
		foreach( int cand in s_custom.activeCombatRealms )
		{
			if( cand == r ) continue
			int cc = ( cand in liveByRealm ) ? liveByRealm[ cand ].len() : 0
			if( cc >= minKeep && cc < bestDstC ) { bestDstC = cc; dstR = cand }
		}
		if( dstR == -1 )
		{
			int bestPopC = -1
			foreach( int cand in s_custom.activeCombatRealms )
			{
				if( cand == r ) continue
				int cc = ( cand in liveByRealm ) ? liveByRealm[ cand ].len() : 0
				if( cc > bestPopC || ( cc == bestPopC && cand == fallbackR ) ) { bestPopC = cc; dstR = cand }
			}
		}
		if( dstR == -1 && r != fallbackR ) dstR = fallbackR
		if( dstR == -1 || dstR == r ) continue

		if( !( r in s_custom.realmLowSince ) || ( FS_PatchOn( 34 ) && ( r in s_custom.realmLowLastCount ) && cnt > s_custom.realmLowLastCount[ r ] ) )
		{
			s_custom.realmLowSince[ r ] <- now
			if( r in s_custom.realmLowWarned ) delete s_custom.realmLowWarned[ r ]
		}
		s_custom.realmLowLastCount[ r ] <- cnt
		float elapsed = now - s_custom.realmLowSince[ r ]
		float waitLimit = 12.0
		if( cnt == 1 )
		{
			waitLimit = ( inAct && hasOverPop ) ? 12.0 : ( inAct ? 1.5 : 0.5 )
		}
		else if( cnt == 2 )
		{
			waitLimit = ( inAct && hasOverPop ) ? 18.0 : ( !inAct ? 12.0 : 6.0 )
		}
		else
		{
			waitLimit = ( FS_PatchOn( 34 ) && inAct && hasOverPop ) ? 18.0 : 14.0
		}

		// [PATCH P16 BEGIN]
		if( FS_PatchOn( 16 ) && cnt >= 2 )
		{
			bool anyInActiveFight = false
			foreach( FS_PlayerState fst in lst )
			{
				if( IsValid( fst.player ) && IsAlive( fst.player ) && ( now - fst.lastCombatTime < 5.0 ) )
				{
					anyInActiveFight = true
					break
				}
			}
			if( anyInActiveFight )
			{
				s_custom.realmLowSince[ r ] <- now - max( 0.0, waitLimit - 4.0 )
				continue
			}
		}
		// [PATCH P16 END]

		if( cnt >= 2 && elapsed >= max( 0.5, waitLimit - 3.0 ) && !( r in s_custom.realmLowWarned ) )
		{
			s_custom.realmLowWarned[ r ] <- now
			foreach( FS_PlayerState st in lst )
			{
				if( IsValid( st.player ) )
					Message( st.player, "REALM MERGING (3s)", format( "Moving to Realm #%d!", dstR ), 2.5 )
			}
		}

		if( elapsed >= waitLimit )
		{
			foreach( FS_PlayerState st in clone lst )
			{
				entity p = st.player
				if( !IsValid( p ) ) continue
				st.prevCombatRealm = st.combatRealm
				st.lastRealmSwapTime = now
				st.combatRealm = dstR
				st.desiredCombatRealm = dstR
				FS_DetachObserversOfTarget( p, true )
				FS_SetRealmForPlayer( p, dstR )
				FS_EnsureRealmDoors( dstR )
				if( IsAlive( p ) )
				{
					TpPlayerToSpawnPoint( p )
					PlayerRestoreHP( p, 100, 125 )
					thread Flowstate_GrantSpawnImmunity( p, 3.5 )
				}
				Message( p, "REALM MERGED", format( "Moved to populated Realm #%d!", dstR ), 3.5 )
			}
			if( r in s_custom.realmLowSince ) delete s_custom.realmLowSince[ r ]
			if( r in s_custom.realmLowWarned ) delete s_custom.realmLowWarned[ r ]
			if( r in s_custom.realmLowLastCount ) delete s_custom.realmLowLastCount[ r ]
			FS_RebalanceCombatRealms( false )
			return
		}
	}
}

void function FS_RebalanceCombatRealms( bool checkLoneImmediate, bool forceMoveNow = false )
{
	if( s_custom.activeEvent == "jumppad" || s_custom.activeEvent == "chaos" || s_custom.zip1v1Active ) return
	// [PATCH P32 BEGIN]
	if( FS_PatchOn( 32 ) && s_custom.endRoundSpidersActive ) return
	// [PATCH P32 END]

	array<FS_PlayerState> fighters = []
	foreach( string uid, FS_PlayerState st in s_custom.playersByUID )
	{
		if( st.labRealm != 0 || !IsValid( st.player ) || st.adminObs || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded || st.idleHidden || FS_IsPlayerSpectating( st.player ) ) continue
		if( st.mode == MODE_DM ) fighters.append( st )
	}

	int N = fighters.len()
	bool isCon = ( s_custom.activeArena == "construction" )
	int curR = maxint( 1, s_custom.activeCombatRealms.len() )
	int desiredCount = 1
	int minKeep = isCon ? 4 : 3
	int idealMax = isCon ? 9 : 6

	if( s_custom.customRealmSize > 0 )
	{
		int maxP = clamp( s_custom.customRealmSize, 3, 15 ).tointeger()
		if( N > 60 && maxP < 8 ) maxP = 8
		idealMax = maxP + 1
		minKeep = maxint( 2, minint( 3, maxP / 2 ) )
		int maxRealmsByMin = maxint( 1, N / maxint( 2, minKeep ) )
		if( N >= maxP + 2 ) desiredCount = int( ceil( float( maxint( 1, N - 1 ) ) / float( maxP ) ) )
		if( desiredCount > maxRealmsByMin ) desiredCount = maxRealmsByMin
	}
	else if( isCon )
	{
		int expandR = ( N <= 10 ) ? 1 : maxint( 1, ( N + 5 ) / 8 )
		if( forceMoveNow || curR == 1 ) desiredCount = expandR
		else if( expandR > curR ) desiredCount = expandR
		else if( expandR < curR )
		{
			int shrinkLim = ( curR == 2 ) ? 9 : ( ( curR - 1 ) * 8 )
			desiredCount = ( N <= shrinkLim ) ? expandR : curR
		}
		else desiredCount = curR
		idealMax = ( N > 120 ) ? 11 : 9
		minKeep = 4
	}
	else
	{
		int expandR = ( N <= 6 ) ? 1 : maxint( 1, ( N + 3 ) / 5 )
		if( forceMoveNow || curR == 1 ) desiredCount = expandR
		else if( expandR > curR ) desiredCount = expandR
		else if( expandR < curR )
		{
			int shrinkLim = ( curR == 2 ) ? 6 : ( ( curR - 1 ) * 5 )
			desiredCount = ( N <= shrinkLim ) ? expandR : curR
		}
		else desiredCount = curR
		idealMax = ( N > 60 ) ? 7 : 6
		minKeep = 3
	}

	if( desiredCount < 1 ) desiredCount = 1
	if( desiredCount > MAX_COMBAT_REALMS ) desiredCount = MAX_COMBAT_REALMS
	while( desiredCount > 1 && ( N / desiredCount ) < minKeep ) desiredCount--

    bool didSplit = ( desiredCount > curR && GetGameState() == eGameState.Playing && file.tdmState == eTDMState.IN_PROGRESS )
    s_custom.activeCombatRealms.clear()
    for( int r = 1; r <= desiredCount; r++ )
    {
        s_custom.activeCombatRealms.append( r )
        if( !( r in s_custom.realmActivity ) ) s_custom.realmActivity[ r ] <- 0.0
        FS_EnsureRealmDoors( r )
    }
    if( didSplit && FS_PatchOn( 39 ) )
    {
        FS_DiagLog( 39, "REALM_SPLIT", format( "Realms split %d -> %d (N=%d fighters)", curR, desiredCount, N ) )
        foreach( FS_PlayerState fst in fighters )
        {
            if( IsValid( fst.player ) )
                Message( fst.player, "REALM SPLIT!", format( "Lobby expanded to %d Combat Realms (%d players)", desiredCount, N ), 3.0 )
        }
    }

	if( desiredCount == 1 )
	{
		foreach( FS_PlayerState st in fighters )
		{
			st.desiredCombatRealm = 1
			if( forceMoveNow && ( st.combatRealm != 1 || FS_PatchOn( 34 ) ) )
			{
				if( st.combatRealm != 1 )
				{
					st.combatRealm = 1
					FS_DetachObserversOfTarget( st.player, true )
				}
				FS_SetRealmForPlayer( st.player, 1 )
			}
		}
		if( checkLoneImmediate && N >= 1 )
			FS_CheckAndMergeSmallRealms( Time() )
		return
	}

	if( forceMoveNow )
	{
		int hottest = FS_GetHottestCombatRealm()
		array<FS_PlayerState> activeWant = []
		array<FS_PlayerState> normalFighters = []
		foreach( FS_PlayerState st in fighters )
		{
			if( st.preferActiveRealm ) activeWant.append( st )
			else normalFighters.append( st )
		}
		if( N >= 30 ) normalFighters.sort( FS_SortFightersSBMM )
		else normalFighters.randomize()

		table<int, int> counts = {}
		for( int r = 1; r <= desiredCount; r++ ) counts[ r ] <- 0
		int targetCap = int( ceil( float( N ) / float( desiredCount ) ) )

		foreach( FS_PlayerState st in activeWant )
		{
			if( counts[ hottest ] < targetCap + 1 )
			{
				st.desiredCombatRealm = hottest
				st.combatRealm = hottest
				counts[ hottest ]++
			}
			else normalFighters.insert( 0, st )
		}

		int rIdx = 1
		foreach( FS_PlayerState st in normalFighters )
		{
			while( rIdx < desiredCount && counts[ rIdx ] >= targetCap ) rIdx++
			if( counts[ rIdx ] >= targetCap )
			{
				int minR = 1; int minC = 999
				for( int r = 1; r <= desiredCount; r++ ) if( counts[ r ] < minC ) { minC = counts[ r ]; minR = r }
				rIdx = minR
			}
			st.desiredCombatRealm = rIdx
			st.combatRealm = rIdx
			counts[ rIdx ]++
		}
		foreach( FS_PlayerState st in fighters )
		{
			FS_DetachObserversOfTarget( st.player, true )
			FS_SetRealmForPlayer( st.player, st.combatRealm )
			FS_EnsureRealmDoors( st.combatRealm )
		}
		return
	}

	table<int, array<FS_PlayerState> > byCur = {}
	for( int r = 1; r <= desiredCount; r++ ) byCur[ r ] <- []
	array<FS_PlayerState> homeless = []
	foreach( FS_PlayerState st in fighters )
	{
		if( st.combatRealm >= 1 && st.combatRealm <= desiredCount ) byCur[ st.combatRealm ].append( st )
		else homeless.append( st )
		st.desiredCombatRealm = st.combatRealm
	}

	for( int r = 1; r <= desiredCount; r++ )
	{
		while( byCur[ r ].len() > idealMax )
		{
			FS_PlayerState moved = byCur[ r ].pop()
			homeless.append( moved )
		}
	}

	foreach( FS_PlayerState h in homeless )
	{
		int bestR = 1
		int bestC = 999
		if( h.preferActiveRealm )
		{
			int hot = FS_GetHottestCombatRealm()
			if( ( hot in byCur ) && byCur[ hot ].len() < idealMax ) { bestR = hot; bestC = byCur[ hot ].len() }
		}
		if( bestC == 999 )
		{
			for( int r = 1; r <= desiredCount; r++ )
			{
				if( byCur[ r ].len() < bestC ) { bestC = byCur[ r ].len(); bestR = r }
			}
		}
		h.desiredCombatRealm = bestR
		byCur[ bestR ].append( h )
	}

	int evenTarget = maxint( minKeep, N / desiredCount )
	for( int r = 1; r <= desiredCount; r++ )
	{
		while( byCur[ r ].len() < evenTarget )
		{
			int largestR = 1; int largestC = 0
			for( int rr = 1; rr <= desiredCount; rr++ )
			{
				if( rr != r && byCur[ rr ].len() > largestC ) { largestC = byCur[ rr ].len(); largestR = rr }
			}
			if( largestC <= minKeep ) break
			FS_PlayerState moved = byCur[ largestR ].pop()
			moved.desiredCombatRealm = r
			byCur[ r ].append( moved )
		}
	}

	for( int r = 1; r <= desiredCount; r++ )
	{
		if( byCur[ r ].len() > 0 && byCur[ r ].len() < minKeep )
		{
			int largestR = 1; int largestC = 0
			for( int rr = 1; rr <= desiredCount; rr++ )
			{
				if( rr != r && byCur[ rr ].len() > largestC ) { largestC = byCur[ rr ].len(); largestR = rr }
			}
			if( largestR != r )
			{
				while( byCur[ r ].len() > 0 )
				{
					FS_PlayerState back = byCur[ r ].pop()
					back.desiredCombatRealm = largestR
					byCur[ largestR ].append( back )
				}
			}
		}
	}

	if( checkLoneImmediate && N >= 2 )
		FS_CheckAndMergeSmallRealms( Time() )
}

string function FS_GetGlobalLeaderboardText()
{
	array<FS_PlayerState> list = []
	foreach( string uid, FS_PlayerState st in s_custom.playersByUID )
		if( IsValid( st.player ) ) list.append( st )
	list.sort( int function( FS_PlayerState a, FS_PlayerState b ) {
		int ka = a.player.GetPlayerNetInt( "kills" )
		int kb = b.player.GetPlayerNetInt( "kills" )
		if( kb != ka ) return ( kb > ka ) ? 1 : -1
		if( b.sessionDamage != a.sessionDamage ) return ( b.sessionDamage > a.sessionDamage ) ? 1 : -1
		return 0
	})
	string txt = "[SERVER LEADERBOARD - ALL REALMS]\n"
	int lim = minint( list.len(), 12 )
	for( int i = 0; i < lim; i++ )
	{
		FS_PlayerState st = list[ i ]
		int k = st.player.GetPlayerNetInt( "kills" )
		int d = st.player.GetPlayerNetInt( "deaths" )
		string tag = ( st.mode == MODE_REST ) ? "REST" : ( ( st.mode == MODE_TDM ) ? "2v2" : ( "R" + st.combatRealm ) )
		txt += format( "#%d %-14s | %dK / %dD (%.2f) | %d dmg [%s]\n", i + 1, st.player.GetPlayerName(), k, d, getkd( k, d ), st.sessionDamage, tag )
	}
	return txt
}


// ============================================================================
// FAIR-SPAWN, ANTI-CAMPER (20s / 5s WARN), 2-MIN AFK, JUMPPAD WALLHACK & BOOST
// ============================================================================
vector function FS_GetFunPlayerColor( entity p )
{
	const array<vector> pal = [
		<15.0, 0.4, 0.4>,
		<0.4, 15.0, 1.0>,
		<0.4, 4.0, 15.0>,
		<15.0, 12.0, 0.2>,
		<15.0, 0.4, 15.0>,
		<0.4, 15.0, 15.0>,
		<15.0, 4.0, 0.2>
	]
	int idx = int( fabs( float( p.GetTeam() ) ) ) % pal.len()
	return pal[ idx ]
}

void function FS_TTV_SetFairSpawnActive( entity player, bool active, float dur )
{
	if( !IsValid( player ) ) return
	FS_PlayerState st = FS_GetState( player )
	st.inFairSpawn = active; st.fairSpawnEnd = active ? ( Time() + dur ) : 0.0
	if( active )
	{
		Highlight_SetSpecialHighlight( player, "friendly_ai" )
		try { player.Highlight_SetParam( HIGHLIGHT_CHARACTER_SPECIAL_HIGHLIGHT, 0, <0.2, 0.9, 1.0> ) } catch( eFs ) {}
		if( st.pendingAutoFillMsg != "" && Time() < st.pendingAutoFillExpire ) Message( player, "2v2 AUTO-FILL", st.pendingAutoFillMsg, 5.0 )
	}
	else FS_RefreshPlayerHighlight( player )
}

void function FS_ClearIdleHiddenOnCmd( entity player )
{
	if( !IsValid( player ) ) return
	FS_PlayerState st = FS_GetState( player )
	st.lastActiveInputTime = Time()
	st.lastMoveTime = Time()
	st.afkWarned = false
	if( !st.idleHidden ) return
	st.idleHidden = false
	player.Signal( "FS_WakeIdleHidden" )
	while( player.GetMeleeDisabled() > 0 ) { try { player.ClearMeleeDisabled() } catch( eMc ) { break } }
	try { player.UnlockWeaponChange() } catch( eUc ) {}
	try { player.Server_TurnOffhandWeaponsDisabledOff() } catch( eOc ) {}
	if( !st.adminObs && !st.adminInvis ) player.MakeVisible()
	if( !st.adminObs && !st.adminGod )
	{
		FS_ForceClearInvincible( player )
		player.SetPlayerNetBool( "hasDeathFieldImmunity", false )
		FS_SetAdminNoTarget( player, false )
		try { player.e.noOwnerFriendlyFire = false } catch( eNf ) {}
		if( !player.IsPhaseShifted() ) { try { player.Solid() } catch( eSi ) {} }
		FS_SetPlayerContentsPeaceful( player, false )
		try { EnablePlayerCollision( player ) } catch( eEi ) {}
	}
}

void function FS_EnterIdleHiddenInPlace( entity player, vector stayPos, vector stayAng )
{
	if( !IsValid( player ) || !player.IsPlayer() ) return
	FS_PlayerState st = FS_GetState( player )
	if( st.mode != MODE_DM || st.adminObs || st.adminGod || player.p.isSpectating || s_custom.zip1v1Active ) return

	st.idleHidden = true
	st.idleHiddenEnteredAt = Time()
	st.afkWarned = false
	st.inFairSpawn = false
	st.fairSpawnEnd = 0.0
	player.Signal( "FS_CancelFairSpawn" )
	FS_ClearAkimboForPlayer( player )

	if( player.IsObserver() )
	{
		player.SetSpecReplayDelay( 0 )
		player.SetObserverTarget( null )
		player.StopObserverMode()
		Remote_CallFunction_ByRef( player, "ServerCallback_KillReplayHud_Deactivate" )
	}

	if( !IsAlive( player ) )
	{
		DecideRespawnPlayer( player, false )
	}
	Survival_SetInventoryEnabled( player, true )
	TakeAllWeapons( player )
	player.UnfreezeControlsOnServer()
	player.SetVelocity( <0, 0, 0> )
	player.SetOrigin( stayPos )
	player.SetAngles( stayAng )

	player.MakeInvisible()
	FS_ForceMakeInvincible( player )
	player.SetPlayerNetBool( "hasDeathFieldImmunity", true )
	FS_SetAdminNoTarget( player, true )
	FS_SetPlayerContentsPeaceful( player, true )
	FS_ClearAdminHighlight( player )
	try { player.LockWeaponChange() } catch( eIh2 ) {}
	try { player.Server_TurnOffhandWeaponsDisabledOn() } catch( eIh3 ) {}
	if( player.GetMeleeDisabled() == 0 ) { try { player.SetMeleeDisabled() } catch( eIh4 ) {} }

	FS_DetachObserversOfTarget( player, true )
	FS_SetRealmForPlayer( player, REALM_REST )
	FS_EnsureRealmDoors( REALM_REST )
	SetTeam( player, st.soloTeam )
	FS_RebalanceCombatRealms( true )

    vector curEye = player.EyeAngles()
    st.lastEyeYaw = curEye.y
    st.lastEyePitch = curEye.x
    if( FS_PatchOn( 43 ) )
    {
        FS_DiagLog( 43, "IDLE_HIDE_ENTER", format( "%s entered idleHidden after %.1fs without movement input", player.GetPlayerName(), Time() - st.lastActiveInputTime ) )
        Message( player, "IDLE HIDDEN (IN PLACE)", "Press any movement key / stick to respawn!", 5 )
    }
    else
    {
        Message( player, "IDLE HIDDEN (IN PLACE)", "Move or turn camera to respawn visibly!", 5 )
    }
    thread FS_IdleHiddenWakeWatch( player, stayPos, stayAng )
}

void function FS_IdleHiddenWakeWatch( entity player, vector stayPos, vector stayAng )
{
	if( !IsValid( player ) ) return
	EndSignal( player, "OnDestroy", "OnDeath", "FS_WakeIdleHidden" )

	WaitFrame()
	if( !IsValid( player ) || !IsAlive( player ) ) return
	if( LengthSqr( player.GetOrigin() - stayPos ) > 400.0 )
	{
		player.SetVelocity( <0, 0, 0> )
		player.SetOrigin( stayPos )
		player.SetAngles( stayAng )
	}
	wait 0.22
	if( !IsValid( player ) || !IsAlive( player ) ) return
	FS_PlayerState st = FS_GetState( player )
	if( !st.idleHidden ) return
	vector baseAng = player.EyeAngles()
	st.lastEyeYaw = baseAng.y
	st.lastEyePitch = baseAng.x

    while( true )
    {
        WaitFrame()
        if( !IsValid( player ) || !IsAlive( player ) ) return
        if( !st.idleHidden ) return
        if( FS_PatchOn( 43 ) )
        {
            if( FS_PlayerHasMovementInput( player ) )
            {
                FS_DiagLog( 43, "IDLE_HIDE_WAKE", format( "%s woke from idleHidden on movement input", player.GetPlayerName() ) )
                thread FS_WakeFromIdleHidden( player )
                return
            }
        }
        else
        {
            bool movedKeys = player.IsInputCommandHeld( IN_FORWARD ) || player.IsInputCommandHeld( IN_BACK ) || player.IsInputCommandHeld( IN_MOVELEFT ) || player.IsInputCommandHeld( IN_MOVERIGHT ) || player.IsInputCommandHeld( IN_JUMP ) || player.IsInputCommandHeld( IN_DUCK )
            vector curA = player.EyeAngles()
            bool movedCam = ( fabs( FS_AngleDiffSigned( curA.y, baseAng.y ) ) > 0.45 ) || ( fabs( FS_AngleDiffSigned( curA.x, baseAng.x ) ) > 0.45 )
            if( movedKeys || movedCam )
            {
                thread FS_WakeFromIdleHidden( player )
                return
            }
        }
    }
}

void function FS_WakeFromIdleHidden( entity player )
{
	if( !IsValid( player ) ) return
	FS_PlayerState st = FS_GetState( player )
	if( !st.idleHidden ) return
	st.idleHidden = false
	player.Signal( "FS_WakeIdleHidden" )

	float now = Time()
	st.lastActiveInputTime = now
	st.lastMoveTime = now
	st.afkWarned = false
	st.campIdleTime = 0.0
	st.campWarned = false
	st.campLit = false

	while( player.GetMeleeDisabled() > 0 ) { try { player.ClearMeleeDisabled() } catch( eMw ) { break } }
	try { player.UnlockWeaponChange() } catch( eUw ) {}
	try { player.Server_TurnOffhandWeaponsDisabledOff() } catch( eOw ) {}

	if( !st.adminObs && !st.adminGod && !player.p.isSpectating )
	{
		if( !st.adminInvis ) player.MakeVisible()
		FS_ForceClearInvincible( player )
		player.SetPlayerNetBool( "hasDeathFieldImmunity", ( st.mode == MODE_REST || st.mode == MODE_TDM || st.mode == MODE_DUEL ) )
		FS_SetAdminNoTarget( player, false )
		try { player.e.noOwnerFriendlyFire = false } catch( eNfW ) {}
		if( !player.IsPhaseShifted() ) { try { player.Solid() } catch( eSw ) {} }
		FS_SetPlayerContentsPeaceful( player, ( st.mode == MODE_REST ) )
		if( st.mode != MODE_REST ) { try { EnablePlayerCollision( player ) } catch( eEw ) {} }
	}

	if( st.adminObs || st.adminGod || player.p.isSpectating || st.mode != MODE_DM ) return

	if( s_custom.activeEvent == "jumppad" || s_custom.activeEvent == "chaos" )
	{
		st.combatRealm = 1; st.desiredCombatRealm = 1
	}
	else
	{
		int joinR = FS_PickPopulatedRealmForNewcomer( st.preferActiveRealm )
		st.combatRealm = joinR
		st.desiredCombatRealm = joinR
		FS_RebalanceCombatRealms( false )
		if( st.desiredCombatRealm >= 1 && s_custom.activeCombatRealms.find( st.desiredCombatRealm ) != -1 )
			st.combatRealm = st.desiredCombatRealm
	}
	FS_SetRealmForPlayer( player, st.combatRealm )
	FS_EnsureRealmDoors( st.combatRealm )
	SetTeam( player, st.soloTeam )

	if( !FlowState_RandomGunsMetagame() && !FlowState_RandomGuns() && Equipment_GetRespawnKitEnabled() && !FlowState_Gungame() )
	{
		array<StoredWeapon> weapons = [ Equipment_GetRespawnKit_PrimaryWeapon(), Equipment_GetRespawnKit_SecondaryWeapon(), Equipment_GetRespawnKit_Tactical(), Equipment_GetRespawnKit_Ultimate() ]
		foreach( storedWeapon in weapons )
		{
			if( storedWeapon.name == "" ) continue
			if( storedWeapon.weaponType == eStoredWeaponType.main ) { try { entity givenWeapon = player.GiveWeapon( storedWeapon.name, storedWeapon.inventoryIndex, storedWeapon.mods ); SetupInfiniteAmmoForWeapon( player, givenWeapon ) } catch( eWk1 ) {} }
			else { try { if( !PlayerHasWeapon( player, storedWeapon.name ) ) player.GiveOffhandWeapon( storedWeapon.name, storedWeapon.inventoryIndex, storedWeapon.mods ) } catch( eWk2 ) {} }
		}
		if( !IsValid( player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_2 ) ) ) FS_GiveRandomMelee( player )
	}

	st.wasInSpectate = true
	_HandleRespawn( player )
	Message( player, "BACK IN ACTION", format( "Spawned visibly in Combat Realm #%d!", st.combatRealm ), 3 )
}

void function FS_ClearAdminHighlight( entity p )
{
	if( !IsValid( p ) ) return
	FS_PlayerState st = FS_GetState( p )
	if( st.adminWhSonarHandle != -1 )
	{
		try { StatusEffect_Stop( p, st.adminWhSonarHandle ) } catch( eSw ) {}
		st.adminWhSonarHandle = -1
		try { p.HighlightSetTeamBitField( 0 ) } catch( eHt ) {}
	}
	try { p.Highlight_SetFunctions( HIGHLIGHT_CHARACTER_SPECIAL_HIGHLIGHT, 0, true, 0, 2, 0, false ) } catch( e1 ) {}
	try { Highlight_ClearEnemyHighlight( p ) } catch( e2 ) {}
	try { Highlight_ClearFriendlyHighlight( p ) } catch( e3 ) {}
}

void function FS_RefreshPlayerHighlight( entity p )
{
	if( !IsValid( p ) || !IsAlive( p ) ) return
	FS_PlayerState st = FS_GetState( p )
	if( st.adminObs || st.adminInvis || st.idleHidden || st.zip1v1InQueue ) { FS_ClearAdminHighlight( p ); return }

	if( st.adminWhSonarHandle != -1 )
	{
		try { StatusEffect_Stop( p, st.adminWhSonarHandle ) } catch( eSw1 ) {}
		st.adminWhSonarHandle = -1
		try { p.HighlightSetTeamBitField( 0 ) } catch( eHt1 ) {}
	}

    if( s_custom.zip1v1Active && st.zip1v1Realm != -1 && ( st.zip1v1Realm in s_custom.zip1v1BoutWhOff ) && !s_custom.zip1v1BoutWhOff[ st.zip1v1Realm ] )
    {
        if( FS_PatchOn( 38 ) )
        {
            try { Highlight_SetDeathRecapHighlight( p, "hackers_wallhack" ) } catch( eDr ) {}
            try { Highlight_SetSpecialHighlight( p, "hackers_wallhack" ) } catch( eSp ) {}
            try { Highlight_SetEnemyHighlight( p, "hackers_wallhack" ) } catch( eEn ) {}
        }
        else
        {
            Highlight_SetEnemyHighlight( p, "hackers_wallhack" )
            Highlight_SetSpecialHighlight( p, "hackers_wallhack" )
        }
        return
    }
    if( FS_PatchOn( 38 ) )
    {
        try { p.Highlight_SetFunctions( HIGHLIGHT_CONTEXT_DEATH_RECAP, 0, true, 0, 2, 0, false ) } catch( eClrDr ) {}
    }
	if( st.inFairSpawn )
	{
		Highlight_SetEnemyHighlightWithParam0( p, "sp_friendly_pilot", <0.2, 0.9, 1.0> )
		try { Highlight_SetSpecialHighlight( p, "friendly_ai" ) } catch( eFs0 ) {}
		try { p.Highlight_SetParam( HIGHLIGHT_CHARACTER_SPECIAL_HIGHLIGHT, 0, <0.2, 0.9, 1.0> ) } catch( eFs ) {}
		return
	}
	if( s_custom.activeEvent == "jumppad" && st.mode != MODE_REST && st.mode != MODE_TDM )
	{
		vector neon = FS_GetFunPlayerColor( p )
		Highlight_SetSpecialHighlight( p, "hackers_wallhack" )
		try { p.Highlight_SetParam( HIGHLIGHT_CHARACTER_SPECIAL_HIGHLIGHT, 0, neon ) } catch( e1 ) {}
		try {
			Highlight_SetEnemyHighlightWithParam0( p, "hackers_wallhack", neon )
			HighlightContext padGlow = GetHighlight( "hackers_wallhack" )
			foreach( int context in [ HIGHLIGHT_CONTEXT_ENEMY, HIGHLIGHT_CHARACTER_SPECIAL_HIGHLIGHT ] )
				p.Highlight_SetFunctions( context, padGlow.insideSlot, true, padGlow.outsideSlot, 5.0, padGlow.highlightId, padGlow.afterPostProcess )
		} catch( e2 ) {}
		return
	}
	if( st.campLit )
	{
		Highlight_SetEnemyHighlightWithParam0( p, "hackers_wallhack", <1.0, 0.25, 0.0> )
		try { Highlight_SetSpecialHighlight( p, "bloodhound_sonar" ) } catch( eCp ) {}
		return
	}
	if( s_custom.activeEvent == "juggernaut" && p == s_custom.juggernautEnt )
	{
		Highlight_SetEnemyHighlightWithParam0( p, "hackers_wallhack", <1.0, 0.1, 0.1> )
		try { Highlight_SetSpecialHighlight( p, "hackers_wallhack" ) } catch( eJg ) {}
		return
	}
	if( st.mode == MODE_TDM && st.activeTdmId in s_custom.activeTdmMatches )
	{
		FS_TdmMatch m = s_custom.activeTdmMatches[ st.activeTdmId ]
		Highlight_SetFriendlyHighlight( p, "sp_friendly_hero" )
		if( m.inFreeze ) { Highlight_SetEnemyHighlight( p, "hackers_wallhack" ); Highlight_SetSpecialHighlight( p, "hackers_wallhack" ) }
		else { Highlight_SetSpecialHighlight( p, "survival_enemy_skydiving" ); Highlight_SetEnemyHighlight( p, "survival_enemy_skydiving" ) }
		return
	}
	try { Highlight_ClearEnemyHighlight( p ) } catch( eCe ) {}
	try { Highlight_ClearFriendlyHighlight( p ) } catch( eCf ) {}
	Highlight_SetSpecialHighlight( p, "redish_highlight" )
}

float function FS_AngleDiffSigned( float target, float source )
{
	float d = target - source
	while( d > 180.0 ) d -= 360.0
	while( d < -180.0 ) d += 360.0
	return d
}

float function FS_GetJumpPadGravity( int lvl )
{
	return 1.0
}

void function FS_LaunchPlayerFromJumpPad( entity p, int lvl )
{
	if( !IsValid( p ) || !IsAlive( p ) ) return

	// Fixed ballistic table for Levels 1..10: lower horizontal push, higher vertical arc & floaty air-strafe
	// Levels:             1      2      3      4      5      6      7      8      9     10
	const array<float> H_SPEEDS = [ 0.0,  550.0,  820.0, 1120.0, 1460.0, 1840.0, 2250.0, 2700.0, 3180.0, 3680.0, 4200.0 ]
	const array<float> V_SPEEDS = [ 0.0, 1600.0, 2000.0, 2420.0, 2860.0, 3320.0, 3800.0, 4300.0, 4800.0, 5300.0, 5800.0 ]

	int idx = clamp( lvl, 1, 10 ).tointeger()
	vector eyeYaw = < 0, p.EyeAngles().y, 0 >
	vector fwd = AnglesToForward( eyeYaw )
	vector right = AnglesToRight( eyeYaw )
	vector dir = fwd

	float fIn = p.GetInputAxisForward()
	float rIn = p.GetInputAxisRight()
	if( fabs( fIn ) > 0.1 || fabs( rIn ) > 0.1 )
		dir = Normalize( fwd * fIn + right * rIn )

	p.kv.gravity = FS_GetJumpPadGravity( idx )
	p.SetVelocity( < dir.x * H_SPEEDS[ idx ], dir.y * H_SPEEDS[ idx ], V_SPEEDS[ idx ] > )
}

void function FS_SetJumpPadClassVarsOnly( entity p )
{
	if( !IsValid( p ) ) return
	try {
		p.kv.airSpeed = 60
		p.kv.airAcceleration = 9000
		FS_SetClassVarSafe( p,  "airacceleration", "9000.0" )
		FS_SetClassVarSafe( p,  "airspeed", "60.0" )
		FS_SetClassVarSafe( p,  "acceleration", "550.0" )
		FS_SetClassVarSafe( p,  "landslowdownduration", "0.0" )
	} catch( e ) {}
}

bool function FS_PlayerHasMovementInput( entity p )
{
    if( !IsValid( p ) ) return false
    if( p.IsInputCommandHeld( IN_FORWARD ) || p.IsInputCommandHeld( IN_BACK ) ||
        p.IsInputCommandHeld( IN_MOVELEFT ) || p.IsInputCommandHeld( IN_MOVERIGHT ) ||
        p.IsInputCommandHeld( IN_JUMP ) || p.IsInputCommandHeld( IN_DUCK ) ||
        p.IsInputCommandHeld( IN_SPEED ) )
        return true
    try {
        if( fabs( p.GetInputAxisForward() ) > 0.25 || fabs( p.GetInputAxisRight() ) > 0.25 )
            return true
    } catch( eAx ) {}
    return false
}

bool function FS_PlayerHasAnyInput( entity p )
{
    return p.IsInputCommandHeld( IN_FORWARD ) || p.IsInputCommandHeld( IN_BACK ) ||
        p.IsInputCommandHeld( IN_MOVELEFT ) || p.IsInputCommandHeld( IN_MOVERIGHT ) ||
        p.IsInputCommandHeld( IN_JUMP ) || p.IsInputCommandHeld( IN_ATTACK ) ||
        p.IsInputCommandHeld( IN_ZOOM ) || p.IsInputCommandHeld( IN_USE ) ||
        p.IsInputCommandHeld( IN_DUCK ) || p.IsInputCommandHeld( IN_SPEED ) ||
        p.IsInputCommandHeld( IN_MELEE ) || p.IsInputCommandHeld( IN_OFFHAND1 )
}

void function FS_EnforceCombatCollisionAndDamage( entity p, FS_PlayerState st, float now )
{
	if( !IsValid( p ) || !IsAlive( p ) ) return
	if( st.adminObs || st.adminGod || st.adminInvis || st.idleHidden || p.p.isSpectating ) return
	if( st.mode == MODE_REST || st.mode == MODE_SHADOWBAN ) return
	if( st.needsCodeRespawn && !p.IsObserver() && ( now - st.needsCodeRespawnSince ) >= 0.35 )
	{
		printt( format( "[WATCHDOG HEALED OBSERVER CORRUPTION] %s (%s) -> forcing Code_RespawnPlayer", p.GetPlayerName(), st.uid ) )
		_HandleRespawn( p )
		return
	}
	bool in1v1Fight = ( st.mode == MODE_DUEL ) || ( s_custom.zip1v1Active && st.zip1v1Realm != -1 )
	array<string> healed = []
	if( in1v1Fight )
	{
		if( st.inFairSpawn )
		{
			p.Signal( "FS_CancelFairSpawn" )
			st.inFairSpawn = false; st.fairSpawnEnd = 0.0
			FS_ForceClearInvincible( p )
			healed.append( "1v1FairSpawn" )
		}
	}
	else
	{
		if( st.inFairSpawn || now < s_custom.jumpPadShieldUntil ) return
	}
	// [PATCH P05 BEGIN]
	if( FS_PatchOn( 5 ) && ( s_custom.funFreezeActive || ( st.uid in s_custom.frozenUIDs ) ) ) return
	// [PATCH P05 END]

	if( p.IsPhaseShifted() && s_custom.activeEvent != "rewind" && !s_custom.modRewind )
	{
		try { p.Signal( "ForceStopPhaseShift" ); p.DisablePhaseShiftFlags() } catch( ePs ) {}
		healed.append( "phaseShift" )
	}

	// [PATCH P05 BEGIN]
	if( !p.IsPhaseShifted() )
	{
		if( FS_PatchOn( 5 ) )
		{
			string sVal = "" + p.kv.solid
			if( sVal == "0" ) healed.append( "solid=0" )
			try { p.Solid() } catch( eSol ) {}
		}
		else
		{
			int curSolid = -1
			try { curSolid = int( p.kv.solid ) } catch( eS1 ) { try { curSolid = ( "" + p.kv.solid ).tointeger() } catch( eS2 ) {} }
			if( curSolid == 0 ) healed.append( "solid=0" )
			try { p.Solid() } catch( eSol ) {}
		}
	}
	// [PATCH P05 END]

	bool wantNoBodyblock = ( s_custom.adminNoCollision || s_custom.activeEvent == "jumppad" || s_custom.activeEvent == "chaos" || s_custom.modPinball || s_custom.modKick || s_custom.modPingPong || s_custom.endRoundSpidersActive )
	int reqContents = wantNoBodyblock
		? ( CONTENTS_BULLETCLIP | CONTENTS_MONSTERCLIP | CONTENTS_HITBOX | CONTENTS_BLOCKLOS | CONTENTS_PHYSICSCLIP )
		: ( CONTENTS_PLAYERCLIP | CONTENTS_BULLETCLIP | CONTENTS_MONSTERCLIP | CONTENTS_HITBOX | CONTENTS_BLOCKLOS | CONTENTS_PHYSICSCLIP )
	int curContents = 0
	bool hasContentsInt = true
	// [PATCH P05 BEGIN]
	if( FS_PatchOn( 5 ) )
	{
		try { curContents = ( "" + p.kv.contents ).tointeger() } catch( eC2 ) { hasContentsInt = false }
	}
	else
	{
		try { curContents = int( p.kv.contents ) } catch( eC1 ) { try { curContents = ( "" + p.kv.contents ).tointeger() } catch( eC2 ) { hasContentsInt = false } }
	}
	// [PATCH P05 END]
	if( !hasContentsInt || ( curContents & reqContents ) != reqContents || ( wantNoBodyblock && ( curContents & CONTENTS_PLAYERCLIP ) != 0 ) )
	{
		if( !wantNoBodyblock ) { try { EnablePlayerCollision( p ) } catch( eEp ) {} }
		FS_SetPlayerContentsPeaceful( p, wantNoBodyblock )
		healed.append( format( "contents=0x%x", curContents ) )
	}

	if( IsInvincible( p ) )
	{
		FS_ForceClearInvincible( p )
		if( !st.adminInvis ) p.MakeVisible()
		healed.append( "IsInvincible" )
	}
	else
	{
		try { p.SetTakeDamageType( DAMAGE_YES ) } catch( eTdWd ) {}
	}

	bool stuckGod = false
	try { stuckGod = p.IsGodMode() } catch( eGm0 ) {}
	if( stuckGod )
	{
		FS_ForceClearInvincible( p )
		try { p.SetTakeDamageType( DAMAGE_YES ) } catch( eTdG ) {}
		healed.append( "IsGodMode" )
	}

	try { if( p.GetNoTarget() ) { FS_SetAdminNoTarget( p, false ); healed.append( "noTarget" ) } } catch( eNt ) {}
	try { if( p.e.noOwnerFriendlyFire ) { p.e.noOwnerFriendlyFire = false; healed.append( "noOwnerFF" ) } } catch( eNf ) {}
	// [PATCH P05 BEGIN]
	if( !FS_PatchOn( 5 ) )
	{
		try { if( p.GetParent() != null ) { p.ClearParent(); healed.append( "parent" ) } } catch( ePr ) {}
	}
	// [PATCH P05 END]
	if( !st.adminInvis ) { try { p.MakeVisible() } catch( eVs ) {} }

	if( st.mode == MODE_DM && !st.adminNoclip && !s_custom.builderFineTune && p.IsNoclipping() )
	{
		try { p.SetPhysics( MOVETYPE_WALK ) } catch( ePh ) {}
		healed.append( "noclip" )
	}

	if( st.mode == MODE_DUEL && ( st.activeDuelId in s_custom.activeDuels ) )
	{
		FS_DuelMatch curD = s_custom.activeDuels[ st.activeDuelId ]
		if( p.GetTeam() != st.soloTeam )
		{
			healed.append( format( "duelTeam=%d->%d", p.GetTeam(), st.soloTeam ) )
			SetTeam( p, st.soloTeam )
		}
		if( !st.adminWatchAll && !st.adminRealmExcluded && !p.IsInRealm( curD.realm ) )
		{
			healed.append( format( "duelRealm!=%d", curD.realm ) )
			FS_SetRealmForPlayer( p, curD.realm )
			FS_EnsureRealmDoors( curD.realm, FS_PatchOn( 20 ) ? curD.arena : "" )
		}
	}
	else if( st.mode == MODE_DM && s_custom.activeEvent != "chaos" )
	{
		if( p.GetTeam() != st.soloTeam )
		{
			healed.append( format( "team=%d->%d", p.GetTeam(), st.soloTeam ) )
			SetTeam( p, st.soloTeam )
		}
		if( s_custom.zip1v1Active && st.zip1v1Realm != -1 )
		{
			if( !st.adminWatchAll && !st.adminRealmExcluded && !p.IsInRealm( st.zip1v1Realm ) )
			{
				healed.append( format( "zipRealm!=%d", st.zip1v1Realm ) )
				FS_SetRealmForPlayer( p, st.zip1v1Realm )
				FS_EnsureRealmDoors( st.zip1v1Realm, "ttv" )
			}
		}
		else if( !s_custom.zip1v1Active && !st.adminWatchAll && !st.adminRealmExcluded && !p.IsInRealm( st.combatRealm ) )
		{
			healed.append( format( "realm!=%d", st.combatRealm ) )
			FS_SetRealmForPlayer( p, st.combatRealm )
			FS_EnsureRealmDoors( st.combatRealm )
		}
	}

	if( healed.len() > 0 )
	{
		string logLine = format( "[WATCHDOG HEALED] %s (%s): %s", p.GetPlayerName(), st.uid, healed.join( ", " ) )
		printt( logLine )
		entity owner = GetPlayerEntityByUID( OWNER_UID )
		if( IsValid( owner ) ) FS_TTV_Notice( owner, logLine, true )
	}
}

bool function ClientCommand_AdminCollision( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	bool nextNoCol = !s_custom.adminNoCollision
	if( args.len() > 0 )
	{
		string a = args[0].tolower()
		if( a == "0" || a == "off" || a == "false" ) nextNoCol = true
		else if( a == "1" || a == "on" || a == "true" ) nextNoCol = false
	}
	s_custom.adminNoCollision = nextNoCol
	bool wantNoBodyblock = ( s_custom.adminNoCollision || s_custom.activeEvent == "jumppad" || s_custom.activeEvent == "chaos" || s_custom.modPinball || s_custom.modKick || s_custom.modPingPong || s_custom.endRoundSpidersActive )
	foreach( entity p in GetPlayerArray() )
	{
		if( !IsValid( p ) || !IsAlive( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		if( st.adminObs || st.adminInvis || st.idleHidden || p.p.isSpectating || st.mode == MODE_REST ) continue
		if( wantNoBodyblock ) DisablePlayerCollision( p )
		else { try { EnablePlayerCollision( p ) } catch( eEp ) {} }
		FS_SetPlayerContentsPeaceful( p, wantNoBodyblock )
	}
	if( s_custom.adminNoCollision )
	{
		Message( player, "COLLISION: OFF", "Player bodyblock disabled (bullets/damage ON)", 4 )
		FS_TTV_Notice( player, "[ADMIN] Player collision OFF (no bodyblock). Console: col 1", true )
	}
	else
	{
		Message( player, "COLLISION: ON", "Player bodyblock restored", 4 )
		FS_TTV_Notice( player, "[ADMIN] Player collision ON (normal bodyblock). Console: col 0", true )
	}
	return true
}
bool function ClientCommand_CheckCollision( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	string report = "TTV v6 | состояние игроков без имён\n"
	int playerIndex = 0
	foreach( entity p in GetPlayerArray() )
	{
		if( !IsValid( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		int curSolid = -1
		int curCont = 0
		try { curSolid = int( p.kv.solid ) } catch( e1 ) { try { curSolid = ( "" + p.kv.solid ).tointeger() } catch( e2 ) {} }
		try { curCont = int( p.kv.contents ) } catch( e3 ) { try { curCont = ( "" + p.kv.contents ).tointeger() } catch( e4 ) {} }
		bool inv = IsInvincible( p )
		bool ph = p.IsPhaseShifted()
		bool gm = false
		try { gm = p.IsGodMode() } catch( e5 ) {}
		bool nt = false
		try { nt = p.GetNoTarget() } catch( e6 ) {}
		bool ff = false
		try { ff = ( p.e.noOwnerFriendlyFire == true ) } catch( e7 ) {}
		int activeR = st.zip1v1Realm > 0 ? st.zip1v1Realm : ( st.zip1v1InQueue ? 21 : st.combatRealm )
		if( st.mode == MODE_REST ) activeR = REALM_REST
		if( st.labRealm != 0 ) activeR = st.labRealm
		bool inR = p.IsInRealm( activeR )
		playerIndex++
		string ln = format( "#%d | жив:%d режим:%d реалм:%d(в нём:%d) команда:%d(личная:%d) solid:%d маска:0x%x защита:%d фаза:%d бог:%d спектейт:%d(камера:%d) нужен респавн:%d респавнов:%d скрыт:%d защита спавна:%d noTarget:%d noOwnerFF:%d полёт:%d",
			playerIndex, IsAlive( p ) ? 1 : 0, st.mode, activeR, inR ? 1 : 0, p.GetTeam(), st.soloTeam, curSolid, curCont,
			inv ? 1 : 0, ph ? 1 : 0, gm ? 1 : 0, p.p.isSpectating ? 1 : 0, p.IsObserver() ? 1 : 0, st.needsCodeRespawn ? 1 : 0, p.p.respawnCount, st.idleHidden ? 1 : 0, st.inFairSpawn ? 1 : 0, nt ? 1 : 0, ff ? 1 : 0, p.IsNoclipping() ? 1 : 0 )
		report += ln + "\n"
	}
	DevTextBufferClear()
	DevTextBufferWrite( report )
	DevTextBufferDumpToFile( "scripts/vscripts/ttv_collision.txt" )
	LocalEventMsg( player, "#FS_NULL", "Saved to ttv_collision.txt", 3.0 )
	return true
}

// No waits while using the shared developer text buffer. Keep only aggregates.
void function FS_WriteTTVCheck( float now, int players )
{
	string report = format( "TTV v6 | %s | %s | %.1f с\n", GetMapName(), GetCurrentPlaylistName(), now )
	report += format( "Игроков %d | NPC %d | лимит %d | боевых реалмов %d\n", players, GetNPCArray().len(), FS_GetDynamicAICap(), s_custom.activeCombatRealms.len() )
	foreach( int id in [21, 23, 41, 42] )
		report += format( "P%d %s  ", id, FS_PatchOn( id ) ? "вкл" : "выкл" )
	report += format( "\nZIP | очередь %d | дуэлей %d | включений камеры %d | сразу в статике %d | ошибок камеры %d\n", s_custom.zip1v1Queue.len(), s_custom.zip1v1Bouts.len(), s_custom.checkViews, s_custom.checkStatic, s_custom.checkViewErrors )
	vector eye = s_custom.zipViewOrigin
	report += format( "Камера XYZ %.0f %.0f %.0f | подсказок MOTD %d | справка %d\n", eye.x, eye.y, eye.z, s_custom.checkMotd, s_custom.checkHelp )
	report += format( "ZIP | запросов пересоздания %d | одна команда %d | разные реалмы %d\n", s_custom.checkViewRebuilds, s_custom.checkZipTeams, s_custom.checkZipRealms )
	report += format( "ZIP переходы | из REST %d | из дуэли %d | из 2v2 %d | в REST %d\n", s_custom.checkZipFromRest, s_custom.checkZipFromDuel, s_custom.checkZipFromTdm, s_custom.checkZipToRest )
	report += format( "ZIP PvP | выстрелы %d | вызовы урона %d | положительный на выходе %d | блок очереди %d | наблюдение %d | защита %d\n", s_custom.checkZipShots, s_custom.checkZipContacts, s_custom.checkZipAllowed, s_custom.checkZipBlocked, s_custom.checkZipObserver, s_custom.checkZipShield )
	report += format( "Jump Pad | касания %d | усиления %d | возвраты в реалм 1 %d\n", s_custom.checkPadStarts, s_custom.checkPadBoosts, s_custom.checkPadRealms )
	report += FS_SiegeStatus() + "\n"
	report += format( "Ошибки | ZIP %d | осада %d | фоновый цикл %d | запись %d | монитор %d\n", s_custom.checkZip, s_custom.checkSiege, s_custom.checkBG, s_custom.checkWritesFailed, s_custom.checkMonitor )
	report += "Диагностические события с загрузки карты (включая штатные)\n"
	foreach( int patch, int count in s_custom.checkPatches )
		report += format( "P%d | %d\n", patch, count )
	DevTextBufferClear()
	DevTextBufferWrite( report )
	DevTextBufferDumpToFile( "scripts/vscripts/ttv_diagnostics.txt" )
}

// Owner-only, one connected player. These routines use the real queue, camera,
// fighter preparation and DM return. No fake player, scores or forced PvP.
void function FS_ProbeWrite()
{
	try
	{
		DevTextBufferClear()
		DevTextBufferWrite( s_custom.probeText )
		DevTextBufferDumpToFile( s_custom.probeFull ? "scripts/vscripts/ttv_probe.txt" : "scripts/vscripts/ttv_single.txt" )
	}
	catch( writeErr ) { s_custom.checkWritesFailed++ }
}

void function FS_ProbeNote( string msg )
{
	s_custom.probeText += format( "%.2f | %s\n", Time(), msg )
}

string function FS_ProbeRow( entity p, string label )
{
	FS_PlayerState st = FS_GetState( p )
	int expected = st.zip1v1InQueue ? 21 : ( st.zip1v1Realm > 0 ? st.zip1v1Realm : st.combatRealm )
	if( st.mode == MODE_REST ) expected = REALM_REST
	if( st.labRealm != 0 ) expected = st.labRealm
	vector pos = p.GetOrigin()
	vector ang = p.EyeAngles()
	string row = format( "%.2f | %s | XYZ %.0f %.0f %.0f | углы %.1f %.1f | жизнь %d | команда %d | реалм %d в нём %d", Time(), label, pos.x, pos.y, pos.z, ang.x, ang.y, st.lifeSerial, p.GetTeam(), expected, p.IsInRealm( expected ) ? 1 : 0 )
	row += format( "\nОчередь %d | камера %d | наблюдатель %d | флаг спектейта %d | нужен респавн %d | защита %d | спавн %d | фаза %d | заморозка %d | блок атак %d",
		st.zip1v1InQueue ? 1 : 0, st.zipViewActive ? 1 : 0, p.IsObserver() ? 1 : 0, p.p.isSpectating ? 1 : 0, st.needsCodeRespawn ? 1 : 0, IsInvincible( p ) ? 1 : 0, st.inFairSpawn ? 1 : 0, p.IsPhaseShifted() ? 1 : 0, s_custom.funFreezeActive ? 1 : 0, ( st.uid in s_custom.noDmgUIDs ) ? 1 : 0 )
	return row + "\n"
}

void function FS_ProbeSample( entity p, string label )
{
	if( !FS_IsOwner( p ) || !IsAlive( p ) || GetPlayerArray().len() != 1 )
	{
		s_custom.probeFailures++
		FS_ProbeNote( "ПРОПУСК | игрок недоступен" )
		return
	}
	s_custom.probeText += FS_ProbeRow( p, label )
	FS_PlayerState st = FS_GetState( p )
	s_custom.probeSamples++
	int hp = p.GetHealth()
	int shield = p.GetShieldHealth()
	if( hp < 50 || st.mode != MODE_DM || st.zip1v1InQueue || st.labRealm != 0 || st.adminGod || st.adminObs ||
		st.idleHidden || st.inFairSpawn || p.IsObserver() || p.p.isSpectating || p.IsPhaseShifted() || s_custom.endRoundSpidersActive || FS_HasAnyActiveFun() )
	{
		s_custom.probeFailures++
		FS_ProbeNote( "ПРОПУСК | состояние игрока или защита не позволяют выполнить замер" )
		return
	}
	int hits = 0
	int clear = 0
	vector center = p.GetOrigin() + <0,0,35>
	foreach( vector offset in [ <70,0,0>, <-70,0,0>, <0,70,0>, <0,-70,0> ] )
	{
		TraceResults tr = TraceLine( center + offset, center - offset, [], TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_NONE )
		if( tr.startSolid ) continue
		if( tr.hitEnt == p ) hits++
		if( tr.fraction >= 1.0 || tr.hitEnt == p ) clear++
	}
	int callbacks = s_custom.probeCallbacks
	float previousCombat = st.lastCombatTime
	s_custom.probeHit = true
	try { p.TakeDamage( 2, null, null, { scriptType = DF_BYPASS_SHIELD, damageSourceId = eDamageSourceId.deathField } ) }
	catch( hitErr ) { FS_ProbeNote( "ИСКЛЮЧЕНИЕ | TakeDamage" ) }
	s_custom.probeHit = false
	st.lastCombatTime = previousCombat
	int lost = hp + shield - p.GetHealth() - p.GetShieldHealth()
	if( IsAlive( p ) )
	{
		if( p.GetHealth() < hp ) p.SetHealth( hp )
		if( p.GetShieldHealth() < shield ) p.SetShieldHealth( shield )
	}
	int realm = st.zip1v1Realm > 0 ? st.zip1v1Realm : st.combatRealm
	bool good = lost == 2 && s_custom.probeCallbacks > callbacks && hits > 0 && p.IsInRealm( realm ) && p.GetTeam() == st.soloTeam && !st.needsCodeRespawn && !IsInvincible( p ) && !( st.uid in s_custom.noDmgUIDs )
	if( !good ) s_custom.probeFailures++
	FS_ProbeNote( format( "%s | %s | снято %d из 2 | обработчик %d | попадания %d из %d доступных лучей", good ? "ОК" : "ПРОВЕРИТЬ", label, lost, s_custom.probeCallbacks - callbacks, hits, clear ) )
	FS_ProbeWrite()
}

void function FS_ProbeEndZip()
{
	if( !s_custom.probeZip ) return
	s_custom.probeZip = false
	if( s_custom.probeRealm >= 0 )
	{
		int realm = s_custom.probeRealm
		s_custom.probeRealm = -1
		FS_Duel_FreeRealmSlot( realm )
		try { FS_CleanupRealmDoors( realm ) }
		catch( doorErr ) { FS_ProbeNote( "ИСКЛЮЧЕНИЕ | двери" ); s_custom.probeFailures++ }
	}
	if( s_custom.zip1v1Active )
	{
		try { FS_EndZip1v1Event( false ) }
		catch( endErr )
		{
			s_custom.checkZip++
			s_custom.probeFailures++
			FS_ProbeNote( "ИСКЛЮЧЕНИЕ | завершение события" )
			entity owner = GetPlayerEntityByUID( OWNER_UID )
			if( IsValid( owner ) ) FS_ZipReturn( owner )
		}
	}
	s_custom.lastLongEventEndTime = s_custom.probePriorEnd
	s_custom.lastLongEventDuration = s_custom.probePriorDuration
}

void function FS_ProbeFinish( bool complete )
{
	s_custom.probeRunning = false
	if( s_custom.probeSurvey && s_custom.probeStage == 4 )
	{
		try { FS_ScanSave( "Прервано" ) } catch( saveErr ) { s_custom.checkWritesFailed++ }
	}
	s_custom.probeSurvey = false
	s_custom.scanSpawns.clear()
	s_custom.probeHit = false
	try { FS_ProbeEndZip() }
	catch( closeErr )
	{
		complete = false
		FS_ProbeNote( "ИСКЛЮЧЕНИЕ | выход из ZIP" )
	}
	FS_ProbeNote( format( "%s | замеров %d | требуют проверки %d", complete ? "ГОТОВО" : "ПРЕРВАНО", s_custom.probeSamples, s_custom.probeFailures ) )
	FS_ProbeWrite()
	s_custom.checkNext = 0.0
	entity host = GetPlayerEntityByUID( OWNER_UID )
	if( IsValid( host ) )
		LocalEventMsg( host, "#FS_NULL", format( "TEST %s | %d checks, %d flagged | %s", complete ? "DONE" : "STOPPED", s_custom.probeSamples, s_custom.probeFailures, s_custom.probeFull ? "ttv_probe.txt" : "ttv_single.txt" ), 8.0 )
}

// Fixed-size, read-only geometry samples. Never include player names or arbitrary log text.
void function FS_ScanSave( string status )
{
	DevTextBufferClear()
	DevTextBufferWrite( s_custom.scanText + "\n" + status + "\n" )
	DevTextBufferDumpToFile( format( "scripts/vscripts/ttv_scan_%d.txt", s_custom.scanPage ) )
}

void function FS_ScanBegin()
{
	s_custom.scanPage = 0
	s_custom.scanIndex = 0
	s_custom.scanMaxGap = 0.0
	s_custom.scanLast = Time()
	s_custom.scanSpawns = FS_TTV_GetCoreSpawns()
	s_custom.scanConstruction = s_custom.scanSpawns.len()
	s_custom.scanSpawns.extend( FS_TTV_GetConstructionSpawns() )
	s_custom.scanZip = s_custom.scanSpawns.len()
	s_custom.scanSpawns.extend( s_custom.zip1v1FloorSpawns )
	s_custom.scanText = format( "TTV | %s | %s | начало %.1f | лимит NPC %d | реалмов %d\n", GetMapName(), GetCurrentPlaylistName(), Time(), FS_GetDynamicAICap(), s_custom.activeCombatRealms.len() )
	for( int i = 1; i <= 44; i++ )
		s_custom.scanText += format( "P%d=%d ", i, FS_PatchOn( i ) ? 1 : 0 )
	s_custom.scanText += "\nАрена | XYZ | корпус свободен | пол ниже, ед. (-1 нет) | обзор до 1500 ед. по +X -X +Y -Y\n"
	FS_ScanSave( "В работе" )
}

void function FS_ScanTick( entity p, float now )
{
	s_custom.scanMaxGap = max( s_custom.scanMaxGap, now - s_custom.scanLast )
	s_custom.scanLast = now
	int page = s_custom.scanPage
	int total = page == 0 ? s_custom.scanSpawns.len() : 37 * 32
	int batch = page == 0 ? 1 : 4
	for( int k = 0; k < batch && s_custom.scanIndex < total; k++ )
	{
		int i = s_custom.scanIndex++
		if( page == 0 )
		{
			vector pt = s_custom.scanSpawns[i].origin
			TraceResults box = TraceHull( pt + <0,0,2>, pt + <0,0,4>, <-18,-18,0>, <18,18,78>, [p], TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_PLAYER )
			TraceResults floorHit = TraceLine( pt + <0,0,8>, pt - <0,0,500>, [p], TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_NONE )
			string arena = i < s_custom.scanConstruction ? "TTV" : ( i < s_custom.scanZip ? "CON" : "ZIP" )
			s_custom.scanText += format( "%s | %.0f %.0f %.0f | %d | %.0f |", arena, pt.x, pt.y, pt.z, !box.startSolid && box.fraction >= 1.0 ? 1 : 0, floorHit.startSolid || floorHit.fraction >= 1.0 ? -1.0 : pt.z - floorHit.endPos.z )
			vector eye = pt + <0,0,60>
			foreach( vector dir in [ <1500,0,0>, <-1500,0,0>, <0,1500,0>, <0,-1500,0> ] )
			{
				TraceResults ray = TraceLine( eye, eye + dir, [p], TRACE_MASK_SHOT, TRACE_COLLISION_GROUP_NONE )
				s_custom.scanText += format( " %.0f", ray.fraction * 1500.0 )
			}
			s_custom.scanText += "\n"
			continue
		}
		int col = i % 37
		int row = i / 37
		vector start = <7240 + col * 140,6100 + row * 116,-3740>
		if( page == 2 ) start = <8950 + col * 36,4930 + row * 40,-3500>
		if( page == 3 ) start = <1100 + col * 36,4380 + row * 45,-3310>
		TraceResults ground = TraceLine( start, start - <0,0,1800>, [p], TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_NONE )
		string cell = "X"
		if( !ground.startSolid && ground.fraction < 1.0 )
		{
			vector basePos = ground.endPos + <0,0,4>
			TraceResults fit = TraceHull( basePos, basePos + <0,0,2>, <-22,-22,0>, <22,22,72>, [p], TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_PLAYER )
			bool open = !fit.startSolid && fit.fraction >= 1.0 && ground.surfaceNormal.z >= 0.65
			cell = format( "%s%.0f", open ? "" : "*", ground.endPos.z )
		}
		s_custom.scanText += cell + ( col == 36 ? "\n" : " " )
	}
	if( s_custom.scanIndex < total )
	{
		if( s_custom.scanIndex % 148 == 0 ) FS_ScanSave( "В работе" )
		return
	}
	FS_ScanSave( format( "Готово | время %.1f | макс. шаг фонового цикла %.3f с | NPC %d", now, s_custom.scanMaxGap, GetNPCArray().len() ) )
	if( page == 3 )
	{
		s_custom.probeSurvey = false
		FS_ProbeFinish( true )
		return
	}
	s_custom.scanPage++
	s_custom.scanIndex = 0
	string grid = "Поле | 7240 6100 -3740 | 140 116"
	if( page == 1 ) grid = "Крыша TTV | 8950 4930 -3500 | 36 40"
	if( page == 2 ) grid = "Стройка | 1100 4380 -3310 | 36 45"
	s_custom.scanText = format( "TTV | %.1f | %s\n", now, grid ) + "Начало XYZ | шаг XY. Столбцы +X, строки +Y. Высота Z, X нет замера, * склон или мало места.\n"
	FS_ScanSave( "В работе" )
	LocalEventMsg( p, "#FS_NULL", format( "MAP SURVEY  %d / 3  |  /debug stop", s_custom.scanPage ), 5.0 )
}

void function FS_ProbeTick( float now )
{
	entity p = GetPlayerEntityByUID( OWNER_UID )
	if( !IsValid( p ) || ( !IsAlive( p ) && !( s_custom.probeStage == 1 && p.IsObserver() ) ) || GetPlayerArray().len() != 1 || s_custom.probeCancel ||
		GetGameState() != eGameState.Playing || file.tdmState != eTDMState.IN_PROGRESS || g_fCurrentRoundEndTime - now < 42.0 ||
		s_custom.endRoundSpidersActive || s_custom.labActive != 0 || FS_HasAnyActiveFun() || !FS_Zip1v1_IsEligible( p ) ||
		s_custom.probeZip != s_custom.zip1v1Active || now > s_custom.probeDeadline )
	{
		FS_ProbeFinish( false )
		return
	}
	if( s_custom.probeStage == 4 ) { FS_ScanTick( p, now ); return }
	if( now < s_custom.probeDue ) return
	FS_PlayerState st = FS_GetState( p )
	string path = s_custom.probePaths[0]
	if( s_custom.probeStage == 0 )
	{
		FS_ProbeNote( "СЦЕНАРИЙ | " + path )
		FS_ProbeWrite()
		s_custom.probeZip = true
		FS_StartZip1v1Event( 15.0 )
		if( !s_custom.zip1v1Active || !st.zip1v1InQueue ) { FS_ProbeFinish( false ); return }
		s_custom.probeStage = 1
		if( path != "fast" ) { s_custom.probeDue = now + 2.5; return }
	}
	if( s_custom.probeStage == 1 )
	{
		s_custom.probeText += FS_ProbeRow( p, "Очередь " + path )
		FS_ProbeWrite()
		bool hasView = st.zipViewActive && p.IsObserver() && p.GetObserverMode() == OBS_MODE_STATIC_LOCKED
		if( ( path == "fast" && st.zipViewActive ) || ( path != "fast" && !hasView ) )
		{
			FS_ProbeNote( "ПРОВЕРИТЬ | режим камеры не совпал со сценарием" )
			s_custom.probeFailures++
		}
		s_custom.probeLife = st.lifeSerial
		if( path != "queue" )
		{
			s_custom.probeRealm = FS_Duel_AllocRealmSlot()
			if( s_custom.probeRealm < 0 ) { FS_ProbeFinish( false ); return }
			s_custom.zip1v1Queue.fastremovebyvalue( st.uid )
			FS_ZipPrepareFighter( p, s_custom.probeRealm, 0, 0, "" )
			LocPair spot = s_custom.zip1v1FloorSpawns[1]
			FS_Zip1v1_SnapPosAndCamera( p, spot.origin, spot.angles )
			s_custom.probeText += FS_ProbeRow( p, "Вход в бой " + path )
			s_custom.probeStage = 2
			s_custom.probeDue = now + 0.85
			return
		}
	}
	if( s_custom.probeStage == 2 || s_custom.probeStage == 1 )
	{
		if( path != "queue" ) FS_ProbeSample( p, "Бой " + path )
		FS_ProbeEndZip()
		s_custom.probeText += FS_ProbeRow( p, "Возврат " + path )
		FS_ProbeWrite()
		s_custom.probeStage = 3
		s_custom.probeDue = now + 5.8
		return
	}
	if( st.zip1v1InQueue || st.zip1v1Realm != -1 || st.zipViewActive || st.zip1v1BoutPrimIdx != -1 || st.zip1v1BoutSecIdx != -1 )
	{
		FS_ProbeNote( "ПРОВЕРИТЬ | после выхода остались признаки ZIP" )
		s_custom.probeFailures++
		FS_ProbeFinish( false )
		return
	}
	if( path != "fast" && st.lifeSerial == s_custom.probeLife )
	{
		FS_ProbeNote( "ПРОВЕРИТЬ | после камеры не было системного возрождения" )
		s_custom.probeFailures++
	}
	FS_ProbeSample( p, "DM после " + path )
	s_custom.probePaths.remove( 0 )
	if( s_custom.probePaths.len() == 0 )
	{
		if( !s_custom.probeSurvey ) { FS_ProbeFinish( true ); return }
		s_custom.probeStage = 4
		FS_ScanBegin()
		return
	}
	s_custom.probeStage = 0
	s_custom.probeDue = now + 0.8
}

bool function FS_SpiderSoloReady( entity p )
{
	if( !IsValid( p ) || !FS_IsOwner( p ) || !IsAlive( p ) || !p.IsNoclipping() || GetPlayerArray().len() != 1 ) return false
	FS_PlayerState st = FS_GetState( p )
	return st.adminObs && st.adminNoclip && !p.p.isSpectating && !s_custom.probeRunning && !s_custom.builderPaletteMode &&
		s_custom.activeArena == "ttv" && MapName() == eMaps.mp_rr_desertlands_holiday && !s_custom.zip1v1Active && !s_custom.endRoundSpidersActive &&
		s_custom.pendingLongEvent == "" && !FS_HasAnyActiveFun() && s_custom.labActive == 0 && !s_custom.funFreezeActive &&
		GetGameState() == eGameState.Playing && file.tdmState == eTDMState.IN_PROGRESS && g_fCurrentRoundEndTime - Time() > 42.0
}

void function FS_ProbeCommand( entity p, string option )
{
	if( !FS_IsOwner( p ) ) return
	if( FS_SpiderLabActive() )
	{
		if( option == "stop" ) FS_SpiderLabStop( "Остановлено владельцем" )
		else LocalEventMsg( p, "#FS_NULL", "Spider lab running | /debug stop", 3.0 )
		return
	}
	FS_PlayerState st = FS_GetState( p )
	if( s_custom.probeRunning )
	{
		if( option == "stop" ) s_custom.probeCancel = true
		else LocalEventMsg( p, "#FS_NULL", "Test running | /debug stop", 3.0 )
		return
	}
	if( option == "" || option == "menu" )
	{
		st.noticePages.clear()
		st.readingHelp = true
		st.noticePages.append( "SOLO  |  /debug survey  |  /debug run  |  /debug stop" )
		st.noticePages.append( "ADMIN NOCLIP  |  /debug spiders  |  /debug stop" )
		st.noticePages.append( "ZIP  |  /debug fast  |  /debug view  |  /debug queue" )
		st.noticePages.append( "HUD  |  /debug hud1-4 or hud6-9  |  /debug state" )
		st.noticePages.append( "SHOW  |  /debug still  |  /debug live  |  /debug mark" )
		FS_ReadNoticePage( p, st )
		return
	}
	if( GetPlayerArray().len() != 1 )
	{
		LocalEventMsg( p, "#FS_NULL", "Solo tests require an empty server.", 4.0 )
		return
	}
	if( option == "spiders" || option == "spidersfull" )
	{
		bool quickView = option == "spiders"
		if( !FS_SpiderSoloReady( p ) || g_fCurrentRoundEndTime - Time() < ( quickView ? 100.0 : 150.0 ) )
			LocalEventMsg( p, "#FS_NULL", "Use admin noclip in TTV | No events | " + ( quickView ? "1:40 left" : "2:30 left" ), 5.0 )
		else FS_SpiderLabStart( p, quickView )
		return
	}
	if( option == "still" || option == "live" )
	{
		if( st.labRealm == 0 ) { LocalEventMsg( p, "#FS_NULL", "Use /show ttv or /show con first.", 4.0 ); return }
		FS_ShowPause( option == "still" )
		return
	}
	if( option == "state" || option == "mark" )
	{
		string mark = FS_ProbeRow( p, "Метка" )
		vector start = p.EyePosition()
		TraceResults tr = TraceLine( start, start + AnglesToForward( p.EyeAngles() ) * 5000.0, [p], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
		if( !tr.startSolid && tr.fraction < 1.0 )
			mark += format( "Мир под прицелом %.0f %.0f %.0f | нормаль %.2f %.2f %.2f", tr.endPos.x, tr.endPos.y, tr.endPos.z, tr.surfaceNormal.x, tr.surfaceNormal.y, tr.surfaceNormal.z ) + "\n"
		if( s_custom.probeMarks.len() >= 16 ) s_custom.probeMarks.remove( 0 )
		s_custom.probeMarks.append( mark )
		DevTextBufferClear()
		DevTextBufferWrite( s_custom.probeMarks.join( "\n" ) )
		DevTextBufferDumpToFile( "scripts/vscripts/ttv_marks.txt" )
		LocalEventMsg( p, "#FS_NULL", "Saved to ttv_marks.txt", 3.0 )
		return
	}
	if( option.find( "hud" ) == 0 )
	{
		if( Time() < s_custom.probeHudNext ) return
		s_custom.probeHudNext = Time() + 1.0
		st.nextNotice = Time() + 10.0
	}
	array<string> hudNames = [ "hud1", "hud2", "hud3", "hud4", "hud6", "hud7", "hud8", "hud9" ]
	int hudIndex = hudNames.find( option )
	if( hudIndex >= 0 )
	{
		array<int> styles = [ eMsgUI.DEFAULT, eMsgUI.BIG, eMsgUI.OBJECTIVE, eMsgUI.RESULTS, eMsgUI.IBMM, eMsgUI.WAVE, eMsgUI.SWEEP, eMsgUI.QUICK ]
		LocalMsg( p, "#FS_NULL", "#FS_NULL", styles[hudIndex], 9.0, "HELP 0" + option.slice( 3 ), "/chal name    /tdm    /rest" )
		return
	}
	if( option != "survey" && option != "run" && option != "fast" && option != "view" && option != "queue" && option != "hit" )
	{
		LocalEventMsg( p, "#FS_NULL", "Use /debug for the test menu.", 3.0 )
		return
	}
	if( !IsAlive( p ) || !FS_Zip1v1_IsEligible( p ) || FS_IsPlayerSpectating( p ) || p.IsPhaseShifted() || st.inFairSpawn || st.needsCodeRespawn || p.GetHealth() < 50 ||
		s_custom.activeArena != "ttv" || s_custom.zip1v1Active || s_custom.pendingLongEvent != "" || FS_HasAnyActiveFun() ||
		s_custom.labActive != 0 || s_custom.endRoundSpidersActive || s_custom.funFreezeActive || !FS_PatchOn( 23 ) ||
		GetGameState() != eGameState.Playing || file.tdmState != eTDMState.IN_PROGRESS || g_fCurrentRoundEndTime - Time() < 85.0 )
	{
		LocalEventMsg( p, "#FS_NULL", "Use play in TTV DM | 50+ HP, no spawn shield, P23 on, 85s left", 5.0 )
		return
	}
	if( option == "survey" && g_fCurrentRoundEndTime - Time() < 450.0 )
	{
		LocalEventMsg( p, "#FS_NULL", "Survey needs 7:30 left in this round.", 5.0 )
		return
	}
	s_custom.probeSurvey = option == "survey"
	s_custom.probeFull = option == "run" || s_custom.probeSurvey
	s_custom.probeText = "TTV SOLO v6 | " + ( s_custom.probeFull ? "run" : option ) + "\n"
	s_custom.probeFailures = 0
	s_custom.probeSamples = 0
	s_custom.probeCallbacks = 0
	s_custom.probeRunning = true
	s_custom.probeCancel = false
	s_custom.probePriorEnd = s_custom.lastLongEventEndTime
	s_custom.probePriorDuration = s_custom.lastLongEventDuration
	s_custom.probePaths.clear()
	if( s_custom.probeFull )
	{
		s_custom.probePaths.append( "fast" )
		s_custom.probePaths.append( "view" )
		s_custom.probePaths.append( "queue" )
	}
	else s_custom.probePaths.append( option )
	s_custom.probeStage = 0
	s_custom.probeDue = Time() + 0.6
	s_custom.probeDeadline = Time() + ( s_custom.probeSurvey ? 400.0 : 40.0 )
	FS_ProbeSample( p, "Контроль DM" )
	if( option == "hit" ) FS_ProbeFinish( true )
	else LocalEventMsg( p, "#FS_NULL", "Solo ZIP test | Stand still | /debug stop", 3.0 )
}

// Aggregate only. A single player makes it possible to observe a whole flight.
void function FS_PadSample( float now, array<entity> players )
{
	bool ended = s_custom.activeEvent != "jumppad"
	if( s_custom.padText == "" )
		s_custom.padText = "TTV Jump Pad v6 | время, фаза, живые участники DM, в реалме 1, на площадке, с модом двойного прыжка, в воздухе, макс. скорость Z, защита\n"
	int fighters = 0
	int room = 0
	int pads = 0
	int extra = 0
	int air = 0
	int shields = 0
	float vz = -99999.0
	foreach( entity p in players )
	{
		if( !IsValid( p ) || !IsAlive( p ) || !FS_Zip1v1_IsEligible( p ) || p.p.isSpectating ) continue
		fighters++
		if( p.IsInRealm( 1 ) ) room++
		if( p.p.usingJumpPad ) pads++
		if( p.p.usingJumpPad || players.len() == 1 )
		{
			array<string> mods = p.GetPlayerSettingsMods()
			if( mods.contains( "enable_doublejump" ) ) extra++
		}
		if( !p.IsOnGround() ) air++
		if( IsInvincible( p ) ) shields++
		vz = max( vz, p.GetVelocity().z )
	}
	string phase = ended ? "конец" : ( s_custom.funFreezeActive ? "сбор" : "игра" )
	if( s_custom.padText.len() < 11800 || ended )
		s_custom.padText += format( "%.2f | %s | %d | %d | %d | %d | %d | %.0f | %d\n", now, phase, fighters, room, pads, extra, air, fighters > 0 ? vz : 0.0, shields )
	if( !ended && now < s_custom.padFlush ) return
	s_custom.padFlush = now + 4.0
	DevTextBufferClear()
	DevTextBufferWrite( s_custom.padText )
	DevTextBufferDumpToFile( "scripts/vscripts/ttv_pad.txt" )
	if( ended ) s_custom.padText = ""
}

void function FS_TTV_BackgroundThread()
{
	Signal( svGlobal.levelEnt, "FS_StopBgThread" )
	EndSignal( svGlobal.levelEnt, "FS_StopBgThread" )
	float nextLowFreq = 0.0
	float nextOneSec = 0.0
	float nextTwoSec = 0.0

	while( true )
	{
		bool needFastBg = FS_SpiderLabActive() || s_custom.endRoundSpidersActive || ( s_custom.builderPaletteMode && ( s_custom.builderFineTune || s_custom.builderMagnet ) ) || ( s_custom.modAntigravMode > 0 ) || s_custom.modPinball || s_custom.modTron || ( s_custom.activeEvent == "portal" ) || ( s_custom.activeEvent == "jumppad" )
		wait ( ( s_custom.builderPaletteMode && s_custom.builderFineTune ) ? 0.03 : ( needFastBg ? 0.05 : 0.15 ) )
		if( FS_SpiderLabActive() )
		{
			try { FS_SpiderLabTick( Time(), FS_SpiderSoloReady( GetPlayerEntityByUID( OWNER_UID ) ), FS_GetDynamicAICap() ) }
			catch( labTickErr ) { FS_SpiderLabStop( "Ошибка цикла" ) }
		}
		if( s_custom.probeRunning )
		{
			try { FS_ProbeTick( Time() ) }
			catch( probeErr )
			{
				FS_ProbeNote( format( "ИСКЛЮЧЕНИЕ | этап %d", s_custom.probeStage ) )
				FS_ProbeFinish( false )
			}
		}
		if( GetGameState() != eGameState.Playing ) continue

		try {
			if( s_custom.builderPaletteMode )
			{
				try { FS_BuilderTick() } catch( eBld ) { printt( "[BUILDER TICK ERR] " + eBld ) }
			}
			float now = Time()
			bool doHalfSec = ( now >= nextLowFreq ); if( doHalfSec ) nextLowFreq = now + 0.5
			bool doOneSec  = ( now >= nextOneSec );  if( doOneSec )  nextOneSec  = now + 1.0
			bool doTwoSec  = ( now >= nextTwoSec );  if( doTwoSec )  nextTwoSec  = now + 2.0

			array<entity> allPlayers = GetPlayerArray()
			if( now >= s_custom.padSample && ( s_custom.activeEvent == "jumppad" || s_custom.padText != "" ) )
			{
				s_custom.padSample = now + 0.15
				try { FS_PadSample( now, allPlayers ) }
				catch( padErr ) { s_custom.checkWritesFailed++; s_custom.padSample = now + 5.0 }
			}
			if( now >= s_custom.checkNext && allPlayers.len() > 0 )
			{
				s_custom.checkNext = now + 10.0
				try { FS_WriteTTVCheck( now, allPlayers.len() ) }
				catch( checkErr ) { s_custom.checkWritesFailed++ }
			}
			if( doHalfSec && file.tdmState == eTDMState.IN_PROGRESS ) FS_TickNotices( allPlayers, now )
			if( s_custom.monitorEnabled && now >= s_custom.monitorNext )
			{
				s_custom.monitorNext = now + 3.0
				try { FS_MonitorFlush( now, allPlayers ) }
				catch( monitorErr ) { s_custom.monitorEnabled = false; s_custom.checkMonitor++ }
			}
			if( s_custom.endRoundSpidersActive )
			{
				try { FS_TickSiege( now ) }
				catch( siegeErr )
				{
					s_custom.checkSiege++
					FS_FinishSiege()
					s_custom.siegeResult = "[SIEGE] Event canceled."
					EndRound()
				}
				continue
			}
			if( doHalfSec ) FS_LabTick( now )

			foreach( entity p in allPlayers )
			{
				if( !IsValid( p ) || !IsAlive( p ) ) continue
				FS_PlayerState st = FS_GetState( p )
				if( st.zip1v1InQueue || st.labRealm != 0 ) continue
				if( p.p.isSpectating ) continue

				float curY = p.EyeAngles().y
				if( !st.yawInit ) { st.prevYaw = curY; st.yawInit = true }
				else
				{
					float step = FS_AngleDiffSigned( curY, st.prevYaw )
					st.prevYaw = curY
					if( fabs( step ) >= 2.0 ) { st.yawSteps.append( step ); st.yawTimes.append( now ) }
					while( st.yawTimes.len() > 0 && ( now - st.yawTimes[ 0 ] ) > 0.75 ) { st.yawTimes.remove( 0 ); st.yawSteps.remove( 0 ) }
				}

				if( ( s_custom.activeEvent == "lowgrav" || s_custom.modRewind || s_custom.modDash ) && !st.adminObs && st.mode != MODE_REST )
				{
					entity tac = p.GetOffhandWeapon( OFFHAND_TACTICAL )
					if( IsValid( tac ) )
					{
						if( s_custom.activeEvent == "lowgrav" && !p.IsGrappleAttached() )
						{
							if( tac.UsesClipsForAmmo() ) tac.SetWeaponPrimaryClipCount( tac.GetWeaponPrimaryClipCountMax() )
							try { tac.SetNextAttackAllowedTime( now ); tac.OverrideNextAttackTime( now ) } catch( eLgT ) {}
						}
						if( s_custom.modRewind && tac.GetWeaponClassName() == "mp_ability_phase_rewind" && !p.IsPhaseShifted() )
						{
							if( tac.UsesClipsForAmmo() ) tac.SetWeaponPrimaryClipCount( tac.GetWeaponPrimaryClipCountMax() )
							try { tac.SetNextAttackAllowedTime( now ); tac.OverrideNextAttackTime( now ) } catch( eRwT ) {}
						}
						if( s_custom.modDash && tac.GetWeaponClassName() == "mp_ability_3dash" && tac.UsesClipsForAmmo() )
						{
							int dMax = tac.GetWeaponPrimaryClipCountMax()
							int dCur = tac.GetWeaponPrimaryClipCount()
							if( dCur < dMax )
							{
								float nativeRegen = 0.0
								try { nativeRegen = tac.GetWeaponSettingFloat( eWeaponVar.regen_ammo_refill_rate ) } catch( eDr ) {}
								float elapsed = now - p.p.last3dashtime
								if( nativeRegen >= 9.9 )
								{
									if( elapsed >= 10.3 )
									{
										tac.SetWeaponPrimaryClipCount( dMax )
										try { tac.SetNextAttackAllowedTime( now ); tac.OverrideNextAttackTime( now ) } catch( eDsT ) {}
									}
								}
								else
								{
									if( elapsed >= 10.0 )
									{
										tac.SetWeaponPrimaryClipCount( dMax )
										try { tac.SetNextAttackAllowedTime( now ); tac.OverrideNextAttackTime( now ) } catch( eDsT2 ) {}
									}
									else if( elapsed >= 0.0 )
									{
										int wantClip = minint( dMax, int( ( elapsed / 10.0 ) * float( dMax ) ) )
										if( wantClip > dCur ) tac.SetWeaponPrimaryClipCount( wantClip )
									}
								}
							}
						}
					}
				}

                if( FS_PatchOn( 43 ) && FS_PlayerHasMovementInput( p ) )
                {
                    st.lastActiveInputTime = now
                    st.lastMoveTime = now
                    st.afkWarned = false
                }

                if( !st.adminObs && !st.inFairSpawn && !s_custom.modSpeed && !s_custom.modVampDyn && s_custom.activeEvent != "jumppad" )
                {
                    entity hTac = p.GetOffhandWeapon( OFFHAND_TACTICAL )
                    float stimVis = StatusEffect_GetSeverity( p, eStatusEffect.stim_visual_effect )
                    float curBoost = StatusEffect_GetSeverity( p, eStatusEffect.speed_boost )
                    bool isStimNow = IsValid( hTac ) && hTac.GetWeaponClassName() == "mp_ability_heal" && stimVis > 0.0
                    if( isStimNow )
                    {
                        if( !st.stimSpeedApplied || ( FS_PatchOn( 36 ) && curBoost > 0.19 ) )
                        {
                            if( FS_PatchOn( 36 ) && curBoost > 0.19 && st.stimSpeedApplied )
                                FS_DiagLog( 36, "STIM_STACK_CLAMPED", format( "%s had stacked speed_boost=%.3f while stimming -> clamped to 0.1725", p.GetPlayerName(), curBoost ) )
                            float stimDur = GetCurrentPlaylistVarFloat( "octane_stim_duration", 6.0 )
                            StatusEffect_StopAllOfType( p, eStatusEffect.speed_boost )
                            StatusEffect_AddTimed( p, eStatusEffect.speed_boost, 0.1725, stimDur + 0.5, 0.5 )
                            try { FS_SetClassVarSafe( p,  "sprintspeed", "282.2" ) } catch( eStSp ) {}
                            st.stimSpeedApplied = true
                        }
                    }
                    else if( st.stimSpeedApplied || ( FS_PatchOn( 36 ) && curBoost > 0.001 && s_custom.activeEvent != "dodgeball" ) )
                    {
                        if( FS_PatchOn( 36 ) && !st.stimSpeedApplied && curBoost > 0.001 )
                            FS_DiagLog( 36, "LEAKED_SPEED_BOOST_CLEARED", format( "%s had leaked speed_boost=%.3f with stim_vis=0 -> cleared", p.GetPlayerName(), curBoost ) )
                        StatusEffect_StopAllOfType( p, eStatusEffect.speed_boost )
                        try { FS_SetClassVarSafe( p,  "sprintspeed", "260.0" ) } catch( eStSp0 ) {}
                        st.stimSpeedApplied = false
                    }
                }
                else if( st.stimSpeedApplied )
                {
                    if( !st.inFairSpawn ) StatusEffect_StopAllOfType( p, eStatusEffect.speed_boost )
                    if( !s_custom.modSpeed && !s_custom.modVampDyn )
                    {
                        try { FS_SetClassVarSafe( p,  "sprintspeed", "260.0" ) } catch( eStSp1 ) {}
                    }
                    st.stimSpeedApplied = false
                }

				if( !st.adminObs && st.mode != MODE_REST && ( s_custom.modAntigravMode > 0 || s_custom.modPinball || s_custom.modTron || s_custom.activeEvent == "portal" ) )
				{
					bool jumpHeld = p.IsInputCommandHeld( IN_JUMP )
					bool jumpPressed = ( jumpHeld && !st.wasJumpHeld )
					st.wasJumpHeld = jumpHeld

					if( s_custom.modAntigravMode == 1 )
					{
						if( jumpPressed )
						{
							st.antiGravUp = !st.antiGravUp
							if( st.antiGravUp ) p.SetVelocity( < p.GetVelocity().x, p.GetVelocity().y, max( p.GetVelocity().z, 260.0 ) > )
							else p.SetVelocity( < p.GetVelocity().x, p.GetVelocity().y, min( p.GetVelocity().z, -240.0 ) > )
						}
						if( st.antiGravUp )
						{
							p.kv.gravity = 0.05
							if( !p.IsOnGround() )
							{
								vector v = p.GetVelocity()
								p.SetVelocity( < v.x, v.y, min( v.z + 36.0, 460.0 ) > )
							}
						}
						else p.kv.gravity = 1.90
					}
					else if( s_custom.modAntigravMode == 2 && jumpPressed && !p.IsOnGround() )
					{
						vector v = p.GetVelocity()
						p.SetVelocity( < v.x, v.y, 440.0 > )
						EmitSoundOnEntityOnlyToPlayer( p, p, "JumpPad_DoubleJump_1P" )
					}

					if( s_custom.modPinball )
					{
						vector v = p.GetVelocity()
						float spd = Length( v )
						if( spd > 240.0 && ( now - st.lastPinballTime ) > 0.22 )
						{
							vector hdir = Normalize( < v.x, v.y, v.z * 0.35 > )
							vector orig = p.GetWorldSpaceCenter()
							TraceResults ptr = TraceLine( orig, orig + hdir * 46.0, [ p ], TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
							if( ptr.fraction < 1.0 && fabs( ptr.surfaceNormal.z ) < 0.78 )
							{
								st.lastPinballTime = now
								vector refl = v - ptr.surfaceNormal * ( 2.0 * DotProduct( v, ptr.surfaceNormal ) )
								float newSpd = clamp( Length( refl ) * 1.18, 450.0, 1700.0 )
								vector newVel = Normalize( refl ) * newSpd + <0, 0, 150.0>
								p.SetVelocity( newVel )
								EmitSoundOnEntityOnlyToPlayer( p, p, "JumpPad_DoubleJump_1P" )
							}
						}
					}

					if( s_custom.modTron ) FS_TickPlayerTron( p, st, now )
					if( s_custom.activeEvent == "portal" ) FS_TickPlayerPortals( p, st, now )
				}

				if( s_custom.activeEvent == "jumppad" && !st.adminObs && st.mode != MODE_REST && !s_custom.funFreezeActive )
				{
					entity ult = p.GetOffhandWeapon( OFFHAND_ULTIMATE )
					if( IsValid( ult ) )
					{
						if( ult.UsesClipsForAmmo() ) ult.SetWeaponPrimaryClipCount( ult.GetWeaponPrimaryClipCountMax() )
						try { ult.SetNextAttackAllowedTime( now ); ult.OverrideNextAttackTime( now ) } catch( ePad ) {}
					}

					bool wasPad = ( st.uid in s_custom.lastUsingPad ) ? s_custom.lastUsingPad[ st.uid ] : false
					bool nowPad = p.p.usingJumpPad
					s_custom.lastUsingPad[ st.uid ] <- nowPad

					if( !wasPad && nowPad )
					{
						s_custom.checkPadStarts++
						float lastB = ( st.uid in s_custom.lastPadBoostTime ) ? s_custom.lastPadBoostTime[ st.uid ] : -99.0
						if( now - lastB > 0.3 )
						{
							s_custom.lastPadBoostTime[ st.uid ] <- now
							int lvl = s_custom.jumpPadLevel
							int flightLife = st.lifeSerial
							thread function() : ( p, lvl, flightLife ) {
								p.EndSignal( "OnDestroy" )
								p.EndSignal( "OnDeath" )
								svGlobal.levelEnt.EndSignal( "FS_StopFunEvent" )
								WaitFrame()
								if( !IsValid( p ) || !IsAlive( p ) || s_custom.activeEvent != "jumppad" || FS_GetState( p ).lifeSerial != flightLife ) return
								FS_LaunchPlayerFromJumpPad( p, lvl )
								s_custom.checkPadBoosts++
								FS_ApplyJumpPadAirControl( p, true )
								wait 0.15
								if( IsValid( p ) && IsAlive( p ) && s_custom.activeEvent == "jumppad" && !p.IsOnGround() )
								{
									FS_SetJumpPadClassVarsOnly( p )
									p.kv.gravity = FS_GetJumpPadGravity( lvl )
								}
							}()
						}
					}
					else if( !p.IsOnGround() )
					{
						FS_SetJumpPadClassVarsOnly( p )
						p.kv.gravity = FS_GetJumpPadGravity( s_custom.jumpPadLevel )
					}
					else if( !nowPad && p.IsOnGround() )
					{
						p.kv.gravity = 1.0
					}
				}
			}

			if( doHalfSec )
			{
				if( s_custom.testGridEntries.len() > 0 )
				{
					entity owner = GetPlayerEntityByUID( OWNER_UID )
					if( IsValid( owner ) ) FS_TestDecor_ProximityCheck( owner )
				}

				bool multiRealms = ( s_custom.activeCombatRealms.len() >= 2 )
				float campWarnAt = multiRealms ? 7.5 : 15.0
				float campLitAt  = multiRealms ? 10.0 : 20.0
				string whSuffix = ""

				foreach( entity p in allPlayers )
				{
					if( !IsValid( p ) ) continue
					FS_PlayerState st = FS_GetState( p )
					if( st.zip1v1InQueue || st.labRealm != 0 ) continue

					if( st.idleHidden )
					{
						if( !p.IsInRealm( REALM_REST ) )
						{
							printt( "[WATCHDOG HEALED IDLE REALM] " + p.GetPlayerName() )
							thread FS_WakeFromIdleHidden( p )
							continue
						}
                        bool shouldWakeIdle = FS_PatchOn( 43 )
                            ? FS_PlayerHasMovementInput( p )
                            : ( FS_PlayerHasAnyInput( p ) || fabs( FS_AngleDiffSigned( p.EyeAngles().y, st.lastEyeYaw ) ) > 0.45 || fabs( FS_AngleDiffSigned( p.EyeAngles().x, st.lastEyePitch ) ) > 0.45 )
                        if( ( now - st.idleHiddenEnteredAt >= 0.25 ) && shouldWakeIdle )
                        {
                            thread FS_WakeFromIdleHidden( p )
                            continue
                        }
						if( st.uid != OWNER_UID && !st.adminGod && !st.adminRealmExcluded )
						{
							float idleHidDur = now - st.idleHiddenEnteredAt
							if( idleHidDur >= 270.0 && !st.afkWarned )
							{
								st.afkWarned = true
								Message( p, "AFK WARNING (30s)", "Move or turn camera within 30s or you will be kicked (5-min AFK)!", 6 )
							}
							if( idleHidDur >= 300.0 )
							{
								KickPlayerById( st.uid, "AFK for 5 minutes" )
								continue
							}
						}
						FS_ClearAdminHighlight( p )
						continue
					}

					if( p.p.isSpectating && !st.adminObs && ( ( !st.specSwitchingRealm && !p.IsObserver() && ( now - st.specEnteredAt ) > 2.0 ) || ( st.specSwitchingRealm && ( now - st.specSwitchStartedAt ) > 3.5 ) ) )
					{
						printt( "[WATCHDOG HEALED STUCK SPECTATE] " + p.GetPlayerName() )
						FS_ExitSpectateSafe( p, true )
					}

					if( st.adminObs || st.adminInvis || p.p.isSpectating )
					{
						FS_ClearAdminHighlight( p )
						continue
					}

					if( IsAlive( p ) )
					{
						if( doTwoSec ) FS_StripAutoRegenPassives( p )
						if( FS_PatchOn( 23 ) )
						{
							try {
								float axR = p.GetInputAxisRight()
								float axF = p.GetInputAxisForward()
								if( fabs( axR ) + fabs( axF ) > 0.05 )
								{
									bool analog = FS_ZipAnalogAxis( axR ) || FS_ZipAnalogAxis( axF )
									st.inputEvidence = analog ? minint( 16, maxint( 0, st.inputEvidence ) + 4 ) : maxint( -4, st.inputEvidence - 1 )
									if( st.inputEvidence >= 5 ) st.detectedInput = 1
									if( st.inputEvidence <= -4 ) st.detectedInput = 0
								}
							} catch( eInp ) {}
						}
                        vector curEye = p.EyeAngles()
                        if( FS_PatchOn( 43 ) )
                        {
                            st.lastEyeYaw = curEye.y
                            st.lastEyePitch = curEye.x
                            if( FS_PlayerHasMovementInput( p ) )
                            {
                                st.lastActiveInputTime = now
                                st.lastMoveTime = now
                                st.lastPos = p.GetOrigin()
                                st.afkWarned = false
                            }
                        }
                        else
                        {
                            bool eyeTurned = ( fabs( FS_AngleDiffSigned( curEye.y, st.lastEyeYaw ) ) > 0.45 ) || ( fabs( FS_AngleDiffSigned( curEye.x, st.lastEyePitch ) ) > 0.45 )
                            if( eyeTurned || FS_PlayerHasAnyInput( p ) )
                            {
                                st.lastActiveInputTime = now
                                st.lastMoveTime = now
                                st.lastPos = p.GetOrigin()
                                st.lastEyeYaw = curEye.y
                                st.lastEyePitch = curEye.x
                                st.afkWarned = false
                            }
                        }
					}

					if( st.uid != OWNER_UID && !st.adminGod && !st.adminRealmExcluded && now >= st.firstJoinGraceUntil )
					{
						float idleAFK = now - st.lastActiveInputTime
						if( idleAFK >= 270.0 && !st.afkWarned )
						{
							st.afkWarned = true
							Message( p, "AFK WARNING (30s)", "Move or turn camera within 30s or you will be kicked (5-min AFK)!", 6 )
						}
						if( idleAFK >= 300.0 )
						{
							KickPlayerById( st.uid, "AFK for 5 minutes" )
							continue
						}
					}

					if( !IsAlive( p ) )
					{
						if( st.adminWhSonarHandle != -1 ) { st.lastHighlightTag = ""; FS_ClearAdminHighlight( p ) }
						continue
					}
					if( !st.adminObs && !st.adminGod && !st.idleHidden && !p.p.isSpectating )
					{
						if( st.inFairSpawn && now > ( st.fairSpawnEnd + 0.5 ) )
						{
							st.inFairSpawn = false; st.fairSpawnEnd = 0.0
							FS_ForceClearInvincible( p )
							if( !st.adminInvis ) p.MakeVisible()
						}
						FS_EnforceCombatCollisionAndDamage( p, st, now )
					}
					if( st.mode == MODE_REST && s_custom.activeEvent != "chaos" && !st.adminObs && !st.adminWatchAll )
					{
						if( !p.IsInRealm( REALM_REST ) )
						{
							FS_SetRealmForPlayer( p, REALM_REST )
							FS_EnsureRealmDoors( REALM_REST )
						}
						FS_SetPlayerContentsPeaceful( p, true )
					}
					if( st.mode == MODE_REST || st.mode == MODE_SHADOWBAN )
					{
						if( st.adminWhSonarHandle != -1 ) { st.lastHighlightTag = ""; FS_RefreshPlayerHighlight( p ) }
						continue
					}
					string wantHl = "norm"
					if( s_custom.zip1v1Active && st.zip1v1Realm != -1 && ( st.zip1v1Realm in s_custom.zip1v1BoutWhOff ) && !s_custom.zip1v1BoutWhOff[ st.zip1v1Realm ] ) wantHl = "zip_wh"
					else if( st.inFairSpawn ) wantHl = "fair"
					else if( s_custom.activeEvent == "jumppad" ) wantHl = "jpad"
					else if( st.campLit ) wantHl = "camp"
					else if( s_custom.activeEvent == "juggernaut" && p == s_custom.juggernautEnt ) wantHl = "jug"
					else if( st.mode == MODE_TDM ) wantHl = ( ( st.activeTdmId in s_custom.activeTdmMatches ) && s_custom.activeTdmMatches[ st.activeTdmId ].inFreeze ) ? "tdm_f" : "tdm"
					if( whSuffix != "" ) wantHl += whSuffix
					if( wantHl != st.lastHighlightTag )
					{
						st.lastHighlightTag = wantHl
						FS_RefreshPlayerHighlight( p )
					}

					bool skipCamp = st.adminGod || st.adminRealmExcluded || ( now < st.firstJoinGraceUntil ) || s_custom.funFreezeActive || ( st.mode == MODE_TDM && ( st.activeTdmId in s_custom.activeTdmMatches ) && s_custom.activeTdmMatches[ st.activeTdmId ].inFreeze )
					if( !skipCamp )
					{
						if( LengthSqr( p.GetOrigin() - st.lastCampAnchor ) > 6400.0 )
						{
							st.lastCampAnchor = p.GetOrigin(); st.campIdleTime = 0.0; st.campWarned = false
							if( st.campLit ) { st.campLit = false; st.lastHighlightTag = "norm"; FS_RefreshPlayerHighlight( p ) }
						}
						else
						{
							st.campIdleTime += 0.5
							if( st.campIdleTime >= campWarnAt && !st.campWarned )
							{
								st.campWarned = true
								Message( p, "MOVE OR BE REVEALED!", "Move around or type /rest to chill without combat!", 4 )
							}
							if( st.campIdleTime >= campLitAt && !st.campLit )
							{
								st.campLit = true; st.lastHighlightTag = "camp"; FS_RefreshPlayerHighlight( p )
							}
						}
					}
				}

				FS_CheckAndMergeSmallRealms( now )
				if( !s_custom.zip1v1Active ) FS_TDM_TickQueue( now )
				FS_Duel_TickInvites( now )
				FS_HotPotato_Tick( now )
				if( s_custom.zip1v1Active )
				{
					try { FS_Zip1v1_Tick( now ) }
					catch( zipErr )
					{
						s_custom.checkZip++
						FS_EndZip1v1Event( false )
					}
				}
			}

			if( doOneSec )
			{
				foreach( int r, float v in s_custom.realmActivity )
					s_custom.realmActivity[ r ] = v * 0.90
				FS_TickGodModeHud()
				if( s_custom.modVamp && s_custom.modVampDyn ) FS_TickVampDynamicAll()
				FS_TickRooftopDrones( now )
				FS_TickAutoRoundEvents( now )
				if( s_custom.endRoundSpidersActive ) continue
			}

			if( doTwoSec && !FS_HasAnyActiveFun() && !s_custom.zip1v1Active )
			{
				foreach( entity p in allPlayers )
				{
					if( !IsValid( p ) || !IsAlive( p ) ) continue
					FS_PlayerState st = FS_GetState( p )
					if( st.labRealm != 0 || st.zip1v1InQueue ) continue
					if( p.p.isSpectating || st.mode == MODE_TDM || st.mode == MODE_REST || st.adminObs || st.adminRealmExcluded || st.idleHidden ) continue
					if( now - st.lastCombatTime >= 30.0 )
					{
						int hp = p.GetHealth(); int maxHp = p.GetMaxHealth()
						if( hp < maxHp ) p.SetHealth( minint( maxHp, hp + 5 ) )
						int sh = p.GetShieldHealth(); int maxSh = p.GetShieldHealthMax()
						if( sh < maxSh ) p.SetShieldHealth( minint( maxSh, sh + 5 ) )
					}
				}
			}
		} catch( eBgMain ) {
			s_custom.checkBG++
		}
	}
}

int function FS_GetDamageSourceForWeapon( string weaponName )
{
	switch( weaponName )
	{
		case "mp_weapon_rspn101": return eDamageSourceId.mp_weapon_rspn101
		case "mp_weapon_r97": return eDamageSourceId.mp_weapon_r97
		case "mp_weapon_vinson": return eDamageSourceId.mp_weapon_vinson
		case "mp_weapon_volt_smg": return eDamageSourceId.mp_weapon_volt_smg
		case "mp_weapon_pdw": return eDamageSourceId.mp_weapon_pdw
		case "mp_weapon_alternator_smg": return eDamageSourceId.mp_weapon_alternator_smg
		case "mp_weapon_car_r2": return eDamageSourceId.mp_weapon_car_r2
		case "mp_weapon_hemlok": return eDamageSourceId.mp_weapon_hemlok
		case "mp_weapon_g2": return eDamageSourceId.mp_weapon_g2
		case "mp_weapon_3030": return eDamageSourceId.mp_weapon_3030
		case "mp_weapon_energy_ar": return eDamageSourceId.mp_weapon_energy_ar
		case "mp_weapon_nemesis": return eDamageSourceId.mp_weapon_nemesis
		case "mp_weapon_lmg": return eDamageSourceId.mp_weapon_lmg
		case "mp_weapon_esaw": return eDamageSourceId.mp_weapon_esaw
		case "mp_weapon_lstar": return eDamageSourceId.mp_weapon_lstar
		case "mp_weapon_dragon_lmg": return eDamageSourceId.mp_weapon_dragon_lmg
		case "mp_weapon_wingman": return eDamageSourceId.mp_weapon_wingman
		case "mp_weapon_autopistol": return eDamageSourceId.mp_weapon_autopistol
		case "mp_weapon_semipistol": return eDamageSourceId.mp_weapon_semipistol
		case "mp_weapon_energy_shotgun": return eDamageSourceId.mp_weapon_energy_shotgun
		case "mp_weapon_mastiff": return eDamageSourceId.mp_weapon_mastiff
		case "mp_weapon_shotgun": return eDamageSourceId.mp_weapon_shotgun
		case "mp_weapon_shotgun_pistol": return eDamageSourceId.mp_weapon_shotgun_pistol
		case "mp_weapon_doubletake": return eDamageSourceId.mp_weapon_doubletake
		case "mp_weapon_sentinel": return eDamageSourceId.mp_weapon_sentinel
		case "mp_weapon_dmr": return eDamageSourceId.mp_weapon_dmr
		case "mp_weapon_defender": return eDamageSourceId.mp_weapon_defender
		case "mp_weapon_sniper": return eDamageSourceId.mp_weapon_sniper
		case "mp_weapon_bow": return eDamageSourceId.mp_weapon_bow
		case "mp_weapon_epg": return eDamageSourceId.mp_weapon_epg
		case "mp_weapon_smr": return eDamageSourceId.mp_weapon_smr
		case "mp_weapon_softball": return eDamageSourceId.mp_weapon_softball
		case "mp_weapon_smart_pistol": return eDamageSourceId.mp_weapon_smart_pistol
		case "mp_weapon_lightninggun": return eDamageSourceId.mp_weapon_lightninggun
	}
	return eDamageSourceId.mp_weapon_rspn101
}

void function FS_Custom_OnWeaponAttack( entity player, entity weapon, string weaponName, int ammoUsed, vector attackOrigin, vector attackDir )
{
	if( !IsValid( player ) ) return
	FS_PlayerState st = FS_GetState( player )
	if( s_custom.endRoundSpidersActive )
	{
		if( st.siegeMember && !st.siegeOut && Time() < st.siegeReload && IsValid( weapon ) && weapon.UsesClipsForAmmo() )
			weapon.SetWeaponPrimaryClipCount( weapon.GetWeaponPrimaryClipCountMax() )
		return
	}
	st.lastCombatTime = Time(); st.lastMoveTime = Time(); st.lastActiveInputTime = Time(); st.afkWarned = false
	if( s_custom.monitorEnabled && ammoUsed == 1 && Time() - st.monitorJoined <= 300.0 && FS_MonitorAutomatic( weaponName ) && FS_MonitorNormal( player ) )
	{
		st.monitorShots++
		st.monitorWeapon = weaponName
	}
	if( st.mode == MODE_DM && !st.adminObs && !st.adminGod && !st.adminInvis && !st.adminNoclip && !st.adminRealmExcluded && ( st.combatRealm in s_custom.realmActivity ) ) s_custom.realmActivity[ st.combatRealm ] += 1.0
	if( s_custom.zip1v1Active && st.zip1v1Realm != -1 && IsValid( weapon ) && !weapon.IsWeaponOffhand() ) s_custom.checkZipShots++
	if( st.inFairSpawn && Time() >= ( st.fairSpawnEnd - 4.85 ) ) player.Signal( "FS_CancelFairSpawn" )

    if( IsValid( weapon ) && weaponName == "mp_weapon_lightninggun" && ( weapon.HasMod( "noauto" ) || ( s_custom.activeEvent == "lg" && s_custom.eventFlag ) ) )
    {
        if( FS_PatchOn( 37 ) )
        {
            float nowLg = Time()
            float dtLg = nowLg - st.lastLgNoAutoShotTime
            float nextLgT = nowLg + ( 1.0 / 9.0 )
            st.lastLgNoAutoShotTime = nowLg
            try { weapon.SetNextAttackAllowedTime( nextLgT ); weapon.OverrideNextAttackTime( nextLgT ) } catch( eLg ) {}
            if( dtLg < 0.115 )
                FS_DiagLog( 37, "LG_9CPS_CAP", format( "%s firing noauto LG at dt=%.3fs (capped to 9 CPS / 0.111s)", player.GetPlayerName(), dtLg ) )
        }
        else
        {
            try { weapon.SetNextAttackAllowedTime( Time() ); weapon.OverrideNextAttackTime( Time() ) } catch( eLg ) {}
        }
    }

	if( st.mode == MODE_DM && !FS_HasAnyActiveFun() && s_custom.activeArena == "ttv" )
	{
		s_custom.totalFightScore += 0.25
		if( player.GetOrigin().z >= -3580.0 ) s_custom.roofFightScore += 0.25
	}

	if( s_custom.modAkimbo && IsValid( weapon ) )
	{
		player.AmmoPool_SetCapacity( 65535 )
		try { player.AmmoPool_SetCount( weapon.GetWeaponAmmoPoolType(), 65535 ) } catch( eAk ) {}
		entity d0 = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_DUALPRIMARY_0 )
		entity d1 = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_DUALPRIMARY_1 )
		if( IsValid( d0 ) ) { try { player.AmmoPool_SetCount( d0.GetWeaponAmmoPoolType(), 65535 ) } catch( eAk0 ) {} }
		if( IsValid( d1 ) ) { try { player.AmmoPool_SetCount( d1.GetWeaponAmmoPoolType(), 65535 ) } catch( eAk1 ) {} }
	}

	if( s_custom.modPingPong && s_custom.pingPongBalls.len() > 0 )
		FS_PingPongCheckPlayerHit( player, attackOrigin, attackDir )

	if( s_custom.activeEvent == "portal" && weaponName == "mp_weapon_lightninggun" )
	{
		FS_PortalHandleShot( player, st, attackOrigin, attackDir )
		if( IsValid( weapon ) && weapon.UsesClipsForAmmo() ) weapon.SetWeaponPrimaryClipCount( weapon.GetWeaponPrimaryClipCountMax() )
	}

	if( ( s_custom.modVamp && s_custom.modVampInf ) && IsValid( weapon ) )
	{
		if( weapon.UsesClipsForAmmo() ) weapon.SetWeaponPrimaryClipCount( weapon.GetWeaponPrimaryClipCountMax() )
		// [PATCH P17 BEGIN]
		if( !FS_PatchOn( 17 ) ) player.RefillAllAmmo()
		// [PATCH P17 END]
	}
    if( !FS_PatchOn( 37 ) && s_custom.activeEvent == "lg" && s_custom.eventFlag && IsValid( weapon ) )
    {
        try { weapon.SetNextAttackAllowedTime( Time() ); weapon.OverrideNextAttackTime( Time() ) } catch( e ) {}
    }
	if( s_custom.activeEvent == "lowgrav" )
	{
		entity tac = player.GetOffhandWeapon( OFFHAND_TACTICAL )
		if( IsValid( tac ) && !player.IsGrappleAttached() )
		{
			if( tac.UsesClipsForAmmo() ) tac.SetWeaponPrimaryClipCount( tac.GetWeaponPrimaryClipCountMax() )
			try { tac.SetNextAttackAllowedTime( Time() ); tac.OverrideNextAttackTime( Time() ) } catch( eT ) {}
		}
	}
	if( s_custom.modRewind )
	{
		entity rwTac = player.GetOffhandWeapon( OFFHAND_TACTICAL )
		if( IsValid( rwTac ) && rwTac.GetWeaponClassName() == "mp_ability_phase_rewind" && !player.IsPhaseShifted() )
		{
			if( rwTac.UsesClipsForAmmo() ) rwTac.SetWeaponPrimaryClipCount( rwTac.GetWeaponPrimaryClipCountMax() )
			try { rwTac.SetNextAttackAllowedTime( Time() ); rwTac.OverrideNextAttackTime( Time() ) } catch( eRw ) {}
		}
	}
	if( s_custom.activeEvent == "jumppad" )
	{
		if( IsValid( weapon ) && !weapon.IsWeaponOffhand() )
		{
			if( weapon.UsesClipsForAmmo() ) weapon.SetWeaponPrimaryClipCount( weapon.GetWeaponPrimaryClipCountMax() )
			// [PATCH P17 BEGIN]
			if( !FS_PatchOn( 17 ) )
			{
				player.AmmoPool_SetCapacity( 65535 )
				try { player.AmmoPool_SetCount( weapon.GetWeaponAmmoPoolType(), 65535 ) } catch( eJpA ) {}
				player.RefillAllAmmo()
			}
			// [PATCH P17 END]
		}
		entity ult = player.GetOffhandWeapon( OFFHAND_ULTIMATE )
		if( IsValid( ult ) )
		{
			if( ult.UsesClipsForAmmo() ) ult.SetWeaponPrimaryClipCount( ult.GetWeaponPrimaryClipCountMax() )
			try { ult.SetNextAttackAllowedTime( Time() ); ult.OverrideNextAttackTime( Time() ) } catch( e2 ) {}
		}

		// Huge >player-sized hitscan beam across World's Edge in JumpPad event
		if( !s_custom.funFreezeActive && IsValid( weapon ) && !weapon.IsWeaponOffhand() )
		{
			vector eyePos = player.EyePosition()
			vector aimDir = AnglesToForward( player.EyeAngles() )
			vector segEnd = eyePos + aimDir * 16000.0
			// [PATCH P10 BEGIN]
			int wallMask = FS_PatchOn( 10 ) ? TRACE_MASK_SHOT : TRACE_MASK_SOLID_BRUSHONLY
			TraceResults wallTr = TraceLine( eyePos, segEnd, [ player ], wallMask, TRACE_COLLISION_GROUP_NONE )
			// [PATCH P10 END]
			float maxDist = Distance( eyePos, wallTr.endPos ) + 32.0
			entity bestTarget = null
			float bestAlong = maxDist

			foreach( entity enemy in GetPlayerArray_Alive() )
			{
				if( !IsValid( enemy ) || enemy == player || enemy.p.isSpectating || !enemy.DoesShareRealms( player ) ) continue
				if( FS_IsPlayerExcludedFromRealms( enemy ) || FS_IsPlayerInRest( enemy ) ) continue
				// [PATCH P10 BEGIN]
				if( FS_PatchOn( 10 ) && ( FS_GetState( enemy ).inFairSpawn || Time() < s_custom.jumpPadShieldUntil || IsInvincible( enemy ) ) ) continue
				// [PATCH P10 END]
				// [PATCH P29 BEGIN]
				if( FS_PatchOn( 29 ) && !IsEnemyTeam( player.GetTeam(), enemy.GetTeam() ) ) continue
				// [PATCH P29 END]
				vector center = enemy.GetWorldSpaceCenter()
				float along = DotProduct( center - eyePos, aimDir )
				if( along < 0.0 || along > bestAlong ) continue
				float hitRad = max( 75.0, along * 0.045 )
				if( LengthSqr( ( eyePos + aimDir * along ) - center ) <= ( hitRad * hitRad ) ) { bestAlong = along; bestTarget = enemy }
			}
			foreach( entity npc in GetNPCArray() )
			{
				if( !IsValid( npc ) || !IsAlive( npc ) || !npc.DoesShareRealms( player ) ) continue
				vector center = npc.GetWorldSpaceCenter()
				float along = DotProduct( center - eyePos, aimDir )
				if( along < 0.0 || along > bestAlong ) continue
				float hitRad = max( 75.0, along * 0.045 )
				if( LengthSqr( ( eyePos + aimDir * along ) - center ) <= ( hitRad * hitRad ) ) { bestAlong = along; bestTarget = npc }
			}
			if( IsValid( bestTarget ) )
			{
				int dmgSrc = FS_GetDamageSourceForWeapon( weaponName )
				bestTarget.TakeDamage( 999, player, weapon, { scriptType = DF_INSTANT, damageSourceId = dmgSrc } )
			}
		}
	}

	if( s_custom.testGridEntries.len() > 0 && FS_IsOwner( player ) )
		FS_TestDecor_RayInspect( player, false )
}

void function FS_HookNPCForEvents( entity npc )
{
	if( !IsValid( npc ) ) return
	try { AddEntityCallback_OnDamaged( npc, FS_Custom_OnPlayerDamaged ) } catch( e1 ) {}
	try {
		AddEntityCallback_OnKilled( npc, void function( entity d, var dmg ) {
			entity att = InflictorOwner( DamageInfo_GetAttacker( dmg ) )
			if( IsValid( att ) && att.IsPlayer() ) FS_TTV_Check360AndOneBullet( att, d, dmg )
		})
	} catch( e2 ) {}
}

void function FS_TTV_Check360AndOneBullet( entity attacker, entity victim, var damageInfo )
{
	FS_PlayerState aSt = FS_GetState( attacker )
	if( aSt.yawInit )
	{
		float now = Time()
		float finalStep = FS_AngleDiffSigned( attacker.EyeAngles().y, aSt.prevYaw )
		float netSpin = finalStep
		for( int i = 0; i < aSt.yawSteps.len(); i++ )
			if( now - aSt.yawTimes[ i ] <= 0.75 ) netSpin += aSt.yawSteps[ i ]
		if( fabs( netSpin ) >= 290.0 )
		{
			aSt.air360Kills++
			if( !aSt.muteAlerts ) Message( attacker, "360 KILL!", format( "Clean %.0f deg spin kill!", fabs( netSpin ) ), 3, "UI_PostGame_TitanPointIncrease" )
		}
	}
	if( s_custom.activeEvent == "onebullet" && IsAlive( attacker ) )
	{
		entity w = attacker.GetActiveWeapon( eActiveInventorySlot.mainHand )
		if( IsValid( w ) && w.UsesClipsForAmmo() ) w.SetWeaponPrimaryClipCount( minint( w.GetWeaponPrimaryClipCount() + 1, 1 ) )
	}
}

void function FS_Custom_OnPlayerDamaged( entity victim, var damageInfo )
{
	if( !IsValid( victim ) ) return
	if( DamageInfo_GetDamageSourceIdentifier( damageInfo ) == eDamageSourceId.damagedef_despawn ) return
	bool vIsPlayer = victim.IsPlayer()
	if( vIsPlayer && FS_GetState( victim ).silentDespawning ) return
	entity attacker = InflictorOwner( DamageInfo_GetAttacker( damageInfo ) )
	if( vIsPlayer && s_custom.probeHit && FS_IsOwner( victim ) ) s_custom.probeCallbacks++
	bool zipContact = s_custom.zip1v1Active && vIsPlayer && IsValid( attacker ) && attacker.IsPlayer() && attacker != victim &&
		( FS_GetState( victim ).zip1v1Realm != -1 || FS_GetState( victim ).zip1v1InQueue )
	if( zipContact ) s_custom.checkZipContacts++
	if( ( vIsPlayer && ( FS_GetState( victim ).labRealm != 0 || FS_GetState( victim ).zip1v1InQueue ) ) ||
		( IsValid( attacker ) && attacker.IsPlayer() && ( FS_GetState( attacker ).labRealm != 0 || FS_GetState( attacker ).zip1v1InQueue ) ) )
	{
		if( zipContact ) s_custom.checkZipBlocked++
		DamageInfo_SetDamage( damageInfo, 0 )
		return
	}
	if( s_custom.endRoundSpidersActive )
	{
		if( !s_custom.siegeReleased || Time() < s_custom.siegeStart || DamageInfo_GetDamageSourceIdentifier( damageInfo ) == eDamageSourceId.deathField ||
			( vIsPlayer && ( !FS_GetState( victim ).siegeMember || FS_GetState( victim ).siegeOut || ( IsValid( attacker ) && attacker.IsPlayer() ) ) ) )
			DamageInfo_SetDamage( damageInfo, 0 )
		return
	}

	if( vIsPlayer )
	{
		FS_PlayerState vSt = FS_GetState( victim )
		vSt.lastCombatTime = Time()
		if( FS_IsPlayerSpectating( victim ) || vSt.mode == MODE_REST || vSt.adminObs || vSt.adminGod || vSt.idleHidden || s_custom.funFreezeActive )
		{
			if( zipContact && FS_IsPlayerSpectating( victim ) ) s_custom.checkZipObserver++
			DamageInfo_SetDamage( damageInfo, 0 )
			return
		}
		// [PATCH P31 BEGIN]
		if( FS_PatchOn( 31 ) && ( vSt.inFairSpawn || Time() < s_custom.jumpPadShieldUntil || IsInvincible( victim ) ) )
		{
			if( zipContact ) s_custom.checkZipShield++
			DamageInfo_SetDamage( damageInfo, 0 )
			return
		}
		// [PATCH P31 END]
	}

	if( s_custom.modPingPong && !vIsPlayer && s_custom.pingPongBalls.contains( victim ) )
	{
		DamageInfo_SetDamage( damageInfo, 0 )
		if( IsValid( attacker ) && attacker.IsPlayer() ) FS_RedirectPingPongBall( victim, attacker )
		return
	}

	if( IsValid( attacker ) && attacker.IsPlayer() )
	{
		FS_PlayerState aSt = FS_GetState( attacker )
		aSt.lastCombatTime = Time()

		if( FS_IsPlayerSpectating( attacker ) || aSt.mode == MODE_REST || aSt.idleHidden || ( attacker.GetPlatformUID() in s_custom.noDmgUIDs ) || s_custom.funFreezeActive )
		{
			if( zipContact && FS_IsPlayerSpectating( attacker ) ) s_custom.checkZipObserver++
			DamageInfo_SetDamage( damageInfo, 0 )
			return
		}
		if( aSt.mode == MODE_TDM && ( aSt.activeTdmId in s_custom.activeTdmMatches ) && s_custom.activeTdmMatches[ aSt.activeTdmId ].inFreeze ) { DamageInfo_SetDamage( damageInfo, 0 ); return }

        entity dmgWep = DamageInfo_GetWeapon( damageInfo )
        string wepClass = IsValid( dmgWep ) ? dmgWep.GetWeaponClassName() : ""

        if( FS_PatchOn( 37 ) && ( wepClass == "mp_weapon_lightninggun" || DamageInfo_GetDamageSourceIdentifier( damageInfo ) == eDamageSourceId.mp_weapon_lightninggun ) )
        {
            bool isNoAutoLg = ( IsValid( dmgWep ) && dmgWep.HasMod( "noauto" ) ) || ( s_custom.activeEvent == "lg" && s_custom.eventFlag ) || ( s_custom.activeEvent == "lowgrav" && s_custom.eventFlag && s_custom.jumpPadLevel == 99 )
            if( isNoAutoLg && s_custom.activeEvent != "portal" )
            {
                float nowDmg = Time()
                if( ( nowDmg - aSt.lastLgNoAutoDmgTime ) < 0.104 )
                {
                    FS_DiagLog( 37, "LG_MACRO_DMG_BLOCKED", format( "%s macro shot blocked (dt=%.3fs < 0.111s)", attacker.GetPlayerName(), nowDmg - aSt.lastLgNoAutoDmgTime ) )
                    DamageInfo_SetDamage( damageInfo, 0 )
                    return
                }
                aSt.lastLgNoAutoDmgTime = nowDmg
                if( DamageInfo_GetDamage( damageInfo ) > 0 )
                    DamageInfo_SetDamage( damageInfo, 10.0 )
            }
        }

        if( s_custom.modKick && vIsPlayer && IsAlive( victim ) && attacker != victim )
		{
			int dmgSrc = DamageInfo_GetDamageSourceIdentifier( damageInfo )
			bool isMelee = bool( DamageInfo_GetCustomDamageType( damageInfo ) & DF_MELEE ) || ( wepClass.find( "melee" ) != -1 ) || ( dmgSrc == eDamageSourceId.melee_pilot_emptyhanded )
			if( isMelee )
			{
				DamageInfo_SetDamage( damageInfo, 15 )
				thread FS_LaunchStratosphereKick( attacker, victim )
			}
		}
		if( ( s_custom.modVamp || s_custom.activeEvent == "vamp" ) && attacker != victim && IsAlive( attacker ) )
		{
			float dmg = DamageInfo_GetDamage( damageInfo )
			// [PATCH P31 BEGIN]
			if( FS_PatchOn( 31 ) && vIsPlayer )
				dmg = min( dmg, float( maxint( 1, victim.GetHealth() + victim.GetShieldHealth() ) ) )
			// [PATCH P31 END]
			if( dmg > 0 )
			{
				float left = dmg; float hp = float( attacker.GetHealth() ); float maxHp = float( attacker.GetMaxHealth() )
				if( hp < maxHp ) { float add = min( left, maxHp - hp ); attacker.SetHealth( hp + add ); left -= add }
				float sh = float( attacker.GetShieldHealth() ); float maxSh = float( attacker.GetShieldHealthMax() )
				if( left > 0 && sh < maxSh ) attacker.SetShieldHealth( min( sh + left, maxSh ) )
			}
		}
		if( s_custom.activeEvent == "kraber" && wepClass == "mp_weapon_sniper" )
		{
			if( IsValidHeadShot( damageInfo, victim ) ) DamageInfo_SetDamage( damageInfo, 999 )
			else DamageInfo_SetDamage( damageInfo, 150 )
		}
		if( s_custom.modHS || s_custom.activeEvent == "hs" )
		{
			if( !IsValidHeadShot( damageInfo, victim ) ) { DamageInfo_SetDamage( damageInfo, 0 ); return }
			DamageInfo_SetDamage( damageInfo, DamageInfo_GetDamage( damageInfo ) * 2.0 )
		}
		// [PATCH P10 BEGIN]
		if( s_custom.activeEvent == "onebullet" || s_custom.activeEvent == "jumppad" )
		{
			if( !FS_PatchOn( 10 ) || ( attacker != victim && DamageInfo_GetDamage( damageInfo ) > 0 ) )
				DamageInfo_SetDamage( damageInfo, 999 )
		}
		// [PATCH P10 END]
		if( ( s_custom.modKnockback || s_custom.activeEvent == "knockback" ) && attacker != victim && IsAlive( victim ) )
		{
			float dmg = DamageInfo_GetDamage( damageInfo )
			vector dir = Normalize( victim.GetOrigin() - attacker.GetOrigin() )
			victim.SetVelocity( victim.GetVelocity() + dir * ( dmg * 12.0 ) + <0, 0, 140> )
		}

		float finalDmg = DamageInfo_GetDamage( damageInfo )
		if( zipContact && finalDmg > 0 ) s_custom.checkZipAllowed++
		if( vIsPlayer && attacker != victim && finalDmg > 0 )
		{
			if( s_custom.monitorEnabled && aSt.monitorShots > aSt.monitorLastHit && aSt.monitorWeapon == wepClass &&
				Time() - aSt.monitorJoined <= 300.0 && FS_MonitorNormal( attacker ) && FS_MonitorNormal( victim ) &&
				Distance( attacker.GetOrigin(), victim.GetOrigin() ) >= 180.0 && victim.GetVelocity().Length2D() >= 25.0 )
			{
				aSt.monitorLastHit = aSt.monitorShots
				aSt.monitorHits++
			}
			// [PATCH P31 BEGIN]
			float effectiveDmg = finalDmg
			if( FS_PatchOn( 31 ) )
				effectiveDmg = min( finalDmg, float( maxint( 1, victim.GetHealth() + victim.GetShieldHealth() ) ) )
			aSt.sessionDamage += int( effectiveDmg )
			// [PATCH P31 END]
			// [PATCH P19 BEGIN]
			int nemesisThresh = FS_PatchOn( 19 ) ? 10 : 3
			if( ( victim.GetPlatformUID() in aSt.diedToStreak ) && aSt.diedToStreak[ victim.GetPlatformUID() ] >= nemesisThresh && victim.GetShieldHealth() > 0 && victim.GetShieldHealth() - finalDmg <= 0 && !aSt.muteAlerts )
				Message( attacker, "CRACKED NEMESIS!", format( "You cracked %s's shields! Keep pushing!", victim.GetPlayerName() ), 3 )
			// [PATCH P19 END]
		}
	}
}

void function FS_TTV_OnPlayerKilled( entity victim, entity attacker, var damageInfo )
{
	FS_PlayerState vSt = FS_GetState( victim )
	vSt.monitorStreak = 0
	int victimPrevStreak = vSt.killStreak
	vSt.sessionDeaths++; vSt.killStreak = 0

	if( vSt.mode == MODE_TDM ) { FS_TDM_OnParticipantDied( victim, attacker ); return }

	if( vSt.mode == MODE_DUEL && vSt.activeDuelId in s_custom.activeDuels )
	{
		FS_DuelMatch d = s_custom.activeDuels[ vSt.activeDuelId ]
		if( IsValid( attacker ) && attacker.IsPlayer() && attacker != victim )
		{
			if( attacker.GetPlatformUID() == d.uidA ) d.scoreA++
			else if( attacker.GetPlatformUID() == d.uidB ) d.scoreB++
			Message( attacker, "DUEL SCORE", format( "%d : %d", d.scoreA, d.scoreB ), 3 )
			Message( victim, "DUEL SCORE", format( "%d : %d (Type /end to leave)", d.scoreA, d.scoreB ), 3 )
		}
		return
	}

	if( s_custom.zip1v1Active && vSt.zip1v1Realm != -1 )
	{
		if( IsValid( attacker ) && attacker.IsPlayer() && attacker != victim )
		{
			FS_PlayerState aStZip = FS_GetState( attacker )
			aStZip.sessionKills++; aStZip.killStreak++; aStZip.deathStreakNoKill = 0
		}
		FS_Zip1v1_OnPlayerDied( victim, attacker )
		return
	}

	if( IsValid( attacker ) && attacker.IsPlayer() && attacker != victim )
	{
		FS_PlayerState aSt = FS_GetState( attacker )
		aSt.sessionKills++; aSt.killStreak++; aSt.deathStreakNoKill = 0
		float sinceDetach = Time() - aSt.detachedAt
		if( aSt.mode == MODE_DM && !attacker.IsZiplining() && !attacker.IsMountingZipline() && sinceDetach <= ( attacker.IsOnGround() ? 0.42 : 0.95 ) )
			aSt.detachKills++
		if( s_custom.monitorEnabled && FS_MonitorNormal( attacker ) && FS_MonitorNormal( victim ) )
		{
			aSt.monitorStreak++
			if( aSt.monitorStreak == 20 ) FS_MonitorRecord( "STREAK", attacker, FS_MonitorClean( attacker.GetPlayerName() ) )
		}

		FS_TTV_Check360AndOneBullet( attacker, victim, damageInfo )

		// [PATCH P18 BEGIN]
		bool skipAcStats = FS_PatchOn( 18 ) && ( s_custom.modHS || s_custom.activeEvent == "hs" || s_custom.activeEvent == "jumppad" || s_custom.activeEvent == "onebullet" || s_custom.activeEvent == "kraber" || s_custom.activeEvent == "dodgeball" )
		if( !skipAcStats )
		{
			if( IsValidHeadShot( damageInfo, victim ) ) aSt.hsCount++
			if( Time() - aSt.recentKillTimestampsStart > 15.0 ) { aSt.recentKillTimestampsStart = Time(); aSt.recentFastKills = 1 }
			else aSt.recentFastKills++
		}
		// [PATCH P18 END]

		if( !aSt.acWarned && ( ( aSt.sessionKills >= 15 && ( float( aSt.hsCount ) / float( aSt.sessionKills ) ) > 0.65 ) || aSt.recentFastKills >= 8 ) )
		{
			aSt.acWarned = true
			entity owner = GetPlayerEntityByUID( OWNER_UID )
			if( IsValid( owner ) )
			{
				string acMsg = format( "%s: %d kills (%d%% HS, %d kills/15s)", attacker.GetPlayerName(), aSt.sessionKills, int( float(aSt.hsCount)/float(aSt.sessionKills)*100 ), aSt.recentFastKills )
				Message( owner, "[AC ALERT]", acMsg, 8 )
			}
		}

		// [PATCH P19 BEGIN]
		int nemesisThresh = FS_PatchOn( 19 ) ? 10 : 3
		int streakThresh = FS_PatchOn( 19 ) ? 15 : 5

		if( !( attacker.GetPlatformUID() in vSt.diedToStreak ) ) vSt.diedToStreak[ attacker.GetPlatformUID() ] <- 0
		vSt.diedToStreak[ attacker.GetPlatformUID() ]++
		if( vSt.diedToStreak[ attacker.GetPlatformUID() ] == nemesisThresh && !vSt.muteAlerts )
			Message( victim, "NEMESIS!", format( "%s killed you %dx in a row — get your revenge!", attacker.GetPlayerName(), nemesisThresh ), 4 )

		if( victim.GetPlatformUID() in aSt.diedToStreak )
		{
			if( aSt.diedToStreak[ victim.GetPlatformUID() ] >= nemesisThresh )
			{
				int lost = aSt.diedToStreak[ victim.GetPlatformUID() ]
				aSt.diedToStreak[ victim.GetPlatformUID() ] = 0
				if( !aSt.muteAlerts ) Message( attacker, "REVENGE!", format( "You took down %s (%d deaths)!", victim.GetPlayerName(), lost ), 4, "UI_PostGame_TitanPointIncrease" )
			}
			else if( FS_PatchOn( 19 ) )
			{
				aSt.diedToStreak[ victim.GetPlatformUID() ] = 0
			}
		}

		if( aSt.killStreak == streakThresh )
			foreach( entity p in GetPlayerArray() ) if( IsValid( p ) && p.DoesShareRealms( attacker ) && !FS_GetState( p ).muteAlerts ) Message( p, "BOUNTY TARGET!", format( "%s is on a %d-kill streak!", attacker.GetPlayerName(), streakThresh ), 3.5 )
		int chkVictimStreak = FS_PatchOn( 19 ) ? victimPrevStreak : vSt.killStreak
		if( chkVictimStreak >= streakThresh )
		{
			aSt.bountyKills++
			foreach( entity p in GetPlayerArray() ) if( IsValid( p ) && p.DoesShareRealms( attacker ) && !FS_GetState( p ).muteAlerts ) Message( p, "BOUNTY CLAIMED!", format( "%s ended %s's %d-kill streak!", attacker.GetPlayerName(), victim.GetPlayerName(), chkVictimStreak ), 4 )
		}

		vSt.deathStreakNoKill++
		if( vSt.deathStreakNoKill >= streakThresh && !vSt.antiTiltShown ) { vSt.antiTiltShown = true; Message( victim, "TIP", "Rough fight? Try /tdm (2v2), /chal <name> (1v1), or /rest!", 6 ) }
		// [PATCH P19 END]

		if( ( s_custom.modKillSwap || s_custom.activeEvent == "killswap" ) && IsAlive( attacker ) ) { attacker.SetVelocity( <0,0,0> ); attacker.SetOrigin( victim.GetOrigin() + <0,0,10> ) }
		if( s_custom.activeEvent == "juggernaut" && victim == s_custom.juggernautEnt ) FS_MakeJuggernaut( attacker )
		else if( s_custom.activeEvent == "hotpotato" && ( victim == s_custom.potatoEnt || attacker == s_custom.potatoEnt ) ) FS_SetHotPotatoHolder( attacker )
	}

	if( vSt.mode == MODE_DM && !FS_HasAnyActiveFun() && s_custom.activeArena == "ttv" )
	{
		s_custom.totalFightScore += 2.0
		if( victim.GetOrigin().z >= -3580.0 ) s_custom.roofFightScore += 2.0
	}
	FS_ClearPlayerTronOnly( vSt )
	if( s_custom.activeEvent == "chaos" ) FS_Chaos_CheckEnd()

	FS_RebalanceCombatRealms( true )
}

// ============================================================================
// ISOLATED REALM DOORS (Scenarios-Style Pair Dedupe + Dual-Link + Sync Callback)
// ============================================================================
void function FS_StopPlayerZipSounds( entity player )
{
	if( !IsValid( player ) ) return
	foreach( string alias in [ "player_zipline_loop", "3p_zipline_loop", "player_zipline_attach", "3p_zipline_attach" ] )
	{
		try { StopSoundOnEntity( player, alias ) } catch( e ) {}
	}
}

void function FS_TTV_OnZiplineStart( entity player, entity zipline )
{
	if( !IsValid( player ) ) return
	FS_GetState( player ).detachedAt = -10.0
	string uid = player.GetPlatformUID()
	float now = Time()
	float prev = ( uid in s_custom.lastZipAttachTime ) ? s_custom.lastZipAttachTime[ uid ] : -99.0
	s_custom.lastZipAttachTime[ uid ] <- now
	try { StopSoundOnEntity( player, "player_zipline_loop" ); StopSoundOnEntity( player, "3p_zipline_loop" ) } catch( e ) {}
	if( now - prev < 1.2 )
	{
		try { StopSoundOnEntity( player, "player_zipline_attach" ); StopSoundOnEntity( player, "3p_zipline_attach" ) } catch( e2 ) {}
	}

	thread function() : ( player ) {
		if( !IsValid( player ) ) return
		player.Signal( "FS_StopZipSoundWatch" )
		player.EndSignal( "FS_StopZipSoundWatch" )
		player.EndSignal( "OnDestroy" )
		player.EndSignal( "OnDeath" )
		OnThreadEnd( void function() : ( player ) {
			FS_StopPlayerZipSounds( player )
		})
		wait 0.1
		while( IsValid( player ) && IsAlive( player ) && player.IsZiplining() )
			WaitFrame()
	}()
}

void function FS_TTV_OnZiplineStop( entity player )
{
	if( !IsValid( player ) ) return
	FS_GetState( player ).detachedAt = Time()
	player.Signal( "FS_StopZipSoundWatch" )
	FS_StopPlayerZipSounds( player )
}

void function FS_TTV_InitDoorsCache()
{
	if( s_custom.doorsInitialized ) return
	s_custom.doorsInitialized = true

	array<entity> origs = clone GetAllPropDoors()
	array<entity> cachedDoors = []
	table<entity, bool> isConMap = {}
	foreach( entity d in origs )
	{
		if( !IsValid( d ) ) continue
		bool inTTV = ( Distance2D( d.GetOrigin(), <9864.35, 5497.93, -3567.97> ) <= 1500.0 )
		bool inCon = ( Distance2D( d.GetOrigin(), <1750.0, 5050.0, -3700.0> ) <= 1150.0 )
		if( !inTTV && !inCon ) continue
		cachedDoors.append( d )
		isConMap[ d ] <- ( inCon && !inTTV )
	}

	table<entity, entity> linkPartner = {}
	foreach( entity d in cachedDoors )
	{
		if( !IsValid( d ) ) continue
		entity linked = d.GetLinkEnt()
		if( IsValid( linked ) && linked != d && cachedDoors.contains( linked ) )
		{
			linkPartner[ d ] <- linked
			linkPartner[ linked ] <- d
		}
	}

	table<entity, bool> consumed = {}
	foreach( entity d in cachedDoors )
	{
		if( !IsValid( d ) || ( d in consumed ) ) continue
		consumed[ d ] <- true

		FS_DoorPair dp
		dp.originA = d.GetOrigin()
		dp.anglesA = d.GetAngles()
		dp.modelA = d.GetModelName()
		dp.scriptNameA = d.GetScriptName()
		dp.isConstruction = isConMap[ d ]

		if( d in linkPartner )
		{
			entity twin = linkPartner[ d ]
			if( IsValid( twin ) && !( twin in consumed ) )
			{
				consumed[ twin ] <- true
				dp.hasTwin = true
				dp.originB = twin.GetOrigin()
				dp.anglesB = twin.GetAngles()
				dp.modelB = twin.GetModelName()
				dp.scriptNameB = twin.GetScriptName()
			}
		}
		bool dupPos = false
		foreach( FS_DoorPair ex in s_custom.doorPairs )
		{
			if( Distance( ex.originA, dp.originA ) < 2.0 || ( ex.hasTwin && Distance( ex.originB, dp.originA ) < 2.0 ) ) { dupPos = true; break }
		}
		if( !dupPos ) s_custom.doorPairs.append( dp )
	}

	foreach( entity d in cachedDoors )
	{
		if( IsValid( d ) )
		{
			RemoveDoorFromManagedEntArray( d )
			d.Destroy()
		}
	}

	s_custom.ttvIndoorDoorSpawns.clear()
	foreach( FS_DoorPair dp in s_custom.doorPairs )
	{
		if( dp.isConstruction ) continue
		if( Distance2D( dp.originA, <9650.0, 5650.0, 0.0> ) > 520.0 ) continue
		vector fwd = AnglesToForward( dp.anglesA )
		vector rgt = AnglesToRight( dp.anglesA )
		array<vector> probes = [ dp.originA + fwd * 64.0, dp.originA - fwd * 64.0, dp.originA + rgt * 64.0, dp.originA - rgt * 64.0 ]
		foreach( vector pr in probes )
		{
			TraceResults gtr = TraceLine( pr + <0, 0, 32.0>, pr - <0, 0, 120.0>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
			if( gtr.fraction >= 1.0 || gtr.endPos.z > -3620.0 || gtr.endPos.z < -4350.0 ) continue
			vector cand = gtr.endPos + <0, 0, 6.0>
			TraceResults htr = TraceHull( cand, cand + <0, 0, 2.0>, <-18, -18, 0>, <18, 18, 78>, [], TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_PLAYER )
			if( htr.startSolid ) continue
			TraceResults ctr = TraceLine( cand + <0, 0, 4.0>, cand + <0, 0, 82.0>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
			if( ctr.fraction < 0.99 ) continue
			bool tooClose = false
			foreach( LocPair ex in s_custom.ttvIndoorDoorSpawns )
			{
				if( Distance( ex.origin, cand ) < 165.0 ) { tooClose = true; break }
			}
			if( !tooClose )
				s_custom.ttvIndoorDoorSpawns.append( NewLocPair( cand, <0, dp.anglesA.y, 0> ) )
		}
	}
}

void function FS_EnsureRealmDoors( int realm, string arenaOverride = "" )
{
	if( !s_custom.customDoorsEnabled || !Flowstate_DoorsEnabled() ) return
	if( realm in s_custom.realmDoors && s_custom.realmDoors[ realm ].len() > 0 ) return
	s_custom.realmDoors[ realm ] <- []
	// [PATCH P20 BEGIN]
	string useArena = ( FS_PatchOn( 20 ) && arenaOverride != "" ) ? arenaOverride : s_custom.activeArena
	bool filterByArena = !s_custom.bIsZoneBig || ( FS_PatchOn( 20 ) && arenaOverride != "" )
	// [PATCH P20 END]
	for( int i = 0; i < s_custom.doorPairs.len(); i++ )
	{
		FS_DoorPair dp = s_custom.doorPairs[ i ]
		if( filterByArena )
		{
			if( useArena == "construction" && !dp.isConstruction ) continue
			if( useArena != "construction" && dp.isConstruction ) continue
		}
		FS_SpawnDoorPairInRealm( i, realm, false )
	}
}

bool function FS_IsDoorSpotBlockedInRealm( vector pos, int realm )
{
	foreach( entity ent in ArrayEntSphere( pos, 55.0 ) )
	{
		if( !IsValid( ent ) ) continue
		if( !ent.IsPlayer() && !ent.IsNPC() ) continue
		if( ent.IsPlayer() && FS_IsPlayerInAdminObs( ent ) ) continue
		if( ent.IsInRealm( realm ) ) return true
	}
	return false
}

entity function FS_CreateRealmDoorEntity( vector pos, vector ang, asset mdl, string sname, int realm )
{
	entity door = CreateEntity( "prop_door" )
	door.SetOrigin( pos )
	door.SetAngles( ang )
	door.SetValueForModelKey( mdl )
	if( sname != "" ) door.SetScriptName( sname )
	door.RemoveFromAllRealms()
	door.AddToRealm( realm )
	return door
}

void function FS_FinalizeRealmDoor( entity door, int pairIdx, int realm, bool isTwinB, entity twinEnt )
{
	DispatchSpawn( door )
	door.RemoveFromAllRealms()
	door.AddToRealm( realm )
	try { AddEntityCallback_OnDamaged( door, FS_OnRealmDoorDamaged ) } catch( e ) {}

	if( !( realm in s_custom.realmDoors ) ) s_custom.realmDoors[ realm ] <- []
	s_custom.realmDoors[ realm ].append( door )

	FS_LiveDoorInfo info
	info.pairIdx = pairIdx
	info.realm = realm
	info.isTwinB = isTwinB
	info.twinEnt = twinEnt
	s_custom.liveDoorMap[ door ] <- info

	thread function() : ( door, pairIdx, realm, isTwinB )
	{
		svGlobal.levelEnt.EndSignal( "FS_StopRealmDoorThreads" )
		door.EndSignal( "OnDestroy" )
		OnThreadEnd( void function() : ( door, pairIdx, realm, isTwinB ) {
			if( door in s_custom.liveDoorMap ) delete s_custom.liveDoorMap[ door ]
			if( realm in s_custom.realmDoors ) s_custom.realmDoors[ realm ].fastremovebyvalue( door )
			if( !s_custom.doorsCleaningUp && s_custom.customDoorsEnabled && ( realm in s_custom.realmDoors ) )
				thread FS_RespawnDoorLeafDelayed( pairIdx, realm, isTwinB )
		})
		WaitForever()
	}()
}

void function FS_SpawnDoorPairInRealm( int pairIdx, int realm, bool checkBlocking )
{
	if( !s_custom.customDoorsEnabled || !Flowstate_DoorsEnabled() ) return
	if( file.tdmState != eTDMState.IN_PROGRESS && GetGameState() != eGameState.Playing ) return

	FS_DoorPair dp = s_custom.doorPairs[ pairIdx ]
	if( checkBlocking )
	{
		if( FS_IsDoorSpotBlockedInRealm( dp.originA, realm ) || ( dp.hasTwin && FS_IsDoorSpotBlockedInRealm( dp.originB, realm ) ) )
		{
			thread function() : ( pairIdx, realm ) {
				svGlobal.levelEnt.EndSignal( "FS_StopRealmDoorThreads" )
				wait 1.5
				FS_SpawnDoorPairInRealm( pairIdx, realm, true )
			}()
			return
		}
	}

	entity doorA = FS_CreateRealmDoorEntity( dp.originA, dp.anglesA, dp.modelA, dp.scriptNameA, realm )
	entity doorB = null
	if( dp.hasTwin )
	{
		doorB = FS_CreateRealmDoorEntity( dp.originB, dp.anglesB, dp.modelB, dp.scriptNameB, realm )
		doorA.LinkToEnt( doorB )
		doorB.LinkToEnt( doorA )
	}

	FS_FinalizeRealmDoor( doorA, pairIdx, realm, false, doorB )
	if( IsValid( doorB ) )
		FS_FinalizeRealmDoor( doorB, pairIdx, realm, true, doorA )
}

void function FS_RespawnDoorLeafDelayed( int pairIdx, int realm, bool isTwinB )
{
	svGlobal.levelEnt.EndSignal( "FS_StopRealmDoorThreads" )
	wait 20.0
	if( !( realm in s_custom.realmDoors ) || !s_custom.customDoorsEnabled ) return

	FS_DoorPair dp = s_custom.doorPairs[ pairIdx ]
	vector pos = isTwinB ? dp.originB : dp.originA
	vector ang = isTwinB ? dp.anglesB : dp.anglesA
	asset mdl = isTwinB ? dp.modelB : dp.modelA
	string sname = isTwinB ? dp.scriptNameB : dp.scriptNameA

	// Check if already alive at this spot
	foreach( entity d in s_custom.realmDoors[ realm ] )
	{
		if( IsValid( d ) && Distance( d.GetOrigin(), pos ) < 5.0 ) return
	}

	while( FS_IsDoorSpotBlockedInRealm( pos, realm ) )
	{
		wait 1.5
		if( !( realm in s_custom.realmDoors ) || !s_custom.customDoorsEnabled ) return
	}

	entity survivingTwin = null
	if( dp.hasTwin )
	{
		vector twinPos = isTwinB ? dp.originA : dp.originB
		foreach( entity d in s_custom.realmDoors[ realm ] )
		{
			if( IsValid( d ) && Distance( d.GetOrigin(), twinPos ) < 5.0 ) { survivingTwin = d; break }
		}
	}

	entity newDoor = FS_CreateRealmDoorEntity( pos, ang, mdl, sname, realm )
	if( IsValid( survivingTwin ) )
	{
		newDoor.LinkToEnt( survivingTwin )
		survivingTwin.LinkToEnt( newDoor )
		if( survivingTwin in s_custom.liveDoorMap ) s_custom.liveDoorMap[ survivingTwin ].twinEnt = newDoor
	}
	FS_FinalizeRealmDoor( newDoor, pairIdx, realm, isTwinB, survivingTwin )
}

void function FS_OnRealmDoorInteraction( entity door, entity user, entity oppositeDoor, bool opening )
{
	if( !IsValid( door ) ) return
	if( IsValid( oppositeDoor ) ) return
	entity twin = null
	if( door in s_custom.liveDoorMap )
		twin = s_custom.liveDoorMap[ door ].twinEnt

	if( IsValid( twin ) && door.DoesShareRealms( twin ) )
	{
		if( opening && !IsDoorOpen( twin ) )
			OpenDoor( twin, user )
		else if( !opening && IsDoorOpen( twin ) )
			CloseDoor( twin, user )
	}
}

void function FS_OnRealmDoorDamaged( entity door, var damageInfo )
{
	entity att = DamageInfo_GetAttacker( damageInfo )
	if( IsValid( att ) && att.IsPlayer() && ( FS_IsPlayerInRest( att ) || FS_IsPlayerInAdminObs( att ) ) )
		DamageInfo_SetDamage( damageInfo, 0 )
}

void function FS_CleanupRealmDoors( int realm )
{
	if( !( realm in s_custom.realmDoors ) ) return
	s_custom.doorsCleaningUp = true
	array<entity> l = clone s_custom.realmDoors[ realm ]
	delete s_custom.realmDoors[ realm ]
	foreach( entity d in l )
	{
		if( IsValid( d ) )
		{
			RemoveDoorFromManagedEntArray( d )
			d.Destroy()
		}
	}
	s_custom.doorsCleaningUp = false
}

void function FS_CleanupAllRealmDoors()
{
	s_custom.doorsCleaningUp = true
	array<entity> toDestroy = []
	foreach( int r, array<entity> l in s_custom.realmDoors )
		toDestroy.extend( l )
	s_custom.realmDoors.clear()
	s_custom.liveDoorMap.clear()
	foreach( entity d in toDestroy )
	{
		if( IsValid( d ) )
		{
			RemoveDoorFromManagedEntArray( d )
			d.Destroy()
		}
	}
	Signal( svGlobal.levelEnt, "FS_StopRealmDoorThreads" )
	s_custom.doorsCleaningUp = false
}

bool function FS_IsLightweightOnlyModel( string modelPath )
{
	string m = modelPath.tolower()
	if( m.find( "nessy_doll" ) != -1 ) return true
	if( m.find( "charm_hiswattson" ) != -1 ) return true
	if( m.find( "banshee" ) != -1 ) return true
	if( m.find( "w_master_chief" ) != -1 ) return true
	if( m.find( "sign_number_lit_" ) != -1 ) return true
	if( m.find( "holo_branthium_" ) != -1 ) return true
	if( m.find( "harvester_beam_mu1" ) != -1 ) return true
	return false
}

entity function FS_SpawnPermanentProp( asset mdl, vector pos, vector ang, float scale = 1.0, int skin = 0, string colorStr = "255 255 255", bool isSolid = false, float spinSpeed = 0.0, int fxType = 0, int alpha = 255, bool hasGlow = false, vector glowColor = <1, 1, 1>, float glowMul = 1.0, int spinAxis = 0 )
{
	try { PrecacheModel( mdl ) } catch( eP ) {}
	string mPath = string( mdl )
	bool lwOnly = FS_IsLightweightOnlyModel( mPath )
	bool effSolid = lwOnly ? false : isSolid
	bool hasVisualCustom = ( fabs( scale - 1.0 ) >= 0.001 || colorStr != "255 255 255" || skin > 0 )
	bool needDyn = ( !lwOnly && ( effSolid || alpha < 255 || spinSpeed != 0.0 || hasGlow || hasVisualCustom ) )
	string entClass = needDyn ? "prop_dynamic" : "prop_dynamic_lightweight"
	// [PATCH P25 BEGIN]
	if( FS_PatchOn( 25 ) )
	{
		if( spinSpeed != 0.0 )
			entClass = ( !effSolid && alpha == 255 && !hasVisualCustom ) ? "script_mover_lightweight" : "script_mover"
		else if( !effSolid && !hasGlow && alpha == 255 && !hasVisualCustom )
			entClass = "prop_dynamic_lightweight"
	}
	// [PATCH P25 END]
	entity prop = CreateEntity( entClass )
	prop.SetValueForModelKey( mdl )
	if( entClass == "script_mover_lightweight" || entClass == "script_mover" ) { try { prop.kv.SpawnAsPhysicsMover = 0 } catch( eSmP ) {} }
	prop.kv.solid = effSolid ? SOLID_VPHYSICS : 0
	prop.kv.fadedist = ( FS_PatchOn( 25 ) && !effSolid && !hasGlow && alpha == 255 && spinSpeed == 0.0 ) ? ( ( scale < 0.5 ) ? 1400 : 2200 ) : 9000
	if( alpha < 255 )
	{
		prop.kv.rendermode = 4
		prop.kv.renderamt = alpha
	}
	else
	{
		prop.kv.rendermode = 0
		prop.kv.renderamt = 255
	}
	prop.kv.rendercolor = colorStr
	try { prop.kv.disableshadows = 1 } catch( eDsP ) {}
	prop.SetOrigin( pos )
	prop.SetAngles( ang )
	DispatchSpawn( prop )
	if( !effSolid ) prop.NotSolid()
	else
	{
		prop.kv.CollisionGroup = TRACE_COLLISION_GROUP_PLAYER
		prop.kv.contents = CONTENTS_PLAYERCLIP | CONTENTS_BULLETCLIP | CONTENTS_MONSTERCLIP | CONTENTS_SOLID | CONTENTS_PHYSICSCLIP
		prop.AllowMantle()
	}
	prop.SetOrigin( pos )
	prop.SetAngles( ang )
	if( scale != 1.0 ) prop.SetModelScale( scale )
	if( alpha < 255 ) { try { prop.kv.rendermode = 4; prop.kv.renderamt = alpha } catch( eRaP ) {} }
	if( skin > 0 ) { try { prop.SetSkin( skin ) } catch( eSk ) {} }
	s_custom.decorProps.append( prop )
	// [PATCH P02 BEGIN]
	if( !FS_PatchOn( 2 ) || !file.playerSpawnedProps.contains( prop ) )
		file.playerSpawnedProps.append( prop )
	// [PATCH P02 END]

	entity fxEnt = null
	if( fxType > 0 )
	{
		asset fxAsset = $"P_item_bluelion"
		if( fxType == 2 ) fxAsset = $"P_LL_med_drone_jet_ctr_loop"
		else if( fxType == 3 ) fxAsset = $"P_chamber_celebration"
		else if( fxType == 4 ) fxAsset = $"P_impact_shieldbreaker_sparks"
		try {
			fxEnt = StartParticleEffectOnEntity_ReturnEntity( prop, GetParticleSystemIndex( fxAsset ), FX_PATTACH_ABSORIGIN_FOLLOW, -1 )
			if( IsValid( fxEnt ) ) s_custom.decorProps.append( fxEnt )
		} catch( eFx ) {}
	}

	FS_StudioProp sp
	sp.id = s_custom.nextStudioId++
	sp.modelPath = string( mdl )
	sp.prop = prop
	sp.fx = fxEnt
	sp.fxType = fxType
	sp.skin = skin
	sp.scale = scale
	sp.colorStr = colorStr
	sp.isSolid = isSolid
	sp.spinSpeed = spinSpeed
	sp.spinAxis = spinAxis
	sp.alpha = alpha
	sp.hasGlow = hasGlow
	sp.glowColor = glowColor
	sp.glowMul = glowMul
	FS_ApplyGlowOnly( sp )
	s_custom.studioProps.append( sp )
	return prop
}

void function FS_StudioSpinThread()
{
	Signal( svGlobal.levelEnt, "FS_StopSpinThread" )
	EndSignal( svGlobal.levelEnt, "FS_StopSpinThread" )
	float prevT = Time()
	table<entity, string> moverSpinSig = {}
	float nextCleanAt = 0.0
	while( true )
	{
		bool hasSpin = false
		bool hasNonMoverSpin = false
		bool useP25 = FS_PatchOn( 25 )
		foreach( FS_StudioProp sp in s_custom.studioProps )
		{
			if( !IsValid( sp.prop ) ) continue
			if( sp.spinSpeed != 0.0 && !sp.isHidden )
			{
				hasSpin = true
				if( useP25 )
				{
					string cls = ""
					try { cls = sp.prop.GetClassName() } catch( eC ) {}
					if( cls != "script_mover" && cls != "script_mover_lightweight" ) hasNonMoverSpin = true
				}
				else
				{
					hasNonMoverSpin = true
					break
				}
			}
			else if( sp.prop in moverSpinSig )
			{
				try { sp.prop.NonPhysicsStop() } catch( eStp ) {}
				delete moverSpinSig[ sp.prop ]
			}
		}
		wait ( hasSpin ? ( ( useP25 && !hasNonMoverSpin ) ? 0.5 : 0.05 ) : 0.5 )
		if( GetGameState() != eGameState.Playing ) { prevT = Time(); continue }
		float now = Time()
		float dtMul = clamp( ( now - prevT ) / 0.08, 0.1, 2.0 )
		prevT = now
		if( now >= nextCleanAt )
		{
			nextCleanAt = now + 10.0
			array<entity> deadMovers = []
			foreach( entity k, string sig in moverSpinSig ) if( !IsValid( k ) ) deadMovers.append( k )
			foreach( entity dk in deadMovers ) delete moverSpinSig[ dk ]
		}
		if( !hasSpin ) continue
		foreach( FS_StudioProp sp in s_custom.studioProps )
		{
			if( sp.spinSpeed != 0.0 && IsValid( sp.prop ) && !sp.isHidden )
			{
				if( useP25 )
				{
					string cls = ""
					try { cls = sp.prop.GetClassName() } catch( eC2 ) {}
					if( cls == "script_mover" || cls == "script_mover_lightweight" )
					{
						string wantSig = format( "%.3f_%d", sp.spinSpeed, sp.spinAxis )
						if( !( sp.prop in moverSpinSig ) || moverSpinSig[ sp.prop ] != wantSig )
						{
							float degPerSec = sp.spinSpeed * 12.5
							float dirSign = ( degPerSec >= 0.0 ) ? 1.0 : -1.0
							vector rotAxis = ( sp.spinAxis == 1 ) ? <0.0, dirSign, 0.0> : ( ( sp.spinAxis == 2 ) ? <dirSign, 0.0, 0.0> : <0.0, 0.0, dirSign> )
							try {
								sp.prop.NonPhysicsStop()
								sp.prop.NonPhysicsRotate( rotAxis, fabs( degPerSec ) )
								moverSpinSig[ sp.prop ] <- wantSig
							} catch( eRot ) {
								vector fbAdd = ( sp.spinAxis == 1 ) ? <sp.spinSpeed * dtMul, 0, 0> : ( ( sp.spinAxis == 2 ) ? <0, 0, sp.spinSpeed * dtMul> : <0, sp.spinSpeed * dtMul, 0> )
								sp.prop.SetAngles( sp.prop.GetAngles() + fbAdd )
							}
						}
						continue
					}
				}
				float dAng = sp.spinSpeed * dtMul
				vector addAng = ( sp.spinAxis == 1 ) ? <dAng, 0, 0> : ( ( sp.spinAxis == 2 ) ? <0, 0, dAng> : <0, dAng, 0> )
				sp.prop.SetAngles( sp.prop.GetAngles() + addAng )
			}
		}
	}
}

void function FS_TTV_SpawnIceDecor()
{
	FS_TTV_ClearDecor()
	// The saved scene owns the holiday corner. Never re-create deleted props here.
}

void function FS_TTV_ClearDecor() { foreach( entity e in s_custom.decorProps ) if( IsValid( e ) ) { file.playerSpawnedProps.fastremovebyvalue( e ); e.Destroy() }; s_custom.decorProps.clear() }
void function FS_TTV_OnRoundCleanup()
{
	FS_SpiderLabStop( "Смена раунда" )
	FS_FinishSiege()
	FS_LabCloseAll()
	s_custom.siegeResult = ""
	s_custom.siegeForce = false
	file.FallTriggersEnabled = false
	Signal( svGlobal.levelEnt, "FS_StopFallTriggers" )
	s_custom.recentSpawns.clear()
	s_custom.tallSafeCache.clear()
	// [PATCH P09 BEGIN]
	if( FS_PatchOn( 9 ) )
	{
		array<FS_TdmMatch> activeTdms = []
		foreach( int mid, FS_TdmMatch m in s_custom.activeTdmMatches ) activeTdms.append( m )
		foreach( FS_TdmMatch m in activeTdms ) FS_TDM_EndMatch( m, "ROUND ENDED" )
		array<entity> duelPlayers = []
		foreach( int did, FS_DuelMatch d in s_custom.activeDuels )
		{
			entity pA = GetPlayerEntityByUID( d.uidA )
			if( IsValid( pA ) ) duelPlayers.append( pA )
		}
		foreach( entity dp in duelPlayers ) FS_Duel_HandlePlayerLeave( dp, false )
		s_custom.duelInvites.clear()
		s_custom.autoFillCandidateEnd.clear()
	}
	// [PATCH P09 END]
	if( s_custom.zip1v1Active ) FS_EndZip1v1Event( false )
	FS_CleanupAllRealmDoors(); FS_TTV_ClearDecor(); FS_ClearTestDecorGrid(); FS_ClearStudioProps()
	for( int i = file.playerSpawnedProps.len() - 1; i >= 0; i-- )
	{
		if( !IsValid( file.playerSpawnedProps[ i ] ) ) file.playerSpawnedProps.remove( i )
	}
	s_custom.lastDeathOriginByUID.clear()
	s_custom.realmLowSince.clear()
	s_custom.realmLowWarned.clear()
	s_custom.realmLowLastCount.clear()
	s_custom.roofFightScore = 0.0
	s_custom.totalFightScore = 0.0
	s_custom.roundAutoEventsDone = 0
	s_custom.conTakeoverActive = false
	s_custom.conTakeoverEndTime = 0.0
	s_custom.conTakeoverDoneThisRound = false
	s_custom.conTakeoverStartFrac = RandomFloatRange( 0.18, 0.78 )
	// [PATCH P21-P23 BEGIN]
	s_custom.endRoundSpidersChecked = false
	s_custom.endRoundSpidersActive = false
	s_custom.roundActualStartTime = Time()
	s_custom.lastLongEventEndTime = 0.0
	s_custom.lastLongEventDuration = 0.0
	s_custom.con1EndTime = 0.0
	s_custom.con1Duration = 0.0
	s_custom.con1DoneThisRound = false
	s_custom.con2DoneThisRound = false
	s_custom.zipRuns = 0
	s_custom.zipWindowA = 0.0
	s_custom.autoZipPending = false
	foreach( entity zp in GetPlayerArray() )
	{
		if( !IsValid( zp ) ) continue
		FS_GetState( zp ).monitorStreak = 0
		FS_GetState( zp ).detachKills = 0
		FS_GetState( zp ).zipReturned = false
	}
    s_custom.conTakeoverStartTime = 0.0
    s_custom.conTakeoverWhich = 0
    s_custom.pendingLongEvent = ""
    s_custom.pendingLongEventStartAt = 0.0
    s_custom.pendingLongEventDur = 0.0
    s_custom.pendingLongEventConWhich = 0
    s_custom.zip1v1EndWarned = false
    s_custom.conEndWarned = false
    s_custom.firstLongEventChoice = CoinFlip() ? 1 : 2
	// [PATCH P21-P23 END]
	s_custom.activeArena = "ttv"
	foreach( string u, FS_PlayerState pst in s_custom.playersByUID )
	{
		pst.lockedTac = ""
		pst.randomAllChars = false
		pst.randomAllGuns = false
		if( pst.idleHidden && IsValid( pst.player ) ) FS_ClearIdleHiddenOnCmd( pst.player )
		else pst.idleHidden = false
		pst.specSwitchingRealm = false
		pst.specSwitchStartedAt = 0.0
		pst.specSessionId++
		pst.specPendingAction = ""
		pst.prevCombatRealm = -1
		pst.lastSpawnOrigin = <0,0,0>
		FS_ClearPlayerTronAndPortals( pst )
	}
}

void function FS_TTV_OnRoundPropsReady()
{
	FS_RebalanceCombatRealms( false, true )
	foreach( int r in s_custom.activeCombatRealms ) FS_EnsureRealmDoors( r )
	FS_EnsureRealmDoors( REALM_REST )
	foreach( int id, FS_TdmMatch m in s_custom.activeTdmMatches ) FS_EnsureRealmDoors( m.realm )
	foreach( int id, FS_DuelMatch d in s_custom.activeDuels ) FS_EnsureRealmDoors( d.realm, FS_PatchOn( 20 ) ? d.arena : "" )
	int preBuiltin = s_custom.studioProps.len()
	if( s_custom.decorEnabled ) FS_TTV_SpawnIceDecor()
	for( int bi = preBuiltin; bi < s_custom.studioProps.len(); bi++ ) s_custom.studioProps[ bi ].isBuiltin = true
	if( s_custom.studioAutoloadScene != "" && ( s_custom.studioAutoloadScene in s_custom.savedScenes ) )
		FS_SpawnStudioSceneFromRecords( s_custom.savedScenes[ s_custom.studioAutoloadScene ], null, true )
	if( s_custom.activeWeatherMode != "off" ) FS_ApplyWeatherMode( s_custom.activeWeatherMode, null )
}

// ============================================================================
// TEST DECOR GRID (Global Non-Repeating IDs #1..#140+) & LIVE DECOR STUDIO
// ============================================================================
void function FS_ClearTestDecorGrid()
{
	foreach( FS_TestGridEntry e in s_custom.testGridEntries )
	{
		if( IsValid( e.prop ) ) { file.playerSpawnedProps.fastremovebyvalue( e.prop ); e.prop.Destroy() }
	}
	s_custom.testGridEntries.clear()
	s_custom.lastShownGridId = -1
}

bool function ClientCommand_TestDecorClear( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	FS_ClearTestDecorGrid()
	Message( player, "DECOR GRID", "Cleared test decor grid.", 3 )
	return true
}

void function FS_TestDecor_ReportEntry( entity player, FS_TestGridEntry e, string via )
{
	string info = format( "#%d | %s (%s)", e.id, e.path, e.dimsStr )
	printt( "[DECOR-GRID " + via + "] " + info )
	Message( player, format( "DECOR #%d", e.id ), e.path + "\n" + e.dimsStr, 5 )
	FS_TTV_Notice( player, format( "[DECOR #%d] %s | %s", e.id, e.path, e.dimsStr ), true )
}

void function FS_TestDecor_ProximityCheck( entity owner )
{
	if( !IsValid( owner ) || !IsAlive( owner ) || s_custom.testGridEntries.len() == 0 ) return
	vector p = owner.GetOrigin()
	float bestD = 185.0
	int bestIdx = -1
	for( int i = 0; i < s_custom.testGridEntries.len(); i++ )
	{
		float d = Distance( p, s_custom.testGridEntries[i].pos )
		if( d < bestD ) { bestD = d; bestIdx = i }
	}
	if( bestIdx != -1 )
	{
		FS_TestGridEntry e = s_custom.testGridEntries[ bestIdx ]
		if( e.id != s_custom.lastShownGridId )
		{
			s_custom.lastShownGridId = e.id
			FS_TestDecor_ReportEntry( owner, e, "NEAR" )
		}
	}
}

bool function FS_TestDecor_RayInspect( entity player, bool warnOnMiss )
{
	if( !IsValid( player ) || s_custom.testGridEntries.len() == 0 )
	{
		if( warnOnMiss ) Message( player, "DECOR INFO", "No grid spawned! Use test_decor_grid 1..4.", 3 )
		return true
	}
	vector eye = player.EyePosition()
	vector fwd = AnglesToForward( player.EyeAngles() )
	float bestPerp = 240.0
	int bestIdx = -1
	for( int i = 0; i < s_custom.testGridEntries.len(); i++ )
	{
		vector pt = s_custom.testGridEntries[i].pos
		vector toP = pt - eye
		float along = DotProduct( toP, fwd )
		if( along < 10.0 || along > 4500.0 ) continue
		float perp = Distance( eye + fwd * along, pt )
		if( perp < bestPerp ) { bestPerp = perp; bestIdx = i }
	}
	if( bestIdx != -1 )
	{
		s_custom.lastShownGridId = s_custom.testGridEntries[ bestIdx ].id
		FS_TestDecor_ReportEntry( player, s_custom.testGridEntries[ bestIdx ], "AIM" )
	}
	else if( warnOnMiss )
	{
		Message( player, "DECOR INFO", "Aim directly at any prop or fly close in nc!", 3 )
	}
	return true
}

bool function ClientCommand_TestDecorInfo( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	return FS_TestDecor_RayInspect( player, true )
}

bool function ClientCommand_TestDecorGrid( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	int page = 1
	if( args.len() > 0 )
	{
		string a = args[0].tolower()
		if( a == "clear" || a == "0" ) return ClientCommand_TestDecorClear( player, [] )
		try { page = clamp( a.tointeger(), 1, 4 ).tointeger() } catch( e ) {}
	}

	FS_ClearTestDecorGrid()
	FS_GridCatalog cat = FS_GetGridCatalog()
	array<asset> all = cat.all
	int o2 = cat.page2Offset
	int o3 = cat.page3Offset
	int o4 = cat.page4Offset
	int startIdx = ( page == 1 ) ? 0 : ( ( page == 2 ) ? ( o2 - 1 ) : ( ( page == 3 ) ? ( o3 - 1 ) : ( o4 - 1 ) ) )
	int endIdx = ( page == 1 ) ? ( o2 - 1 ) : ( ( page == 2 ) ? ( o3 - 1 ) : ( ( page == 3 ) ? ( o4 - 1 ) : all.len() ) )

	vector startOrigin = <8200.0, 4200.0, -1000.0>
	int cols = 8
	float spacing = 480.0
	int spawnedCount = 0

	printt( format( "=== TEST DECOR GRID PAGE %d (Global IDs #%d..#%d) ===", page, startIdx + 1, endIdx ) )
	for( int globalIdx = startIdx; globalIdx < endIdx; globalIdx++ )
	{
		asset mdl = all[ globalIdx ]
		try { PrecacheModel( mdl ) } catch( eLaz ) {}
		int localIdx = globalIdx - startIdx
		int col = localIdx % cols
		int row = localIdx / cols
		vector cellPos = startOrigin + < float( col ) * spacing, float( row ) * spacing, 0.0 >

		try {
			entity prop = CreatePropDynamicLightweight( mdl, cellPos, <0, -90, 0>, 0, 35000 )
			prop.NotSolid()

			vector sz = prop.GetBoundingMaxs() - prop.GetBoundingMins()
			float maxDim = max( max( fabs(sz.x), fabs(sz.y) ), fabs(sz.z) )
			float appliedScale = 1.0
			if( maxDim > 0.1 && maxDim < 32.0 ) appliedScale = 3.5
			else if( maxDim >= 32.0 && maxDim < 85.0 ) appliedScale = 1.8
			else if( maxDim > 460.0 ) appliedScale = 0.45
			if( appliedScale != 1.0 ) prop.SetModelScale( appliedScale )

			vector mins = prop.GetBoundingMins() * appliedScale
			prop.SetOrigin( cellPos - <0, 0, mins.z> )

			FS_TestGridEntry entry
			entry.id = globalIdx + 1
			entry.path = string( mdl )
			entry.prop = prop
			entry.pos = prop.GetOrigin() + <0, 0, max( 35.0, (sz.z * appliedScale) * 0.4 )>
			entry.dimsStr = format( "raw %.0fx%.0fx%.0f | scale %.2f", sz.x, sz.y, sz.z, appliedScale )
			s_custom.testGridEntries.append( entry )
			file.playerSpawnedProps.append( prop )

			printt( format( "  #%03d -> %s (%s)", entry.id, entry.path, entry.dimsStr ) )
			spawnedCount++
		} catch( err ) {
			Warning( format( "[DECOR-GRID] Failed #%d %s", globalIdx + 1, string( mdl ) ) )
		}
	}

	if( IsAlive( player ) )
	{
	if( !FS_GetState( player ).adminObs ) FS_TTV_EnterAdminObs( player, true, false, false )
		else { FS_GetState( player ).adminNoclip = true; player.SetPhysics( MOVETYPE_NOCLIP ) }
		player.SetVelocity( <0,0,0> )
		player.SetOrigin( startOrigin + < spacing * 3.5, -520.0, 220.0 > )
		player.SetAngles( <10, 90, 0> )
	}

	string msg = format( "Page %d/4 | IDs #%d..#%d (%d props)\nUse d_spawn #<ID> to spawn & edit live!", page, startIdx + 1, endIdx, spawnedCount )
	Message( player, "TEST DECOR GRID", msg, 7 )
	FS_TTV_Notice( player, "[TEST DECOR GRID]\n" + msg, true )
	return true
}

// ---------- LIVE DECOR STUDIO (d_spawn, d_sel, d_move, d_nudge, d_here, d_rot, d_scale, d_color, d_glow, d_skin, d_spin, d_solid, d_fx, d_dup, d_del, d_export) ----------
FS_StudioProp ornull function FS_GetSelectedStudioProp()
{
	foreach( FS_StudioProp sp in s_custom.studioProps )
		if( sp.id == s_custom.selectedStudioId && IsValid( sp.prop ) ) return sp
	return null
}

// [PATCH P25 BEGIN]
int function FS_ParseDLightColorName( string name )
{
	switch( name.tolower() )
	{
		case "white": return 0
		case "red": return 1
		case "green": return 2
		case "blue":
		case "deepblue": return 3
		case "lightblue": return 4
		case "gold":
		case "yellow": return 5
		case "purple": return 6
		case "cyan": return 7
		case "lightgreen": return 8
		case "amber":
		case "brown": return 9
	}
	return -1
}
// [PATCH P25 END]

void function FS_ClearLightsAndSpritesInternal()
{
	foreach( FS_SavedDLight dl in s_custom.savedDynamicLights )
	{
		foreach( entity fe in dl.fallbackEnts )
		{
			if( IsValid( fe ) ) { try { fe.Destroy() } catch( eFe ) {} }
		}
		dl.fallbackEnts.clear()
		FS_SavedDLight offDl
		offDl.id = dl.id
		offDl.pos = dl.pos
		offDl.ang = dl.ang
		offDl.color = dl.color
		offDl.brightness = 0.0
		offDl.exponent = 0.0
		FS_BroadcastDynamicLight( offDl )
	}
	foreach( entity p in GetPlayerArray() )
	{
		if( IsValid( p ) ) { try { Remote_CallFunction_NonReplay( p, "ServerCallback_DeleteSpawnedClientSideDynamicLights" ) } catch( eClr ) {} }
	}
	s_custom.savedDynamicLights.clear()
	s_custom.nextDLightId = 10
	foreach( FS_SavedWSprite ws in s_custom.savedWSprites )
	{
		if( IsValid( ws.ent ) ) { try { ws.ent.Destroy() } catch( eWs ) {} }
	}
	s_custom.savedWSprites.clear()
	foreach( entity tw in s_custom.testWallProps )
	{
		if( IsValid( tw ) ) { try { tw.Destroy() } catch( eTw ) {} }
	}
	s_custom.testWallProps.clear()
}

void function FS_HandleDLightAir( entity player, array<string> args )
{
	if( !IsValid( player ) || !FS_IsOwner( player ) ) return
	if( !FS_PatchOn( 25 ) ) { Message( player, "PATCH 25 OFF", "Enable P25 via /patch 25 first!", 3 ); return }
	if( s_custom.savedDynamicLights.len() >= 90 ) { Message( player, "DLIGHT LIMIT", "Max 90 lights reached (/dlight_clear)", 3 ); return }
	int airCol = 0
	float airBr = 1024.0
	float airEx = 1.5
	int argIdx = 0
	if( args.len() >= 1 )
	{
		int pCol = FS_ParseDLightColorName( args[0] )
		if( pCol != -1 ) { airCol = pCol; argIdx = 1 }
		else
		{
			try {
				float numVal = args[0].tofloat()
				if( numVal >= 0.0 && numVal <= 9.0 && args[0].find( "." ) == -1 ) { airCol = numVal.tointeger(); argIdx = 1 }
			} catch( eAc ) {}
		}
	}
	if( args.len() > argIdx ) { try { airBr = clamp( args[ argIdx ].tofloat(), 100.0, 3000.0 ) } catch( eAb ) {} }
	if( args.len() > argIdx + 1 ) { try { airEx = clamp( args[ argIdx + 1 ].tofloat(), 0.2, 4.0 ) } catch( eAe ) {} }
	if( s_custom.nextDLightId > 100 ) s_custom.nextDLightId = 10
	FS_SavedDLight dl
	dl.id = s_custom.nextDLightId++
	dl.pos = player.EyePosition()
	dl.ang = <0,0,0>
	dl.color = airCol
	dl.brightness = airBr
	dl.exponent = airEx
	s_custom.savedDynamicLights.append( dl )
	FS_BroadcastDynamicLight( dl )
	Message( player, format( "AIR DLIGHT #%d", dl.id ), format( "Col=%d Rad=%.0f Exp=%.2f", airCol, airBr, airEx ), 3 )
	FS_TTV_Notice( player, format( "[AIR DLIGHT #%d] Col=%d (%s) Rad=%.0f Exp=%.2f", dl.id, airCol, FS_DLightColorIdToRGB( airCol ), airBr, airEx ), true )
}

bool function ClientCommand_DLightAir( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	FS_HandleDLightAir( player, args )
	return true
}

entity function FS_SpawnWSpriteInternal( vector spPos, string spCol, float spScale, entity ownerOrNull )
{
	entity spr = CreateEntity( "env_sprite" )
	spr.SetScriptName( "fs_wall_sprite_" + s_custom.testWallProps.len() )
	spr.kv.rendermode = 5
	spr.kv.origin = spPos
	spr.kv.angles = <0,0,0>
	spr.kv.fadedist = -1
	spr.kv.rendercolor = spCol
	spr.kv.renderamt = 255
	spr.kv.framerate = "10.0"
	spr.SetValueForModelKey( $"sprites/glow_05.vmt" )
	spr.kv.scale = format( "%.2f", spScale )
	spr.kv.spawnflags = 1
	spr.kv.GlowProxySize = 16.0
	spr.kv.HDRColorScale = 1.0
	DispatchSpawn( spr )
	EntFireByHandle( spr, "ShowSprite", "", 0, null, null )
	FS_ApplyBuilderRealms( spr, ownerOrNull )
	s_custom.testWallProps.append( spr )
	FS_SavedWSprite rec
	rec.pos = spPos
	rec.colorStr = spCol
	rec.scale = spScale
	rec.ent = spr
	s_custom.savedWSprites.append( rec )
	return spr
}

void function FS_ClearStudioProps( bool clearLights = true )
{
	if( clearLights ) FS_ClearLightsAndSpritesInternal()
	foreach( FS_StudioProp sp in s_custom.studioProps )
	{
		if( IsValid( sp.fx ) ) sp.fx.Destroy()
		if( IsValid( sp.prop ) ) { file.playerSpawnedProps.fastremovebyvalue( sp.prop ); sp.prop.Destroy() }
	}
	s_custom.studioProps.clear()
	for( int i = file.playerSpawnedProps.len() - 1; i >= 0; i-- )
	{
		if( !IsValid( file.playerSpawnedProps[ i ] ) ) file.playerSpawnedProps.remove( i )
	}
	s_custom.tallSafeCache.clear()
	s_custom.builderUndoStack.clear()
	s_custom.builderRedoStack.clear()
	s_custom.builderLastUndoPropId = -1
	s_custom.builderLastUndoGroup = ""
	s_custom.builderTwoPtStep = 0
	s_custom.builderTwoPtPropId = -1
	s_custom.builderTwoPtHasPlacedFirst = false
	s_custom.builderTwoPtCurGroup = ""
	s_custom.builderTwoPtAnchorHistory.clear()
	s_custom.builderTwoPtRedoAnchors.clear()
	FS_ClearTwoPtOrbs()
	s_custom.builderWallStep = 0
	FS_ClearWallOrbs()
	s_custom.builderGroupSelectMode = false
	s_custom.builderSelectedGroup = ""
	s_custom.builderLastHoverId = -1
	s_custom.selectedStudioId = -1
	s_custom.builderPreviewId = -1
	s_custom.builderPreviewIds.clear()
	s_custom.builderRowAnchorPos = <0, 0, 0>
	s_custom.builderCarrySelected = false
	s_custom.builderFineTune = false
	s_custom.builderShowSolidDebug = false
	if( IsValid( s_custom.builderAimOrb ) ) { try { s_custom.builderAimOrb.Destroy() } catch( eAo ) {}; s_custom.builderAimOrb = null }
	foreach( entity doEnt in s_custom.builderDebugOrbs ) { if( IsValid( doEnt ) ) try { doEnt.Destroy() } catch( eDo ) {} }
	s_custom.builderDebugOrbs.clear()
	entity owner = GetPlayerEntityByUID( OWNER_UID )
	if( IsValid( owner ) && IsAlive( owner ) )
		owner.SetPhysics( FS_GetState( owner ).adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
}

string function FS_ResolveStudioModelPath( string q )
{
	string s = strip( q )
	if( s.len() > 1 && s.slice( 0, 1 ) == "#" ) s = s.slice( 1 )
	array<asset> all = FS_GetGridCatalog().all
	bool isNum = true
	for( int i = 0; i < s.len(); i++ ) { int ch = expect int( s[i] ); if( ch < '0' || ch > '9' ) { isNum = false; break } }
	if( isNum && s.len() > 0 )
	{
		int id = s.tointeger()
		if( id >= 1 && id <= all.len() ) return string( all[ id - 1 ] )
	}
	if( s.find( "mdl/" ) == 0 ) return s
	foreach( asset a in all )
	{
		string p = string( a )
		if( p.tolower().find( s.tolower() ) != -1 ) return p
	}
	foreach( FS_BuilderCat cat in FS_GetBuilderCategories() )
	{
		foreach( asset a in cat.models )
		{
			string p = string( a )
			if( p.tolower().find( s.tolower() ) != -1 ) return p
		}
	}
	return s
}

entity function FS_CreateGameTextFixed( string fixedName, string msg, float xPos, float yPos, int channel, string color, float fadein, float fadeout, float holdtime )
{
	entity game_text = CreateEntity( "game_text" )
	game_text.SetScriptName( fixedName )
	game_text.kv.message = msg
	game_text.kv["x"] = xPos
	game_text.kv["y"] = yPos
	game_text.kv.channel = channel
	game_text.kv.color = color
	game_text.kv.color2 = "240 110 0"
	game_text.kv.fadein = fadein
	game_text.kv.fadeout = fadeout
	game_text.kv.holdtime = holdtime
	game_text.kv.fxtime = "0.25"
	DispatchSpawn( game_text )
	return game_text
}

void function FS_BuilderHUD( entity player, string title, string body )
{
	if( !IsValid( player ) || !player.IsPlayer() ) return
	if( title.find( "AIM #" ) == 0 ) return
	float now = Time()
	if( title.find( "WHEEL [" ) == 0 && now < s_custom.nextBuilderHudMsg ) return
	s_custom.nextBuilderHudMsg = now + 0.45
	Message( player, title, body, 2.2 )
}

void function FS_TickGodModeHud()
{
	return
}

void function FS_ApplyBuilderRealms( entity prop, entity owner )
{
	if( !IsValid( prop ) ) return
	prop.RemoveFromAllRealms()
	if( s_custom.bBuilderRealmOnly && IsValid( owner ) )
	{
		FS_PlayerState st = FS_GetState( owner )
		if( !st.adminWatchAll )
		{
			int r = FS_GetSafeAISpawnRealm( owner )
			prop.AddToRealm( r )
			return
		}
	}
	for( int r = 0; r <= MAX_COMBAT_REALMS; r++ ) prop.AddToRealm( r )
	prop.AddToRealm( REALM_REST )
	for( int r2 = REALM_TDM_FIRST; r2 <= REALM_SHADOWBAN; r2++ ) prop.AddToRealm( r2 )
}

string function FS_FormatUnixDateTime( int unixSec, int tzOffsetSec = 3600 )
{
	int t = unixSec + tzOffsetSec
	if( t < 0 ) t = 0
	int sec = t % 60
	int min = ( t / 60 ) % 60
	int hour = ( t / 3600 ) % 24
	int z = ( t / 86400 ) + 719468
	int era = z / 146097
	int doe = z - era * 146097
	int yoe = ( doe - doe / 1460 + doe / 36524 - doe / 146096 ) / 365
	int y = yoe + era * 400
	int doy = doe - ( 365 * yoe + yoe / 4 - yoe / 100 )
	int mp = ( 5 * doy + 2 ) / 153
	int d = doy - ( 153 * mp + 2 ) / 5 + 1
	int m = mp + ( ( mp < 10 ) ? 3 : -9 )
	y += ( m <= 2 ) ? 1 : 0
	return format( "%04d-%02d-%02d %02d:%02d:%02d", y, m, d, hour, min, sec )
}

string function FS_FormatUnixStampFile( int unixSec, int tzOffsetSec = 3600 )
{
	int t = unixSec + tzOffsetSec
	if( t < 0 ) t = 0
	int sec = t % 60
	int min = ( t / 60 ) % 60
	int hour = ( t / 3600 ) % 24
	int z = ( t / 86400 ) + 719468
	int era = z / 146097
	int doe = z - era * 146097
	int yoe = ( doe - doe / 1460 + doe / 36524 - doe / 146096 ) / 365
	int y = yoe + era * 400
	int doy = doe - ( 365 * yoe + yoe / 4 - yoe / 100 )
	int mp = ( 5 * doy + 2 ) / 153
	int d = doy - ( 153 * mp + 2 ) / 5 + 1
	int m = mp + ( ( mp < 10 ) ? 3 : -9 )
	y += ( m <= 2 ) ? 1 : 0
	return format( "scripts/vscripts/chat_log_%04d-%02d-%02d_%02d-%02d-%02d.txt", y, m, d, hour, min, sec )
}

// Optional local feed. No web requests or per-shot file writes in the game VM.
string function FS_MonitorClean( string value )
{
	string cleaned = ""
	for( int n = 0; n < value.len(); n++ )
	{
		string c = value.slice( n, n + 1 )
		cleaned += ( c == "|" || c == "\n" || c == "\r" ) ? " " : c
	}
	return cleaned
}

bool function FS_MonitorAutomatic( string name )
{
	const array<string> allowed = [ "mp_weapon_pdw", "mp_weapon_r97", "mp_weapon_volt_smg", "mp_weapon_rspn101", "mp_weapon_vinson", "mp_weapon_energy_ar", "mp_weapon_alternator_smg" ]
	return allowed.contains( name )
}

bool function FS_MonitorNormal( entity p )
{
	FS_PlayerState st = FS_GetState( p )
	return file.tdmState == eTDMState.IN_PROGRESS && st.mode == MODE_DM && !st.idleHidden && !st.adminObs && !st.adminGod && st.labRealm == 0 &&
		!s_custom.endRoundSpidersActive && !s_custom.zip1v1Active && !FS_HasAnyActiveFun()
}

string function FS_MonitorMode( entity p )
{
	FS_PlayerState st = FS_GetState( p )
	if( st.labRealm != 0 || st.adminObs || st.adminGod || st.mode == MODE_SHADOWBAN ) return "EXCLUDED"
	if( file.tdmState != eTDMState.IN_PROGRESS ) return "BREAK"
	if( s_custom.endRoundSpidersActive ) return "SIEGE"
	if( st.mode == MODE_REST ) return "REST"
	if( st.mode == MODE_DUEL ) return "DUEL"
	if( st.mode == MODE_TDM ) return "2V2"
	if( st.zip1v1Realm != -1 || st.zip1v1InQueue ) return "ZIP"
	if( p.p.isSpectating ) return "SPEC"
	if( s_custom.activeEvent != "" ) return s_custom.activeEvent
	if( FS_HasAnyActiveFun() ) return "MODIFIER"
	return s_custom.activeArena == "construction" ? "CON" : "DM"
}

void function FS_MonitorRecord( string kind, entity p, string data )
{
	if( !s_custom.monitorEnabled || s_custom.monitorBuffer.len() > 32000 ) return
	try { s_custom.monitorBuffer += format( "%d|%s|%s|%s\n", GetUnixTimestamp(), kind, p.GetPlatformUID(), data ) }
	catch( err ) { s_custom.monitorEnabled = false; s_custom.checkMonitor++ }
}

void function FS_MonitorFlush( float now, array<entity> players )
{
	int stamp = GetUnixTimestamp()
	if( s_custom.monitorRound == 0 ) s_custom.monitorRound = stamp
	int seq = s_custom.monitorSeq++
	string block = format( "BEGIN|%d|%d|%d|%d\n", stamp, seq, s_custom.monitorRound, s_custom.customRealmSize )
	block += s_custom.monitorBuffer
	foreach( entity p in players )
	{
		if( !IsValid( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		int idle = ( st.zip1v1InQueue || p.p.isSpectating || s_custom.endRoundSpidersActive ) ? 0 : maxint( 0, int( now - st.lastActiveInputTime ) )
		block += format( "%d|SAMPLE|%s|%s|%d|%d|%d|%s\n", stamp, p.GetPlatformUID(), FS_MonitorMode( p ), idle, st.monitorShots, st.monitorHits, FS_MonitorClean( p.GetPlayerName() ) )
	}
	DevTextBufferClear()
	DevTextBufferWrite( block + format( "END|%d\n", seq ) )
	DevTextBufferDumpToFile( format( "scripts/vscripts/ttv_feed_%d.txt", seq % 8 ) )
	s_custom.monitorBuffer = ""
}
void function FS_AppendChatLog( entity player, int realmNum, string modeTag, string rawMsg )
{
	try {
		int ts = 0
		try { ts = GetUnixTimestamp() } catch( eTs ) { ts = 0 }
		string dtStr = ( ts > 0 ) ? FS_FormatUnixDateTime( ts, 3600 ) : format( "BOOT+%.0fs", Time() )
		if( s_custom.chatLogFile == "" )
		{
			s_custom.chatLogFile = ( ts > 0 ) ? FS_FormatUnixStampFile( ts, 3600 ) : "scripts/vscripts/chat_log_boot.txt"
			s_custom.chatLogBuffer = "// CROSS-REALM CHAT LOG STARTED: " + dtStr + "\n"
		}
		string pName = IsValid( player ) ? player.GetPlayerName() : "UNKNOWN"
		string uid = IsValid( player ) ? player.GetPlatformUID() : "0"
		string cleanTag = ( modeTag.len() > 0 ) ? modeTag : "DM"
		string line = format( "[%s] [Realm:%d | %s] [UID:%s] %s: %s\n", dtStr, realmNum, cleanTag, uid, pName, rawMsg )
		// [PATCH P06 BEGIN]
		int maxBuf = FS_PatchOn( 6 ) ? 96000 : 450000
		if( s_custom.chatLogBuffer.len() + line.len() > maxBuf )
		{
			if( FS_PatchOn( 6 ) && s_custom.chatLogBuffer.len() > 0 )
			{
				DevTextBufferClear()
				DevTextBufferWrite( s_custom.chatLogBuffer )
				DevTextBufferDumpToFile( s_custom.chatLogFile )
			}
			s_custom.chatLogFile = ( ts > 0 ) ? FS_FormatUnixStampFile( ts, 3600 ) : format( "scripts/vscripts/chat_log_part_%.0f.txt", Time() )
			s_custom.chatLogBuffer = "// CROSS-REALM CHAT LOG CONTINUED: " + dtStr + "\n"
		}
		s_custom.chatLogBuffer += line
		if( !FS_PatchOn( 6 ) || Time() >= s_custom.nextChatLogFlush )
		{
			DevTextBufferClear()
			DevTextBufferWrite( s_custom.chatLogBuffer )
			DevTextBufferDumpToFile( s_custom.chatLogFile )
			if( FS_PatchOn( 6 ) ) s_custom.nextChatLogFlush = Time() + 30.0
		}
		// [PATCH P06 END]
	} catch( eLog ) {}
}

void function FS_ClearTwoPtOrbs()
{
	foreach( entity o in s_custom.builderTwoPtOrbs )
	{
		if( IsValid( o ) ) { try { o.Destroy() } catch( eO ) {} }
	}
	s_custom.builderTwoPtOrbs.clear()
}

void function FS_SpawnTwoPtOrb( vector pos, string colorStr )
{
	try {
		entity orb = FS_StudioCreateEntity( "mdl/fx/plasma_sphere_01.rmdl", pos, <0,0,0>, 0.045, 0, colorStr, false, 255, true, false )
		file.playerSpawnedProps.fastremovebyvalue( orb )
		Highlight_SetNeutralHighlight( orb, "survival_item_common" )
		s_custom.builderTwoPtOrbs.append( orb )
	} catch( eSo ) {}
}

vector function FS_RayPropSurfaceHit( entity player, FS_StudioProp s )
{
	vector eye = player.EyePosition()
	vector fwd = AnglesToForward( player.EyeAngles() )
	if( s.isSolid )
	{
		TraceResults tr = TraceLine( eye, eye + fwd * 4500.0, [ player ], TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
		if( tr.fraction < 1.0 && tr.hitEnt == s.prop ) return tr.endPos
	}
	vector org = s.prop.GetOrigin()
	vector ang = s.prop.GetAngles()
	vector ax = AnglesToForward( ang )
	vector ay = -AnglesToRight( ang )
	vector az = AnglesToUp( ang )
	vector bMin = < -12.0, -12.0, -12.0 >
	vector bMax = < 12.0, 12.0, 12.0 >
	try {
		vector m0 = s.prop.GetBoundingMins() * s.scale
		vector m1 = s.prop.GetBoundingMaxs() * s.scale
		if( LengthSqr( m1 - m0 ) > 1.0 ) { bMin = m0; bMax = m1 }
	} catch( eB ) {}

	vector relW = eye - org
	vector relL = < DotProduct( relW, ax ), DotProduct( relW, ay ), DotProduct( relW, az ) >
	vector dirL = < DotProduct( fwd, ax ), DotProduct( fwd, ay ), DotProduct( fwd, az ) >

	float tMin = 0.0
	float tMax = 4500.0
	bool hit = true
	if( fabs( dirL.x ) < 0.0001 ) { if( relL.x < bMin.x || relL.x > bMax.x ) hit = false }
	else {
		float t1 = ( bMin.x - relL.x ) / dirL.x; float t2 = ( bMax.x - relL.x ) / dirL.x
		if( t1 > t2 ) { float tt = t1; t1 = t2; t2 = tt }
		if( t1 > tMin ) tMin = t1; if( t2 < tMax ) tMax = t2; if( tMin > tMax ) hit = false
	}
	if( hit ) {
		if( fabs( dirL.y ) < 0.0001 ) { if( relL.y < bMin.y || relL.y > bMax.y ) hit = false }
		else {
			float t1 = ( bMin.y - relL.y ) / dirL.y; float t2 = ( bMax.y - relL.y ) / dirL.y
			if( t1 > t2 ) { float tt = t1; t1 = t2; t2 = tt }
			if( t1 > tMin ) tMin = t1; if( t2 < tMax ) tMax = t2; if( tMin > tMax ) hit = false
		}
	}
	if( hit ) {
		if( fabs( dirL.z ) < 0.0001 ) { if( relL.z < bMin.z || relL.z > bMax.z ) hit = false }
		else {
			float t1 = ( bMin.z - relL.z ) / dirL.z; float t2 = ( bMax.z - relL.z ) / dirL.z
			if( t1 > t2 ) { float tt = t1; t1 = t2; t2 = tt }
			if( t1 > tMin ) tMin = t1; if( t2 < tMax ) tMax = t2; if( tMin > tMax ) hit = false
		}
	}
	if( hit && tMin >= 0.0 && tMin <= 4500.0 ) return eye + fwd * tMin
	float denom = DotProduct( fwd, fwd )
	float tFallback = max( 10.0, DotProduct( org - eye, fwd ) / max( 0.001, denom ) )
	return eye + fwd * tFallback
}

struct FS_TwoPtRayHit
{
	bool hit = false
	float dist = 999999.0
	vector pos = <0, 0, 0>
	string label = "AIR"
}

struct FS_TwoPtXform
{
	vector org = <0, 0, 0>
	vector ang = <0, 0, 0>
	float scale = 1.0
}

FS_TwoPtRayHit function FS_RayIntersectPropOBB( vector eye, vector fwd, FS_StudioProp s, float maxDist )
{
	FS_TwoPtRayHit res
	if( !IsValid( s.prop ) ) return res
	vector org = s.prop.GetOrigin()
	vector ang = s.prop.GetAngles()
	vector ax = AnglesToForward( ang )
	vector ay = -AnglesToRight( ang )
	vector az = AnglesToUp( ang )
	vector bMin = < -12.0, -12.0, -12.0 >
	vector bMax = < 12.0, 12.0, 12.0 >
	try {
		vector m0 = s.prop.GetBoundingMins() * s.scale
		vector m1 = s.prop.GetBoundingMaxs() * s.scale
		if( LengthSqr( m1 - m0 ) > 1.0 ) { bMin = m0; bMax = m1 }
	} catch( eB ) {}

	vector relW = eye - org
	vector relL = < DotProduct( relW, ax ), DotProduct( relW, ay ), DotProduct( relW, az ) >
	vector dirL = < DotProduct( fwd, ax ), DotProduct( fwd, ay ), DotProduct( fwd, az ) >

	float tMin = 0.0
	float tMax = maxDist
	bool hit = true
	if( fabs( dirL.x ) < 0.0001 ) { if( relL.x < bMin.x || relL.x > bMax.x ) hit = false }
	else {
		float t1 = ( bMin.x - relL.x ) / dirL.x; float t2 = ( bMax.x - relL.x ) / dirL.x
		if( t1 > t2 ) { float tt = t1; t1 = t2; t2 = tt }
		if( t1 > tMin ) tMin = t1; if( t2 < tMax ) tMax = t2; if( tMin > tMax ) hit = false
	}
	if( hit ) {
		if( fabs( dirL.y ) < 0.0001 ) { if( relL.y < bMin.y || relL.y > bMax.y ) hit = false }
		else {
			float t1 = ( bMin.y - relL.y ) / dirL.y; float t2 = ( bMax.y - relL.y ) / dirL.y
			if( t1 > t2 ) { float tt = t1; t1 = t2; t2 = tt }
			if( t1 > tMin ) tMin = t1; if( t2 < tMax ) tMax = t2; if( tMin > tMax ) hit = false
		}
	}
	if( hit ) {
		if( fabs( dirL.z ) < 0.0001 ) { if( relL.z < bMin.z || relL.z > bMax.z ) hit = false }
		else {
			float t1 = ( bMin.z - relL.z ) / dirL.z; float t2 = ( bMax.z - relL.z ) / dirL.z
			if( t1 > t2 ) { float tt = t1; t1 = t2; t2 = tt }
			if( t1 > tMin ) tMin = t1; if( t2 < tMax ) tMax = t2; if( tMin > tMax ) hit = false
		}
	}
	if( hit && tMin > 4.0 && tMin < maxDist )
	{
		res.hit = true
		res.dist = tMin
		res.pos = eye + fwd * tMin
	}
	return res
}

FS_TwoPtRayHit function FS_TwoPtPickTargetPoint( entity player, array<int> ignoreIds, array<entity> ignoreEnts )
{
	vector eye = player.EyePosition()
	vector fwd = AnglesToForward( player.EyeAngles() )
	TraceResults trW = TraceLine( eye, eye + fwd * 4500.0, ignoreEnts, TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
	FS_TwoPtRayHit best
	if( trW.fraction < 1.0 )
	{
		best.hit = true
		best.dist = Distance( eye, trW.endPos )
		best.pos = trW.endPos
		best.label = "WORLD"
	}
	else
	{
		best.hit = false
		best.dist = 300.0
		best.pos = eye + fwd * 300.0
		best.label = "AIR"
	}

	foreach( FS_StudioProp sp in s_custom.studioProps )
	{
		if( !IsValid( sp.prop ) || sp.isHidden ) continue
		if( ignoreIds.contains( sp.id ) ) continue
		FS_TwoPtRayHit pHit = FS_RayIntersectPropOBB( eye, fwd, sp, best.dist )
		if( pHit.hit && pHit.dist < best.dist )
		{
			best.hit = true
			best.dist = pHit.dist
			best.pos = pHit.pos
			best.label = format( "PROP #%d", sp.id )
		}
	}
	return best
}

FS_TwoPtXform function FS_ComputeTwoPtTransform( vector w1, vector w2 )
{
	FS_TwoPtXform xf
	float dWorld = Distance( w1, w2 )
	float dLocal = Distance( s_custom.builderTwoPtLocal1, s_custom.builderTwoPtLocal2 )
	float newScale = clamp( dWorld / max( 0.001, dLocal ), 0.005, 1000.0 )

	vector lFwd = Normalize( s_custom.builderTwoPtLocal2 - s_custom.builderTwoPtLocal1 )
	vector lUpHint = ( fabs( lFwd.z ) > 0.96 ) ? <1, 0, 0> : <0, 0, 1>
	vector lLeft = Normalize( < lUpHint.y * lFwd.z - lUpHint.z * lFwd.y, lUpHint.z * lFwd.x - lUpHint.x * lFwd.z, lUpHint.x * lFwd.y - lUpHint.y * lFwd.x > )
	vector lUp = < lFwd.y * lLeft.z - lFwd.z * lLeft.y, lFwd.z * lLeft.x - lFwd.x * lLeft.z, lFwd.x * lLeft.y - lFwd.y * lLeft.x >

	vector wFwd = Normalize( w2 - w1 )
	vector wUpHint = ( fabs( wFwd.z ) > 0.96 ) ? <1, 0, 0> : <0, 0, 1>
	vector wLeft = Normalize( < wUpHint.y * wFwd.z - wUpHint.z * wFwd.y, wUpHint.z * wFwd.x - wUpHint.x * wFwd.z, wUpHint.x * wFwd.y - wUpHint.y * wFwd.x > )
	vector wUp = < wFwd.y * wLeft.z - wFwd.z * wLeft.y, wFwd.z * wLeft.x - wFwd.x * wLeft.z, wFwd.x * wLeft.y - wFwd.y * wLeft.x >

	vector newX = wFwd * lFwd.x + wLeft * lLeft.x + wUp * lUp.x
	vector newY = wFwd * lFwd.y + wLeft * lLeft.y + wUp * lUp.y
	vector newZ = wFwd * lFwd.z + wLeft * lLeft.z + wUp * lUp.z

	float rad2deg = 57.2957795
	float xyLen = sqrt( newX.x * newX.x + newX.y * newX.y )
	float pitch = atan2( -newX.z, xyLen ) * rad2deg
	float yaw = 0.0
	float roll = 0.0
	if( xyLen > 0.001 )
	{
		yaw = atan2( newX.y, newX.x ) * rad2deg
		roll = atan2( newY.z, newZ.z ) * rad2deg
	}
	else
	{
		yaw = atan2( -newY.x, newY.y ) * rad2deg
	}
	vector newAng = < pitch, yaw, roll >
	vector axN = AnglesToForward( newAng )
	vector ayN = -AnglesToRight( newAng )
	vector azN = AnglesToUp( newAng )
	vector lp1 = s_custom.builderTwoPtLocal1
	vector newOrg = w1 - ( axN * lp1.x + ayN * lp1.y + azN * lp1.z ) * newScale

	xf.org = newOrg
	xf.ang = newAng
	xf.scale = newScale
	return xf
}

FS_StudioProp function FS_SpawnTwoPtLinkClone( FS_StudioProp src, vector pos, vector ang, float scale )
{
	entity dupEnt = FS_StudioCreateEntity( src.modelPath, pos, ang, scale, src.skin, src.colorStr, src.isSolid, src.alpha, true, false )
	FS_StudioProp np
	np.id = s_custom.nextStudioId++
	np.modelPath = src.modelPath
	np.prop = dupEnt
	np.scale = scale
	np.skin = src.skin
	np.colorStr = src.colorStr
	np.isSolid = src.isSolid
	np.spinSpeed = src.spinSpeed
	np.spinAxis = src.spinAxis
	np.alpha = src.alpha
	np.hasGlow = src.hasGlow
	np.glowColor = src.glowColor
	np.glowMul = src.glowMul
	np.fxType = src.fxType
	np.groupName = ( src.groupName == "" ) ? s_custom.builderActiveGroup : src.groupName
	if( np.fxType > 0 )
	{
		asset fxAsset = $"P_item_bluelion"
		if( np.fxType == 2 ) fxAsset = $"P_LL_med_drone_jet_ctr_loop"
		else if( np.fxType == 3 ) fxAsset = $"P_chamber_celebration"
		else if( np.fxType == 4 ) fxAsset = $"P_impact_shieldbreaker_sparks"
		try { np.fx = StartParticleEffectOnEntity_ReturnEntity( np.prop, GetParticleSystemIndex( fxAsset ), FX_PATTACH_ABSORIGIN_FOLLOW, -1 ) } catch( eFxC ) {}
	}
	FS_ApplyGlowOnly( np )
	s_custom.studioProps.append( np )
	return np
}

vector function FS_Cross( vector a, vector b )
{
	return < a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x >
}

vector function FS_MatrixToEuler( vector newX, vector newY, vector newZ )
{
	float rad2deg = 57.2957795
	float xyLen = sqrt( newX.x * newX.x + newX.y * newX.y )
	float pitch = atan2( -newX.z, xyLen ) * rad2deg
	float yaw = 0.0
	float roll = 0.0
	if( xyLen > 0.001 )
	{
		yaw = atan2( newX.y, newX.x ) * rad2deg
		roll = atan2( newY.z, newZ.z ) * rad2deg
	}
	else
	{
		yaw = atan2( -newY.x, newY.y ) * rad2deg
	}
	return < pitch, yaw, roll >
}

vector function FS_RotateVecEuler( vector v, vector dAng )
{
	vector r = v
	if( fabs( dAng.z ) > 0.0001 )
	{
		float radX = dAng.z * 0.0174532925
		float cx = cos( radX ); float sx = sin( radX )
		r = < r.x, r.y * cx - r.z * sx, r.y * sx + r.z * cx >
	}
	if( fabs( dAng.x ) > 0.0001 )
	{
		float radY = dAng.x * 0.0174532925
		float cy = cos( radY ); float sy = sin( radY )
		r = < r.x * cy + r.z * sy, r.y, -r.x * sy + r.z * cy >
	}
	if( fabs( dAng.y ) > 0.0001 )
	{
		float radZ = dAng.y * 0.0174532925
		float cz = cos( radZ ); float sz = sin( radZ )
		r = < r.x * cz - r.y * sz, r.x * sz + r.y * cz, r.z >
	}
	return r
}

string function FS_SanitizeName( string rawName, string fallback = "default" )
{
	string s = strip( rawName ).tolower()
	string out = ""
	for( int i = 0; i < s.len(); i++ )
	{
		int ch = expect int( s[ i ] )
		if( ch == '|' || ch == '"' || ch == '\\' || ch == ' ' ) out += "_"
		else out += s.slice( i, i + 1 )
	}
	if( out == "" ) return fallback
	return out
}

bool function FS_StudioGroupExists( string grp )
{
	foreach( FS_StudioProp sp in s_custom.studioProps )
	{
		if( !IsValid( sp.prop ) || FS_IsBuilderPreviewId( sp.id ) ) continue
		string gn = ( sp.groupName == "" ) ? "default" : sp.groupName
		if( gn == grp ) return true
	}
	return false
}

string function FS_AllocUniqueGroupName( string prefix )
{
	for( int k = 1; k <= 9999; k++ )
	{
		string cand = format( "%s_%d", prefix, k )
		if( !FS_StudioGroupExists( cand ) ) return cand
	}
	return format( "%s_%d", prefix, ++s_custom.builderChainGroupSeq )
}

array<FS_StudioProp> function FS_GetGroupProps( string grp )
{
	array<FS_StudioProp> out = []
	string want = ( grp == "" ) ? "default" : grp
	foreach( FS_StudioProp sp in s_custom.studioProps )
	{
		if( !IsValid( sp.prop ) || FS_IsBuilderPreviewId( sp.id ) ) continue
		string gn = ( sp.groupName == "" ) ? "default" : sp.groupName
		if( gn == want ) out.append( sp )
	}
	return out
}

vector function FS_GetGroupCentroid( array<FS_StudioProp> list )
{
	if( list.len() == 0 ) return <0, 0, 0>
	vector sum = <0, 0, 0>
	int cnt = 0
	foreach( FS_StudioProp sp in list )
	{
		if( IsValid( sp.prop ) ) { sum += sp.prop.GetOrigin(); cnt++ }
	}
	if( cnt == 0 ) return <0, 0, 0>
	return sum / float( cnt )
}

void function FS_RefreshGroupSelectionVisuals()
{
	foreach( FS_StudioProp sp in s_custom.studioProps )
		FS_ApplyGlowOnly( sp )
}

string function FS_ResolveTargetGroup( array<string> args, int idxOutStart )
{
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" ) return s_custom.builderSelectedGroup
	return ( s_custom.builderActiveGroup == "" ) ? "default" : s_custom.builderActiveGroup
}

bool function FS_TryParseFloat( string token )
{
	string s = strip( token )
	if( s == "" ) return false
	int digits = 0
	for( int i = 0; i < s.len(); i++ )
	{
		int ch = expect int( s[i] )
		if( ch >= '0' && ch <= '9' ) { digits++; continue }
		if( ch == '-' || ch == '+' || ch == '.' ) continue
		return false
	}
	return digits > 0
}

void function FS_ApplyGroupColor( entity player, string grp, int rCol, int gCol, int bCol )
{
	array<FS_StudioProp> props = FS_GetGroupProps( grp )
	if( props.len() == 0 )
	{
		if( IsValid( player ) ) FS_TTV_Notice( player, "[GROUP] No props in group: " + grp, true )
		return
	}
	FS_PushGroupUndo( props, false, "" )
	string cStr = format( "%d %d %d", rCol, gCol, bCol )
	vector gVec = < float( rCol ) / 255.0, float( gCol ) / 255.0, float( bCol ) / 255.0 >
	foreach( FS_StudioProp s in props )
	{
		s.isBuiltin = false
		s.colorStr = cStr
		s.glowColor = gVec
		FS_RespawnStudioProp( s )
	}
	FS_WriteStudioExportFile()
	if( IsValid( player ) )
	{
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "GROUP [%s] RGB (%d)", grp, props.len() ), cStr )
		FS_TTV_Notice( player, format( "[GROUP %s] Colored %d props -> %s", grp, props.len(), cStr ), true )
	}
}

void function FS_ApplyGroupGlow( entity player, string grp, bool enableGlow, float glowMul, bool setCol, vector gCol )
{
	array<FS_StudioProp> props = FS_GetGroupProps( grp )
	if( props.len() == 0 )
	{
		if( IsValid( player ) ) FS_TTV_Notice( player, "[GROUP] No props in group: " + grp, true )
		return
	}
	FS_PushGroupUndo( props, false, "" )
	foreach( FS_StudioProp s in props )
	{
		s.isBuiltin = false
		s.hasGlow = enableGlow
		s.glowMul = enableGlow ? glowMul : 0.0
		if( setCol ) s.glowColor = gCol
		FS_RespawnStudioProp( s )
	}
	FS_WriteStudioExportFile()
	if( IsValid( player ) )
	{
		s_custom.nextBuilderHudMsg = 0.0
		string desc = enableGlow ? format( "ON %.0f%% (%d props)", glowMul * 100.0, props.len() ) : format( "OFF (%d props)", props.len() )
		FS_BuilderHUD( player, format( "GROUP [%s] GLOW", grp ), desc )
		FS_TTV_Notice( player, format( "[GROUP %s] Glow %s", grp, desc ), true )
	}
}

void function FS_ApplyGroupShift( entity player, string grp, vector delta, bool coalesceWheel = false )
{
	array<FS_StudioProp> props = FS_GetGroupProps( grp )
	if( props.len() == 0 )
	{
		if( IsValid( player ) ) FS_TTV_Notice( player, "[GROUP] No props in group: " + grp, true )
		return
	}
	FS_PushGroupUndo( props, coalesceWheel, "shift|" + grp )
	foreach( FS_StudioProp s in props )
	{
		s.isBuiltin = false
		s.prop.SetOrigin( s.prop.GetOrigin() + delta )
		if( FS_PatchOn( 25 ) )
	{
		string sCls = ""
		if( IsValid( s.prop ) ) { try { sCls = s.prop.GetClassName() } catch( eSc ) {} }
		bool isMover = ( sCls == "script_mover" || sCls == "script_mover_lightweight" )
		if( ( s.spinSpeed != 0.0 && !isMover ) || ( s.spinSpeed == 0.0 && isMover ) || s.isSolid )
			FS_RespawnStudioProp( s )
	}
	else if( s.isSolid ) FS_RespawnStudioProp( s )
	}
	if( s_custom.builderShowSolidDebug && IsValid( player ) ) FS_RefreshBuilderDebugVisuals( player )
	FS_WriteStudioExportFile()
	if( IsValid( player ) && !coalesceWheel )
	{
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "GROUP [%s] SHIFTED", grp ), format( "%d props moved by <%.0f, %.0f, %.0f>", props.len(), delta.x, delta.y, delta.z ) )
	}
}

void function FS_ApplyGroupScale( entity player, string grp, float factor, bool localOnly = false, bool coalesceWheel = false )
{
	array<FS_StudioProp> props = FS_GetGroupProps( grp )
	if( props.len() == 0 )
	{
		if( IsValid( player ) ) FS_TTV_Notice( player, "[GROUP] No props in group: " + grp, true )
		return
	}
	FS_PushGroupUndo( props, coalesceWheel, "scale|" + grp )
	vector center = FS_GetGroupCentroid( props )
	float f = clamp( factor, 0.05, 50.0 )
	foreach( FS_StudioProp s in props )
	{
		s.isBuiltin = false
		if( !localOnly )
		{
			vector rel = s.prop.GetOrigin() - center
			s.prop.SetOrigin( center + rel * f )
		}
		s.scale = clamp( s.scale * f, 0.005, 1000.0 )
		FS_RespawnStudioProp( s )
	}
	if( s_custom.builderShowSolidDebug && IsValid( player ) ) FS_RefreshBuilderDebugVisuals( player )
	if( !coalesceWheel ) FS_WriteStudioExportFile()
	if( IsValid( player ) )
	{
		FS_BuilderHUD( player, format( "GROUP [%s] SCALE (%d)", grp, props.len() ), format( "x%.3f%s", f, localOnly ? " (local)" : "" ) )
	}
}

void function FS_ApplyGroupRotate( entity player, string grp, vector dAng, bool coalesceWheel = false )
{
	array<FS_StudioProp> props = FS_GetGroupProps( grp )
	if( props.len() == 0 ) return
	FS_PushGroupUndo( props, coalesceWheel, "rot|" + grp )
	vector center = FS_GetGroupCentroid( props )
	foreach( FS_StudioProp s in props )
	{
		s.isBuiltin = false
		vector rel = s.prop.GetOrigin() - center
		s.prop.SetOrigin( center + FS_RotateVecEuler( rel, dAng ) )
		vector curA = s.prop.GetAngles()
		vector nAx = FS_RotateVecEuler( AnglesToForward( curA ), dAng )
		vector nAy = FS_RotateVecEuler( -AnglesToRight( curA ), dAng )
		vector nAz = FS_RotateVecEuler( AnglesToUp( curA ), dAng )
		s.prop.SetAngles( FS_MatrixToEuler( nAx, nAy, nAz ) )
		if( FS_PatchOn( 25 ) )
	{
		string sCls = ""
		if( IsValid( s.prop ) ) { try { sCls = s.prop.GetClassName() } catch( eSc ) {} }
		bool isMover = ( sCls == "script_mover" || sCls == "script_mover_lightweight" )
		if( ( s.spinSpeed != 0.0 && !isMover ) || ( s.spinSpeed == 0.0 && isMover ) || s.isSolid )
			FS_RespawnStudioProp( s )
	}
	else if( s.isSolid ) FS_RespawnStudioProp( s )
	}
	if( s_custom.builderShowSolidDebug && IsValid( player ) ) FS_RefreshBuilderDebugVisuals( player )
	if( !coalesceWheel ) FS_WriteStudioExportFile()
	if( IsValid( player ) )
		FS_BuilderHUD( player, format( "GROUP [%s] ROTATED (%d)", grp, props.len() ), format( "dAng <%.1f, %.1f, %.1f>", dAng.x, dAng.y, dAng.z ) )
}

void function FS_CloneStudioGroup( entity player, string grp, bool putOnMagnet )
{
	array<FS_StudioProp> srcProps = FS_GetGroupProps( grp )
	if( srcProps.len() == 0 ) return
	string newGrp = FS_AllocUniqueGroupName( grp )
	s_custom.builderRedoStack.clear()
	int batchId = ++s_custom.builderUndoBatchSeq
	int firstNewId = -1
	foreach( FS_StudioProp src in srcProps )
	{
		bool needDyn = true
		entity dupEnt = FS_StudioCreateEntity( src.modelPath, src.prop.GetOrigin(), src.prop.GetAngles(), src.scale, src.skin, src.colorStr, src.isSolid, src.alpha, needDyn, false, src.allRealms, src.spinSpeed, src.hasGlow )
		FS_StudioProp np
		np.id = s_custom.nextStudioId++
		np.modelPath = src.modelPath
		np.prop = dupEnt
		np.scale = src.scale
		np.skin = src.skin
		np.colorStr = src.colorStr
		np.isSolid = src.isSolid
		np.spinSpeed = src.spinSpeed
		np.spinAxis = src.spinAxis
		np.alpha = src.alpha
		np.hasGlow = src.hasGlow
		np.glowColor = src.glowColor
		np.glowMul = src.glowMul
		np.fxType = src.fxType
		np.allRealms = src.allRealms
		np.groupName = newGrp
		if( np.fxType > 0 )
		{
			asset fxAsset = $"P_item_bluelion"
			if( np.fxType == 2 ) fxAsset = $"P_LL_med_drone_jet_ctr_loop"
			else if( np.fxType == 3 ) fxAsset = $"P_chamber_celebration"
			else if( np.fxType == 4 ) fxAsset = $"P_impact_shieldbreaker_sparks"
			try { np.fx = StartParticleEffectOnEntity_ReturnEntity( np.prop, GetParticleSystemIndex( fxAsset ), FX_PATTACH_ABSORIGIN_FOLLOW, -1 ) } catch( eFxG ) {}
		}
		FS_ApplyGlowOnly( np )
		s_custom.studioProps.append( np )
		FS_PushBuilderSpawnUndo( np, batchId )
		if( firstNewId == -1 ) firstNewId = np.id
	}
	s_custom.builderGroupSelectMode = true
	s_custom.builderSelectedGroup = newGrp
	s_custom.builderActiveGroup = newGrp
	if( firstNewId != -1 ) s_custom.selectedStudioId = firstNewId
	if( putOnMagnet )
	{
		s_custom.builderCarrySelected = true
		s_custom.builderMagnet = true
	}
	FS_RefreshGroupSelectionVisuals()
	FS_WriteStudioExportFile()
	if( IsValid( player ) )
	{
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "CLONED GROUP -> [%s]", newGrp ), format( "%d props%s", srcProps.len(), putOnMagnet ? " | Y=Drop" : "" ) )
	}
}

void function FS_ToggleGroupSelectUnderAim( entity player )
{
	FS_ClearBuilderPreviews()
	FS_StudioProp ornull spOr = FS_FindAimedStudioProp( player, false, s_custom.builderSelectSkip )
	if( spOr == null ) spOr = FS_GetSelectedStudioProp()
	if( spOr == null )
	{
		s_custom.builderGroupSelectMode = false
		s_custom.builderSelectedGroup = ""
		FS_RefreshGroupSelectionVisuals()
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, "GROUP SELECT", "Aim at any prop in a group first!" )
		return
	}
	FS_StudioProp sp = expect FS_StudioProp( spOr )
	string grp = ( sp.groupName == "" ) ? "default" : sp.groupName
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup == grp )
	{
		s_custom.builderGroupSelectMode = false
		s_custom.builderSelectedGroup = ""
		s_custom.selectedStudioId = sp.id
		FS_RefreshGroupSelectionVisuals()
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, "GROUP SELECT OFF", format( "Single prop #%d selected", sp.id ) )
		return
	}
	s_custom.builderGroupSelectMode = true
	s_custom.builderSelectedGroup = grp
	s_custom.builderActiveGroup = grp
	s_custom.selectedStudioId = sp.id
	s_custom.builderMagnet = false
	s_custom.builderCarrySelected = false
	FS_RefreshGroupSelectionVisuals()
	array<FS_StudioProp> props = FS_GetGroupProps( grp )
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, format( "GROUP SELECTED: [%s] (%d)", grp, props.len() ), "Move/Rot/Scale/Color/Del affects whole group | 9=Single" )
}

void function FS_ApplyStyleToOneProp( FS_StudioProp s, bool includeScale )
{
	s.isBuiltin = false
	if( includeScale ) s.scale = s_custom.builderStickyScale
	s.colorStr = s_custom.builderStickyColor
	s.hasGlow = s_custom.builderStickyGlow
	s.glowColor = s_custom.builderStickyGlowColor
	s.glowMul = s_custom.builderStickyGlowMul
	s.alpha = s_custom.builderStickyAlpha
	s.skin = s_custom.builderStickySkin
	s.spinSpeed = s_custom.builderStickySpin
	s.spinAxis = s_custom.builderStickySpinAxis
	s.fxType = s_custom.builderStickyFxType
	FS_RespawnStudioProp( s )
}

void function FS_PasteStyleAction( entity player, bool includeScale )
{
	if( !s_custom.builderHasCopiedStyle && !s_custom.builderStickyStyle )
	{
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, "PASTE STYLE", "Aim at a prop and press C to copy style first!" )
		return
	}
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		array<FS_StudioProp> props = FS_GetGroupProps( s_custom.builderSelectedGroup )
		if( props.len() == 0 ) return
		FS_PushGroupUndo( props, false, "" )
		foreach( FS_StudioProp sp in props ) FS_ApplyStyleToOneProp( sp, includeScale )
		FS_WriteStudioExportFile()
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "PASTED STYLE -> GROUP [%s]", s_custom.builderSelectedGroup ), format( "%d props updated%s | Ctrl+Z=Undo", props.len(), includeScale ? " (+Scale)" : "" ) )
		return
	}
	FS_StudioProp ornull aimOr = FS_FindAimedStudioProp( player, false, s_custom.builderSelectSkip )
	if( aimOr == null ) aimOr = FS_GetSelectedStudioProp()
	if( aimOr == null )
	{
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, "PASTE STYLE", "Aim at a prop to paste copied style onto!" )
		return
	}
	FS_StudioProp s = expect FS_StudioProp( aimOr )
	FS_PushBuilderUndo( s, "state", false )
	FS_ApplyStyleToOneProp( s, includeScale )
	s_custom.selectedStudioId = s.id
	FS_WriteStudioExportFile()
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, format( "PASTED STYLE -> #%d", s.id ), format( "%s%s | Ctrl+Z=Undo", s.colorStr, includeScale ? " (+Scale)" : "" ) )
}

void function FS_ClearWallOrbs()
{
	foreach( entity o in s_custom.builderWallOrbs )
	{
		if( IsValid( o ) ) { try { o.Destroy() } catch( eW ) {} }
	}
	s_custom.builderWallOrbs.clear()
}

void function FS_SpawnWallOrb( vector pos, string colorStr )
{
	try {
		entity orb = FS_StudioCreateEntity( "mdl/fx/plasma_sphere_01.rmdl", pos, <0,0,0>, 0.05, 0, colorStr, false, 255, true, false )
		file.playerSpawnedProps.fastremovebyvalue( orb )
		Highlight_SetNeutralHighlight( orb, "survival_item_common" )
		s_custom.builderWallOrbs.append( orb )
	} catch( eWo ) {}
}

void function FS_FlipGroupTilesInPlace( entity player, string grp )
{
	array<FS_StudioProp> props = FS_GetGroupProps( grp )
	if( props.len() == 0 ) return
	FS_PushGroupUndo( props, false, "" )
	foreach( FS_StudioProp s in props )
	{
		s.isBuiltin = false
		vector curA = s.prop.GetAngles()
		vector ax = AnglesToForward( curA )
		vector ay = -AnglesToRight( curA )
		vector az = AnglesToUp( curA )
		vector rotAxis = <0, 0, 1>
		if( fabs( az.z ) < 0.85 )
			rotAxis = Normalize( <0.0, 0.0, 1.0> - az * az.z )
		else
			rotAxis = ay
		vector nAx = -ax
		vector nAy = ay
		vector nAz = -az
		if( fabs( az.z ) >= 0.85 )
		{
			nAx = ax; nAy = -ay; nAz = -az
		}
		else
		{
			nAx = -ax; nAy = ay; nAz = -az
		}
		s.prop.SetAngles( FS_MatrixToEuler( nAx, nAy, nAz ) )
		if( FS_PatchOn( 25 ) )
	{
		string sCls = ""
		if( IsValid( s.prop ) ) { try { sCls = s.prop.GetClassName() } catch( eSc ) {} }
		bool isMover = ( sCls == "script_mover" || sCls == "script_mover_lightweight" )
		if( ( s.spinSpeed != 0.0 && !isMover ) || ( s.spinSpeed == 0.0 && isMover ) || s.isSolid )
			FS_RespawnStudioProp( s )
	}
	else if( s.isSolid ) FS_RespawnStudioProp( s )
	}
	FS_WriteStudioExportFile()
	if( IsValid( player ) )
	{
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "FLIPPED TILES IN PLACE [%s]", grp ), format( "%d tiles turned 180 deg | Ctrl+Z=Undo", props.len() ) )
	}
}

string function FS_TwoPtColorCycleName( int mode )
{
	switch( mode )
	{
		case 1: return "XMAS (Red/Green/Gold/Blue)"
		case 2: return "NEON (Cyan/Pink/Blue/Lime)"
		case 3: return "ICE (White/Sky/Cyan)"
		case 4: return "WARM (Gold/Orange/Red)"
	}
	return "OFF"
}

string function FS_GetTwoPtCycleColorStr( int mode, int seqIdx )
{
	const array<string> PAL_XMAS = [ "255 35 35", "35 255 85", "255 200 45", "55 145 255" ]
	const array<string> PAL_NEON = [ "0 255 255", "255 40 210", "55 110 255", "160 255 40" ]
	const array<string> PAL_ICE  = [ "255 255 255", "120 215 255", "0 255 255" ]
	const array<string> PAL_WARM = [ "255 205 55", "255 110 20", "255 35 35" ]
	switch( mode )
	{
		case 1: return PAL_XMAS[ seqIdx % PAL_XMAS.len() ]
		case 2: return PAL_NEON[ seqIdx % PAL_NEON.len() ]
		case 3: return PAL_ICE[ seqIdx % PAL_ICE.len() ]
		case 4: return PAL_WARM[ seqIdx % PAL_WARM.len() ]
	}
	return "255 255 255"
}

void function FS_TwoPtTogglePatternProp( entity player )
{
	FS_StudioProp ornull aimOr = FS_FindAimedStudioProp( player, false, s_custom.builderSelectSkip )
	if( aimOr == null ) { s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "2-PT PATTERN", "Aim at a prop and press 8 to add/remove it!" ); return }
	FS_StudioProp sp = expect FS_StudioProp( aimOr )
	if( FS_IsBuilderPreviewId( sp.id ) ) { FS_ClearOtherBuilderPreviews( sp.id ); s_custom.builderPreviewIds.clear(); s_custom.builderPreviewId = -1 }

	if( s_custom.builderTwoPtPatternIds.len() == 0 && s_custom.builderTwoPtPropId != -1 )
		s_custom.builderTwoPtPatternIds.append( s_custom.builderTwoPtPropId )

	int foundAt = s_custom.builderTwoPtPatternIds.find( sp.id )
	if( foundAt != -1 )
	{
		if( s_custom.builderTwoPtPatternIds.len() > 1 )
		{
			s_custom.builderTwoPtPatternIds.remove( foundAt )
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, format( "PATTERN REMOVED #%d", sp.id ), format( "%d prop(s) in chain pattern", s_custom.builderTwoPtPatternIds.len() ) )
		}
		else
		{
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, "2-PT PATTERN", format( "Prop #%d is the primary template (aim another prop + 8)", sp.id ) )
		}
		return
	}

	s_custom.builderTwoPtPatternIds.append( sp.id )
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, format( "PATTERN +%d (#%d)", s_custom.builderTwoPtPatternIds.len(), sp.id ), "Next links alternate! LSHIFT+8=Reset | C=ColorCycle" )
	FS_TTV_Notice( player, format( "[2-PT PATTERN] Added #%d (%s) -> %d props in alternating sequence", sp.id, sp.modelPath, s_custom.builderTwoPtPatternIds.len() ), true )
}

void function FS_TwoPtClearPattern( entity player )
{
	s_custom.builderTwoPtPatternIds.clear()
	if( s_custom.builderTwoPtPropId != -1 ) s_custom.builderTwoPtPatternIds.append( s_custom.builderTwoPtPropId )
	s_custom.builderTwoPtLinkSeq = 0
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, "2-PT PATTERN RESET", "Using single template prop again" )
}

void function FS_HandleChainColorsCmd( entity player, array<string> args )
{
	if( args.len() == 0 )
		s_custom.builderTwoPtColorCycle = ( s_custom.builderTwoPtColorCycle + 1 ) % 5
	else
	{
		string a0 = args[0].tolower()
		if( a0 == "off" || a0 == "0" ) s_custom.builderTwoPtColorCycle = 0
		else if( a0 == "xmas" || a0 == "1" ) s_custom.builderTwoPtColorCycle = 1
		else if( a0 == "neon" || a0 == "2" ) s_custom.builderTwoPtColorCycle = 2
		else if( a0 == "ice" || a0 == "3" ) s_custom.builderTwoPtColorCycle = 3
		else if( a0 == "warm" || a0 == "4" ) s_custom.builderTwoPtColorCycle = 4
	}
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, "2-PT COLOR CYCLE", FS_TwoPtColorCycleName( s_custom.builderTwoPtColorCycle ) )
}

string function FS_GetWallTileModelName( int presetIdx )
{
	int cnt = FS_WALL_PRECACHE_LIST.len() + 1
	int idx = ( ( presetIdx % cnt ) + cnt ) % cnt
	if( idx == FS_WALL_PRECACHE_LIST.len() )
	{
		FS_StudioProp ornull sp = FS_GetSelectedStudioProp()
		if( sp != null )
		{
			FS_StudioProp spObj = expect FS_StudioProp( sp )
			return spObj.modelPath
		}
		return string( FS_WALL_PRECACHE_LIST[ 0 ] )
	}
	return string( FS_WALL_PRECACHE_LIST[ idx ] )
}

string function FS_GetWallTilePresetLabel( int presetIdx )
{
	const array<string> WALL_LABELS = [
		"Glass Whiteboard",
		"Whiteboard",
		"Concrete Panel 128",
		"Station Panel",
		"Plantroom Plate",
		"Highrise Block 01",
		"Highrise Block 02",
		"Highrise Block 03",
		"IMC Tech Panel 64",
		"Homestead Panel",
		"Ceiling Tile",
		"Apt Rug",
		"Red Rug Smooth",
		"Black Mat",
		"White Tarp",
		"Selected Prop"
	]
	int idx = ( ( presetIdx % WALL_LABELS.len() ) + WALL_LABELS.len() ) % WALL_LABELS.len()
	return WALL_LABELS[ idx ]
}

void function FS_ToggleWallTilerMode( entity player )
{
	if( s_custom.builderWallStep > 0 )
	{
		s_custom.builderWallStep = 0
		FS_ClearWallOrbs()
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, "WALL TILER OFF", "Exited 2D wall tiler mode" )
		return
	}
	if( s_custom.builderTwoPtStep > 0 )
	{
		s_custom.builderTwoPtStep = 0
		s_custom.builderTwoPtPropId = -1
		s_custom.builderTwoPtHasPlacedFirst = false
		s_custom.builderTwoPtCurGroup = ""
		s_custom.builderTwoPtPatternIds.clear()
		s_custom.builderTwoPtAnchorHistory.clear()
		s_custom.builderTwoPtRedoAnchors.clear()
		FS_ClearTwoPtOrbs()
	}
	if( s_custom.builderFineTune )
	{
		s_custom.builderFineTune = false
		if( IsAlive( player ) ) player.SetPhysics( FS_GetState( player ).adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
	}
	FS_ClearBuilderPreviews()
	s_custom.builderMagnet = false
	s_custom.builderCarrySelected = false
	s_custom.builderGroupSelectMode = false
	s_custom.builderSelectedGroup = ""
	FS_RefreshGroupSelectionVisuals()
	FS_UpdateBuilderAimOrb( player, <0,0,0>, false )
	FS_ClearWallOrbs()
	s_custom.builderWallStep = 1
	string sclS = ( s_custom.builderWallScaleMul <= 0.01 ) ? "AUTO" : format( "%.2fx", s_custom.builderWallScaleMul )
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, format( "WALL TILER [1/2] (%s)", FS_GetWallTilePresetLabel( s_custom.builderWallPresetIdx ) ), format( "LMB: Pt1 | Wheel=Tile | TAB=FlipFace | F=Rot90 | Shift+Whl=Off(%.1fu) | Alt+Whl=%s", s_custom.builderWallOffset, sclS ) )
}

void function FS_WallTilerHandleRightClick( entity player )
{
	s_custom.builderWallStep = 1
	FS_ClearWallOrbs()
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, "WALL TILER [1/2] RESET", "LMB: Click Corner 1 on wall/floor/ceiling | LALT+8=Exit" )
}

void function FS_WallTilerHandleClick( entity player )
{
	vector eye = player.EyePosition()
	vector fwd = AnglesToForward( player.EyeAngles() )
	TraceResults tr = TraceLine( eye, eye + fwd * 4500.0, [ player ], TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )

	if( s_custom.builderWallStep == 1 )
	{
		if( tr.fraction >= 1.0 )
		{
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, "WALL TILER [1/2]", "Aim directly at a solid wall, floor or ceiling!" )
			return
		}
		s_custom.builderWallP1 = tr.endPos
		s_custom.builderWallN1 = Normalize( tr.surfaceNormal )
		FS_ClearWallOrbs()
		FS_SpawnWallOrb( tr.endPos, "40 255 255" )
		s_custom.builderWallStep = 2
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, "WALL TILER [2/2]", "Corner 1 set -> LMB: Click Corner 2 (or Top/Bottom) | RMB=Reset" )
		return
	}

	if( s_custom.builderWallStep == 2 )
	{
		vector w1 = s_custom.builderWallP1
		vector N = Normalize( s_custom.builderWallN1 )
		vector w2 = w1
		if( tr.fraction < 1.0 )
		{
			w2 = tr.endPos
		}
		else
		{
			float denom = DotProduct( fwd, N )
			if( fabs( denom ) > 0.05 )
			{
				float tPl = DotProduct( w1 - eye, N ) / denom
				if( tPl > 5.0 && tPl < 4500.0 ) w2 = eye + fwd * tPl
				else { s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "WALL TILER [2/2]", "Aim at the opposite point on the wall!" ); return }
			}
			else { s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "WALL TILER [2/2]", "Aim at the opposite point on the wall!" ); return }
		}

		vector w2p = w2 - N * DotProduct( w2 - w1, N )
		if( Distance( w1, w2p ) < 6.0 )
		{
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, "WALL TILER [2/2]", "Point 2 too close to Point 1!" )
			return
		}

		vector U = <1, 0, 0>
		vector V = <0, 1, 0>
		if( fabs( N.z ) >= 0.92 )
		{
			if( fabs( N.z ) > 0.99 ) N = ( N.z >= 0.0 ) ? <0.0, 0.0, 1.0> : <0.0, 0.0, -1.0>
			vector refX = <1.0, 0.0, 0.0>
			U = Normalize( refX - N * DotProduct( refX, N ) )
			V = Normalize( FS_Cross( N, U ) )
		}
		else
		{
			V = Normalize( <0.0, 0.0, 1.0> - N * N.z )
			U = Normalize( FS_Cross( V, N ) )
		}

		float du = DotProduct( w2p - w1, U )
		float dv = DotProduct( w2p - w1, V )
		float W = fabs( du )
		float H = fabs( dv )
		vector uDir = ( du >= 0.0 ) ? U : -U
		vector vDir = ( dv >= 0.0 ) ? V : -V

		string tileModel = FS_GetWallTileModelName( s_custom.builderWallPresetIdx )
		vector bMin = < -32.0, -32.0, -1.0 >
		vector bMax = < 32.0, 32.0, 1.0 >
		try {
			entity probe = FS_StudioCreateEntity( tileModel, w1 + N * 8.0, <0,0,0>, 1.0, 0, "255 255 255", false, 255, true, false )
			file.playerSpawnedProps.fastremovebyvalue( probe )
			vector m0 = probe.GetBoundingMins()
			vector m1 = probe.GetBoundingMaxs()
			probe.Destroy()
			if( LengthSqr( m1 - m0 ) > 1.0 ) { bMin = m0; bMax = m1 }
		} catch( ePrb ) {}

		vector bSize = bMax - bMin
		array<float> sz = [ max( 0.5, fabs( bSize.x ) ), max( 0.5, fabs( bSize.y ) ), max( 0.5, fabs( bSize.z ) ) ]
		int locN = 0
		if( sz[1] < sz[locN] ) locN = 1
		if( sz[2] < sz[locN] ) locN = 2
		int locU = ( locN == 0 ) ? 1 : 0
		int locV = 3 - locN - locU
		if( s_custom.builderWallRot90 == 1 )
		{
			int tmpL = locU
			locU = locV
			locV = tmpL
		}

		vector faceN = s_custom.builderWallFlipFace ? -N : N
		array<vector> vecs = [ <1,0,0>, <0,1,0>, <0,0,1> ]
		vecs[ locN ] = faceN
		vecs[ locU ] = uDir
		vecs[ locV ] = vDir
		if( DotProduct( FS_Cross( vecs[0], vecs[1] ), vecs[2] ) < 0.0 )
			vecs[ locV ] = -vecs[ locV ]

		vector tileAng = FS_MatrixToEuler( vecs[0], vecs[1], vecs[2] )
		vector axN = AnglesToForward( tileAng )
		vector ayN = -AnglesToRight( tileAng )
		vector azN = AnglesToUp( tileAng )

		vector bCenter = ( bMin + bMax ) * 0.5
		float minDotN = 999999.0
		foreach( float cx in [ bMin.x, bMax.x ] )
		foreach( float cy in [ bMin.y, bMax.y ] )
		foreach( float cz in [ bMin.z, bMax.z ] )
		{
			float dn = DotProduct( axN * cx + ayN * cy + azN * cz, N )
			if( dn < minDotN ) minDotN = dn
		}

		float rawU = max( 4.0, sz[ locU ] )
		float rawV = max( 4.0, sz[ locV ] )
		float baseTileScale = ( s_custom.builderWallScaleMul > 0.01 ) ? s_custom.builderWallScaleMul : 1.0
		float estU = rawU * baseTileScale
		float estV = rawV * baseTileScale

		bool stripVert = ( W < 14.0 )
		bool stripHorz = ( !stripVert && H < 14.0 )
		int cols = 1
		int rows = 1
		float tileScale = 1.0

		if( stripVert )
		{
			cols = 1
			rows = clamp( int( floor( H / max( 1.0, estV ) + 0.5 ) ), 1, 48 ).tointeger()
			tileScale = clamp( ( H / float( rows ) ) / rawV, 0.005, 1000.0 )
			if( s_custom.builderWallScaleMul > 0.01 && rows == 1 ) tileScale = baseTileScale
		}
		else if( stripHorz )
		{
			rows = 1
			cols = clamp( int( floor( W / max( 1.0, estU ) + 0.5 ) ), 1, 48 ).tointeger()
			tileScale = clamp( ( W / float( cols ) ) / rawU, 0.005, 1000.0 )
			if( s_custom.builderWallScaleMul > 0.01 && cols == 1 ) tileScale = baseTileScale
		}
		else
		{
			cols = maxint( 1, int( floor( W / max( 1.0, estU ) + 0.5 ) ) )
			rows = maxint( 1, int( floor( H / max( 1.0, estV ) + 0.5 ) ) )
			while( cols * rows > 48 )
			{
				if( cols >= rows && cols > 1 ) cols--
				else if( rows > 1 ) rows--
				else break
			}
			float cellW = W / float( cols )
			float cellH = H / float( rows )
			tileScale = clamp( max( cellW / rawU, cellH / rawV ), 0.005, 1000.0 )
		}

		float tileW = rawU * tileScale
		float tileH = rawV * tileScale

		vector centerRelOrg = ( axN * bCenter.x + ayN * bCenter.y + azN * bCenter.z ) * tileScale
		float minOriginLift = max( 1.5, s_custom.builderWallOffset )
		float nLiftBase = max( minOriginLift, DotProduct( centerRelOrg, N ) - minDotN * tileScale + s_custom.builderWallOffset )

		string colStr = s_custom.builderStickyStyle ? s_custom.builderStickyColor : "255 255 255"
		int skinVal = s_custom.builderStickyStyle ? s_custom.builderStickySkin : 0
		bool hasG = s_custom.builderStickyStyle ? s_custom.builderStickyGlow : false
		vector gCol = s_custom.builderStickyStyle ? s_custom.builderStickyGlowColor : <1, 1, 1>
		float gMul = s_custom.builderStickyStyle ? s_custom.builderStickyGlowMul : 1.0
		int alphaV = s_custom.builderStickyStyle ? s_custom.builderStickyAlpha : 255

		string grpName = FS_AllocUniqueGroupName( "wall" )
		s_custom.builderRedoStack.clear()
		int batchId = ++s_custom.builderUndoBatchSeq
		int firstId = -1
		int spawnedCnt = 0

		for( int r = 0; r < rows; r++ )
		{
			float vC = 0.0
			if( !stripHorz )
				vC = ( rows == 1 || H <= tileH + 0.05 ) ? ( H * 0.5 ) : ( ( tileH * 0.5 ) + float( r ) * ( ( H - tileH ) / float( rows - 1 ) ) )
			for( int c = 0; c < cols; c++ )
			{
				float uC = 0.0
				if( !stripVert )
					uC = ( cols == 1 || W <= tileW + 0.05 ) ? ( W * 0.5 ) : ( ( tileW * 0.5 ) + float( c ) * ( ( W - tileW ) / float( cols - 1 ) ) )
				float zEps = ( ( c + r ) % 2 == 1 ) ? 0.18 : 0.0
				vector planePt = w1 + uDir * uC + vDir * vC
				vector entOrg = planePt + N * ( nLiftBase + zEps ) - centerRelOrg
				if( DotProduct( entOrg - planePt, N ) < 1.5 )
					entOrg = planePt + N * ( 1.5 + zEps )

				try {
					entity tEnt = FS_StudioCreateEntity( tileModel, entOrg, tileAng, tileScale, skinVal, colStr, false, alphaV, true, false )
					FS_StudioProp np
					np.id = s_custom.nextStudioId++
					np.modelPath = tileModel
					np.prop = tEnt
					np.scale = tileScale
					np.skin = skinVal
					np.colorStr = colStr
					np.alpha = alphaV
					np.hasGlow = hasG
					np.glowColor = gCol
					np.glowMul = gMul
					np.groupName = grpName
					FS_ApplyGlowOnly( np )
					s_custom.studioProps.append( np )
					FS_PushBuilderSpawnUndo( np, batchId )
					if( firstId == -1 ) firstId = np.id
					spawnedCnt++
				} catch( eWt ) {}
			}
		}

		FS_ClearBuilderPreviews()
		FS_ClearWallOrbs()
		s_custom.builderWallStep = 0
		s_custom.builderGroupSelectMode = true
		s_custom.builderSelectedGroup = grpName
		s_custom.builderActiveGroup = grpName
		if( firstId != -1 ) s_custom.selectedStudioId = firstId
		FS_RefreshGroupSelectionVisuals()
		FS_WriteStudioExportFile()

		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "WALL TILED %dx%d -> GROUP [%s] SELECTED", cols, rows, grpName ), format( "Spawned %d | Wheel/FineTune/LALT+X/rgb affect whole group | LALT+8=Next Wall", spawnedCnt ) )
		FS_TTV_Notice( player, format( "[WALL TILER] %dx%d tiles (%s @ %.2fx) in group '%s' (ALL tools now control this group! LALT+X=Flip tiles, LALT+8=New wall)", cols, rows, tileModel, tileScale, grpName ), true )
	}
}

bool function ClientCommand_WallTestShowcase( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	vector eye = player.EyePosition()
	vector fwd2 = AnglesToForward( < 0.0, player.EyeAngles().y, 0.0 > )
	vector rgt2 = AnglesToRight( < 0.0, player.EyeAngles().y, 0.0 > )
	vector wallN = -Normalize( < fwd2.x, fwd2.y, 0.0 > )
	vector basePt = eye + Normalize( < fwd2.x, fwd2.y, 0.0 > ) * 280.0 - <0, 0, 20.0>
	int count = FS_WALL_PRECACHE_LIST.len()
	float spacing = 165.0
	int batchId = ++s_custom.builderUndoBatchSeq
	int okCnt = 0

	printt( "=== WALL PRESETS SHOWCASE ===" )
	for( int i = 0; i < count; i++ )
	{
		string mdl = string( FS_WALL_PRECACHE_LIST[ i ] )
		vector pos = basePt + rgt2 * ( ( float( i ) - float( count - 1 ) * 0.5 ) * spacing )
		vector bMin = < -32, -32, -1 >
		vector bMax = < 32, 32, 1 >
		try {
			entity prb = FS_StudioCreateEntity( mdl, pos, <0,0,0>, 1.0, 0, "255 255 255", false, 255, true, false )
			file.playerSpawnedProps.fastremovebyvalue( prb )
			bMin = prb.GetBoundingMins()
			bMax = prb.GetBoundingMaxs()
			prb.Destroy()

			vector bSz = bMax - bMin
			array<float> sz = [ max( 0.5, fabs( bSz.x ) ), max( 0.5, fabs( bSz.y ) ), max( 0.5, fabs( bSz.z ) ) ]
			int locN = 0
			if( sz[1] < sz[locN] ) locN = 1
			if( sz[2] < sz[locN] ) locN = 2
			int locU = ( locN == 0 ) ? 1 : 0
			int locV = 3 - locN - locU

			array<vector> vecs = [ <1,0,0>, <0,1,0>, <0,0,1> ]
			vecs[ locN ] = wallN
			vecs[ locU ] = rgt2
			vecs[ locV ] = <0, 0, 1>
			if( DotProduct( FS_Cross( vecs[0], vecs[1] ), vecs[2] ) < 0.0 ) vecs[ locV ] = -vecs[ locV ]
			vector ang = FS_MatrixToEuler( vecs[0], vecs[1], vecs[2] )

			float maxPlane = max( sz[ locU ], sz[ locV ] )
			float scl = clamp( 115.0 / max( 1.0, maxPlane ), 0.15, 2.5 )
			entity ent = FS_StudioCreateEntity( mdl, pos, ang, scl, 0, "255 255 255", false, 255, true, false )
			FS_StudioProp np
			np.id = s_custom.nextStudioId++
			np.modelPath = mdl
			np.prop = ent
			np.scale = scl
			np.groupName = "wall_test"
			s_custom.studioProps.append( np )
			FS_PushBuilderSpawnUndo( np, batchId )
			printt( format( "  Preset #%d (%s): bbox %.0fx%.0fx%.0f | scale %.2f", i, mdl, bSz.x, bSz.y, bSz.z, scl ) )
			okCnt++
		} catch( eWt ) {
			printt( format( "  Preset #%d FAILED (%s): %s", i, mdl, "" + eWt ) )
		}
	}
	FS_WriteStudioExportFile()
	Message( player, "WALL SHOWCASE", format( "Spawned %d/15 panels (group: wall_test). Check ~ console for IDs!", okCnt ), 5 )
	FS_TTV_Notice( player, format( "[WALL TEST] Spawned %d panels in group 'wall_test'. Use /bgroup_del wall_test or Ctrl+Z to remove!", okCnt ), true )
	return true
}

void function FS_HandleWallTilerChatCmd( entity player, array<string> args )
{
	if( args.len() > 0 )
	{
		string a0 = args[0].tolower()
		if( a0 == "off" || a0 == "0" )
		{
			if( s_custom.builderWallStep > 0 ) FS_ToggleWallTilerMode( player )
			return
		}
		if( a0 == "white" ) s_custom.builderWallPresetIdx = 0
		else if( a0 == "tile" || a0 == "ceil" ) s_custom.builderWallPresetIdx = 1
		else if( a0 == "block" ) s_custom.builderWallPresetIdx = 2
		else if( a0 == "black" ) s_custom.builderWallPresetIdx = 3
		else if( a0 == "clear" ) s_custom.builderWallPresetIdx = 4
		else if( a0 == "rug" ) s_custom.builderWallPresetIdx = 5
		else if( a0 == "sel" ) s_custom.builderWallPresetIdx = 6
		else { try { s_custom.builderWallPresetIdx = clamp( a0.tointeger(), 0, 6 ).tointeger() } catch( eWp ) {} }
	}
	if( s_custom.builderWallStep == 0 ) FS_ToggleWallTilerMode( player )
	else
	{
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, "WALL TILE MODEL", FS_GetWallTilePresetLabel( s_custom.builderWallPresetIdx ) )
	}
}

void function FS_HandleSpacedChatCmd( entity player, string cmd, array<string> args )
{
	if( cmd == "bgap" )
	{
		if( args.len() > 0 )
		{
			string a0 = args[0].tolower()
			if( a0 == "auto" ) s_custom.builderTwoPtGap = 0.0
			else { try { s_custom.builderTwoPtGap = clamp( a0.tofloat(), -50.0, 400.0 ) } catch( eGp ) {} }
		}
		s_custom.builderTwoPtSpaced = true
		Message( player, "2-PT SPACED GAP", format( "Gap = %.0fu (Spaced Mode ON)", s_custom.builderTwoPtGap ), 3 )
		return
	}
	if( args.len() == 0 ) s_custom.builderTwoPtSpaced = !s_custom.builderTwoPtSpaced
	else
	{
		string a0 = args[0].tolower()
		if( a0 == "off" || a0 == "0" || a0 == "stretch" ) s_custom.builderTwoPtSpaced = false
		else
		{
			s_custom.builderTwoPtSpaced = true
			if( a0 != "on" ) { try { s_custom.builderTwoPtGap = clamp( a0.tofloat(), -50.0, 400.0 ) } catch( eGp2 ) {} }
		}
	}
	string tag = s_custom.builderTwoPtSpaced ? "ON (Keep Native Scale)" : "OFF (Stretch/Fit)"
	Message( player, "2-PT SPACED MODE", format( "%s | Gap=%.0fu", tag, s_custom.builderTwoPtGap ), 3 )
}

string function FS_EscapeNutStr( string s )
{
	string out = ""
	for( int i = 0; i < s.len(); i++ )
	{
		string ch = s.slice( i, i + 1 )
		if( ch == "\\" ) out += "\\\\"
		else if( ch == "\"" ) out += "\\\""
		else out += ch
	}
	return out
}

array<string> function FS_CaptureCurrentSceneRecords( bool includeBuiltin )
{
	array<string> recs = []
	foreach( FS_StudioProp sp in s_custom.studioProps )
	{
		if( !IsValid( sp.prop ) || FS_IsBuilderPreviewId( sp.id ) ) continue
		if( sp.isBuiltin && !includeBuiltin ) continue
		vector o = sp.prop.GetOrigin()
		vector a = sp.prop.GetAngles()
		string cStr = ( strip( sp.colorStr ) == "" ) ? "255 255 255" : sp.colorStr
		string gName = FS_SanitizeName( sp.groupName, "default" )
		string ln = format( "P|%s|%.2f|%.2f|%.2f|%.2f|%.2f|%.2f|%.4f|%d|%s|%d|%.2f|%d|%d|%d|%.3f|%.3f|%.3f|%.3f|%d|%s",
			sp.modelPath, o.x, o.y, o.z, a.x, a.y, a.z, sp.scale, sp.skin, cStr,
			sp.isSolid ? 1 : 0, sp.spinSpeed, sp.spinAxis, sp.alpha,
			sp.hasGlow ? 1 : 0, sp.glowColor.x, sp.glowColor.y, sp.glowColor.z, sp.glowMul,
			sp.fxType, gName )
		recs.append( ln )
	}
	foreach( FS_SavedDLight dl in s_custom.savedDynamicLights )
	{
		string ln = format( "L|%d|%.1f|%.2f|%.2f|%.2f|%.2f|%.2f|%.2f|%.2f",
			dl.color, dl.brightness, dl.exponent, dl.pos.x, dl.pos.y, dl.pos.z, dl.ang.x, dl.ang.y, dl.ang.z )
		recs.append( ln )
	}
	foreach( FS_SavedWSprite ws in s_custom.savedWSprites )
	{
		if( !IsValid( ws.ent ) ) continue
		string cStr = ( strip( ws.colorStr ) == "" ) ? "80 210 255" : ws.colorStr
		string ln = format( "S|%s|%.2f|%.2f|%.2f|%.2f", cStr, ws.scale, ws.pos.x, ws.pos.y, ws.pos.z )
		recs.append( ln )
	}
	return recs
}

void function FS_WritePersistedScenesFile()
{
	DevTextBufferClear()
	DevTextBufferWrite( "// AUTO-GENERATED BY LIVE STUDIO (studio_save / studio_autoload)\n" )
	DevTextBufferWrite( "global function FS_Persisted_GetAutoload\n" )
	DevTextBufferWrite( "global function FS_Persisted_GetSceneMap\n\n" )
	DevTextBufferWrite( format( "string function FS_Persisted_GetAutoload()\n{\n\treturn \"%s\"\n}\n\n", FS_EscapeNutStr( s_custom.studioAutoloadScene ) ) )

	array<string> names = []
	foreach( string sName, array<string> recs in s_custom.savedScenes ) names.append( sName )
	names.sort()

	for( int si = 0; si < names.len(); si++ )
	{
		string nm = names[ si ]
		array<string> recs = s_custom.savedScenes[ nm ]
		int chunkCount = maxint( 1, ( recs.len() + 99 ) / 100 )
		for( int ci = 0; ci < chunkCount; ci++ )
		{
			DevTextBufferWrite( format( "void function __FS_Sc_%d_%d( array<string> lines )\n{\n", si, ci ) )
			int startIdx = ci * 100
			int endIdx = minint( recs.len(), startIdx + 100 )
			for( int ri = startIdx; ri < endIdx; ri++ )
			{
				DevTextBufferWrite( format( "\tlines.append( \"%s\" )\n", FS_EscapeNutStr( recs[ ri ] ) ) )
			}
			DevTextBufferWrite( "}\n\n" )
		}
	}

	DevTextBufferWrite( "table<string, array<string> > function FS_Persisted_GetSceneMap()\n{\n" )
	DevTextBufferWrite( "\ttable<string, array<string> > scenes = {}\n" )
	for( int si = 0; si < names.len(); si++ )
	{
		string nm = names[ si ]
		array<string> recs = s_custom.savedScenes[ nm ]
		int chunkCount = maxint( 1, ( recs.len() + 99 ) / 100 )
		DevTextBufferWrite( "\t{\n" )
		DevTextBufferWrite( format( "\t\tarray<string> s%d = []\n", si ) )
		for( int ci = 0; ci < chunkCount; ci++ )
			DevTextBufferWrite( format( "\t\t__FS_Sc_%d_%d( s%d )\n", si, ci, si ) )
		DevTextBufferWrite( format( "\t\tscenes[ \"%s\" ] <- s%d\n", FS_EscapeNutStr( nm ), si ) )
		DevTextBufferWrite( "\t}\n" )
	}
	DevTextBufferWrite( "\treturn scenes\n}\n" )
	DevTextBufferDumpToFile( "scripts/vscripts/gamemodes/fs_tdm/_studio_scenes.nut" )
}

int function FS_SpawnStudioSceneFromRecords( array<string> recs, entity ownerOrNull, bool fromRoundAutoload )
{
	int loadedProps = 0
	int loadedLights = 0
	int loadedSprites = 0
	bool allRealms = fromRoundAutoload
	entity realmOwner = allRealms ? null : ownerOrNull

	foreach( string rec in recs )
	{
		array<string> p = split( rec, "|" )
		if( p.len() == 0 ) continue
		if( p[0] == "P" && p.len() >= 22 )
		{
			try {
				string mdl = p[1]
				vector pos = < p[2].tofloat(), p[3].tofloat(), p[4].tofloat() >
				vector ang = < p[5].tofloat(), p[6].tofloat(), p[7].tofloat() >
				float scale = p[8].tofloat()
				int skin = p[9].tointeger()
				string cStr = p[10]
				bool isSolid = ( p[11].tointeger() != 0 )
				float spinSpd = p[12].tofloat()
				// Skip only the legacy pieces at the holiday display, including embedded copies in old saves.
				if( Distance( pos, <9836,5970,-3692> ) < 105.0 )
				{
					if( mdl == "mdl/foliage/desertlands_holiday_tree_skirt_01.rmdl" || mdl == "mdl/foliage/desertlands_holiday_wreath_01.rmdl" ||
						mdl == "mdl/menu/coin.rmdl" || mdl == "mdl/industrial/dive_bar_beer_glass_01_a.rmdl" || mdl == "mdl/industrial/dive_bar_beer_glass_01_b.rmdl" || mdl == "mdl/industrial/bottle_wine.rmdl" ||
						( mdl == "mdl/foliage/desertlands_holiday_tree_01.rmdl" && ( fabs( spinSpd ) > 0.01 || fabs( scale - 0.2369 ) < 0.0001 ) ) ) continue
				}
				int spinAx = p[13].tointeger()
				int alphaV = p[14].tointeger()
				bool hasGlow = ( p[15].tointeger() != 0 )
				vector gCol = < p[16].tofloat(), p[17].tofloat(), p[18].tofloat() >
				float gMul = p[19].tofloat()
				int fxT = p[20].tointeger()
				string grp = p[21]

				entity ent = FS_StudioCreateEntity( mdl, pos, ang, scale, skin, cStr, isSolid, alphaV, !fromRoundAutoload, false, allRealms, spinSpd, hasGlow )
				FS_StudioProp sp
				sp.id = s_custom.nextStudioId++
				sp.modelPath = mdl
				sp.prop = ent
				sp.scale = scale
				sp.skin = skin
				sp.colorStr = cStr
				sp.isSolid = isSolid
				sp.spinSpeed = spinSpd
				sp.spinAxis = spinAx
				sp.alpha = alphaV
				sp.hasGlow = hasGlow
				sp.glowColor = gCol
				sp.glowMul = gMul
				sp.fxType = fxT
				sp.groupName = grp
				sp.isBuiltin = false
				sp.allRealms = allRealms
				if( sp.fxType > 0 )
				{
					asset fxAsset = $"P_item_bluelion"
					if( sp.fxType == 2 ) fxAsset = $"P_LL_med_drone_jet_ctr_loop"
					else if( sp.fxType == 3 ) fxAsset = $"P_chamber_celebration"
					else if( sp.fxType == 4 ) fxAsset = $"P_impact_shieldbreaker_sparks"
					try { sp.fx = StartParticleEffectOnEntity_ReturnEntity( sp.prop, GetParticleSystemIndex( fxAsset ), FX_PATTACH_ABSORIGIN_FOLLOW, -1 ) } catch( eFxL ) {}
				}
				FS_ApplyGlowOnly( sp )
				s_custom.studioProps.append( sp )
				loadedProps++
			} catch( eSp ) { printt( "[SCENE PROP SKIP] " + eSp ) }
		}
		else if( p[0] == "L" && p.len() >= 10 )
		{
			try {
				if( s_custom.savedDynamicLights.len() >= 90 ) continue
				int nextId = s_custom.nextDLightId
				if( FS_PatchOn( 25 ) )
				{
					if( nextId > 100 ) nextId = 10
					s_custom.nextDLightId = nextId + 1
				}
				else
				{
					for( int tries = 0; tries < 90; tries++ )
					{
						bool inUse = false
						foreach( FS_SavedDLight exDl in s_custom.savedDynamicLights ) { if( exDl.id == nextId ) { inUse = true; break } }
						if( !inUse ) break
						nextId++
						if( nextId > 99 ) nextId = 10
					}
					s_custom.nextDLightId = ( nextId >= 99 ) ? 10 : ( nextId + 1 )
				}
				FS_SavedDLight dl
				dl.id = nextId
				dl.color = p[1].tointeger()
				dl.brightness = p[2].tofloat()
				dl.exponent = p[3].tofloat()
				dl.pos = < p[4].tofloat(), p[5].tofloat(), p[6].tofloat() >
				dl.ang = < p[7].tofloat(), p[8].tofloat(), p[9].tofloat() >
				s_custom.savedDynamicLights.append( dl )
				FS_BroadcastDynamicLight( dl )
				loadedLights++
			} catch( eDl ) {}
		}
		else if( p[0] == "S" && p.len() >= 6 )
		{
			try {
				string sCol = p[1]
				float sScale = p[2].tofloat()
				vector sPos = < p[3].tofloat(), p[4].tofloat(), p[5].tofloat() >
				FS_SpawnWSpriteInternal( sPos, sCol, sScale, realmOwner )
				loadedSprites++
			} catch( eWs ) {}
		}
	}
	return loadedProps + loadedLights + loadedSprites
}

bool function ClientCommand_StudioSaveScene( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( args.len() == 0 )
	{
		Message( player, "STUDIO SAVE", "Usage: studio_save <name> [noauto] (or /ssave <name>)", 4 )
		FS_TTV_Notice( player, "[SCENE] Usage: studio_save <name> [noauto] | /ssave <name>", true )
		return true
	}
	string name = FS_SanitizeName( args[0], "scene" )
	bool setAuto = !( args.len() >= 2 && args[1].tolower() == "noauto" )
	bool includeBuiltin = ( args.len() >= 2 && args[1].tolower() == "all" )
	array<string> recs = FS_CaptureCurrentSceneRecords( includeBuiltin )
	s_custom.savedScenes[ name ] <- recs
	if( setAuto ) s_custom.studioAutoloadScene = name
	FS_WritePersistedScenesFile()
	FS_WriteStudioExportFile()
	Message( player, format( "SCENE SAVED: %s", name ), format( "%d items | Autoload: %s", recs.len(), ( s_custom.studioAutoloadScene != "" ) ? s_custom.studioAutoloadScene : "OFF" ), 5 )
	FS_TTV_Notice( player, format( "[SCENE] Saved '%s' (%d items: props+dlights+wsprites) -> _studio_scenes.nut | Autoload=%s", name, recs.len(), ( s_custom.studioAutoloadScene != "" ) ? s_custom.studioAutoloadScene : "OFF" ), true )
	return true
}

bool function ClientCommand_StudioLoadScene( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( args.len() == 0 )
	{
		Message( player, "STUDIO LOAD", "Usage: studio_load <name> [keep] (or /sload <name>)", 4 )
		return true
	}
	string name = FS_SanitizeName( args[0], "" )
	if( name == "" || !( name in s_custom.savedScenes ) )
	{
		Message( player, "SCENE NOT FOUND", name, 3 )
		FS_TTV_Notice( player, "[SCENE] Not found: " + name + " (run studio_scenes to list)", true )
		return true
	}
	bool keepExisting = ( args.len() >= 2 && args[1].tolower() == "keep" )
	if( !keepExisting )
	{
		FS_ClearStudioProps( true )
		int preB = s_custom.studioProps.len()
		if( s_custom.decorEnabled ) FS_TTV_SpawnIceDecor()
		for( int bi = preB; bi < s_custom.studioProps.len(); bi++ ) s_custom.studioProps[ bi ].isBuiltin = true
	}
	int cnt = FS_SpawnStudioSceneFromRecords( s_custom.savedScenes[ name ], player, false )
	FS_WriteStudioExportFile()
	Message( player, format( "SCENE LOADED: %s", name ), format( "Spawned %d items!", cnt ), 4 )
	FS_TTV_Notice( player, format( "[SCENE] Loaded '%s' (%d items)", name, cnt ), true )
	return true
}

bool function ClientCommand_StudioAutoloadScene( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( args.len() == 0 )
	{
		string cur = ( s_custom.studioAutoloadScene == "" ) ? "OFF" : s_custom.studioAutoloadScene
		Message( player, "STUDIO AUTOLOAD", "Current: " + cur + " | Use: studio_autoload <name|off>", 4 )
		FS_TTV_Notice( player, "[SCENE] Current autoload: " + cur, true )
		return true
	}
	string arg0 = FS_SanitizeName( args[0], "" )
	if( arg0 == "off" || arg0 == "0" || arg0 == "none" || arg0 == "clear" )
	{
		s_custom.studioAutoloadScene = ""
		FS_WritePersistedScenesFile()
		Message( player, "AUTOLOAD OFF", "No scene will auto-load on round start", 4 )
		FS_TTV_Notice( player, "[SCENE] Autoload disabled.", true )
		return true
	}
	if( !( arg0 in s_custom.savedScenes ) )
	{
		Message( player, "SCENE NOT FOUND", arg0 + " (save first with studio_save)", 3 )
		return true
	}
	s_custom.studioAutoloadScene = arg0
	FS_WritePersistedScenesFile()
	Message( player, "AUTOLOAD SET", arg0 + " (loads every round & server start)", 4 )
	FS_TTV_Notice( player, "[SCENE] Autoload set to '" + arg0 + "'", true )
	return true
}

bool function ClientCommand_StudioScenesList( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( s_custom.savedScenes.len() == 0 )
	{
		Message( player, "SCENES", "No saved scenes yet (use studio_save <name>)", 3 )
		FS_TTV_Notice( player, "[SCENES] Empty. Use studio_save <name>", true )
		return true
	}
	string msg = "Autoload=" + ( ( s_custom.studioAutoloadScene == "" ) ? "OFF" : s_custom.studioAutoloadScene )
	foreach( string nm, array<string> recs in s_custom.savedScenes )
		msg += format( " | %s(%d)%s", nm, recs.len(), ( nm == s_custom.studioAutoloadScene ) ? "*" : "" )
	Message( player, "SAVED SCENES", msg, 5 )
	FS_TTV_Notice( player, "[SCENES] " + msg, true )
	return true
}

bool function ClientCommand_StudioDelScene( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	string nm = FS_SanitizeName( args[0], "" )
	if( !( nm in s_custom.savedScenes ) ) { FS_TTV_Notice( player, "[SCENE] Not found: " + nm, true ); return true }
	delete s_custom.savedScenes[ nm ]
	if( s_custom.studioAutoloadScene == nm ) s_custom.studioAutoloadScene = ""
	FS_WritePersistedScenesFile()
	Message( player, "SCENE DELETED", nm, 3 )
	FS_TTV_Notice( player, "[SCENE] Deleted '" + nm + "'", true )
	return true
}

bool function ClientCommand_BuilderGroupRGB( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( args.len() < 3 ) { FS_TTV_Notice( player, "Usage: /bgroup_rgb [group] <R> <G> <B>", true ); return true }
	string grp = FS_ResolveTargetGroup( args, 0 )
	int idx = 0
	if( args.len() >= 4 ) { grp = FS_SanitizeName( args[0], grp ); idx = 1 }
	try {
		int rCol = clamp( args[ idx ].tointeger(), 0, 255 ).tointeger()
		int gCol = clamp( args[ idx + 1 ].tointeger(), 0, 255 ).tointeger()
		int bCol = clamp( args[ idx + 2 ].tointeger(), 0, 255 ).tointeger()
		FS_ApplyGroupColor( player, grp, rCol, gCol, bCol )
	} catch( eGr ) { FS_TTV_Notice( player, "Usage: /bgroup_rgb [group] <R> <G> <B>", true ) }
	return true
}

bool function ClientCommand_BuilderGroupGlow( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	string grp = FS_ResolveTargetGroup( args, 0 )
	int idx = 0
	if( args.len() > 0 )
	{
		string a0 = args[0].tolower()
		if( a0 != "off" && a0 != "on" && !FS_TryParseFloat( a0.slice( 0, a0.len() - ( ( a0.find( "%" ) != -1 ) ? 1 : 0 ) ) ) )
		{
			grp = FS_SanitizeName( args[0], grp )
			idx = 1
		}
	}
	if( idx >= args.len() ) { FS_ApplyGroupGlow( player, grp, true, 1.0, false, <1,1,1> ); return true }
	string tok = args[ idx ].tolower()
	if( tok == "off" || tok == "0" ) { FS_ApplyGroupGlow( player, grp, false, 0.0, false, <1,1,1> ); return true }
	if( tok == "on" ) { FS_ApplyGroupGlow( player, grp, true, 1.0, false, <1,1,1> ); return true }
	if( args.len() - idx >= 3 )
	{
		try {
			float r = clamp( args[ idx ].tofloat(), 0.0, 255.0 ) / 255.0
			float g = clamp( args[ idx + 1 ].tofloat(), 0.0, 255.0 ) / 255.0
			float b = clamp( args[ idx + 2 ].tofloat(), 0.0, 255.0 ) / 255.0
			float mul = 1.0
			if( args.len() - idx >= 4 )
			{
				string mStr = args[ idx + 3 ]
				int pctPos = mStr.find( "%" )
				if( pctPos != -1 ) mStr = mStr.slice( 0, pctPos )
				float mv = mStr.tofloat()
				mul = clamp( ( mv > 4.0 ) ? ( mv / 100.0 ) : mv, 0.01, 4.0 )
			}
			FS_ApplyGroupGlow( player, grp, true, mul, true, < r, g, b > )
			return true
		} catch( eGg ) {}
	}
	try {
		string mStr2 = args[ idx ]
		bool hasPct = ( mStr2.find( "%" ) != -1 )
		if( hasPct ) mStr2 = mStr2.slice( 0, mStr2.find( "%" ) )
		float mv2 = mStr2.tofloat()
		float mul2 = clamp( ( hasPct || mv2 > 4.0 ) ? ( mv2 / 100.0 ) : mv2, 0.0, 4.0 )
		if( mul2 <= 0.004 ) FS_ApplyGroupGlow( player, grp, false, 0.0, false, <1,1,1> )
		else FS_ApplyGroupGlow( player, grp, true, mul2, false, <1,1,1> )
	} catch( eGg2 ) { FS_TTV_Notice( player, "Usage: /bgroup_glow [group] <off | % | R G B [%]>", true ) }
	return true
}

bool function ClientCommand_BuilderGroupShift( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( args.len() < 3 ) { FS_TTV_Notice( player, "Usage: /bgroup_shift [group] <dx> <dy> <dz>", true ); return true }
	string grp = FS_ResolveTargetGroup( args, 0 )
	int idx = 0
	if( args.len() >= 4 ) { grp = FS_SanitizeName( args[0], grp ); idx = 1 }
	try {
		vector d = < args[ idx ].tofloat(), args[ idx + 1 ].tofloat(), args[ idx + 2 ].tofloat() >
		FS_ApplyGroupShift( player, grp, d, false )
	} catch( eGs ) { FS_TTV_Notice( player, "Usage: /bgroup_shift [group] <dx> <dy> <dz>", true ) }
	return true
}

bool function ClientCommand_BuilderGroupScale( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( args.len() == 0 ) { FS_TTV_Notice( player, "Usage: /bgroup_scale [group] <factor> [local]", true ); return true }
	string grp = FS_ResolveTargetGroup( args, 0 )
	int idx = 0
	if( !FS_TryParseFloat( args[0] ) )
	{
		grp = FS_SanitizeName( args[0], grp )
		idx = 1
	}
	if( idx >= args.len() ) { FS_TTV_Notice( player, "Usage: /bgroup_scale [group] <factor>", true ); return true }
	bool localOnly = ( args.len() > idx + 1 && args[ idx + 1 ].tolower() == "local" )
	try {
		float f = args[ idx ].tofloat()
		FS_ApplyGroupScale( player, grp, f, localOnly, false )
	} catch( eGsc ) { FS_TTV_Notice( player, "Usage: /bgroup_scale [group] <factor>", true ) }
	return true
}

bool function ClientCommand_BuilderGroupRot( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	string grp = FS_ResolveTargetGroup( args, 0 )
	int idx = 0
	if( !FS_TryParseFloat( args[0] ) ) { grp = FS_SanitizeName( args[0], grp ); idx = 1 }
	if( idx >= args.len() ) return true
	try {
		float yaw = args[ idx ].tofloat()
		float pitch = ( args.len() > idx + 1 ) ? args[ idx + 1 ].tofloat() : 0.0
		float roll = ( args.len() > idx + 2 ) ? args[ idx + 2 ].tofloat() : 0.0
		FS_ApplyGroupRotate( player, grp, < pitch, yaw, roll >, false )
	} catch( eGr2 ) { FS_TTV_Notice( player, "Usage: /bgroup_rot [group] <yaw> [pitch] [roll]", true ) }
	return true
}

bool function ClientCommand_BuilderGroupSelect( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( args.len() == 0 )
	{
		FS_ToggleGroupSelectUnderAim( player )
		return true
	}
	string grp = FS_SanitizeName( args[0], "default" )
	if( grp == "off" || grp == "none" )
	{
		s_custom.builderGroupSelectMode = false
		s_custom.builderSelectedGroup = ""
		FS_RefreshGroupSelectionVisuals()
		FS_BuilderHUD( player, "GROUP UNSELECTED", "Single prop mode" )
		return true
	}
	array<FS_StudioProp> props = FS_GetGroupProps( grp )
	if( props.len() == 0 ) { FS_TTV_Notice( player, "[GROUP] Empty/not found: " + grp, true ); return true }
	FS_ClearBuilderPreviews()
	s_custom.builderGroupSelectMode = true
	s_custom.builderSelectedGroup = grp
	s_custom.builderActiveGroup = grp
	s_custom.selectedStudioId = props[0].id
	FS_RefreshGroupSelectionVisuals()
	FS_BuilderHUD( player, format( "GROUP SELECTED: [%s] (%d)", grp, props.len() ), "Move/Rot/Scale/Color/Del affects whole group" )
	return true
}

void function FS_TwoPtHandleRightClick( entity player )
{
	if( s_custom.builderTwoPtStep == 4 || s_custom.builderTwoPtStep == 3 )
	{
		s_custom.builderTwoPtStep = 3
		s_custom.builderTwoPtCurGroup = ""
		s_custom.builderTwoPtAnchorHistory.clear()
		s_custom.builderTwoPtRedoAnchors.clear()
		FS_ClearTwoPtOrbs()
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, "CHAIN BROKEN -> NEW START [3/4]", "Next chain gets fresh group! Pattern & 2 pts kept | LALT+9=Exit" )
		return
	}
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, "2-PT CHAIN", "Click 2 points on prop first (LALT+9 to cancel)" )
}

void function FS_ToggleTwoPtMode( entity player )
{
	if( s_custom.builderTwoPtStep > 0 )
	{
		s_custom.builderTwoPtStep = 0
		s_custom.builderTwoPtPropId = -1
		s_custom.builderTwoPtHasPlacedFirst = false
		s_custom.builderTwoPtCurGroup = ""
		s_custom.builderTwoPtPatternIds.clear()
		s_custom.builderTwoPtLinkSeq = 0
		s_custom.builderTwoPtAnchorHistory.clear()
		s_custom.builderTwoPtRedoAnchors.clear()
		FS_ClearTwoPtOrbs()
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, "2-PT CHAIN OFF", "Exited 2-point chain mode" )
		return
	}
	if( s_custom.builderWallStep > 0 )
	{
		s_custom.builderWallStep = 0
		FS_ClearWallOrbs()
	}
	if( s_custom.builderFineTune )
	{
		s_custom.builderFineTune = false
		if( IsAlive( player ) ) player.SetPhysics( FS_GetState( player ).adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
	}
	FS_ClearBuilderPreviews()
	s_custom.builderMagnet = false
	s_custom.builderCarrySelected = false
	s_custom.builderGroupSelectMode = false
	s_custom.builderSelectedGroup = ""
	FS_RefreshGroupSelectionVisuals()
	FS_UpdateBuilderAimOrb( player, <0,0,0>, false )
	FS_ClearTwoPtOrbs()
	s_custom.builderTwoPtStep = 1
	s_custom.builderTwoPtPropId = -1
	s_custom.builderTwoPtHasPlacedFirst = false
	s_custom.builderTwoPtCurGroup = ""
	s_custom.builderTwoPtPatternIds.clear()
	s_custom.builderTwoPtLinkSeq = 0
	s_custom.builderTwoPtAnchorHistory.clear()
	s_custom.builderTwoPtRedoAnchors.clear()
	string cLbl = ( s_custom.builderTwoPtCount == 0 ) ? "AUTO" : ( ( s_custom.builderTwoPtCount == 1 ) ? "1 (Chain)" : format( "x%d", s_custom.builderTwoPtCount ) )
	string modeStr = s_custom.builderTwoPtSpaced ? "SPACED" : "STRETCH"
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, format( "2-PT CHAIN [1/4] [%s %s Sag %.0fu]", modeStr, cLbl, s_custom.builderTwoPtSag ), "LMB: Pt1 on PROP | TAB=Spaced | 8=Add Prop Pattern | C=ColorCycle" )
}



int function FS_CalcAutoTwoPtCount( vector w1, vector w2, float sag, float idealLinkLen )
{
	float totalArc = 0.0
	if( fabs( sag ) < 0.05 )
	{
		totalArc = Distance( w1, w2 )
	}
	else
	{
		const int SAMPLES = 48
		vector prevP = w1
		for( int k = 1; k <= SAMPLES; k++ )
		{
			float tk = float( k ) / float( SAMPLES )
			float sg = 4.0 * sag * tk * ( 1.0 - tk )
			vector curP = w1 + ( w2 - w1 ) * tk - < 0.0, 0.0, sg >
			totalArc += Distance( prevP, curP )
			prevP = curP
		}
	}
	return clamp( int( floor( ( totalArc / max( 1.0, idealLinkLen ) ) + 0.5 ) ), 1, 30 ).tointeger()
}

array<vector> function FS_BuildEqualChordChainPoints( vector w1, vector w2, int count, float sag )
{
	array<vector> pts = []
	if( count <= 1 || fabs( sag ) < 0.05 )
	{
		for( int i = 0; i <= count; i++ )
		{
			float t = float( i ) / float( maxint( 1, count ) )
			pts.append( w1 + ( w2 - w1 ) * t )
		}
		return pts
	}

	const int SAMPLES = 64
	array<vector> sPts = []
	array<float> sCum = [ 0.0 ]
	float totalArc = 0.0
	for( int k = 0; k <= SAMPLES; k++ )
	{
		float tk = float( k ) / float( SAMPLES )
		float sg = 4.0 * sag * tk * ( 1.0 - tk )
		vector p = w1 + ( w2 - w1 ) * tk - < 0.0, 0.0, sg >
		sPts.append( p )
		if( k > 0 )
		{
			totalArc += Distance( sPts[ k - 1 ], p )
			sCum.append( totalArc )
		}
	}

	pts.append( w1 )
	int sIdx = 1
	for( int i = 1; i < count; i++ )
	{
		float wantS = ( float( i ) / float( count ) ) * totalArc
		while( sIdx < SAMPLES && sCum[ sIdx ] < wantS ) sIdx++
		float s0 = sCum[ sIdx - 1 ]
		float s1 = sCum[ sIdx ]
		float frac = ( s1 > s0 + 0.0001 ) ? ( ( wantS - s0 ) / ( s1 - s0 ) ) : 0.0
		pts.append( sPts[ sIdx - 1 ] + ( sPts[ sIdx ] - sPts[ sIdx - 1 ] ) * clamp( frac, 0.0, 1.0 ) )
	}
	pts.append( w2 )

	float sumChord = 0.0
	for( int i = 0; i < count; i++ ) sumChord += Distance( pts[ i ], pts[ i + 1 ] )
	float targetLen = max( 0.1, sumChord / float( count ) )

	for( int iter = 0; iter < 80; iter++ )
	{
		for( int i = 0; i < count; i++ )
		{
			vector a = pts[ i ]
			vector b = pts[ i + 1 ]
			vector diff = b - a
			float curD = Length( diff )
			if( curD < 0.001 ) continue
			vector corr = diff * ( ( curD - targetLen ) / curD )
			if( i == 0 ) pts[ 1 ] = b - corr
			else if( i == count - 1 ) pts[ count - 1 ] = a + corr
			else { pts[ i ] = a + corr * 0.5; pts[ i + 1 ] = b - corr * 0.5 }
		}
		pts[ 0 ] = w1
		pts[ count ] = w2
		for( int i = count - 1; i >= 0; i-- )
		{
			vector a = pts[ i ]
			vector b = pts[ i + 1 ]
			vector diff = b - a
			float curD = Length( diff )
			if( curD < 0.001 ) continue
			vector corr = diff * ( ( curD - targetLen ) / curD )
			if( i == 0 ) pts[ 1 ] = b - corr
			else if( i == count - 1 ) pts[ count - 1 ] = a + corr
			else { pts[ i ] = a + corr * 0.5; pts[ i + 1 ] = b - corr * 0.5 }
		}
		pts[ 0 ] = w1
		pts[ count ] = w2
	}
	return pts
}

vector function FS_EvalSagCurveAtDist( array<vector> sPts, array<float> sCum, float wantS )
{
	int n = sPts.len()
	if( n == 0 ) return <0,0,0>
	if( wantS <= 0.0 ) return sPts[ 0 ]
	float maxS = sCum[ n - 1 ]
	if( wantS >= maxS ) return sPts[ n - 1 ]
	for( int k = 1; k < n; k++ )
	{
		if( sCum[ k ] >= wantS )
		{
			float s0 = sCum[ k - 1 ]
			float s1 = sCum[ k ]
			float frac = ( s1 > s0 + 0.0001 ) ? ( ( wantS - s0 ) / ( s1 - s0 ) ) : 0.0
			return sPts[ k - 1 ] + ( sPts[ k ] - sPts[ k - 1 ] ) * clamp( frac, 0.0, 1.0 )
		}
	}
	return sPts[ n - 1 ]
}

FS_StudioProp ornull function FS_FindStudioPropById( int id )
{
	foreach( FS_StudioProp sp in s_custom.studioProps )
	{
		if( sp.id == id && IsValid( sp.prop ) ) return sp
	}
	return null
}

void function FS_TwoPtHandleClick( entity player )
{
	if( s_custom.builderTwoPtStep == 1 )
	{
		FS_StudioProp ornull sp1 = FS_FindAimedStudioProp( player, false, s_custom.builderSelectSkip )
		if( sp1 == null ) { s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "2-PT [1/4]", "Aim directly at a prop first!" ); return }
		FS_StudioProp s1 = expect FS_StudioProp( sp1 )
		if( FS_IsBuilderPreviewId( s1.id ) ) { FS_ClearOtherBuilderPreviews( s1.id ); s_custom.builderPreviewIds.clear(); s_custom.builderPreviewId = -1 }
		s_custom.selectedStudioId = s1.id
		s_custom.builderTwoPtPropId = s1.id
		s_custom.builderTwoPtPatternIds.clear()
		s_custom.builderTwoPtPatternIds.append( s1.id )
		s_custom.builderTwoPtLinkSeq = 0
		s_custom.builderTwoPtBaseScale = s1.scale
		s_custom.builderTwoPtHasPlacedFirst = false
		s_custom.builderTwoPtCurGroup = ""
		s_custom.builderTwoPtAnchorHistory.clear()
		s_custom.builderTwoPtRedoAnchors.clear()
		vector p1 = FS_RayPropSurfaceHit( player, s1 )
		vector org = s1.prop.GetOrigin()
		vector ang = s1.prop.GetAngles()
		vector ax = AnglesToForward( ang ); vector ay = -AnglesToRight( ang ); vector az = AnglesToUp( ang )
		vector d1 = p1 - org
		s_custom.builderTwoPtP1 = p1
		s_custom.builderTwoPtLocal1 = < DotProduct( d1, ax ), DotProduct( d1, ay ), DotProduct( d1, az ) > / max( 0.001, s1.scale )
		FS_ClearTwoPtOrbs()
		FS_SpawnTwoPtOrb( p1, "40 255 255" )
		s_custom.builderTwoPtStep = 2
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, "2-PT CHAIN [2/4]", format( "Prop #%d P1 set -> LMB: Click Point 2 on PROP", s1.id ) )
		return
	}

	FS_StudioProp ornull targetOr = FS_FindStudioPropById( s_custom.builderTwoPtPropId )
	if( targetOr == null )
	{
		s_custom.builderTwoPtStep = 0
		s_custom.builderTwoPtHasPlacedFirst = false
		s_custom.builderTwoPtCurGroup = ""
		s_custom.builderTwoPtPatternIds.clear()
		s_custom.builderTwoPtAnchorHistory.clear()
		s_custom.builderTwoPtRedoAnchors.clear()
		FS_ClearTwoPtOrbs()
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, "2-PT CANCELLED", "Template prop no longer exists" )
		return
	}
	FS_StudioProp s = expect FS_StudioProp( targetOr )

	if( s_custom.builderTwoPtStep == 2 )
	{
		vector p2 = FS_RayPropSurfaceHit( player, s )
		if( Distance( s_custom.builderTwoPtP1, p2 ) < 0.5 )
		{
			s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "2-PT [2/4]", "Point 2 too close to Point 1! Click further on prop." )
			return
		}
		vector org = s.prop.GetOrigin()
		vector ang = s.prop.GetAngles()
		vector ax = AnglesToForward( ang ); vector ay = -AnglesToRight( ang ); vector az = AnglesToUp( ang )
		vector d2 = p2 - org
		s_custom.builderTwoPtP2 = p2
		s_custom.builderTwoPtLocal2 = < DotProduct( d2, ax ), DotProduct( d2, ay ), DotProduct( d2, az ) > / max( 0.001, s.scale )
		FS_SpawnTwoPtOrb( p2, "40 255 255" )
		s_custom.builderTwoPtStep = 3
		string cLbl = ( s_custom.builderTwoPtCount == 0 ) ? "AUTO" : ( ( s_custom.builderTwoPtCount == 1 ) ? "1 (Chain)" : format( "x%d", s_custom.builderTwoPtCount ) )
		string modeStr = s_custom.builderTwoPtSpaced ? "SPACED" : "STRETCH"
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "2-PT CHAIN [3/4] [%s %s Sag %.0fu]", modeStr, cLbl, s_custom.builderTwoPtSag ), "LMB: Start | 8=Add Prop to Pattern | C=ColorCycle | TAB=Spaced" )
		return
	}

	array<int> igIds = []
	array<entity> igEnts = [ player ]
	if( !s_custom.builderTwoPtHasPlacedFirst )
	{
		igIds.append( s.id )
		igEnts.append( s.prop )
	}
	FS_TwoPtRayHit hit = FS_TwoPtPickTargetPoint( player, igIds, igEnts )

	if( s_custom.builderTwoPtStep == 3 )
	{
		s_custom.builderTwoPtW1 = hit.pos
		if( s_custom.builderTwoPtCurGroup == "" )
		{
			s_custom.builderTwoPtCurGroup = FS_AllocUniqueGroupName( "chain" )
			s_custom.builderActiveGroup = s_custom.builderTwoPtCurGroup
		}
		FS_ClearTwoPtOrbs()
		FS_SpawnTwoPtOrb( hit.pos, "80 255 80" )
		s_custom.builderTwoPtStep = 4
		string cLbl = ( s_custom.builderTwoPtCount == 0 ) ? "AUTO" : ( ( s_custom.builderTwoPtCount == 1 ) ? "1 (Chain)" : format( "x%d", s_custom.builderTwoPtCount ) )
		string modeStr = s_custom.builderTwoPtSpaced ? "SPACED" : "STRETCH"
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "2-PT [%s] [4/4] (%s %s Pat:%d)", s_custom.builderTwoPtCurGroup, modeStr, cLbl, maxint( 1, s_custom.builderTwoPtPatternIds.len() ) ), format( "Start on %s -> LMB: Next | 8=+Prop | C=Colors | RMB=Break", hit.label ) )
		return
	}

	if( s_custom.builderTwoPtStep == 4 )
	{
		vector w1 = s_custom.builderTwoPtW1
		vector w2 = hit.pos
		float dWorld = Distance( w1, w2 )
		float dLocal = Distance( s_custom.builderTwoPtLocal1, s_custom.builderTwoPtLocal2 )
		if( dWorld < 0.5 || dLocal < 0.1 )
		{
			s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "2-PT [4/4]", "Target point too close to start! Aim further away." )
			return
		}

		if( s_custom.builderTwoPtCurGroup == "" )
		{
			s_custom.builderTwoPtCurGroup = FS_AllocUniqueGroupName( "chain" )
			s_custom.builderActiveGroup = s_custom.builderTwoPtCurGroup
		}
		string grpName = s_custom.builderTwoPtCurGroup

		array<FS_StudioProp> patList = []
		foreach( int pid in s_custom.builderTwoPtPatternIds )
		{
			FS_StudioProp ornull pOr = FS_FindStudioPropById( pid )
			if( pOr != null ) patList.append( expect FS_StudioProp( pOr ) )
		}
		if( patList.len() == 0 ) patList.append( s )

		s_custom.builderTwoPtAnchorHistory.append( w1 )
		while( s_custom.builderTwoPtAnchorHistory.len() > 60 ) s_custom.builderTwoPtAnchorHistory.remove( 0 )
		s_custom.builderTwoPtRedoAnchors.clear()
		s_custom.builderRedoStack.clear()

		int batchId = ++s_custom.builderUndoBatchSeq
		int count = 1
		float uniformScale = max( 0.005, s_custom.builderTwoPtBaseScale )

		if( s_custom.builderTwoPtSpaced )
		{
			const int SAMPLES = 64
			array<vector> sPts = []
			array<float> sCum = [ 0.0 ]
			float totalArc = 0.0
			for( int k = 0; k <= SAMPLES; k++ )
			{
				float tk = float( k ) / float( SAMPLES )
				float sg = ( fabs( s_custom.builderTwoPtSag ) < 0.05 ) ? 0.0 : ( 4.0 * s_custom.builderTwoPtSag * tk * ( 1.0 - tk ) )
				vector p = w1 + ( w2 - w1 ) * tk - < 0.0, 0.0, sg >
				sPts.append( p )
				if( k > 0 )
				{
					totalArc += Distance( sPts[ k - 1 ], p )
					sCum.append( totalArc )
				}
			}
			float idealLen = max( 1.0, dLocal * uniformScale )
			if( s_custom.builderTwoPtCount == 0 )
			{
				float stepLen = max( 2.0, idealLen + s_custom.builderTwoPtGap )
				count = clamp( int( floor( totalArc / stepLen + 0.5 ) ), 1, 40 ).tointeger()
			}
			else
			{
				count = clamp( s_custom.builderTwoPtCount, 1, 40 ).tointeger()
			}
			vector lpMid = ( s_custom.builderTwoPtLocal1 + s_custom.builderTwoPtLocal2 ) * 0.5

			for( int i = 0; i < count; i++ )
			{
				float wantS = ( ( float( i ) + 0.5 ) / float( count ) ) * totalArc
				vector cPos = FS_EvalSagCurveAtDist( sPts, sCum, wantS )
				vector pMinus = FS_EvalSagCurveAtDist( sPts, sCum, max( 0.0, wantS - 2.0 ) )
				vector pPlus = FS_EvalSagCurveAtDist( sPts, sCum, min( totalArc, wantS + 2.0 ) )
				vector dir = pPlus - pMinus
				if( Length( dir ) < 0.01 ) dir = w2 - w1
				dir = Normalize( dir )
				FS_TwoPtXform xf = FS_ComputeTwoPtTransform( cPos - dir * ( idealLen * 0.5 ), cPos + dir * ( idealLen * 0.5 ) )

				int seq = s_custom.builderTwoPtLinkSeq++
				FS_StudioProp pSrc = patList[ seq % patList.len() ]
				float useScale = pSrc.scale
				vector useOrg = cPos
				if( pSrc.id == s.id )
				{
					useScale = uniformScale
					vector axN = AnglesToForward( xf.ang )
					vector ayN = -AnglesToRight( xf.ang )
					vector azN = AnglesToUp( xf.ang )
					useOrg = cPos - ( axN * lpMid.x + ayN * lpMid.y + azN * lpMid.z ) * uniformScale
				}
				else
				{
					vector bCen = ( pSrc.prop.GetBoundingMins() + pSrc.prop.GetBoundingMaxs() ) * ( 0.5 * useScale )
					vector axN2 = AnglesToForward( xf.ang )
					vector ayN2 = -AnglesToRight( xf.ang )
					vector azN2 = AnglesToUp( xf.ang )
					useOrg = cPos - ( axN2 * bCen.x + ayN2 * bCen.y + azN2 * bCen.z )
				}

				string cycCol = ""
				if( s_custom.builderTwoPtColorCycle > 0 ) cycCol = FS_GetTwoPtCycleColorStr( s_custom.builderTwoPtColorCycle, seq )

				if( pSrc.id == s.id && !s_custom.builderTwoPtHasPlacedFirst )
				{
					FS_PushBuilderUndoRaw( s, "state", batchId )
					s.isBuiltin = false
					s.groupName = grpName
					s.scale = useScale
					if( cycCol != "" )
					{
						s.colorStr = cycCol
						array<string> cp = split( cycCol, " " )
						if( cp.len() >= 3 ) s.glowColor = < cp[0].tofloat() / 255.0, cp[1].tofloat() / 255.0, cp[2].tofloat() / 255.0 >
					}
					s.prop.SetOrigin( useOrg )
					s.prop.SetAngles( xf.ang )
					FS_RespawnStudioProp( s )
					s_custom.builderTwoPtHasPlacedFirst = true
					s_custom.selectedStudioId = s.id
				}
				else
				{
					FS_StudioProp lnk = FS_SpawnTwoPtLinkClone( pSrc, useOrg, xf.ang, useScale )
					lnk.isBuiltin = false
					lnk.groupName = grpName
					if( cycCol != "" )
					{
						lnk.colorStr = cycCol
						array<string> cp = split( cycCol, " " )
						if( cp.len() >= 3 ) lnk.glowColor = < cp[0].tofloat() / 255.0, cp[1].tofloat() / 255.0, cp[2].tofloat() / 255.0 >
						FS_RespawnStudioProp( lnk )
					}
					FS_PushBuilderUndoRaw( lnk, "spawn", batchId )
					s_custom.selectedStudioId = lnk.id
				}
			}
		}
		else
		{
			if( s_custom.builderTwoPtCount == 0 )
			{
				float idealLen = max( 1.0, dLocal * max( 0.01, s_custom.builderTwoPtBaseScale ) )
				count = FS_CalcAutoTwoPtCount( w1, w2, s_custom.builderTwoPtSag, idealLen )
			}
			else
			{
				count = clamp( s_custom.builderTwoPtCount, 1, 30 ).tointeger()
			}

			array<vector> chainPts = FS_BuildEqualChordChainPoints( w1, w2, count, s_custom.builderTwoPtSag )
			float uniformSegLen = 0.0
			for( int k = 0; k < count; k++ ) uniformSegLen += Distance( chainPts[ k ], chainPts[ k + 1 ] )
			uniformSegLen = uniformSegLen / float( count )
			uniformScale = clamp( uniformSegLen / max( 0.001, dLocal ), 0.005, 1000.0 )
			float relRatio = uniformScale / max( 0.005, s_custom.builderTwoPtBaseScale )

			for( int i = 0; i < count; i++ )
			{
				vector segA = chainPts[ i ]
				vector segB = chainPts[ i + 1 ]
				if( Distance( segA, segB ) < 0.05 ) segB = segA + < 0.0, 0.0, 0.1 >

				FS_TwoPtXform xf = FS_ComputeTwoPtTransform( segA, segB )
				int seq = s_custom.builderTwoPtLinkSeq++
				FS_StudioProp pSrc = patList[ seq % patList.len() ]

				float useScale = clamp( ( pSrc.id == s.id ) ? uniformScale : ( pSrc.scale * relRatio ), 0.005, 1000.0 )
				vector axN = AnglesToForward( xf.ang )
				vector ayN = -AnglesToRight( xf.ang )
				vector azN = AnglesToUp( xf.ang )
				vector useOrg = xf.org
				if( pSrc.id == s.id )
				{
					vector lp1 = s_custom.builderTwoPtLocal1
					useOrg = segA - ( axN * lp1.x + ayN * lp1.y + azN * lp1.z ) * uniformScale
				}
				else
				{
					vector midSeg = ( segA + segB ) * 0.5
					vector bCen = ( pSrc.prop.GetBoundingMins() + pSrc.prop.GetBoundingMaxs() ) * ( 0.5 * useScale )
					useOrg = midSeg - ( axN * bCen.x + ayN * bCen.y + azN * bCen.z )
				}

				string cycCol = ""
				if( s_custom.builderTwoPtColorCycle > 0 ) cycCol = FS_GetTwoPtCycleColorStr( s_custom.builderTwoPtColorCycle, seq )

				if( pSrc.id == s.id && !s_custom.builderTwoPtHasPlacedFirst )
				{
					FS_PushBuilderUndoRaw( s, "state", batchId )
					s.isBuiltin = false
					s.groupName = grpName
					s.scale = useScale
					if( cycCol != "" )
					{
						s.colorStr = cycCol
						array<string> cp = split( cycCol, " " )
						if( cp.len() >= 3 ) s.glowColor = < cp[0].tofloat() / 255.0, cp[1].tofloat() / 255.0, cp[2].tofloat() / 255.0 >
					}
					s.prop.SetOrigin( useOrg )
					s.prop.SetAngles( xf.ang )
					FS_RespawnStudioProp( s )
					s_custom.builderTwoPtHasPlacedFirst = true
					s_custom.selectedStudioId = s.id
				}
				else
				{
					FS_StudioProp lnk = FS_SpawnTwoPtLinkClone( pSrc, useOrg, xf.ang, useScale )
					lnk.isBuiltin = false
					lnk.groupName = grpName
					if( cycCol != "" )
					{
						lnk.colorStr = cycCol
						array<string> cp = split( cycCol, " " )
						if( cp.len() >= 3 ) lnk.glowColor = < cp[0].tofloat() / 255.0, cp[1].tofloat() / 255.0, cp[2].tofloat() / 255.0 >
						FS_RespawnStudioProp( lnk )
					}
					FS_PushBuilderUndoRaw( lnk, "spawn", batchId )
					s_custom.selectedStudioId = lnk.id
				}
			}
		}

		if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
		FS_WriteStudioExportFile()

		s_custom.builderTwoPtW1 = w2
		FS_ClearTwoPtOrbs()
		FS_SpawnTwoPtOrb( w2, "80 255 80" )
		s_custom.builderTwoPtStep = 4
		s_custom.nextBuilderHudMsg = 0.0
		string modeTag = s_custom.builderTwoPtSpaced ? "SPACED" : "LINKED"
		FS_BuilderHUD( player, format( "[%s] %s x%d (Pat:%d) -> %s", grpName, modeTag, count, patList.len(), hit.label ), "LMB=Next | RMB=New Chain | 8=+Prop | C=Colors | Ctrl+Z=Undo" )
	}
}

FS_BuilderUndoEntry function FS_StudioSnapshot( FS_StudioProp s, string kind = "state" )
{
	FS_BuilderUndoEntry u
	u.kind = kind
	u.propId = s.id
	u.modelPath = s.modelPath
	u.pos = IsValid( s.prop ) ? s.prop.GetOrigin() : <0, 0, 0>
	u.ang = IsValid( s.prop ) ? s.prop.GetAngles() : <0, 0, 0>
	u.scale = s.scale
	u.skin = s.skin
	u.colorStr = s.colorStr
	u.hasGlow = s.hasGlow
	u.glowColor = s.glowColor
	u.glowMul = s.glowMul
	u.spinSpeed = s.spinSpeed
	u.spinAxis = s.spinAxis
	u.isSolid = s.isSolid
	u.alpha = s.alpha
	u.fxType = s.fxType
	u.groupName = s.groupName
	return u
}

void function FS_PushBuilderUndoRaw( FS_StudioProp s, string kind, int batchId )
{
	if( !IsValid( s.prop ) ) return
	FS_BuilderUndoEntry entry = FS_StudioSnapshot( s, kind )
	entry.batchId = batchId
	s_custom.builderUndoStack.append( entry )
	while( s_custom.builderUndoStack.len() > 160 ) s_custom.builderUndoStack.remove( 0 )
}

void function FS_PushGroupUndo( array<FS_StudioProp> props, bool coalesceWheel, string tagKey )
{
	if( props.len() == 0 ) return
	float now = Time()
	if( coalesceWheel && s_custom.builderLastUndoGroup == tagKey && tagKey != "" && ( now - s_custom.builderLastUndoWheelTime ) <= 1.25 && s_custom.builderUndoStack.len() > 0 )
	{
		s_custom.builderLastUndoWheelTime = now
		return
	}
	s_custom.builderRedoStack.clear()
	int batchId = ++s_custom.builderUndoBatchSeq
	foreach( FS_StudioProp s in props )
	{
		if( !IsValid( s.prop ) ) continue
		FS_BuilderUndoEntry entry = FS_StudioSnapshot( s, "state" )
		entry.batchId = batchId
		s_custom.builderUndoStack.append( entry )
	}
	while( s_custom.builderUndoStack.len() > 160 ) s_custom.builderUndoStack.remove( 0 )
	if( coalesceWheel )
	{
		s_custom.builderLastUndoGroup = tagKey
		s_custom.builderLastUndoWheelTime = now
		s_custom.builderLastUndoPropId = -1
	}
	else
	{
		s_custom.builderLastUndoGroup = ""
		s_custom.builderLastUndoPropId = -1
	}
}

void function FS_PushBuilderUndo( FS_StudioProp s, string kind = "state", bool coalesceWheel = false, int batchId = 0 )
{
	if( !IsValid( s.prop ) ) return
	// [PATCH P12 BEGIN]
	if( FS_PatchOn( 12 ) && kind == "state" && FS_IsBuilderPreviewId( s.id ) )
		return
	// [PATCH P12 END]
	s_custom.builderLastUndoGroup = ""
	float now = Time()
	if( coalesceWheel && kind == "state" && batchId == 0 && s_custom.builderUndoStack.len() > 0 )
	{
		FS_BuilderUndoEntry top = s_custom.builderUndoStack[ s_custom.builderUndoStack.len() - 1 ]
		if( top.kind == "state" && top.batchId == 0 && top.propId == s.id && s_custom.builderLastUndoPropId == s.id && ( now - s_custom.builderLastUndoWheelTime ) <= 1.25 )
		{
			s_custom.builderLastUndoWheelTime = now
			return
		}
	}
	if( kind == "spawn" && batchId == 0 && s_custom.builderUndoStack.len() > 0 )
	{
		FS_BuilderUndoEntry topS = s_custom.builderUndoStack[ s_custom.builderUndoStack.len() - 1 ]
		if( topS.kind == "spawn" && topS.batchId == 0 && topS.propId == s.id ) return
	}
	s_custom.builderRedoStack.clear()
	FS_BuilderUndoEntry entry = FS_StudioSnapshot( s, kind )
	entry.batchId = batchId
	s_custom.builderUndoStack.append( entry )
	while( s_custom.builderUndoStack.len() > 160 ) s_custom.builderUndoStack.remove( 0 )
	if( coalesceWheel && batchId == 0 )
	{
		s_custom.builderLastUndoPropId = s.id
		s_custom.builderLastUndoWheelTime = now
	}
	else
	{
		s_custom.builderLastUndoPropId = -1
	}
}

void function FS_PushBuilderSpawnUndo( FS_StudioProp s, int batchId = 0 )
{
	FS_PushBuilderUndo( s, "spawn", false, batchId )
}

FS_StudioProp ornull function FS_RestorePropFromSnapshot( FS_BuilderUndoEntry u )
{
	try {
		entity restoredEnt = FS_StudioCreateEntity( u.modelPath, u.pos, u.ang, u.scale, u.skin, u.colorStr, u.isSolid, u.alpha, true, false )
		FS_StudioProp np
		np.id = u.propId
		if( s_custom.nextStudioId <= u.propId ) s_custom.nextStudioId = u.propId + 1
		np.modelPath = u.modelPath
		np.prop = restoredEnt
		np.scale = u.scale
		np.skin = u.skin
		np.colorStr = u.colorStr
		np.isSolid = u.isSolid
		np.spinSpeed = u.spinSpeed
		np.spinAxis = u.spinAxis
		np.alpha = u.alpha
		np.hasGlow = u.hasGlow
		np.glowColor = u.glowColor
		np.glowMul = u.glowMul
		np.fxType = u.fxType
		np.groupName = u.groupName
		if( np.fxType > 0 )
		{
			asset fxAsset = $"P_item_bluelion"
			if( np.fxType == 2 ) fxAsset = $"P_LL_med_drone_jet_ctr_loop"
			else if( np.fxType == 3 ) fxAsset = $"P_chamber_celebration"
			else if( np.fxType == 4 ) fxAsset = $"P_impact_shieldbreaker_sparks"
			try { np.fx = StartParticleEffectOnEntity_ReturnEntity( np.prop, GetParticleSystemIndex( fxAsset ), FX_PATTACH_ABSORIGIN_FOLLOW, -1 ) } catch( eFxU ) {}
		}
		FS_ApplyGlowOnly( np )
		s_custom.studioProps.append( np )
		return np
	} catch( eRest ) {}
	return null
}

void function FS_DestroyPropAtStudioIdx( int idx )
{
	FS_StudioProp sp = s_custom.studioProps[ idx ]
	if( sp.isSolid ) s_custom.tallSafeCache.clear()
	for( int j = s_custom.builderPreviewIds.len() - 1; j >= 0; j-- )
		if( s_custom.builderPreviewIds[j] == sp.id ) s_custom.builderPreviewIds.remove( j )
	if( s_custom.builderPreviewId == sp.id )
		s_custom.builderPreviewId = ( s_custom.builderPreviewIds.len() > 0 ) ? s_custom.builderPreviewIds[ 0 ] : -1
	if( IsValid( sp.fx ) ) sp.fx.Destroy()
	if( IsValid( sp.prop ) )
	{
		file.playerSpawnedProps.fastremovebyvalue( sp.prop )
		sp.prop.Destroy()
	}
	s_custom.studioProps.remove( idx )
	if( s_custom.selectedStudioId == sp.id )
		s_custom.selectedStudioId = ( s_custom.studioProps.len() > 0 ) ? s_custom.studioProps[ s_custom.studioProps.len() - 1 ].id : -1
}

void function FS_ApplySnapshotStateToProp( FS_StudioProp s, FS_BuilderUndoEntry u )
{
	s.scale = u.scale
	s.skin = u.skin
	s.colorStr = u.colorStr
	s.hasGlow = u.hasGlow
	s.glowColor = u.glowColor
	s.glowMul = u.glowMul
	s.spinSpeed = u.spinSpeed
	s.spinAxis = u.spinAxis
	s.isSolid = u.isSolid
	s.alpha = u.alpha
	s.fxType = u.fxType
	s.groupName = u.groupName
	s.prop.SetOrigin( u.pos )
	s.prop.SetAngles( u.ang )
	FS_RespawnStudioProp( s )
}

void function FS_BuilderUndo( entity player )
{
	s_custom.builderMagnet = false
	s_custom.builderCarrySelected = false
	s_custom.builderLastUndoPropId = -1
	s_custom.builderLastUndoGroup = ""
	if( s_custom.builderFineTune )
	{
		s_custom.builderFineTune = false
		if( IsValid( player ) && IsAlive( player ) )
			player.SetPhysics( FS_GetState( player ).adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
	}

	int undoneCount = 0
	string lastTitle = ""
	bool revertedFirstProp = false

	while( s_custom.builderUndoStack.len() > 0 )
	{
		FS_BuilderUndoEntry u = s_custom.builderUndoStack.pop()
		bool didAction = false

		if( u.kind == "spawn" )
		{
			for( int i = s_custom.studioProps.len() - 1; i >= 0; i-- )
			{
				if( s_custom.studioProps[i].id == u.propId )
				{
					FS_BuilderUndoEntry redoE = FS_StudioSnapshot( s_custom.studioProps[i], "spawn" )
					redoE.batchId = u.batchId
					s_custom.builderRedoStack.append( redoE )
					while( s_custom.builderRedoStack.len() > 160 ) s_custom.builderRedoStack.remove( 0 )
					FS_DestroyPropAtStudioIdx( i )
					didAction = true
					lastTitle = format( "UNDO: Removed #%d", u.propId )
					break
				}
			}
		}
		else if( u.kind == "delete" )
		{
			FS_StudioProp ornull npOr = FS_RestorePropFromSnapshot( u )
			if( npOr != null )
			{
				FS_StudioProp np = expect FS_StudioProp( npOr )
				FS_BuilderUndoEntry redoE = FS_StudioSnapshot( np, "delete" )
				redoE.batchId = u.batchId
				s_custom.builderRedoStack.append( redoE )
				while( s_custom.builderRedoStack.len() > 160 ) s_custom.builderRedoStack.remove( 0 )
				s_custom.selectedStudioId = np.id
				didAction = true
				lastTitle = format( "UNDO: Restored #%d", np.id )
			}
		}
		else
		{
			for( int i = 0; i < s_custom.studioProps.len(); i++ )
			{
				FS_StudioProp s = s_custom.studioProps[i]
				if( s.id == u.propId && IsValid( s.prop ) )
				{
					FS_BuilderUndoEntry redoE = FS_StudioSnapshot( s, "state" )
					redoE.batchId = u.batchId
					s_custom.builderRedoStack.append( redoE )
					while( s_custom.builderRedoStack.len() > 160 ) s_custom.builderRedoStack.remove( 0 )
					FS_ApplySnapshotStateToProp( s, u )
					s_custom.selectedStudioId = s.id
					if( s.id == s_custom.builderTwoPtPropId ) revertedFirstProp = true
					didAction = true
					lastTitle = format( "UNDO: Reverted #%d", s.id )
					break
				}
			}
		}

		if( didAction )
		{
			undoneCount++
			if( u.batchId > 0 && s_custom.builderUndoStack.len() > 0 && s_custom.builderUndoStack[ s_custom.builderUndoStack.len() - 1 ].batchId == u.batchId )
				continue
			break
		}
	}

	if( undoneCount > 0 )
	{
		if( revertedFirstProp ) s_custom.builderTwoPtHasPlacedFirst = false
		if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" && FS_GetGroupProps( s_custom.builderSelectedGroup ).len() == 0 )
		{
			s_custom.builderGroupSelectMode = false
			s_custom.builderSelectedGroup = ""
		}
		FS_RefreshGroupSelectionVisuals()
		if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
		FS_WriteStudioExportFile()
		if( s_custom.builderTwoPtStep == 4 && s_custom.builderTwoPtAnchorHistory.len() > 0 )
		{
			s_custom.builderTwoPtRedoAnchors.append( s_custom.builderTwoPtW1 )
			s_custom.builderTwoPtW1 = s_custom.builderTwoPtAnchorHistory.pop()
			FS_ClearTwoPtOrbs()
			FS_SpawnTwoPtOrb( s_custom.builderTwoPtW1, "80 255 80" )
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, format( "UNDO CHAIN (%d item)", undoneCount ), "Ctrl+Shift+Z=Redo | LMB=Next | RMB=New Start" )
			return
		}
		string hudT = ( undoneCount > 1 ) ? format( "UNDO: Reverted %d items", undoneCount ) : lastTitle
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, hudT, format( "Undo=%d | Redo=%d (Ctrl+Shift+Z)", s_custom.builderUndoStack.len(), s_custom.builderRedoStack.len() ) )
		return
	}

	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, "UNDO", "Nothing left to undo" )
}

void function FS_BuilderRedo( entity player )
{
	s_custom.builderMagnet = false
	s_custom.builderCarrySelected = false
	s_custom.builderLastUndoPropId = -1
	s_custom.builderLastUndoGroup = ""
	if( s_custom.builderFineTune )
	{
		s_custom.builderFineTune = false
		if( IsValid( player ) && IsAlive( player ) )
			player.SetPhysics( FS_GetState( player ).adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
	}

	int redoneCount = 0
	string lastTitle = ""
	bool redoneFirstProp = false

	while( s_custom.builderRedoStack.len() > 0 )
	{
		FS_BuilderUndoEntry r = s_custom.builderRedoStack.pop()
		bool didAction = false

		if( r.kind == "spawn" )
		{
			FS_StudioProp ornull npOr = FS_RestorePropFromSnapshot( r )
			if( npOr != null )
			{
				FS_StudioProp np = expect FS_StudioProp( npOr )
				FS_PushBuilderUndoRaw( np, "spawn", r.batchId )
				s_custom.selectedStudioId = np.id
				didAction = true
				lastTitle = format( "REDO: Restored #%d", np.id )
			}
		}
		else if( r.kind == "delete" )
		{
			for( int i = s_custom.studioProps.len() - 1; i >= 0; i-- )
			{
				if( s_custom.studioProps[i].id == r.propId )
				{
					FS_PushBuilderUndoRaw( s_custom.studioProps[i], "delete", r.batchId )
					FS_DestroyPropAtStudioIdx( i )
					didAction = true
					lastTitle = format( "REDO: Removed #%d", r.propId )
					break
				}
			}
		}
		else
		{
			for( int i = 0; i < s_custom.studioProps.len(); i++ )
			{
				FS_StudioProp s = s_custom.studioProps[i]
				if( s.id == r.propId && IsValid( s.prop ) )
				{
					FS_PushBuilderUndoRaw( s, "state", r.batchId )
					FS_ApplySnapshotStateToProp( s, r )
					s_custom.selectedStudioId = s.id
					if( s.id == s_custom.builderTwoPtPropId ) redoneFirstProp = true
					didAction = true
					lastTitle = format( "REDO: Reapplied #%d", s.id )
					break
				}
			}
		}

		if( didAction )
		{
			redoneCount++
			if( r.batchId > 0 && s_custom.builderRedoStack.len() > 0 && s_custom.builderRedoStack[ s_custom.builderRedoStack.len() - 1 ].batchId == r.batchId )
				continue
			break
		}
	}

	if( redoneCount > 0 )
	{
		if( redoneFirstProp ) s_custom.builderTwoPtHasPlacedFirst = true
		FS_RefreshGroupSelectionVisuals()
		if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
		FS_WriteStudioExportFile()
		if( s_custom.builderTwoPtStep == 4 && s_custom.builderTwoPtRedoAnchors.len() > 0 )
		{
			s_custom.builderTwoPtAnchorHistory.append( s_custom.builderTwoPtW1 )
			s_custom.builderTwoPtW1 = s_custom.builderTwoPtRedoAnchors.pop()
			FS_ClearTwoPtOrbs()
			FS_SpawnTwoPtOrb( s_custom.builderTwoPtW1, "80 255 80" )
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, format( "REDO CHAIN (%d item)", redoneCount ), "Start anchor restored! LMB=Next | RMB=New Start" )
			return
		}
		string hudT = ( redoneCount > 1 ) ? format( "REDO: Reapplied %d items", redoneCount ) : lastTitle
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, hudT, format( "Undo=%d | Redo=%d", s_custom.builderUndoStack.len(), s_custom.builderRedoStack.len() ) )
		return
	}

	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, "REDO", "Nothing left to redo" )
}

entity function FS_StudioCreateEntity( string modelPath, vector pos, vector ang, float scale, int skin, string colorStr, bool isSolid, int alpha = 255, bool forceDynamic = false, bool useObb = false, bool useAllRealms = false, float spinSpeed = 0.0, bool hasGlow = false )
{
	asset mdlAsset = GetAssetFromString( modelPath )
	bool preOk = true
	try { PrecacheModel( mdlAsset ) } catch( ePre ) { preOk = false; printt( "[STUDIO PRECACHE ERR] " + ePre + " on " + modelPath ) }
	if( !preOk ) throw "PrecacheModel failed: " + modelPath
	bool lwOnly = FS_IsLightweightOnlyModel( modelPath )
	bool effSolid = lwOnly ? false : isSolid
	bool hasVisualCustom = ( fabs( scale - 1.0 ) >= 0.001 || colorStr != "255 255 255" || skin > 0 )
	bool needDyn = ( !lwOnly && ( forceDynamic || effSolid || alpha < 255 || hasVisualCustom ) )
	string entClass = needDyn ? "prop_dynamic" : "prop_dynamic_lightweight"
	// [PATCH P25 BEGIN]
	if( FS_PatchOn( 25 ) )
	{
		if( spinSpeed != 0.0 )
			entClass = ( !effSolid && alpha == 255 && !hasVisualCustom ) ? "script_mover_lightweight" : "script_mover"
		else if( !effSolid && !hasGlow && alpha == 255 && !forceDynamic && !hasVisualCustom )
			entClass = "prop_dynamic_lightweight"
	}
	// [PATCH P25 END]
	entity prop = CreateEntity( entClass )
	prop.SetValueForModelKey( mdlAsset )
	if( entClass == "script_mover_lightweight" || entClass == "script_mover" ) { try { prop.kv.SpawnAsPhysicsMover = 0 } catch( eSm ) {} }
	prop.kv.solid = effSolid ? SOLID_VPHYSICS : 0
	prop.kv.fadedist = ( FS_PatchOn( 25 ) && !effSolid && !hasGlow && alpha == 255 && spinSpeed == 0.0 && !forceDynamic ) ? ( ( scale < 0.5 ) ? 1400 : 2200 ) : 9000
	if( alpha < 255 )
	{
		prop.kv.rendermode = 4
		prop.kv.renderamt = alpha
	}
	else
	{
		prop.kv.rendermode = 0
		prop.kv.renderamt = 255
	}
	prop.kv.rendercolor = colorStr
	try { prop.kv.disableshadows = 1 } catch( eDs ) {}
	prop.SetOrigin( pos )
	prop.SetAngles( ang )
	DispatchSpawn( prop )
	if( !effSolid ) prop.NotSolid()
	else
	{
		prop.kv.CollisionGroup = TRACE_COLLISION_GROUP_PLAYER
		prop.kv.contents = CONTENTS_PLAYERCLIP | CONTENTS_BULLETCLIP | CONTENTS_MONSTERCLIP | CONTENTS_SOLID | CONTENTS_PHYSICSCLIP
		prop.AllowMantle()
	}
	prop.SetOrigin( pos )
	prop.SetAngles( ang )
	FS_ApplyBuilderRealms( prop, useAllRealms ? null : GetPlayerEntityByUID( OWNER_UID ) )
	if( scale != 1.0 ) prop.SetModelScale( scale )
	if( alpha < 255 ) { try { prop.kv.rendermode = 4; prop.kv.renderamt = alpha } catch( eRa ) {} }
	if( skin > 0 ) { try { prop.SetSkin( skin ) } catch( e ) {} }
	// [PATCH P02 BEGIN]
	if( !FS_PatchOn( 2 ) || !file.playerSpawnedProps.contains( prop ) )
		file.playerSpawnedProps.append( prop )
	// [PATCH P02 END]
	return prop
}

void function FS_ApplyGlowOnly( FS_StudioProp s )
{
	if( !IsValid( s.prop ) ) return
	if( s_custom.builderShowSolidDebug )
	{
		if( s.isSolid )
		{
			Highlight_SetNeutralHighlight( s.prop, "survival_item_common" )
			try { s.prop.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 0, <2.5, 0.15, 0.15> ) } catch( eDbg ) {}
			try { s.prop.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 1, <1.0, 0, 0> ) } catch( eDbg1 ) {}
			return
		}
		else if( !s.hasGlow )
		{
			try { Highlight_ClearNeutralHighlight( s.prop ) } catch( eDbg2 ) {}
			return
		}
	}
	if( s.hasGlow )
	{
		Highlight_SetNeutralHighlight( s.prop, "survival_item_common" )
		try { s.prop.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 0, s.glowColor * s.glowMul ) } catch( e ) {}
		try { s.prop.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 1, <1.0, 0, 0> ) } catch( eP ) {}
		return
	}
	string gn = ( s.groupName == "" ) ? "default" : s.groupName
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" && gn == s_custom.builderSelectedGroup && !FS_IsBuilderPreviewId( s.id ) )
	{
		Highlight_SetNeutralHighlight( s.prop, "survival_item_common" )
		try { s.prop.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 0, <0.18, 1.35, 1.35> ) } catch( eGs ) {}
		try { s.prop.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 1, <1.0, 0, 0> ) } catch( eGs1 ) {}
		return
	}
	try { Highlight_ClearNeutralHighlight( s.prop ) } catch( e2 ) {}
}

void function FS_RefreshBuilderDebugVisuals( entity owner )
{
	foreach( entity doEnt in s_custom.builderDebugOrbs ) { if( IsValid( doEnt ) ) try { doEnt.Destroy() } catch( eD ) {} }
	s_custom.builderDebugOrbs.clear()
	foreach( FS_StudioProp sp in s_custom.studioProps ) FS_ApplyGlowOnly( sp )
	if( !s_custom.builderShowSolidDebug ) return

	FS_StudioProp ornull targetOr = FS_GetSelectedStudioProp()
	if( targetOr == null ) return
	FS_StudioProp s = expect FS_StudioProp( targetOr )
	if( !IsValid( s.prop ) || !s.isSolid ) return
	try {
		vector bMin = s.prop.GetBoundingMins() * s.scale
		vector bMax = s.prop.GetBoundingMaxs() * s.scale
		if( LengthSqr( bMax - bMin ) < 1.0 ) return
		vector org = s.prop.GetOrigin()
		vector ang = s.prop.GetAngles()
		vector ax = AnglesToForward( ang )
		vector ay = -AnglesToRight( ang )
		vector az = AnglesToUp( ang )
		array<float> xs = [ bMin.x, bMax.x ]
		array<float> ys = [ bMin.y, bMax.y ]
		array<float> zs = [ bMin.z, bMax.z ]
		foreach( float cx in xs )
		{
			foreach( float cy in ys )
			{
				foreach( float cz in zs )
				{
					vector cPos = org + ax * cx + ay * cy + az * cz
					entity orb = FS_StudioCreateEntity( "mdl/fx/plasma_sphere_01.rmdl", cPos, <0,0,0>, 0.035, 0, "255 40 40", false, 255, true )
					file.playerSpawnedProps.fastremovebyvalue( orb )
					Highlight_SetNeutralHighlight( orb, "survival_item_common" )
					try { orb.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 0, <3.0, 0.2, 0.2> ) } catch( eOp ) {}
					s_custom.builderDebugOrbs.append( orb )
				}
			}
		}
	} catch( eBbx ) {}
}

void function FS_RespawnStudioProp( FS_StudioProp s )
{
	if( !IsValid( s.prop ) ) return
	if( s.isSolid ) s_custom.tallSafeCache.clear()
	vector pos = s.prop.GetOrigin()
	vector ang = s.prop.GetAngles()
	if( IsValid( s.fx ) ) s.fx.Destroy()
	s.fx = null
	file.playerSpawnedProps.fastremovebyvalue( s.prop )
	s.prop.Destroy()
	s.prop = FS_StudioCreateEntity( s.modelPath, pos, ang, s.scale, s.skin, s.colorStr, s.isSolid, s.alpha, true, false, s.allRealms, s.spinSpeed, s.hasGlow )
	if( s.fxType > 0 )
	{
		asset fxAsset = $"P_item_bluelion"
		if( s.fxType == 2 ) fxAsset = $"P_LL_med_drone_jet_ctr_loop"
		else if( s.fxType == 3 ) fxAsset = $"P_chamber_celebration"
		else if( s.fxType == 4 ) fxAsset = $"P_impact_shieldbreaker_sparks"
		try { s.fx = StartParticleEffectOnEntity_ReturnEntity( s.prop, GetParticleSystemIndex( fxAsset ), FX_PATTACH_ABSORIGIN_FOLLOW, -1 ) } catch( eFx ) {}
	}
	FS_ApplyGlowOnly( s )
}

void function FS_ApplyStudioAppearance( FS_StudioProp s )
{
	FS_ApplyGlowOnly( s )
}

bool function ClientCommand_StudioSpawn( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	string modelPath = FS_ResolveStudioModelPath( args[0] )
	float scale = ( args.len() > 1 ) ? clamp( args[1].tofloat(), 0.005, 1000.0 ) : 1.0
	vector pos = GetPlayerCrosshairOrigin( player ) + <0, 0, 10>
	vector ang = <0, player.GetAngles().y + 180.0, 0>

	try {
		entity prop = FS_StudioCreateEntity( modelPath, pos, ang, scale, 0, "255 255 255", false )
		FS_StudioProp sp
		sp.id = s_custom.nextStudioId++
		sp.modelPath = modelPath
		sp.prop = prop
		sp.scale = scale
		sp.groupName = s_custom.builderActiveGroup
		s_custom.studioProps.append( sp )
		s_custom.selectedStudioId = sp.id
		FS_BuilderHUD( player, format( "STUDIO #%d SPAWNED", sp.id ), format( "%s (scale %.2f)", modelPath, scale ) )
		FS_TTV_Notice( player, format( "[STUDIO #%d] Spawned %s", sp.id, modelPath ), true )
	} catch( e ) {
		FS_BuilderHUD( player, "STUDIO ERROR", "Failed to spawn: " + modelPath )
	}
	return true
}

bool function FS_IsBuilderPreviewId( int id )
{
	if( id == -1 ) return false
	if( id == s_custom.builderPreviewId ) return true
	for( int i = 0; i < s_custom.builderPreviewIds.len(); i++ )
	{
		if( s_custom.builderPreviewIds[i] == id ) return true
	}
	return false
}

void function FS_ClearOtherBuilderPreviews( int keepId )
{
	for( int i = s_custom.studioProps.len() - 1; i >= 0; i-- )
	{
		int pid = s_custom.studioProps[i].id
		if( pid == keepId ) continue
		if( FS_IsBuilderPreviewId( pid ) )
		{
			if( IsValid( s_custom.studioProps[i].fx ) ) s_custom.studioProps[i].fx.Destroy()
			if( IsValid( s_custom.studioProps[i].prop ) ) { file.playerSpawnedProps.fastremovebyvalue( s_custom.studioProps[i].prop ); s_custom.studioProps[i].prop.Destroy() }
			s_custom.studioProps.remove( i )
		}
	}
	s_custom.builderPreviewIds.clear()
	if( keepId != -1 )
	{
		s_custom.builderPreviewIds.append( keepId )
		s_custom.builderPreviewId = keepId
	}
	else
	{
		s_custom.builderPreviewId = -1
	}
}

void function FS_ClearBuilderPreviews()
{
	FS_ClearOtherBuilderPreviews( -1 )
	if( s_custom.selectedStudioId != -1 && FS_GetSelectedStudioProp() == null )
		s_custom.selectedStudioId = -1
}

FS_StudioProp ornull function FS_FindAimedStudioProp( entity player, bool previewsOnly, int skipCount = 0 )
{
	if( !IsValid( player ) || s_custom.studioProps.len() == 0 ) return null
	vector eye = player.EyePosition()
	vector fwd = AnglesToForward( player.EyeAngles() )
	FS_StudioProp ornull bestSp = null
	float bestScore = 9999999.0
	array<FS_StudioProp> cands = []
	array<float> scores = []

	foreach( FS_StudioProp sp in s_custom.studioProps )
	{
		if( !IsValid( sp.prop ) || sp.isHidden ) continue
		if( previewsOnly && !FS_IsBuilderPreviewId( sp.id ) ) continue

		vector ctr = sp.prop.GetWorldSpaceCenter()
		vector org = sp.prop.GetOrigin()
		if( LengthSqr( ctr - org ) > 4000000.0 ) ctr = org
		float alongC = DotProduct( ctr - eye, fwd )
		if( alongC <= 2.0 || alongC > 2200.0 ) continue

		vector bMin = < -12.0, -12.0, -12.0 >
		vector bMax = < 12.0, 12.0, 12.0 >
		try {
			vector m0 = sp.prop.GetBoundingMins() * sp.scale
			vector m1 = sp.prop.GetBoundingMaxs() * sp.scale
			if( LengthSqr( m1 - m0 ) > 1.0 ) { bMin = m0; bMax = m1 }
		} catch( eBb ) {}

		float hx = max( 8.0, fabs( bMax.x - bMin.x ) * 0.5 + 4.0 )
		float hy = max( 8.0, fabs( bMax.y - bMin.y ) * 0.5 + 4.0 )
		float hz = max( 8.0, fabs( bMax.z - bMin.z ) * 0.5 + 4.0 )

		vector rel = eye - ctr
		float tMin = 0.0
		float tMax = 2400.0
		bool hitBox = true

		if( fabs( fwd.x ) < 0.0001 ) { if( rel.x < -hx || rel.x > hx ) hitBox = false }
		else {
			float tx1 = ( -hx - rel.x ) / fwd.x; float tx2 = ( hx - rel.x ) / fwd.x
			if( tx1 > tx2 ) { float tmpx = tx1; tx1 = tx2; tx2 = tmpx }
			if( tx1 > tMin ) tMin = tx1; if( tx2 < tMax ) tMax = tx2; if( tMin > tMax ) hitBox = false
		}
		if( hitBox ) {
			if( fabs( fwd.y ) < 0.0001 ) { if( rel.y < -hy || rel.y > hy ) hitBox = false }
			else {
				float ty1 = ( -hy - rel.y ) / fwd.y; float ty2 = ( hy - rel.y ) / fwd.y
				if( ty1 > ty2 ) { float tmpy = ty1; ty1 = ty2; ty2 = tmpy }
				if( ty1 > tMin ) tMin = ty1; if( ty2 < tMax ) tMax = ty2; if( tMin > tMax ) hitBox = false
			}
		}
		if( hitBox ) {
			if( fabs( fwd.z ) < 0.0001 ) { if( rel.z < -hz || rel.z > hz ) hitBox = false }
			else {
				float tz1 = ( -hz - rel.z ) / fwd.z; float tz2 = ( hz - rel.z ) / fwd.z
				if( tz1 > tz2 ) { float tmpz = tz1; tz1 = tz2; tz2 = tmpz }
				if( tz1 > tMin ) tMin = tz1; if( tz2 < tMax ) tMax = tz2; if( tMin > tMax ) hitBox = false
			}
		}

		float perpC = Distance( eye + fwd * alongC, ctr )
		float angTan = perpC / max( 35.0, alongC )
		bool validAim = ( hitBox && tMax > 2.0 ) || ( angTan <= 0.14 && perpC <= 110.0 )
		if( !validAim ) continue

		float score = ( hitBox && tMax > 2.0 ) ? ( tMin + perpC * 0.15 ) : ( 1200.0 + angTan * 1400.0 + alongC * 0.15 )

		if( skipCount == 0 )
		{
			if( bestSp == null || score < bestScore ) { bestSp = sp; bestScore = score }
		}
		else
		{
			cands.append( sp )
			scores.append( score )
		}
	}

	if( skipCount == 0 ) return bestSp
	if( cands.len() == 0 ) return null
	for( int i = 0; i < cands.len() - 1; i++ )
	{
		int bestI = i
		for( int j = i + 1; j < cands.len(); j++ )
		{
			if( scores[ j ] < scores[ bestI ] ) bestI = j
		}
		if( bestI != i )
		{
			FS_StudioProp tmpP = cands[ i ]; cands[ i ] = cands[ bestI ]; cands[ bestI ] = tmpP
			float tmpS = scores[ i ]; scores[ i ] = scores[ bestI ]; scores[ bestI ] = tmpS
		}
	}
	int pickIdx = skipCount % cands.len()
	return cands[ pickIdx ]
}

bool function ClientCommand_StudioSelect( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( s_custom.studioProps.len() == 0 ) { FS_BuilderHUD( player, "STUDIO", "No placed props to select yet!" ); return true }
	if( args.len() > 0 )
	{
		int wantId = 0
		// [PATCH P29 BEGIN]
		if( FS_PatchOn( 29 ) )
		{
			try { wantId = args[0].tointeger() } catch( eArg ) { return true }
		}
		else
		{
			wantId = args[0].tointeger()
		}
		// [PATCH P29 END]
		foreach( FS_StudioProp sp in s_custom.studioProps )
		{
			if( sp.id == wantId && IsValid( sp.prop ) )
			{
				if( !FS_IsBuilderPreviewId( sp.id ) ) FS_ClearBuilderPreviews()
				s_custom.selectedStudioId = sp.id
				FS_BuilderHUD( player, format( "SELECTED #%d", sp.id ), sp.modelPath )
				return true
			}
		}
		return true
	}

	FS_StudioProp ornull aimedOr = FS_FindAimedStudioProp( player, false, s_custom.builderSelectSkip )
	if( aimedOr == null ) { FS_BuilderHUD( player, "STUDIO", "No placed props remaining!" ); return true }
	FS_StudioProp sel = expect FS_StudioProp( aimedOr )

	if( FS_IsBuilderPreviewId( sel.id ) )
	{
		if( s_custom.builderPreviewIds.len() > 1 )
		{
			FS_ClearOtherBuilderPreviews( sel.id )
			s_custom.selectedStudioId = sel.id
			s_custom.builderSelectSkip = 0
			s_custom.builderCarrySelected = false
			s_custom.builderMagnet = false
			Message( player, format( "PICKED #%d", sel.id ), sel.modelPath + " | R=Lock | LMB=FineTune | Wheel=Edit", 3 )
			FS_BuilderHUD( player, format( "PICKED #%d", sel.id ), sel.modelPath + format( " | Scale %.2fx", sel.scale ) )
			return true
		}
		FS_ClearBuilderPreviews()
		if( s_custom.studioProps.len() == 0 ) { FS_BuilderHUD( player, "STUDIO", "No placed props remaining!" ); return true }
		FS_StudioProp ornull lockedOr = FS_FindAimedStudioProp( player, false, s_custom.builderSelectSkip )
		if( lockedOr == null ) return true
		sel = expect FS_StudioProp( lockedOr )
	}
	else
	{
		FS_ClearBuilderPreviews()
	}

	s_custom.selectedStudioId = sel.id
	s_custom.builderSelectSkip = 0
	s_custom.builderCarrySelected = false
	s_custom.builderMagnet = false
	FS_BuilderHUD( player, format( "SELECTED #%d", sel.id ), sel.modelPath + format( " | Scale %.2fx | Solid:%s", sel.scale, sel.isSolid ? "ON" : "OFF" ) )
	return true
}

bool function ClientCommand_StudioMove( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() < 3 ) return false
	vector delta = <0, 0, 0>
	// [PATCH P29 BEGIN]
	if( FS_PatchOn( 29 ) )
	{
		try { delta = < args[0].tofloat(), args[1].tofloat(), args[2].tofloat() > } catch( eArg ) { return true }
	}
	else
	{
		delta = < args[0].tofloat(), args[1].tofloat(), args[2].tofloat() >
	}
	// [PATCH P29 END]
	s_custom.builderMagnet = false
	s_custom.builderCarrySelected = false
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		FS_ApplyGroupShift( player, s_custom.builderSelectedGroup, delta, false )
		return true
	}
	FS_StudioProp ornull sp = FS_GetSelectedStudioProp(); if( sp == null ) return true
	FS_StudioProp s = expect FS_StudioProp( sp )
	FS_PushBuilderUndo( s, "state", false )
	s.isBuiltin = false
	s.prop.SetOrigin( s.prop.GetOrigin() + delta )
	if( FS_PatchOn( 25 ) )
	{
		string sCls = ""
		if( IsValid( s.prop ) ) { try { sCls = s.prop.GetClassName() } catch( eSc ) {} }
		bool isMover = ( sCls == "script_mover" || sCls == "script_mover_lightweight" )
		if( ( s.spinSpeed != 0.0 && !isMover ) || ( s.spinSpeed == 0.0 && isMover ) || s.isSolid )
			FS_RespawnStudioProp( s )
	}
	else if( s.isSolid ) FS_RespawnStudioProp( s )
	if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
	return true
}

bool function ClientCommand_StudioNudge( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	float amt = 25.0
	// [PATCH P29 BEGIN]
	if( FS_PatchOn( 29 ) )
	{
		try { amt = ( args.len() > 1 ) ? args[1].tofloat() : 25.0 } catch( eArg ) { return true }
	}
	else
	{
		amt = ( args.len() > 1 ) ? args[1].tofloat() : 25.0
	}
	// [PATCH P29 END]
	s_custom.builderMagnet = false
	s_custom.builderCarrySelected = false
	vector yawAng = < 0, player.EyeAngles().y, 0 >
	vector delta = <0,0,0>
	switch( args[0].tolower() )
	{
		case "f": delta = AnglesToForward( yawAng ) * amt; break
		case "b": delta = AnglesToForward( yawAng ) * -amt; break
		case "r": delta = AnglesToRight( yawAng ) * amt; break
		case "l": delta = AnglesToRight( yawAng ) * -amt; break
		case "u": delta = <0, 0, amt>; break
		case "d": delta = <0, 0, -amt>; break
	}
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		FS_ApplyGroupShift( player, s_custom.builderSelectedGroup, delta, false )
		return true
	}
	FS_StudioProp ornull sp = FS_GetSelectedStudioProp(); if( sp == null ) return true
	FS_StudioProp s = expect FS_StudioProp( sp )
	FS_PushBuilderUndo( s, "state", false )
	s.isBuiltin = false
	s.prop.SetOrigin( s.prop.GetOrigin() + delta )
	if( FS_PatchOn( 25 ) )
	{
		string sCls = ""
		if( IsValid( s.prop ) ) { try { sCls = s.prop.GetClassName() } catch( eSc ) {} }
		bool isMover = ( sCls == "script_mover" || sCls == "script_mover_lightweight" )
		if( ( s.spinSpeed != 0.0 && !isMover ) || ( s.spinSpeed == 0.0 && isMover ) || s.isSolid )
			FS_RespawnStudioProp( s )
	}
	else if( s.isSolid ) FS_RespawnStudioProp( s )
	if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
	return true
}

bool function ClientCommand_StudioHere( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.builderMagnet = false
	s_custom.builderCarrySelected = false
	vector eye = player.EyePosition()
	vector fwd = AnglesToForward( player.EyeAngles() )

	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		array<FS_StudioProp> props = FS_GetGroupProps( s_custom.builderSelectedGroup )
		if( props.len() == 0 ) return true
		array<entity> ign = [ player ]
		foreach( FS_StudioProp gp in props ) ign.append( gp.prop )
		TraceResults trG = TraceLine( eye, eye + fwd * 4500.0, ign, TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
		if( trG.fraction < 1.0 )
		{
			vector anc = FS_GetGroupCentroid( props )
			FS_StudioProp ornull spSel = FS_GetSelectedStudioProp()
			if( spSel != null )
			{
				FS_StudioProp sObj = expect FS_StudioProp( spSel )
				string gn = ( sObj.groupName == "" ) ? "default" : sObj.groupName
				if( gn == s_custom.builderSelectedGroup && IsValid( sObj.prop ) ) anc = sObj.prop.GetOrigin()
			}
			vector targetPt = trG.endPos + trG.surfaceNormal * s_custom.builderWallPullback + <0, 0, s_custom.builderHeightOffset>
			FS_ApplyGroupShift( player, s_custom.builderSelectedGroup, targetPt - anc, false )
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, format( "FLUSHED GROUP [%s] (%d)", s_custom.builderSelectedGroup, props.len() ), "Moved to aimed surface | Ctrl+Z=Undo" )
		}
		return true
	}

	FS_StudioProp ornull sp = ( s_custom.builderPreviewIds.len() > 1 ) ? FS_FindAimedStudioProp( player, true, s_custom.builderSelectSkip ) : FS_GetSelectedStudioProp()
	if( sp == null ) sp = FS_GetSelectedStudioProp()
	if( sp == null ) return true
	FS_StudioProp s = expect FS_StudioProp( sp )
	FS_PushBuilderUndo( s, "state", false )
	s.isBuiltin = false
	if( s.isSolid ) s_custom.tallSafeCache.clear()
	TraceResults tr = TraceLine( eye, eye + fwd * 4500.0, [ player, s.prop ], TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
	if( tr.fraction < 1.0 )
	{
		bool manualMode = ( args.len() == 0 && player.IsInputCommandHeld( IN_OFFHAND4 ) )
		bool tiltMode = ( args.len() > 0 && args[0].tolower() == "align" ) || ( args.len() == 0 && player.IsInputCommandHeld( IN_SPEED ) )
		if( !manualMode )
		{
			vector useAng = tiltMode ? AnglesOnSurface( tr.surfaceNormal, fwd ) : s.prop.GetAngles()
			vector ax = AnglesToForward( useAng )
			vector ay = -AnglesToRight( useAng )
			vector az = AnglesToUp( useAng )
			vector bMin = s.prop.GetBoundingMins() * s.scale
			vector bMax = s.prop.GetBoundingMaxs() * s.scale
			float minProj = -16.0
			if( LengthSqr( bMax - bMin ) > 1.0 )
			{
				minProj = 999999.0
				foreach( float lx in [ bMin.x, bMax.x ] )
				foreach( float ly in [ bMin.y, bMax.y ] )
				foreach( float lz in [ bMin.z, bMax.z ] )
				{
					vector wc = ax * lx + ay * ly + az * lz
					float d = DotProduct( wc, tr.surfaceNormal )
					if( d < minProj ) minProj = d
				}
			}
			float pushDist = clamp( -minProj + 0.5, -500.0, 2000.0 )
			s.prop.SetOrigin( tr.endPos + tr.surfaceNormal * pushDist )
			if( tiltMode ) s.prop.SetAngles( useAng )
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, format( "%s #%d", tiltMode ? "SURFACE ALIGNED" : "FLUSHED", s.id ), format( "+%.1fu (%s)", pushDist, tiltMode ? "Shift+H=Tilted" : "H=KeepAng, Shift+H=Tilt" ) )
		}
		else
		{
			s.prop.SetOrigin( tr.endPos + tr.surfaceNormal * s_custom.builderWallPullback + <0, 0, s_custom.builderHeightOffset> )
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, format( "MOVED #%d", s.id ), format( "Pull=%.0fu H=%.0fu", s_custom.builderWallPullback, s_custom.builderHeightOffset ) )
		}
	}
	else
	{
		s.prop.SetOrigin( GetPlayerCrosshairOrigin( player ) + <0, 0, s_custom.builderHeightOffset> )
	}
	if( FS_PatchOn( 25 ) )
	{
		string sCls = ""
		if( IsValid( s.prop ) ) { try { sCls = s.prop.GetClassName() } catch( eSc ) {} }
		bool isMover = ( sCls == "script_mover" || sCls == "script_mover_lightweight" )
		if( ( s.spinSpeed != 0.0 && !isMover ) || ( s.spinSpeed == 0.0 && isMover ) || s.isSolid )
			FS_RespawnStudioProp( s )
	}
	else if( s.isSolid ) FS_RespawnStudioProp( s )
	if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
	return true
}

bool function ClientCommand_StudioRot( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	vector dAng = <0,0,0>
	// [PATCH P29 BEGIN]
	if( FS_PatchOn( 29 ) )
	{
		try
		{
			if( args.len() == 1 ) dAng = < 0.0, args[0].tofloat(), 0.0 >
			else
			{
				float roll = args.len() > 2 ? args[2].tofloat() : 0.0
				dAng = < args[0].tofloat(), args[1].tofloat(), roll >
			}
		} catch( eArg ) { return true }
	}
	else
	{
		if( args.len() == 1 ) dAng = < 0.0, args[0].tofloat(), 0.0 >
		else
		{
			float roll = args.len() > 2 ? args[2].tofloat() : 0.0
			dAng = < args[0].tofloat(), args[1].tofloat(), roll >
		}
	}
	// [PATCH P29 END]
	s_custom.builderMagnet = false
	s_custom.builderCarrySelected = false
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		vector rotD = dAng
		FS_ApplyGroupRotate( player, s_custom.builderSelectedGroup, rotD, false )
		return true
	}
	FS_StudioProp ornull sp = ( s_custom.builderPreviewIds.len() > 1 ) ? FS_FindAimedStudioProp( player, true ) : FS_GetSelectedStudioProp()
	if( sp == null ) sp = FS_GetSelectedStudioProp()
	if( sp == null ) return true
	FS_StudioProp s = expect FS_StudioProp( sp )
	FS_PushBuilderUndo( s, "state", false )
	s.isBuiltin = false
	if( args.len() == 1 ) s.prop.SetAngles( s.prop.GetAngles() + dAng )
	else s.prop.SetAngles( dAng )
	if( FS_PatchOn( 25 ) )
	{
		string sCls = ""
		if( IsValid( s.prop ) ) { try { sCls = s.prop.GetClassName() } catch( eSc ) {} }
		bool isMover = ( sCls == "script_mover" || sCls == "script_mover_lightweight" )
		if( ( s.spinSpeed != 0.0 && !isMover ) || ( s.spinSpeed == 0.0 && isMover ) || s.isSolid )
			FS_RespawnStudioProp( s )
	}
	else if( s.isSolid ) FS_RespawnStudioProp( s )
	if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
	return true
}

bool function ClientCommand_StudioScale( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	float scVal = 1.0
	// [PATCH P29 BEGIN]
	if( FS_PatchOn( 29 ) )
	{
		try { scVal = args[0].tofloat() } catch( eArg ) { return true }
	}
	else
	{
		scVal = args[0].tofloat()
	}
	// [PATCH P29 END]
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		FS_ApplyGroupScale( player, s_custom.builderSelectedGroup, scVal, false, false )
		return true
	}
	FS_StudioProp ornull sp = FS_GetSelectedStudioProp(); if( sp == null ) return true
	FS_StudioProp s = expect FS_StudioProp( sp )
	FS_PushBuilderUndo( s, "state", false )
	s.isBuiltin = false
	s.scale = clamp( scVal, 0.005, 1000.0 )
	FS_RespawnStudioProp( s )
	if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, "SCALE", format( "#%d -> %.3fx", s.id, s.scale ) )
	return true
}

bool function ClientCommand_StudioColor( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() < 3 ) return false
	int rc = 0; int gc = 0; int bc = 0
	vector gCol = <0,0,0>
	// [PATCH P29 BEGIN]
	if( FS_PatchOn( 29 ) )
	{
		try
		{
			rc = clamp( args[0].tointeger(), 0, 255 ).tointeger()
			gc = clamp( args[1].tointeger(), 0, 255 ).tointeger()
			bc = clamp( args[2].tointeger(), 0, 255 ).tointeger()
			gCol = < args[0].tofloat() / 255.0, args[1].tofloat() / 255.0, args[2].tofloat() / 255.0 >
		} catch( eArg ) { return true }
	}
	else
	{
		rc = clamp( args[0].tointeger(), 0, 255 ).tointeger()
		gc = clamp( args[1].tointeger(), 0, 255 ).tointeger()
		bc = clamp( args[2].tointeger(), 0, 255 ).tointeger()
		gCol = < args[0].tofloat() / 255.0, args[1].tofloat() / 255.0, args[2].tofloat() / 255.0 >
	}
	// [PATCH P29 END]
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		FS_ApplyGroupColor( player, s_custom.builderSelectedGroup, rc, gc, bc )
		return true
	}
	FS_StudioProp ornull sp = FS_GetSelectedStudioProp(); if( sp == null ) return true
	FS_StudioProp s = expect FS_StudioProp( sp )
	FS_PushBuilderUndo( s, "state", false )
	s.isBuiltin = false
	s.colorStr = format( "%s %s %s", args[0], args[1], args[2] )
	s.glowColor = gCol
	FS_RespawnStudioProp( s )
	return true
}

bool function ClientCommand_StudioGlow( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		array<string> gArgs = [ s_custom.builderSelectedGroup ]
		gArgs.extend( args )
		return ClientCommand_BuilderGroupGlow( player, gArgs )
	}
	FS_StudioProp ornull sp = FS_GetSelectedStudioProp(); if( sp == null ) return true
	FS_StudioProp s = expect FS_StudioProp( sp )
	FS_PushBuilderUndo( s, "state", false )
	s.isBuiltin = false
	if( args[0].tolower() == "off" || args[0] == "0" )
	{
		s.hasGlow = false; s.glowMul = 0.0; FS_RespawnStudioProp( s ); return true
	}
	if( args.len() >= 3 )
	{
		vector gCol = <0,0,0>
		// [PATCH P29 BEGIN]
		if( FS_PatchOn( 29 ) )
		{
			try { gCol = < args[0].tofloat(), args[1].tofloat(), args[2].tofloat() > } catch( eArg ) { return true }
		}
		else
		{
			gCol = < args[0].tofloat(), args[1].tofloat(), args[2].tofloat() >
		}
		// [PATCH P29 END]
		s.hasGlow = true
		s.glowColor = gCol
		s.glowMul = 1.0
		FS_RespawnStudioProp( s )
	}
	return true
}

bool function ClientCommand_StudioSkin( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		array<FS_StudioProp> props = FS_GetGroupProps( s_custom.builderSelectedGroup )
		if( props.len() == 0 ) return true
		FS_PushGroupUndo( props, false, "" )
		int maxSkins = 1
		try { maxSkins = props[0].prop.GetSkinCount() } catch( eSc0 ) { maxSkins = 1 }
		if( maxSkins < 1 ) maxSkins = 1
		int skinArg = 0
		if( args.len() > 0 )
		{
			// [PATCH P29 BEGIN]
			if( FS_PatchOn( 29 ) )
			{
				try { skinArg = args[0].tointeger() } catch( eArg ) { return true }
			}
			else
			{
				skinArg = args[0].tointeger()
			}
			// [PATCH P29 END]
		}
		int nextSkin = ( args.len() > 0 ) ? ( ( ( skinArg % maxSkins ) + maxSkins ) % maxSkins ) : ( ( props[0].skin + 1 ) % maxSkins )
		foreach( FS_StudioProp gs in props )
		{
			gs.isBuiltin = false
			gs.skin = nextSkin
			try { gs.prop.SetSkin( nextSkin ) } catch( eSkG ) {}
		}
		FS_WriteStudioExportFile()
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "GROUP [%s] SKIN", s_custom.builderSelectedGroup ), format( "Skin %d / %d (%d props)", nextSkin + 1, maxSkins, props.len() ) )
		return true
	}
	FS_StudioProp ornull sp = FS_GetSelectedStudioProp(); if( sp == null ) return true
	FS_StudioProp s = expect FS_StudioProp( sp )
	FS_PushBuilderUndo( s, "state", false )
	s.isBuiltin = false
	int maxSkins = 1
	try { maxSkins = s.prop.GetSkinCount() } catch( eSc ) { maxSkins = 1 }
	if( maxSkins < 1 ) maxSkins = 1
	if( args.len() > 0 )
	{
		int skinArg = 0
		// [PATCH P29 BEGIN]
		if( FS_PatchOn( 29 ) )
		{
			try { skinArg = args[0].tointeger() } catch( eArg ) { return true }
		}
		else
		{
			skinArg = args[0].tointeger()
		}
		// [PATCH P29 END]
		s.skin = ( ( skinArg % maxSkins ) + maxSkins ) % maxSkins
	}
	else
		s.skin = ( s.skin + 1 ) % maxSkins
	try { s.prop.SetSkin( s.skin ) } catch( e ) {}
	try {
		if( s.prop.GetSkin() != s.skin )
		{
			s.skin = 0
			s.prop.SetSkin( 0 )
		}
	} catch( eGs ) {}
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, "STUDIO SKIN", format( "#%d Skin %d / %d", s.id, s.skin + 1, maxSkins ) )
	return true
}

string function FS_SpinAxisName( int ax )
{
	if( ax == 1 ) return "PITCH"
	if( ax == 2 ) return "ROLL"
	return "YAW"
}

bool function ClientCommand_StudioSpin( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		array<FS_StudioProp> props = FS_GetGroupProps( s_custom.builderSelectedGroup )
		if( props.len() == 0 ) return true
		FS_PushGroupUndo( props, false, "" )
		FS_StudioProp ref = props[0]
		float newSpeed = ref.spinSpeed
		int newAxis = ref.spinAxis
		if( args.len() > 0 )
		{
			string a0 = args[0].tolower()
			if( a0 == "axis" ) { newAxis = ( ref.spinAxis + 1 ) % 3; if( newSpeed == 0.0 ) newSpeed = 1.0 }
			else if( a0 == "rev" || a0 == "reverse" ) newSpeed = -ref.spinSpeed
			else
			{
				// [PATCH P29 BEGIN]
				if( FS_PatchOn( 29 ) )
				{
					try { newSpeed = args[0].tofloat() } catch( eArg ) { return true }
				}
				else
				{
					newSpeed = args[0].tofloat()
				}
				// [PATCH P29 END]
			}
		}
		else if( player.IsInputCommandHeld( IN_OFFHAND4 ) )
		{
			newSpeed = ( ref.spinSpeed == 0.0 ) ? -1.0 : -ref.spinSpeed
		}
		else
		{
			const array<float> SPIN_PRESETS_G = [ 0.0, 0.3, 1.0, 2.5, 6.0, 14.0, -0.3, -1.0, -2.5, -6.0, -14.0 ]
			int idx = 0; float bestD = 999.0
			for( int i = 0; i < SPIN_PRESETS_G.len(); i++ ) { float d = fabs( ref.spinSpeed - SPIN_PRESETS_G[i] ); if( d < bestD ) { bestD = d; idx = i } }
			newSpeed = SPIN_PRESETS_G[ ( idx + 1 ) % SPIN_PRESETS_G.len() ]
		}
		foreach( FS_StudioProp gs in props )
		{
			gs.isBuiltin = false
			gs.spinSpeed = newSpeed
			gs.spinAxis = newAxis
			if( FS_PatchOn( 25 ) )
			{
				string gCls = ""
				if( IsValid( gs.prop ) ) { try { gCls = gs.prop.GetClassName() } catch( eGc ) {} }
				bool isMover = ( gCls == "script_mover" || gCls == "script_mover_lightweight" )
				if( ( newSpeed != 0.0 && !isMover ) || ( newSpeed == 0.0 && isMover ) || gs.isSolid )
					FS_RespawnStudioProp( gs )
			}
			else if( gs.isSolid ) FS_RespawnStudioProp( gs )
		}
		FS_WriteStudioExportFile()
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "GROUP [%s] SPIN [%s]", s_custom.builderSelectedGroup, FS_SpinAxisName( newAxis ) ), format( "Speed %.1f (%d props)", newSpeed, props.len() ) )
		return true
	}

	FS_StudioProp ornull sp = ( s_custom.builderPreviewIds.len() > 1 ) ? FS_FindAimedStudioProp( player, true ) : FS_GetSelectedStudioProp()
	if( sp == null ) sp = FS_GetSelectedStudioProp()
	if( sp == null ) return true
	FS_StudioProp s = expect FS_StudioProp( sp )
	FS_PushBuilderUndo( s, "state", false )
	s.isBuiltin = false
	if( args.len() > 0 )
	{
		string a0 = args[0].tolower()
		if( a0 == "axis" )
		{
			s.spinAxis = ( s.spinAxis + 1 ) % 3
			if( s.spinSpeed == 0.0 ) s.spinSpeed = 1.0
		}
		else if( a0 == "rev" || a0 == "reverse" )
		{
			s.spinSpeed = -s.spinSpeed
		}
		else
		{
			// [PATCH P29 BEGIN]
			if( FS_PatchOn( 29 ) )
			{
				try { s.spinSpeed = args[0].tofloat() } catch( eArg ) { return true }
			}
			else
			{
				s.spinSpeed = args[0].tofloat()
			}
			// [PATCH P29 END]
			if( args.len() > 1 )
			{
				string axArg = args[1].tolower()
				if( axArg == "pitch" || axArg == "1" ) s.spinAxis = 1
				else if( axArg == "roll" || axArg == "2" ) s.spinAxis = 2
				else s.spinAxis = 0
			}
		}
	}
	else if( player.IsInputCommandHeld( IN_OFFHAND4 ) )
	{
		s.spinSpeed = ( s.spinSpeed == 0.0 ) ? -1.0 : -s.spinSpeed
	}
	else
	{
		const array<float> SPIN_PRESETS = [ 0.0, 0.3, 1.0, 2.5, 6.0, 14.0, -0.3, -1.0, -2.5, -6.0, -14.0 ]
		int idx = 0
		float bestD = 999.0
		for( int i = 0; i < SPIN_PRESETS.len(); i++ )
		{
			float d = fabs( s.spinSpeed - SPIN_PRESETS[i] )
			if( d < bestD ) { bestD = d; idx = i }
		}
		s.spinSpeed = SPIN_PRESETS[ ( idx + 1 ) % SPIN_PRESETS.len() ]
	}
	if( FS_PatchOn( 25 ) )
	{
		string sCls = ""
		if( IsValid( s.prop ) ) { try { sCls = s.prop.GetClassName() } catch( eSc ) {} }
		bool isMover = ( sCls == "script_mover" || sCls == "script_mover_lightweight" )
		if( ( s.spinSpeed != 0.0 && !isMover ) || ( s.spinSpeed == 0.0 && isMover ) || s.isSolid )
			FS_RespawnStudioProp( s )
	}
	else if( s.isSolid ) FS_RespawnStudioProp( s )
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, format( "SPIN [%s]", FS_SpinAxisName( s.spinAxis ) ), format( "#%d Speed = %.1f (M=Speed, LALT+M=FlipDir, '=Axis)", s.id, s.spinSpeed ) )
	return true
}

bool function ClientCommand_StudioSolid( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		array<FS_StudioProp> props = FS_GetGroupProps( s_custom.builderSelectedGroup )
		if( props.len() == 0 ) return true
		FS_PushGroupUndo( props, false, "" )
		bool wantSolid = ( args.len() > 0 ) ? ( args[0] != "0" ) : !props[0].isSolid
		foreach( FS_StudioProp gs in props )
		{
			gs.isBuiltin = false
			gs.isSolid = FS_IsLightweightOnlyModel( gs.modelPath ) ? false : wantSolid
			FS_RespawnStudioProp( gs )
		}
		s_custom.tallSafeCache.clear()
		if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
		FS_WriteStudioExportFile()
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "GROUP [%s] COLLISION", s_custom.builderSelectedGroup ), format( "Solid = %s (%d props)", wantSolid ? "ON" : "OFF", props.len() ) )
		return true
	}

	FS_StudioProp ornull sp = ( s_custom.builderPreviewIds.len() > 1 ) ? FS_FindAimedStudioProp( player, true, s_custom.builderSelectSkip ) : FS_GetSelectedStudioProp()
	if( sp == null ) sp = FS_GetSelectedStudioProp()
	if( sp == null ) return true
	FS_StudioProp s = expect FS_StudioProp( sp )
	if( FS_IsLightweightOnlyModel( s.modelPath ) )
	{
		s.isSolid = false
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, "COLLISION", format( "#%d Solid = OFF (Lightweight-only model)", s.id ) )
		return true
	}
	FS_PushBuilderUndo( s, "state", false )
	s.isBuiltin = false
	s.isSolid = ( args.len() > 0 ) ? ( args[0] != "0" ) : !s.isSolid
	s_custom.tallSafeCache.clear()
	FS_RespawnStudioProp( s )
	if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, "COLLISION", format( "#%d Solid = %s", s.id, s.isSolid ? "ON (VPhysics)" : "OFF (No Hitbox)" ) )
	return true
}

bool function ClientCommand_StudioFX( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	string q = args[0].tolower()
	int wantFx = 1
	if( q == "off" || q == "0" ) wantFx = 0
	else if( q == "2" || q == "heal" ) wantFx = 2
	else if( q == "3" || q == "party" ) wantFx = 3
	else if( q == "4" || q == "sparks" ) wantFx = 4

	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		array<FS_StudioProp> props = FS_GetGroupProps( s_custom.builderSelectedGroup )
		if( props.len() == 0 ) return true
		FS_PushGroupUndo( props, false, "" )
		int nextG = ( args.len() > 0 && ( q == "off" || q == "0" || q == "1" || q == "2" || q == "3" || q == "4" || q == "heal" || q == "party" || q == "sparks" ) ) ? wantFx : ( ( props[0].fxType + 1 ) % 5 )
		foreach( FS_StudioProp gs in props )
		{
			gs.isBuiltin = false
			gs.fxType = nextG
			FS_RespawnStudioProp( gs )
		}
		FS_WriteStudioExportFile()
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "GROUP [%s] FX", s_custom.builderSelectedGroup ), format( "FX = %d (%d props)", nextG, props.len() ) )
		return true
	}

	FS_StudioProp ornull sp = FS_GetSelectedStudioProp(); if( sp == null ) return true
	FS_StudioProp s = expect FS_StudioProp( sp )
	FS_PushBuilderUndo( s, "state", false )
	s.isBuiltin = false
	if( IsValid( s.fx ) ) s.fx.Destroy()
	s.fx = null; s.fxType = 0
	if( wantFx == 0 ) { s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "FX", "OFF" ); return true }
	asset fxAsset = $"P_item_bluelion"
	s.fxType = wantFx
	if( wantFx == 2 ) fxAsset = $"P_LL_med_drone_jet_ctr_loop"
	else if( wantFx == 3 ) fxAsset = $"P_chamber_celebration"
	else if( wantFx == 4 ) fxAsset = $"P_impact_shieldbreaker_sparks"
	try {
		entity fx = StartParticleEffectOnEntity_ReturnEntity( s.prop, GetParticleSystemIndex( fxAsset ), FX_PATTACH_ABSORIGIN_FOLLOW, -1 )
		s.fx = fx
	} catch( e ) {}
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, "FX", format( "#%d FX = %d", s.id, s.fxType ) )
	return true
}

FS_StudioProp function FS_CloneStudioPropInternal( FS_StudioProp src, vector spawnPos )
{
	bool needDyn = ( src.isSolid || src.alpha < 255 || src.spinSpeed != 0.0 || src.hasGlow || src.colorStr != "255 255 255" || src.scale != 1.0 || src.skin > 0 )
	entity dupEnt = FS_StudioCreateEntity( src.modelPath, spawnPos, src.prop.GetAngles(), src.scale, src.skin, src.colorStr, src.isSolid, src.alpha, needDyn, ( src.spinSpeed != 0.0 ), src.allRealms, src.spinSpeed, src.hasGlow )
	FS_StudioProp np
	np.id = s_custom.nextStudioId++
	np.modelPath = src.modelPath
	np.prop = dupEnt
	np.scale = src.scale; np.skin = src.skin; np.colorStr = src.colorStr; np.isSolid = src.isSolid
	np.spinSpeed = src.spinSpeed; np.spinAxis = src.spinAxis; np.alpha = src.alpha; np.hasGlow = src.hasGlow
	np.glowColor = src.glowColor; np.glowMul = src.glowMul; np.fxType = src.fxType
	np.groupName = s_custom.builderActiveGroup
	if( np.fxType > 0 )
	{
		asset fxAsset = $"P_item_bluelion"
		if( np.fxType == 2 ) fxAsset = $"P_LL_med_drone_jet_ctr_loop"
		else if( np.fxType == 3 ) fxAsset = $"P_chamber_celebration"
		else if( np.fxType == 4 ) fxAsset = $"P_impact_shieldbreaker_sparks"
		try { np.fx = StartParticleEffectOnEntity_ReturnEntity( np.prop, GetParticleSystemIndex( fxAsset ), FX_PATTACH_ABSORIGIN_FOLLOW, -1 ) } catch( eFx ) {}
	}
	FS_ApplyGlowOnly( np )
	s_custom.studioProps.append( np )
	return np
}

bool function ClientCommand_StudioDup( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	FS_StudioProp ornull sp = ( s_custom.builderPreviewIds.len() > 1 ) ? FS_FindAimedStudioProp( player, true, s_custom.builderSelectSkip ) : FS_GetSelectedStudioProp()
	if( sp == null ) sp = FS_GetSelectedStudioProp()
	if( sp == null ) return true
	FS_StudioProp src = expect FS_StudioProp( sp )
	FS_ClearBuilderPreviews()
	FS_StudioProp np = FS_CloneStudioPropInternal( src, src.prop.GetOrigin() + <24, 0, 0> )
	FS_PushBuilderSpawnUndo( np )
	s_custom.selectedStudioId = np.id
	s_custom.builderSelectSkip = 0
	s_custom.builderCarrySelected = true
	s_custom.builderMagnet = true
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, "DUPLICATED (Y=Drop)", format( "#%d -> #%d [grp:%s]", src.id, np.id, np.groupName ) )
	return true
}

bool function ClientCommand_StudioDel( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		string delGrp = s_custom.builderSelectedGroup
		ClientCommand_BuilderGroupDel( player, [ delGrp ] )
		s_custom.builderGroupSelectMode = false
		s_custom.builderSelectedGroup = ""
		s_custom.builderMagnet = false
		s_custom.builderCarrySelected = false
		if( s_custom.builderFineTune )
		{
			s_custom.builderFineTune = false
			if( IsAlive( player ) ) player.SetPhysics( FS_GetState( player ).adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
		}
		return true
	}
	int targetId = s_custom.selectedStudioId
	if( s_custom.builderPreviewIds.len() > 1 )
	{
		FS_StudioProp ornull aimedOr = FS_FindAimedStudioProp( player, true, s_custom.builderSelectSkip )
		if( aimedOr != null )
		{
			FS_StudioProp aimedSp = expect FS_StudioProp( aimedOr )
			targetId = aimedSp.id
		}
	}
	for( int i = s_custom.studioProps.len() - 1; i >= 0; i-- )
	{
		if( s_custom.studioProps[i].id == targetId )
		{
			FS_PushBuilderUndo( s_custom.studioProps[i], "delete", false )
			FS_DestroyPropAtStudioIdx( i )
			s_custom.builderSelectSkip = 0
			s_custom.selectedStudioId = ( s_custom.builderPreviewIds.len() > 0 ) ? s_custom.builderPreviewIds[ 0 ] : -1
			s_custom.builderMagnet = false
			s_custom.builderCarrySelected = false
			if( s_custom.builderFineTune )
			{
				s_custom.builderFineTune = false
				if( IsAlive( player ) ) player.SetPhysics( FS_GetState( player ).adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
			}
			FS_WriteStudioExportFile()
			Message( player, "STUDIO", "Deleted prop (Ctrl+Z = Undo | Ctrl+Shift+Z = Redo)", 2 )
			return true
		}
	}
	return true
}

bool function ClientCommand_StudioClear( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; FS_ClearStudioProps(); Message( player, "STUDIO", "All studio props cleared.", 3 ); return true }

bool function ClientCommand_StudioList( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	printt( "=== STUDIO PROPS ===" )
	foreach( FS_StudioProp sp in s_custom.studioProps )
		if( IsValid( sp.prop ) ) printt( format( "#%d | %s | pos %s | scale %.2f", sp.id, sp.modelPath, VectorToString( sp.prop.GetOrigin() ), sp.scale ) )
	Message( player, "STUDIO LIST", format( "%d props printed to console (~)", s_custom.studioProps.len() ), 3 ); return true
}

int function FS_WriteStudioExportFile()
{
	DevTextBufferClear()
	DevTextBufferWrite( "// STUDIO EXPORT (Grouped - Paste into _gamemode_fsdm.nut)\n" )
	array<string> grpOrder = []
	foreach( FS_StudioProp sp in s_custom.studioProps )
	{
		if( !IsValid( sp.prop ) || FS_IsBuilderPreviewId( sp.id ) ) continue
		string g = ( sp.groupName == "" ) ? "default" : sp.groupName
		bool seen = false
		foreach( string eg in grpOrder ) { if( eg == g ) { seen = true; break } }
		if( !seen ) grpOrder.append( g )
	}
	int cnt = 0
	foreach( string gName in grpOrder )
	{
		DevTextBufferWrite( format( "\n// === GROUP: %s ===\n", gName ) )
		foreach( FS_StudioProp sp in s_custom.studioProps )
		{
			if( !IsValid( sp.prop ) || FS_IsBuilderPreviewId( sp.id ) ) continue
			string g = ( sp.groupName == "" ) ? "default" : sp.groupName
			if( g != gName ) continue
			vector o = sp.prop.GetOrigin(); vector a = sp.prop.GetAngles()
			string line = ""
			if( sp.hasGlow )
			{
				line = format( "FS_SpawnPermanentProp( $\"%s\", <%.1f, %.1f, %.1f>, <%.1f, %.1f, %.1f>, %.3f, %d, \"%s\", %s, %.1f, %d, %d, true, <%.2f, %.2f, %.2f>, %.1f, %d ) // grp:%s",
					sp.modelPath, o.x, o.y, o.z, a.x, a.y, a.z, sp.scale, sp.skin, sp.colorStr, sp.isSolid ? "true" : "false", sp.spinSpeed, sp.fxType, sp.alpha, sp.glowColor.x, sp.glowColor.y, sp.glowColor.z, sp.glowMul, sp.spinAxis, gName )
			}
			else
			{
				line = format( "FS_SpawnPermanentProp( $\"%s\", <%.1f, %.1f, %.1f>, <%.1f, %.1f, %.1f>, %.3f, %d, \"%s\", %s, %.1f, %d, %d, false, <1.0, 1.0, 1.0>, 1.0, %d ) // grp:%s",
					sp.modelPath, o.x, o.y, o.z, a.x, a.y, a.z, sp.scale, sp.skin, sp.colorStr, sp.isSolid ? "true" : "false", sp.spinSpeed, sp.fxType, sp.alpha, sp.spinAxis, gName )
			}
			DevTextBufferWrite( line + "\n" )
			cnt++
		}
	}
	DevTextBufferDumpToFile( "scripts/vscripts/studio_export.txt" )
	return cnt
}

bool function ClientCommand_StudioExport( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	int cnt = FS_WriteStudioExportFile()
	FS_TTV_Notice( player, format( "[STUDIO] Saved %d props to scripts/vscripts/studio_export.txt", cnt ), true )
	Message( player, "STUDIO EXPORTED", format( "Saved %d props to studio_export.txt!", cnt ), 4 )
	return true
}

bool function ClientCommand_StudioSaveFile( entity player, array<string> args )
{
	return ClientCommand_StudioExport( player, args )
}

struct FS_BuilderCat
{
	string name
	array<asset> models
}

array<FS_BuilderCat> function FS_BuilderCat_Favorites()
{
	FS_BuilderCat f0
	f0.name = "FAV: TRAINS & STATION"
	f0.models = [
		$"mdl/desertlands/desertlands_plantroom_floor_piece_01.rmdl",
		$"mdl/desertlands/desertlands_train_flatbed_01.rmdl",
		$"mdl/desertlands/desertlands_train_front_01.rmdl",
		$"mdl/desertlands/desertlands_train_passenger_cab_01.rmdl",
		$"mdl/desertlands/desertlands_train_passenger_cab_02.rmdl",
		$"mdl/desertlands/desertlands_train_station_interior_light_01.rmdl",
		$"mdl/desertlands/desertlands_train_station_interior_light_02.rmdl",
		$"mdl/desertlands/desertlands_train_station_interior_light_03.rmdl",
		$"mdl/desertlands/desertlands_train_station_interior_light_04.rmdl",
		$"mdl/desertlands/desertlands_trainyard_sign_01.rmdl"
	]

	FS_BuilderCat f1
	f1.name = "FAV: PLANTS & GRASS"
	f1.models = [
		$"mdl/foliage/brute_ivy_01.rmdl",
		$"mdl/foliage/grass_burnt_long_02.rmdl",
		$"mdl/foliage/grass_burnt_long_03.rmdl",
		$"mdl/foliage/grass_burnt_yellow_03.rmdl",
		$"mdl/foliage/grass_icelandic_01.rmdl",
		$"mdl/foliage/grass_icelandic_02.rmdl",
		$"mdl/foliage/grass_icelandic_03.rmdl",
		$"mdl/foliage/grass_icelandic_04.rmdl",
		$"mdl/foliage/grass_luscious_clump_02_flower.rmdl",
		$"mdl/foliage/ground_plant_beacon_01.rmdl",
		$"mdl/foliage/ground_plant_beacon_03.rmdl",
		$"mdl/foliage/ground_plant_desertlands_01.rmdl",
		$"mdl/foliage/ground_plant_desertlands_01_group_01.rmdl",
		$"mdl/foliage/ground_plant_large.rmdl",
		$"mdl/foliage/ground_plant_large_moss_yellow_vert_color.rmdl",
		$"mdl/foliage/holy_e_ear_plant.rmdl",
		$"mdl/foliage/icelandic_ground_plant_01.rmdl",
		$"mdl/foliage/icelandic_ground_plant_02.rmdl",
		$"mdl/foliage/icelandic_ground_plant_03.rmdl",
		$"mdl/foliage/icelandic_moss_grass_01.rmdl",
		$"mdl/foliage/icelandic_moss_grass_02.rmdl",
		$"mdl/foliage/ivy_green_large_hanging_02.rmdl"
	]

	FS_BuilderCat f2
	f2.name = "FAV: BOXES & SHOP"
	f2.models = [
		$"mdl/commercial/wall_mounted_fan.rmdl",
		$"mdl/containers/box_med_cardboard_01.rmdl",
		$"mdl/containers/box_med_cardboard_02.rmdl",
		$"mdl/containers/box_med_cardboard_03.rmdl",
		$"mdl/containers/box_mini_cardboard.rmdl",
		$"mdl/containers/box_shrinkwrapped.rmdl"
	]

	return [ f0, f1, f2 ]
}

array<FS_BuilderCat> function FS_GetBuilderCategories()
{
	FS_BuilderCat c0
	c0.name = "HOLIDAY"
	c0.models = [
		$"mdl/foliage/desertlands_holiday_tree_01.rmdl",
		$"mdl/foliage/desertlands_holiday_tree_skirt_01.rmdl",
		$"mdl/foliage/desertlands_holiday_garland_01.rmdl",
		$"mdl/foliage/desertlands_holiday_lights_01.rmdl",
		$"mdl/foliage/desertlands_holiday_lights_02.rmdl",
		$"mdl/foliage/desertlands_holiday_wreath_01.rmdl",
		$"mdl/foliage/desertlands_holiday_ribbon_01.rmdl",
		$"mdl/foliage/desertlands_holiday_snowflake_01.rmdl",
		$"mdl/foliage/desertlands_holiday_snowflake_02.rmdl"
	]

	FS_BuilderCat c1
	c1.name = "LIGHTS & LAMPS"
	c1.models = [
		$"mdl/fixtures/stasis_light_01.rmdl",
		$"mdl/fixtures/stasis_light_01_warm.rmdl",
		$"mdl/fixtures/stasis_light_01_red.rmdl",
		$"mdl/lamps/warning_light_ON_red.rmdl",
		$"mdl/lamps/industrial_wall_light_on_blue.rmdl",
		$"mdl/lamps/industrial_wall_light_02_on_blue.rmdl",
		$"mdl/lamps/industrial_wall_light_02_on.rmdl",
		$"mdl/lamps/industrial_wall_light_on.rmdl",
		$"mdl/lamps/light_florescenet_modern.rmdl",
		$"mdl/lamps/floor_standing_ambient_light.rmdl",
		$"mdl/lamps/office_desk_lamp.rmdl",
		$"mdl/lamps/security_light_01_on.rmdl",
		$"mdl/lamps/halogen_light_ceiling_blueish.rmdl"
	]

	FS_BuilderCat c2
	c2.name = "ICE & ICICLES"
	c2.models = [
		$"mdl/desertlands/desrtlands_icicles_01.rmdl",
		$"mdl/desertlands/desrtlands_icicles_02.rmdl",
		$"mdl/desertlands/desrtlands_icicles_03.rmdl",
		$"mdl/desertlands/desrtlands_icicles_04.rmdl",
		$"mdl/desertlands/desrtlands_icicles_05.rmdl",
		$"mdl/desertlands/desrtlands_icicles_06.rmdl",
		$"mdl/desertlands/desertlands_ice_explosion_mod_01.rmdl",
		$"mdl/desertlands/desertlands_ice_explosion_mod_02.rmdl",
		$"mdl/desertlands/desertlands_ice_explosion_mod_03.rmdl",
		$"mdl/desertlands/desertlands_ice_explosion_mod_04.rmdl",
		$"mdl/desertlands/desertlands_ice_mod_01.rmdl"
	]

	FS_BuilderCat c3
	c3.name = "SPHERES & 2027"
	c3.models = [
		$"mdl/fx/ar_edge_sphere_512.rmdl",
		$"mdl/fx/plasma_sphere_01.rmdl",
		$"mdl/signs/numbers/sign_number_lit_2.rmdl",
		$"mdl/signs/numbers/sign_number_lit_0.rmdl",
		$"mdl/signs/numbers/sign_number_lit_7.rmdl",
		$"mdl/signs/numbers/sign_number_lit_1.rmdl",
		$"mdl/signs/numbers/sign_number_lit_3.rmdl",
		$"mdl/signs/sign_market_01_on.rmdl",
		$"mdl/industrial/exit_sign_03.rmdl"
	]

	FS_BuilderCat c4
	c4.name = "COZY, TOYS & TILES"
	c4.models = [
		$"mdl/industrial/dive_bar_beer_glass_01_a.rmdl",
		$"mdl/industrial/dive_bar_beer_glass_01_b.rmdl",
		$"mdl/domestic/picture_dog_yuki_memorial_02.rmdl",
		$"mdl/currency/crafting/currency_crafting_epic.rmdl",
		$"mdl/menu/coin.rmdl",
		$"mdl/industrial/bottle_wine.rmdl",
		$"mdl/props/charm/charm_nessy.rmdl",
		$"mdl/props/loot_bin/loot_bin_02_animated.rmdl",
		$"mdl/beacon/construction_plastic_mat_white_01.rmdl",
		$"mdl/desertlands/highrise_square_block_02.rmdl",
		$"mdl/desertlands/desertlands_ceiling_tile_01.rmdl"
	]

	array<FS_BuilderCat> cats = [ c0, c1, c2, c3, c4 ]
	cats.extend( FS_BuilderCat_Favorites() )
	return cats
}

const array<string> FS_BUILDER_COLORS = [
	"255 255 255",
	"255 205 90",
	"110 210 255",
	"0 255 255",
	"45 110 255",
	"255 45 45",
	"220 20 85",
	"40 255 115",
	"170 255 40",
	"185 60 255",
	"255 50 220",
	"255 125 20"
]

void function FS_BuilderSpawnBrowserModel( entity player )
{
	array<FS_BuilderCat> cats = FS_GetBuilderCategories()
	if( cats.len() == 0 ) return
	int cIdx = ( ( s_custom.builderCatIdx % cats.len() ) + cats.len() ) % cats.len()
	s_custom.builderCatIdx = cIdx
	FS_BuilderCat cat = cats[ cIdx ]
	int mCnt = cat.models.len()
	if( mCnt == 0 ) return
	int mIdx = ( ( s_custom.builderItemIdx % mCnt ) + mCnt ) % mCnt
	s_custom.builderItemIdx = mIdx
	int rowCount = clamp( s_custom.builderBrowseStep, 1, minint( 10, mCnt ) ).tointeger()

	vector basePos = s_custom.builderRowAnchorPos
	vector ang = < 0, player.GetAngles().y + 180.0, 0 >
	float baseScale = s_custom.builderStickyStyle ? s_custom.builderStickyScale : 1.0
	int skin = s_custom.builderStickyStyle ? s_custom.builderStickySkin : 0
	string colorStr = s_custom.builderStickyStyle ? s_custom.builderStickyColor : "255 255 255"
	bool hasGlow = s_custom.builderStickyStyle ? s_custom.builderStickyGlow : false
	vector glowColor = s_custom.builderStickyStyle ? s_custom.builderStickyGlowColor : <1, 1, 1>
	float glowMul = s_custom.builderStickyStyle ? s_custom.builderStickyGlowMul : 1.0
	int alpha = s_custom.builderStickyStyle ? s_custom.builderStickyAlpha : 255
	float spinSpeed = s_custom.builderStickyStyle ? s_custom.builderStickySpin : 0.0
	int spinAxis = s_custom.builderStickyStyle ? s_custom.builderStickySpinAxis : 0
	bool isSolid = false

	int prevRowLen = s_custom.builderPreviewIds.len()
	bool hadAnchor = ( prevRowLen > 0 && LengthSqr( basePos ) > 1.0 && Distance( player.EyePosition(), basePos ) <= 1800.0 )
	if( s_custom.builderPreviewId != -1 )
	{
		foreach( FS_StudioProp oldSp in s_custom.studioProps )
		{
			if( oldSp.id == s_custom.builderPreviewId )
			{
				if( prevRowLen <= 1 && IsValid( oldSp.prop ) && Distance( player.EyePosition(), oldSp.prop.GetOrigin() ) <= 1800.0 )
				{
					basePos = oldSp.prop.GetOrigin()
					hadAnchor = true
					baseScale = oldSp.scale
				}
				if( IsValid( oldSp.prop ) ) ang = oldSp.prop.GetAngles()
				skin = oldSp.skin; colorStr = oldSp.colorStr; hasGlow = oldSp.hasGlow
				glowColor = oldSp.glowColor; glowMul = oldSp.glowMul; alpha = oldSp.alpha
				spinSpeed = oldSp.spinSpeed; spinAxis = oldSp.spinAxis; isSolid = false
				break
			}
		}
	}

	if( !hadAnchor )
	{
		vector eye = player.EyePosition()
		vector fwd = AnglesToForward( player.EyeAngles() )
		TraceResults tr = TraceLine( eye, eye + fwd * 1200.0, [ player ], TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
		if( tr.fraction < 1.0 && tr.fraction * 1200.0 <= 900.0 )
			basePos = tr.endPos + tr.surfaceNormal * s_custom.builderWallPullback + <0, 0, s_custom.builderHeightOffset>
		else
			basePos = eye + fwd * ( ( rowCount >= 5 ) ? 460.0 : 320.0 ) + <0, 0, s_custom.builderHeightOffset>
	}
	s_custom.builderRowAnchorPos = basePos

	FS_ClearBuilderPreviews()

	if( rowCount == 1 )
	{
		string modelPath = string( cat.models[ mIdx ] )
		try {
			entity prop = FS_StudioCreateEntity( modelPath, basePos, ang, baseScale, skin, colorStr, isSolid, alpha, true, false )
			try {
				vector bMin1 = prop.GetBoundingMins()
				if( !hadAnchor && bMin1.z < -2.0 ) prop.SetOrigin( basePos + <0, 0, clamp( -bMin1.z * baseScale, 0.0, 120.0 )> )
			} catch( eB1 ) {}
			FS_StudioProp sp
			sp.id = s_custom.nextStudioId++
			sp.modelPath = modelPath
			sp.prop = prop
			sp.scale = baseScale
			sp.skin = skin
			sp.colorStr = colorStr
			sp.hasGlow = hasGlow
			sp.glowColor = glowColor
			sp.glowMul = glowMul
			sp.alpha = alpha
			sp.spinSpeed = spinSpeed
			sp.spinAxis = spinAxis
			sp.isSolid = isSolid
			sp.groupName = s_custom.builderActiveGroup
			s_custom.studioProps.append( sp )
			s_custom.builderPreviewIds.append( sp.id )
			s_custom.selectedStudioId = sp.id
			s_custom.builderPreviewId = sp.id
			FS_ApplyStudioAppearance( sp )
			Message( player, format( "[%d/%d] %s [%d/%d]", cIdx + 1, cats.len(), cat.name, mIdx + 1, mCnt ), modelPath, 2.5 )
		} catch( e ) {
			printt( "[STUDIO ERROR] " + e + " on " + modelPath )
			Message( player, "SPAWN ERROR", modelPath, 3 )
		}
		return
	}

	array<FS_StudioProp> spawnedRow = []
	array<float> slotWidths = []
	array<float> zLifts = []
	float totalWidth = 0.0
	for( int i = 0; i < rowCount; i++ )
	{
		int curIdx = ( ( mIdx + i ) % mCnt + mCnt ) % mCnt
		string curModel = string( cat.models[ curIdx ] )
		try {
			entity prop = FS_StudioCreateEntity( curModel, basePos, ang, baseScale, skin, colorStr, isSolid, alpha, true, false )
			float rawW = 80.0
			float zLift = 0.0
			try {
				vector bMin = prop.GetBoundingMins()
				vector bMax = prop.GetBoundingMaxs()
				rawW = max( fabs( bMax.x - bMin.x ), fabs( bMax.y - bMin.y ) )
				if( bMin.z < -2.0 ) zLift = clamp( -bMin.z * baseScale, 0.0, 220.0 )
			} catch( eBnd ) {}
			float slotW = clamp( rawW * baseScale + 48.0, 88.0, 320.0 )
			FS_StudioProp sp
			sp.id = s_custom.nextStudioId++
			sp.modelPath = curModel
			sp.prop = prop
			sp.scale = baseScale
			sp.skin = skin
			sp.colorStr = colorStr
			sp.hasGlow = hasGlow
			sp.glowColor = glowColor
			sp.glowMul = glowMul
			sp.alpha = alpha
			sp.spinSpeed = spinSpeed
			sp.spinAxis = spinAxis
			sp.isSolid = isSolid
			sp.groupName = s_custom.builderActiveGroup
			s_custom.studioProps.append( sp )
			s_custom.builderPreviewIds.append( sp.id )
			FS_ApplyStudioAppearance( sp )
			spawnedRow.append( sp )
			slotWidths.append( slotW )
			zLifts.append( zLift )
			totalWidth += slotW
		} catch( eRow ) {
			printt( "[STUDIO ROW ERROR] " + eRow + " on " + curModel )
		}
	}

	if( spawnedRow.len() == 0 )
	{
		Message( player, "SPAWN ERROR", "Failed to spawn row in " + cat.name, 3 )
		return
	}

	vector rRaw = AnglesToRight( < 0, player.EyeAngles().y, 0 > )
	vector right2d = Normalize( < rRaw.x, rRaw.y, 0.0 > )
	float accumW = 0.0
	for( int i = 0; i < spawnedRow.len(); i++ )
	{
		float offset = -totalWidth * 0.5 + accumW + slotWidths[i] * 0.5
		vector pPos = basePos + right2d * offset + < 0, 0, zLifts[i] >
		if( IsValid( spawnedRow[i].prop ) ) spawnedRow[i].prop.SetOrigin( pPos )
		accumW += slotWidths[i]
	}
	int mid = spawnedRow.len() / 2
	s_custom.selectedStudioId = spawnedRow[ mid ].id
	s_custom.builderPreviewId = spawnedRow[ mid ].id
	int endIdx = ( ( mIdx + rowCount - 1 ) % mCnt ) + 1
	Message( player, format( "[%d/%d] %s [%d..%d / %d] (ROW x%d @ %.2fx)", cIdx + 1, cats.len(), cat.name, mIdx + 1, endIdx, mCnt, spawnedRow.len(), baseScale ),
		"Aim prop: SPACE=Fav | 9=Pick 1 | R=Lock | Arrows=Next", 3.5 )
}

void function FS_BuilderLockCurrentProp( entity player )
{
	FS_StudioProp ornull sp = null
	if( s_custom.builderPreviewIds.len() > 1 )
		sp = FS_FindAimedStudioProp( player, true, s_custom.builderSelectSkip )
	if( sp == null )
		sp = FS_GetSelectedStudioProp()
	if( sp == null ) { FS_BuilderHUD( player, "BUILDER", "No prop selected to lock!" ); return }
	FS_StudioProp s = expect FS_StudioProp( sp )
	if( FS_IsBuilderPreviewId( s.id ) )
	{
		FS_ClearOtherBuilderPreviews( s.id )
		s_custom.builderPreviewIds.clear()
	}
	if( s.groupName == "" ) s.groupName = s_custom.builderActiveGroup
	s_custom.builderStickyScale = s.scale
	s_custom.builderStickyColor = s.colorStr
	s_custom.builderStickyGlow = s.hasGlow
	s_custom.builderStickyGlowColor = s.glowColor
	s_custom.builderStickyGlowMul = s.glowMul
	s_custom.builderStickyAlpha = s.alpha
	s_custom.builderStickySkin = s.skin
	s_custom.builderStickySpin = s.spinSpeed
	s_custom.builderStickySpinAxis = s.spinAxis
	s_custom.builderPreviewId = -1
	s_custom.selectedStudioId = s.id
	s_custom.builderSelectSkip = 0
	s_custom.builderRowAnchorPos = <0, 0, 0>
	s_custom.builderCarrySelected = false
	s_custom.builderMagnet = false
	s_custom.tallSafeCache.clear()
	if( IsValid( s.prop ) )
	{
		vector lPos = s.prop.GetOrigin()
		vector lAng = s.prop.GetAngles()
		if( IsValid( s.fx ) ) { s.fx.Destroy(); s.fx = null }
		file.playerSpawnedProps.fastremovebyvalue( s.prop )
		s.prop.Destroy()
		// [PATCH P12 BEGIN]
		bool forceDynLock = FS_PatchOn( 12 ) ? ( s.hasGlow || s.spinSpeed != 0.0 ) : false
		bool useAllR = FS_PatchOn( 12 ) ? s.allRealms : false
		s.prop = FS_StudioCreateEntity( s.modelPath, lPos, lAng, s.scale, s.skin, s.colorStr, s.isSolid, s.alpha, forceDynLock, false, useAllR )
		// [PATCH P12 END]
		if( s.fxType > 0 )
		{
			asset fxAsset = $"P_item_bluelion"
			if( s.fxType == 2 ) fxAsset = $"P_LL_med_drone_jet_ctr_loop"
			else if( s.fxType == 3 ) fxAsset = $"P_chamber_celebration"
			else if( s.fxType == 4 ) fxAsset = $"P_impact_shieldbreaker_sparks"
			try { s.fx = StartParticleEffectOnEntity_ReturnEntity( s.prop, GetParticleSystemIndex( fxAsset ), FX_PATTACH_ABSORIGIN_FOLLOW, -1 ) } catch( eFxL ) {}
		}
		FS_ApplyGlowOnly( s )
	}
	FS_WriteStudioExportFile()
	FS_TTV_Notice( player, format( "[LOCKED #%d grp:%s] %s (Scale %.2fx)", s.id, s.groupName, s.modelPath, s.scale ), true )
	if( s_custom.builderFineTune )
	{
		s_custom.builderFineTune = false
		if( IsAlive( player ) ) player.SetPhysics( FS_GetState( player ).adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
	}
	FS_RefreshBuilderDebugVisuals( player )
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, format( "LOCKED #%d [%s]", s.id, s.groupName ), "Saved to studio_export.txt!" )
}

void function FS_BuilderWheelAction( entity player, int dir )
{
	bool fastMod = player.IsInputCommandHeld( IN_SPEED )
	bool altMod = player.IsInputCommandHeld( IN_OFFHAND4 )
	bool ultraSlow = ( !fastMod && altMod )
	string modTag = fastMod ? " [SHIFT]" : ( ultraSlow ? " [LALT]" : "" )

	if( s_custom.builderWallStep > 0 )
	{
		int pCnt = FS_WALL_PRECACHE_LIST.len() + 1
		if( fastMod )
		{
			float oStep = altMod ? 0.5 : 2.0
			s_custom.builderWallOffset = clamp( s_custom.builderWallOffset + float( dir ) * oStep, -20.0, 50.0 )
		}
		else if( altMod )
		{
			if( s_custom.builderWallScaleMul <= 0.01 ) s_custom.builderWallScaleMul = ( dir > 0 ) ? 1.0 : 0.9
			else
			{
				float nxtS = s_custom.builderWallScaleMul + float( dir ) * 0.1
				if( nxtS <= 0.15 ) s_custom.builderWallScaleMul = 0.0
				else s_custom.builderWallScaleMul = clamp( nxtS, 0.2, 5.0 )
			}
		}
		else
		{
			s_custom.builderWallPresetIdx = ( ( s_custom.builderWallPresetIdx + dir ) % pCnt + pCnt ) % pCnt
		}
		string sclS = ( s_custom.builderWallScaleMul <= 0.01 ) ? "AUTO" : format( "%.2fx", s_custom.builderWallScaleMul )
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "WALL TILE [%d/%d]: %s", ( ( s_custom.builderWallPresetIdx % pCnt ) + pCnt ) % pCnt, pCnt - 1, FS_GetWallTilePresetLabel( s_custom.builderWallPresetIdx ) ), format( "Off=%.1fu (Shift+Whl) | Scale=%s (Alt+Whl) | TAB=Flip", s_custom.builderWallOffset, sclS ) )
		return
	}

	if( s_custom.builderTwoPtStep > 0 )
	{
		if( fastMod )
		{
			float sStep = altMod ? 2.0 : 10.0
			s_custom.builderTwoPtSag = clamp( s_custom.builderTwoPtSag + float( dir ) * sStep, -300.0, 300.0 )
		}
		else if( altMod )
		{
			s_custom.builderTwoPtSpaced = true
			s_custom.builderTwoPtGap = clamp( s_custom.builderTwoPtGap + float( dir ) * 10.0, -50.0, 400.0 )
		}
		else
		{
			s_custom.builderTwoPtCount = clamp( s_custom.builderTwoPtCount + dir, 0, 30 ).tointeger()
		}
		string cntLabel = ( s_custom.builderTwoPtCount == 0 ) ? "AUTO (Keep Scale)" : ( ( s_custom.builderTwoPtCount == 1 ) ? "1 (Chain)" : format( "x%d Links", s_custom.builderTwoPtCount ) )
		string modeStr = s_custom.builderTwoPtSpaced ? "SPACED" : "STRETCH"
		s_custom.nextBuilderHudMsg = 0.0
		FS_BuilderHUD( player, format( "2-PT [%s] SETTINGS", modeStr ), format( "%s | Sag: %.0fu | Gap: %.0fu (Alt+Whl)", cntLabel, s_custom.builderTwoPtSag, s_custom.builderTwoPtGap ) )
		return
	}

	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		string grp = s_custom.builderSelectedGroup
		array<FS_StudioProp> gProps = FS_GetGroupProps( grp )
		if( gProps.len() > 0 )
		{
			switch( s_custom.builderWheelMode )
			{
				case 1:
				{
					float mult = fastMod ? ( ( dir > 0 ) ? 1.08 : 0.926 ) : ( ultraSlow ? ( ( dir > 0 ) ? 1.005 : 0.995 ) : ( ( dir > 0 ) ? 1.02 : 0.98 ) )
					FS_ApplyGroupScale( player, grp, mult, false, true )
					return
				}
				case 2:
				{
					float rStep = s_custom.builderRotStep * ( fastMod ? 0.75 : ( ultraSlow ? 0.02 : 0.1 ) )
					FS_ApplyGroupRotate( player, grp, < 0.0, float( dir ) * rStep, 0.0 >, true )
					return
				}
				case 3:
				{
					float rStep = s_custom.builderRotStep * ( fastMod ? 0.75 : ( ultraSlow ? 0.02 : 0.1 ) )
					FS_ApplyGroupRotate( player, grp, < float( dir ) * rStep, 0.0, 0.0 >, true )
					return
				}
				case 4:
				{
					float rStep = s_custom.builderRotStep * ( fastMod ? 0.75 : ( ultraSlow ? 0.02 : 0.1 ) )
					FS_ApplyGroupRotate( player, grp, < 0.0, 0.0, float( dir ) * rStep >, true )
					return
				}
				case 5:
				{
					FS_PushGroupUndo( gProps, true, "gcol|" + grp )
					int cnt = FS_BUILDER_COLORS.len()
					s_custom.builderNextColorIdx = ( ( s_custom.builderNextColorIdx + dir ) % cnt + cnt ) % cnt
					string colS = FS_BUILDER_COLORS[ s_custom.builderNextColorIdx ]
					array<string> parts = split( colS, " " )
					vector gv = ( parts.len() >= 3 ) ? < parts[0].tofloat() / 255.0, parts[1].tofloat() / 255.0, parts[2].tofloat() / 255.0 > : <1,1,1>
					foreach( FS_StudioProp gs in gProps )
					{
						gs.isBuiltin = false
						gs.colorStr = colS
						gs.glowColor = gv
						FS_RespawnStudioProp( gs )
					}
					FS_BuilderHUD( player, format( "WHEEL [5] GROUP [%s]", grp ), colS + " (or /rgb)" )
					return
				}
				case 6:
				{
					FS_PushGroupUndo( gProps, true, "gglow|" + grp )
					FS_StudioProp first = gProps[0]
					float curM = first.hasGlow ? first.glowMul : 0.0
					float nextM = clamp( curM + float( dir ) * ( fastMod ? 0.2 : ( ultraSlow ? 0.01 : 0.05 ) ), 0.0, 4.0 )
					bool en = ( nextM >= 0.004 )
					foreach( FS_StudioProp gs in gProps )
					{
						gs.isBuiltin = false
						gs.hasGlow = en
						gs.glowMul = en ? nextM : 0.0
						FS_RespawnStudioProp( gs )
					}
					FS_BuilderHUD( player, format( "WHEEL [6] GROUP [%s]", grp ), en ? format( "%.1f%%", nextM * 100.0 ) : "OFF" )
					return
				}
				case 7:
				{
					FS_PushGroupUndo( gProps, true, "galpha|" + grp )
					int aStep = fastMod ? 16 : ( ultraSlow ? 1 : 4 )
					int nextA = clamp( gProps[0].alpha + dir * aStep, 20, 255 ).tointeger()
					foreach( FS_StudioProp gs in gProps )
					{
						gs.isBuiltin = false
						gs.alpha = nextA
						FS_RespawnStudioProp( gs )
					}
					FS_BuilderHUD( player, format( "WHEEL [7] GROUP [%s]", grp ), format( "%d / 255", nextA ) )
					return
				}
				case 8:
				{
					float hStep = ultraSlow ? 2.0 : 10.0
					vector fwd2d = AnglesToForward( < 0, player.EyeAngles().y, 0 > )
					vector moveD = fastMod ? ( -fwd2d * ( float( dir ) * 10.0 ) ) : < 0, 0, float( dir ) * hStep >
					FS_ApplyGroupShift( player, grp, moveD, true )
					FS_BuilderHUD( player, format( "WHEEL [8] GROUP [%s]", grp ), fastMod ? "Moved along view" : format( "Height %+.0fu", moveD.z ) )
					return
				}
			}
		}
	}

	if( s_custom.builderWheelMode == 8 )
	{
		float hStep = ultraSlow ? 2.0 : 10.0
		if( fastMod )
		{
			s_custom.builderWallPullback = clamp( s_custom.builderWallPullback + float( dir ) * 10.0, -40.0, 200.0 )
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, "WHEEL [8] WALL DIST", format( "%.0fu toward you", s_custom.builderWallPullback ) )
		}
		else
		{
			s_custom.builderHeightOffset = clamp( s_custom.builderHeightOffset + float( dir ) * hStep, -300.0, 300.0 )
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, "WHEEL [8] HEIGHT" + modTag, format( "%.0fu | WallDist=%.0fu", s_custom.builderHeightOffset, s_custom.builderWallPullback ) )
		}
		vector fwd2d = AnglesToForward( < 0, player.EyeAngles().y, 0 > )
		vector moveD = fastMod ? ( -fwd2d * ( float( dir ) * 10.0 ) ) : < 0, 0, float( dir ) * hStep >
		if( s_custom.builderPreviewIds.len() > 0 )
		{
			s_custom.builderRowAnchorPos += moveD
			foreach( FS_StudioProp pSp in s_custom.studioProps )
			{
				if( FS_IsBuilderPreviewId( pSp.id ) && IsValid( pSp.prop ) )
					pSp.prop.SetOrigin( pSp.prop.GetOrigin() + moveD )
			}
		}
		else
		{
			FS_StudioProp ornull sp8 = FS_GetSelectedStudioProp()
			if( sp8 != null )
			{
				FS_StudioProp s8 = expect FS_StudioProp( sp8 )
				FS_PushBuilderUndo( s8, "state", true )
				s8.isBuiltin = false
				s8.prop.SetOrigin( s8.prop.GetOrigin() + moveD )
				if( s8.isSolid ) FS_RespawnStudioProp( s8 )
				if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
			}
		}
		return
	}

	FS_StudioProp ornull sp = ( s_custom.builderPreviewIds.len() > 1 ) ? FS_FindAimedStudioProp( player, true ) : FS_GetSelectedStudioProp()
	if( sp == null ) sp = FS_GetSelectedStudioProp()
	if( sp == null ) { s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "BUILDER", "Press Arrows or 9 to select a prop!" ); return }
	FS_StudioProp s = expect FS_StudioProp( sp )
	FS_PushBuilderUndo( s, "state", true )
	s.isBuiltin = false

	switch( s_custom.builderWheelMode )
	{
		case 1:
		{
			float mult = 1.0
			if( fastMod ) mult = ( dir > 0 ) ? 1.08 : 0.926
			else if( ultraSlow ) mult = ( dir > 0 ) ? 1.0015 : 0.9985
			else mult = ( dir > 0 ) ? 1.005 : 0.995
			s.scale = clamp( s.scale * mult, 0.005, 1000.0 )
			FS_RespawnStudioProp( s )
			if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
			FS_BuilderHUD( player, format( "WHEEL [1] SIZE%s (#%d)", modTag, s.id ), format( "%.4fx", s.scale ) )
			break
		}
		case 2:
		{
			float rStep = s_custom.builderRotStep * ( fastMod ? 0.75 : ( ultraSlow ? 0.015 : 0.067 ) )
			vector a = s.prop.GetAngles()
			vector na = < a.x, a.y + float( dir ) * rStep, a.z >
			s.prop.SetAngles( na )
			if( FS_PatchOn( 25 ) )
	{
		string sCls = ""
		if( IsValid( s.prop ) ) { try { sCls = s.prop.GetClassName() } catch( eSc ) {} }
		bool isMover = ( sCls == "script_mover" || sCls == "script_mover_lightweight" )
		if( ( s.spinSpeed != 0.0 && !isMover ) || ( s.spinSpeed == 0.0 && isMover ) || s.isSolid )
			FS_RespawnStudioProp( s )
	}
	else if( s.isSolid ) FS_RespawnStudioProp( s )
			if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
			FS_BuilderHUD( player, format( "WHEEL [2] YAW%s (#%d)", modTag, s.id ), format( "%.2f deg", na.y ) )
			break
		}
		case 3:
		{
			float rStep = s_custom.builderRotStep * ( fastMod ? 0.75 : ( ultraSlow ? 0.015 : 0.067 ) )
			vector a = s.prop.GetAngles()
			vector na = < a.x + float( dir ) * rStep, a.y, a.z >
			s.prop.SetAngles( na )
			if( FS_PatchOn( 25 ) )
	{
		string sCls = ""
		if( IsValid( s.prop ) ) { try { sCls = s.prop.GetClassName() } catch( eSc ) {} }
		bool isMover = ( sCls == "script_mover" || sCls == "script_mover_lightweight" )
		if( ( s.spinSpeed != 0.0 && !isMover ) || ( s.spinSpeed == 0.0 && isMover ) || s.isSolid )
			FS_RespawnStudioProp( s )
	}
	else if( s.isSolid ) FS_RespawnStudioProp( s )
			if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
			FS_BuilderHUD( player, format( "WHEEL [3] PITCH%s (#%d)", modTag, s.id ), format( "%.2f deg", na.x ) )
			break
		}
		case 4:
		{
			float rStep = s_custom.builderRotStep * ( fastMod ? 0.75 : ( ultraSlow ? 0.015 : 0.067 ) )
			vector a = s.prop.GetAngles()
			vector na = < a.x, a.y, a.z + float( dir ) * rStep >
			s.prop.SetAngles( na )
			if( FS_PatchOn( 25 ) )
	{
		string sCls = ""
		if( IsValid( s.prop ) ) { try { sCls = s.prop.GetClassName() } catch( eSc ) {} }
		bool isMover = ( sCls == "script_mover" || sCls == "script_mover_lightweight" )
		if( ( s.spinSpeed != 0.0 && !isMover ) || ( s.spinSpeed == 0.0 && isMover ) || s.isSolid )
			FS_RespawnStudioProp( s )
	}
	else if( s.isSolid ) FS_RespawnStudioProp( s )
			if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
			FS_BuilderHUD( player, format( "WHEEL [4] ROLL%s (#%d)", modTag, s.id ), format( "%.2f deg", na.z ) )
			break
		}
		case 5:
		{
			int cnt = FS_BUILDER_COLORS.len()
			s_custom.builderNextColorIdx = ( ( s_custom.builderNextColorIdx + dir ) % cnt + cnt ) % cnt
			s.colorStr = FS_BUILDER_COLORS[ s_custom.builderNextColorIdx ]
			array<string> parts = split( s.colorStr, " " )
			if( parts.len() >= 3 )
				s.glowColor = < parts[0].tofloat() / 255.0, parts[1].tofloat() / 255.0, parts[2].tofloat() / 255.0 >
			FS_RespawnStudioProp( s )
			FS_BuilderHUD( player, format( "WHEEL [5] COLOR (#%d)", s.id ), s.colorStr + " (or /rgb)" )
			break
		}
		case 6:
		{
			if( fastMod )
			{
				const array<float> GLOW_LEVELS = [ 0.0, 0.1, 0.2, 0.35, 0.6, 1.0, 2.0, 4.0 ]
				int gIdx = 0
				if( s.hasGlow )
				{
					float bestDiff = 99.0
					for( int i = 1; i < GLOW_LEVELS.len(); i++ )
					{
						float d = fabs( s.glowMul - GLOW_LEVELS[ i ] )
						if( d < bestDiff ) { bestDiff = d; gIdx = i }
					}
				}
				gIdx = clamp( gIdx + dir, 0, GLOW_LEVELS.len() - 1 ).tointeger()
				if( gIdx == 0 ) { s.hasGlow = false; s.glowMul = 0.0 }
				else { s.hasGlow = true; s.glowMul = GLOW_LEVELS[ gIdx ] }
			}
			else
			{
				float gStep = ultraSlow ? 0.005 : 0.015
				float nextG = clamp( ( s.hasGlow ? s.glowMul : 0.0 ) + float( dir ) * gStep, 0.0, 4.0 )
				if( nextG < 0.004 ) { s.hasGlow = false; s.glowMul = 0.0 }
				else { s.hasGlow = true; s.glowMul = nextG }
			}
			FS_RespawnStudioProp( s )
			FS_BuilderHUD( player, format( "WHEEL [6] GLOW%s (#%d)", modTag, s.id ), s.hasGlow ? format( "%.1f%%", s.glowMul * 100.0 ) : "OFF" )
			break
		}
		case 7:
		{
			int aStep = fastMod ? 16 : ( ultraSlow ? 1 : 2 )
			s.alpha = clamp( s.alpha + dir * aStep, 20, 255 ).tointeger()
			FS_RespawnStudioProp( s )
			FS_BuilderHUD( player, format( "WHEEL [7] ALPHA%s (#%d)", modTag, s.id ), format( "%d / 255", s.alpha ) )
			break
		}
	}
}

void function FS_UpdateBuilderAimOrb( entity owner, vector pos, bool show )
{
	if( !show )
	{
		if( IsValid( s_custom.builderAimOrb ) ) s_custom.builderAimOrb.SetOrigin( <0, 0, -30000> )
		return
	}
	if( !IsValid( s_custom.builderAimOrb ) )
	{
		entity orb = FS_StudioCreateEntity( "mdl/fx/plasma_sphere_01.rmdl", pos, <0,0,0>, 0.04, 0, "40 255 255", false, 255, true )
		file.playerSpawnedProps.fastremovebyvalue( orb )
		Highlight_SetNeutralHighlight( orb, "survival_item_common" )
		try { orb.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 0, <0.2, 2.5, 2.5> ) } catch( eAo1 ) {}
		s_custom.builderAimOrb = orb
	}
	else
	{
		s_custom.builderAimOrb.SetOrigin( pos )
		FS_ApplyBuilderRealms( s_custom.builderAimOrb, owner )
	}
}

void function FS_BuilderTick()
{
	entity owner = GetPlayerEntityByUID( OWNER_UID )
	if( !IsValid( owner ) ) return
	FS_PlayerState st = FS_GetState( owner )

	if( !IsAlive( owner ) || ( !st.adminObs && !s_custom.builderPaletteMode ) )
	{
		if( s_custom.builderFineTune )
		{
			s_custom.builderFineTune = false
			if( IsAlive( owner ) ) owner.SetPhysics( st.adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
		}
		s_custom.builderWasAttack = false
		s_custom.builderWasZoom = false
		FS_UpdateBuilderAimOrb( owner, <0,0,0>, false )
		return
	}

	bool nowAtk = owner.IsInputCommandHeld( IN_ATTACK )
	bool pressedAtk = ( !s_custom.builderWasAttack && nowAtk )
	s_custom.builderWasAttack = nowAtk

	bool nowZoom = owner.IsInputCommandHeld( IN_ZOOM )
	bool pressedZoom = ( !s_custom.builderWasZoom && nowZoom )
	s_custom.builderWasZoom = nowZoom

	if( s_custom.builderPaletteMode && s_custom.builderWallStep > 0 )
	{
		if( pressedAtk ) FS_WallTilerHandleClick( owner )
		else if( pressedZoom ) FS_WallTilerHandleRightClick( owner )
		return
	}

	if( s_custom.builderPaletteMode && s_custom.builderTwoPtStep > 0 )
	{
		if( pressedAtk ) FS_TwoPtHandleClick( owner )
		else if( pressedZoom ) FS_TwoPtHandleRightClick( owner )
		return
	}

	if( s_custom.builderPaletteMode && pressedZoom )
	{
		if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
		{
			if( s_custom.builderFineTune )
			{
				FS_CloneStudioGroup( owner, s_custom.builderSelectedGroup, false )
				s_custom.nextBuilderHudMsg = 0.0
				FS_BuilderHUD( owner, format( "STAMPED GROUP -> [%s]", s_custom.builderSelectedGroup ), "Move cloned group with WASD+QE | Ctrl+Z=Undo | LMB=Exit" )
			}
			else
			{
				FS_CloneStudioGroup( owner, s_custom.builderSelectedGroup, true )
			}
			return
		}
		if( s_custom.builderFineTune )
		{
			FS_StudioProp ornull spZ = FS_GetSelectedStudioProp()
			if( spZ != null )
			{
				FS_StudioProp curS = expect FS_StudioProp( spZ )
				if( FS_IsBuilderPreviewId( curS.id ) ) { FS_ClearOtherBuilderPreviews( curS.id ); s_custom.builderPreviewIds.clear(); s_custom.builderPreviewId = -1 }
				if( curS.groupName == "" ) curS.groupName = s_custom.builderActiveGroup
				if( curS.isSolid ) FS_RespawnStudioProp( curS )
				FS_StudioProp cloned = FS_CloneStudioPropInternal( curS, curS.prop.GetOrigin() )
				FS_PushBuilderSpawnUndo( cloned )
				s_custom.selectedStudioId = cloned.id
				s_custom.builderCarrySelected = false
				FS_WriteStudioExportFile()
				s_custom.nextBuilderHudMsg = 0.0
				FS_BuilderHUD( owner, format( "STAMPED #%d -> #%d", curS.id, cloned.id ), "Move clone with WASD+QE | Ctrl+Z=Undo | LMB=Exit" )
				return
			}
		}
		else
		{
			FS_StudioProp ornull aimedZ = FS_FindAimedStudioProp( owner, false, s_custom.builderSelectSkip )
			if( aimedZ != null )
			{
				FS_StudioProp srcZ = expect FS_StudioProp( aimedZ )
				FS_ClearBuilderPreviews()
				FS_StudioProp clonedZ = FS_CloneStudioPropInternal( srcZ, srcZ.prop.GetOrigin() )
				FS_PushBuilderSpawnUndo( clonedZ )
				s_custom.selectedStudioId = clonedZ.id
				s_custom.builderSelectSkip = 0
				s_custom.builderCarrySelected = true
				s_custom.builderMagnet = true
				s_custom.nextBuilderHudMsg = 0.0
				FS_BuilderHUD( owner, format( "CLONED & CARRY #%d", clonedZ.id ), "Aim to place | R=Lock | Ctrl+Z=Undo | Y=Drop" )
				return
			}
		}
	}

	if( pressedAtk )
	{
		if( !s_custom.builderFineTune )
		{
			if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
			{
				array<FS_StudioProp> gProps = FS_GetGroupProps( s_custom.builderSelectedGroup )
				if( gProps.len() == 0 )
				{
					s_custom.builderGroupSelectMode = false
					s_custom.builderSelectedGroup = ""
					Message( owner, "BUILDER", "Selected group is empty!", 2.5 )
					return
				}
				FS_PushGroupUndo( gProps, false, "" )
				s_custom.builderFineTune = true
				s_custom.builderMagnet = false
				s_custom.builderCarrySelected = false
				FS_UpdateBuilderAimOrb( owner, <0,0,0>, false )
				owner.SetPhysics( MOVETYPE_NONE )
				owner.SetVelocity( <0, 0, 0> )
				Message( owner, format( "FINE-TUNE GROUP [%s]", s_custom.builderSelectedGroup ), "WASD+QE moves all | RMB=Stamp Group | LMB=Exit", 5 )
				return
			}
			if( s_custom.builderPreviewIds.len() > 1 )
			{
				FS_StudioProp ornull aimedOr = FS_FindAimedStudioProp( owner, true, s_custom.builderSelectSkip )
				if( aimedOr != null )
				{
					FS_StudioProp aimed = expect FS_StudioProp( aimedOr )
					FS_ClearOtherBuilderPreviews( aimed.id )
					s_custom.selectedStudioId = aimed.id
					s_custom.builderPreviewId = aimed.id
					s_custom.builderSelectSkip = 0
				}
			}
			FS_StudioProp ornull ftOr = FS_GetSelectedStudioProp()
			if( ftOr == null )
			{
				Message( owner, "BUILDER", "Press Arrows or 9 to select/spawn a prop first!", 2.5 )
				return
			}
			FS_StudioProp ftS = expect FS_StudioProp( ftOr )
			FS_PushBuilderUndo( ftS, "state", false )
			ftS.isBuiltin = false
			s_custom.builderFineTune = true
			s_custom.builderMagnet = false
			s_custom.builderCarrySelected = false
			FS_UpdateBuilderAimOrb( owner, <0,0,0>, false )
			owner.SetPhysics( MOVETYPE_NONE )
			owner.SetVelocity( <0, 0, 0> )
			Message( owner, "FINE-TUNE ON", "WASD+QE (LSHIFT=Med, LALT=Micro) | RMB=Stamp | Ctrl+Z=Undo | LMB=Exit", 5 )
		}
		else
		{
			s_custom.builderFineTune = false
			owner.SetPhysics( st.adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
			if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
			{
				foreach( FS_StudioProp gp in FS_GetGroupProps( s_custom.builderSelectedGroup ) )
					if( gp.isSolid ) FS_RespawnStudioProp( gp )
				FS_WriteStudioExportFile()
			}
			else
			{
				FS_StudioProp ornull spExit = FS_GetSelectedStudioProp()
				if( spExit != null )
				{
					FS_StudioProp sExit = expect FS_StudioProp( spExit )
					if( sExit.isSolid ) FS_RespawnStudioProp( sExit )
				}
			}
			if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( owner )
			Message( owner, "FREE MOVE", "Stayed in place! Y=Magnet | Ctrl+Z=Undo | R=Lock", 3 )
		}
		return
	}

	FS_StudioProp ornull sp = FS_GetSelectedStudioProp()
	if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
	{
		array<FS_StudioProp> gProps = FS_GetGroupProps( s_custom.builderSelectedGroup )
		if( gProps.len() == 0 )
		{
			s_custom.builderGroupSelectMode = false
			s_custom.builderSelectedGroup = ""
			if( s_custom.builderFineTune )
			{
				s_custom.builderFineTune = false
				owner.SetPhysics( st.adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
			}
		}
		else if( s_custom.builderFineTune )
		{
			float fIn = ( owner.IsInputCommandHeld( IN_FORWARD ) ? 1.0 : 0.0 ) - ( owner.IsInputCommandHeld( IN_BACK ) ? 1.0 : 0.0 )
			float rIn = ( owner.IsInputCommandHeld( IN_MOVERIGHT ) ? 1.0 : 0.0 ) - ( owner.IsInputCommandHeld( IN_MOVELEFT ) ? 1.0 : 0.0 )
			float uIn = ( owner.IsInputCommandHeld( IN_USE_ALT ) ? 1.0 : 0.0 ) - ( owner.IsInputCommandHeld( IN_OFFHAND1 ) ? 1.0 : 0.0 )
			if( fIn != 0.0 || rIn != 0.0 || uIn != 0.0 )
			{
				vector curEye = owner.EyeAngles()
				vector yawOnly = < 0, curEye.y, 0 >
				vector fwdRaw = AnglesToForward( yawOnly )
				vector rgtRaw = AnglesToRight( yawOnly )
				vector fwd2d = Normalize( < fwdRaw.x, fwdRaw.y, 0.0 > )
				vector rgt2d = Normalize( < rgtRaw.x, rgtRaw.y, 0.0 > )
				vector moveVec = fwd2d * fIn + rgt2d * rIn + <0, 0, uIn>
				if( LengthSqr( moveVec ) > 0.0001 )
				{
					float spd = ( s_custom.builderNudgeStep < 10.0 ) ? 4.0 : ( ( s_custom.builderNudgeStep < 50.0 ) ? 15.0 : 45.0 )
					float modMul = owner.IsInputCommandHeld( IN_SPEED ) ? 0.75 : ( owner.IsInputCommandHeld( IN_OFFHAND4 ) ? 0.012 : 0.067 )
					vector delta = Normalize( moveVec ) * ( spd * modMul )
					foreach( FS_StudioProp gp in gProps )
					{
						gp.isBuiltin = false
						gp.prop.SetOrigin( gp.prop.GetOrigin() + delta )
					}
				}
			}
			return
		}
		else if( s_custom.builderMagnet && s_custom.builderCarrySelected )
		{
			FS_UpdateBuilderAimOrb( owner, <0,0,0>, false )
			vector eye = owner.EyePosition()
			vector fwd = AnglesToForward( owner.EyeAngles() )
			array<entity> ign = [ owner ]
			foreach( FS_StudioProp gp in gProps ) ign.append( gp.prop )
			TraceResults tr = TraceLine( eye, eye + fwd * 4500.0, ign, TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
			if( tr.fraction < 1.0 )
			{
				vector snapPos = tr.endPos + tr.surfaceNormal * s_custom.builderWallPullback + <0, 0, s_custom.builderHeightOffset>
				vector anchorPos = FS_GetGroupCentroid( gProps )
				if( sp != null )
				{
					FS_StudioProp ancSp = expect FS_StudioProp( sp )
					if( IsValid( ancSp.prop ) ) anchorPos = ancSp.prop.GetOrigin()
				}
				vector delta = snapPos - anchorPos
				if( LengthSqr( delta ) > 0.0025 )
				{
					foreach( FS_StudioProp gp in gProps )
					{
						gp.isBuiltin = false
						gp.prop.SetOrigin( gp.prop.GetOrigin() + delta )
					}
				}
			}
			return
		}
	}

	if( sp != null )
	{
		FS_StudioProp s = expect FS_StudioProp( sp )
		if( s_custom.builderFineTune )
		{
			float fIn = ( owner.IsInputCommandHeld( IN_FORWARD ) ? 1.0 : 0.0 ) - ( owner.IsInputCommandHeld( IN_BACK ) ? 1.0 : 0.0 )
			float rIn = ( owner.IsInputCommandHeld( IN_MOVERIGHT ) ? 1.0 : 0.0 ) - ( owner.IsInputCommandHeld( IN_MOVELEFT ) ? 1.0 : 0.0 )
			float uIn = ( owner.IsInputCommandHeld( IN_USE_ALT ) ? 1.0 : 0.0 ) - ( owner.IsInputCommandHeld( IN_OFFHAND1 ) ? 1.0 : 0.0 )

			if( fIn != 0.0 || rIn != 0.0 || uIn != 0.0 )
			{
				vector curEye = owner.EyeAngles()
				vector yawOnly = < 0, curEye.y, 0 >
				vector fwdRaw = AnglesToForward( yawOnly )
				vector rgtRaw = AnglesToRight( yawOnly )
				vector fwd2d = Normalize( < fwdRaw.x, fwdRaw.y, 0.0 > )
				vector rgt2d = Normalize( < rgtRaw.x, rgtRaw.y, 0.0 > )

				vector moveVec = fwd2d * fIn + rgt2d * rIn + <0, 0, uIn>
				if( LengthSqr( moveVec ) > 0.0001 )
				{
					float spd = ( s_custom.builderNudgeStep < 10.0 ) ? 4.0 : ( ( s_custom.builderNudgeStep < 50.0 ) ? 15.0 : 45.0 )
					float modMul = owner.IsInputCommandHeld( IN_SPEED ) ? 0.75 : ( owner.IsInputCommandHeld( IN_OFFHAND4 ) ? 0.012 : 0.067 )
					s.prop.SetOrigin( s.prop.GetOrigin() + Normalize( moveVec ) * ( spd * modMul ) )
				}
			}
			return
		}
		else if( s_custom.builderMagnet && ( FS_IsBuilderPreviewId( s.id ) || s_custom.builderCarrySelected ) )
		{
			FS_UpdateBuilderAimOrb( owner, <0,0,0>, false )
			vector eye = owner.EyePosition()
			vector fwd = AnglesToForward( owner.EyeAngles() )
			TraceResults tr = TraceLine( eye, eye + fwd * 4500.0, [ owner, s.prop ], TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
			if( tr.fraction < 1.0 )
			{
				vector snapPos = tr.endPos + tr.surfaceNormal * s_custom.builderWallPullback + <0, 0, s_custom.builderHeightOffset>
				if( s_custom.builderPreviewIds.len() > 1 && !s_custom.builderCarrySelected )
				{
					vector delta = snapPos - s_custom.builderRowAnchorPos
					if( LengthSqr( delta ) > 0.0025 )
					{
						s_custom.builderRowAnchorPos = snapPos
						foreach( FS_StudioProp rSp in s_custom.studioProps )
						{
							if( FS_IsBuilderPreviewId( rSp.id ) && IsValid( rSp.prop ) )
								rSp.prop.SetOrigin( rSp.prop.GetOrigin() + delta )
						}
					}
				}
				else if( LengthSqr( snapPos - s.prop.GetOrigin() ) > 0.0025 )
				{
					s.prop.SetOrigin( snapPos )
				}
			}
			return
		}
	}
	else if( s_custom.builderFineTune )
	{
		s_custom.builderFineTune = false
		owner.SetPhysics( st.adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
	}

	float nowT = Time()
	if( s_custom.builderPaletteMode && nowT >= s_custom.builderNextHoverTick )
	{
		s_custom.builderNextHoverTick = nowT + 0.12
		FS_StudioProp ornull hovOr = FS_FindAimedStudioProp( owner, false, s_custom.builderSelectSkip )
		if( hovOr != null )
		{
			FS_StudioProp hov = expect FS_StudioProp( hovOr )
			if( IsValid( hov.prop ) )
			{
				vector hPos = hov.prop.GetWorldSpaceCenter()
				if( LengthSqr( hPos - hov.prop.GetOrigin() ) > 4000000.0 ) hPos = hov.prop.GetOrigin()
				FS_UpdateBuilderAimOrb( owner, hPos, true )
				if( hov.id != s_custom.builderLastHoverId )
				{
					s_custom.builderLastHoverId = hov.id
					if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
					{
						int gCnt = FS_GetGroupProps( s_custom.builderSelectedGroup ).len()
						FS_BuilderHUD( owner, format( "GROUP [%s] (%d) | AIM #%d", s_custom.builderSelectedGroup, gCnt, hov.id ), hov.modelPath )
					}
					else
					{
						FS_BuilderHUD( owner, format( "AIM #%d [%s] grp:%s", hov.id, hov.isSolid ? "SOLID:ON" : "SOLID:OFF", hov.groupName ), hov.modelPath )
					}
				}
			}
		}
		else
		{
			s_custom.builderLastHoverId = -1
			FS_UpdateBuilderAimOrb( owner, <0,0,0>, false )
		}
	}
}

void function FS_SyncBuilderPlayerHands( entity player, bool enable )
{
	if( !IsValid( player ) || !player.IsPlayer() ) return
	FS_PlayerState st = FS_GetState( player )
	if( enable )
	{
		if( !st.adminObs )
		{
			try { player.HolsterWeapon() } catch( eH ) {}
			try { player.LockWeaponChange() } catch( eL ) {}
			try { player.Server_TurnOffhandWeaponsDisabledOn() } catch( eO ) {}
		}
		if( player.GetMeleeDisabled() == 0 )
			try { player.SetMeleeDisabled() } catch( eM1 ) {}
	}
	else
	{
		while( player.GetMeleeDisabled() > 0 )
		{
			try { player.ClearMeleeDisabled() } catch( eM2 ) { break }
		}
		if( !st.adminObs )
		{
			try { player.UnlockWeaponChange() } catch( eU ) {}
			try { player.Server_TurnOffhandWeaponsDisabledOff() } catch( eO2 ) {}
			if( IsAlive( player ) )
				try { player.DeployWeapon() } catch( eDp ) {}
		}
	}
}

void function FS_BuilderBookmarkCurrentProp( entity player )
{
	if( !FS_IsOwner( player ) ) return
	FS_StudioProp ornull sp = FS_FindAimedStudioProp( player, ( s_custom.builderPreviewIds.len() > 1 ) )
	if( sp == null && s_custom.builderPreviewId != -1 )
	{
		foreach( FS_StudioProp pSp in s_custom.studioProps )
		{
			if( pSp.id == s_custom.builderPreviewId && IsValid( pSp.prop ) ) { sp = pSp; break }
		}
	}
	if( sp == null ) { s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "FAVORITES", "Aim at a Studio prop to save!" ); return }
	FS_StudioProp s = expect FS_StudioProp( sp )

	string catLabel = "CUSTOM"
	array<FS_BuilderCat> cats = FS_GetBuilderCategories()
	if( s.id == s_custom.builderPreviewId && s_custom.builderCatIdx >= 0 && s_custom.builderCatIdx < cats.len() )
	{
		catLabel = cats[ s_custom.builderCatIdx ].name
	}
	else
	{
		foreach( FS_BuilderCat bc in cats )
		{
			foreach( asset ba in bc.models )
			{
				if( string( ba ).tolower() == s.modelPath.tolower() ) { catLabel = bc.name; break }
			}
			if( catLabel != "CUSTOM" ) break
		}
	}

	vector o = s.prop.GetOrigin()
	vector a = s.prop.GetAngles()
	string glowInfo = s.hasGlow ? format( "true <%.2f, %.2f, %.2f> %.1f", s.glowColor.x, s.glowColor.y, s.glowColor.z, s.glowMul ) : "false"
	string metaLine = format( "// FAV | CAT: %s | MODEL: %s | POS: <%.1f, %.1f, %.1f> | ANG: <%.1f, %.1f, %.1f> | SCALE: %.3f | SKIN: %d | COLOR: \"%s\" | SOLID: %s | SPIN: %.1f | FX: %d | ALPHA: %d | GLOW: %s",
		catLabel, s.modelPath, o.x, o.y, o.z, a.x, a.y, a.z, s.scale, s.skin, s.colorStr, s.isSolid ? "true" : "false", s.spinSpeed, s.fxType, s.alpha, glowInfo )
	string spawnLine = ""
	if( s.hasGlow )
	{
		spawnLine = format( "FS_SpawnPermanentProp( $\"%s\", <%.1f, %.1f, %.1f>, <%.1f, %.1f, %.1f>, %.3f, %d, \"%s\", %s, %.1f, %d, %d, true, <%.2f, %.2f, %.2f>, %.1f )",
			s.modelPath, o.x, o.y, o.z, a.x, a.y, a.z, s.scale, s.skin, s.colorStr, s.isSolid ? "true" : "false", s.spinSpeed, s.fxType, s.alpha, s.glowColor.x, s.glowColor.y, s.glowColor.z, s.glowMul )
	}
	else
	{
		spawnLine = format( "FS_SpawnPermanentProp( $\"%s\", <%.1f, %.1f, %.1f>, <%.1f, %.1f, %.1f>, %.3f, %d, \"%s\", %s, %.1f, %d, %d )",
			s.modelPath, o.x, o.y, o.z, a.x, a.y, a.z, s.scale, s.skin, s.colorStr, s.isSolid ? "true" : "false", s.spinSpeed, s.fxType, s.alpha )
	}
	string fullEntry = metaLine + "\n" + spawnLine
	string favKey = s.id.tostring() + "|" + s.modelPath
	int foundIdx = -1
	for( int i = 0; i < s_custom.builderFavKeys.len(); i++ )
	{
		if( s_custom.builderFavKeys[i] == favKey ) { foundIdx = i; break }
	}
	bool updated = false
	if( foundIdx != -1 )
	{
		s_custom.builderFavEntries[ foundIdx ] = fullEntry
		updated = true
	}
	else
	{
		s_custom.builderFavKeys.append( favKey )
		s_custom.builderFavEntries.append( fullEntry )
		foundIdx = s_custom.builderFavEntries.len() - 1
	}

	DevTextBufferClear()
	DevTextBufferWrite( "// BUILDER FAVORITES (Saved with SPACE in Live Builder)\n" )
	DevTextBufferWrite( "// File: platform/scripts/vscripts/builder_favorites.txt\n" )
	foreach( string entry in s_custom.builderFavEntries )
	{
		DevTextBufferWrite( entry + "\n" )
	}
	DevTextBufferDumpToFile( "scripts/vscripts/builder_favorites.txt" )

	string tag = updated ? "UPDATED" : "SAVED"
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, format( "FAV #%d %s (%s)", foundIdx + 1, tag, catLabel ), s.modelPath )
	FS_TTV_Notice( player, format( "[FAV #%d %s] %s -> scripts/vscripts/builder_favorites.txt", foundIdx + 1, tag, s.modelPath ), true )
}

void function FS_BuilderSearchJumpCurrent( entity player )
{
	int total = s_custom.builderSearchModels.len()
	if( total == 0 ) return
	int idx = clamp( s_custom.builderSearchPos, 0, total - 1 ).tointeger()
	s_custom.builderSearchPos = idx
	s_custom.builderCatIdx = s_custom.builderSearchCatIdx[ idx ]
	s_custom.builderItemIdx = s_custom.builderSearchItemIdx[ idx ]
	s_custom.builderCarrySelected = false
	FS_BuilderSpawnBrowserModel( player )
	string catNm = s_custom.builderSearchCatNames[ idx ]
	string mPath = s_custom.builderSearchModels[ idx ]
	FS_BuilderHUD( player, format( "BFIND %d/%d [%s]", idx + 1, total, catNm ), mPath )
	FS_TTV_Notice( player, format( "[BFIND %d/%d] [%s] %s", idx + 1, total, catNm, mPath ), true )
}

void function FS_BuilderSearchRun( entity player, string rawQuery, bool stepOnly, int stepDir )
{
	if( !FS_IsOwner( player ) ) return
	string q = strip( rawQuery ).tolower()

	if( stepOnly || q == "" || q == "next" || q == "n" || q == "prev" || q == "p" )
	{
		int total = s_custom.builderSearchModels.len()
		if( total == 0 )
		{
			FS_TTV_Notice( player, "[BFIND] Usage: /bfind <word> (ex: /bfind neon, /bfind tree) | /bnext | /bprev | /bfind #<num>", true )
			return
		}
		int dir = stepOnly ? stepDir : ( ( q == "prev" || q == "p" ) ? -1 : 1 )
		s_custom.builderSearchPos = ( ( s_custom.builderSearchPos + dir ) % total + total ) % total
		FS_BuilderSearchJumpCurrent( player )
		return
	}

	if( q.len() >= 2 && q.slice( 0, 1 ) == "#" && s_custom.builderSearchModels.len() > 0 )
	{
		string numStr = q.slice( 1 )
		bool isNum = true
		for( int i = 0; i < numStr.len(); i++ )
		{
			int ch = expect int( numStr[i] )
			if( ch < '0' || ch > '9' ) { isNum = false; break }
		}
		if( isNum )
		{
			s_custom.builderSearchPos = clamp( numStr.tointeger() - 1, 0, s_custom.builderSearchModels.len() - 1 ).tointeger()
			FS_BuilderSearchJumpCurrent( player )
			return
		}
	}

	array<string> rawTerms = split( q, " " )
	array<string> terms = []
	foreach( string t in rawTerms )
	{
		if( t != "" ) terms.append( t )
	}
	if( terms.len() == 0 ) return

	s_custom.builderSearchQuery = q
	s_custom.builderSearchCatIdx.clear()
	s_custom.builderSearchItemIdx.clear()
	s_custom.builderSearchCatNames.clear()
	s_custom.builderSearchModels.clear()
	s_custom.builderSearchPos = 0

	array<FS_BuilderCat> cats = FS_GetBuilderCategories()
	for( int ci = 0; ci < cats.len(); ci++ )
	{
		FS_BuilderCat c = cats[ ci ]
		for( int mi = 0; mi < c.models.len(); mi++ )
		{
			string mp = string( c.models[ mi ] )
			string hay = ( c.name + " " + mp ).tolower()
			bool ok = true
			foreach( string t in terms )
			{
				if( hay.find( t ) == -1 ) { ok = false; break }
			}
			if( ok )
			{
				s_custom.builderSearchCatIdx.append( ci )
				s_custom.builderSearchItemIdx.append( mi )
				s_custom.builderSearchCatNames.append( c.name )
				s_custom.builderSearchModels.append( mp )
			}
		}
	}

	int total = s_custom.builderSearchModels.len()
	if( total == 0 )
	{
		FS_BuilderHUD( player, "BFIND: 0 MATCHES", q )
		FS_TTV_Notice( player, format( "[BFIND] Nothing found for \"%s\"", q ), true )
		return
	}

	FS_BuilderSearchJumpCurrent( player )
	int showMax = minint( 6, total )
	string results = ""
	for( int i = 0; i < showMax; i++ )
		results += format( "#%d [%s] %s\n", i + 1, s_custom.builderSearchCatNames[ i ], s_custom.builderSearchModels[ i ] )
	if( total > showMax )
		results += format( "[BFIND] +%d more. Use /bnext (/bn), /bprev (/bp) or /bfind #<num>", total - showMax )
	FS_TTV_Notice( player, results, true )
}

bool function ClientCommand_BuilderFind( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	string q = ""
	foreach( string a in args )
	{
		if( a == "" ) continue
		if( q != "" ) q += " "
		q += a
	}
	FS_BuilderSearchRun( player, q, false, 1 )
	return true
}

bool function ClientCommand_BuilderFindNext( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	FS_BuilderSearchRun( player, "", true, 1 )
	return true
}

bool function ClientCommand_BuilderFindPrev( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	FS_BuilderSearchRun( player, "", true, -1 )
	return true
}

bool function ClientCommand_BuilderFavSave( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	FS_BuilderBookmarkCurrentProp( player )
	return true
}

bool function ClientCommand_AdminWH( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.adminGlobalWH = false
	Message( player, "PRIVATE WH DISABLED", "Not supported cleanly on vanilla R5R client", 3 )
	FS_TTV_Notice( player, "[ADMIN] Private WH is disabled (vanilla R5R client has no clean ghost-free outline RPC).", true )
	return true
}

bool function ClientCommand_BuilderGroup( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( args.len() == 0 ) { FS_TTV_Notice( player, "[GROUP] Active = " + s_custom.builderActiveGroup, true ); return true }
	string g = FS_SanitizeName( args[0], "default" )
	s_custom.builderActiveGroup = g
	int cnt = FS_GetGroupProps( g ).len()
	FS_BuilderHUD( player, "ACTIVE GROUP: " + g, format( "%d props in this group", cnt ) )
	FS_TTV_Notice( player, format( "[GROUP] Active group -> %s (%d props)", g, cnt ), true )
	return true
}

bool function ClientCommand_BuilderGroupsList( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	table<string, int> counts = {}
	table<string, bool> hidden = {}
	foreach( FS_StudioProp sp in s_custom.studioProps )
	{
		if( FS_IsBuilderPreviewId( sp.id ) ) continue
		string g = ( sp.groupName == "" ) ? "default" : sp.groupName
		if( !( g in counts ) ) { counts[ g ] <- 0; hidden[ g ] <- sp.isHidden }
		counts[ g ] = counts[ g ] + 1
	}
	if( counts.len() == 0 ) { FS_TTV_Notice( player, "[GROUPS] No locked props yet. Active = " + s_custom.builderActiveGroup, true ); return true }
	string msg = "Active=" + s_custom.builderActiveGroup + ( s_custom.builderGroupSelectMode ? format( " | Selected=%s", s_custom.builderSelectedGroup ) : "" )
	foreach( string g, int c in counts ) msg += format( " | %s:%d%s", g, c, hidden[g] ? "(HID)" : "" )
	FS_TTV_Notice( player, "[GROUPS] " + msg, true )
	return true
}

bool function ClientCommand_BuilderGroupDel( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	string g = ( args.len() > 0 ) ? FS_SanitizeName( args[0], s_custom.builderActiveGroup ) : FS_ResolveTargetGroup( args, 0 )
	int delCnt = 0
	s_custom.builderRedoStack.clear()
	int batchId = ++s_custom.builderUndoBatchSeq
	for( int i = s_custom.studioProps.len() - 1; i >= 0; i-- )
	{
		FS_StudioProp sp = s_custom.studioProps[i]
		if( FS_IsBuilderPreviewId( sp.id ) ) continue
		string gn = ( sp.groupName == "" ) ? "default" : sp.groupName
		if( gn == g )
		{
			FS_PushBuilderUndoRaw( sp, "delete", batchId )
			FS_DestroyPropAtStudioIdx( i )
			delCnt++
		}
	}
	if( s_custom.builderSelectedGroup == g )
	{
		s_custom.builderGroupSelectMode = false
		s_custom.builderSelectedGroup = ""
	}
	FS_WriteStudioExportFile()
	FS_BuilderHUD( player, "GROUP DELETED: " + g, format( "Removed %d props (Ctrl+Z=Undo)", delCnt ) )
	FS_TTV_Notice( player, format( "[GROUP] Deleted %d props from %s (Ctrl+Z=Undo)", delCnt, g ), true )
	return true
}

bool function ClientCommand_BuilderGroupVis( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	string g = ( args.len() > 0 ) ? FS_SanitizeName( args[0], s_custom.builderActiveGroup ) : FS_ResolveTargetGroup( args, 0 )
	bool wantHide = false
	bool foundAny = false
	foreach( FS_StudioProp sp in s_custom.studioProps )
	{
		string gn = ( sp.groupName == "" ) ? "default" : sp.groupName
		if( !FS_IsBuilderPreviewId( sp.id ) && gn == g ) { wantHide = !sp.isHidden; foundAny = true; break }
	}
	if( !foundAny ) { FS_TTV_Notice( player, "[GROUP] Not found: " + g, true ); return true }
	int cnt = 0
	foreach( FS_StudioProp sp in s_custom.studioProps )
	{
		string gn = ( sp.groupName == "" ) ? "default" : sp.groupName
		if( FS_IsBuilderPreviewId( sp.id ) || gn != g ) continue
		sp.isHidden = wantHide
		if( IsValid( sp.prop ) )
		{
			if( wantHide ) { sp.prop.Hide(); sp.prop.NotSolid() }
			else { sp.prop.Show(); if( sp.isSolid ) FS_RespawnStudioProp( sp ) }
		}
		if( IsValid( sp.fx ) ) { if( wantHide ) sp.fx.Hide(); else sp.fx.Show() }
		cnt++
	}
	FS_BuilderHUD( player, format( "GROUP %s: %s", g, wantHide ? "HIDDEN" : "VISIBLE" ), format( "%d props", cnt ) )
	return true
}

bool function ClientCommand_BuilderGroupMove( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	if( args.len() >= 3 )
	{
		return ClientCommand_BuilderGroupShift( player, args )
	}
	string g = FS_SanitizeName( args[0], "default" )
	FS_StudioProp ornull spOr = FS_GetSelectedStudioProp()
	if( spOr == null ) spOr = FS_FindAimedStudioProp( player, false, 0 )
	if( spOr == null ) return true
	FS_StudioProp s = expect FS_StudioProp( spOr )
	FS_PushBuilderUndo( s, "state", false )
	s.isBuiltin = false
	s.groupName = g
	FS_RefreshGroupSelectionVisuals()
	FS_WriteStudioExportFile()
	FS_BuilderHUD( player, format( "#%d -> grp:%s", s.id, g ), s.modelPath )
	return true
}

bool function ClientCommand_BuilderHeight( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.builderHeightOffset = ( args.len() > 0 ) ? clamp( args[0].tofloat(), -300.0, 300.0 ) : 0.0
	s_custom.builderRowAnchorPos = <0, 0, 0>
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, "SPAWN HEIGHT", format( "%.0fu", s_custom.builderHeightOffset ) )
	if( s_custom.builderPreviewIds.len() > 0 ) FS_BuilderSpawnBrowserModel( player )
	return true
}

bool function ClientCommand_BuilderWallDist( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.builderWallPullback = ( args.len() > 0 ) ? clamp( args[0].tofloat(), -40.0, 200.0 ) : 18.0
	s_custom.builderRowAnchorPos = <0, 0, 0>
	s_custom.nextBuilderHudMsg = 0.0
	FS_BuilderHUD( player, "WALL PULLBACK", format( "%.0fu", s_custom.builderWallPullback ) )
	if( s_custom.builderPreviewIds.len() > 0 ) FS_BuilderSpawnBrowserModel( player )
	return true
}

bool function ClientCommand_FSKey( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	string k = args[0].tolower()

	if( k == "build_on" || k == "build_off" || k == "eq" || k == "=" )
	{
		if( k == "build_on" ) s_custom.builderPaletteMode = true
		else if( k == "build_off" ) s_custom.builderPaletteMode = false
		else s_custom.builderPaletteMode = !s_custom.builderPaletteMode

		s_custom.builderTwoPtStep = 0
		s_custom.builderTwoPtPropId = -1
		s_custom.builderTwoPtHasPlacedFirst = false
		s_custom.builderTwoPtCurGroup = ""
		s_custom.builderTwoPtAnchorHistory.clear()
		s_custom.builderTwoPtRedoAnchors.clear()
		FS_ClearTwoPtOrbs()
		s_custom.builderWallStep = 0
		FS_ClearWallOrbs()
		s_custom.builderGroupSelectMode = false
		s_custom.builderSelectedGroup = ""
		FS_RefreshGroupSelectionVisuals()

		if( s_custom.builderPaletteMode )
		{
			s_custom.builderMagnet = false
			s_custom.builderCarrySelected = false
			FS_SyncBuilderPlayerHands( player, true )
		}
		else
		{
			if( s_custom.builderFineTune )
			{
				s_custom.builderFineTune = false
				if( IsAlive( player ) ) player.SetPhysics( FS_GetState( player ).adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
			}
			s_custom.builderMagnet = false
			s_custom.builderCarrySelected = false
			s_custom.builderShowSolidDebug = false
			FS_RefreshBuilderDebugVisuals( player )
			FS_UpdateBuilderAimOrb( player, <0,0,0>, false )
			FS_ClearBuilderPreviews()
			s_custom.builderSelectSkip = 0
			s_custom.builderRowAnchorPos = <0, 0, 0>
			FS_SyncBuilderPlayerHands( player, false )
		}

		string modeName = s_custom.builderPaletteMode ? "BUILDER MODE ON" : "ADMIN MODE ON"
		string desc = s_custom.builderPaletteMode ? "Ctrl+Z=Undo | LALT+9=2PtFit | H=Flush | B=Height/Dist | LMB=FineTune" : "P NC  O God  - Invis  H WH  Y Watch  U/F10 Play  ] Clear  0 Stop"
		LocalEventMsg( player, "#FS_NULL", modeName + "  |  " + desc, 9.0 )
		return true
	}

	if( k == "p" ) return ClientCommand_adminnoclip( player, [] )
	if( k == "o" ) return ClientCommand_God( player, [] )
	if( k == "0" ) return ClientCommand_FunStop( player, [] )
	if( k == "invis" || k == "minus" )
	{
		FS_PlayerState st = FS_GetState( player )
		st.adminInvis = !st.adminInvis
		if( st.adminInvis )
		{
			player.MakeInvisible(); FS_ClearAdminHighlight( player )
			FS_RebalanceCombatRealms( true )
		}
		else
		{
			player.MakeVisible(); FS_RefreshPlayerHighlight( player )
			if( !st.adminObs && !st.adminGod && !st.adminNoclip && !st.adminRealmExcluded )
				FS_RebalanceCombatRealms( false )
		}
		Message( player, "INVISIBILITY", st.adminInvis ? "ON (Hidden)" : "OFF (Visible)", 2 )
		return true
	}

	if( !s_custom.builderPaletteMode )
	{
		switch( k )
		{
			case "wh": return ClientCommand_AdminWH( player, [] )
			case "y": return ClientCommand_AdminWatchAll( player, [] )
			case "u": return ClientCommand_AdminPlay( player, [] )
			case "k": return ClientCommand_AdminDecor( player, [] )
			case "l": return ClientCommand_AdminDoors( player, [] )
			case "rbr": return ClientCommand_SwarmClear( player, [] )
		}
		return true
	}

	switch( k )
	{
		case "two_pt":
			FS_ToggleTwoPtMode( player )
			return true
		case "wall_tile":
			FS_ToggleWallTilerMode( player )
			return true
		case "undo":
			FS_BuilderUndo( player )
			return true
		case "redo":
			FS_BuilderRedo( player )
			return true
		case "cat_up":
			s_custom.builderGroupSelectMode = false
			s_custom.builderSelectedGroup = ""
			FS_RefreshGroupSelectionVisuals()
			s_custom.builderCatIdx--
			s_custom.builderItemIdx = 0
			s_custom.builderSelectSkip = 0
			s_custom.builderCarrySelected = false
			s_custom.builderMagnet = false
			FS_BuilderSpawnBrowserModel( player )
			break
		case "cat_dn":
			s_custom.builderGroupSelectMode = false
			s_custom.builderSelectedGroup = ""
			FS_RefreshGroupSelectionVisuals()
			s_custom.builderCatIdx++
			s_custom.builderItemIdx = 0
			s_custom.builderSelectSkip = 0
			s_custom.builderCarrySelected = false
			s_custom.builderMagnet = false
			FS_BuilderSpawnBrowserModel( player )
			break
		case "next":
			s_custom.builderGroupSelectMode = false
			s_custom.builderSelectedGroup = ""
			FS_RefreshGroupSelectionVisuals()
			s_custom.builderItemIdx += s_custom.builderBrowseStep
			s_custom.builderSelectSkip = 0
			s_custom.builderCarrySelected = false
			s_custom.builderMagnet = false
			FS_BuilderSpawnBrowserModel( player )
			break
		case "prev":
			s_custom.builderGroupSelectMode = false
			s_custom.builderSelectedGroup = ""
			FS_RefreshGroupSelectionVisuals()
			s_custom.builderItemIdx -= s_custom.builderBrowseStep
			s_custom.builderSelectSkip = 0
			s_custom.builderCarrySelected = false
			s_custom.builderMagnet = false
			FS_BuilderSpawnBrowserModel( player )
			break
		case "step_mode":
		case "tab":
			if( s_custom.builderWallStep > 0 )
			{
				s_custom.builderWallFlipFace = !s_custom.builderWallFlipFace
				s_custom.nextBuilderHudMsg = 0.0
				FS_BuilderHUD( player, "WALL FACE FLIP: " + ( s_custom.builderWallFlipFace ? "REVERSED (-N)" : "NORMAL (+N)" ), "Re-tile if backside was dark/invisible | F=Rot90" )
				return true
			}
			if( s_custom.builderTwoPtStep > 0 )
			{
				s_custom.builderTwoPtSpaced = !s_custom.builderTwoPtSpaced
				string mTag = s_custom.builderTwoPtSpaced ? "SPACED (Keep Scale)" : "STRETCH / LINK"
				string cntS = ( s_custom.builderTwoPtCount == 0 ) ? "AUTO" : s_custom.builderTwoPtCount.tostring()
				s_custom.nextBuilderHudMsg = 0.0
				FS_BuilderHUD( player, "2-PT MODE: " + mTag, format( "Links=%s | Sag=%.0fu | Gap=%.0fu (LALT+Wheel)", cntS, s_custom.builderTwoPtSag, s_custom.builderTwoPtGap ) )
				return true
			}
			if( s_custom.builderBrowseStep == 1 ) s_custom.builderBrowseStep = 3
			else if( s_custom.builderBrowseStep == 3 ) s_custom.builderBrowseStep = 5
			else if( s_custom.builderBrowseStep == 5 ) s_custom.builderBrowseStep = 10
			else s_custom.builderBrowseStep = 1
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, format( "ROW SHOWCASE: x%d", s_custom.builderBrowseStep ), "Showing " + s_custom.builderBrowseStep.tostring() + " props (1 -> 3 -> 5 -> 10)" )
			FS_TTV_Notice( player, format( "[BUILDER] Row showcase = x%d props", s_custom.builderBrowseStep ), true )
			if( s_custom.builderPaletteMode ) FS_BuilderSpawnBrowserModel( player )
			else Message( player, format( "ROW SHOWCASE: x%d", s_custom.builderBrowseStep ), "Press = then Arrows to spawn " + s_custom.builderBrowseStep.tostring() + " in a line", 2.5 )
			break
		case "fav":
		case "space":
			FS_BuilderBookmarkCurrentProp( player )
			break
		case "wm1": s_custom.builderWheelMode = 1; s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "WHEEL MODE", "1: SIZE (0.005x..1000x)" ); break
		case "wm2": s_custom.builderWheelMode = 2; s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "WHEEL MODE", "2: ROTATE YAW" ); break
		case "wm3": s_custom.builderWheelMode = 3; s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "WHEEL MODE", "3: TILT PITCH" ); break
		case "wm4": s_custom.builderWheelMode = 4; s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "WHEEL MODE", "4: TILT ROLL" ); break
		case "wm5": s_custom.builderWheelMode = 5; s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "WHEEL MODE", "5: COLOR (or /rgb R G B)" ); break
		case "wm6": s_custom.builderWheelMode = 6; s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "WHEEL MODE", "6: GLOW (No WH)" ); break
		case "wm7": s_custom.builderWheelMode = 7; s_custom.nextBuilderHudMsg = 0.0; FS_BuilderHUD( player, "WHEEL MODE", "7: ALPHA (TransAlpha)" ); break
		case "wm8":
			s_custom.builderWheelMode = 8
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, "WHEEL MODE 8 (B)", format( "HEIGHT=%.0fu | Shift+Wheel WALL=%.0fu", s_custom.builderHeightOffset, s_custom.builderWallPullback ) )
			FS_TTV_Notice( player, format( "[BUILDER] Mode 8 (B): Wheel=Height (%.0fu) | Shift+Wheel=WallDist (%.0fu)", s_custom.builderHeightOffset, s_custom.builderWallPullback ), true )
			break
		case "solid":
			if( s_custom.builderWallStep > 0 )
			{
				s_custom.builderWallRot90 = ( s_custom.builderWallRot90 + 1 ) % 2
				s_custom.nextBuilderHudMsg = 0.0
				FS_BuilderHUD( player, "WALL TILE ORIENTATION", ( s_custom.builderWallRot90 == 1 ) ? "ROTATED 90 DEG" : "DEFAULT (0 DEG)" )
				return true
			}
			return ClientCommand_StudioSolid( player, [] )
		case "solid_view":
			s_custom.builderShowSolidDebug = !s_custom.builderShowSolidDebug
			FS_RefreshBuilderDebugVisuals( player )
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, "SOLID DEBUG VIEW", s_custom.builderShowSolidDebug ? "ON (Red=Solid + 8 Hitbox Corners)" : "OFF" )
			break
		case "sticky":
		{
			if( s_custom.builderTwoPtStep > 0 && !player.IsInputCommandHeld( IN_OFFHAND4 ) )
			{
				s_custom.builderTwoPtColorCycle = ( s_custom.builderTwoPtColorCycle + 1 ) % 5
				s_custom.nextBuilderHudMsg = 0.0
				FS_BuilderHUD( player, "2-PT COLOR CYCLE: " + FS_TwoPtColorCycleName( s_custom.builderTwoPtColorCycle ), "C=Next Palette | 8=Add Prop Pattern" )
				return true
			}
			if( player.IsInputCommandHeld( IN_OFFHAND4 ) )
			{
				FS_PasteStyleAction( player, player.IsInputCommandHeld( IN_SPEED ) )
				return true
			}
			FS_StudioProp ornull stOr = FS_FindAimedStudioProp( player, false, s_custom.builderSelectSkip )
			if( stOr == null ) stOr = FS_GetSelectedStudioProp()
			bool copiedNew = false
			if( stOr != null )
			{
				FS_StudioProp stP = expect FS_StudioProp( stOr )
				if( !s_custom.builderHasCopiedStyle || stP.id != s_custom.builderLastCopiedId ) copiedNew = true
				s_custom.builderLastCopiedId = stP.id
				s_custom.builderHasCopiedStyle = true
				s_custom.builderStickyScale = stP.scale
				s_custom.builderStickyColor = stP.colorStr
				s_custom.builderStickyGlow = stP.hasGlow
				s_custom.builderStickyGlowColor = stP.glowColor
				s_custom.builderStickyGlowMul = stP.glowMul
				s_custom.builderStickyAlpha = stP.alpha
				s_custom.builderStickySkin = stP.skin
				s_custom.builderStickySpin = stP.spinSpeed
				s_custom.builderStickySpinAxis = stP.spinAxis
				s_custom.builderStickyFxType = stP.fxType
			}
			s_custom.builderStickyStyle = copiedNew ? true : !s_custom.builderStickyStyle
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, "STYLE COPIED | STICKY: " + ( s_custom.builderStickyStyle ? "ON" : "OFF" ), format( "Color %s | LALT+C=Paste (+Shift=WithScale)", s_custom.builderStickyColor ) )
			break
		}
		case "flip":
		{
			s_custom.builderMagnet = false
			s_custom.builderCarrySelected = false
			if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
			{
				if( player.IsInputCommandHeld( IN_OFFHAND4 ) ) FS_FlipGroupTilesInPlace( player, s_custom.builderSelectedGroup )
				else FS_ApplyGroupRotate( player, s_custom.builderSelectedGroup, <0, 0, 180.0>, false )
				break
			}
			FS_StudioProp ornull flOr = ( s_custom.builderPreviewIds.len() > 1 ) ? FS_FindAimedStudioProp( player, true ) : FS_GetSelectedStudioProp()
			if( flOr == null ) flOr = FS_GetSelectedStudioProp()
			if( flOr != null )
			{
				FS_StudioProp fl = expect FS_StudioProp( flOr )
				FS_PushBuilderUndo( fl, "state", false )
				fl.isBuiltin = false
				vector fa = fl.prop.GetAngles()
				fl.prop.SetAngles( < fa.x, fa.y, fa.z + 180.0 > )
				if( fl.isSolid ) FS_RespawnStudioProp( fl )
				if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
				s_custom.nextBuilderHudMsg = 0.0
				FS_BuilderHUD( player, format( "FLIPPED 180 (#%d)", fl.id ), fl.modelPath )
			}
			break
		}
		case "rot90":
		{
			if( player.IsInputCommandHeld( IN_DUCK ) )
			{
				if( player.IsInputCommandHeld( IN_SPEED ) ) FS_BuilderRedo( player )
				else FS_BuilderUndo( player )
				return true
			}
			s_custom.builderMagnet = false
			s_custom.builderCarrySelected = false
			if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
			{
				FS_ApplyGroupRotate( player, s_custom.builderSelectedGroup, <0, 90.0, 0>, false )
				break
			}
			FS_StudioProp ornull r9Or = ( s_custom.builderPreviewIds.len() > 1 ) ? FS_FindAimedStudioProp( player, true, s_custom.builderSelectSkip ) : FS_GetSelectedStudioProp()
			if( r9Or == null ) r9Or = FS_GetSelectedStudioProp()
			if( r9Or != null )
			{
				FS_StudioProp r9 = expect FS_StudioProp( r9Or )
				FS_PushBuilderUndo( r9, "state", false )
				r9.isBuiltin = false
				vector ra = r9.prop.GetAngles()
				r9.prop.SetAngles( < ra.x, ra.y + 90.0, ra.z > )
				if( r9.isSolid ) FS_RespawnStudioProp( r9 )
				if( s_custom.builderShowSolidDebug ) FS_RefreshBuilderDebugVisuals( player )
				s_custom.builderSelectSkip = 0
				s_custom.nextBuilderHudMsg = 0.0
				FS_BuilderHUD( player, format( "ROTATED +90 (#%d)", r9.id ), format( "Yaw %.1f", ra.y + 90.0 ) )
			}
			break
		}
		case "sel_next":
		{
			s_custom.builderMagnet = false
			s_custom.builderCarrySelected = false
			s_custom.builderSelectSkip++
			FS_StudioProp ornull cycOr = FS_FindAimedStudioProp( player, false, s_custom.builderSelectSkip )
			if( cycOr != null )
			{
				FS_StudioProp cyc = expect FS_StudioProp( cycOr )
				if( !FS_IsBuilderPreviewId( cyc.id ) ) FS_ClearBuilderPreviews()
				s_custom.selectedStudioId = cyc.id
				s_custom.nextBuilderHudMsg = 0.0
				FS_BuilderHUD( player, format( "CYCLE #%d [%s]", cyc.id, cyc.isSolid ? "SOLID:ON" : "SOLID:OFF" ), cyc.modelPath )
			}
			break
		}
		case "realm_vis":
			s_custom.bBuilderRealmOnly = !s_custom.bBuilderRealmOnly
			foreach( FS_StudioProp sp in s_custom.studioProps ) FS_ApplyBuilderRealms( sp.prop, player )
			s_custom.nextBuilderHudMsg = 0.0
			FS_BuilderHUD( player, "BUILDER VISIBILITY", s_custom.bBuilderRealmOnly ? "CURRENT REALM ONLY" : "ALL REALMS" )
			break
		case "fx":
		{
			FS_StudioProp ornull spFx = FS_GetSelectedStudioProp()
			int nextFx = 1
			if( spFx != null )
			{
				FS_StudioProp spObj = expect FS_StudioProp( spFx )
				nextFx = ( spObj.fxType + 1 ) % 5
			}
			return ClientCommand_StudioFX( player, [ nextFx.tostring() ] )
		}
		case "spin": return ClientCommand_StudioSpin( player, [] )
		case "8":
			if( s_custom.builderTwoPtStep >= 2 && !player.IsInputCommandHeld( IN_OFFHAND4 ) )
			{
				if( player.IsInputCommandHeld( IN_SPEED ) ) FS_TwoPtClearPattern( player )
				else FS_TwoPtTogglePatternProp( player )
				return true
			}
			if( player.IsInputCommandHeld( IN_OFFHAND4 ) )
			{
				FS_ToggleWallTilerMode( player )
				return true
			}
			if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
			{
				FS_CloneStudioGroup( player, s_custom.builderSelectedGroup, true )
				return true
			}
			return ClientCommand_StudioDup( player, [] )
		case "9":
			if( player.IsInputCommandHeld( IN_OFFHAND4 ) )
			{
				FS_ToggleTwoPtMode( player )
				return true
			}
			if( player.IsInputCommandHeld( IN_SPEED ) )
			{
				FS_ToggleGroupSelectUnderAim( player )
				return true
			}
			s_custom.builderGroupSelectMode = false
			s_custom.builderSelectedGroup = ""
			FS_RefreshGroupSelectionVisuals()
			s_custom.builderMagnet = false
			s_custom.builderCarrySelected = false
			return ClientCommand_StudioSelect( player, [] )
		case "magnet":
		case "y":
			s_custom.builderMagnet = !s_custom.builderMagnet
			if( s_custom.builderMagnet )
			{
				if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
				{
					array<FS_StudioProp> grpM = FS_GetGroupProps( s_custom.builderSelectedGroup )
					FS_PushGroupUndo( grpM, false, "" )
					s_custom.builderCarrySelected = true
				}
				else
				{
					FS_StudioProp ornull magOr = FS_GetSelectedStudioProp()
					if( magOr != null )
					{
						FS_StudioProp magS = expect FS_StudioProp( magOr )
						FS_PushBuilderUndo( magS, "state", false )
					}
					if( s_custom.builderPreviewId == -1 && s_custom.selectedStudioId != -1 ) s_custom.builderCarrySelected = true
				}
				if( s_custom.builderFineTune )
				{
					s_custom.builderFineTune = false
					if( IsAlive( player ) ) player.SetPhysics( FS_GetState( player ).adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK )
				}
			}
			else s_custom.builderCarrySelected = false
			Message( player, "AUTO-SNAP MAGNET", s_custom.builderMagnet ? "ON (Y/Ctrl+Z to drop/undo)" : "OFF", 2.5 )
			break
		case "snap_now":
		case "h":
			return ClientCommand_StudioHere( player, [] )
		case "place":
		{
			if( s_custom.builderWallStep > 0 )
			{
				s_custom.builderWallStep = 0
				FS_ClearWallOrbs()
				FS_WriteStudioExportFile()
				s_custom.nextBuilderHudMsg = 0.0
				FS_BuilderHUD( player, "WALL TILER DONE", "Saved to studio_export.txt!" )
				return true
			}
			if( s_custom.builderTwoPtStep > 0 )
			{
				s_custom.builderTwoPtStep = 0
				s_custom.builderTwoPtPropId = -1
				s_custom.builderTwoPtHasPlacedFirst = false
				s_custom.builderTwoPtCurGroup = ""
				s_custom.builderTwoPtAnchorHistory.clear()
				s_custom.builderTwoPtRedoAnchors.clear()
				FS_ClearTwoPtOrbs()
				FS_WriteStudioExportFile()
				s_custom.nextBuilderHudMsg = 0.0
				FS_BuilderHUD( player, "2-PT CHAIN DONE", "Chain locked & saved to studio_export.txt!" )
				return true
			}
			if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
			{
				s_custom.builderMagnet = false
				s_custom.builderCarrySelected = false
				if( s_custom.builderFineTune ) { s_custom.builderFineTune = false; if( IsAlive( player ) ) player.SetPhysics( FS_GetState( player ).adminNoclip ? MOVETYPE_NOCLIP : MOVETYPE_WALK ) }
				array<FS_StudioProp> lProps = FS_GetGroupProps( s_custom.builderSelectedGroup )
				foreach( FS_StudioProp lp in lProps ) { if( lp.isSolid ) FS_RespawnStudioProp( lp ) }
				FS_WriteStudioExportFile()
				s_custom.nextBuilderHudMsg = 0.0
				FS_BuilderHUD( player, format( "LOCKED GROUP [%s]", s_custom.builderSelectedGroup ), format( "Saved %d props to studio_export.txt", lProps.len() ) )
				return true
			}
			s_custom.builderMagnet = false
			s_custom.builderCarrySelected = false
			FS_BuilderLockCurrentProp( player )
			FS_StudioProp ornull pLock = FS_GetSelectedStudioProp()
			if( pLock != null )
			{
				FS_StudioProp sLock = expect FS_StudioProp( pLock )
				FS_PushBuilderSpawnUndo( sLock )
			}
			break
		}
		case "wup":
			FS_BuilderWheelAction( player, 1 )
			break
		case "wdn":
			FS_BuilderWheelAction( player, -1 )
			break
		case "u": return ClientCommand_StudioNudge( player, [ "u", s_custom.builderNudgeStep.tostring() ] )
		case "i": return ClientCommand_StudioNudge( player, [ "f", s_custom.builderNudgeStep.tostring() ] )
		case "k": return ClientCommand_StudioNudge( player, [ "b", s_custom.builderNudgeStep.tostring() ] )
		case "j": return ClientCommand_StudioNudge( player, [ "l", s_custom.builderNudgeStep.tostring() ] )
		case "l": return ClientCommand_StudioNudge( player, [ "r", s_custom.builderNudgeStep.tostring() ] )
		case "lbr": return ClientCommand_StudioRot( player, [ ( -s_custom.builderRotStep ).tostring() ] )
		case "rbr": return ClientCommand_StudioRot( player, [ s_custom.builderRotStep.tostring() ] )
		case "semi": return ClientCommand_StudioSkin( player, [] )
		case "apos": return ClientCommand_StudioSpin( player, [ "axis" ] )
		case "dot":
		{
			if( s_custom.builderNudgeStep < 10.0 ) { s_custom.builderNudgeStep = 25.0; s_custom.builderRotStep = 15.0; s_custom.builderScaleStep = 0.25 }
			else if( s_custom.builderNudgeStep < 50.0 ) { s_custom.builderNudgeStep = 100.0; s_custom.builderRotStep = 45.0; s_custom.builderScaleStep = 0.50 }
			else { s_custom.builderNudgeStep = 5.0; s_custom.builderRotStep = 5.0; s_custom.builderScaleStep = 0.10 }
			s_custom.nextBuilderHudMsg = 0.0
			Message( player, "STUDIO STEP", format( "Move: %.0fu | Rot: %.0f deg", s_custom.builderNudgeStep, s_custom.builderRotStep ), 2.5 )
			break
		}
		case "del":
		case "slash":
			return ClientCommand_StudioDel( player, [] )
	}
	return true
}

// ============================================================================
// 2v2 TDM SEAMLESS PIPELINE
// ============================================================================
int function FS_TDM_AllocRealmSlot() { for( int i = 0; i < s_custom.usedTdmRealms.len(); i++ ) if( !s_custom.usedTdmRealms[ i ] ) { s_custom.usedTdmRealms[ i ] = true; return REALM_TDM_FIRST + i }; return -1 }
void function FS_TDM_FreeRealmSlot( int realm ) { int idx = realm - REALM_TDM_FIRST; if( idx >= 0 && idx < s_custom.usedTdmRealms.len() ) s_custom.usedTdmRealms[ idx ] = false }

array<FS_PlayerState> function FS_TDM_GetWaitingPlayers()
{
	array<FS_PlayerState> q = []
	foreach( string uid, FS_PlayerState st in s_custom.playersByUID )
	{
		if( st.labRealm != 0 || !IsValid( st.player ) || st.adminObs || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded || st.idleHidden || st.mode == MODE_SHADOWBAN ) continue
		if( st.wantsTDM && st.mode != MODE_TDM && st.activeTdmId == -1 ) q.append( st )
	}
	return q
}

void function FS_TDM_TickQueue( float now )
{
	array<string> expired = []
	foreach( string uid, float t in s_custom.autoFillCandidateEnd )
	{
		if( now >= t )
		{
			if( uid in s_custom.playersByUID )
			{
				FS_PlayerState cst = s_custom.playersByUID[ uid ]
				if( cst.labRealm == 0 && IsValid( cst.player ) && !cst.noAutoFill && !cst.adminObs && !cst.adminGod && !cst.adminInvis && !cst.adminNoclip && !cst.adminRealmExcluded && cst.mode == MODE_DM )
				{
					cst.wantsTDM = true; cst.tdmReturnMode = MODE_DM; cst.tdmAutoFilled = true; cst.lastAutoFilledTime = now
					cst.pendingAutoFillMsg = ""; cst.pendingAutoFillExpire = 0.0
				}
			}
			expired.append( uid )
		}
	}
	foreach( string u in expired ) delete s_custom.autoFillCandidateEnd[ u ]

	array<FS_PlayerState> waiting = FS_TDM_GetWaitingPlayers()
	if( waiting.len() >= 4 )
	{
		int realmSlot = FS_TDM_AllocRealmSlot()
		if( realmSlot != -1 )
		{
			waiting.randomize()
			array<FS_PlayerState> picked = [ waiting[0], waiting[1], waiting[2], waiting[3] ]
			s_custom.tdmQueueWaitStart = -1.0; FS_TDM_LaunchMatch( picked, realmSlot ); return
		}
	}
	if( waiting.len() == 0 ) { s_custom.tdmQueueWaitStart = -1.0; s_custom.autoFillCandidateEnd.clear(); return }
	if( s_custom.tdmQueueWaitStart < 0.0 ) s_custom.tdmQueueWaitStart = now

	if( waiting.len() < 4 && now >= s_custom.nextTdmInviteBroadcast )
	{
		s_custom.nextTdmInviteBroadcast = now + 45.0
		foreach( string uid, FS_PlayerState st in s_custom.playersByUID )
		{
			if( st.labRealm != 0 || !IsValid( st.player ) || st.wantsTDM || st.mode == MODE_TDM || st.hideTdmInvite || st.adminObs || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded ) continue
			Message( st.player, "2v2 TDM QUEUE", format( "%d/4 players ready! Type /tdm to join (/hidetdm to hide)", waiting.len() ), 4 )
		}
	}
	int needed = 4 - waiting.len()
	if( waiting.len() >= 2 && needed > 0 && ( now - s_custom.tdmQueueWaitStart ) >= 25.0 )
	{
		int activeCand = s_custom.autoFillCandidateEnd.len()
		if( activeCand < needed ) FS_TDM_PickAutoFillCandidates( needed - activeCand, now )
	}
}

int function FS_SortAutoFillFairness( FS_PlayerState a, FS_PlayerState b ) { if( a.lastAutoFilledTime < b.lastAutoFilledTime ) return -1; if( a.lastAutoFilledTime > b.lastAutoFilledTime ) return 1; return 0 }

void function FS_TDM_PickAutoFillCandidates( int needCount, float now )
{
	table<int, int> dmCountByRealm = {}; array<FS_PlayerState> eligible = []
	foreach( string uid, FS_PlayerState st in s_custom.playersByUID )
	{
		if( st.labRealm != 0 || !IsValid( st.player ) || !IsAlive( st.player ) || st.adminObs || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded || st.idleHidden ) continue
		if( st.mode == MODE_DM )
		{
			if( !( st.combatRealm in dmCountByRealm ) ) dmCountByRealm[ st.combatRealm ] <- 0
			dmCountByRealm[ st.combatRealm ]++
			if( !st.wantsTDM && !st.noAutoFill && !( uid in s_custom.autoFillCandidateEnd ) && ( now - st.lastActiveInputTime < 25.0 ) && ( now >= st.duelImmuneUntil ) )
				eligible.append( st )
		}
		// [PATCH P07 BEGIN]
		else if( !FS_PatchOn( 7 ) && st.mode == MODE_DUEL && now >= st.duelImmuneUntil && !st.wantsTDM && !st.noAutoFill && !( uid in s_custom.autoFillCandidateEnd ) )
		// [PATCH P07 END]
			eligible.append( st )
	}
	if( eligible.len() == 0 ) return
	eligible.sort( FS_SortAutoFillFairness )

	int picked = 0
	foreach( FS_PlayerState st in eligible )
	{
		if( picked >= needCount ) break
		if( st.mode == MODE_DM ) dmCountByRealm[ st.combatRealm ]--
		s_custom.autoFillCandidateEnd[ st.uid ] <- now + 10.0
		string txt = "Selected for 2v2 TDM in 10s! Type /no to decline."
		st.pendingAutoFillMsg = txt; st.pendingAutoFillExpire = now + 10.0
		Message( st.player, "2v2 AUTO-FILL", txt, 6 )
		picked++
	}
}

void function FS_ApplyLiveLegendForTDM( entity p, int charIdx )
{
	ItemFlavor flav = file.characters[ charIdx ]
	CharacterSelect_AssignCharacter( ToEHI( p ), flav )
	asset characterSetFile = CharacterClass_GetSetFile( flav )
	p.SetPlayerSettingsWithMods( characterSetFile, [] )
	p.TakeOffhandWeapon( OFFHAND_TACTICAL )
	p.TakeOffhandWeapon( OFFHAND_ULTIMATE )
	p.GiveOffhandWeapon( "mp_ability_grapple", OFFHAND_TACTICAL, [] )
}

void function FS_TDM_LaunchMatch( array<FS_PlayerState> fourPlayers, int realmSlot )
{
	FS_EnsureRealmDoors( realmSlot )
	FS_TdmMatch m; m.id = s_custom.nextMatchId++; m.realm = realmSlot; m.teamA = FS_AllocTeamSlot(); m.teamB = FS_AllocTeamSlot(); m.active = true; m.inFreeze = true

	int wraithMax = 10; int lifeMax = 10
	try {
		array<ItemFlavor> ws = FS_ReturnAllLegendarySkinsForCharacter( file.characters[ 8 ] ); if( ws.len() > 0 ) wraithMax = ws.len()
		array<ItemFlavor> ls = FS_ReturnAllLegendarySkinsForCharacter( file.characters[ 4 ] ); if( ls.len() > 0 ) lifeMax = ls.len()
	} catch( e ) {}
	int wSkin1 = RandomIntRange( 0, wraithMax - 1 ); int wSkin2 = ( wraithMax > 1 ) ? ( ( wSkin1 + RandomIntRange( 1, wraithMax - 1 ) ) % wraithMax ) : 0
	int lSkin1 = RandomIntRange( 0, lifeMax - 1 ); int lSkin2 = ( lifeMax > 1 ) ? ( ( lSkin1 + RandomIntRange( 1, lifeMax - 1 ) ) % lifeMax ) : 0

	array< array<LocPair> > floorOptions = [
		[ NewLocPair(<9864, 5498, -3568>, <0, 180, 0>) ],
		[ NewLocPair(<9448, 5804, -4000>, <0, 0, 0>) ],
		[ NewLocPair(<9420, 5528, -4236>, <0, 90, 0>) ]
	]
	if( s_custom.activeArena == "construction" )
	{
		floorOptions = [
			[ NewLocPair(<1142, 5067, -3351>, <0, 18, 0>) ],
			[ NewLocPair(<1155, 5460, -3552>, <0, -62, 0>) ],
			[ NewLocPair(<2252.6, 5764.9, -3408.0>, <0, -156.9, 0>) ]
		]
	}
	floorOptions.randomize()
	LocPair spawnA = floorOptions[0][0]; LocPair spawnB = floorOptions[1][0]
	s_custom.activeTdmMatches[ m.id ] <- m

	for( int i = 0; i < 4; i++ )
	{
		FS_PlayerState st = fourPlayers[ i ]; entity p = st.player; if( !IsValid( p ) ) continue
		if( FS_IsPlayerSpectating( p ) ) FS_ExitSpectateSafe( p, false )
		FS_DetachObserversOfTarget( p, true )
		FS_ClearIdleHiddenOnCmd( p )
		if( st.mode == MODE_DUEL ) FS_Duel_HandlePlayerLeave( p, false )
		bool isTeamA = ( i < 2 )
		st.mode = MODE_TDM; st.activeTdmId = m.id; st.activeTdmTeam = isTeamA ? m.teamA : m.teamB
		st.tdmCharIdx = isTeamA ? 8 : 4; st.tdmSkinIdx = isTeamA ? ( i == 0 ? wSkin1 : wSkin2 ) : ( i == 2 ? lSkin1 : lSkin2 )
		st.tdmWeaponsLocked = false
		if( isTeamA ) { m.playersA.append( p ); m.aliveA.append( p ) } else { m.playersB.append( p ); m.aliveB.append( p ) }
		m.allParticipants.append( p )
		// [PATCH P07 BEGIN]
		if( FS_PatchOn( 7 ) && IsAlive( p ) )
		{
			p.Signal( "FS_CancelFairSpawn" )
			FS_ForceMakeInvincible( p )
		}
		// [PATCH P07 END]
	}

	thread function() : ( m, spawnA, spawnB )
	{
		foreach( entity p in m.allParticipants ) if( IsValid( p ) ) Message( p, "2v2 MATCH FOUND!", "Teleporting to TTV 2v2 Arena in 3 seconds...", 3 )
		wait 3.0
		if( !m.active ) return

		for( int idx = 0; idx < m.allParticipants.len(); idx++ )
		{
			entity p = m.allParticipants[ idx ]; if( !IsValid( p ) ) continue
			FS_PlayerState st = FS_GetState( p ); if( st.mode != MODE_TDM || st.activeTdmId != m.id ) continue
			p.Signal( "FS_CancelFairSpawn" )
			FS_ClearAkimboForPlayer( p )
			if( !IsAlive( p ) || st.needsCodeRespawn || !IsValid( p.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 ) ) )
			{
				if( IsAlive( p ) && st.needsCodeRespawn )
					FS_SilentDespawnForCodeRespawn( p )
				DecideRespawnPlayer( p, false )
				if( IsAlive( p ) )
				{
					Survival_SetInventoryEnabled( p, true )
					GiveRandomPrimaryWeaponMetagame( p ); GiveRandomSecondaryWeaponMetagame( p )
					LoadCustomWeapon( p ); FS_GiveRandomMelee( p )
				}
			}
			if( !IsAlive( p ) ) continue

			FS_ApplyLiveLegendForTDM( p, st.tdmCharIdx )
			FS_TTV_OnPostRespawn( p )
			Survival_SetInventoryEnabled( p, true )
			try { p.UnlockWeaponChange() } catch( eUw0 ) {}
			try { while( p.GetMeleeDisabled() > 0 ) p.ClearMeleeDisabled() } catch( eCm0 ) {}
			p.DeployWeapon()
			PlayerRestoreHP( p, 100, 125 )
			p.SetPhysics( MOVETYPE_WALK ); p.MakeVisible(); FS_ForceClearInvincible( p )

			bool isA = ( st.activeTdmTeam == m.teamA )
			LocPair baseLoc = isA ? spawnA : spawnB
			int mateSlot = isA ? m.playersA.find( p ) : m.playersB.find( p )
			vector right = AnglesToRight( baseLoc.angles )
			vector pos = baseLoc.origin + right * ( mateSlot == 0 ? -36.0 : 36.0 )
			TraceResults tr = TraceHull( pos + <0,0,16>, pos, <-18,-18,0>, <18,18,78>, p, TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_PLAYER )
			if( tr.startSolid ) pos = baseLoc.origin
			p.SetVelocity( <0,0,0> ); p.SetOrigin( pos ); p.SetAngles( baseLoc.angles )

			if( !IsValid( p.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_2 ) ) || !IsValid( p.GetOffhandWeapon( OFFHAND_MELEE ) ) )
				FS_GiveRandomMelee( p )

			s_custom.frozenUIDs[ st.uid ] <- true
			p.MovementDisable(); p.Server_TurnOffhandWeaponsDisabledOn()
			st.tdmWeaponsLocked = false
			foreach( entity w in p.GetMainWeapons() )
			{
				if( !IsValid( w ) ) continue
				// Keep the magazine loaded. The attack lock below covers the countdown.
				try { w.SetNextAttackAllowedTime( Time() + 5.2 ); w.OverrideNextAttackTime( Time() + 5.2 ) } catch( eTw ) {}
			}
			foreach( entity mw in [ p.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_2 ), p.GetOffhandWeapon( OFFHAND_MELEE ) ] )
			{
				if( IsValid( mw ) ) {
					try { mw.AllowUse( true ); mw.SetNextAttackAllowedTime( Time() + 5.2 ); mw.OverrideNextAttackTime( Time() + 5.2 ) } catch( eTm ) {}
				}
			}

			string teamName = isA ? "WRAITH TEAM (Teammate is next to you!)" : "LIFELINE TEAM (Teammate is next to you!)"
			FS_EventHUD( p, eMsgUI.WAVE, "2v2 TDM | STARTING IN 5s", teamName + "\nNo respawn, no healing! Type /leave to exit TDM.", 5.0 )
			FS_RefreshPlayerHighlight( p )
		}

		FS_RebalanceCombatRealms( true )
		wait 5.0
		if( !m.active ) return

		m.inFreeze = false
		foreach( entity p in m.allParticipants )
		{
			if( !IsValid( p ) ) continue
			FS_PlayerState st = FS_GetState( p )
			if( st.uid in s_custom.frozenUIDs ) delete s_custom.frozenUIDs[ st.uid ]
			if( !IsAlive( p ) || st.mode != MODE_TDM || st.activeTdmId != m.id ) continue
			p.MovementEnable(); p.Server_TurnOffhandWeaponsDisabledOff()
			Survival_SetInventoryEnabled( p, true )
			try { p.UnlockWeaponChange() } catch( eUw1 ) {}
			try { while( p.GetMeleeDisabled() > 0 ) p.ClearMeleeDisabled() } catch( eCm ) {}
			st.tdmWeaponsLocked = false
			foreach( entity w in p.GetMainWeapons() )
			{
				if( !IsValid( w ) ) continue
				try { w.SetNextAttackAllowedTime( Time() ); w.OverrideNextAttackTime( Time() ) } catch( eTw2 ) {}
				if( w.UsesClipsForAmmo() ) w.SetWeaponPrimaryClipCount( w.GetWeaponPrimaryClipCountMax() )
			}
			if( !IsValid( p.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_2 ) ) || !IsValid( p.GetOffhandWeapon( OFFHAND_MELEE ) ) )
				FS_GiveRandomMelee( p )
			foreach( entity mw in [ p.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_2 ), p.GetOffhandWeapon( OFFHAND_MELEE ) ] )
			{
				if( IsValid( mw ) ) {
					try { mw.AllowUse( true ); mw.SetNextAttackAllowedTime( Time() ); mw.OverrideNextAttackTime( Time() ) } catch( eTm2 ) {}
				}
			}
			FS_RefreshPlayerHighlight( p )
			FS_EventHUD( p, eMsgUI.BIG, "FIGHT!", "2v2 Live! Good luck!", 2.0 )
		}
	}()
}

void function FS_TDM_OnParticipantDied( entity victim, entity attacker )
{
	FS_PlayerState vSt = FS_GetState( victim )
	int mId = vSt.activeTdmId
	if( !( mId in s_custom.activeTdmMatches ) ) { FS_TDM_ReturnPlayerOutOfMatch( victim, true ); return }
	FS_TdmMatch m = s_custom.activeTdmMatches[ mId ]
	m.aliveA.fastremovebyvalue( victim ); m.aliveB.fastremovebyvalue( victim )
	FS_TDM_ReturnPlayerOutOfMatch( victim, false )

	if( !m.active ) return
	if( m.aliveA.len() == 0 || m.aliveB.len() == 0 )
	{
		string winTitle = ( m.aliveA.len() > 0 ) ? "WRAITH TEAM WINS 2v2!" : "LIFELINE TEAM WINS 2v2!"
		if( m.closing ) return
		m.closing = true
		thread function() : ( m, winTitle )
		{
			foreach( entity p in m.allParticipants ) if( IsValid( p ) ) FS_EventHUD( p, eMsgUI.RESULTS, winTitle, "Returning in 2s...", 3 )
			wait 2.0
			if( !m.active ) return
			FS_TDM_EndMatch( m, winTitle )
		}()
	}
}

void function FS_TDM_ReturnPlayerOutOfMatch( entity player, bool wasLeaver )
{
	if( !IsValid( player ) ) return
	FS_PlayerState st = FS_GetState( player )
	bool wasAutoFilled = st.tdmAutoFilled; int returnMode = st.tdmReturnMode
	if( st.uid in s_custom.frozenUIDs ) delete s_custom.frozenUIDs[ st.uid ]

	st.activeTdmId = -1; st.activeTdmTeam = -1; st.tdmAutoFilled = false; st.tdmWeaponsLocked = false
	player.MovementEnable(); player.Server_TurnOffhandWeaponsDisabledOff()
	Survival_SetInventoryEnabled( player, true )
	try { player.UnlockWeaponChange() } catch( eUwR ) {}
	try { while( player.GetMeleeDisabled() > 0 ) player.ClearMeleeDisabled() } catch( eCmR ) {}
	foreach( entity mwR in [ player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_2 ), player.GetOffhandWeapon( OFFHAND_MELEE ) ] )
		if( IsValid( mwR ) ) { try { mwR.AllowUse( true ); mwR.SetNextAttackAllowedTime( Time() ); mwR.OverrideNextAttackTime( Time() ) } catch( eAu ) {} }
	foreach( entity wR in player.GetMainWeapons() )
	{
		if( !IsValid( wR ) ) continue
		try { wR.SetNextAttackAllowedTime( Time() ); wR.OverrideNextAttackTime( Time() ) } catch( eWr ) {}
		if( wR.UsesClipsForAmmo() ) wR.SetWeaponPrimaryClipCount( wR.GetWeaponPrimaryClipCountMax() )
	}

	FS_ClearAdminHighlight( player ); SetTeam( player, st.soloTeam )
	if( !st.adminObs && !st.adminGod )
	{
		FS_ForceClearInvincible( player )
		FS_SetAdminNoTarget( player, false )
		try { player.e.noOwnerFriendlyFire = false } catch( eNf ) {}
	}
	if( wasLeaver ) st.wantsTDM = false

	if( returnMode == MODE_REST && !wasLeaver )
	{
		st.mode = MODE_REST; FS_SetRealmForPlayer( player, REALM_REST ); FS_EnsureRealmDoors( REALM_REST ); FS_SetPlayerContentsPeaceful( player, true )
		if( st.wantsTDM ) Message( player, "RETURNED TO CHILL/REST", "You remain in 2v2 queue!", 5 )
	}
	else
	{
		st.mode = MODE_DM; FS_RebalanceCombatRealms( false ); st.combatRealm = ( s_custom.activeEvent == "jumppad" ) ? 1 : st.desiredCombatRealm
		FS_SetRealmForPlayer( player, st.combatRealm ); FS_EnsureRealmDoors( st.combatRealm )
		if( !player.IsPhaseShifted() ) { try { player.Solid() } catch( eSol ) {} }
		try { EnablePlayerCollision( player ) } catch( eEp ) {}
		FS_SetPlayerContentsPeaceful( player, false )
		if( wasAutoFilled && !wasLeaver ) { st.wantsTDM = false; Message( player, "BACK TO SOLO DM", "Auto-fill 2v2 finished! Type /tdm to play again.", 5 ) }
		else if( st.wantsTDM && !wasLeaver ) Message( player, "IN 2v2 QUEUE (SOLO DM)", "Eliminated! Playing Solo DM until next 2v2 (/leave to quit).", 5 )
	}

	if( IsAlive( player ) )
	{
		FS_ApplyLiveLegendForTDM( player, FS_TTV_GetChosenCharacterIndex( player ) )
		FS_TTV_OnPostRespawn( player ); TpPlayerToSpawnPoint( player ); PlayerRestoreHP( player, 100, 125 )
		Survival_SetInventoryEnabled( player, true )
		player.DeployWeapon()
		WpnPulloutOnRespawn( player, 0 )
	}
}

void function FS_TDM_EndMatch( FS_TdmMatch m, string title )
{
	if( !m.active ) return
	m.active = false
	foreach( entity p in clone m.allParticipants )
	{
		if( !IsValid( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		if( st.activeTdmId == m.id ) FS_TDM_ReturnPlayerOutOfMatch( p, false )
		else if( !st.zip1v1InQueue && st.zip1v1Realm == -1 ) FS_EventHUD( p, eMsgUI.RESULTS, title, "Your previous 2v2 match ended!", 4 )
	}
	FS_FreeTeamSlot( m.teamA ); FS_FreeTeamSlot( m.teamB ); FS_CleanupRealmDoors( m.realm ); FS_TDM_FreeRealmSlot( m.realm )
	if( m.id in s_custom.activeTdmMatches ) delete s_custom.activeTdmMatches[ m.id ]
}

void function FS_TDM_HandlePlayerLeave( entity player, bool fromDisconnect )
{
	if( !IsValid( player ) ) return
	FS_PlayerState st = FS_GetState( player ); st.wantsTDM = false
	int mId = st.activeTdmId; if( mId == -1 || !( mId in s_custom.activeTdmMatches ) ) return
	FS_TdmMatch m = s_custom.activeTdmMatches[ mId ]
	bool wasAliveInMatch = ( m.aliveA.contains( player ) || m.aliveB.contains( player ) )
	m.aliveA.fastremovebyvalue( player ); m.aliveB.fastremovebyvalue( player )

	if( wasAliveInMatch && m.active )
	{
		m.leaverTriggered = true; m.leaverUID = st.uid; m.leaverName = player.GetPlayerName()
		string alert = format( "%s LEFT 2v2 MID-ROUND! Type /s or !s to cancel match", m.leaverName )
		foreach( entity p in m.allParticipants ) if( IsValid( p ) ) Message( p, "2v2 LEAVER DETECTED", ( p == player ) ? "You left 2v2 mid-round." : alert, 7 )
	}
	if( !fromDisconnect ) FS_TDM_ReturnPlayerOutOfMatch( player, true ); else st.activeTdmId = -1
	if( m.active && ( m.aliveA.len() == 0 || m.aliveB.len() == 0 ) )
		FS_TDM_EndMatch( m, ( m.aliveA.len() > 0 ) ? "WRAITH TEAM WINS 2v2!" : "LIFELINE TEAM WINS 2v2!" )
}

// ============================================================================
// 1v1 DUELS (/chal, /acc, /end)
// ============================================================================
int function FS_Duel_AllocRealmSlot() { for( int i = 0; i < s_custom.usedDuelRealms.len(); i++ ) if( !s_custom.usedDuelRealms[ i ] ) { s_custom.usedDuelRealms[ i ] = true; return REALM_DUEL_FIRST + i }; return -1 }
void function FS_Duel_FreeRealmSlot( int realm ) { int idx = realm - REALM_DUEL_FIRST; if( idx >= 0 && idx < s_custom.usedDuelRealms.len() ) s_custom.usedDuelRealms[ idx ] = false }

void function FS_Duel_TickInvites( float now )
{
	for( int i = s_custom.duelInvites.len() - 1; i >= 0; i-- )
	{
		if( now >= s_custom.duelInvites[ i ].expireTime )
		{
			entity ch = GetPlayerEntityByUID( s_custom.duelInvites[ i ].challengerUID )
			entity tg = GetPlayerEntityByUID( s_custom.duelInvites[ i ].targetUID )
			if( IsValid( ch ) ) Message( ch, "DUEL EXPIRED", "Challenge invite timed out (30s).", 3 )
			if( IsValid( tg ) ) Message( tg, "DUEL EXPIRED", "Challenge invite timed out.", 3 )
			s_custom.duelInvites.remove( i )
		}
	}
}

void function FS_EnsureDistinctDuelTeams( entity pA, entity pB )
{
	if( !IsValid( pA ) || !IsValid( pB ) ) return
	FS_PlayerState stA = FS_GetState( pA )
	FS_PlayerState stB = FS_GetState( pB )
	if( stA.soloTeam < 4 || stA.soloTeam >= 124 ) stA.soloTeam = FS_AllocTeamSlot()
	if( stB.soloTeam < 4 || stB.soloTeam >= 124 || stB.soloTeam == stA.soloTeam )
	{
		int nt = FS_AllocTeamSlot()
		if( nt == stA.soloTeam )
		{
			for( int t = 4; t < 124; t++ )
			{
				if( t != stA.soloTeam && GetPlayerArrayOfTeam( t ).len() == 0 ) { nt = t; break }
			}
			if( nt == stA.soloTeam ) nt = ( stA.soloTeam == 4 ) ? 5 : 4
		}
		stB.soloTeam = nt
	}
	if( pA.GetTeam() != stA.soloTeam ) SetTeam( pA, stA.soloTeam )
	if( pB.GetTeam() != stB.soloTeam ) SetTeam( pB, stB.soloTeam )
}

void function FS_ForceCombatReadyFor1v1( entity p )
{
	if( !IsValid( p ) || !IsAlive( p ) ) return
	FS_PlayerState st = FS_GetState( p )
	if( st.adminObs || st.adminGod ) return

	p.Signal( "FS_CancelFairSpawn" )
	FS_TTV_SetFairSpawnActive( p, false, 0.0 )
	if( st.idleHidden ) FS_ClearIdleHiddenOnCmd( p )
	if( !s_custom.funFreezeActive && ( st.uid in s_custom.frozenUIDs ) ) delete s_custom.frozenUIDs[ st.uid ]
	try {
		if( p.IsPhaseShifted() )
		{
			p.Signal( "ForceStopPhaseShift" )
			p.DisablePhaseShiftFlags()
		}
	} catch( ePs ) {}
	FS_ForceClearInvincible( p )
	FS_SetAdminNoTarget( p, false )
	try { p.e.noOwnerFriendlyFire = false } catch( eNf ) {}
	if( !st.adminInvis ) { try { p.MakeVisible() } catch( eVs ) {} }
	try { p.Solid() } catch( eSol ) {}
	try { EnablePlayerCollision( p ) } catch( eCol ) {}
	FS_SetPlayerContentsPeaceful( p, false )
	try { p.SetPhysics( MOVETYPE_WALK ) } catch( ePh ) {}
	try { p.MovementEnable() } catch( eMe ) {}
	try { p.UnfreezeControlsOnServer() } catch( eUf ) {}
	try { p.SetPlayerNetBool( "hasDeathFieldImmunity", st.mode == MODE_DUEL ) } catch( eDf ) {}
}

void function FS_Duel_Start( entity pA, entity pB, string arenaChoice = "ttv" )
{
	int realmSlot = FS_Duel_AllocRealmSlot(); if( realmSlot == -1 ) { Message( pA, "DUEL FULL", "All 1v1 arenas occupied.", 3 ); return }
	// [PATCH P20 BEGIN]
	string useArena = FS_PatchOn( 20 ) ? ( ( arenaChoice == "construction" ) ? "construction" : "ttv" ) : s_custom.activeArena
	FS_EnsureRealmDoors( realmSlot, FS_PatchOn( 20 ) ? useArena : "" )
	FS_DuelMatch d; d.id = s_custom.nextMatchId++; d.realm = realmSlot; d.uidA = pA.GetPlatformUID(); d.uidB = pB.GetPlatformUID(); d.arena = useArena
	// [PATCH P20 END]
	s_custom.activeDuels[ d.id ] <- d
	FS_ClearIdleHiddenOnCmd( pA ); FS_ClearIdleHiddenOnCmd( pB )
	FS_PlayerState stA = FS_GetState( pA ); FS_PlayerState stB = FS_GetState( pB )
	stA.mode = MODE_DUEL; stA.activeDuelId = d.id; stA.duelImmuneUntil = Time() + 120.0
	stB.mode = MODE_DUEL; stB.activeDuelId = d.id; stB.duelImmuneUntil = Time() + 120.0
	FS_EnsureDistinctDuelTeams( pA, pB )
	FS_RebalanceCombatRealms( true )
	string arenaLbl = ( useArena == "construction" ) ? "[CONSTRUCTION]" : "[TTV]"
	vector firstPos = <0, 0, 0>
	bool hasFirstPos = false
	foreach( entity p in [ pA, pB ] )
	{
		FS_PlayerState stP = FS_GetState( p )
		p.Signal( "FS_CancelFairSpawn" )
		FS_TTV_SetFairSpawnActive( p, false, 0.0 )
		bool wasSpec = ( FS_IsPlayerSpectating( p ) || stP.specSwitchingRealm || stP.needsCodeRespawn )
		if( FS_IsPlayerSpectating( p ) || stP.specSwitchingRealm ) FS_ExitSpectateSafe( p, false )
		FS_DetachObserversOfTarget( p, true )
		if( !IsAlive( p ) || wasSpec )
		{
			if( IsAlive( p ) )
				FS_SilentDespawnForCodeRespawn( p )
			DecideRespawnPlayer( p, false )
			if( IsAlive( p ) )
			{
				Survival_SetInventoryEnabled( p, true )
				GiveRandomPrimaryWeaponMetagame( p ); GiveRandomSecondaryWeaponMetagame( p )
				LoadCustomWeapon( p ); FS_GiveRandomMelee( p )
			}
		}
		Survival_SetInventoryEnabled( p, true )
		FS_ForceCombatReadyFor1v1( p )
		if( p.GetModelScale() != 1.0 && s_custom.modScaleMode == 0 && !s_custom.modVampDyn ) p.SetModelScale( 1.0 )
		FS_TTV_OnPostRespawn( p )
		FS_EnsureDistinctDuelTeams( pA, pB )
		FS_ForceCombatReadyFor1v1( p )
		TpPlayerToSpawnPoint( p )
		if( FS_PatchOn( 20 ) && hasFirstPos )
		{
			for( int retry = 0; retry < 5; retry++ )
			{
				if( Distance( p.GetOrigin(), firstPos ) >= 120.0 ) break
				TpPlayerToSpawnPoint( p )
			}
		}
		if( !hasFirstPos ) { firstPos = p.GetOrigin(); hasFirstPos = true }
		PlayerRestoreHP( p, 100, 125 )
		Survival_SetInventoryEnabled( p, true )
		if( FS_PatchOn( 20 ) )
			FS_EventHUD( p, eMsgUI.WAVE, "1v1 DUEL STARTED! " + arenaLbl, format( "%s vs %s | Type /end anytime", pA.GetPlayerName(), pB.GetPlayerName() ), 5 )
		else
			FS_EventHUD( p, eMsgUI.WAVE, "1v1 DUEL STARTED!", format( "%s vs %s | Type /end anytime", pA.GetPlayerName(), pB.GetPlayerName() ), 5 )
	}
	int duelIdChk = d.id
	int duelRealmChk = realmSlot
	string duelArenaChk = useArena
	thread function() : ( pA, pB, duelIdChk, duelRealmChk, duelArenaChk ) {
		WaitFrame()
		WaitFrame()
		if( !( duelIdChk in s_custom.activeDuels ) ) return
		if( IsValid( pA ) && IsValid( pB ) ) FS_EnsureDistinctDuelTeams( pA, pB )
		foreach( entity dp in [ pA, pB ] )
		{
			if( !IsValid( dp ) || !IsAlive( dp ) ) continue
			FS_PlayerState dst = FS_GetState( dp )
			if( dst.mode != MODE_DUEL || dst.activeDuelId != duelIdChk ) continue
			if( !dp.IsInRealm( duelRealmChk ) )
			{
				FS_SetRealmForPlayer( dp, duelRealmChk )
				FS_EnsureRealmDoors( duelRealmChk, FS_PatchOn( 20 ) ? duelArenaChk : "" )
			}
			FS_ForceCombatReadyFor1v1( dp )
		}
	}()
}

void function FS_Duel_HandlePlayerLeave( entity player, bool fromDisconnect )
{
	if( !IsValid( player ) ) return
	FS_PlayerState st = FS_GetState( player ); int dId = st.activeDuelId
	if( dId == -1 || !( dId in s_custom.activeDuels ) ) return
	FS_DuelMatch d = s_custom.activeDuels[ dId ]; d.active = false
	entity pA = GetPlayerEntityByUID( d.uidA ); entity pB = GetPlayerEntityByUID( d.uidB )
	string nameA = IsValid( pA ) ? pA.GetPlayerName() : "Player 1"; string nameB = IsValid( pB ) ? pB.GetPlayerName() : "Player 2"
	string scoreMsg = format( "Final Score: %s %d - %d %s", nameA, d.scoreA, d.scoreB, nameB )

	foreach( entity p in [ pA, pB ] )
	{
		if( !IsValid( p ) ) continue
		FS_PlayerState pst = FS_GetState( p ); pst.activeDuelId = -1
		if( pst.mode == MODE_DUEL )
		{
			pst.mode = MODE_DM
			if( !( fromDisconnect && p == player ) )
			{
				if( !pst.adminObs && !pst.adminGod )
				{
					FS_ForceClearInvincible( p )
					FS_SetAdminNoTarget( p, false )
					try { p.e.noOwnerFriendlyFire = false } catch( eNf ) {}
				}
				if( !p.IsPhaseShifted() ) { try { p.Solid() } catch( eSol ) {} }
				try { EnablePlayerCollision( p ) } catch( eEp ) {}
				FS_SetPlayerContentsPeaceful( p, false )
				FS_EventHUD( p, eMsgUI.RESULTS, "DUEL ENDED", scoreMsg, 6 )
				FS_RebalanceCombatRealms( false ); pst.combatRealm = ( s_custom.activeEvent == "jumppad" ) ? 1 : pst.desiredCombatRealm; FS_SetRealmForPlayer( p, pst.combatRealm ); FS_EnsureRealmDoors( pst.combatRealm )
				if( IsAlive( p ) ) { FS_TTV_OnPostRespawn( p ); TpPlayerToSpawnPoint( p ); PlayerRestoreHP( p, 100, 125 ) }
			}
		}
	}
	FS_CleanupRealmDoors( d.realm ); FS_Duel_FreeRealmSlot( d.realm ); delete s_custom.activeDuels[ dId ]
}

// [PATCH P23 BEGIN]
void function FS_InitZip1v1FloorSpawns()
{
	if( s_custom.zip1v1FloorSpawns.len() == 3 ) return
	s_custom.zip1v1FloorSpawns.clear()
	vector shaftXY = <9760.0, 5396.0, 0.0>
	array<float> targetZs = [ -4296.0, -4096.0, -3896.0 ]
	array<float> dxList = [ -155.0, -175.0, -195.0, -135.0, -220.0 ]
	array<float> dyList = [ 0.0, 35.0, -35.0, 60.0, -60.0 ]
	foreach( float targetZ in targetZs )
	{
		LocPair chosen
		bool found = false
		foreach( float dx in dxList )
		{
			if( found ) break
			foreach( float dy in dyList )
			{
				vector probe = < shaftXY.x + dx, shaftXY.y + dy, targetZ + 65.0 >
				TraceResults gtr = TraceLine( probe, probe - <0, 0, 140.0>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
				if( gtr.fraction >= 1.0 || fabs( gtr.endPos.z - targetZ ) > 45.0 ) continue
				vector cand = gtr.endPos + <0, 0, 4.0>
				TraceResults htr = TraceHull( cand, cand + <0, 0, 2.0>, <-18, -18, 0>, <18, 18, 78>, [], TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_PLAYER )
				if( htr.startSolid ) continue
				vector eyeC = cand + <0, 0, 58.0>
				vector zipPt = < shaftXY.x, shaftXY.y, eyeC.z >
				TraceResults los = TraceLine( eyeC, zipPt, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
				if( los.fraction < 0.85 ) continue
				vector ang = VectorToAngles( zipPt - eyeC )
				chosen = NewLocPair( cand, <0.0, ang.y, 0.0> )
				found = true
				break
			}
		}
		if( !found ) chosen = NewLocPair( < 9595.0, 5396.0, targetZ + 4.0 >, < 0.0, 0.0, 0.0 > )
		s_custom.zip1v1FloorSpawns.append( chosen )
	}
}

bool function FS_ZipAnalogAxis( float value )
{
	float scaled = fabs( value ) * 4.0
	return fabs( scaled - floor( scaled + 0.5 ) ) > 0.008
}

// Pick one stable overhead view for the event. Favor a clear view of the
// elevator floors through the facade. The open ground is on the +Y side.
void function FS_ZipPickOverview()
{
	array<vector> views = [
		<10380,6510,-3270>, <8850,6500,-3300>, <9600,6830,-3230>,
		<10650,5650,-3410>, <8600,5480,-3400>, <10160,4800,-3250>
	]
	vector roof = <9625,5700,-3640>
	vector focus = <9660,5530,-3890>
	vector best = views[0]
	float bestScore = -1.0
	foreach( vector eye in views )
	{
		TraceResults clear = TraceHull( eye, eye + <0,0,4>, <-12,-12,-12>, <12,12,12>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
		if( clear.startSolid || clear.fraction < 1.0 ) continue
		TraceResults skyline = TraceLine( eye, roof, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
		float score = 2.0 * skyline.fraction
		foreach( LocPair floorSpot in s_custom.zip1v1FloorSpawns )
		{
			TraceResults sight = TraceLine( eye, floorSpot.origin + <0,0,56>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
			score += ( sight.fraction >= 0.99 ? 2.0 : sight.fraction )
		}
		if( score <= bestScore ) continue
		bestScore = score
		best = eye
	}
	s_custom.zipViewOrigin = best
	s_custom.zipViewAngles = VectorToAngles( focus - best )
}

// The locked observer view belongs to the queue, not the /spec session.
// Remove it before the bout checks IsObserver or it may despawn a live winner.
void function FS_ZipCloseView( entity p, FS_PlayerState st )
{
	if( !st.zip1v1InQueue && !st.zipViewActive ) return
	st.zipViewSession++
	// EVENT uses a separate RUI. Replace WAVE on its own channel, even for instant pairs.
	FS_EventHUD( p, eMsgUI.QUICK, "", "", 0.05 )
	if( st.zipViewActive )
	{
		// StopObserverMode clears the very flag used by the normal respawn path.
		// Remember the live observer body before stopping it, even on a failed camera.
		if( IsAlive( p ) && !st.adminObs && !st.adminGod )
		{
			st.needsCodeRespawn = true
			st.needsCodeRespawnSince = Time()
			s_custom.checkViewRebuilds++
		}
		st.zipViewActive = false
		if( p.IsObserver() )
		{
			try { p.SetObserverTarget( null ) } catch( targetErr ) {}
			try { p.StopObserverMode() } catch( stopErr ) { s_custom.checkViewErrors++ }
		}
	}
	if( !st.adminWatchAll && p.IsInRealm( 21 ) )
		FS_SetRealmForPlayer( p, st.mode == MODE_REST ? REALM_REST : st.combatRealm )
	if( IsAlive( p ) )
	{
		if( !st.adminObs && !st.adminNoclip ) p.SetPhysics( MOVETYPE_WALK )
		if( !st.adminInvis && !st.idleHidden ) p.MakeVisible()
		if( !st.adminObs && !st.idleHidden && !p.IsPhaseShifted() ) { try { p.Solid() } catch( solidErr ) {} }
		p.UnfreezeControlsOnServer()
	}
	st.nextNotice = max( st.nextNotice, Time() + 2.6 )
}

void function FS_ZipShowView( entity p, int session, float readyAt )
{
	p.EndSignal( "OnDestroy" )
	// Allow one matchmaking tick AFTER the post-death lockout before changing camera.
	float delay = max( 0.0, readyAt - Time() ) + 0.65
	wait delay
	if( !IsValid( p ) || !s_custom.zip1v1Active ) return
	FS_PlayerState st = FS_GetState( p )
	if( !st.zip1v1InQueue || st.zipViewSession != session || !FS_Zip1v1_IsEligible( p ) ) return
	if( Time() >= s_custom.zip1v1EndTime ) return
	st.zipViewActive = true
	s_custom.checkViews++
	try
	{
		if( IsAlive( p ) )
		{
			p.Signal( "FS_CancelFairSpawn" )
			FS_TTV_SetFairSpawnActive( p, false, 0.0 )
			FS_ClearAdminHighlight( p )
			p.MakeInvisible()
			p.NotSolid()
		}
		PutPlayerInObserverModeWithOriginAngles( p, OBS_MODE_STATIC_LOCKED, s_custom.zipViewOrigin, s_custom.zipViewAngles )
		p.SetPhysics( MOVETYPE_OBSERVER )
		FS_ClearRealmsAndAddPlayerToAllRealms( p )
		if( p.IsObserver() && p.GetObserverMode() == OBS_MODE_STATIC_LOCKED ) s_custom.checkStatic++
	}
	catch( viewErr )
	{
		s_custom.checkViewErrors++
		FS_SetRealmForPlayer( p, 21 )
	}
	ScreenFade( p, 0, 0, 0, 0, 0.01, 0, FFADE_IN | FFADE_PURGE )
}

bool function FS_Zip1v1_IsEligible( entity p )
{
	if( !IsValid( p ) || !p.IsPlayer() ) return false
	string uid = p.GetPlatformUID()
	if( !( uid in s_custom.playersByUID ) ) return false
	FS_PlayerState st = s_custom.playersByUID[ uid ]
	if( s_custom.probeZip && !FS_IsOwner( p ) ) return false
	if( st.labRealm != 0 || ( s_custom.zip1v1Active && st.zipReturned ) ) return false
	if( st.mode != MODE_DM ) return false
	if( st.adminObs || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded || st.idleHidden ) return false
	return true
}

int function FS_Zip1v1_AllocRealm()
{
	int r = FS_Duel_AllocRealmSlot()
	if( r != -1 ) return r
	for( int cr = 2; cr <= MAX_COMBAT_REALMS; cr++ )
	{
		if( !( cr in s_custom.zip1v1Bouts ) ) return cr
	}
	return -1
}

void function FS_Zip1v1_FreeRealm( int r )
{
	if( r >= REALM_DUEL_FIRST && r < REALM_DUEL_FIRST + 16 )
	{
		FS_CleanupRealmDoors( r )
		FS_Duel_FreeRealmSlot( r )
	}
	if( r in s_custom.zip1v1Bouts ) delete s_custom.zip1v1Bouts[ r ]
	if( r in s_custom.zip1v1BoutStart ) delete s_custom.zip1v1BoutStart[ r ]
	if( r in s_custom.zip1v1BoutWhOff ) delete s_custom.zip1v1BoutWhOff[ r ]
}

void function FS_Zip1v1_EnqueuePlayer( entity p, float now )
{
	if( !FS_Zip1v1_IsEligible( p ) ) return
	string uid = p.GetPlatformUID()
	FS_PlayerState st = FS_GetState( p )
	st.zip1v1Realm = -1
	if( !st.zip1v1InQueue )
	{
		st.zip1v1InQueue = true
		st.zip1v1QueueSince = now
		if( FS_IsPlayerSpectating( p ) ) FS_ExitSpectateSafe( p, false )
		FS_SetRealmForPlayer( p, 21 )
		if( IsAlive( p ) )
		{
			if( p.IsZiplining() || p.IsMountingZipline() ) p.Zipline_Stop()
			try { p.GrappleDetach() } catch( detachErr ) {}
			p.SetVelocity( <0,0,0> )
			p.FreezeControlsOnServer()
		}
		st.zipViewSession++
		// Death during overtime still needs the return tick, but no new search.
		if( now < s_custom.zip1v1EndTime )
		{
			FS_EventHUD( p, eMsgUI.WAVE, "SEARCHING...", "", s_custom.zip1v1EndTime - now )
			thread FS_ZipShowView( p, st.zipViewSession, st.zip1v1RespawnUntil )
		}
	}
	if( !s_custom.zip1v1Queue.contains( uid ) ) s_custom.zip1v1Queue.append( uid )
}

vector function FS_Zip1v1_CalcAimAngles( vector fromEye, vector toEye )
{
    if( !FS_PatchOn( 38 ) )
    {
        vector ang = VectorToAngles( toEye - fromEye )
        return < clamp( ang.x, -65.0, 65.0 ), ang.y, 0.0 >
    }
    vector diff = toEye - fromEye
    float xyLen = sqrt( diff.x * diff.x + diff.y * diff.y )
    float pitch = clamp( atan2( -diff.z, max( 1.0, xyLen ) ) * 57.2957795, -65.0, 65.0 )
    float yaw = atan2( diff.y, diff.x ) * 57.2957795
    return < pitch, yaw, 0.0 >
}

void function FS_Zip1v1_SnapPosAndCamera( entity p, vector pos, vector aim )
{
    if( !IsValid( p ) ) return
    p.SetVelocity( <0, 0, 0> )
    p.SetOrigin( pos )
    if( FS_PatchOn( 38 ) )
    {
        p.SetAngles( < 0.0, aim.y, 0.0 > )
        try { p.SetAbsAngles( < 0.0, aim.y, 0.0 > ) } catch( eAa ) {}
        try { p.SnapEyeAngles( aim ) } catch( eSe ) {}
        try { p.SnapFeetToEyes() } catch( eSf ) {}
    }
    else
    {
        p.SetAngles( aim )
    }
}

void function FS_Zip1v1_EquipSharedMetaBoutGuns( entity p, int primIdx, int secIdx )
{
    if( !IsValid( p ) || !IsAlive( p ) ) return
    FS_ClearAkimboForPlayer( p )
    Survival_SetInventoryEnabled( p, true )
    try {
        p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 )
        p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
        if( file.metagameWeaponsPrimary.len() > 0 )
            __GiveWeapon( p, clone file.metagameWeaponsPrimary, WEAPON_INVENTORY_SLOT_PRIMARY_0, primIdx % file.metagameWeaponsPrimary.len() )
        else
            GiveRandomPrimaryWeaponMetagame( p )
        if( file.metagameWeaponsSecondary.len() > 0 )
            __GiveWeapon( p, clone file.metagameWeaponsSecondary, WEAPON_INVENTORY_SLOT_PRIMARY_1, secIdx % file.metagameWeaponsSecondary.len() )
        else
            GiveRandomSecondaryWeaponMetagame( p )
        if( !IsValid( p.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_2 ) ) || !IsValid( p.GetOffhandWeapon( OFFHAND_MELEE ) ) )
            FS_GiveRandomMelee( p )
        WpnPulloutOnRespawn( p, 0 )
        p.ClearFirstDeployForAllWeapons()
    } catch( eZg ) {}
}

void function FS_Zip1v1_RestorePersonalWeapons( entity p )
{
    if( !IsValid( p ) || !IsAlive( p ) || FS_IsPlayerInAdminObs( p ) ) return
    FS_PlayerState st = FS_GetState( p )
    st.zip1v1BoutPrimIdx = -1
    st.zip1v1BoutSecIdx = -1
    string uid = p.GetPlatformUID()
    FS_ClearAkimboForPlayer( p )
    Survival_SetInventoryEnabled( p, true )
    try {
        p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 )
        p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
        string modeTag = "DEFAULT_RGUNS"
        if( st.randomAllGuns )
        {
            modeTag = "ALLGUNS"
            FS_GiveTrueRandomGuns( p )
        }
        else if( uid in weaponlist )
        {
            modeTag = "LOCKED_MENU (" + weaponlist[ uid ] + ")"
            LoadCustomWeapon( p )
        }
        else
        {
            GiveRandomPrimaryWeaponMetagame( p )
            GiveRandomSecondaryWeaponMetagame( p )
        }
        if( !IsValid( p.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_2 ) ) || !IsValid( p.GetOffhandWeapon( OFFHAND_MELEE ) ) )
            FS_GiveRandomMelee( p )
        WpnPulloutOnRespawn( p, 0 )
        p.ClearFirstDeployForAllWeapons()
        FS_DiagLog( 41, "ZIP1V1_RESTORE_GUNS", format( "Restored %s personal weapons -> %s", p.GetPlayerName(), modeTag ) )
    } catch( eZr ) {}
}

void function FS_ZipPrepareFighter( entity p, int r, int sharedPrimIdx, int sharedSecIdx, string opponent )
{
    FS_ClearIdleHiddenOnCmd( p )
    FS_PlayerState st = FS_GetState( p )
    FS_ZipCloseView( p, st )
    st.zip1v1InQueue = false
    st.zip1v1QueueSince = 0.0
    st.zip1v1RespawnUntil = 0.0
    st.zip1v1Realm = r
    st.zip1v1BoutPrimIdx = sharedPrimIdx
    st.zip1v1BoutSecIdx = sharedSecIdx
    st.zip1v1LastOppUID = opponent

    bool wasSpec = ( FS_IsPlayerSpectating( p ) || st.specSwitchingRealm )
    if( wasSpec ) FS_ExitSpectateSafe( p, false )
    FS_DetachObserversOfTarget( p, true )
    FS_SetRealmForPlayer( p, r )
    FS_EnsureRealmDoors( r, "ttv" )
    if( !IsAlive( p ) || wasSpec || st.needsCodeRespawn )
    {
        _HandleRespawn( p )
    }
    else if( FS_PatchOn( 41 ) )
    {
        FS_Zip1v1_EquipSharedMetaBoutGuns( p, sharedPrimIdx, sharedSecIdx )
    }
    FS_SetRealmForPlayer( p, r )
    SetTeam( p, st.soloTeam )
    FS_ForceCombatReadyFor1v1( p )
    PlayerRestoreHP( p, 100, 125 )
    WpnAutoReloadOnKill( p )
    if( p.GetModelScale() != 1.0 && s_custom.modScaleMode == 0 && !s_custom.modVampDyn ) p.SetModelScale( 1.0 )
}

void function FS_Zip1v1_StartBout( entity pA, entity pB, int r )
{
    FS_InitZip1v1FloorSpawns()
    int f1 = RandomIntRange( 0, 3 )
    int f2 = ( f1 + ( CoinFlip() ? 1 : 2 ) ) % 3
    int lowIdx = minint( f1, f2 )
    int highIdx = maxint( f1, f2 )
    bool aIsLow = CoinFlip()
    entity pLow = aIsLow ? pA : pB
    entity pHigh = aIsLow ? pB : pA
    vector posLow = s_custom.zip1v1FloorSpawns[ lowIdx ].origin
    vector posHigh = s_custom.zip1v1FloorSpawns[ highIdx ].origin

    int sharedPrimIdx = ( file.metagameWeaponsPrimary.len() > 0 ) ? RandomInt( file.metagameWeaponsPrimary.len() ) : 0
    int sharedSecIdx  = ( file.metagameWeaponsSecondary.len() > 0 ) ? RandomInt( file.metagameWeaponsSecondary.len() ) : 0
    string wantPrimClass = ( file.metagameWeaponsPrimary.len() > 0 ) ? split( file.metagameWeaponsPrimary[ sharedPrimIdx ], " " )[0] : ""
    string wantSecClass  = ( file.metagameWeaponsSecondary.len() > 0 ) ? split( file.metagameWeaponsSecondary[ sharedSecIdx ], " " )[0] : ""

    FS_EnsureDistinctDuelTeams( pA, pB )

    foreach( entity p in [ pA, pB ] )
    {
        FS_ZipPrepareFighter( p, r, sharedPrimIdx, sharedSecIdx, p == pA ? pB.GetPlatformUID() : pA.GetPlatformUID() )
    }

    FS_EnsureDistinctDuelTeams( pA, pB )
    if( pA.GetTeam() == pB.GetTeam() ) s_custom.checkZipTeams++
    if( !pA.DoesShareRealms( pB ) ) s_custom.checkZipRealms++
    vector eyeLow = posLow + <0, 0, 60.0>
    vector eyeHigh = posHigh + <0, 0, 60.0>
    vector aimLow = FS_Zip1v1_CalcAimAngles( eyeLow, eyeHigh )
    vector aimHigh = FS_Zip1v1_CalcAimAngles( eyeHigh, eyeLow )
    FS_Zip1v1_SnapPosAndCamera( pLow, posLow, aimLow )
    FS_Zip1v1_SnapPosAndCamera( pHigh, posHigh, aimHigh )

    s_custom.zip1v1Bouts[ r ] <- [ pA.GetPlatformUID(), pB.GetPlatformUID() ]
    s_custom.zip1v1BoutStart[ r ] <- Time()
    s_custom.zip1v1BoutWhOff[ r ] <- false

    FS_PlayerState stLow = FS_GetState( pLow )
    FS_PlayerState stHigh = FS_GetState( pHigh )
    foreach( entity p in [ pLow, pHigh ] )
    {
        if( FS_PatchOn( 38 ) )
        {
            try { Highlight_SetDeathRecapHighlight( p, "hackers_wallhack" ) } catch( eDr0 ) {}
            try { Highlight_SetSpecialHighlight( p, "hackers_wallhack" ) } catch( eSp0 ) {}
            try { Highlight_SetEnemyHighlight( p, "hackers_wallhack" ) } catch( eEn0 ) {}
        }
        else
        {
            Highlight_SetEnemyHighlight( p, "hackers_wallhack" )
            Highlight_SetSpecialHighlight( p, "hackers_wallhack" )
        }
        FS_GetState( p ).lastHighlightTag = "zip_wh"
    }

    FS_DiagLog( 38, "ZIP1V1_BOUT_START", format( "R#%d: Low=%s(F%d pitch=%.1f yaw=%.1f) vs High=%s(F%d pitch=%.1f yaw=%.1f) | Guns: %s + %s",
        r, pLow.GetPlayerName(), lowIdx + 1, aimLow.x, aimLow.y, pHigh.GetPlayerName(), highIdx + 1, aimHigh.x, aimHigh.y, wantPrimClass, wantSecClass ) )

    string tag = "Open"
    if( stLow.detectedInput >= 0 && stHigh.detectedInput >= 0 )
        tag = stLow.detectedInput != stHigh.detectedInput ? "Mixed" : ( stLow.detectedInput == 1 ? "Controller" : "MnK" )
    foreach( entity viewer in [ pLow, pHigh ] )
    {
        entity other = viewer == pLow ? pHigh : pLow
        int floorNumber = ( viewer == pLow ? lowIdx : highIdx ) + 1
        LocalEventMsg( viewer, "#FS_NULL", format( "ZIP 1v1  |  vs %s  |  %s  |  Floor %d", other.GetPlayerName(), tag, floorNumber ), 2.5 )
    }
    float started = s_custom.zip1v1BoutStart[ r ]

    thread function() : ( started, pLow, pHigh, r, sharedPrimIdx, sharedSecIdx, wantPrimClass, wantSecClass ) {
        WaitFrame()
        WaitFrame()
        if( !s_custom.zip1v1Active || !( r in s_custom.zip1v1Bouts ) ) return
        if( s_custom.zip1v1BoutStart[ r ] != started ) return
        if( IsValid( pLow ) && IsValid( pHigh ) ) FS_EnsureDistinctDuelTeams( pLow, pHigh )
        for( int idx = 0; idx < 2; idx++ )
        {
            entity zp = ( idx == 0 ) ? pLow : pHigh
            if( !IsValid( zp ) || !IsAlive( zp ) ) continue
            FS_PlayerState zst = FS_GetState( zp )
            if( zst.zip1v1Realm != r ) continue
            if( !zp.IsInRealm( r ) )
            {
                FS_SetRealmForPlayer( zp, r )
                FS_EnsureRealmDoors( r, "ttv" )
            }
            if( FS_PatchOn( 41 ) )
            {
                entity w0 = zp.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 )
                entity w1 = zp.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
                string c0 = IsValid( w0 ) ? w0.GetWeaponClassName() : ""
                string c1 = IsValid( w1 ) ? w1.GetWeaponClassName() : ""
                if( c0 != wantPrimClass || c1 != wantSecClass )
                {
                    FS_DiagLog( 41, "ZIP1V1_RE_EQUIP", format( "%s had (%s, %s) after async spawn -> re-equipping shared (%s, %s)", zp.GetPlayerName(), c0, c1, wantPrimClass, wantSecClass ) )
                    FS_Zip1v1_EquipSharedMetaBoutGuns( zp, sharedPrimIdx, sharedSecIdx )
                }
            }
            if( !s_custom.zip1v1BoutWhOff[ r ] )
            {
                if( FS_PatchOn( 38 ) )
                {
                    try { Highlight_SetDeathRecapHighlight( zp, "hackers_wallhack" ) } catch( eDr1 ) {}
                    try { Highlight_SetSpecialHighlight( zp, "hackers_wallhack" ) } catch( eSp1 ) {}
                    try { Highlight_SetEnemyHighlight( zp, "hackers_wallhack" ) } catch( eEn1 ) {}
                }
                else
                {
                    Highlight_SetEnemyHighlight( zp, "hackers_wallhack" )
                    Highlight_SetSpecialHighlight( zp, "hackers_wallhack" )
                }
                zst.lastHighlightTag = "zip_wh"
            }
        }
    }()
}

void function FS_Zip1v1_MatchmakeQueue( float now )
{
	if( !s_custom.zip1v1Active || now >= s_custom.zip1v1EndTime ) return
	for( int i = s_custom.zip1v1Queue.len() - 1; i >= 0; i-- )
	{
		string u = s_custom.zip1v1Queue[ i ]
		entity p = GetPlayerEntityByUID( u )
		if( !FS_Zip1v1_IsEligible( p ) || FS_GetState( p ).zip1v1Realm != -1 )
		{
			if( IsValid( p ) && FS_GetState( p ).zip1v1InQueue ) FS_ZipCloseView( p, FS_GetState( p ) )
			if( IsValid( p ) && ( u in s_custom.playersByUID ) ) s_custom.playersByUID[ u ].zip1v1InQueue = false
			s_custom.zip1v1Queue.remove( i )
		}
	}

	foreach( entity p in GetPlayerArray() )
	{
		if( !FS_Zip1v1_IsEligible( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		if( st.zip1v1Realm != -1 || st.zip1v1InQueue ) continue
		if( now < st.zip1v1RespawnUntil ) continue
		FS_Zip1v1_EnqueuePlayer( p, now )
	}

	// Stable FIFO. Both players get the same exclusive input window.
	array<entity> ready = []
	foreach( string uid in s_custom.zip1v1Queue )
	{
		entity p = GetPlayerEntityByUID( uid )
		if( !IsValid( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		if( now < st.zip1v1RespawnUntil ) continue
		ready.append( p )
	}
	while( ready.len() >= 2 )
	{
		int first = -1
		int second = -1
		int best = -1
		for( int a = 0; a < ready.len() - 1 && first == -1; a++ )
		{
			FS_PlayerState sa = FS_GetState( ready[a] )
			for( int b = a + 1; b < ready.len(); b++ )
			{
				FS_PlayerState sb = FS_GetState( ready[b] )
				bool same = sa.detectedInput >= 0 && sa.detectedInput == sb.detectedInput
				if( !same && now - max( sa.zip1v1QueueSince, sb.zip1v1QueueSince ) < 5.0 ) continue
				if( s_custom.zip1v1Bouts.len() > 0 && sa.zip1v1LastOppUID == ready[b].GetPlatformUID() && now - sa.zip1v1QueueSince < 1.8 ) continue
				int rank = ( same ? 2 : 0 ) + ( sa.zip1v1LastOppUID == ready[b].GetPlatformUID() ? 0 : 1 )
				if( rank <= best ) continue
				first = a
				second = b
				best = rank
			}
		}
		if( first < 0 ) break
		int realm = FS_Zip1v1_AllocRealm()
		if( realm < 0 ) break
		entity pa = ready[first]
		entity pb = ready[second]
		ready.remove( second )
		ready.remove( first )
		s_custom.zip1v1Queue.removebyvalue( pa.GetPlatformUID() )
		s_custom.zip1v1Queue.removebyvalue( pb.GetPlatformUID() )
		FS_Zip1v1_StartBout( pa, pb, realm )
	}
}

int function FS_ZipReturnRealm()
{
	// Fill one DM room at a time. Never reuse a fallback room that still hosts a bout.
	table<int, int> counts = {}
	foreach( int r in s_custom.activeCombatRealms )
		if( !( r in s_custom.zip1v1Bouts ) ) counts[r] <- 0
	if( counts.len() == 0 ) return 1
	foreach( entity other in GetPlayerArray() )
	{
		if( !IsValid( other ) ) continue
		FS_PlayerState os = FS_GetState( other )
		if( os.mode == MODE_DM && os.zipReturned && !os.adminObs && !os.idleHidden && ( os.combatRealm in counts ) )
			counts[os.combatRealm]++
	}
	int cap = s_custom.customRealmSize > 0 ? maxint( 3, s_custom.customRealmSize ) : 6
	int best = -1
	foreach( int r in s_custom.activeCombatRealms )
	{
		if( !( r in counts ) ) continue
		if( counts[r] < cap ) return r
		if( best == -1 || counts[r] < counts[best] ) best = r
	}
	return best > 0 ? best : 1
}

void function FS_ZipReturn( entity p )
{
	if( !IsValid( p ) ) return
	FS_PlayerState st = FS_GetState( p )
	s_custom.zip1v1Queue.fastremovebyvalue( p.GetPlatformUID() )
	int returnRealm = FS_ZipReturnRealm()
	FS_ZipCloseView( p, st )
	st.zipReturned = true
	st.zip1v1Realm = -1
	st.zip1v1InQueue = false
	st.zip1v1QueueSince = 0.0
	st.zip1v1RespawnUntil = 0.0
	st.zip1v1BoutPrimIdx = -1
	st.zip1v1BoutSecIdx = -1
	if( st.mode != MODE_DM || st.adminObs || st.idleHidden || st.labRealm != 0 ) return
	if( FS_IsPlayerSpectating( p ) ) FS_ExitSpectateSafe( p, false )
	st.combatRealm = returnRealm
	st.desiredCombatRealm = returnRealm
	FS_SetRealmForPlayer( p, returnRealm )
	FS_EnsureRealmDoors( returnRealm )
	if( IsAlive( p ) && !st.needsCodeRespawn )
	{
		TpPlayerToSpawnPoint( p )
		PlayerRestoreHP( p, 100, 125 )
		if( FS_PatchOn( 41 ) ) FS_Zip1v1_RestorePersonalWeapons( p )
	}
	else if( GetGameState() == eGameState.Playing && file.tdmState == eTDMState.IN_PROGRESS )
		_HandleRespawn( p )
	st.lastHighlightTag = ""
	FS_RefreshPlayerHighlight( p )
	FS_EventHUD( p, eMsgUI.BIG, "TTV DEATHMATCH", "Back in combat", 2.0 )
}
void function FS_Zip1v1_Tick( float now )
{
	if( s_custom.probeZip && now < s_custom.zip1v1EndTime ) return
    if( !s_custom.zip1v1Active ) return
    if( !FS_PatchOn( 23 ) ) { FS_EndZip1v1Event( true ); return }
    if( FS_PatchOn( 42 ) && !s_custom.zip1v1EndWarned && ( s_custom.zip1v1EndTime - now ) <= 5.0 && ( s_custom.zip1v1EndTime - now ) > 0.5 )
    {
        s_custom.zip1v1EndWarned = true
        FS_DiagLog( 42, "WARN_END_ZIP1V1", "5s end warning sent for 1v1zip" )
        foreach( entity wp in GetPlayerArray() )
        {
            if( !IsValid( wp ) || FS_GetState( wp ).zip1v1InQueue ) continue
            FS_EventHUD( wp, eMsgUI.SWEEP, "ZIP  |  Queue closes in 5s", "Finish your duel!", 4.5 )
        }
    }
	bool closing = now >= s_custom.zip1v1EndTime
	if( closing )
	{
		foreach( entity p in GetPlayerArray() )
		{
			if( !IsValid( p ) ) continue
			FS_PlayerState st = FS_GetState( p )
			if( st.zip1v1InQueue ) FS_ZipReturn( p )
			else if( st.zip1v1Realm == -1 ) st.zipReturned = true
		}
	}

	array<int> boutRealms = []
	foreach( int r, array<string> pair in s_custom.zip1v1Bouts ) boutRealms.append( r )

	foreach( int r in boutRealms )
	{
		if( !( r in s_custom.zip1v1Bouts ) ) continue
		array<string> pair = s_custom.zip1v1Bouts[ r ]
		entity pA = ( pair.len() > 0 ) ? GetPlayerEntityByUID( pair[0] ) : null
		entity pB = ( pair.len() > 1 ) ? GetPlayerEntityByUID( pair[1] ) : null
		bool okA = FS_Zip1v1_IsEligible( pA ) && IsAlive( pA ) && FS_GetState( pA ).zip1v1Realm == r
		bool okB = FS_Zip1v1_IsEligible( pB ) && IsAlive( pB ) && FS_GetState( pB ).zip1v1Realm == r

		if( closing && ( !okA || !okB || now - s_custom.zip1v1BoutStart[r] >= 30.0 ) )
		{
			FS_Zip1v1_FreeRealm( r )
			FS_ZipReturn( pA )
			FS_ZipReturn( pB )
			continue
		}
		if( !okA || !okB )
		{
			FS_Zip1v1_FreeRealm( r )
			if( okA ) { FS_GetState( pA ).lastHighlightTag = ""; FS_RefreshPlayerHighlight( pA ); FS_Zip1v1_EnqueuePlayer( pA, now ) }
			if( okB ) { FS_GetState( pB ).lastHighlightTag = ""; FS_RefreshPlayerHighlight( pB ); FS_Zip1v1_EnqueuePlayer( pB, now ) }
			continue
		}

		if( pA.GetTeam() == pB.GetTeam() ) FS_EnsureDistinctDuelTeams( pA, pB )
		foreach( entity bp in [ pA, pB ] )
		{
			if( FS_IsPlayerSpectating( bp ) ) { FS_ExitSpectateSafe( bp, false ); _HandleRespawn( bp ) }
			if( !bp.IsInRealm( r ) )
			{
				FS_SetRealmForPlayer( bp, r )
				FS_EnsureRealmDoors( r, "ttv" )
			}
			bool bpNotSolid = false
			try { bpNotSolid = ( ( "" + bp.kv.solid ) == "0" ) } catch( eBpS ) {}
			if( IsInvincible( bp ) || FS_GetState( bp ).inFairSpawn || bp.IsPhaseShifted() || bpNotSolid || bp.GetNoTarget() )
				FS_ForceCombatReadyFor1v1( bp )
		}

        if( ( r in s_custom.zip1v1BoutWhOff ) && !s_custom.zip1v1BoutWhOff[ r ] && ( now - s_custom.zip1v1BoutStart[ r ] ) >= 2.0 )
        {
            s_custom.zip1v1BoutWhOff[ r ] = true
            FS_DiagLog( 38, "ZIP1V1_WH_OFF", format( "R#%d: 2s Wallhack expired at dt=%.2fs for %s vs %s", r, now - s_custom.zip1v1BoutStart[ r ], pA.GetPlayerName(), pB.GetPlayerName() ) )
            foreach( entity bp in [ pA, pB ] )
            {
                FS_GetState( bp ).lastHighlightTag = "norm"
                FS_RefreshPlayerHighlight( bp )
            }
        }
	}

	if( !closing ) FS_Zip1v1_MatchmakeQueue( now )
	else if( s_custom.zip1v1Bouts.len() == 0 ) FS_EndZip1v1Event( false )
}
void function FS_Zip1v1_OnPlayerDied( entity victim, entity attacker )
{
	if( !s_custom.zip1v1Active || !IsValid( victim ) ) return
	FS_PlayerState vSt = FS_GetState( victim )
	int r = vSt.zip1v1Realm
	if( r == -1 ) return

	entity winner = null
	if( r in s_custom.zip1v1Bouts )
	{
		string vUid = victim.GetPlatformUID()
		foreach( string u in s_custom.zip1v1Bouts[ r ] )
		{
			if( u != vUid ) { winner = GetPlayerEntityByUID( u ); break }
		}
	}
	float now = Time()
	FS_Zip1v1_FreeRealm( r )
	foreach( entity p in [ victim, winner ] )
	{
		if( !FS_Zip1v1_IsEligible( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		st.lastHighlightTag = ""
		if( p == winner && IsAlive( p ) )
		{
			PlayerRestoreHP( p, 100, 125 )
			WpnAutoReloadOnKill( p )
		}
		st.zip1v1RespawnUntil = now + 0.8
		FS_Zip1v1_EnqueuePlayer( p, now )
		FS_RefreshPlayerHighlight( p )
	}
}
void function FS_Zip1v1_HandlePlayerLeave( entity player, bool fromDisconnect )
{
	if( !IsValid( player ) ) return
	string uid = player.GetPlatformUID()
	s_custom.zip1v1Queue.fastremovebyvalue( uid )
	if( !( uid in s_custom.playersByUID ) ) return
	FS_PlayerState st = s_custom.playersByUID[ uid ]
	int r = st.zip1v1Realm
	st.zip1v1BoutPrimIdx = -1
	st.zip1v1BoutSecIdx = -1
	if( !fromDisconnect ) FS_ZipCloseView( player, st )
	else { st.zipViewSession++; st.zipViewActive = false }
	st.zip1v1Realm = -1
	st.zip1v1InQueue = false
	st.zip1v1QueueSince = 0.0
	st.zip1v1RespawnUntil = 0.0
	if( r != -1 && ( r in s_custom.zip1v1Bouts ) )
	{
		entity opp = null
		foreach( string u in s_custom.zip1v1Bouts[ r ] )
		{
			if( u != uid ) { opp = GetPlayerEntityByUID( u ); break }
		}
		FS_Zip1v1_FreeRealm( r )
		if( FS_Zip1v1_IsEligible( opp ) && IsAlive( opp ) )
		{
			FS_GetState( opp ).lastHighlightTag = "norm"
			FS_RefreshPlayerHighlight( opp )
			FS_Zip1v1_EnqueuePlayer( opp, Time() )
		}
	}
	if( !fromDisconnect && FS_IsPlayerSpectating( player ) )
		FS_ExitSpectateSafe( player, false )
}

void function FS_StartZip1v1Event( float duration )
{
	if( s_custom.labActive != 0 ) FS_LabCloseAll()
    if( !FS_PatchOn( 23 ) ) return
    if( s_custom.endRoundSpidersActive ) return
    if( FS_PatchOn( 36 ) && FS_HasAnyActiveFun() ) FS_StopActiveEvent( false )
    if( s_custom.zip1v1Active ) FS_EndZip1v1Event( false )
    if( s_custom.activeArena != "ttv" ) FS_SwitchArena( null, "ttv" )
    FS_InitZip1v1FloorSpawns()
    FS_ZipPickOverview()

    float now = Time()
    s_custom.pendingLongEvent = ""
    s_custom.zip1v1Active = true
    s_custom.zip1v1EndWarned = false
    s_custom.zip1v1StartTime = now
    s_custom.zip1v1EndTime = now + duration
    s_custom.zip1v1Queue.clear()
    s_custom.zip1v1Bouts.clear()
    s_custom.zip1v1BoutStart.clear()
    s_custom.zip1v1BoutWhOff.clear()

    foreach( entity p in GetPlayerArray() )
    {
        if( !IsValid( p ) ) continue
        FS_PlayerState st = FS_GetState( p )
        st.zipReturned = false
        st.zip1v1LastOppUID = ""
        st.zip1v1Realm = -1
        st.zip1v1InQueue = false
        st.zip1v1RespawnUntil = 0.0
        st.zip1v1BoutPrimIdx = -1
        st.zip1v1BoutSecIdx = -1
        if( FS_Zip1v1_IsEligible( p ) )
        {
            FS_Zip1v1_EnqueuePlayer( p, now )
        }
        else if( !FS_PatchOn( 42 ) || FS_IsOwner( p ) )
            LocalEventMsg( p, "#FS_NULL", format( "ZIP  |  %ds", int( duration ) ), 2.0 )
    }
    // The background tick owns matching, including the first batch.
}

void function FS_EndZip1v1Event( bool notifyPlayers = true )
{
    if( !s_custom.zip1v1Active ) return
    float now = Time()
    float actualDur = ( s_custom.zip1v1StartTime > 0.0 ) ? max( 1.0, now - s_custom.zip1v1StartTime ) : 300.0
    s_custom.zip1v1Active = false
    s_custom.zip1v1EndWarned = false
    s_custom.zip1v1EndTime = 0.0
    s_custom.lastLongEventEndTime = now
    s_custom.lastLongEventDuration = actualDur

    array<int> bouts = []
    foreach( int r, array<string> pair in s_custom.zip1v1Bouts ) bouts.append( r )
    foreach( int r in bouts ) FS_Zip1v1_FreeRealm( r )
    s_custom.zip1v1Queue.clear()
    s_custom.zip1v1Bouts.clear()
    s_custom.zip1v1BoutStart.clear()
    s_custom.zip1v1BoutWhOff.clear()

    foreach( entity p in GetPlayerArray() )
    {
        if( !IsValid( p ) ) continue
        FS_PlayerState st = FS_GetState( p )
        bool wasInZip = ( st.zip1v1Realm != -1 || st.zip1v1InQueue || st.zipViewActive || st.zip1v1BoutPrimIdx != -1 )
        if( wasInZip ) FS_ZipReturn( p )
        else if( notifyPlayers && !st.zipReturned )
            FS_EventHUD( p, eMsgUI.SWEEP, "ZIP 1v1 ended", "TTV Deathmatch", 3.0 )
    }
    FS_RebalanceCombatRealms( false, true )
}

bool function ClientCommand_Fun1v1Zip( entity player, array<string> args )
{
	if( s_custom.probeRunning ) return false
    if( !FS_IsOwner( player ) ) return false
    if( !FS_PatchOn( 23 ) ) { Message( player, "PATCH 23 OFF", "Enable P23 via /patch 23 first!", 3 ); return true }
    if( s_custom.zip1v1Active && args.len() == 0 )
    {
        FS_EndZip1v1Event( true )
        return true
    }
    if( s_custom.pendingLongEvent == "zip" && args.len() == 0 )
    {
        s_custom.pendingLongEvent = ""
        s_custom.pendingLongEventStartAt = 0.0
        s_custom.autoZipPending = false
        Message( player, "1v1 ZIP-FIGHT CANCELLED", "Cancelled 5s pre-start countdown.", 3 )
        return true
    }
    float dur = FS_ParseEventDuration( args, 120.0 )
    if( FS_PatchOn( 42 ) && !args.contains( "now" ) && !s_custom.zip1v1Active )
    {
        s_custom.autoZipPending = false
        s_custom.pendingLongEvent = "zip"
        s_custom.pendingLongEventStartAt = Time() + 5.0
        s_custom.pendingLongEventDur = dur
        FS_DiagLog( 42, "WARN_START_ZIP1V1_CMD", format( "Admin triggered 1v1zip with 5s pre-warning (dur=%.0fs)", dur ) )
        foreach( entity p in GetPlayerArray() )
        {
            if( !IsValid( p ) ) continue
            FS_EventHUD( p, eMsgUI.WAVE, "1v1 ZIP-FIGHT IN 5s!", "Finish your fight — teleporting to 1v1 Zipline Arenas!", 4.5, "ui_ingame_markedfordeath_countdowntoyouaremarked" )
        }
        return true
    }
    FS_StartZip1v1Event( dur )
    return true
}
// [PATCH P23 END]

// ============================================================================
// CHAT COMMANDS (! AND /), /resetguns, PRIVATE CHAT & TYPO HELPER
// ============================================================================
int function FS_Levenshtein( string a, string b )
{
	int la = a.len(); int lb = b.len(); if( la == 0 ) return lb; if( lb == 0 ) return la
	array<int> prev = []; prev.resize( lb + 1 ); array<int> curr = []; curr.resize( lb + 1 )
	for( int j = 0; j <= lb; j++ ) prev[ j ] = j
	for( int i = 0; i < la; i++ )
	{
		curr[ 0 ] = i + 1
		for( int j = 0; j < lb; j++ ) { int cost = ( a.slice( i, i + 1 ) == b.slice( j, j + 1 ) ) ? 0 : 1; curr[ j + 1 ] = minint( minint( curr[ j ] + 1, prev[ j + 1 ] + 1 ), prev[ j ] + cost ) }
		for( int j = 0; j <= lb; j++ ) prev[ j ] = curr[ j ]
	}
	return prev[ lb ]
}

string function FS_FindClosestCmd( string cmd )
{
	array<string> known = [ "rest", "chill", "peace", "afk", "unrest", "fight", "back", "active", "top", "lb", "board", "tdm", "team", "leave", "no", "notdm", "hidetdm", "s", "chal", "duel", "accept", "acc", "end", "stats", "kd", "ping", "unstuck", "rs", "alerts", "spec", "killme", "resetguns", "rguns", "allguns", "random", "wraith", "lifeline", "rlegend", "alllegends", "rchar", "skin", "wskin", "bolo", "mjolnir", "nomelee", "rmelee", "help" ]
	int bestDist = 99; string best = ""
	foreach( string k in known ) { int d = FS_Levenshtein( cmd, k ); if( d < bestDist ) { bestDist = d; best = k } }
	return ( bestDist <= 2 ) ? best : ""
}

void function FS_ShowContextHelp( entity player, FS_PlayerState st, string hint = "" )
{
	s_custom.checkHelp++
	st.noticePages.clear()
	st.readingHelp = true
	if( hint != "" ) st.noticePages.append( hint )
	if( st.mode == MODE_REST )
	{
		st.noticePages.append( "REST  |  /fight or /rest to return  |  AFK limit 2 min" )
		st.noticePages.append( "PLAY  |  /tdm for 2v2  |  /chal <name> for 1v1" )
		st.noticePages.append( "GEAR  |  /resetguns  /skin  /wskin  /bolo  /mjolnir" )
	}
	else if( st.mode == MODE_TDM )
		st.noticePages.append( "2v2  |  /leave to exit  |  /s if someone left  |  /rest" )
	else if( st.mode == MODE_DUEL )
		st.noticePages.append( "DUEL  |  /end for results  |  /leave to exit  |  /rest" )
	else
	{
		st.noticePages.append( "PLAY  |  /chal <name> for 1v1  |  /tdm for 2v2  |  /rest" )
		st.noticePages.append( "MODES  |  /chal const <name>  /active  /spec" )
		st.noticePages.append( "TACTICAL  |  /grapple  /stim  /bubble  /decoy" )
		st.noticePages.append( "MELEE  |  /bolo  /mjolnir  /nomelee  /rmelee" )
		st.noticePages.append( "LOADOUT  |  /rguns  /allguns  /alllegends  /rlegend" )
		st.noticePages.append( "STYLE  |  /<legend>  /skin [lock|0]  /wskin [lock|0]" )
	}
	st.noticePages.append( "STATS  |  /top  /stats  /ping  |  /help to restart" )
	FS_ReadNoticePage( player, st )
}

string function FS_CleanChatString( array<string> args )
{
	if( args.len() == 0 ) return ""
	string a0 = args[0].tolower()
	if( a0 == "say" || a0 == "say_team" ) args.remove( 0 )
	if( args.len() == 0 ) return ""
	string raw = strip( args.join( " " ) )
	if( raw.len() >= 2 )
	{
		string f = raw.slice( 0, 1 ); string l = raw.slice( raw.len() - 1 )
		if( ( f == "\"" && l == "\"" ) || ( f == "'" && l == "'" ) ) raw = strip( raw.slice( 1, raw.len() - 1 ) )
	}
	return raw
}

void function FS_LabLeave( entity p )
{
	if( !IsValid( p ) ) return
	FS_PlayerState st = FS_GetState( p )
	if( st.labRealm == 0 ) return
	st.labRealm = 0
	p.RemoveFromAllRealms()
	foreach( int realm in st.labRealms ) p.AddToRealm( realm )
	st.labRealms.clear()
	if( IsAlive( p ) )
	{
		p.SetVelocity( <0,0,0> )
		p.SetOrigin( st.labOrigin )
		p.SetAngles( st.labAngles )
		if( !st.adminObs && !st.adminGod && st.mode == MODE_DM )
		{
			EnablePlayerCollision( p )
			FS_SetPlayerContentsPeaceful( p, false )
		}
	}
	FS_TTV_Notice( p, "[SHOW] Returned to your previous realm." )
}

void function FS_LabCloseAll()
{
	if( s_custom.labActive == 0 ) return
	s_custom.labActive = 0
	foreach( entity p in GetPlayerArray() ) FS_LabLeave( p )
	FS_ShowClear()
}

bool function FS_LabCanJoin( entity p )
{
	if( !IsValid( p ) || !IsAlive( p ) || FS_IsPlayerSpectating( p ) || p.IsPhaseShifted() ) return false
	FS_PlayerState st = FS_GetState( p )
	return !st.idleHidden && !st.zip1v1InQueue && st.zip1v1Realm == -1 && ( st.mode == MODE_DM || st.mode == MODE_REST )
}

void function FS_LabEnter( entity p, int realm, vector pos, vector ang )
{
	FS_PlayerState st = FS_GetState( p )
	if( st.labRealm == 0 )
	{
		st.labOrigin = p.GetOrigin()
		st.labAngles = p.EyeAngles()
		st.labRealms = p.GetRealms()
	}
	st.labRealm = realm
	FS_DetachObserversOfTarget( p, true )
	if( p.IsZiplining() || p.IsMountingZipline() ) p.Zipline_Stop()
	try { p.GrappleDetach() } catch( err ) {}
	FS_SetRealmForPlayer( p, realm )
	DisablePlayerCollision( p )
	FS_SetPlayerContentsPeaceful( p, true )
	p.SetVelocity( <0,0,0> )
	p.SetOrigin( pos )
	p.SetAngles( ang )
	FS_TTV_Notice( p, "[SHOW] Three lighting previews, 8s each. /back to leave." )
}

void function FS_LabTick( float now )
{
	if( s_custom.labActive == 0 ) return
	entity host = GetPlayerEntityByUID( OWNER_UID )
	if( !IsValid( host ) || !IsAlive( host ) ) { FS_LabCloseAll(); return }
	string title = FS_ShowFrame( now )
	foreach( entity p in GetPlayerArray() )
	{
		if( !IsValid( p ) || FS_GetState( p ).labRealm == 0 ) continue
		if( !IsAlive( p ) ) { FS_LabLeave( p ); continue }
		if( !p.IsInRealm( s_custom.labActive ) ) FS_SetRealmForPlayer( p, s_custom.labActive )
		if( title != "" ) LocalEventMsg( p, "#FS_NULL", title, 2.0 )
	}
}

bool function FS_LabCommand( entity player, array<string> parts )
{
	string cmd = parts[0]
	FS_PlayerState st = FS_GetState( player )
	if( cmd == "show" && FS_IsOwner( player ) )
	{
		if( parts.len() != 2 || ( parts[1] != "ttv" && parts[1] != "con" ) )
		{
			FS_TTV_Notice( player, "Use /show ttv or /show con." )
			return true
		}
		if( !FS_LabCanJoin( player ) || FS_HasAnyActiveFun() || s_custom.zip1v1Active || s_custom.pendingLongEvent != "" || file.tdmState != eTDMState.IN_PROGRESS )
		{
			FS_TTV_Notice( player, "Start a preview from DM or admin mode between events." )
			return true
		}
		int realm = parts[1] == "ttv" ? 56 : 57
		if( !FS_ShowBuild( realm ) ) { FS_LabCloseAll(); FS_TTV_Notice( player, "Preview failed. Check the server log." ); return true }
		s_custom.labActive = realm
		vector pos = realm == 56 ? <9762,5399,-4292> : <2252,5765,-3404>
		vector ang = realm == 56 ? <-18,0,0> : <0,-145,0>
		foreach( entity member in GetPlayerArray() )
			if( IsValid( member ) && ( member == player || FS_GetState( member ).labRealm != 0 ) ) FS_LabEnter( member, realm, pos, ang )
		return true
	}
	if( st.labRealm == 0 ) return false
	if( cmd == "back" )
	{
		if( FS_IsOwner( player ) ) FS_LabCloseAll()
		else FS_LabLeave( player )
		return true
	}
	if( cmd == "invite" && FS_IsOwner( player ) && parts.len() == 2 )
	{
		array<entity> matches = []
		foreach( entity p in GetPlayerArray() )
			if( IsValid( p ) && p != player && p.GetPlayerName().tolower().find( parts[1] ) == 0 ) matches.append( p )
		if( matches.len() != 1 ) { FS_TTV_Notice( player, "Use a unique player name prefix." ); return true }
		if( !FS_LabCanJoin( matches[0] ) ) { FS_TTV_Notice( player, "This player is busy." ); return true }
		FS_LabEnter( matches[0], st.labRealm, player.GetOrigin(), player.EyeAngles() )
		return true
	}
	FS_TTV_Notice( player, "[SHOW] Use /room <message> or /back." )
	return true
}

bool function FS_LabChat( entity player, string raw )
{
	if( FS_GetState( player ).labRealm == 0 || raw.len() < 7 || raw.slice( 0, 6 ).tolower() != "/room " ) return false
	try { if( player.p.bTextmute ) return true } catch( mutedErr ) { return true }
	string uid = player.GetPlatformUID()
	if( uid in s_custom.chatCmdRate && Time() < s_custom.chatCmdRate[uid] + 0.4 ) return true
	s_custom.chatCmdRate[uid] <- Time()
	foreach( entity p in GetPlayerArray() )
		if( IsValid( p ) && FS_GetState( p ).labRealm == FS_GetState( player ).labRealm )
			FS_RelayPlayerChat( p, raw.slice( 6 ), false, "[SHOW] " + player.GetPlayerName() )
	return true
}
void function FS_BroadcastGlobalChat( entity player, string rawOrig, bool fromEngineSay )
{
	bool muted = false
	try { muted = player.p.bTextmute } catch( eM ) {}
	if( muted ) return

	string uid = player.GetPlatformUID()
	if( ( uid in s_custom.chatCmdRate ) && Time() < s_custom.chatCmdRate[ uid ] + 0.35 ) return
	s_custom.chatCmdRate[ uid ] <- Time()

	FS_PlayerState st = FS_GetState( player )
	st.lastMoveTime = Time(); st.afkWarned = false

	string tag = ""
	if( st.zip1v1InQueue ) tag = "[ZIP] "
	else if( FS_IsPlayerSpectating( player ) ) tag = "[SPEC] "
	else if( st.mode == MODE_TDM ) tag = "[2v2] "
	else if( st.mode == MODE_DUEL ) tag = "[DUEL] "
	else if( st.mode == MODE_REST ) tag = "[REST] "
	else if( st.adminObs && !st.adminInvis ) tag = "[ADMIN] "

	string modeLbl = "DM"
	if( st.mode == MODE_REST ) modeLbl = "REST"
	else if( st.mode == MODE_TDM ) modeLbl = "2v2"
	else if( st.mode == MODE_DUEL ) modeLbl = "DUEL"
	else if( st.mode == MODE_SHADOWBAN ) modeLbl = "SBAN"
	if( st.zip1v1InQueue ) modeLbl = "ZIP"
	else if( FS_IsPlayerSpectating( player ) ) modeLbl = "SPEC"
	FS_AppendChatLog( player, st.combatRealm, modeLbl, rawOrig )
	if( s_custom.monitorEnabled ) FS_MonitorRecord( "CHAT", player, FS_MonitorClean( player.GetPlayerName() ) + "|" + FS_MonitorClean( rawOrig ) )

	string senderName = player.GetPlayerName()
	string fullMsg = tag + rawOrig
	printt( format( "[CHAT] %s: %s", senderName, fullMsg ) )

	if( !fromEngineSay )
	{
		FS_RelayPlayerChat( null, fullMsg, false, senderName )
		return
	}

	bool engineAlive = IsAlive( player )
	foreach( entity p in GetPlayerArray() )
	{
		if( !IsValid( p ) || p == player ) continue
		bool sameRealm = p.DoesShareRealms( player )
		if( engineAlive && sameRealm && IsAlive( p ) ) continue
		if( !engineAlive && sameRealm && !IsAlive( p ) ) continue
		FS_RelayPlayerChat( p, fullMsg, false, senderName )
	}
}

bool function FSDM_OnSayCallback( entity player, array<string> args )
{
	if( !IsValid( player ) ) return false
	string rawOrig = FS_CleanChatString( clone args )
	if( rawOrig == "" ) return true
	if( FS_LabChat( player, rawOrig ) ) return true

	string prefix = rawOrig.slice( 0, 1 )
	if( ( prefix == "!" || prefix == "/" ) && rawOrig.len() >= 2 )
	{
		FS_ProcessChatCommand( player, rawOrig.tolower() )
		return true
	}

	FS_BroadcastGlobalChat( player, rawOrig, true )
	return true
}

bool function FSDM_OnSayTeamCallback( entity player, array<string> args )
{
	if( !IsValid( player ) ) return false
	string rawOrig = FS_CleanChatString( clone args )
	if( rawOrig == "" ) return true
	if( FS_LabChat( player, rawOrig ) ) return true

	string prefix = rawOrig.slice( 0, 1 )
	if( ( prefix == "!" || prefix == "/" ) && rawOrig.len() >= 2 )
	{
		FS_ProcessChatCommand( player, rawOrig.tolower() )
		return true
	}

	FS_BroadcastGlobalChat( player, rawOrig, false )
	return true
}

// Keep the normal /rest exit path. While ZIP accepts players, skip the
// ordinary DM teleport and spawn immunity on the way back into matchmaking.
bool function FS_ZipCombatCommand( entity player, FS_PlayerState st, string cmd )
{
	if( !s_custom.zip1v1Active || s_custom.probeZip ) return false
	bool fight = cmd == "fight" || cmd == "unrest" || cmd == "back" || cmd == "dm" || cmd == "active"
	bool toggleRest = st.mode == MODE_REST && ( cmd == "rest" || cmd == "chill" || cmd == "peace" || cmd == "afk" )
	bool leaveMatch = ( st.mode == MODE_DUEL || st.mode == MODE_TDM ) && ( cmd == "leave" || cmd == "quit" || cmd == "exit" )
	if( !fight && !toggleRest && !leaveMatch && !( st.mode == MODE_DUEL && cmd == "end" ) ) return false
	// Repeated /fight must never treat the queue camera as /spec or move an active fighter.
	if( st.zip1v1InQueue || st.zip1v1Realm != -1 ) return true
	if( st.zipReturned || Time() >= s_custom.zip1v1EndTime || !FS_PatchOn( 23 ) ) return false
	if( st.labRealm != 0 || st.adminObs || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded ) return false

	int fromMode = st.mode
	FS_ClearIdleHiddenOnCmd( player )
	if( FS_IsPlayerSpectating( player ) || st.specSwitchingRealm ) FS_ExitSpectateSafe( player, false )
	FS_DetachObserversOfTarget( player, true )
	if( fromMode == MODE_TDM ) FS_TDM_HandlePlayerLeave( player, false )
	if( fromMode == MODE_DUEL ) FS_Duel_HandlePlayerLeave( player, false )
	if( fromMode == MODE_REST )
	{
		st.mode = MODE_DM
		st.combatRealm = st.desiredCombatRealm
		FS_SetPlayerContentsPeaceful( player, false )
		EnablePlayerCollision( player )
		if( !FS_IsPlayerProtectedAdmin( player ) ) FS_ForceClearInvincible( player )
	}
	if( !FS_Zip1v1_IsEligible( player ) )
	{
		Message( player, "ZIP 1v1", "Could not join the queue.", 2.0 )
		return true
	}
	player.Signal( "FS_CancelFairSpawn" )
	FS_TTV_SetFairSpawnActive( player, false, 0.0 )
	st.lastHighlightTag = ""
	FS_Zip1v1_EnqueuePlayer( player, Time() )
	FS_RefreshPlayerHighlight( player )
	if( st.zip1v1InQueue )
	{
		if( fromMode == MODE_REST ) s_custom.checkZipFromRest++
		if( fromMode == MODE_DUEL ) s_custom.checkZipFromDuel++
		if( fromMode == MODE_TDM ) s_custom.checkZipFromTdm++
	}
	return true
}

void function FS_ProcessChatCommand( entity player, string raw )
{
	string uid = player.GetPlatformUID()
	if( ( uid in s_custom.chatCmdRate ) && Time() < s_custom.chatCmdRate[ uid ] + 0.4 ) return
	s_custom.chatCmdRate[ uid ] <- Time()

	array<string> parts = split( raw.slice( 1 ), " " )
	if( parts.len() == 0 ) return
	string cmd = parts[0]
	FS_PlayerState st = FS_GetState( player )
	st.lastMoveTime = Time(); st.lastActiveInputTime = Time(); st.afkWarned = false
	if( cmd == "debug" && FS_IsOwner( player ) && !s_custom.endRoundSpidersActive )
	{
		try { FS_ProbeCommand( player, parts.len() > 1 ? parts[1] : "" ) }
		catch( cmdErr )
		{
			if( s_custom.probeRunning ) FS_ProbeFinish( false )
			FS_SpiderLabStop( "Ошибка команды" )
			LocalEventMsg( player, "#FS_NULL", "Test unavailable. Check the latest TXT.", 4.0 )
		}
		return
	}
	if( ( s_custom.probeRunning || FS_SpiderLabActive() ) && FS_IsOwner( player ) ) return
	if( s_custom.endRoundSpidersActive )
	{
		if( cmd == "aid" ) FS_SiegeAid( player )
		else FS_TTV_Notice( player, "[SIEGE] Commands are locked. Eliminated players can use /aid once." )
		return
	}
	if( cmd == "siege" && FS_IsOwner( player ) )
	{
		if( parts.len() == 2 && parts[1] == "endround" && FS_PatchOn( 21 ) && file.tdmState == eTDMState.IN_PROGRESS && !s_custom.endRoundSpidersChecked && g_fCurrentRoundEndTime > Time() + 36.0 )
		{
			bool canPlay = false
			foreach( entity participant in GetPlayerArray() )
				if( FS_SiegeEligible( participant ) ) { canPlay = true; break }
			if( !canPlay )
			{
				LocalEventMsg( player, "#FS_NULL", "Siege needs a player outside admin mode.", 3.5 )
				return
			}
			s_custom.siegeForce = true
			g_fCurrentRoundEndTime = Time() + 35.5
			SetGlobalNetTime( "flowstate_DMRoundEndTime", g_fCurrentRoundEndTime )
			LocalEventMsg( player, "#FS_NULL", "Starting the finale.", 2.0 )
		}
		else if( parts.len() == 2 && parts[1] == "endround" )
			LocalEventMsg( player, "#FS_NULL", "Needs P21 and an active round with more than 36 seconds left.", 4.0 )
		else if( parts.len() == 3 )
		{
			try
			{
				int cap = maxint( 1, minint( 160, parts[1].tointeger() ) )
				int depth = maxint( 800, minint( 3500, parts[2].tointeger() ) )
				FS_SiegeConfigure( cap, depth )
				FS_TTV_Notice( player, format( "[SIEGE] NPC budget %d, approach distance %d.", cap, depth ) )
			}
			catch( err ) { FS_TTV_Notice( player, "Usage: /siege 96 2700" ) }
		}
		else if( parts.len() == 1 && !s_custom.endRoundSpidersChecked && FS_PatchOn( 21 ) )
		{
			s_custom.siegeForce = !s_custom.siegeForce
			FS_TTV_Notice( player, s_custom.siegeForce ? "[SIEGE] Forced for this round's finale." : "[SIEGE] Back to 50%." )
		}
		return
	}
	if( cmd == "more" ) { FS_ReadNoticePage( player, st ); return }
	if( FS_LabCommand( player, parts ) ) return

	if( cmd == "monitor" && FS_IsOwner( player ) )
	{
		s_custom.monitorEnabled = !s_custom.monitorEnabled
		s_custom.monitorBuffer = ""
		foreach( entity mp in GetPlayerArray() )
		{
			if( !IsValid( mp ) ) continue
			FS_PlayerState ms = FS_GetState( mp )
			ms.monitorStreak = 0
			ms.monitorShots = 0
			ms.monitorHits = 0
			ms.monitorLastHit = 0
		}
		FS_TTV_Notice( player, s_custom.monitorEnabled ? "[MONITOR] Local telemetry enabled." : "[MONITOR] Local telemetry disabled." )
		return
	}
	array<string> bArg = []
	if( parts.len() > 1 ) bArg.append( parts[1] )
	if( cmd == "wh" && FS_IsOwner( player ) ) { ClientCommand_AdminWH( player, [] ); return }
	if( ( cmd == "kick" || cmd == "akick" || cmd == "skick" ) && FS_IsOwner( player ) )
	{
		array<string> kArgs = []
		for( int ki = 1; ki < parts.len(); ki++ ) if( parts[ki] != "" ) kArgs.append( parts[ki] )
		ClientCommand_FlowstateKick( player, kArgs )
		return
	}
	if( cmd == "weather" && FS_IsOwner( player ) )
	{
		array<string> wArgs = []
		for( int wi = 1; wi < parts.len(); wi++ ) wArgs.append( parts[wi] )
		ClientCommand_AdminWeather( player, wArgs )
		return
	}
	// [PATCH P00 BEGIN]
	if( FS_IsOwner( player ) && ( cmd == "patch" || cmd == "fspatch" ) )
	{
		array<string> cArgs = []
		for( int ci = 1; ci < parts.len(); ci++ ) cArgs.append( parts[ci] )
		ClientCommand_FSPatch( player, cArgs )
		return
	}
	// [PATCH P00 END]
	if( cmd == "bgroup" && FS_IsOwner( player ) ) { ClientCommand_BuilderGroup( player, bArg ); return }
	if( cmd == "bgroups" && FS_IsOwner( player ) ) { ClientCommand_BuilderGroupsList( player, [] ); return }
	if( cmd == "bgroup_del" && FS_IsOwner( player ) ) { ClientCommand_BuilderGroupDel( player, bArg ); return }
	if( cmd == "bgroup_vis" && FS_IsOwner( player ) ) { ClientCommand_BuilderGroupVis( player, bArg ); return }
	if( cmd == "bgroup_move" && FS_IsOwner( player ) ) { array<string> gmArgs = []; for( int gi = 1; gi < parts.len(); gi++ ) gmArgs.append( parts[gi] ); ClientCommand_BuilderGroupMove( player, gmArgs ); return }
	if( cmd == "bheight" && FS_IsOwner( player ) ) { ClientCommand_BuilderHeight( player, bArg ); return }
	if( cmd == "bdist" && FS_IsOwner( player ) ) { ClientCommand_BuilderWallDist( player, bArg ); return }
	if( ( cmd == "bfind" || cmd == "findprop" || cmd == "searchprop" || cmd == "bf" ) && FS_IsOwner( player ) )
	{
		string q = ""
		for( int i = 1; i < parts.len(); i++ )
		{
			if( parts[i] == "" ) continue
			if( q != "" ) q += " "
			q += parts[i]
		}
		FS_BuilderSearchRun( player, q, false, 1 )
		return
	}

	if( ( cmd == "bnext" || cmd == "bn" ) && FS_IsOwner( player ) ) { FS_BuilderSearchRun( player, "", true, 1 ); return }
	if( ( cmd == "bprev" || cmd == "bp" ) && FS_IsOwner( player ) ) { FS_BuilderSearchRun( player, "", true, -1 ); return }
	if( cmd == "bfav" && FS_IsOwner( player ) ) { FS_BuilderBookmarkCurrentProp( player ); return }
	if( cmd == "bstep" && FS_IsOwner( player ) )
	{
		if( parts.len() >= 2 )
		{
			try {
				int stp = parts[1].tointeger()
				if( stp == 1 || stp == 3 || stp == 5 || stp == 10 ) s_custom.builderBrowseStep = stp
			} catch( eStp ) {}
		}
		else
		{
			if( s_custom.builderBrowseStep == 1 ) s_custom.builderBrowseStep = 3
			else if( s_custom.builderBrowseStep == 3 ) s_custom.builderBrowseStep = 5
			else if( s_custom.builderBrowseStep == 5 ) s_custom.builderBrowseStep = 10
			else s_custom.builderBrowseStep = 1
		}
		FS_BuilderHUD( player, format( "BROWSE STEP: x%d", s_custom.builderBrowseStep ), "1 / 3 / 5 / 10 props per Arrow" )
		return
	}

	if( ( cmd == "rgb" || cmd == "color" ) && FS_IsOwner( player ) )
	{
		if( parts.len() < 4 ) { FS_TTV_Notice( player, "Usage: /rgb <R 0..255> <G 0..255> <B 0..255>", true ); return }
		try {
			int rCol = clamp( parts[1].tointeger(), 0, 255 ).tointeger()
			int gCol = clamp( parts[2].tointeger(), 0, 255 ).tointeger()
			int bCol = clamp( parts[3].tointeger(), 0, 255 ).tointeger()
			if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" )
			{
				FS_ApplyGroupColor( player, s_custom.builderSelectedGroup, rCol, gCol, bCol )
				return
			}
			FS_StudioProp ornull sp = FS_GetSelectedStudioProp()
			if( sp == null ) { FS_TTV_Notice( player, "No studio prop selected!", true ); return }
			FS_StudioProp s = expect FS_StudioProp( sp )
			FS_PushBuilderUndo( s, "state", false )
			s.isBuiltin = false
			s.colorStr = format( "%d %d %d", rCol, gCol, bCol )
			s.glowColor = < float( rCol ) / 255.0, float( gCol ) / 255.0, float( bCol ) / 255.0 >
			FS_RespawnStudioProp( s )
			FS_WriteStudioExportFile()
			Message( player, "RGB COLOR", s.colorStr, 2.5 )
			FS_TTV_Notice( player, format( "[STUDIO #%d] Color set to %s", s.id, s.colorStr ), true )
		} catch( eRgb ) { FS_TTV_Notice( player, "Usage: /rgb 255 0 120", true ) }
		return
	}

	if( cmd == "resetguns" || cmd == "rguns" || cmd == "randomguns" || cmd == "random" )
	{
		if( s_custom.funFreezeActive || ( uid in s_custom.frozenUIDs ) ) { Message( player, "FROZEN", "Cannot reset guns during countdown!", 3 ); return }
		if( FS_IsWeaponLockedEvent( player ) ) { Message( player, "EVENT ACTIVE", "Weapons are locked during this event!", 3 ); return }
		ClientCommand_ResetSavedWeapons( player, [] )
		if( IsAlive( player ) && !st.adminObs )
		{
			FS_ClearAkimboForPlayer( player )
			player.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 )
			player.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
			GiveRandomPrimaryWeaponMetagame( player )
			GiveRandomSecondaryWeaponMetagame( player )
			WpnPulloutOnRespawn( player, 0 )
			if( s_custom.activeEvent == "akimbo" ) FS_SyncAkimboForPlayer( player )
			if( s_custom.activeEvent == "jumppad" ) FS_ApplyJumpPadSpreadMod( player, true )
		}
		Message( player, "RANDOM GUNS ON", "WEAPONS MENU lock cleared — random guns active!", 4 )
		return
	}

	if( cmd == "top" || cmd == "lb" || cmd == "board" || cmd == "scores" )
	{
		FS_TTV_Notice( player, FS_GetGlobalLeaderboardText() )
		return
	}
	if( cmd == "killme" || cmd == "selfkill" || cmd == "suicide" || cmd == "die" )
	{
		if( IsAlive( player ) ) player.Die( player, player, { damageSourceId = eDamageSourceId.damagedef_suicide } )
		return
	}
	if( FS_ZipCombatCommand( player, st, cmd ) ) return
	if( cmd == "active" )
	{
		if( st.adminObs || st.mode == MODE_TDM || st.mode == MODE_DUEL ) { Message( player, "/active", "Only available in Solo DM / Rest!", 3 ); return }
		bool wasIdleAct = st.idleHidden
		if( wasIdleAct ) FS_ClearIdleHiddenOnCmd( player )
		if( s_custom.activeCombatRealms.len() <= 1 )
		{
			st.preferActiveRealm = true
			bool wasSpecSingle = FS_IsPlayerSpectating( player )
			if( wasSpecSingle ) FS_ExitSpectateSafe( player, false )
			if( !IsAlive( player ) || wasSpecSingle || wasIdleAct || st.needsCodeRespawn ) _HandleRespawn( player )
			Message( player, "HOT REALM", "Only 1 active DM realm — everyone is here!", 3 )
			return
		}
		float lastA = ( uid in s_custom.lastActiveCmdTime ) ? s_custom.lastActiveCmdTime[ uid ] : -99.0
		if( Time() - lastA < 12.0 ) { Message( player, "/active COOLDOWN", format( "Wait %ds!", int( 12.0 - ( Time() - lastA ) ) ), 2.5 ); return }
		if( st.mode == MODE_DM && Time() - st.lastCombatTime < 4.0 ) { Message( player, "/active", "Wait 4s out of combat before swapping realms!", 3 ); return }

		bool wasSpecAct = FS_IsPlayerSpectating( player )
		if( wasSpecAct ) FS_ExitSpectateSafe( player, false )
		FS_DetachObserversOfTarget( player, true )
		s_custom.lastActiveCmdTime[ uid ] <- Time()
		st.preferActiveRealm = true
		if( st.mode == MODE_REST ) { st.mode = MODE_DM; FS_SetPlayerContentsPeaceful( player, false ); EnablePlayerCollision( player ); if( !FS_IsPlayerProtectedAdmin( player ) ) FS_ForceClearInvincible( player ) }
		int hot = FS_GetHottestCombatRealm()
		st.combatRealm = hot
		st.desiredCombatRealm = hot
		FS_SetRealmForPlayer( player, hot )
		FS_EnsureRealmDoors( hot )
		if( !IsAlive( player ) || wasSpecAct || wasIdleAct || st.needsCodeRespawn ) _HandleRespawn( player )
		else { TpPlayerToSpawnPoint( player ); thread Flowstate_GrantSpawnImmunity( player, 4.0 ) }
		FS_RebalanceCombatRealms( true )
		FS_EventHUD( player, eMsgUI.BIG, "ACTIVE FIGHT REALM", format( "Moved to hottest Realm #%d!", hot ), 4 )
		FS_TTV_Notice( player, format( "Moved to hottest Combat Realm #%d!", hot ) )
		return
	}
	if( cmd == "rest" || cmd == "chill" || cmd == "peace" || cmd == "afk" )
	{
		bool leavingZip = st.zip1v1InQueue || st.zip1v1Realm != -1
		if( leavingZip ) FS_Zip1v1_HandlePlayerLeave( player, false )
		bool wasIdleRest = st.idleHidden
		if( wasIdleRest ) FS_ClearIdleHiddenOnCmd( player )
		bool wasSpecRest = FS_IsPlayerSpectating( player )
		if( wasSpecRest ) FS_ExitSpectateSafe( player, false )
		FS_DetachObserversOfTarget( player, true )
		if( st.mode == MODE_REST )
		{
			player.Signal( "FS_CancelFairSpawn" ); FS_TTV_SetFairSpawnActive( player, false, 0.0 )
			st.mode = MODE_DM; FS_SetPlayerContentsPeaceful( player, false ); EnablePlayerCollision( player ); FS_RebalanceCombatRealms( false )
			st.combatRealm = ( s_custom.activeEvent == "jumppad" ) ? 1 : st.desiredCombatRealm
			FS_SetRealmForPlayer( player, st.combatRealm ); FS_EnsureRealmDoors( st.combatRealm )
			if( !IsAlive( player ) || wasSpecRest || wasIdleRest || st.needsCodeRespawn )
			{
				_HandleRespawn( player )
			}
			else
			{
				if( !FS_IsPlayerProtectedAdmin( player ) ) FS_ForceClearInvincible( player )
				if( player.GetModelScale() != 1.0 && s_custom.modScaleMode == 0 && !s_custom.modVampDyn ) player.SetModelScale( 1.0 )
				TpPlayerToSpawnPoint( player ); PlayerRestoreHP( player, 100, 125 )
				if( s_custom.activeEvent != "" ) FS_ApplyEventToPlayer( player )
				thread Flowstate_GrantSpawnImmunity( player, 5.0 )
			}
			st.lastHighlightTag = ""; FS_RefreshPlayerHighlight( player )
			Message( player, "COMBAT DM", format( "Entered Combat Realm #%d!", st.combatRealm ), 4 )
			FS_TTV_Notice( player, format( "Returned to Combat Realm #%d!", st.combatRealm ) )
			return
		}
		if( st.mode == MODE_TDM ) FS_TDM_HandlePlayerLeave( player, false )
		if( st.mode == MODE_DUEL ) FS_Duel_HandlePlayerLeave( player, false )
		player.Signal( "FS_CancelFairSpawn" ); FS_TTV_SetFairSpawnActive( player, false, 0.0 )
		FS_ClearAkimboForPlayer( player )
		st.wantsTDM = false; st.mode = MODE_REST; st.lastMoveTime = Time(); st.afkWarned = false
		FS_SetRealmForPlayer( player, REALM_REST ); FS_EnsureRealmDoors( REALM_REST ); FS_SetPlayerContentsPeaceful( player, true ); SetTeam( player, st.soloTeam )
		st.lastHighlightTag = ""; FS_RefreshPlayerHighlight( player )
		if( !IsAlive( player ) || wasSpecRest || wasIdleRest || st.needsCodeRespawn ) _HandleRespawn( player )
		FS_RebalanceCombatRealms( true )
		if( leavingZip && player.IsInRealm( REALM_REST ) ) s_custom.checkZipToRest++
		string rmsg = "No damage, no bodyblock, no door breaking! (5m AFK kick)\nType /rest or /fight to return, or /tdm to queue 2v2 from here."
		Message( player, "PEACE / CHILL ROOM", "No damage or body blocking. Use /rest to return.", 5.0 )
		FS_TTV_Notice( player, "[PEACE / CHILL ROOM]\n" + rmsg )
		return
	}
	if( cmd == "unrest" || cmd == "fight" || cmd == "back" || cmd == "dm" )
	{
		bool wasIdleFight = st.idleHidden
		if( wasIdleFight ) FS_ClearIdleHiddenOnCmd( player )
		bool wasSpecFight = FS_IsPlayerSpectating( player )
		if( wasSpecFight ) FS_ExitSpectateSafe( player, false )
		FS_DetachObserversOfTarget( player, true )
		if( st.mode != MODE_REST ) { if( !IsAlive( player ) || wasSpecFight || wasIdleFight || st.needsCodeRespawn ) { FS_RebalanceCombatRealms( false ); st.combatRealm = ( s_custom.activeEvent == "jumppad" ) ? 1 : st.desiredCombatRealm; FS_SetRealmForPlayer( player, st.combatRealm ); FS_EnsureRealmDoors( st.combatRealm ); _HandleRespawn( player ) }; Message( player, "SOLO DM", "Returned to combat!", 3 ); return }
		player.Signal( "FS_CancelFairSpawn" ); FS_TTV_SetFairSpawnActive( player, false, 0.0 )
		st.mode = MODE_DM; FS_SetPlayerContentsPeaceful( player, false ); EnablePlayerCollision( player ); FS_RebalanceCombatRealms( false )
		st.combatRealm = ( s_custom.activeEvent == "jumppad" ) ? 1 : st.desiredCombatRealm
		FS_SetRealmForPlayer( player, st.combatRealm ); FS_EnsureRealmDoors( st.combatRealm )
		if( !IsAlive( player ) || wasSpecFight || st.needsCodeRespawn )
		{
			_HandleRespawn( player )
		}
		else
		{
			if( !FS_IsPlayerProtectedAdmin( player ) ) FS_ForceClearInvincible( player )
			if( player.GetModelScale() != 1.0 && s_custom.modScaleMode == 0 && !s_custom.modVampDyn ) player.SetModelScale( 1.0 )
			TpPlayerToSpawnPoint( player ); PlayerRestoreHP( player, 100, 125 )
			if( s_custom.activeEvent != "" ) FS_ApplyEventToPlayer( player )
			thread Flowstate_GrantSpawnImmunity( player, 5.0 )
		}
		st.lastHighlightTag = ""; FS_RefreshPlayerHighlight( player )
		Message( player, "COMBAT DM", format( "Entered Combat Realm #%d!", st.combatRealm ), 4 )
		FS_TTV_Notice( player, format( "Entered Combat Realm #%d!", st.combatRealm ) )
		return
	}
			if( FS_IsOwner( player ) && ( cmd.find( "dlight" ) == 0 || cmd == "wsprite" || cmd == "bundo" || cmd == "bredo" || cmd == "b2pt" || cmd == "2pt" || cmd == "bchain" || cmd == "bsag" || cmd == "bspaced" || cmd == "bgap" || cmd == "bwall" || cmd == "btile" || cmd == "bwall_test" || cmd == "bwall_flip" || cmd == "bchain_add" || cmd == "bchain_clear" || cmd == "bchain_colors" || cmd == "bpaste" || cmd == "bgroup_rgb" || cmd == "bgrgb" || cmd == "bgroup_glow" || cmd == "bgglow" || cmd == "bgroup_shift" || cmd == "bgshift" || cmd == "bgroup_scale" || cmd == "bgscale" || cmd == "bgroup_rot" || cmd == "bgrot" || cmd == "bgroup_sel" || cmd == "bgsel" || cmd == "bgroup_unsel" || cmd == "ssave" || cmd == "sload" || cmd == "sauto" || cmd == "sscenes" || cmd == "sdel" ) )
			{
				array<string> cArgs = []
				for( int ci = 1; ci < parts.len(); ci++ ) cArgs.append( parts[ci] )
				if( cmd == "bundo" ) { FS_BuilderUndo( player ); return }
				if( cmd == "bredo" ) { FS_BuilderRedo( player ); return }
				if( cmd == "b2pt" || cmd == "2pt" ) { FS_ToggleTwoPtMode( player ); return }
				if( cmd == "bwall" || cmd == "btile" ) { FS_HandleWallTilerChatCmd( player, cArgs ); return }
				if( cmd == "bwall_test" ) { ClientCommand_WallTestShowcase( player, cArgs ); return }
				if( cmd == "bwall_flip" ) { if( s_custom.builderGroupSelectMode && s_custom.builderSelectedGroup != "" ) FS_FlipGroupTilesInPlace( player, s_custom.builderSelectedGroup ); else { s_custom.builderWallFlipFace = !s_custom.builderWallFlipFace; FS_BuilderHUD( player, "WALL FACE FLIP", s_custom.builderWallFlipFace ? "REVERSED" : "NORMAL" ) }; return }
				if( cmd == "bchain_add" ) { FS_TwoPtTogglePatternProp( player ); return }
				if( cmd == "bchain_clear" ) { FS_TwoPtClearPattern( player ); return }
				if( cmd == "bchain_colors" ) { FS_HandleChainColorsCmd( player, cArgs ); return }
				if( cmd == "bspaced" || cmd == "bgap" ) { FS_HandleSpacedChatCmd( player, cmd, cArgs ); return }
				if( cmd == "bpaste" ) { FS_PasteStyleAction( player, cArgs.len() >= 1 && cArgs[0].tolower() == "scale" ); return }
				if( cmd == "bgroup_rgb" || cmd == "bgrgb" ) { ClientCommand_BuilderGroupRGB( player, cArgs ); return }
				if( cmd == "bgroup_glow" || cmd == "bgglow" ) { ClientCommand_BuilderGroupGlow( player, cArgs ); return }
				if( cmd == "bgroup_shift" || cmd == "bgshift" ) { ClientCommand_BuilderGroupShift( player, cArgs ); return }
				if( cmd == "bgroup_scale" || cmd == "bgscale" ) { ClientCommand_BuilderGroupScale( player, cArgs ); return }
				if( cmd == "bgroup_rot" || cmd == "bgrot" ) { ClientCommand_BuilderGroupRot( player, cArgs ); return }
				if( cmd == "bgroup_sel" || cmd == "bgsel" ) { ClientCommand_BuilderGroupSelect( player, cArgs ); return }
				if( cmd == "bgroup_unsel" ) { s_custom.builderGroupSelectMode = false; s_custom.builderSelectedGroup = ""; FS_RefreshGroupSelectionVisuals(); FS_BuilderHUD( player, "GROUP UNSELECTED", "Back to single prop mode" ); return }
				if( cmd == "ssave" ) { ClientCommand_StudioSaveScene( player, cArgs ); return }
				if( cmd == "sload" ) { ClientCommand_StudioLoadScene( player, cArgs ); return }
				if( cmd == "sauto" ) { ClientCommand_StudioAutoloadScene( player, cArgs ); return }
				if( cmd == "sscenes" ) { ClientCommand_StudioScenesList( player, cArgs ); return }
				if( cmd == "sdel" ) { ClientCommand_StudioDelScene( player, cArgs ); return }
				if( cmd == "bchain" )
				{
					if( parts.len() >= 2 )
					{
						string cArg = parts[1].tolower()
						if( cArg == "auto" ) s_custom.builderTwoPtCount = 0
						else { try { s_custom.builderTwoPtCount = clamp( cArg.tointeger(), 0, 30 ).tointeger() } catch( eCh ) {} }
					}
					if( parts.len() >= 3 )
					{
						try { s_custom.builderTwoPtSag = clamp( parts[2].tofloat(), -300.0, 300.0 ) } catch( eSg ) {}
					}
					string cLbl = ( s_custom.builderTwoPtCount == 0 ) ? "AUTO (Keep Scale)" : ( ( s_custom.builderTwoPtCount == 1 ) ? "1 (Stretch & Chain)" : format( "x%d Links", s_custom.builderTwoPtCount ) )
					Message( player, "2-PT CHAIN", format( "Count: %s | Sag: %.0fu", cLbl, s_custom.builderTwoPtSag ), 3 )
					FS_TTV_Notice( player, format( "[2-PT CHAIN] Count=%s | Sag=%.0fu (Usage: /bchain <auto|1..30> [sag])", cLbl, s_custom.builderTwoPtSag ), true )
					return
				}
				if( cmd == "bsag" )
				{
					if( parts.len() >= 2 )
					{
						try { s_custom.builderTwoPtSag = clamp( parts[1].tofloat(), -300.0, 300.0 ) } catch( eSg2 ) {}
					}
					Message( player, "2-PT CHAIN SAG", format( "Sag = %.0fu", s_custom.builderTwoPtSag ), 3 )
					return
				}
				if( cmd == "dlight_clear" )
				{
					FS_ClearLightsAndSpritesInternal()
					Message( player, "DLIGHTS CLEARED", "Removed all dynamic lights & sprites!", 3 )
					return
				}
				if( cmd == "dlight_undo" )
				{
					if( s_custom.savedDynamicLights.len() > 0 )
					{
						FS_SavedDLight lastDl = s_custom.savedDynamicLights.pop()
						foreach( entity fe in lastDl.fallbackEnts )
						{
							if( IsValid( fe ) ) { try { fe.Destroy() } catch( eFe ) {} }
						}
						lastDl.fallbackEnts.clear()
						lastDl.brightness = 0.0; lastDl.exponent = 0.0
						FS_BroadcastDynamicLight( lastDl )
						Message( player, "DLIGHT UNDO", format( "Removed light ID #%d", lastDl.id ), 3 )
					}
					return
				}
				if( cmd == "wsprite" )
				{
					vector eye = player.EyePosition()
					vector fwd = AnglesToForward( player.EyeAngles() )
					TraceResults tr = TraceLine( eye, eye + fwd * 800.0, [ player ], TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
					vector spPos = ( tr.fraction < 1.0 ) ? ( tr.endPos + tr.surfaceNormal * 12.0 ) : ( eye + fwd * 180.0 )
					string spCol = "80 210 255"
					float spScale = 1.5
					if( parts.len() >= 4 )
					{
						try { spCol = format( "%d %d %d", clamp( parts[1].tointeger(), 0, 255 ).tointeger(), clamp( parts[2].tointeger(), 0, 255 ).tointeger(), clamp( parts[3].tointeger(), 0, 255 ).tointeger() ) } catch( eWc ) {}
					}
					if( parts.len() >= 5 )
					{
						try { spScale = clamp( parts[4].tofloat(), 0.1, 20.0 ) } catch( eWs ) {}
					}
					FS_SpawnWSpriteInternal( spPos, spCol, spScale, player )
					Message( player, "WALL SPRITE", format( "Spawned %s scale %.1f (/dlight_clear to remove)", spCol, spScale ), 3 )
					return
				}
				if( cmd == "dlight_air" )
				{
					FS_HandleDLightAir( player, cArgs )
					return
				}
				int col = -1
				if( cmd == "dlight_white" ) col = 0
				else if( cmd == "dlight_red" ) col = 1
				else if( cmd == "dlight_green" ) col = 2
				else if( cmd == "dlight_blue" ) col = 4
				else if( cmd == "dlight_deepblue" ) col = 3
				else if( cmd == "dlight_lightblue" ) col = 4
				else if( cmd == "dlight_gold" ) col = 5
				else if( cmd == "dlight_purple" ) col = 6
				else if( cmd == "dlight_cyan" ) col = 7
				else if( cmd == "dlight_lightgreen" ) col = 8
				else if( cmd == "dlight_amber" ) col = 9
				if( col != -1 )
				{
					if( s_custom.savedDynamicLights.len() >= 90 ) { Message( player, "DLIGHT LIMIT", "Max 90 lights reached (/dlight_clear)", 3 ); return }
					vector eye = player.EyePosition()
					vector fwd = AnglesToForward( player.EyeAngles() )
					TraceResults tr = TraceLine( eye, eye + fwd * 650.0, [ player ], TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
					vector lPos = ( tr.fraction < 1.0 ) ? ( tr.endPos + tr.surfaceNormal * 38.0 ) : ( eye + fwd * 140.0 )
					int nextId = s_custom.nextDLightId
					if( FS_PatchOn( 25 ) )
					{
						if( nextId > 100 ) nextId = 10
						s_custom.nextDLightId = nextId + 1
					}
					else
					{
						for( int tries = 0; tries < 90; tries++ )
						{
							bool inUse = false
							foreach( FS_SavedDLight exDl in s_custom.savedDynamicLights ) { if( exDl.id == nextId ) { inUse = true; break } }
							if( !inUse ) break
							nextId++
							if( nextId > 99 ) nextId = 10
						}
						s_custom.nextDLightId = ( nextId >= 99 ) ? 10 : ( nextId + 1 )
					}
					float br = 2048.0
					float ex = 1.0
					if( FS_PatchOn( 25 ) )
					{
						if( parts.len() >= 2 ) { try { br = clamp( parts[1].tofloat(), 100.0, 3000.0 ) } catch( eBr ) {} }
						if( parts.len() >= 3 ) { try { ex = clamp( parts[2].tofloat(), 0.2, 4.0 ) } catch( eEx ) {} }
					}
					FS_SavedDLight dl
					dl.id = nextId; dl.pos = lPos; dl.ang = <0,0,0>; dl.color = col; dl.brightness = br; dl.exponent = ex
					s_custom.savedDynamicLights.append( dl )
					FS_BroadcastDynamicLight( dl )
					Message( player, format( "DLIGHT #%d", dl.id ), format( "Color=%d Rad=%.0f Exp=%.2f (/dlight_undo / /dlight_clear)", col, br, ex ), 3 )
					return
				}
			}
	if( cmd == "tdm" || cmd == "team" || cmd == "2v2" )
	{
		if( st.mode == MODE_TDM ) { Message( player, "2v2 TDM", "Already in 2v2! Type /leave to exit.", 3 ); return }
		if( s_custom.zip1v1Active && st.zip1v1InQueue )
		{
			st.wantsTDM = !st.wantsTDM
			st.tdmReturnMode = MODE_DM
			st.tdmAutoFilled = false
			LocalEventMsg( player, "#FS_NULL", st.wantsTDM ? "2v2 after ZIP" : "2v2 canceled", 2.0 )
			return
		}
		if( st.wantsTDM )
		{
			st.wantsTDM = false
			string cmsg = format( "Cancelled 2v2 search (%d/4 ready).", FS_TDM_GetWaitingPlayers().len() )
			Message( player, "2v2 QUEUE CANCELLED", cmsg, 3 )
			return
		}
		st.wantsTDM = true; st.tdmReturnMode = ( st.mode == MODE_REST ) ? MODE_REST : MODE_DM; st.tdmAutoFilled = false
		string qmsg = format( "Queued for 2v2 (%d/4 ready)! Type /tdm again to cancel.", FS_TDM_GetWaitingPlayers().len() )
		if( s_custom.zip1v1Active ) qmsg = "2v2 matchmaking resumes after ZIP. Type /tdm to cancel."
		Message( player, "2v2 TDM QUEUE JOINED", qmsg, 4 )
		return
	}
	if( cmd == "leave" || cmd == "quit" || cmd == "exit" )
	{
		if( st.mode == MODE_TDM ) { FS_TDM_HandlePlayerLeave( player, false ); return }
		if( st.mode == MODE_DUEL ) { FS_Duel_HandlePlayerLeave( player, false ); return }
		if( st.zip1v1InQueue )
		{
			LocalEventMsg( player, "#FS_NULL", st.wantsTDM ? "2v2 canceled" : "/rest to leave ZIP", 2.0 )
			st.wantsTDM = false
			return
		}
		if( st.wantsTDM ) { st.wantsTDM = false; Message( player, "2v2 QUEUE", "Left 2v2 queue.", 3 ); return }
		Message( player, "NOT IN MATCH", "Nothing to leave. Type /rest to enter Peace room.", 3 )
		return
	}
	if( cmd == "no" || cmd == "decline" )
	{
		if( uid in s_custom.autoFillCandidateEnd )
		{
			delete s_custom.autoFillCandidateEnd[ uid ]; st.noAutoFill = true; st.pendingAutoFillMsg = ""; st.pendingAutoFillExpire = 0.0
			Message( player, "2v2 DECLINED", "Declined auto-fill.", 4 ); FS_TDM_PickAutoFillCandidates( 1, Time() )
		} else { st.noAutoFill = true; Message( player, "2v2 AUTO-FILL OFF", "Auto-pick disabled.", 3 ) }
		return
	}
	if( cmd == "notdm" ) { st.noAutoFill = !st.noAutoFill; Message( player, "2v2 AUTO-FILL", st.noAutoFill ? "Disabled." : "Enabled.", 4 ); return }
	if( cmd == "hidetdm" ) { st.hideTdmInvite = !st.hideTdmInvite; Message( player, "2v2 INVITES", st.hideTdmInvite ? "Hidden." : "Enabled.", 3 ); return }
	if( cmd == "s" || cmd == "stop" )
	{
		if( st.activeTdmId in s_custom.activeTdmMatches )
		{
			FS_TdmMatch m = s_custom.activeTdmMatches[ st.activeTdmId ]
			if( m.leaverTriggered && uid != m.leaverUID ) { FS_TDM_EndMatch( m, "2v2 CANCELLED BY /s (LEAVER)" ); return }
			Message( player, "CANNOT USE /s", "In live 2v2! Use /leave to exit, or /s after a leaver.", 4 ); return
		}
		if( st.wantsTDM )
		{
			st.wantsTDM = false
			string sMsg = format( "Cancelled 2v2 search (%d/4 ready).", FS_TDM_GetWaitingPlayers().len() )
			Message( player, "2v2 QUEUE CANCELLED", sMsg, 3 )
			return
		}
		Message( player, "NOT IN 2v2", "Type /tdm to join or cancel 2v2 search.", 3 ); return
	}
	if( cmd == "chal" || cmd == "duel" || cmd == "1v1" )
	{
		if( parts.len() < 2 ) { Message( player, "USAGE", FS_PatchOn( 20 ) ? "Type /chal [ttv|const] <name>" : "Type /chal <start of name>", 3 ); return }
		if( st.idleHidden ) FS_ClearIdleHiddenOnCmd( player )
		if( st.mode == MODE_TDM || st.mode == MODE_DUEL ) { Message( player, "DUEL", "Leave current match first.", 3 ); return }
		if( st.adminObs || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded ) { Message( player, "DUEL BLOCKED", "Disable admin god/obs/invis/noclip before 1v1!", 3 ); return }
		// [PATCH P20 BEGIN]
		string arena = s_custom.activeArena
		string targetQuery = parts[1]
		if( FS_PatchOn( 20 ) && parts.len() >= 3 )
		{
			string a1 = parts[1].tolower()
			string a2 = parts[2].tolower()
			if( a1 == "const" || a1 == "construction" || a1 == "con" || a1 == "c" ) { arena = "construction"; targetQuery = parts[2] }
			else if( a1 == "ttv" || a1 == "t" ) { arena = "ttv"; targetQuery = parts[2] }
			else if( a2 == "const" || a2 == "construction" || a2 == "con" || a2 == "c" ) { arena = "construction"; targetQuery = parts[1] }
			else if( a2 == "ttv" || a2 == "t" ) { arena = "ttv"; targetQuery = parts[1] }
		}
		array<entity> targets = FS_ResolveTargets( player, targetQuery, false, false ); if( targets.len() == 0 ) return
		entity target = targets[0]; if( target == player ) return
		FS_PlayerState tst = FS_GetState( target )
		if( tst.labRealm != 0 || tst.mode == MODE_TDM || tst.mode == MODE_DUEL || tst.idleHidden || tst.adminObs || tst.adminGod || tst.adminInvis || tst.adminNoclip || tst.adminRealmExcluded ) { Message( player, "DUEL BUSY", target.GetPlayerName() + " is busy.", 3 ); return }
		FS_DuelInvite inv; inv.challengerUID = uid; inv.targetUID = target.GetPlatformUID(); inv.expireTime = Time() + 30.0; inv.arena = arena
		s_custom.duelInvites.append( inv )
		string arenaTag = ( arena == "construction" ) ? "[CONSTRUCTION]" : "[TTV]"
		if( FS_PatchOn( 20 ) )
		{
			Message( player, "DUEL SENT " + arenaTag, "Challenged " + target.GetPlayerName() + " (30s).", 4 )
			Message( target, "1v1 DUEL INVITE " + arenaTag, player.GetPlayerName() + " challenged you! Type /acc (30s)", 8 )
		}
		else
		{
			Message( player, "DUEL SENT", "Challenged " + target.GetPlayerName() + " (30s).", 4 )
			Message( target, "1v1 DUEL INVITE", player.GetPlayerName() + " challenged you! Type /acc (30s)", 8 )
		}
		// [PATCH P20 END]
		return
	}
	if( cmd == "acc" || cmd == "accept" || cmd == "ac" )
	{
		for( int i = s_custom.duelInvites.len() - 1; i >= 0; i-- )
		{
			if( s_custom.duelInvites[ i ].targetUID == uid )
			{
				if( st.adminObs || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded ) { Message( player, "DUEL BLOCKED", "Disable admin god/obs/invis/noclip before accepting 1v1!", 3 ); return }
				string invArena = s_custom.duelInvites[ i ].arena
				entity ch = GetPlayerEntityByUID( s_custom.duelInvites[ i ].challengerUID ); s_custom.duelInvites.remove( i )
				if( !IsValid( ch ) ) { Message( player, "DUEL", "Challenger left.", 3 ); return }
				if( FS_GetState( ch ).labRealm != 0 ) { FS_TTV_Notice( player, "Challenger is in a preview." ); return }
				// [PATCH P07 BEGIN]
				if( FS_PatchOn( 7 ) )
				{
					FS_PlayerState chSt = FS_GetState( ch )
					if( chSt.mode == MODE_TDM || chSt.mode == MODE_DUEL || chSt.idleHidden || chSt.adminObs || chSt.adminGod || chSt.adminInvis || chSt.adminNoclip || chSt.adminRealmExcluded )
					{
						Message( player, "DUEL BUSY", ch.GetPlayerName() + " is no longer available.", 3 )
						return
					}
				}
				// [PATCH P07 END]
				if( st.mode == MODE_TDM ) FS_TDM_HandlePlayerLeave( player, false )
				if( st.mode == MODE_DUEL ) FS_Duel_HandlePlayerLeave( player, false )
				if( s_custom.zip1v1Active ) { FS_Zip1v1_HandlePlayerLeave( player, false ); FS_Zip1v1_HandlePlayerLeave( ch, false ) }
				FS_Duel_Start( ch, player, FS_PatchOn( 20 ) ? invArena : s_custom.activeArena ); return
			}
		}
		Message( player, "DUEL", "No pending invites.", 3 ); return
	}
	if( cmd == "end" ) { if( st.mode == MODE_DUEL ) FS_Duel_HandlePlayerLeave( player, false ); else Message( player, "DUEL", "Not in a duel.", 3 ); return }

	if( cmd == "stats" || cmd == "kd" )
	{
		int ping = maxint( 0, int( player.GetLatency() * 1000 ) - 40 )
		string smsg = format( "Kills: %d | Deaths: %d | K/D: %.2f\nDamage: %d | 360 Kills: %d | Ping: %dms", st.sessionKills, st.sessionDeaths, getkd(st.sessionKills, st.sessionDeaths), st.sessionDamage, st.air360Kills, ping )
		Message( player, "YOUR STATS", smsg, 6 )
		return
	}
	if( cmd == "ping" ) { ClientCommand_ShowLatency( player, [] ); return }
	if( cmd == "spec" || cmd == "spectate" ) { ClientCommand_SpectateEnemies( player, [] ); return }
	if( cmd == "rs" || cmd == "resetscore" )
	{
		player.SetPlayerNetInt( "kills", 0 ); player.SetPlayerNetInt( "deaths", 0 ); player.SetPlayerNetInt( "assists", 0 )
		player.SetPlayerGameStat( PGS_KILLS, 0 ); player.SetPlayerGameStat( PGS_DEATHS, 0 ); player.p.playerDamageDealt = 0.0
		st.sessionKills = 0; st.sessionDeaths = 0; st.sessionDamage = 0; Message( player, "SCORE RESET", "K/D reset to 0/0.", 3 ); return
	}
	if( cmd == "alerts" || cmd == "mutehud" || cmd == "sounds" ) { st.muteAlerts = !st.muteAlerts; Message( player, "ALERTS", st.muteAlerts ? "Muted." : "Enabled.", 3 ); return }
	if( cmd == "unstuck" || cmd == "stuck" )
	{
		if( s_custom.funFreezeActive || ( uid in s_custom.frozenUIDs ) ) { Message( player, "UNSTUCK", "Disabled during countdown!", 3 ); return }
		if( Time() - st.lastCombatTime < 12.0 ) { Message( player, "UNSTUCK", "Wait 12s without combat! (Or type kill_self in ~ console)", 4 ); return }
		float lastU = ( uid in s_custom.lastUnstuckTime ) ? s_custom.lastUnstuckTime[ uid ] : -999.0
		if( Time() - lastU < 60.0 ) { Message( player, "UNSTUCK CD", format( "Wait %ds!", int( 60.0 - ( Time() - lastU ) ) ), 3 ); return }
		s_custom.lastUnstuckTime[ uid ] <- Time()
		if( IsAlive( player ) ) { TpPlayerToSpawnPoint( player ); Message( player, "UNSTUCK", "Teleported to safe spawn!", 3 ) }
		return
	}

	if( cmd == "allguns" || cmd == "randall" || cmd == "anyguns" )
	{
		st.randomAllGuns = !st.randomAllGuns
		if( st.randomAllGuns )
		{
			if( uid in weaponlist ) delete weaponlist[ uid ]
			if( IsAlive( player ) && !st.adminObs && !FS_IsWeaponLockedEvent( player ) )
			{
				FS_ClearAkimboForPlayer( player )
				player.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 )
				player.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
				FS_GiveTrueRandomGuns( player )
				WpnPulloutOnRespawn( player, 0 )
				if( s_custom.modAkimbo ) FS_SyncAkimboForPlayer( player )
			}
			Message( player, "ALL GUNS RANDOM ON", "2 random weapons every death this round!", 4 )
			FS_TTV_Notice( player, "True random guns (all weapons) enabled for this round! (/allguns to disable)" )
		}
		else
		{
			Message( player, "ALL GUNS RANDOM OFF", "Standard weapon pool restored!", 3 )
			FS_TTV_Notice( player, "True random guns disabled." )
		}
		return
	}

	if( cmd == "alllegends" || cmd == "randchar" || cmd == "allchars" )
	{
		st.randomAllChars = !st.randomAllChars
		if( uid in s_custom.lockedCharChoice ) delete s_custom.lockedCharChoice[ uid ]
		Message( player, st.randomAllChars ? "ALL LEGENDS RANDOM ON" : "ALL LEGENDS RANDOM OFF", st.randomAllChars ? "Random legend every death this round!" : "Back to Wraith / Lifeline!", 4 )
		FS_TTV_Notice( player, st.randomAllChars ? "Random ANY legend enabled! (/rlegend = Wraith/Lifeline)" : "Back to Wraith / Lifeline." )
		return
	}

	string tacChoice = ""
    if( cmd == "tac" || cmd == "tactical" || cmd == "q" )
    {
        if( parts.len() < 2 ) { FS_TTV_Notice( player, "Usage: /tac <grapple|bubble|stim|decoy> (or /grapple /bubble /stim /decoy)" ); return }
        tacChoice = parts[ 1 ]
    }
    else if( cmd == "grapple" || cmd == "hook" ) tacChoice = "grapple"
    else if( cmd == "bubble" || cmd == "dome" ) tacChoice = "bubble"
    else if( cmd == "stim" ) tacChoice = "stim"
    else if( cmd == "decoy" || cmd == "holo" ) tacChoice = "decoy"
    else if( cmd == "phase" ) tacChoice = "phase"

    if( tacChoice != "" )
    {
        if( tacChoice == "phase" || tacChoice == "wraith" )
        {
            FS_TTV_Notice( player, "Phase Walk is disabled to prevent client crash; use: grapple, bubble, stim, decoy." )
            return
        }
        string tacRef = ""
        string tacLabel = ""
        switch( tacChoice )
        {
            case "grapple": case "hook": case "path": case "default": tacRef = "mp_ability_grapple"; tacLabel = "Grapple"; break
            case "bubble": case "dome": case "gibby": tacRef = "mp_weapon_bubble_bunker"; tacLabel = "Gibraltar Dome"; break
            case "stim": case "octane": tacRef = "mp_ability_heal"; tacLabel = "Octane Stim"; break
            case "decoy": case "mirage": case "holo": tacRef = "mp_ability_holopilot"; tacLabel = "Mirage Decoy"; break
        }
        if( tacRef == "" ) { FS_TTV_Notice( player, "Tacticals: grapple, bubble, stim, decoy" ); return }
		st.lockedTac = tacRef
		FS_ApplyChosenTactical( player )
		Message( player, "TACTICAL CHANGED", tacLabel + " active for this round!", 3.5 )
		FS_TTV_Notice( player, format( "Tactical set to %s for this round!", tacLabel ) )
		return
	}

	string wantChar = ""
	switch( cmd )
	{
		case "bangalore": case "bang": wantChar = "bangalore"; break
		case "bloodhound": case "bh": wantChar = "bloodhound"; break
		case "caustic": wantChar = "caustic"; break
		case "gibraltar": case "gibby": wantChar = "gibraltar"; break
		case "lifeline": case "ll": wantChar = "lifeline"; break
		case "mirage": wantChar = "mirage"; break
		case "octane": wantChar = "octane"; break
		case "pathfinder": case "path": wantChar = "pathfinder"; break
		case "wraith": case "w": wantChar = "wraith"; break
		case "wattson": wantChar = "wattson"; break
		case "crypto": wantChar = "crypto"; break
		case "revenant": case "rev": wantChar = "revenant"; break
		case "loba": wantChar = "loba"; break
		case "rampart": wantChar = "rampart"; break
	}
	if( wantChar != "" )
	{
		if( wantChar in s_custom.charNameToIdx )
		{
			st.randomAllChars = false
			s_custom.lockedCharChoice[ uid ] <- s_custom.charNameToIdx[ wantChar ]
			Message( player, "LEGEND LOCKED", wantChar.toupper() + " (applies on next respawn)!", 3 )
			FS_TTV_Notice( player, format( "Locked legend %s (next respawn).", wantChar ) )
		}
		else FS_TTV_Notice( player, "Legend not loaded in this build: " + wantChar )
		return
	}
	if( cmd == "rlegend" || cmd == "rchar" ) { st.randomAllChars = false; if( uid in s_custom.lockedCharChoice ) delete s_custom.lockedCharChoice[ uid ]; Message( player, "LEGEND RESET", "Random Wraith / Lifeline enabled!", 3 ); return }
	if( cmd == "skin" )
	{
		if( !LoadoutSlot_IsReady( ToEHI( player ), Loadout_CharacterClass() ) ) return
		ItemFlavor currentChar = LoadoutSlot_GetItemFlavor( ToEHI( player ), Loadout_CharacterClass() )
		array<ItemFlavor> legSkins = FS_ReturnAllLegendarySkinsForCharacter( currentChar ); if( legSkins.len() == 0 ) return
		if( parts.len() > 1 && ( parts[1] == "0" || parts[1] == "random" ) ) { if( uid in s_custom.lockedCharSkinIdx ) delete s_custom.lockedCharSkinIdx[ uid ]; Message( player, "SKIN RESET", "Random skins ON!", 3 ); return }
		if( parts.len() > 1 && ( parts[1].tolower() == "lock" || parts[1].tolower() == "save" || parts[1].tolower() == "keep" ) )
		{
			int curIdx = -1
			int cIdx = file.characters.find( currentChar )
			if( uid in s_custom.lockedCharSkinIdx && s_custom.lockedCharSkinIdx[ uid ] >= 0 ) curIdx = s_custom.lockedCharSkinIdx[ uid ] % legSkins.len()
			else if( cIdx >= 0 && ( cIdx in st.lastRandSkinIdxByChar ) && st.lastRandSkinIdxByChar[ cIdx ] >= 0 ) curIdx = st.lastRandSkinIdxByChar[ cIdx ] % legSkins.len()
			else if( legSkins.len() == 1 ) curIdx = 0
			if( curIdx < 0 ) { Message( player, "SKIN LOCK", "Use /skin or /skin <#> to pick a skin first!", 3 ); return }
			s_custom.lockedCharSkinIdx[ uid ] <- curIdx
			if( IsAlive( player ) ) FS_ApplyCharacterSkinFixed( player, legSkins[ curIdx ] )
			Message( player, "SKIN LOCKED", format( "Current skin #%d/%d locked! (/skin 0 = random)", curIdx + 1, legSkins.len() ), 3 ); return
		}
		int nextIdx = 0
		if( parts.len() > 1 ) { try { nextIdx = maxint( 0, parts[1].tointeger() - 1 ) % legSkins.len() } catch( e1 ) {} }
		else if( uid in s_custom.lockedCharSkinIdx ) nextIdx = ( s_custom.lockedCharSkinIdx[ uid ] + 1 ) % legSkins.len()
        s_custom.lockedCharSkinIdx[ uid ] <- nextIdx
        if( IsAlive( player ) ) FS_ApplyCharacterSkinFixed( player, legSkins[ nextIdx ] )
        Message( player, "SKIN LOCKED", format( "Skin #%d/%d locked! (/skin 0 = random)", nextIdx + 1, legSkins.len() ), 3 ); return
	}
	if( cmd == "wskin" )
	{
		if( !IsAlive( player ) ) return
		entity w = player.GetActiveWeapon( eActiveInventorySlot.mainHand ); if( !IsValid( w ) || w.IsWeaponOffhand() ) return
		string wClass = w.GetWeaponClassName(); ItemFlavor ornull wFlav = GetWeaponItemFlavorByClass( wClass ); if( wFlav == null ) return
		array<int> map = FS_ReturnLegendaryModelMapForWeaponFlavor( expect ItemFlavor( wFlav ) ); if( map.len() <= 1 ) return
		if( parts.len() > 1 && ( parts[1] == "0" || parts[1] == "random" ) ) { if( uid in s_custom.lockedWeaponSkinIdx && wClass in s_custom.lockedWeaponSkinIdx[ uid ] ) delete s_custom.lockedWeaponSkinIdx[ uid ][ wClass ]; Message( player, "WEAPON SKIN RESET", "Random skins ON!", 3 ); return }
		if( parts.len() > 1 && ( parts[1].tolower() == "lock" || parts[1].tolower() == "save" || parts[1].tolower() == "keep" ) )
		{
			if( !( uid in s_custom.lockedWeaponSkinIdx ) ) s_custom.lockedWeaponSkinIdx[ uid ] <- {}
			int curIdx = -1
			if( wClass in s_custom.lockedWeaponSkinIdx[ uid ] ) curIdx = s_custom.lockedWeaponSkinIdx[ uid ][ wClass ]
			else if( wClass in st.lastRandWepSkinByClass ) curIdx = st.lastRandWepSkinByClass[ wClass ]
			else if( map.len() == 2 ) curIdx = 1
			if( curIdx < 1 || curIdx >= map.len() ) { Message( player, "WEAPON SKIN LOCK", "Use /wskin or /wskin <#> to pick a skin first!", 3 ); return }
			s_custom.lockedWeaponSkinIdx[ uid ][ wClass ] <- curIdx
			WeaponCosmetics_Apply( w, GetItemFlavorByGUID( map[ curIdx ] ), null )
			Message( player, "WEAPON SKIN LOCKED", format( "Current skin #%d/%d locked! (/wskin 0 = random)", curIdx, map.len() - 1 ), 3 ); return
		}
		if( !( uid in s_custom.lockedWeaponSkinIdx ) ) s_custom.lockedWeaponSkinIdx[ uid ] <- {}
		int nextIdx = 1
		if( parts.len() > 1 ) { try { nextIdx = clamp( parts[1].tointeger(), 1, map.len() - 1 ).tointeger() } catch( e2 ) {} }
		else if( wClass in s_custom.lockedWeaponSkinIdx[ uid ] ) { nextIdx = s_custom.lockedWeaponSkinIdx[ uid ][ wClass ] + 1; if( nextIdx >= map.len() ) nextIdx = 1 }
		s_custom.lockedWeaponSkinIdx[ uid ][ wClass ] <- nextIdx
		WeaponCosmetics_Apply( w, GetItemFlavorByGUID( map[ nextIdx ] ), null )
		Message( player, "WEAPON SKIN LOCKED", format( "Skin #%d/%d locked! (/wskin 0 = random)", nextIdx, map.len() - 1 ), 3 ); return
	}
	if( cmd == "nomelee" || cmd == "fists" || cmd == "none" ) { s_custom.lockedMeleeByUID[ uid ] <- "none"; if( IsAlive( player ) ) FS_GiveMeleeByType( player, "none" ); Message( player, "MELEE LOCKED", "Bare hands locked!", 3 ); return }
	if( cmd == "bolo" || cmd == "sword" ) { s_custom.lockedMeleeByUID[ uid ] <- "bolo"; if( IsAlive( player ) ) FS_GiveMeleeByType( player, "bolo" ); Message( player, "MELEE LOCKED", "Bolo Sword locked!", 3 ); return }
	if( cmd == "mjolnir" || cmd == "hammer" ) { s_custom.lockedMeleeByUID[ uid ] <- "mjolnir"; if( IsAlive( player ) ) FS_GiveMeleeByType( player, "mjolnir" ); Message( player, "MELEE LOCKED", "Mjolnir locked!", 3 ); return }
	if( cmd == "rmelee" ) { if( uid in s_custom.lockedMeleeByUID ) delete s_custom.lockedMeleeByUID[ uid ]; if( IsAlive( player ) ) FS_GiveRandomMelee( player ); Message( player, "MELEE RESET", "Random Bolo / Mjolnir ON!", 3 ); return }

	if( cmd == "help" || cmd == "cmds" || cmd == "commands" )
	{
		FS_ShowContextHelp( player, st )
		return
	}
	string closest = FS_FindClosestCmd( cmd )
	FS_ShowContextHelp( player, st, closest != "" ? "Unknown command. Did you mean /" + closest + "?" : "Unknown command. Use /help for commands." )
}

// ============================================================================
// ADMIN OBSERVER MODE (nc toggles nc+god; god toggles god; ziplines work!)
// ============================================================================
void function FS_SetAdminNoTarget( entity p, bool state )
{
	try { p.SetNoTarget( state ) } catch( e1 ) {}
	try { p.SetValidHealthBarTarget( !state ) } catch( e2 ) {}
}

void function FS_GiveAdminEmptyHands( entity p )
{
	if( !IsValid( p ) || !IsAlive( p ) ) return
	FS_ClearAkimboForPlayer( p )
	p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
	p.TakeOffhandWeapon( OFFHAND_TACTICAL ); p.TakeOffhandWeapon( OFFHAND_ULTIMATE )
	p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_2 ); p.TakeOffhandWeapon( OFFHAND_MELEE )
	p.GiveWeapon( "mp_weapon_melee_survival", WEAPON_INVENTORY_SLOT_PRIMARY_2, [] )
	p.GiveOffhandWeapon( "melee_pilot_emptyhanded", OFFHAND_MELEE, [] )
}

void function FS_TTV_EnterAdminObs( entity player, bool noclip, bool watchAll, bool startInvis = true )
{
	if( FS_GetState( player ).zip1v1InQueue ) FS_Zip1v1_HandlePlayerLeave( player, false )
	FS_ClearIdleHiddenOnCmd( player )
	FS_DetachObserversOfTarget( player, true )
	FS_PlayerState st = FS_GetState( player )
	if( player.p.isSpectating || player.IsObserver() )
	{
		st.specSessionId++
		st.specSwitchingRealm = false
		st.specSwitchStartedAt = 0.0
		st.specPendingAction = ""
		player.p.isSpectating = false
		player.Signal( "FS_StopSpecWatch" )
		FS_RemoveSpecInputCallbacks( player )
		FS_ClearObservedTargetCounter( player )
		player.SetPlayerNetInt( "spectatorTargetCount", 0 )
		player.SetSpecReplayDelay( 0.0 )
		try { player.SetPlayerCanToggleObserverMode( true ) } catch( eObsAo ) {}
		try { player.SetObserverTarget( null ); player.StopObserverMode() } catch( eObsAo2 ) {}
		Remote_CallFunction_ByRef( player, "ServerCallback_KillReplayHud_Deactivate" )
		try { player.UnforceStand() } catch( eUfsAo ) {}
		try { player.MovementEnable() } catch( eMeAo ) {}
	}
	if( st.mode == MODE_TDM ) FS_TDM_HandlePlayerLeave( player, false )
	if( st.mode == MODE_DUEL ) FS_Duel_HandlePlayerLeave( player, false )
	st.wantsTDM = false
	st.adminObs = true
	st.adminGod = false
	st.adminRealmExcluded = true
	st.adminInvis = startInvis
	if( noclip ) st.adminNoclip = true
	if( watchAll ) st.adminWatchAll = true

	if( st.adminInvis ) player.MakeInvisible()
	else player.MakeVisible()
	FS_ForceMakeInvincible( player )
	player.SetPlayerNetBool( "hasDeathFieldImmunity", true )
	FS_SetAdminNoTarget( player, true ); FS_ClearAdminHighlight( player ); FS_GiveAdminEmptyHands( player )
	if( s_custom.builderPaletteMode && player == GetPlayerEntityByUID( OWNER_UID ) && player.GetMeleeDisabled() == 0 ) try { player.SetMeleeDisabled() } catch( eM ) {}
	if( st.adminNoclip ) player.SetPhysics( MOVETYPE_NOCLIP )
	if( st.adminWatchAll ) FS_ClearRealmsAndAddPlayerToAllRealms( player )
	FS_RebalanceCombatRealms( true )
}

void function FS_ExitAdminInPlace( entity player, string title = "NORMAL MODE (IN PLACE)" )
{
	if( !IsValid( player ) ) return
	FS_PlayerState st = FS_GetState( player )
	bool wasObs = st.adminObs
	bool wasWatchAll = st.adminWatchAll
	if( player == GetPlayerEntityByUID( OWNER_UID ) )
		s_custom.builderFineTune = false
	string uid = player.GetPlatformUID()
	if( uid in s_custom.godHudEnt && IsValid( s_custom.godHudEnt[ uid ] ) ) { try { s_custom.godHudEnt[ uid ].Destroy() } catch( eGh ) {}; delete s_custom.godHudEnt[ uid ] }
	if( uid in s_custom.godHudLastTxt ) delete s_custom.godHudLastTxt[ uid ]
	if( uid in s_custom.godHudNextRefresh ) delete s_custom.godHudNextRefresh[ uid ]

	st.adminObs = false; st.adminNoclip = false; st.adminWatchAll = false; st.adminGod = false; st.adminInvis = false
	if( FS_IsPlayerSpectating( player ) ) FS_ExitSpectateSafe( player, false )
	st.adminRealmExcluded = true
	st.mode = MODE_DM
	try { player.Solid() } catch( eSolA ) {}
	try { player.UnforceStand() } catch( eUfsA ) {}
	try { player.MovementEnable() } catch( eMeA ) {}
	player.SetPhysics( MOVETYPE_WALK ); player.MakeVisible(); FS_ForceClearInvincible( player )
	player.SetPlayerNetBool( "hasDeathFieldImmunity", false )
	FS_SetAdminNoTarget( player, false ); FS_SetPlayerContentsPeaceful( player, false )
	while( player.GetMeleeDisabled() > 0 ) { try { player.ClearMeleeDisabled() } catch( eM ) { break } }
	try { player.UnlockWeaponChange() } catch( e1 ) {}
	try { player.Server_TurnOffhandWeaponsDisabledOff() } catch( e2 ) {}

	int viewR = st.combatRealm
	if( wasWatchAll || viewR < 1 || s_custom.activeCombatRealms.find( viewR ) == -1 )
		viewR = FS_PickPopulatedRealmForNewcomer( false )
	st.combatRealm = viewR
	if( wasObs || wasWatchAll )
	{
		FS_SetRealmForPlayer( player, viewR )
		FS_EnsureRealmDoors( viewR )
	}
	SetTeam( player, st.soloTeam )

	if( st.needsCodeRespawn || !IsAlive( player ) )
	{
		vector keepPos = player.GetOrigin()
		vector keepAng = player.GetAngles()
		_HandleRespawn( player )
		if( IsValid( player ) && IsAlive( player ) )
		{
			player.SetVelocity( <0, 0, 0> )
			player.SetOrigin( keepPos )
			player.SetAngles( keepAng )
			if( s_custom.builderPaletteMode && player == GetPlayerEntityByUID( OWNER_UID ) )
				FS_SyncBuilderPlayerHands( player, true )
		}
	}
	else if( IsAlive( player ) )
	{
		FS_RefreshPlayerHighlight( player )
		if( wasObs )
		{
			FS_ClearAkimboForPlayer( player )
			player.TakeOffhandWeapon( OFFHAND_TACTICAL ); player.GiveOffhandWeapon( "mp_ability_grapple", OFFHAND_TACTICAL, [] )
			FS_ApplyChosenTactical( player )
			// [PATCH P14 BEGIN]
			if( !FS_PatchOn( 14 ) || !( player.GetPlatformUID() in weaponlist ) )
			{
				GiveRandomPrimaryWeaponMetagame( player )
				GiveRandomSecondaryWeaponMetagame( player )
			}
			// [PATCH P14 END]
			FS_GiveRandomMelee( player ); PlayerRestoreHP( player, 100, 125 )
			thread function() : ( player ) {
				if( !IsValid( player ) || !IsAlive( player ) ) return
				LoadCustomWeapon( player )
				if( !IsValid( player ) || !IsAlive( player ) ) return
				WpnPulloutOnRespawn( player, 0 )
				if( FS_HasAnyActiveFun() ) FS_ApplyEventToPlayer( player )
				if( s_custom.builderPaletteMode && player == GetPlayerEntityByUID( OWNER_UID ) )
					FS_SyncBuilderPlayerHands( player, true )
			}()
		}
		if( s_custom.builderPaletteMode && player == GetPlayerEntityByUID( OWNER_UID ) )
			FS_SyncBuilderPlayerHands( player, true )
	}
	Message( player, title, format( "Realm #%d (In place - still excluded, use 'play' to rejoin)", st.combatRealm ), 3.5 )
}

bool function ClientCommand_adminnoclip( entity player, array<string> args )
{
	if( !IsValid( player ) || !IsAdmin( player ) ) return false
	array<entity> targets = ( args.len() > 0 && FS_IsOwner( player ) ) ? FS_ResolveTargets( player, args[0], true, true ) : [ player ]
	foreach( entity t in targets )
	{
		if( !IsValid( t ) ) continue
		if( t == player && FS_IsOwner( player ) )
		{
			FS_PlayerState st = FS_GetState( t )
			if( t.IsNoclipping() || st.adminNoclip )
			{
				FS_ExitAdminInPlace( t, "NOCLIP OFF (IN PLACE)" )
			}
			else
			{
				FS_TTV_EnterAdminObs( t, true, false, true )
				Message( t, "NOCLIP + INVIS GOD ON", "Invisible by default! '-' to show, 'p' to exit in place, 'play' to join.", 4 )
			}
		}
		else
		{
			if( t.IsNoclipping() )
			{
				t.SetPhysics( MOVETYPE_WALK )
				if( !FS_IsPlayerProtectedAdmin( t ) && !FS_IsPlayerInRest( t ) )
				{
					FS_ForceClearInvincible( t )
					t.SetPlayerNetBool( "hasDeathFieldImmunity", false )
				}
			}
			else
			{
				t.SetPhysics( MOVETYPE_NOCLIP )
				FS_ForceMakeInvincible( t )
				t.SetPlayerNetBool( "hasDeathFieldImmunity", true )
				Message( t, "NOCLIP ON", "Protected from damage & zone!", 3 )
			}
		}
	}
	return true
}

bool function ClientCommand_God( entity player, array<string> args )
{
	if( !IsValid( player ) || !IsAdmin( player ) ) return false
	array<entity> targets = ( args.len() > 0 && FS_IsOwner( player ) ) ? FS_ResolveTargets( player, args[0], true, true ) : [ player ]
	foreach( entity t in targets )
	{
		if( !IsValid( t ) ) continue
		if( t == player && FS_IsOwner( player ) )
		{
			FS_PlayerState st = FS_GetState( t )
			if( st.adminGod )
			{
				FS_ExitAdminInPlace( t, "GOD MODE OFF (IN PLACE)" )
			}
			else
			{
				if( st.mode == MODE_TDM ) FS_TDM_HandlePlayerLeave( t, false )
				if( st.mode == MODE_DUEL ) FS_Duel_HandlePlayerLeave( t, false )
				FS_ClearIdleHiddenOnCmd( t )
				if( st.adminObs ) FS_ExitAdminInPlace( t, "GOD MODE ON" )
				st.wantsTDM = false
				st.mode = MODE_DM
				st.adminGod = true
				st.adminRealmExcluded = true
				t.MakeVisible(); FS_ForceMakeInvincible( t ); t.SetPlayerNetBool( "hasDeathFieldImmunity", true ); FS_SetAdminNoTarget( t, true )
				FS_RefreshPlayerHighlight( t )
				FS_RebalanceCombatRealms( true )
				Message( t, "GOD MODE ON", "Visible + Weapons + Excluded from realms! 'o' to exit in place, 'play' to join.", 4 )
			}
		}
		else
		{
			if( IsInvincible( t ) )
			{
				t.MakeVisible(); FS_ForceClearInvincible( t ); t.SetPlayerNetBool( "hasDeathFieldImmunity", false ); FS_SetAdminNoTarget( t, false )
			}
			else
			{
				t.MakeVisible(); FS_ForceMakeInvincible( t ); t.SetPlayerNetBool( "hasDeathFieldImmunity", true ); FS_SetAdminNoTarget( t, true )
			}
		}
	}
	return true
}

bool function ClientCommand_UnGod( entity player, array<string> args )
{
	if( !IsValid( player ) || !IsAdmin( player ) ) return false
	if( args.len() == 0 && FS_IsOwner( player ) ) { FS_ExitAdminInPlace( player, "GOD / NC OFF" ); return true }
	foreach( entity t in FS_ResolveTargets( player, args[0], true, true ) )
	{
		if( !IsValid( t ) ) continue
		if( t == player && FS_IsOwner( player ) ) { FS_ExitAdminInPlace( t, "GOD / NC OFF" ); continue }
		t.MakeVisible(); FS_ForceClearInvincible( t ); t.SetPlayerNetBool( "hasDeathFieldImmunity", false ); FS_SetAdminNoTarget( t, false )
	}
	return true
}

bool function ClientCommand_AdminPlay( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( FS_GetState( player ).zip1v1InQueue ) FS_Zip1v1_HandlePlayerLeave( player, false )
	FS_ClearIdleHiddenOnCmd( player )
	FS_PlayerState st = FS_GetState( player )
	s_custom.builderFineTune = false
	s_custom.builderPaletteMode = false
	s_custom.builderCarrySelected = false
	s_custom.builderShowSolidDebug = false
	FS_RefreshBuilderDebugVisuals( player )
	FS_UpdateBuilderAimOrb( player, <0,0,0>, false )
	FS_ClearBuilderPreviews()
	s_custom.builderRowAnchorPos = <0, 0, 0>
	if( IsValid( s_custom.builderHudEnt ) ) { try { s_custom.builderHudEnt.Destroy() } catch( eBh ) {}; s_custom.builderHudEnt = null }
	string pUid = player.GetPlatformUID()
	if( pUid in s_custom.godHudEnt && IsValid( s_custom.godHudEnt[ pUid ] ) ) { try { s_custom.godHudEnt[ pUid ].Destroy() } catch( eGh2 ) {}; delete s_custom.godHudEnt[ pUid ] }
	if( pUid in s_custom.godHudLastTxt ) delete s_custom.godHudLastTxt[ pUid ]
	if( pUid in s_custom.godHudNextRefresh ) delete s_custom.godHudNextRefresh[ pUid ]

	if( st.mode == MODE_TDM ) FS_TDM_HandlePlayerLeave( player, false )
	if( st.mode == MODE_DUEL ) FS_Duel_HandlePlayerLeave( player, false )
	st.adminObs = false; st.adminNoclip = false; st.adminWatchAll = false; st.adminGod = false; st.adminInvis = false
	if( FS_IsPlayerSpectating( player ) ) FS_ExitSpectateSafe( player, false )
	st.adminRealmExcluded = false
	st.wantsTDM = false; st.activeTdmId = -1; st.activeDuelId = -1
	st.mode = MODE_DM
	st.stimSpeedApplied = false
	st.lastHighlightTag = ""
	st.firstJoinGraceUntil = Time() + 25.0
	st.afkWarned = false; st.campIdleTime = 0.0; st.campWarned = false; st.campLit = false
	try { ClientCommand( player, "exec fs_play" ) } catch( eEx ) {}


	FS_StripAutoRegenPassives( player )
	if( st.movementVarsDirty && !s_custom.modSpeed && !s_custom.modVampDyn && s_custom.activeEvent != "jumppad" )
		FS_ClearMovementClassVars( player )

	player.SetVelocity( <0, 0, 0> ); player.kv.gravity = 1.0
	try { player.Solid() } catch( eSolP ) {}
	try { player.UnforceStand() } catch( eUfsP ) {}
	try { player.MovementEnable() } catch( eMeP ) {}
	player.SetPhysics( MOVETYPE_WALK ); player.MakeVisible(); FS_ForceClearInvincible( player )
	player.SetPlayerNetBool( "hasDeathFieldImmunity", false )
	FS_SetAdminNoTarget( player, false ); FS_SetPlayerContentsPeaceful( player, false )
	if( s_custom.activeEvent == "jumppad" ) DisablePlayerCollision( player )
	while( player.GetMeleeDisabled() > 0 ) { try { player.ClearMeleeDisabled() } catch( eM ) { break } }
	try { player.UnlockWeaponChange() } catch( e1 ) {}
	try { player.Server_TurnOffhandWeaponsDisabledOff() } catch( e2 ) {}

	if( s_custom.activeEvent == "jumppad" || s_custom.activeEvent == "chaos" )
	{
		st.combatRealm = 1; st.desiredCombatRealm = 1
	}
	else
	{
		int prevRealmCnt = s_custom.activeCombatRealms.len()
		int joinR = FS_PickPopulatedRealmForNewcomer( st.preferActiveRealm )
		st.combatRealm = joinR
		st.desiredCombatRealm = joinR
		bool earlyRoundBurst = FS_PatchOn( 34 ) && ( GetGameState() < eGameState.Playing || file.tdmState != eTDMState.IN_PROGRESS || ( s_custom.roundActualStartTime > 0.0 && ( Time() - s_custom.roundActualStartTime ) <= 35.0 ) )
		FS_RebalanceCombatRealms( false )
		if( earlyRoundBurst && s_custom.activeCombatRealms.len() > prevRealmCnt )
			FS_RebalanceCombatRealms( false, true )
	}
	FS_SetRealmForPlayer( player, st.combatRealm ); FS_EnsureRealmDoors( st.combatRealm ); SetTeam( player, st.soloTeam )

	if( st.needsCodeRespawn && IsAlive( player ) )
		FS_SilentDespawnForCodeRespawn( player )

	if( IsAlive( player ) )
	{
		FS_ClearAkimboForPlayer( player )
		player.TakeOffhandWeapon( OFFHAND_TACTICAL ); player.GiveOffhandWeapon( "mp_ability_grapple", OFFHAND_TACTICAL, [] )
		FS_ApplyChosenTactical( player )
		// [PATCH P14 BEGIN]
		if( !FS_PatchOn( 14 ) || !( player.GetPlatformUID() in weaponlist ) )
		{
			GiveRandomPrimaryWeaponMetagame( player )
			GiveRandomSecondaryWeaponMetagame( player )
		}
		// [PATCH P14 END]
		FS_GiveRandomMelee( player )
		TpPlayerToSpawnPoint( player )
		PlayerRestoreHP( player, 100, 125 )
		st.lastPos = player.GetOrigin(); st.lastEyeYaw = player.EyeAngles().y
		st.lastCampAnchor = player.GetOrigin(); st.lastMoveTime = Time(); st.lastCombatTime = Time()
		FS_RefreshPlayerHighlight( player )
		thread Flowstate_GrantSpawnImmunity( player, 3.0 )
		thread function() : ( player ) {
			if( !IsValid( player ) || !IsAlive( player ) ) return
			LoadCustomWeapon( player )
			if( !IsValid( player ) || !IsAlive( player ) ) return
			WpnPulloutOnRespawn( player, 0 )
			if( FS_HasAnyActiveFun() ) FS_ApplyEventToPlayer( player )
			else if( s_custom.globalGravityScale != 1.0 ) FS_ApplyGravityScaleToPlayer( player, s_custom.globalGravityScale )
		}()
	}
	else
	{
		_HandleRespawn( player )
	}
	Message( player, "JOINED AS NEW PLAYER", format( "Entered Combat Realm #%d!", st.combatRealm ), 4 )
	return true
}

bool function ClientCommand_AdminWatchAll( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	FS_TTV_EnterAdminObs( player, true, true, true )
	Message( player, "WATCH ALL REALMS", "Invis + God + Noclip + All Realms! '-' to show, 'p'/'o' exit in place, 'play' joins.", 5 )
	return true
}

bool function ClientCommand_AdminAFK( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	FS_TTV_EnterAdminObs( player, false, true, true )
	Message( player, "ADMIN AFK", "Invis + Watch All Realms + Excluded from realm logic! Type 'play' to enter game.", 5 )
	return true
}

bool function ClientCommand_AdminRealmSize( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	string arg0 = args[0].tolower()
	if( arg0 == "auto" || arg0 == "0" )
	{
		s_custom.customRealmSize = 0
		FS_RebalanceCombatRealms( true, true )
		Message( player, "REALM SIZE AUTO", "Auto mode: ~5 TTV / ~8 Construction!", 4 )
		return true
	}
	int sz = 5
	try { sz = clamp( args[0].tointeger(), 3, 15 ).tointeger() } catch( e ) {}
	s_custom.customRealmSize = sz
	s_custom.maxPerRealm = sz
	FS_RebalanceCombatRealms( true, true )
	Message( player, "REALM SIZE", format( "Manual combat fighters per realm set to %d", sz ), 4 )
	return true
}

bool function ClientCommand_AdminRealmGoto( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	string q = args[0].tolower()
	if( q == "all" || q == "*" ) return ClientCommand_AdminWatchAll( player, [] )
	int targetRealm = -1
	if( q == "rest" || q == "chill" ) targetRealm = REALM_REST
	else if( q == "sb" || q == "shadow" ) targetRealm = REALM_SHADOWBAN
	else
	{
		try { int num = args[0].tointeger(); if( num >= 1 && num <= 63 ) targetRealm = num }
		catch( e ) {
			array<entity> t = FS_ResolveTargets( player, args[0], false, false )
			if( t.len() > 0 ) {
				FS_PlayerState tst = FS_GetState( t[0] )
				if( tst.mode == MODE_REST ) targetRealm = REALM_REST
				else if( tst.mode == MODE_TDM && ( tst.activeTdmId in s_custom.activeTdmMatches ) ) targetRealm = s_custom.activeTdmMatches[ tst.activeTdmId ].realm
				else if( tst.mode == MODE_DUEL && ( tst.activeDuelId in s_custom.activeDuels ) ) targetRealm = s_custom.activeDuels[ tst.activeDuelId ].realm
				else if( tst.mode == MODE_SHADOWBAN ) targetRealm = REALM_SHADOWBAN
				else targetRealm = tst.combatRealm
			}
		}
	}
	if( targetRealm == -1 ) return true
	FS_PlayerState ast = FS_GetState( player )
	ast.adminWatchAll = false
	ast.combatRealm = targetRealm
	ast.desiredCombatRealm = targetRealm
	FS_DetachObserversOfTarget( player, true )
	FS_SetRealmForPlayer( player, targetRealm ); FS_EnsureRealmDoors( targetRealm )
	Message( player, "REALM SWITCH", "Moved to Realm #" + targetRealm, 3 ); return true
}

bool function ClientCommand_AdminRealms( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	table<int, array<string> > byR = {}
	foreach( entity p in GetPlayerArray() )
	{
		if( !IsValid( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		int r = st.combatRealm
		string tag = ""
		if( st.adminObs ) { r = st.adminWatchAll ? 0 : st.combatRealm; tag = st.adminWatchAll ? ( st.adminInvis ? "[AFK/OBS-ALL-INVIS]" : "[OBS-ALL]" ) : ( st.adminInvis ? "[NC-INVIS]" : "[OBS]" ) }
		else if( st.adminGod ) tag = st.adminInvis ? "[GOD-INVIS]" : "[GOD]"
		else if( st.idleHidden ) { r = REALM_REST; tag = "[IDLE-HIDDEN]" }
		else if( st.adminRealmExcluded ) tag = st.adminInvis ? "[EXCL-INVIS]" : "[EXCL]"
		else if( st.mode == MODE_REST ) { r = REALM_REST; tag = "[REST]" }
		else if( st.mode == MODE_SHADOWBAN ) { r = REALM_SHADOWBAN; tag = "[SB]" }
		else if( st.mode == MODE_TDM && ( st.activeTdmId in s_custom.activeTdmMatches ) ) { r = s_custom.activeTdmMatches[ st.activeTdmId ].realm; tag = "[2v2]" }
		else if( st.mode == MODE_DUEL && ( st.activeDuelId in s_custom.activeDuels ) ) { r = s_custom.activeDuels[ st.activeDuelId ].realm; tag = "[1v1]" }
		if( !( r in byR ) ) byR[ r ] <- []
		byR[ r ].append( p.GetPlayerName() + tag )
	}
	string outTxt = "=== LIVE REALMS OVERVIEW ===\n"
	foreach( int r, array<string> names in byR )
	{
		string label = ( r == 0 ) ? "ALL" : ( "#" + r )
		if( r == REALM_REST ) label = "#20(REST)"
		else if( r == REALM_SHADOWBAN ) label = "#55(SB)"
		outTxt += format( "Realm %s (%d): %s\n", label, names.len(), names.join( ", " ) )
	}
	printt( outTxt )
	FS_TTV_Notice( player, outTxt, true )
	return true
}

void function FS_SwitchArena( entity player, string arenaName )
{
	if( s_custom.labActive != 0 ) FS_LabCloseAll()
	s_custom.activeArena = arenaName
	s_custom.bIsZoneBig = false
	s_custom.bHasCustomZoneCenter = false
	s_custom.customZoneRadius = 0.0
	FS_TTV_ApplyLocationSpawns()
	FS_RebalanceCombatRealms( false, true )
	FS_CleanupAllRealmDoors()
	foreach( int r in s_custom.activeCombatRealms ) FS_EnsureRealmDoors( r )
	FS_EnsureRealmDoors( REALM_REST )
	foreach( int id, FS_TdmMatch m in s_custom.activeTdmMatches ) FS_EnsureRealmDoors( m.realm )
	foreach( int id, FS_DuelMatch d in s_custom.activeDuels ) FS_EnsureRealmDoors( d.realm, FS_PatchOn( 20 ) ? d.arena : "" )

	if( IsValid( file.ringBoundary ) ) file.ringBoundary.Destroy()
	file.ringBoundary = CreateRingBoundary( file.selectedLocation )

	foreach( entity p in GetPlayerArray_Alive() )
	{
		if( !IsValid( p ) || p.p.isSpectating ) continue
		if( FS_IsPlayerExcludedFromRealms( p ) ) continue
		if( FS_PatchOn( 20 ) && FS_IsPlayerInActiveDuel( p ) ) continue
		p.SetVelocity( <0, 0, 0> )
		LocPair sp = FS_TTV_GetCoreSpawns().getrandom()
		p.SetOrigin( sp.origin ); p.SetAngles( sp.angles )
        if( !FS_IsPlayerInRest( p ) && !FS_IsPlayerInActiveTDM( p ) )
            thread Flowstate_GrantSpawnImmunity( p, 3.0 )
        if( !FS_PatchOn( 42 ) || IsValid( player ) )
            Message( p, "ARENA MOVED!", ( arenaName == "construction" ) ? "Construction Building ACTIVE!" : "TTV Building ACTIVE!", 4 )
    }
	if( IsValid( player ) && FS_IsPlayerInAdminObs( player ) && IsAlive( player ) )
	{
		LocPair ap = FS_TTV_GetCoreSpawns()[ 0 ]
		player.SetVelocity( <0, 0, 0> )
		player.SetOrigin( ap.origin + <0, 0, 250> )
		player.SetAngles( ap.angles )
	}
}

bool function ClientCommand_AdminConstruction( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	string nextArena = ( s_custom.activeArena == "construction" ) ? "ttv" : "construction"
	FS_SwitchArena( player, nextArena )
	return true
}

bool function ClientCommand_AdminTTV( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	FS_SwitchArena( player, "ttv" )
	return true
}

bool function ClientCommand_AdminForceTDM( entity player, array<string> args )
{
	if( s_custom.endRoundSpidersActive ) return true
	if( !FS_IsOwner( player ) ) return false
	if( args.len() == 0 )
	{
		Message( player, "USAGE", "forcetdm <all|nick>", 3 )
		FS_TTV_Notice( player, "Usage: forcetdm <all|nick>", true )
		return true
	}
	if( args[0].tolower() == "all" )
	{
		int cnt = 0
		foreach( string uid, FS_PlayerState st in s_custom.playersByUID )
		{
		if( !IsValid( st.player ) || st.adminObs || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded || st.idleHidden || st.mode == MODE_TDM || st.mode == MODE_SHADOWBAN ) continue
			st.wantsTDM = true; st.tdmReturnMode = ( st.mode == MODE_REST ) ? MODE_REST : MODE_DM; st.tdmAutoFilled = false; cnt++
		}
		Message( player, "FORCE TDM ALL", format( "Queued %d players for 2v2 TDM!", cnt ), 4 ); return true
	}
	foreach( entity t in FS_ResolveTargets( player, args[0], false, true ) )
	{
		FS_PlayerState tst = FS_GetState( t )
		if( tst.mode != MODE_TDM ) { tst.wantsTDM = true; tst.tdmReturnMode = ( tst.mode == MODE_REST ) ? MODE_REST : MODE_DM; tst.tdmAutoFilled = false; Message( t, "2v2 TDM", "Admin queued you for 2v2!", 4 ) }
	}
	return true
}

bool function ClientCommand_AdminShadowban( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	foreach( entity t in FS_ResolveTargets( player, args[0], false, false ) )
	{
		if( FS_IsOwner( t ) ) continue
		FS_PlayerState tst = FS_GetState( t )
		if( tst.mode == MODE_SHADOWBAN )
		{
			tst.mode = MODE_DM; FS_RebalanceCombatRealms( false ); tst.combatRealm = tst.desiredCombatRealm
			FS_DetachObserversOfTarget( t, true )
			FS_SetRealmForPlayer( t, tst.combatRealm )
			Message( player, "SHADOWBAN OFF", t.GetPlayerName() + " returned to DM.", 3 )
		}
		else
		{
			if( tst.mode == MODE_TDM ) FS_TDM_HandlePlayerLeave( t, false )
			if( tst.mode == MODE_DUEL ) FS_Duel_HandlePlayerLeave( t, false )
			tst.wantsTDM = false; tst.mode = MODE_SHADOWBAN
			FS_DetachObserversOfTarget( t, true )
			FS_SetRealmForPlayer( t, REALM_SHADOWBAN ); FS_EnsureRealmDoors( REALM_SHADOWBAN )
			for( int b = 0; b < 2; b++ ) FS_SpawnCombatBotInRealm( FS_TTV_GetCoreSpawns().getrandom().origin, REALM_SHADOWBAN )
			FS_RebalanceCombatRealms( true ); Message( player, "SHADOWBANNED", t.GetPlayerName() + " isolated to Realm #55!", 4 )
		}
	}
	return true
}

bool function ClientCommand_AdminSpec( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	array<entity> targets = FS_ResolveTargets( player, args[0], true, false ); if( targets.len() == 0 ) return true
	entity t = targets[0]
	if( !IsValid( t ) || t == player || !IsAlive( t ) || t.p.isSpectating || t.IsObserver() )
	{
		Message( player, "ADMIN SPEC", "Target is not available to spectate.", 3 )
		return true
	}
	bool wasWatchAll = FS_GetState( player ).adminWatchAll
	FS_TTV_EnterAdminObs( player, false, true, true )
	thread function() : ( player, t, wasWatchAll ) {
		if( !IsValid( player ) ) return
		player.EndSignal( "OnDestroy" )
		if( wasWatchAll ) WaitFrame()
		else wait 0.60
		if( !IsValid( player ) || !FS_IsPlayerInAdminObs( player ) ) return
		if( !IsValid( t ) || !IsAlive( t ) || t.p.isSpectating || t.IsObserver() )
		{
			Message( player, "ADMIN SPEC", "Target left/died.", 3 )
			return
		}
		try {
			try { player.ClearHitboxAttachedChildren() } catch( eHbA ) {}
			FS_PlayerState admSpecSt = FS_GetState( player )
			admSpecSt.needsCodeRespawn = true
			admSpecSt.needsCodeRespawnSince = Time()
			player.SetObserverTarget( t )
			player.SetSpecReplayDelay( FIRST_PERSON_SPECTATOR_DELAY )
			player.StartObserverMode( OBS_MODE_IN_EYE )
			Message( player, "ADMIN SPEC", "Watching " + t.GetPlayerName() + " (Type 'play' to exit)", 4 )
		} catch( eAs ) {
			Message( player, "ADMIN SPEC ERROR", "" + eAs, 3 )
		}
	}()
	return true
}

bool function ClientCommand_AdminInspect( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	foreach( entity t in FS_ResolveTargets( player, args[0], false, true ) )
	{
		FS_PlayerState st = FS_GetState( t )
		entity w1 = t.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); entity w2 = t.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
		string guns = ( IsValid(w1) ? w1.GetWeaponClassName() : "none" ) + " | " + ( IsValid(w2) ? w2.GetWeaponClassName() : "none" )
		int ping = maxint( 0, int( t.GetLatency() * 1000 ) - 40 )
		string info = format( "%s (UID: %s) | HP: %d/%d | Ping: %dms | K/D: %d/%d (%.2f) | %s",
			t.GetPlayerName(), st.uid, IsAlive(t) ? t.GetHealth() : 0, IsAlive(t) ? t.GetShieldHealth() : 0,
			ping, st.sessionKills, st.sessionDeaths, getkd(st.sessionKills, st.sessionDeaths), guns )
		printt( "[INSPECT] " + info ); Message( player, "INSPECT", info, 8 )
	}
	return true
}

bool function ClientCommand_AdminWarn( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() < 2 ) return false
	string q = args[0]; args.remove( 0 ); string txt = args.join( " " )
	foreach( entity t in FS_ResolveTargets( player, q, false, false ) ) { Message( t, "ADMIN WARNING", txt, 7, "ui_ingame_markedfordeath_countdowntoyouaremarked" ); Message( player, "WARN SENT", t.GetPlayerName() + ": " + txt, 3 ) }
	return true
}

bool function ClientCommand_AdminSlap( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	// [PATCH P11 BEGIN]
	int dmg = 15
	if( args.len() > 1 )
	{
		if( FS_PatchOn( 11 ) ) { try { dmg = args[1].tointeger() } catch( eArg ) { return true } }
		else { dmg = args[1].tointeger() }
	}
	// [PATCH P11 END]
	foreach( entity t in FS_ResolveTargets( player, args[0], true, false ) )
	{
		t.SetVelocity( < RandomFloatRange(-350, 350), RandomFloatRange(-350, 350), 420 > )
		if( dmg > 0 ) t.TakeDamage( dmg, player, player, { damageSourceId = eDamageSourceId.damagedef_suicide } )
		EmitSoundOnEntityOnlyToPlayer( t, t, "flesh_bulletimpact_downedshot_1p_vs_3p" )
	}
	return true
}

bool function ClientCommand_AdminBlind( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	// [PATCH P11 BEGIN]
	float sec = 4.0
	if( args.len() > 1 )
	{
		if( FS_PatchOn( 11 ) ) { try { sec = args[1].tofloat() } catch( eArg ) { return true } }
		else { sec = args[1].tofloat() }
	}
	// [PATCH P11 END]
	foreach( entity t in FS_ResolveTargets( player, args[0], false, false ) ) ScreenFade( t, 0, 0, 0, 255, 0.2, sec, FFADE_IN | FFADE_PURGE )
	return true
}

bool function ClientCommand_AdminAnnounce( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	string msg = args.join( " " )
	foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) { Message( p, "SERVER ANNOUNCEMENT", msg, 7 ) }
	return true
}

bool function ClientCommand_AdminDecor( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	bool on = ( args.len() > 0 ) ? ( args[0] != "0" ) : !s_custom.decorEnabled
	s_custom.decorEnabled = on; if( on ) FS_TTV_SpawnIceDecor(); else FS_TTV_ClearDecor()
	Message( player, "DECOR", on ? "Ice Decor ON" : "Ice Decor OFF", 3 ); return true
}

bool function ClientCommand_AdminDoors( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	bool on = ( args.len() > 0 ) ? ( args[0] != "0" ) : !s_custom.customDoorsEnabled
	s_custom.customDoorsEnabled = on
	if( !on ) FS_CleanupAllRealmDoors()
	else { foreach( int r in s_custom.activeCombatRealms ) FS_EnsureRealmDoors( r ); FS_EnsureRealmDoors( REALM_REST ) }
	Message( player, "DOORS", on ? "Realm Doors ON (20s regen)" : "Doors OFF", 3 ); return true
}

bool function ClientCommand_GetPos( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	vector o = player.GetOrigin(); vector a = player.GetAngles()
	string line = format( "NewLocPair(<%.1f, %.1f, %.1f>, <0, %.1f, 0>),", o.x, o.y, o.z, a.y )
	printt( "[MYPOS] " + line ); Message( player, "MYPOS (In Console ~)", line, 6 ); return true
}

bool function ClientCommand_AdminHelp( entity player, array<string> args )
{
	if( args.len() > 0 && args[0].tolower() == "player" )
	{
		string ptxt = "/tdm /leave /no /notdm /hidetdm /s | /chal <name> /acc /end\n/rest /fight | /resetguns /stats /ping /rs /alerts | /wraith /lifeline /skin /wskin /bolo /mjolnir"
		FS_TTV_Notice( player, "[PLAYER COMMANDS]\n" + ptxt )
		return true
	}
	if( !FS_IsOwner( player ) ) return false
	string txt =
	"=== ADMIN CONSOLE COMMANDS (Case-Insensitive!) ===\n" +
	"Admin: nc (noclip+god), god (toggle), ungod, watchall (realm all), afk, play (normal), realm <num|rest|sb|all|nick>, realmsize <N>\n" +
	"Players: uids, adminspec <nick>, inspect <nick>, warn <nick> <msg>, slap <nick> [dmg], blind <nick> [sec], kick, sban, sunban, nodmg, disarm, jail, shadowban <nick>, tp, bring, slay/killme, circlenow, forcetdm <all|nick>\n" +
	"Map/Zone: zone [big|small|radius], zone_here [R], nearspawn, decor <0/1>, doors <0/1>, weather <off|snow|blizzard|storm|night|midnight|sunset|red|sky>, mapzoom <val>, mypos, announce <msg>\n" +
	"Decor Studio: test_decor_grid [1|2|3|4|clear], test_decor_info | d_spawn <#id|path> [scale], d_sel, d_nudge <f|b|l|r|u|d> [amt], d_move <x y z>, d_here, d_rot, d_scale, d_color <R G B>, d_glow <R G B|off>, d_skin, d_spin, d_solid, d_fx <1..4|off>, d_dup, d_del, d_export\n" +
	"Events (60s): fun_jumppad [1..10] [sec], fun_akimbo, fun_vamp [inf], fun_lg [noauto], fun_kraber, fun_mozam, fun_melee, fun_speed, fun_swap, fun_lowgrav, fun_hs, fun_onebullet, fun_knockback, fun_juggernaut, fun_hotpotato, fun_dodgeball, fun_3p, fun_rewind, fun_killswap, fun_stop, troll, freeze\n" +
	"AI/Swarm: spawnbot, spawndummy, spawndrone, spawngunship, swarm_bot, swarm_spider, swarm_drone, swarm_tick, swarm_gunship, swarm_clear | 'cmds player'"
	printt( txt )
	FS_TTV_Notice( player, txt, true )
	return true
}

// ============================================================================
// WEAPON MENU AUTO-MAX ATTACHMENTS (Purple Barrel Max, SMG Laser Sight), AKIMBO & SENTINEL
// ============================================================================
bool function FS_IsTgiveSlotKeyword( string s )
{
	switch( s.tolower() ) { case "p": case "primary": case "s": case "secondary": case "t": case "tactical": case "u": case "ultimate": return true }
	return false
}

void function FS_AutoFillMaxAttachments( entity weapon )
{
	if( !IsValid( weapon ) || weapon.IsWeaponOffhand() ) return
	string wClass = weapon.GetWeaponClassName()
	if( wClass == "mp_weapon_lightninggun" ) return

	// Note: barrel_stabilizer_l4_flash_hider removed! Purple (l3) max barrel; laser_sight_l3 kept for SMGs/Pistols!
	const array<string> maxPool = [
		"optic_cq_hcog_classic",
		"barrel_stabilizer_l3", "laser_sight_l3",
		"stock_tactical_l3", "stock_sniper_l3",
		"bullets_mag_l3", "highcal_mag_l3", "energy_mag_l3", "sniper_mag_l3", "shotgun_bolt_l3",
		"hopup_headshot_dmg", "hopup_turbocharger", "hopup_energy_choke", "hopup_double_tap",
		"hopup_selectfire", "hopup_unshielded_dmg", "hopup_highcal_rounds", "hopup_quickdraw",
		"hopup_dual_loader", "hopup_shatter_caps", "hopup_deadeye", "hopup_boosted_loader"
	]

	string lockedClass = GetWeaponClassNameWithLockedSet( weapon )
	foreach( string mod in maxPool )
	{
		if( mod == "optic_cq_hcog_classic" && wClass == "mp_weapon_sniper" ) continue
		if( !IsValidAttachment( mod ) || !SURVIVAL_Loot_IsRefValid( mod ) ) continue
		string pt = GetAttachPointForAttachmentOnWeapon( lockedClass, mod )
		if( pt == "" ) continue
		string existing = GetInstalledWeaponAttachmentForPoint( weapon, pt )
		if( SURVIVAL_Loot_IsRefValid( existing ) ) continue
		try { weapon.AddMod( mod ) } catch( e ) {}
	}
}

bool function FS_ExecuteGiveWeapon( entity caller, entity target, array<string> args, int uiType )
{
	if( !IsValid( target ) || !IsAlive( target ) || args.len() < 2 ) return true
	string tUid = target.GetPlatformUID()
	if( s_custom.funFreezeActive || tUid in s_custom.disarmedUIDs || tUid in s_custom.jailedUIDs || tUid in s_custom.frozenUIDs )
	{
		if( s_custom.funFreezeActive ) Message( target, "COUNTDOWN ACTIVE", "Wait for countdown to finish!", 2 )
		return true
	}
	if( FS_IsWeaponLockedEvent( target ) && !FS_IsOwner( caller ) && ( args[0] == "p" || args[0] == "primary" || args[0] == "s" || args[0] == "secondary" ) )
	{
		Message( target, "EVENT ACTIVE", "Weapons locked until event ends!", 2 ); return true
	}

	bool bBypassChecks = FS_IsOwner( caller )
	if( !bBypassChecks && ( !SURVIVAL_Loot_IsRefValid( args[1] ) || IsWeaponBlockedByRef( args[1] ) ) ) { LocalMsg( target, "#FS_WepNotAllowed", "", uiType ); return true }
	if( !bBypassChecks && file.blacklistedWeapons.len() && file.blacklistedWeapons.find( args[1] ) != -1 ) { LocalMsg( target, "#FS_WepBlacklisted", "", uiType ); return true }
	if( !bBypassChecks && file.blacklistedAbilities.len() && file.blacklistedAbilities.find( args[1] ) != -1 ) { LocalMsg( target, "#FS_AbilityBlacklisted", "", uiType ); return true }
	if( !bBypassChecks && Time() < target.p.lastTgiveUsedTime + FlowState_TgiveDelay() ) { LocalMsg( target, "#FS_TgiveCooldown", "", uiType ); return true }

	if( args[0] == "p" || args[0] == "primary" || args[0] == "s" || args[0] == "secondary" )
		FS_ClearAkimboForPlayer( target )

	entity weapon
	try
	{
		switch( args[0] )
		{
			case "p": case "primary":
				LootData data = SURVIVAL_Loot_GetLootDataByRef( args[1] ); if( data.lootType != eLootType.MAINWEAPON ) return true
				entity primary = target.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); if( IsValid( primary ) ) target.TakeWeaponByEntNow( primary )
				weapon = target.GiveWeapon( args[1], WEAPON_INVENTORY_SLOT_PRIMARY_0 ); break
			case "s": case "secondary":
				LootData data = SURVIVAL_Loot_GetLootDataByRef( args[1] ); if( data.lootType != eLootType.MAINWEAPON ) return true
				entity secondary = target.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 ); if( IsValid( secondary ) ) target.TakeWeaponByEntNow( secondary )
				weapon = target.GiveWeapon( args[1], WEAPON_INVENTORY_SLOT_PRIMARY_1 ); break
			case "t": case "tactical":
				entity tactical = target.GetOffhandWeapon( OFFHAND_LEFT ); if( IsValid( tactical ) ) target.TakeOffhandWeapon( OFFHAND_TACTICAL )
				target.GiveOffhandWeapon( args[1], OFFHAND_TACTICAL ); break
			case "u": case "ultimate":
				entity ultimate = target.GetOffhandWeapon( OFFHAND_ULTIMATE ); if( IsValid( ultimate ) ) target.TakeOffhandWeapon( OFFHAND_ULTIMATE )
				target.GiveOffhandWeapon( args[1], OFFHAND_ULTIMATE ); break
		}
	} catch( e420 ) {}

	if( IsValid( weapon ) && !weapon.IsWeaponOffhand() && args.len() > 2 )
	{
		string wClass = weapon.GetWeaponClassName()
		for( int i = 2; i < args.len(); i++ )
		{
			string attachmentToAdd = args[i]
			if( attachmentToAdd == "barrel_stabilizer_l4_flash_hider" ) attachmentToAdd = "barrel_stabilizer_l3"
			if( attachmentToAdd == "noauto" && wClass == "mp_weapon_lightninggun" )
			{
				try { weapon.AddMod( "noauto" ) } catch( eLg ) {}
				continue
			}
			if( attachmentToAdd == "energized" && wClass == "mp_weapon_sentinel" )
			{
				try { weapon.AddMod( "energized" ) } catch( eSen ) {}
				continue
			}
			if( !IsValidAttachment( attachmentToAdd ) || !SURVIVAL_Loot_IsRefValid( attachmentToAdd ) ) continue
			string attachPoint = GetAttachPointForAttachmentOnWeapon( GetWeaponClassNameWithLockedSet( weapon ), attachmentToAdd )
			if( attachPoint == "" ) continue
			string attachmentToRemove = GetInstalledWeaponAttachmentForPoint( weapon, attachPoint )
			if( SURVIVAL_Loot_IsRefValid( attachmentToRemove ) ) weapon.RemoveMod( attachmentToRemove )
			try { weapon.AddMod( attachmentToAdd ) } catch( e2 ) { weapon.RemoveMod( attachmentToAdd ) }
		}
	}

	if( IsValid( weapon ) && !weapon.IsWeaponOffhand() )
	{
		if( uiType == eMsgUI.WAVE ) FS_AutoFillMaxAttachments( weapon )
		if( weapon.GetWeaponClassName() == "mp_weapon_sentinel" ) { try { weapon.AddMod( "energized" ) } catch( eSen2 ) {} }
		if( s_custom.activeEvent == "jumppad" ) { try { weapon.AddMod( "elevator_shooter" ) } catch( eEl ) {} }

		// Fill extended mag AFTER all mag mods have been added!
		SetupInfiniteAmmoForWeapon( target, weapon )
		if( weapon.UsesClipsForAmmo() ) weapon.SetWeaponPrimaryClipCount( weapon.GetWeaponPrimaryClipCountMax() )

		target.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, GetSlotForWeapon( target, weapon ) )
		target.ClearFirstDeployForAllWeapons()
		FS_ApplyWeaponSkinForPlayer( target, weapon, null )
	}

	target.p.lastTgiveUsedTime = Time()
	string sWepName = ""
	if( ClientCommand_SaveCurrentWeapons( target, ["1"] ) && IsValid( weapon ) ) sWepName = weapon.GetWeaponSettingString( eWeaponVar.printname )
	if( s_custom.activeEvent == "akimbo" && !FS_IsPlayerInAdminObs( target ) && !FS_IsPlayerInRest( target ) && !FS_IsPlayerInActiveTDM( target ) )
		FS_SyncAkimboForPlayer( target )
	LocalMsg( target, "#FS_WEAPONSAVED", "", uiType, 5, sWepName )
	return true
}

void function FSDM_OnAttachmentChanged( entity player, entity weapon, string modToAdd, string modToRemove )
{
	if( FS_IsWeaponLockedEvent( player ) || !IsValid( player ) || !IsAlive( player ) ) return
	if( !CheckRate( player, "attachment_change", 0.05, false ) ) return
	if( IsValid( weapon ) && weapon.UsesClipsForAmmo() ) weapon.SetWeaponPrimaryClipCount( weapon.GetWeaponPrimaryClipCountMax() )
	if( !FlowState_AdminTgive() ) ClientCommand_SaveCurrentWeapons( player, ["1"] )
	if( s_custom.activeEvent == "akimbo" && !FS_IsPlayerInAdminObs( player ) && !FS_IsPlayerInRest( player ) && !FS_IsPlayerInActiveTDM( player ) )
		FS_SyncAkimboForPlayer( player )
}

bool function FS_EventChecked_MenuGiveWeapon( entity player, array<string> args )
{
	if( !IsValid( player ) || s_custom.endRoundSpidersActive || FS_GetState( player ).labRealm != 0 ) return true
	if( s_custom.funFreezeActive || FS_IsPlayerPunished( player ) || ( player.GetPlatformUID() in s_custom.frozenUIDs ) )
	{
		if( s_custom.funFreezeActive ) Message( player, "COUNTDOWN ACTIVE", "Wait for countdown to finish!", 2 )
		return true
	}
	if( FS_IsWeaponLockedEvent( player ) && !FS_IsOwner( player ) ) { Message( player, "EVENT ACTIVE", "Weapons locked until event ends!", 2 ); return true }

	bool wantAutoLG = ( args.len() > 0 && args[0] == "mp_weapon_lightninggun_auto" )
	if( wantAutoLG )
	{
		entity old0 = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 )
		entity old1 = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
		array<string> patchedArgs = clone args
		patchedArgs[0] = "mp_weapon_lightninggun"
		bool res = CC_MenuGiveAimTrainerWeapon( player, patchedArgs )
		entity new0 = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_0 )
		entity new1 = player.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
		entity targetLg = null
		if( IsValid( new0 ) && new0 != old0 && new0.GetWeaponClassName() == "mp_weapon_lightninggun" ) targetLg = new0
		else if( IsValid( new1 ) && new1 != old1 && new1.GetWeaponClassName() == "mp_weapon_lightninggun" ) targetLg = new1
		else
		{
			entity act = player.GetActiveWeapon( eActiveInventorySlot.mainHand )
			if( IsValid( act ) && act.GetWeaponClassName() == "mp_weapon_lightninggun" ) targetLg = act
		}
		if( IsValid( targetLg ) )
		{
			try { if( targetLg.HasMod( "noauto" ) ) targetLg.RemoveMod( "noauto" ) } catch( eLg ) {}
			SetupInfiniteAmmoForWeapon( player, targetLg )
			if( targetLg.UsesClipsForAmmo() ) targetLg.SetWeaponPrimaryClipCount( targetLg.GetWeaponPrimaryClipCountMax() )
			ClientCommand_SaveCurrentWeapons( player, [ "1" ] )
			if( s_custom.activeEvent == "akimbo" && !FS_IsPlayerInAdminObs( player ) && !FS_IsPlayerInRest( player ) && !FS_IsPlayerInActiveTDM( player ) )
				FS_SyncAkimboForPlayer( player )
		}
		return res
	}
	return CC_MenuGiveAimTrainerWeapon( player, args )
}

// [PATCH P03 BEGIN]
bool function FS_EventChecked_SelectWeaponSlot( entity player, array<string> args )
{
	if( !IsValid( player ) ) return false
	if( FS_PatchOn( 3 ) )
	{
		string uid = player.GetPlatformUID()
		if( s_custom.funFreezeActive || FS_IsPlayerPunished( player ) || ( uid in s_custom.frozenUIDs ) || file.tdmState != eTDMState.IN_PROGRESS )
			return true
	}
	return CC_AimTrainer_SelectWeaponSlot( player, args )
}

bool function FS_EventChecked_CloseWeaponSelector( entity player, array<string> args )
{
	if( !IsValid( player ) ) return false
	if( FS_PatchOn( 3 ) )
	{
		string uid = player.GetPlatformUID()
		if( s_custom.funFreezeActive || ( uid in s_custom.jailedUIDs ) || ( uid in s_custom.frozenUIDs ) || file.tdmState != eTDMState.IN_PROGRESS )
			return true
	}
	return CC_AimTrainer_CloseWeaponSelector( player, args )
}
// [PATCH P03 END]

void function FS_ApplyCharacterSkinFixed( entity player, ItemFlavor skin )
{
    if( !IsValid( player ) ) return
    if( !FS_PatchOn( 44 ) )
    {
        CharacterSkin_Apply( player, skin )
        return
    }
    asset bodyModel = CharacterSkin_GetBodyModel( skin )
    asset armsModel = CharacterSkin_GetArmsModel( skin )
    string wantSkinName = CharacterSkin_GetSkinName( skin )
    int rawIdxBefore = player.GetSkinIndexByName( wantSkinName )

    player.SetSkin( 0 )
    player.SetBodyModelOverride( bodyModel )
    player.SetArmsModelOverride( armsModel )
    player.SetModel( bodyModel )

    int skinIndex = player.GetSkinIndexByName( wantSkinName )
    int camoIndex = CharacterSkin_GetCamoIndex( skin )
    if( skinIndex == -1 )
    {
        skinIndex = 0
        camoIndex = 0
    }
    player.SetSkin( skinIndex )
    player.SetCamo( camoIndex )

    if( rawIdxBefore != skinIndex )
    {
        FS_DiagLog( 44, "SKIN_MODEL_OVERRIDE_FIXED", format( "%s skin=%s: GetSkinIndexByName was %d before SetBodyModelOverride, now %d (camo=%d)",
            player.GetPlayerName(), ItemFlavor_GetHumanReadableRef( skin ), rawIdxBefore, skinIndex, camoIndex ) )
    }
}

void function FS_ApplyWeaponSkinForPlayer( entity player, entity weapon, ItemFlavor ornull weaponCharmOrNull = null )
{
    if( !IsValid( player ) || !IsValid( weapon ) ) return
    string weaponClass = weapon.GetWeaponClassName()
    ItemFlavor ornull weaponSkinOrNull = null
    ItemFlavor ornull weaponFlavor = GetWeaponItemFlavorByClass( weaponClass )
    if( weaponFlavor != null && GetCurrentPlaylistVarBool( "flowstate_giveskins_weapons", false ) )
    {
        array<int> weaponLegendaryIndexMap = FS_ReturnLegendaryModelMapForWeaponFlavor( expect ItemFlavor( weaponFlavor ) )
        if( weaponLegendaryIndexMap.len() > 1 )
        {
            string uid = player.GetPlatformUID()
            int numLeg = weaponLegendaryIndexMap.len() - 1
            int chosenIdx = 1 + RandomInt( numLeg )
            if( uid in s_custom.lockedWeaponSkinIdx && weaponClass in s_custom.lockedWeaponSkinIdx[ uid ] )
            {
                int savedIdx = s_custom.lockedWeaponSkinIdx[ uid ][ weaponClass ]
                if( savedIdx >= 1 && savedIdx < weaponLegendaryIndexMap.len() ) chosenIdx = savedIdx
            }
            else if( FS_PatchOn( 44 ) && numLeg > 1 && ( uid in s_custom.playersByUID ) )
            {
                FS_PlayerState wst = s_custom.playersByUID[ uid ]
                if( ( weaponClass in wst.lastRandWepSkinByClass ) && chosenIdx == wst.lastRandWepSkinByClass[ weaponClass ] )
                    chosenIdx = 1 + ( ( chosenIdx - 1 + RandomIntRange( 1, numLeg ) ) % numLeg )
                wst.lastRandWepSkinByClass[ weaponClass ] <- chosenIdx
            }
            weaponSkinOrNull = GetItemFlavorByGUID( weaponLegendaryIndexMap[ chosenIdx ] )
        }
    }
    WeaponCosmetics_Apply( weapon, weaponSkinOrNull, weaponCharmOrNull )
}

void function FS_GiveMeleeByType( entity player, string meleeType )
{
	if( !IsValid( player ) || !IsAlive( player ) || FS_IsPlayerPunished( player ) ) return
	player.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_2 ); player.TakeOffhandWeapon( OFFHAND_MELEE )
	if( meleeType == "none" ) { player.GiveWeapon( "mp_weapon_melee_survival", WEAPON_INVENTORY_SLOT_PRIMARY_2, [] ); player.GiveOffhandWeapon( "melee_pilot_emptyhanded", OFFHAND_MELEE, [] ); return }
	string targetMelee = ( meleeType == "bolo" ) ? "melee_bolo_sword" : "melee_mjolnir"
	foreach( Heirloom h in GetCommunityHeirlooms() ) { if( h.melee == targetMelee ) { player.GiveWeapon( h.primary, WEAPON_INVENTORY_SLOT_PRIMARY_2, [] ); player.GiveOffhandWeapon( h.melee, OFFHAND_MELEE, [] ); return } }
	player.GiveWeapon( "mp_weapon_melee_survival", WEAPON_INVENTORY_SLOT_PRIMARY_2, [] ); player.GiveOffhandWeapon( "melee_pilot_emptyhanded", OFFHAND_MELEE, [] )
}

// ============================================================================
// AKIMBO ENGINE HELPERS, JUMPPAD EVENT HELPERS & FUN EVENTS (DEFAULT 60s!)
// ============================================================================
void function FS_ClearAkimboForPlayer( entity p )
{
	if( !IsValid( p ) ) return
	if( IsValid( p.GetNormalWeapon( WEAPON_INVENTORY_SLOT_DUALPRIMARY_0 ) ) )
		p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_DUALPRIMARY_0 )
	if( IsValid( p.GetNormalWeapon( WEAPON_INVENTORY_SLOT_DUALPRIMARY_1 ) ) )
		p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_DUALPRIMARY_1 )
}

void function FS_SyncAkimboForPlayer( entity p )
{
	if( !IsValid( p ) || !IsAlive( p ) || FS_IsPlayerInAdminObs( p ) || FS_IsPlayerInRest( p ) || FS_IsPlayerInActiveTDM( p ) ) return
	FS_ClearAkimboForPlayer( p )

	array<int> srcSlots = [ WEAPON_INVENTORY_SLOT_PRIMARY_0, WEAPON_INVENTORY_SLOT_PRIMARY_1 ]
	array<int> dstSlots = [ WEAPON_INVENTORY_SLOT_DUALPRIMARY_0, WEAPON_INVENTORY_SLOT_DUALPRIMARY_1 ]

	for( int i = 0; i < 2; i++ )
	{
		entity w = p.GetNormalWeapon( srcSlots[ i ] )
		if( !IsValid( w ) || w.IsWeaponOffhand() ) continue
		string wClass = w.GetWeaponClassName()
		if( wClass.find( "melee" ) != -1 ) continue
		array<string> mods = w.GetMods()
		try {
			entity dw = p.GiveWeapon( wClass, dstSlots[ i ], mods, false )
			if( IsValid( dw ) )
			{
				SetupInfiniteAmmoForWeapon( p, dw )
				FS_ApplyWeaponSkinForPlayer( p, dw, null )
				if( dw.UsesClipsForAmmo() ) dw.SetWeaponPrimaryClipCount( dw.GetWeaponPrimaryClipCountMax() )
			}
		} catch( e ) {}
	}
}

void function FS_ApplyJumpPadSpreadMod( entity p, bool enable )
{
	if( !IsValid( p ) || !IsAlive( p ) ) return
	foreach( entity w in p.GetMainWeapons() )
	{
		if( !IsValid( w ) || w.IsWeaponOffhand() ) continue
		if( enable ) { try { if( !w.HasMod( "elevator_shooter" ) ) w.AddMod( "elevator_shooter" ) } catch( e1 ) {} }
		else { try { if( w.HasMod( "elevator_shooter" ) ) w.RemoveMod( "elevator_shooter" ) } catch( e2 ) {} }
	}
}

void function FS_ApplyJumpPadAirControl( entity p, bool enable )
{
	if( !IsValid( p ) ) return
	if( enable )
	{
		try {
			p.kv.airSpeed = 60
			p.kv.airAcceleration = 9000
			FS_SetClassVarSafe( p,  "airacceleration", "9000.0" )
			FS_SetClassVarSafe( p,  "airspeed", "60.0" )
			FS_SetClassVarSafe( p,  "acceleration", "550.0" )
			FS_SetClassVarSafe( p,  "landslowdownduration", "0.0" )
		} catch( e1 ) {}
	}
	else
	{
		try {
			p.kv.gravity = 1.0
			p.kv.airSpeed = 80
			p.kv.airAcceleration = 800
			ItemFlavor ch = LoadoutSlot_GetItemFlavor( ToEHI( p ), Loadout_CharacterClass() )
			asset setFile = CharacterClass_GetSetFile( ch )
			int hp = IsAlive( p ) ? p.GetHealth() : 100
			int sh = IsAlive( p ) ? p.GetShieldHealth() : 125
			int oldMax = IsAlive( p ) ? p.GetMaxHealth() : 100
			int oldArmor = IsAlive( p ) ? p.GetShieldHealthMax() : 125
			p.SetPlayerSettingsWithMods( setFile, [] )
			if( IsAlive( p ) ) { p.SetMaxHealth( oldMax ); p.SetShieldHealthMax( oldArmor ) }
			if( IsAlive( p ) ) { p.SetHealth( hp ); p.SetShieldHealth( sh ) }
		} catch( e2 ) {}
	}
}

bool function FS_HasAnyActiveFun()
{
	return ( s_custom.activeEvent != "" ) || s_custom.modSpeed || ( s_custom.modScaleMode != 0 ) ||
		s_custom.modVamp || s_custom.modAkimbo || s_custom.mod3P || s_custom.modPinball ||
		( s_custom.modAntigravMode != 0 ) || s_custom.modDash || s_custom.modKick ||
		s_custom.modTron || s_custom.modHS || s_custom.modKnockback || s_custom.modKillSwap ||
		s_custom.modRewind || s_custom.modPingPong
}

bool function FS_IsWeaponLockedEvent( entity participant )
{
    if( s_custom.endRoundSpidersActive ) return true
    if( FS_PatchOn( 41 ) && s_custom.zip1v1Active && ( !IsValid( participant ) || !FS_GetState( participant ).zipReturned ) ) return true
    string e = s_custom.activeEvent
    return ( e == "lg" || e == "kraber" || e == "mozam" || e == "melee" || e == "onebullet" || e == "dodgeball" || e == "juggernaut" || e == "portal" )
}

float function FS_ParseEventDuration( array<string> args, float defaultSec )
{
	float dur = defaultSec
	foreach( string a in args )
	{
		string lo = a.tolower()
		if( lo == "noauto" || lo == "inf" || lo == "dyn" || lo == "scale" || lo == "lg" || lo == "add" || lo == "replace" ) continue
		try { float val = lo.tofloat(); if( val > 10.0 ) dur = val } catch( e ) {}
	}
	return clamp( dur, 5.0, 600.0 )
}

void function FS_ClearMovementClassVars( entity p )
{
	if( !IsValid( p ) ) return
	FS_GetState( p ).movementVarsDirty = false
	try {
		FS_SetClassVarSafe( p,  "speed", "173.0" )
		FS_SetClassVarSafe( p,  "sprintspeed", "260.0" )
		FS_SetClassVarSafe( p,  "acceleration", "500.0" )
		FS_SetClassVarSafe( p,  "airacceleration", "300.0" )
		FS_SetClassVarSafe( p,  "airspeed", "60.0" )
		FS_SetClassVarSafe( p,  "landslowdownduration", "0.25" )
		// [PATCH P17 BEGIN]
		if( FS_PatchOn( 17 ) )
			FS_SetClassVarSafe( p,  "gravityscale", format( "%.3f", clamp( s_custom.globalGravityScale, 0.02, 5.0 ) ) )
		// [PATCH P17 END]
	} catch( e ) {}
}

void function FS_ApplySpeedClassVars( entity p, float mult )
{
	if( !IsValid( p ) ) return
	FS_GetState( p ).movementVarsDirty = true
	try {
		FS_SetClassVarSafe( p,  "speed", format( "%.1f", 175.0 * mult ) )
		FS_SetClassVarSafe( p,  "sprintspeed", format( "%.1f", 260.0 * mult ) )
		FS_SetClassVarSafe( p,  "acceleration", format( "%.1f", 550.0 * mult ) )
		FS_SetClassVarSafe( p,  "airacceleration", format( "%.1f", max( 900.0, 900.0 * mult ) ) )
		FS_SetClassVarSafe( p,  "airspeed", "60.0" )
		FS_SetClassVarSafe( p,  "landslowdownduration", "0.0" )
	} catch( e ) {}
}

void function FS_ResetPlayerSettingsSafe( entity p )
{
    if( !IsValid( p ) ) return
    if( !FS_PatchOn( 36 ) )
    {
        FS_ClearMovementClassVars( p )
        try {
            ItemFlavor ch = LoadoutSlot_GetItemFlavor( ToEHI( p ), Loadout_CharacterClass() )
            asset setFile = CharacterClass_GetSetFile( ch )
            int hp = IsAlive( p ) ? p.GetHealth() : 100
            int sh = IsAlive( p ) ? p.GetShieldHealth() : 125
            int oldMax = IsAlive( p ) ? p.GetMaxHealth() : 100
            int oldArmor = IsAlive( p ) ? p.GetShieldHealthMax() : 125
            p.SetPlayerSettingsWithMods( setFile, [] )
            if( IsAlive( p ) ) { p.SetMaxHealth( oldMax ); p.SetShieldHealthMax( oldArmor ) }
            if( IsAlive( p ) ) { p.SetHealth( hp ); p.SetShieldHealth( sh ) }
        } catch( e ) {}
        FS_ClearMovementClassVars( p )
        return
    }
    FS_PlayerState st = FS_GetState( p )
    FS_ClearMovementClassVars( p )
    try {
        p.kv.gravity = 1.0
        p.kv.airSpeed = 80
        p.kv.airAcceleration = 800
        ItemFlavor ch = LoadoutSlot_GetItemFlavor( ToEHI( p ), Loadout_CharacterClass() )
        asset setFile = CharacterClass_GetSetFile( ch )
        int hp = IsAlive( p ) ? p.GetHealth() : 100
        int sh = IsAlive( p ) ? p.GetShieldHealth() : 125
        int oldMax = IsAlive( p ) ? p.GetMaxHealth() : 100
        int oldArmor = IsAlive( p ) ? p.GetShieldHealthMax() : 125
        p.SetPlayerSettingsWithMods( setFile, [] )
        if( IsAlive( p ) ) { p.SetMaxHealth( oldMax ); p.SetShieldHealthMax( oldArmor ) }
        if( IsAlive( p ) ) { p.SetHealth( hp ); p.SetShieldHealth( sh ) }
        if( s_custom.globalGravityScale != 1.0 )
            FS_SetClassVarSafe( p,  "gravityscale", format( "%.3f", clamp( s_custom.globalGravityScale, 0.02, 5.0 ) ) )
        entity actW = p.GetActiveWeapon( eActiveInventorySlot.mainHand )
        if( !IsValid( actW ) || actW.GetWeaponClassName() != "mp_weapon_lightninggun" )
            p.SetMoveSpeedScale( 1.0 )
        if( StatusEffect_GetSeverity( p, eStatusEffect.stim_visual_effect ) <= 0.0 && !st.inFairSpawn && s_custom.activeEvent != "dodgeball" )
        {
            StatusEffect_StopAllOfType( p, eStatusEffect.speed_boost )
            st.stimSpeedApplied = false
        }
        FS_DiagLog( 36, "RESET_PLAYER_SETTINGS", format( "Restored settings (%s) for %s (speed_boost=%.3f)", string( setFile ), p.GetPlayerName(), StatusEffect_GetSeverity( p, eStatusEffect.speed_boost ) ) )
    } catch( eRs ) {}
}

void function FS_ApplyAllFunModifiersToPlayer( entity p )
{
	if( !IsValid( p ) || !IsAlive( p ) || FS_IsPlayerInAdminObs( p ) ) return
	if( s_custom.modScaleMode != 0 ) p.SetModelScale( s_custom.modScaleVal )
	if( s_custom.modSpeed )
	{
		float mult = 1.2 + float( s_custom.modSpeedLevel ) * 0.35
		FS_ApplySpeedClassVars( p, mult )
	}
	if( s_custom.mod3P ) p.SetThirdPersonShoulderModeOn()
	if( s_custom.modAkimbo ) FS_SyncAkimboForPlayer( p )
	if( s_custom.modDash )
	{
		p.TakeOffhandWeapon( OFFHAND_TACTICAL )
		try { p.GiveOffhandWeapon( "mp_ability_3dash", OFFHAND_TACTICAL, [] ) }
		catch( eDash ) {
			try { p.GiveOffhandWeapon( "mp_ability_grapple", OFFHAND_TACTICAL, [] ) } catch( eDash2 ) {}
		}
		entity d = p.GetOffhandWeapon( OFFHAND_TACTICAL )
		if( IsValid( d ) && d.UsesClipsForAmmo() ) d.SetWeaponPrimaryClipCount( d.GetWeaponPrimaryClipCountMax() )
	}
	if( s_custom.modRewind )
	{
		p.TakeOffhandWeapon( OFFHAND_TACTICAL )
		p.GiveOffhandWeapon( "mp_ability_phase_rewind", OFFHAND_TACTICAL, [] )
		entity rw = p.GetOffhandWeapon( OFFHAND_TACTICAL )
		if( IsValid( rw ) && rw.UsesClipsForAmmo() ) rw.SetWeaponPrimaryClipCount( rw.GetWeaponPrimaryClipCountMax() )
	}
	if( s_custom.modPinball || s_custom.modKick || s_custom.modPingPong ) DisablePlayerCollision( p )
}

void function FS_ApplyEventToPlayer( entity p )
{
	if( !IsValid( p ) || !IsAlive( p ) || FS_IsPlayerInAdminObs( p ) ) return
	switch( s_custom.activeEvent )
	{
		case "akimbo":
			FS_SyncAkimboForPlayer( p ); break
		case "lg":
			p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
			array<string> lgMods = []; if( s_custom.eventFlag ) lgMods.append( "noauto" )
			entity lg = p.GiveWeapon( "mp_weapon_lightninggun", WEAPON_INVENTORY_SLOT_PRIMARY_0, lgMods, false )
			SetupInfiniteAmmoForWeapon( p, lg ); p.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.ClearFirstDeployForAllWeapons(); break
		case "portal":
		{
			p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
			entity pLg = p.GiveWeapon( "mp_weapon_lightninggun", WEAPON_INVENTORY_SLOT_PRIMARY_0, [ "noauto" ], false )
			SetupInfiniteAmmoForWeapon( p, pLg )
			array<string> smgs = [ "mp_weapon_r97", "mp_weapon_volt_smg", "mp_weapon_pdw", "mp_weapon_alternator_smg", "mp_weapon_car_r2" ]
			FS_GiveWeaponClassWithMaxMods( p, smgs.getrandom(), WEAPON_INVENTORY_SLOT_PRIMARY_1, [] )
			p.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.ClearFirstDeployForAllWeapons()
			break
		}
		case "kraber":
			p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
			entity w = p.GiveWeapon( "mp_weapon_sniper", WEAPON_INVENTORY_SLOT_PRIMARY_0, [], false )
			SetupInfiniteAmmoForWeapon( p, w ); FS_ApplyWeaponSkinForPlayer( p, w, null ); p.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.ClearFirstDeployForAllWeapons(); break
		case "mozam":
			p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
			entity w1 = p.GiveWeapon( "mp_weapon_shotgun_pistol", WEAPON_INVENTORY_SLOT_PRIMARY_0, [ "optic_cq_hcog_classic", "shotgun_bolt_l3" ], false )
			entity w2 = p.GiveWeapon( "mp_weapon_shotgun_pistol", WEAPON_INVENTORY_SLOT_PRIMARY_1, [ "optic_cq_hcog_classic", "shotgun_bolt_l3" ], false )
			SetupInfiniteAmmoForWeapon( p, w1 ); SetupInfiniteAmmoForWeapon( p, w2 ); FS_ApplyWeaponSkinForPlayer( p, w1, null ); FS_ApplyWeaponSkinForPlayer( p, w2, null )
			p.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.ClearFirstDeployForAllWeapons(); break
		case "melee":
			p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
			p.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_2 ); break
		case "onebullet":
			p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
			entity ob = p.GiveWeapon( "mp_weapon_wingman", WEAPON_INVENTORY_SLOT_PRIMARY_0, [ "optic_cq_hcog_classic" ], false )
			if( IsValid( ob ) ) { ob.SetWeaponPrimaryClipCount( 1 ); p.AmmoPool_SetCount( ob.GetWeaponAmmoPoolType(), 0 ) }
			p.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.ClearFirstDeployForAllWeapons(); break
		case "dodgeball":
			p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
			entity arc = p.GiveWeapon( "mp_weapon_grenade_emp", WEAPON_INVENTORY_SLOT_PRIMARY_0, [ "challenges_infinite_arcstars" ], false )
			p.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.SetShieldHealth( 0 ); p.SetShieldHealthMax( 0 )
			float remD = s_custom.eventEndTime - Time(); if( remD > 0.2 ) StatusEffect_AddTimed( p, eStatusEffect.speed_boost, 0.3, remD, remD ); break
		case "speed":
			FS_ApplySpeedClassVars( p, 1.2 + float( s_custom.modSpeedLevel ) * 0.35 ); break
		case "jumppad":
			p.TakeOffhandWeapon( OFFHAND_ULTIMATE ); p.GiveOffhandWeapon( "mp_weapon_jump_pad", OFFHAND_ULTIMATE, [] )
			entity jp = p.GetOffhandWeapon( OFFHAND_ULTIMATE )
			if( IsValid( jp ) && jp.UsesClipsForAmmo() ) jp.SetWeaponPrimaryClipCount( jp.GetWeaponPrimaryClipCountMax() )
			foreach( entity wJp in p.GetMainWeapons() )
			{
				if( !IsValid( wJp ) || wJp.IsWeaponOffhand() ) continue
				SetupInfiniteAmmoForWeapon( p, wJp )
			}
			if( s_custom.modScaleMode == 0 ) p.SetModelScale( 2.0 )
			FS_GetState( p ).movementVarsDirty = true
			FS_ApplyJumpPadSpreadMod( p, true )
			FS_ApplyJumpPadAirControl( p, true )
			FS_RefreshPlayerHighlight( p )
			break
		case "lowgrav":
			FS_ApplyGravityScaleToPlayer( p, s_custom.globalGravityScale )
			p.TakeOffhandWeapon( OFFHAND_TACTICAL )
			p.GiveOffhandWeapon( "mp_ability_grapple", OFFHAND_TACTICAL, [] )
			entity gt = p.GetOffhandWeapon( OFFHAND_TACTICAL )
			if( IsValid( gt ) && gt.UsesClipsForAmmo() ) gt.SetWeaponPrimaryClipCount( gt.GetWeaponPrimaryClipCountMax() )
			if( s_custom.eventFlag )
			{
				p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
				array<string> lggMods = []; if( s_custom.jumpPadLevel == 99 ) lggMods.append( "noauto" )
				entity lgg = p.GiveWeapon( "mp_weapon_lightninggun", WEAPON_INVENTORY_SLOT_PRIMARY_0, lggMods, false )
				SetupInfiniteAmmoForWeapon( p, lgg ); p.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.ClearFirstDeployForAllWeapons()
			}
			break
		case "highgrav":
			FS_ApplyGravityScaleToPlayer( p, s_custom.globalGravityScale )
			break
		case "rewind":
			p.TakeOffhandWeapon( OFFHAND_TACTICAL ); p.GiveOffhandWeapon( "mp_ability_phase_rewind", OFFHAND_TACTICAL, [] )
			entity rw = p.GetOffhandWeapon( OFFHAND_TACTICAL )
			if( IsValid( rw ) && rw.UsesClipsForAmmo() ) rw.SetWeaponPrimaryClipCount( rw.GetWeaponPrimaryClipCountMax() )
			break
		case "3p": p.SetThirdPersonShoulderModeOn(); break
	}
	FS_ApplyAllFunModifiersToPlayer( p )
}

void function FS_RestorePlayerAfterEvent( entity p, string oldEvent )
{
	if( !IsValid( p ) ) return
	if( ( oldEvent == "akimbo" || oldEvent == "all" ) && IsAlive( p ) ) FS_ClearAkimboForPlayer( p )
	if( oldEvent == "jumppad" || oldEvent == "all" )
	{
		p.MovementEnable()
		p.Server_TurnOffhandWeaponsDisabledOff()
		try { p.ClearMeleeDisabled() } catch( eM ) {}
		FS_ApplyJumpPadSpreadMod( p, false )
		FS_ApplyJumpPadAirControl( p, false )
		string pUid = p.GetPlatformUID()
		if( pUid in s_custom.savedJumpPadTac )
		{
			string tacName = s_custom.savedJumpPadTac[ pUid ]
			delete s_custom.savedJumpPadTac[ pUid ]
			if( IsAlive( p ) && tacName != "" ) p.GiveOffhandWeapon( tacName, OFFHAND_TACTICAL, [] )
		}
		if( IsAlive( p ) && s_custom.modScaleMode == 0 ) p.SetModelScale( 1.0 )
		if( IsAlive( p ) ) p.TakeOffhandWeapon( OFFHAND_ULTIMATE )
		foreach( entity w in p.GetMainWeapons() )
		{
			if( !IsValid( w ) ) continue
			try { w.SetNextAttackAllowedTime( Time() ); w.OverrideNextAttackTime( Time() ) } catch( eW ) {}
			if( w.UsesClipsForAmmo() ) w.SetWeaponPrimaryClipCount( w.GetWeaponPrimaryClipCountMax() )
		}
		if( IsAlive( p ) && !FS_IsPlayerInAdminObs( p ) )
		{
			p.MakeVisible(); FS_ForceClearInvincible( p )
			Highlight_ClearEnemyHighlight( p )
			FS_RefreshPlayerHighlight( p )
		}
	}
	if( oldEvent == "speed" || oldEvent == "jumppad" || oldEvent == "vamp" || oldEvent == "all" )
		FS_GetState( p ).movementVarsDirty = true
	if( !IsAlive( p ) ) return
	if( oldEvent == "lg" || oldEvent == "portal" || oldEvent == "kraber" || oldEvent == "mozam" || oldEvent == "melee" || oldEvent == "onebullet" || oldEvent == "dodgeball" || oldEvent == "juggernaut" || ( oldEvent == "lowgrav" && s_custom.eventFlag ) || oldEvent == "all" )
	{
		thread function() : ( p ) {
			if( !IsValid( p ) || !IsAlive( p ) ) return
			p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 ); p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_1 )
			if( FS_GetState( p ).randomAllGuns ) FS_GiveTrueRandomGuns( p )
			// [PATCH P14 BEGIN]
			else
			{
				if( !FS_PatchOn( 14 ) || !( p.GetPlatformUID() in weaponlist ) )
				{
					GiveRandomPrimaryWeaponMetagame( p )
					GiveRandomSecondaryWeaponMetagame( p )
				}
				LoadCustomWeapon( p )
			}
			// [PATCH P14 END]
			if( !IsValid( p ) || !IsAlive( p ) ) return
			WpnPulloutOnRespawn( p, 0 ); p.ClearFirstDeployForAllWeapons(); PlayerRestoreHP( p, 100, 125 ); FS_ApplyPunishmentsOnPlayer( p )
		}()
	}
    if( oldEvent == "speed" || oldEvent == "jumppad" || oldEvent == "dodgeball" || oldEvent == "juggernaut" || oldEvent == "vamp" || oldEvent == "all" )
    {
        FS_PlayerState rst = FS_GetState( p )
        if( !rst.stimSpeedApplied ) StatusEffect_StopAllOfType( p, eStatusEffect.speed_boost )
        if( !rst.stimSpeedApplied && !rst.inFairSpawn ) StatusEffect_StopAllOfType( p, eStatusEffect.stim_visual_effect )
        p.SetMaxHealth( 100 ); if( p.GetHealth() > 100 ) p.SetHealth( 100 )
        p.SetModelScale( 1.0 )
        FS_ResetPlayerSettingsSafe( p )
        FS_RefreshPlayerHighlight( p )
    }
	if( oldEvent == "rewind" || oldEvent == "dash" || oldEvent == "lowgrav" || oldEvent == "all" )
	{
		FS_ApplyChosenTactical( p )
	}
	if( oldEvent == "3p" || oldEvent == "all" ) p.SetThirdPersonShoulderModeOff()
	if( !FS_IsPlayerInAdminObs( p ) ) FS_SetPlayerContentsPeaceful( p, FS_IsPlayerInRest( p ) )
}

void function FS_ClearAllFunModifiers()
{
	s_custom.modSpeed = false; s_custom.modSpeedLevel = 5
	s_custom.modScaleMode = 0; s_custom.modScaleVal = 1.0
	s_custom.modVamp = false; s_custom.modVampInf = false; s_custom.modVampDyn = false
	s_custom.modAkimbo = false; s_custom.mod3P = false; s_custom.modPinball = false
	s_custom.modAntigravMode = 0; s_custom.modDash = false; s_custom.modKick = false
	s_custom.modTron = false; s_custom.modHS = false; s_custom.modKnockback = false
	s_custom.modKillSwap = false; s_custom.modRewind = false; s_custom.modPingPong = false
	FS_ClearPingPongBalls()
	foreach( string uid, FS_PlayerState st in s_custom.playersByUID )
	{
		st.antiGravUp = false
		FS_ClearPlayerTronAndPortals( st )
	}
}

void function FS_StopActiveEvent( bool notifyPlayers = true, bool sendSignal = true )
{
    if( sendSignal ) Signal( svGlobal.levelEnt, "FS_StopFunEvent" )
    s_custom.pendingLongEvent = ""
    s_custom.pendingLongEventStartAt = 0.0
    if( s_custom.zip1v1Active ) FS_EndZip1v1Event( notifyPlayers )
	s_custom.jumpPadShieldUntil = 0.0
	bool hadAnything = FS_HasAnyActiveFun()
	string oldEvent = s_custom.activeEvent
	if( !hadAnything ) return

	if( oldEvent == "chaos" ) FS_EndChaosEvent( notifyPlayers )
	s_custom.activeEvent = ""; s_custom.eventEndTime = 0.0; s_custom.eventFlag = false; s_custom.funFreezeActive = false; s_custom.jumpPadLevel = 5
	s_custom.juggernautEnt = null; s_custom.potatoEnt = null
	s_custom.globalGravityScale = 1.0
	FS_ClearAllFunModifiers()
	try { SetConVarToDefault( "sv_maxvelocity" ) } catch( eMax ) {}
	try { SetConVarFloat( "sv_gravity", 750.0 ) } catch( eG ) {}

	foreach( entity p in GetPlayerArray() )
	{
		if( !IsValid( p ) ) continue
		FS_ApplyGravityScaleToPlayer( p, 1.0 )
		FS_RestorePlayerAfterEvent( p, ( oldEvent == "jumppad" ) ? "jumppad" : "all" )
		if( !FS_IsPlayerProtectedAdmin( p ) && !FS_IsPlayerInRest( p ) && !FS_GetState( p ).idleHidden && !p.p.isSpectating )
		{
			if( !p.IsPhaseShifted() ) { try { p.Solid() } catch( eSol ) {} }
			try { EnablePlayerCollision( p ) } catch( eEp ) {}
			FS_SetPlayerContentsPeaceful( p, false )
		}
		if( notifyPlayers ) FS_EventHUD( p, eMsgUI.SWEEP, "EVENT ENDED", "Normal gameplay restored!", 4 )
	}
	if( oldEvent == "jumppad" )
	{
		FS_RebalanceCombatRealms( false )
		foreach( entity p in GetPlayerArray() )
		{
			if( !IsValid( p ) ) continue
			FS_PlayerState st = FS_GetState( p )
			if( !st.adminObs && st.mode == MODE_DM )
			{
				st.combatRealm = st.desiredCombatRealm
				FS_SetRealmForPlayer( p, st.combatRealm )
				FS_EnsureRealmDoors( st.combatRealm )
				if( IsAlive( p ) ) TpPlayerToSpawnPoint( p )
			}
		}
		if( !isScenariosMode() )
		{
			if( IsValid( file.ringBoundary ) ) file.ringBoundary.Destroy()
			file.ringBoundary = CreateRingBoundary( file.selectedLocation )
		}
	}
}

void function FS_StopPrimaryWeaponEventOnly()
{
	string oldEvent = s_custom.activeEvent
	if( oldEvent == "" ) return
	if( oldEvent == "jumppad" || oldEvent == "chaos" ) { FS_StopActiveEvent( false, true ); return }
	s_custom.activeEvent = ""
	s_custom.eventFlag = false
	foreach( entity p in GetPlayerArray() )
		if( IsValid( p ) ) FS_RestorePlayerAfterEvent( p, oldEvent )
}

void function FS_StartTimedEvent( string eventName, float duration, bool flag, string title, string desc )
{
	if( s_custom.endRoundSpidersActive ) return
	if( s_custom.labActive != 0 ) FS_LabCloseAll()
	if( !s_custom.modMixAuto || s_custom.activeEvent == "jumppad" || s_custom.activeEvent == "chaos" )
		FS_StopActiveEvent( false )
	else
		FS_StopPrimaryWeaponEventOnly()

	s_custom.activeEvent = eventName; s_custom.eventEndTime = Time() + duration; s_custom.eventFlag = flag
	if( eventName == "speed" ) { s_custom.modSpeed = true; try { SetConVarFloat( "sv_maxvelocity", 100000.0 ) } catch( e ) {} }
	if( eventName == "akimbo" ) s_custom.modAkimbo = true
	if( eventName == "vamp" ) { s_custom.modVamp = true; s_custom.modVampInf = flag }
	if( eventName == "3p" ) s_custom.mod3P = true
	if( eventName == "hs" ) s_custom.modHS = true
	if( eventName == "knockback" ) s_custom.modKnockback = true
	if( eventName == "killswap" ) s_custom.modKillSwap = true
	if( eventName == "rewind" ) s_custom.modRewind = true

	foreach( entity p in GetPlayerArray() )
	{
		if( !IsValid( p ) ) continue
		if( IsAlive( p ) ) { FS_ApplyEventToPlayer( p ); FS_ApplyPunishmentsOnPlayer( p ) }
		FS_EventHUD( p, eMsgUI.SWEEP, format( "%s (%ds)", title, int( duration ) ), desc, 7 )
	}
	thread function() : ( eventName, duration ) {
		svGlobal.levelEnt.EndSignal( "FS_StopFunEvent" )
		wait duration
		if( s_custom.activeEvent == eventName ) FS_StopActiveEvent( true, false )
	}()
}

void function FS_StartStackableModifier( string modTag, float duration, string title, string desc )
{
	if( s_custom.endRoundSpidersActive ) return
	if( s_custom.labActive != 0 ) FS_LabCloseAll()
	if( !s_custom.modMixAuto ) FS_StopActiveEvent( false )
	if( s_custom.eventEndTime < Time() + duration ) s_custom.eventEndTime = Time() + duration

	int mySeq = 1
	if( modTag in s_custom.modSeqMap ) mySeq = s_custom.modSeqMap[ modTag ] + 1
	s_custom.modSeqMap[ modTag ] <- mySeq

	foreach( entity p in GetPlayerArray() )
	{
		if( !IsValid( p ) ) continue
		FS_ApplyAllFunModifiersToPlayer( p )
		FS_EventHUD( p, eMsgUI.SWEEP, format( "%s (%ds)", title, int( duration ) ), desc, 6 )
	}
	thread function() : ( modTag, duration, mySeq ) {
		svGlobal.levelEnt.EndSignal( "FS_StopFunEvent" )
		wait duration
		if( !( modTag in s_custom.modSeqMap ) || s_custom.modSeqMap[ modTag ] != mySeq ) return
        switch( modTag )
        {
            case "speed":
                s_custom.modSpeed = false
                if( FS_PatchOn( 36 ) ) { try { SetConVarToDefault( "sv_maxvelocity" ) } catch( eMv1 ) {} }
                foreach( entity p in GetPlayerArray() )
                {
                    if( !IsValid( p ) ) continue
                    FS_GetState( p ).movementVarsDirty = true
                    if( IsAlive( p ) ) FS_ResetPlayerSettingsSafe( p )
                }
                break
            case "scale": s_custom.modScaleMode = 0; s_custom.modScaleVal = 1.0; foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) p.SetModelScale( 1.0 ); break
            case "vamp":
                s_custom.modVamp = false; s_custom.modVampInf = false; s_custom.modVampDyn = false
                if( FS_PatchOn( 36 ) && !s_custom.modSpeed ) { try { SetConVarToDefault( "sv_maxvelocity" ) } catch( eMv2 ) {} }
                foreach( entity p in GetPlayerArray() )
                {
                    if( !IsValid( p ) ) continue
                    FS_GetState( p ).movementVarsDirty = true
                    if( IsAlive( p ) ) { p.SetModelScale( 1.0 ); FS_ResetPlayerSettingsSafe( p ) }
                }
                break
			case "akimbo": s_custom.modAkimbo = false; foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) FS_ClearAkimboForPlayer( p ); break
			case "3p": s_custom.mod3P = false; foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) p.SetThirdPersonShoulderModeOff(); break
			case "pinball":
			case "kick":
			case "pingpong":
				if( modTag == "pinball" ) s_custom.modPinball = false
				else if( modTag == "kick" ) s_custom.modKick = false
				else { s_custom.modPingPong = false; FS_ClearPingPongBalls() }
				if( !s_custom.modPinball && !s_custom.modKick && !s_custom.modPingPong && s_custom.activeEvent != "jumppad" && s_custom.activeEvent != "chaos" )
				{
					foreach( entity p in GetPlayerArray() )
					{
						if( !IsValid( p ) || FS_IsPlayerInAdminObs( p ) || FS_IsPlayerInRest( p ) || FS_GetState( p ).idleHidden || p.p.isSpectating ) continue
						if( !p.IsPhaseShifted() ) { try { p.Solid() } catch( eSolM ) {} }
						try { EnablePlayerCollision( p ) } catch( eEpM ) {}
						FS_SetPlayerContentsPeaceful( p, false )
					}
				}
				break
			case "antigrav": s_custom.modAntigravMode = 0; foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) { p.kv.gravity = 1.0; FS_GetState( p ).antiGravUp = false }; break
			case "dash": s_custom.modDash = false; foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) FS_ApplyChosenTactical( p ); break
			case "tron": s_custom.modTron = false; foreach( string u, FS_PlayerState st in s_custom.playersByUID ) FS_ClearPlayerTronOnly( st ); break
			case "hs": s_custom.modHS = false; break
			case "knockback": s_custom.modKnockback = false; break
			case "killswap": s_custom.modKillSwap = false; break
			case "rewind":
				s_custom.modRewind = false
				foreach( entity p in GetPlayerArray() )
				{
					if( !IsValid( p ) ) continue
					FS_ApplyChosenTactical( p )
					if( !FS_IsPlayerInAdminObs( p ) && !FS_IsPlayerInRest( p ) && !FS_GetState( p ).idleHidden && !p.p.isSpectating )
					{
						if( p.IsPhaseShifted() ) { try { p.Signal( "ForceStopPhaseShift" ); p.DisablePhaseShiftFlags() } catch( ePsR ) {} }
						try { p.Solid() } catch( eSrW ) {}
					}
				}
				break
		}
        if( !FS_HasAnyActiveFun() )
        {
            if( FS_PatchOn( 36 ) )
            {
                try { SetConVarToDefault( "sv_maxvelocity" ) } catch( eMv3 ) {}
                foreach( entity p in GetPlayerArray() )
                {
                    if( !IsValid( p ) ) continue
                    if( IsAlive( p ) ) FS_ResetPlayerSettingsSafe( p )
                    else FS_GetState( p ).movementVarsDirty = true
                    FS_EventHUD( p, eMsgUI.SWEEP, "EVENT ENDED", "Normal gameplay restored!", 4 )
                }
            }
            else
            {
                FS_StopActiveEvent( true, false )
            }
        }
    }()
}

struct FS_RoofSpotResult
{
    vector pos = <0, 0, 0>
    bool isSafe = false
    bool wasAdjusted = false
}

FS_RoofSpotResult function FS_TryDropHullSpot( vector xyPt, float roofZ, float minValidZ, float maxValidZ, float hHalf, float hTall, array<entity> ignoreEnts )
{
    FS_RoofSpotResult res
    vector mins = < -hHalf, -hHalf, 0.0 >
    vector maxs = < hHalf, hHalf, hTall >
    array<float> topOffsets = [ 320.0, 180.0, 95.0 ]
    foreach( float topOff in topOffsets )
    {
        vector startP = < xyPt.x, xyPt.y, roofZ + topOff >
        vector endP   = < xyPt.x, xyPt.y, roofZ - 140.0 >
        TraceResults dtr = TraceHull( startP, endP, mins, maxs, ignoreEnts, TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_PLAYER )
        if( dtr.startSolid || dtr.fraction >= 1.0 ) continue
        if( dtr.endPos.z < minValidZ || dtr.endPos.z > maxValidZ ) continue

        foreach( float zLift in [ 4.0, 10.0 ] )
        {
            vector candPos = dtr.endPos + < 0.0, 0.0, zLift >
            if( candPos.z > maxValidZ ) continue
            TraceResults vtr = TraceHull( candPos, candPos + < 0.0, 0.0, 2.0 >, mins, maxs, ignoreEnts, TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_PLAYER )
            if( !vtr.startSolid && vtr.fraction >= 0.99 )
            {
                res.pos = candPos
                res.isSafe = true
                return res
            }
        }
    }
    return res
}

FS_RoofSpotResult function FS_FindSafeRoofCircleSpot( vector roofCenter, float radius, float ang, float hHalf, float hTall, array<entity> ignoreEnts )
{
    float roofZ = roofCenter.z
    float minValidZ = max( -3760.0, roofZ - 65.0 )
    vector exactCand = roofCenter + < cos( ang ) * radius, sin( ang ) * radius, 0.0 >

    // Pass 1: Exact point on flat/low roof (<= +48u above roofZ)
    FS_RoofSpotResult exactRes = FS_TryDropHullSpot( exactCand, roofZ, minValidZ, roofZ + 48.0, hHalf, hTall, ignoreEnts )
    if( exactRes.isSafe ) return exactRes

    // Keep check if standing cleanly on top of a medium solid prop (<= +140u) works right on exact spot
    FS_RoofSpotResult onPropRes = FS_TryDropHullSpot( exactCand, roofZ, minValidZ, roofZ + 140.0, hHalf, hTall, ignoreEnts )

    // Pass 1b: Search local flat-roof offsets around solid prop (inward / tangential / slight outward)
    array<float> rTries = [ radius ]
    if( radius - 26.0 >= 40.0 ) rTries.append( radius - 26.0 )
    if( radius - 52.0 >= 35.0 ) rTries.append( radius - 52.0 )
    if( radius - 78.0 >= 25.0 ) rTries.append( radius - 78.0 )
    rTries.append( radius + 24.0 )

    array<float> aOffsets = [ 0.0, 0.09, -0.09, 0.18, -0.18, 0.27, -0.27, 0.36, -0.36 ]
    foreach( float dA in aOffsets )
    {
        foreach( float rTry in rTries )
        {
            if( dA == 0.0 && rTry == radius ) continue
            float ta = ang + dA
            vector tp = roofCenter + < cos( ta ) * rTry, sin( ta ) * rTry, 0.0 >
            FS_RoofSpotResult alt = FS_TryDropHullSpot( tp, roofZ, minValidZ, roofZ + 48.0, hHalf, hTall, ignoreEnts )
            if( alt.isSafe )
            {
                alt.wasAdjusted = true
                return alt
            }
        }
    }

    if( onPropRes.isSafe )
    {
        onPropRes.wasAdjusted = true
        return onPropRes
    }

    // Pass 2: Allow standing cleanly on top of tall solid platforms/props (up to +260u)
    foreach( float dA in aOffsets )
    {
        foreach( float rTry in rTries )
        {
            float ta = ang + dA
            vector tp = roofCenter + < cos( ta ) * rTry, sin( ta ) * rTry, 0.0 >
            FS_RoofSpotResult altHigh = FS_TryDropHullSpot( tp, roofZ, minValidZ, roofZ + 260.0, hHalf, hTall, ignoreEnts )
            if( altHigh.isSafe )
            {
                altHigh.wasAdjusted = true
                return altHigh
            }
        }
    }

    // Pass 3: Fallback near roofCenter
    FS_RoofSpotResult centerRes = FS_TryDropHullSpot( roofCenter, roofZ, minValidZ, roofZ + 260.0, hHalf, hTall, ignoreEnts )
    if( centerRes.isSafe )
    {
        centerRes.wasAdjusted = true
        return centerRes
    }
    for( int k = 0; k < 8; k++ )
    {
        float ka = ( float( k ) / 8.0 ) * 2.0 * PI
        FS_RoofSpotResult nearC = FS_TryDropHullSpot( roofCenter + < cos( ka ) * 55.0, sin( ka ) * 55.0, 0.0 >, roofZ, minValidZ, roofZ + 260.0, hHalf, hTall, ignoreEnts )
        if( nearC.isSafe )
        {
            nearC.wasAdjusted = true
            return nearC
        }
    }

    FS_RoofSpotResult fb
    fb.pos = < exactCand.x, exactCand.y, roofZ + 8.0 >
    fb.isSafe = false
    fb.wasAdjusted = true
    return fb
}

void function FS_StartJumpPadEvent( int level, float duration )
{
	if( s_custom.endRoundSpidersActive ) return
	if( s_custom.labActive != 0 ) FS_LabCloseAll()
    if( FS_HasAnyActiveFun() ) FS_StopActiveEvent( false )
    s_custom.activeEvent = "jumppad"
	s_custom.padText = ""
	s_custom.padSample = 0.0
	s_custom.padFlush = 0.0
	s_custom.jumpPadLevel = clamp( level, 1, 10 ).tointeger()
	s_custom.eventEndTime = Time() + 6.0 + duration
	s_custom.funFreezeActive = true

	// Remove red zone & disable OOB damage everywhere on World's Edge
	if( IsValid( file.ringBoundary ) ) file.ringBoundary.Destroy()
	SetDeathFieldParams( <0,0,0>, 999999, 999999, 90000, 999999 )
	try { SetConVarFloat( "sv_maxvelocity", 100000.0 ) } catch( eMax ) {}
	s_custom.savedJumpPadTac.clear()
	FS_EnsureRealmDoors( 1 )

	// Gather all active fighters into Realm #1 in a circle on TTV roof facing inward
	array<entity> participants = []
	foreach( entity p in GetPlayerArray() )
	{
		if( !IsValid( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		// [PATCH P15 BEGIN]
		if( st.adminObs || st.idleHidden || st.mode == MODE_REST || st.mode == MODE_SHADOWBAN ) continue
		if( FS_PatchOn( 15 ) && ( st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded || p.p.isSpectating ) ) continue
		// [PATCH P15 END]
		if( st.mode == MODE_DUEL ) FS_Duel_HandlePlayerLeave( p, false )
		if( st.mode == MODE_TDM ) FS_TDM_HandlePlayerLeave( p, false )
		st.mode = MODE_DM; st.combatRealm = 1; st.desiredCombatRealm = 1
		FS_DetachObserversOfTarget( p, true )
		FS_SetRealmForPlayer( p, 1 ); SetTeam( p, st.soloTeam )
		participants.append( p )
	}

    vector roofProbe = <9625.0, 5790.0, -3560.0>
    TraceResults centerTr = TraceLine( roofProbe + <0, 0, 260>, roofProbe - <0, 0, 350>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
    vector roofCenter = ( centerTr.fraction < 1.0 && centerTr.endPos.z >= -3760.0 ) ? centerTr.endPos : <9625.0, 5790.0, -3694.0>
    int count = maxint( 1, participants.len() )
    float radius = clamp( float( count ) * 19.0, 106.0, 165.0 )
    while( radius > 75.0 )
    {
        bool allOnRoof = true
        for( int k = 0; k < 16; k++ )
        {
            float ta = ( float( k ) / 16.0 ) * 2.0 * PI
            vector tp = roofCenter + < cos( ta ) * radius, sin( ta ) * radius, 0.0 >
            TraceResults ttr = TraceLine( tp + <0, 0, 200>, tp - <0, 0, 250>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
            if( ttr.fraction >= 1.0 || ttr.endPos.z < -3760.0 || fabs( ttr.endPos.z - roofCenter.z ) > 40.0 )
            {
                allOnRoof = false
                break
            }
        }
        if( allOnRoof ) break
        radius -= 10.0
    }

    foreach( int i, entity p in participants )
    {
        if( !IsValid( p ) ) continue
        p.Signal( "FS_CancelFairSpawn" )
        if( !IsAlive( p ) ) _HandleRespawn( p )
        if( !IsAlive( p ) ) continue

        float ang = ( float( i ) / float( count ) ) * 2.0 * PI
        array<entity> ignEnts = clone participants
        FS_RoofSpotResult spot = FS_FindSafeRoofCircleSpot( roofCenter, radius, ang, 34.0, 150.0, ignEnts )
        vector pos = spot.pos
        vector lookInward = ( Distance2D( roofCenter, pos ) > 8.0 ) ? < 0, VectorToAngles( roofCenter - pos ).y, 0 > : < 0, 180.0, 0 >

        p.SetVelocity( <0, 0, 0> )
        p.SetOrigin( pos )
        p.SetAngles( lookInward )
        PlayerRestoreHP( p, 100, 125 )
        DisablePlayerCollision( p )
        FS_SetPlayerContentsPeaceful( p, true )
        FS_GetState( p ).lastActiveInputTime = Time()

        // Apply Jump Pad + Air-Strafe + Zero Air Spread + Wallhack
        FS_ApplyEventToPlayer( p )
        TraceResults hChk = TraceHull( pos, pos + <0, 0, 4.0>, <-32, -32, 0>, <32, 32, 144>, [ p ], TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_PLAYER )
        FS_DiagLog( 36, "JUMPPAD_SPAWN", format( "%s at <%.0f, %.0f, %.0f> scale=%.2f startSolid=%d modVampDyn=%d", p.GetPlayerName(), pos.x, pos.y, pos.z, p.GetModelScale(), hChk.startSolid ? 1 : 0, s_custom.modVampDyn ? 1 : 0 ) )

		// Freeze movement + shooting + melee + tactical, while allowing Jump Pad (Z) & gun swaps!
		p.MovementDisable()
		entity tac = p.GetOffhandWeapon( OFFHAND_TACTICAL )
		if( IsValid( tac ) )
		{
			s_custom.savedJumpPadTac[ FS_GetState( p ).uid ] <- tac.GetWeaponClassName()
			p.TakeOffhandWeapon( OFFHAND_TACTICAL )
		}
		p.Server_TurnOffhandWeaponsDisabledOff()
		p.SetMeleeDisabled()
		foreach( entity w in p.GetMainWeapons() )
		{
			if( !IsValid( w ) ) continue
			if( w.UsesClipsForAmmo() ) w.SetWeaponPrimaryClipCountNoRegenReset( 0 )
			try { w.SetNextAttackAllowedTime( Time() + 6.2 ); w.OverrideNextAttackTime( Time() + 6.2 ) } catch( eW ) {}
		}
		foreach( entity mw in [ p.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_2 ), p.GetOffhandWeapon( OFFHAND_MELEE ) ] )
		{
			if( IsValid( mw ) ) { try { mw.SetNextAttackAllowedTime( Time() + 6.2 ); mw.OverrideNextAttackTime( Time() + 6.2 ) } catch( eM ) {} }
		}
	}

	thread function() : ( level, duration ) {
		svGlobal.levelEnt.EndSignal( "FS_StopFunEvent" )

		foreach( entity p in GetPlayerArray() )
		{
			if( !IsValid( p ) || FS_IsPlayerInAdminObs( p ) || FS_IsPlayerInRest( p ) ) continue
			FS_EventHUD( p, eMsgUI.WAVE, format( "JUMP PAD LV.%d IN 6s!", level ), "Press ULT (Z) to place a pad. One shot, no spread, no ring.", 6.0 )
		}
		wait 6.0

		s_custom.funFreezeActive = false
		foreach( entity p in GetPlayerArray() )
		{
			if( !IsValid( p ) ) continue
			FS_PlayerState st = FS_GetState( p )
			if( st.adminObs || st.mode == MODE_REST || st.mode == MODE_DUEL || st.mode == MODE_TDM || !IsAlive( p ) ) continue

			if( !st.adminRealmExcluded && !st.adminInvis && !st.adminGod && !st.adminWatchAll && !st.idleHidden && !p.p.isSpectating )
			{
				if( !p.IsInRealm( 1 ) ) s_custom.checkPadRealms++
				st.combatRealm = 1
				st.desiredCombatRealm = 1
				st.lastActiveInputTime = Time()
				FS_SetRealmForPlayer( p, 1 )
				p.MakeVisible()
			}
			p.MovementEnable()
			p.Server_TurnOffhandWeaponsDisabledOff()
			p.ClearMeleeDisabled()
			if( st.uid in s_custom.savedJumpPadTac )
			{
				string tacName = s_custom.savedJumpPadTac[ st.uid ]
				delete s_custom.savedJumpPadTac[ st.uid ]
				if( tacName != "" )
					p.GiveOffhandWeapon( tacName, OFFHAND_TACTICAL, [] )
			}
			foreach( entity w in p.GetMainWeapons() )
			{
				if( !IsValid( w ) ) continue
				try { w.SetNextAttackAllowedTime( Time() ); w.OverrideNextAttackTime( Time() ) } catch( eW2 ) {}
				if( w.UsesClipsForAmmo() ) w.SetWeaponPrimaryClipCount( w.GetWeaponPrimaryClipCountMax() )
			}
			foreach( entity mw in [ p.GetNormalWeapon( WEAPON_INVENTORY_SLOT_PRIMARY_2 ), p.GetOffhandWeapon( OFFHAND_MELEE ) ] )
			{
				if( IsValid( mw ) ) { try { mw.SetNextAttackAllowedTime( Time() ); mw.OverrideNextAttackTime( Time() ) } catch( eM2 ) {} }
			}

			s_custom.jumpPadShieldUntil = Time() + 2.4
			// First 2 seconds: unconditional invulnerability
			FS_ForceMakeInvincible( p )
			Highlight_SetSpecialHighlight( p, "crypto_camera_friendly" )
			FS_EventHUD( p, eMsgUI.BIG, "GO! (2s SPAWN SHIELD)", format( "Jump Pad Lv.%d LIVE (%ds)! Press ULT (Z) to fly!", level, int( duration ) ), 2.5 )
		}

		wait 2.0
		s_custom.jumpPadShieldUntil = 0.0
		foreach( entity p in GetPlayerArray() )
		{
			if( !IsValid( p ) || FS_IsPlayerInAdminObs( p ) || FS_IsPlayerInRest( p ) || FS_IsPlayerInActiveDuel( p ) || FS_IsPlayerInActiveTDM( p ) || !IsAlive( p ) ) continue
			p.MakeVisible(); if( !FS_IsPlayerProtectedAdmin( p ) ) FS_ForceClearInvincible( p )
			FS_RefreshPlayerHighlight( p )
			FS_EventHUD( p, eMsgUI.BIG, "FIGHT!", "Invulnerability OFF - 1-Shot Kills LIVE!", 2.0 )
		}

		float rem = max( 1.0, duration - 2.0 )
		wait rem
		if( s_custom.activeEvent == "jumppad" ) FS_StopActiveEvent( true, false )
	}()
}

void function FS_MakeJuggernaut( entity p )
{
	if( !IsValid( p ) || !IsAlive( p ) ) return
	s_custom.juggernautEnt = p
	p.SetMaxHealth( 250 ); p.SetHealth( 250 ); p.SetShieldHealthMax( 200 ); p.SetShieldHealth( 200 )
	p.TakeNormalWeaponByIndexNow( WEAPON_INVENTORY_SLOT_PRIMARY_0 )
	entity jug = p.GiveWeapon( "mp_weapon_lstar", WEAPON_INVENTORY_SLOT_PRIMARY_0, [ "energy_mag_l3", "stock_tactical_l3", "optic_cq_hcog_classic" ], false )
	SetupInfiniteAmmoForWeapon( p, jug ); p.SetActiveWeaponBySlot( eActiveInventorySlot.mainHand, WEAPON_INVENTORY_SLOT_PRIMARY_0 )
	FS_RefreshPlayerHighlight( p )
	foreach( entity pl in GetPlayerArray() ) if( IsValid( pl ) ) Message( pl, "NEW JUGGERNAUT!", p.GetPlayerName() + " is the Boss (450 HP)!", 5 )
}

void function FS_SetHotPotatoHolder( entity p )
{
	if( !IsValid( p ) || !IsAlive( p ) ) return
	s_custom.potatoEnt = p; s_custom.potatoExplodeTime = Time() + 15.0
	foreach( entity pl in GetPlayerArray() ) if( IsValid( pl ) ) Message( pl, "HOT POTATO!", p.GetPlayerName() + " has the bomb (15s)! Kill to pass!", 5 )
}

void function FS_HotPotato_Tick( float now )
{
	if( s_custom.activeEvent != "hotpotato" ) return
	if( !IsValid( s_custom.potatoEnt ) || !IsAlive( s_custom.potatoEnt ) ) { array<entity> al = GetPlayerArray_Alive(); if( al.len() > 0 ) FS_SetHotPotatoHolder( al.getrandom() ); return }
	if( now >= s_custom.potatoExplodeTime )
	{
		entity boom = s_custom.potatoEnt
		StartParticleEffectInWorld( GetParticleSystemIndex( $"xo_spark_bolt" ), boom.GetOrigin(), <0,0,0> )
		boom.Die( boom, boom, { damageSourceId = eDamageSourceId.damagedef_suicide } ); s_custom.potatoEnt = null
	}
}

bool function ClientCommand_FunMix( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.modMixAuto = ( args.len() > 0 ) ? ( args[0] != "0" ) : !s_custom.modMixAuto
	Message( player, "FUN MIX / STACK", s_custom.modMixAuto ? "ON (Mods stack together!)" : "OFF (Each event replaces prev)", 3 )
	return true
}

bool function ClientCommand_AutoEvents( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.autoEventsEnabled = ( args.len() > 0 ) ? ( args[0] != "0" ) : !s_custom.autoEventsEnabled
	Message( player, "AUTO FUN EVENTS", s_custom.autoEventsEnabled ? "ON (2x 5% per round)" : "OFF", 3 )
	return true
}

bool function ClientCommand_FunStop( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; FS_StopActiveEvent( true ); return true }

bool function ClientCommand_FunAkimbo( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.modAkimbo = true
	FS_StartStackableModifier( "akimbo", FS_ParseEventDuration( args, 60.0 ), "EVENT: AKIMBO", "BOTH LMB & RMB shoot! Infinite ammo! Swap guns in WEAPONS MENU!" )
	return true
}

bool function ClientCommand_FunVamp( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	bool inf = args.contains( "inf" )
	bool dyn = args.contains( "dyn" ) || args.contains( "scale" )
	s_custom.modVamp = true; s_custom.modVampInf = inf; s_custom.modVampDyn = dyn
	string d = inf ? "Damage heals + Infinite Magazine!" : "Damage dealt heals HP & Shield!"
	if( dyn ) d += " Low HP = Faster & Smaller!"
	FS_StartStackableModifier( "vamp", FS_ParseEventDuration( args, 60.0 ), "EVENT: VAMPIRISM", d )
	return true
}

bool function ClientCommand_FunLG( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; FS_StartTimedEvent( "lg", FS_ParseEventDuration( args, 60.0 ), args.contains("noauto"), "EVENT: LIGHTNING GUN", "Laser only!" ); return true }
bool function ClientCommand_FunKraber( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; FS_StartTimedEvent( "kraber", FS_ParseEventDuration( args, 60.0 ), false, "EVENT: KRABER ONLY", "150 Body | Headshot = One-Shot Kill!" ); return true }
bool function ClientCommand_FunMozam( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; FS_StartTimedEvent( "mozam", FS_ParseEventDuration( args, 60.0 ), false, "EVENT: DOUBLE MOZAM", "Mozambique here!" ); return true }
bool function ClientCommand_FunMelee( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; FS_StartTimedEvent( "melee", FS_ParseEventDuration( args, 60.0 ), false, "EVENT: MELEE ONLY", "Swords & Hammers!" ); return true }

bool function ClientCommand_FunSpeed( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	int lvl = 5
	foreach( string a in args ) { try { float v = a.tofloat(); if( v >= 1.0 && v <= 10.0 ) lvl = v.tointeger() } catch( e ) {} }
	s_custom.modSpeed = true
	s_custom.modSpeedLevel = clamp( lvl, 1, 10 ).tointeger()
	try { SetConVarFloat( "sv_maxvelocity", 100000.0 ) } catch( eV ) {}
	FS_StartStackableModifier( "speed", FS_ParseEventDuration( args, 60.0 ), format( "EVENT: SPEED LV.%d", s_custom.modSpeedLevel ), format( "Uncapped speed + accel (%.2fx)!", 1.2 + float( s_custom.modSpeedLevel ) * 0.35 ) )
	return true
}

bool function ClientCommand_FunSmall( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	const array<float> SMALL_SCALES = [ 0.85, 0.85, 0.75, 0.65, 0.58, 0.50, 0.42, 0.35, 0.28, 0.21, 0.15 ]
	int lvl = 5
	foreach( string a in args ) { try { float v = a.tofloat(); if( v >= 1.0 && v <= 10.0 ) lvl = v.tointeger() } catch( e ) {} }
	int clampedLvl = clamp( lvl, 1, 10 ).tointeger()
	s_custom.modScaleMode = -1; s_custom.modScaleVal = SMALL_SCALES[ clampedLvl ]
	FS_StartStackableModifier( "scale", FS_ParseEventDuration( args, 60.0 ), format( "EVENT: TINY LEGENDS LV.%d", clampedLvl ), format( "Scale %.2fx!", s_custom.modScaleVal ) )
	return true
}

bool function ClientCommand_FunBig( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	int lvl = 5
	foreach( string a in args ) { try { float v = a.tofloat(); if( v >= 1.0 && v <= 10.0 ) lvl = v.tointeger() } catch( e ) {} }
	int clampedLvl = clamp( lvl, 1, 10 ).tointeger()
	s_custom.modScaleMode = 1; s_custom.modScaleVal = 1.1 + float( clampedLvl ) * 0.30
	FS_StartStackableModifier( "scale", FS_ParseEventDuration( args, 60.0 ), format( "EVENT: GIANT LEGENDS LV.%d", clampedLvl ), format( "Scale %.2fx!", s_custom.modScaleVal ) )
	return true
}

bool function ClientCommand_FunPinball( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.modPinball = true
	FS_StartStackableModifier( "pinball", FS_ParseEventDuration( args, 60.0 ), "EVENT: PINBALL BOUNCE", "Hitting walls bounces you at high speed!" )
	return true
}

bool function ClientCommand_FunAntiGrav( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.modAntigravMode = 1
	FS_StartStackableModifier( "antigrav", FS_ParseEventDuration( args, 60.0 ), "EVENT: ANTI-GRAV FLIP", "Press SPACE to flip UP / Heavy DOWN!" )
	return true
}

bool function ClientCommand_FunFlappy( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.modAntigravMode = 2
	FS_StartStackableModifier( "antigrav", FS_ParseEventDuration( args, 60.0 ), "EVENT: FLAPPY BIRD", "Tap SPACE anytime in mid-air to flap higher!" )
	return true
}

bool function ClientCommand_FunDash( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.modDash = true
	FS_StartStackableModifier( "dash", FS_ParseEventDuration( args, 60.0 ), "EVENT: TITANFALL DASH", "Tactical Dash (10s cooldown)!" )
	return true
}

bool function ClientCommand_FunKick( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.modKick = true
	FS_StartStackableModifier( "kick", FS_ParseEventDuration( args, 60.0 ), "EVENT: STRATOSPHERE KICK", "Melee launches enemies across TTV & explodes on wall/player impact!" )
	return true
}

bool function ClientCommand_FunTron( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.modTron = true
	FS_StartStackableModifier( "tron", FS_ParseEventDuration( args, 60.0 ), "EVENT: TRON LASER TRAILS", "30m laser trail behind you slices enemies!" )
	return true
}

bool function ClientCommand_FunPortal( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	FS_StartTimedEvent( "portal", FS_ParseEventDuration( args, 75.0 ), false, "EVENT: PORTAL GUN", "Slot 1 Laser: LMB=Blue/Orange Portal (RMB+LMB=Orange) | Slot 2=SMG!" )
	return true
}

bool function ClientCommand_FunPingPong( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	s_custom.modPingPong = true
	FS_StartPingPongMode( FS_ParseEventDuration( args, 60.0 ) )
	return true
}

bool function ClientCommand_FunChaos( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	FS_StartChaosEvent( FS_ParseEventDuration( args, 60.0 ) )
	return true
}
void function FS_ApplyGravityScaleToPlayer( entity p, float scale )
{
	if( !IsValid( p ) ) return
	float safeScale = clamp( scale, 0.02, 5.0 )
	// [PATCH P17 BEGIN]
	if( FS_PatchOn( 17 ) )
	{
		try {
			p.kv.gravity = 1.0
			FS_SetClassVarSafe( p,  "gravityscale", format( "%.3f", safeScale ) )
		} catch( e ) {}
		return
	}
	// [PATCH P17 END]
	try {
		p.kv.gravity = safeScale
		FS_SetClassVarSafe( p,  "gravityscale", format( "%.3f", safeScale ) )
	} catch( e ) {}
}

bool function ClientCommand_FunLowGrav( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	const array<float> LOW_GRAV_SCALES = [ 0.70, 0.70, 0.58, 0.46, 0.36, 0.28, 0.20, 0.14, 0.08, 0.04, 0.02 ]
	int lvl = 5
	bool useLg = false
	bool useNoAuto = false
	float dur = 60.0
	foreach( string a in args )
	{
		string lo = a.tolower()
		if( lo == "lg" ) { useLg = true; continue }
		if( lo == "noauto" ) { useLg = true; useNoAuto = true; continue }
		try {
			float v = lo.tofloat()
			if( v >= 1.0 && v <= 10.0 && lo.find(".") == -1 ) lvl = v.tointeger()
			else if( v > 10.0 ) dur = clamp( v, 10.0, 600.0 )
		} catch( e ) {}
	}
	s_custom.globalGravityScale = LOW_GRAV_SCALES[ clamp( lvl, 1, 10 ).tointeger() ]
	s_custom.jumpPadLevel = useNoAuto ? 99 : 5
	string desc = format( "Lv.%d (%.2fx) + Instant Grapple!%s", lvl, s_custom.globalGravityScale, useLg ? ( useNoAuto ? " + LG NoAuto!" : " + LG!" ) : "" )
	FS_StartTimedEvent( "lowgrav", dur, useLg, "EVENT: LOW GRAVITY", desc )
	return true
}

bool function ClientCommand_AdminHighGrav( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	int lvl = 5
	float dur = 60.0
	if( args.len() > 0 ) { try { lvl = clamp( args[0].tointeger(), 1, 10 ).tointeger() } catch( e ) {} }
	if( args.len() > 1 ) { try { dur = clamp( args[1].tofloat(), 10.0, 600.0 ) } catch( e2 ) {} }
	s_custom.globalGravityScale = 1.2 + float( lvl ) * 0.23
	FS_StartTimedEvent( "highgrav", dur, false, "EVENT: HIGH GRAVITY", format( "Heavy gravity Lv.%d (%.2fx)!", lvl, s_custom.globalGravityScale ) )
	return true
}
bool function ClientCommand_FunHS( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; s_custom.modHS = true; FS_StartStackableModifier( "hs", FS_ParseEventDuration( args, 60.0 ), "EVENT: HEADSHOTS ONLY", "Body damage = 0, aim for the head!" ); return true }
bool function ClientCommand_FunOneBullet( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; FS_StartTimedEvent( "onebullet", FS_ParseEventDuration( args, 60.0 ), false, "EVENT: ONE IN THE CHAMBER", "1 Bullet = One-Shot! Kill refills +1 bullet." ); return true }
bool function ClientCommand_FunKnockback( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; s_custom.modKnockback = true; FS_StartStackableModifier( "knockback", FS_ParseEventDuration( args, 60.0 ), "EVENT: SUPER KNOCKBACK", "Hits launch enemies across TTV!" ); return true }
bool function ClientCommand_FunDodgeball( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; FS_StartTimedEvent( "dodgeball", FS_ParseEventDuration( args, 60.0 ), false, "EVENT: ARC STAR DODGEBALL", "Infinite Arc Stars, 100 HP, 0 Shield!" ); return true }
bool function ClientCommand_Fun3P( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; s_custom.mod3P = true; FS_StartStackableModifier( "3p", FS_ParseEventDuration( args, 60.0 ), "EVENT: THIRD PERSON", "3rd Person camera active!" ); return true }
bool function ClientCommand_FunRewind( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; s_custom.modRewind = true; FS_StartStackableModifier( "rewind", FS_ParseEventDuration( args, 60.0 ), "EVENT: PHASE REWIND", "Infinite Phase Rewind (No cooldown)!" ); return true }
bool function ClientCommand_FunKillSwap( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; s_custom.modKillSwap = true; FS_StartStackableModifier( "killswap", FS_ParseEventDuration( args, 60.0 ), "EVENT: KILL SWAP", "Killing swaps you to victim's position!" ); return true }

// ============================================================================
// NEW FUN ENGINE: VAMP DYN, TRON, PORTAL, KICK, PINGPONG, CHAOS, ROOF DRONES, AUTO 2x5%
// ============================================================================
void function FS_TickVampDynamicAll()
{
	foreach( entity p in GetPlayerArray_Alive() )
	{
		if( !IsValid( p ) || p.p.isSpectating ) continue
		FS_PlayerState st = FS_GetState( p )
		if( st.adminObs || st.mode == MODE_REST ) continue
		float maxTotal = float( maxint( 100, p.GetMaxHealth() + p.GetShieldHealthMax() ) )
		float curTotal = float( p.GetHealth() + p.GetShieldHealth() )
		float hpFrac = clamp( curTotal / maxTotal, 0.10, 1.0 )
		float spdMult = 1.85 - hpFrac * 1.10
		float scl = 0.35 + hpFrac * 1.15
		p.SetModelScale( scl )
		FS_ApplySpeedClassVars( p, spdMult )
	}
}

void function FS_ClearPlayerTronOnly( FS_PlayerState st )
{
	foreach( entity fx in st.tronFx ) if( IsValid( fx ) ) { try { fx.Destroy() } catch( e ) {} }
	foreach( entity wp in st.tronProps ) if( IsValid( wp ) ) { file.playerSpawnedProps.fastremovebyvalue( wp ); try { wp.Destroy() } catch( e2 ) {} }
	st.tronFx.clear(); st.tronProps.clear(); st.tronNodes.clear(); st.tronTimes.clear()
}

void function FS_ClearPlayerTronAndPortals( FS_PlayerState st )
{
	FS_ClearPlayerTronOnly( st )
	st.hasBluePortal = false; st.hasOrgPortal = false
	st.portalBlueExit = <0,0,0>; st.portalOrgExit = <0,0,0>
	if( IsValid( st.portalBlueFx1 ) ) { try { st.portalBlueFx1.Destroy() } catch( e1 ) {} }; st.portalBlueFx1 = null
	if( IsValid( st.portalBlueFx2 ) ) { try { st.portalBlueFx2.Destroy() } catch( e2 ) {} }; st.portalBlueFx2 = null
	if( IsValid( st.portalOrgFx1 ) )  { try { st.portalOrgFx1.Destroy() }  catch( e3 ) {} }; st.portalOrgFx1 = null
	if( IsValid( st.portalOrgFx2 ) )  { try { st.portalOrgFx2.Destroy() }  catch( e4 ) {} }; st.portalOrgFx2 = null
}

float function FS_DistPointToSegment2D( vector p, vector a, vector b )
{
	float dx = b.x - a.x; float dy = b.y - a.y
	float len2 = dx * dx + dy * dy
	if( len2 < 0.01 ) return Distance2D( p, a )
	float t = clamp( ( ( p.x - a.x ) * dx + ( p.y - a.y ) * dy ) / len2, 0.0, 1.0 )
	vector proj = < a.x + dx * t, a.y + dy * t, 0.0 >
	return Distance2D( p, proj )
}

void function FS_TickPlayerTron( entity p, FS_PlayerState st, float now )
{
	while( st.tronTimes.len() > 0 && ( ( now - st.tronTimes[ 0 ] ) > 2.2 || st.tronNodes.len() > 14 ) )
	{
		st.tronTimes.remove( 0 ); st.tronNodes.remove( 0 )
		if( st.tronFx.len() > 0 ) { entity oldFx = st.tronFx[ 0 ]; st.tronFx.remove( 0 ); if( IsValid( oldFx ) ) oldFx.Destroy() }
		if( st.tronProps.len() > 0 ) { entity oldWp = st.tronProps[ 0 ]; st.tronProps.remove( 0 ); if( IsValid( oldWp ) ) { file.playerSpawnedProps.fastremovebyvalue( oldWp ); oldWp.Destroy() } }
	}
	vector pos = p.GetOrigin() + <0, 0, 28>
	if( st.tronNodes.len() == 0 || Distance( pos, st.tronNodes[ st.tronNodes.len() - 1 ] ) >= 55.0 )
	{
		int pRealm = FS_GetSafeAISpawnRealm( p )
		float wallYaw = p.GetAngles().y + 90.0
		if( st.tronNodes.len() > 0 )
		{
			vector segDir = pos - st.tronNodes[ st.tronNodes.len() - 1 ]
			if( Length( segDir ) > 1.0 ) wallYaw = VectorToAngles( segDir ).y + 90.0
		}
		st.tronNodes.append( pos ); st.tronTimes.append( now )

		entity wallEnt = null
		try {
			wallEnt = CreatePropDynamicLightweight( $"mdl/fx/medic_shield_wall.rmdl", pos - <0, 0, 28>, <0, wallYaw, 0>, 0, 25000 )
			wallEnt.NotSolid()
			wallEnt.SetModelScale( 0.6 )
			wallEnt.RemoveFromAllRealms()
			wallEnt.AddToRealm( pRealm )
			try {
				Highlight_SetNeutralHighlight( wallEnt, "survival_item_common" )
				wallEnt.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 0, FS_GetFunPlayerColor( p ) )
				wallEnt.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 1, <1.0, 0, 0> )
			} catch( eTrH ) {}
			file.playerSpawnedProps.append( wallEnt )
		} catch( eWall ) {}
		st.tronProps.append( wallEnt )

		entity fxEnt = null
		try {
			fxEnt = StartParticleEffectInWorld_ReturnEntity( GetParticleSystemIndex( $"P_grenade_thermite_trail" ), pos, <0, wallYaw, 0> )
			if( IsValid( fxEnt ) )
			{
				fxEnt.RemoveFromAllRealms()
				fxEnt.AddToRealm( pRealm )
			}
		} catch( eFx ) {}
		st.tronFx.append( fxEnt )
	}
	if( st.tronNodes.len() >= 2 )
	{
		foreach( entity enemy in GetPlayerArray_Alive() )
		{
			if( !IsValid( enemy ) || enemy == p || !enemy.DoesShareRealms( p ) ) continue
			if( FS_IsPlayerProtectedAdmin( enemy ) || FS_IsPlayerInRest( enemy ) ) continue
			if( !IsEnemyTeam( p.GetTeam(), enemy.GetTeam() ) ) continue
			vector ep = enemy.GetOrigin() + <0, 0, 28>
			for( int k = 0; k < st.tronNodes.len() - 1; k++ )
			{
				vector a = st.tronNodes[ k ]; vector b = st.tronNodes[ k + 1 ]
				if( fabs( ep.z - ( a.z + b.z ) * 0.5 ) > 70.0 ) continue
				if( FS_DistPointToSegment2D( ep, a, b ) <= 42.0 )
				{
					StartParticleEffectInWorld( GetParticleSystemIndex( $"xo_spark_bolt" ), enemy.GetOrigin() + <0,0,32>, <0,0,0> )
					enemy.TakeDamage( 999, p, p, { scriptType = DF_INSTANT, damageSourceId = eDamageSourceId.mp_weapon_lightninggun } )
					break
				}
			}
		}
	}
}

vector ornull function FS_FindSafePortalExit( entity p, vector hitPos, vector surfNorm )
{
	vector n = Normalize( surfNorm )
	array<vector> cands = []
	if( n.z < -0.5 )
	{
		cands.append( hitPos + n * 88.0 )
		cands.append( hitPos + n * 96.0 )
		cands.append( hitPos + <0, 0, -84.0> )
		cands.append( hitPos + <0, 0, -96.0> )
	}
	else if( n.z > 0.7 )
	{
		cands.append( hitPos + n * 12.0 )
		cands.append( hitPos + <0, 0, 24.0> )
		cands.append( hitPos + <0, 0, 48.0> )
	}
	else
	{
		cands.append( hitPos + n * 48.0 )
		cands.append( hitPos + n * 64.0 )
		cands.append( hitPos + n * 80.0 )
		cands.append( hitPos + n * 56.0 + <0, 0, 24.0> )
		cands.append( hitPos + n * 56.0 + <0, 0, -36.0> )
		cands.append( hitPos + n * 72.0 + <0, 0, -56.0> )
	}
	foreach( vector c in cands )
	{
		if( PlayerCanTeleportHere( p, c ) ) return c
	}
	return null
}

void function FS_PortalHandleShot( entity player, FS_PlayerState st, vector attackOrigin, vector attackDir )
{
	array<entity> pIgnore = clone GetPlayerArray()
	pIgnore.extend( GetNPCArray() )
	TraceResults tr = TraceLine( attackOrigin, attackOrigin + Normalize( attackDir ) * 5000.0, pIgnore, TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
	if( tr.fraction >= 1.0 ) return

	vector ornull safeExit = FS_FindSafePortalExit( player, tr.endPos, tr.surfaceNormal )
	if( safeExit == null )
	{
		Message( player, "PORTAL BLOCKED", "Spot too tight - aim at open wall/floor/ceiling!", 2.0 )
		return
	}
	vector validExit = expect vector( safeExit )

	bool isOrange = player.IsInputCommandHeld( IN_ZOOM ) ? true : ( st.portalNextIsOrange == 1 )
	st.portalNextIsOrange = isOrange ? 0 : 1

	int pRealm = FS_GetSafeAISpawnRealm( player )
	vector pos = tr.endPos + tr.surfaceNormal * 18.0
	vector ang = AnglesOnSurface( tr.surfaceNormal, AnglesToForward( player.EyeAngles() ) )
	int idx1 = GetParticleSystemIndex( $"P_ar_ping_ground_CP" )
	int idx2 = GetParticleSystemIndex( $"P_phasegate_portal" )
	entity fx1 = null; entity fx2 = null
	try {
		fx1 = StartParticleEffectInWorld_ReturnEntity( idx1, pos, ang )
		if( IsValid( fx1 ) )
		{
			fx1.RemoveFromAllRealms(); fx1.AddToRealm( pRealm )
			EffectSetControlPointVector( fx1, 1, isOrange ? <255, 130, 20> : <25, 110, 255> )
		}
		fx2 = StartParticleEffectInWorld_ReturnEntity( idx2, pos, ang )
		if( IsValid( fx2 ) ) { fx2.RemoveFromAllRealms(); fx2.AddToRealm( pRealm ) }
	} catch( e ) {}

	if( isOrange )
	{
		if( IsValid( st.portalOrgFx1 ) ) st.portalOrgFx1.Destroy()
		if( IsValid( st.portalOrgFx2 ) ) st.portalOrgFx2.Destroy()
		st.hasOrgPortal = true; st.portalOrgPos = pos; st.portalOrgNorm = tr.surfaceNormal; st.portalOrgExit = validExit; st.portalOrgFx1 = fx1; st.portalOrgFx2 = fx2
	}
	else
	{
		if( IsValid( st.portalBlueFx1 ) ) st.portalBlueFx1.Destroy()
		if( IsValid( st.portalBlueFx2 ) ) st.portalBlueFx2.Destroy()
		st.hasBluePortal = true; st.portalBluePos = pos; st.portalBlueNorm = tr.surfaceNormal; st.portalBlueExit = validExit; st.portalBlueFx1 = fx1; st.portalBlueFx2 = fx2
	}
	EmitSoundOnEntityOnlyToPlayer( player, player, "PhaseGate_Enter_1p" )
}

void function FS_TickPlayerPortals( entity p, FS_PlayerState pst, float now )
{
	if( now - pst.lastPortalTpTime < 0.85 ) return
	foreach( string uid, FS_PlayerState ownerSt in s_custom.playersByUID )
	{
		if( !IsValid( ownerSt.player ) || !ownerSt.hasBluePortal || !ownerSt.hasOrgPortal ) continue
		if( !ownerSt.player.DoesShareRealms( p ) ) continue
		vector dstPos = <0,0,0>; vector dstNorm = <0,0,1>; vector storedExit = <0,0,0>; bool matched = false
		if( Distance( p.GetWorldSpaceCenter(), ownerSt.portalBluePos ) <= 62.0 )
		{
			dstPos = ownerSt.portalOrgPos; dstNorm = ownerSt.portalOrgNorm; storedExit = ownerSt.portalOrgExit; matched = true
		}
		else if( Distance( p.GetWorldSpaceCenter(), ownerSt.portalOrgPos ) <= 62.0 )
		{
			dstPos = ownerSt.portalBluePos; dstNorm = ownerSt.portalBlueNorm; storedExit = ownerSt.portalBlueExit; matched = true
		}
		if( matched )
		{
			vector ornull safeOut = FS_FindSafePortalExit( p, dstPos - dstNorm * 18.0, dstNorm )
			vector outPos = storedExit
			if( safeOut != null ) outPos = expect vector( safeOut )
			else if( !PlayerCanTeleportHere( p, outPos ) )
			{
				Message( p, "PORTAL EXIT BLOCKED", "Cannot safely exit into target spot!", 2.0 )
				return
			}

			pst.lastPortalTpTime = now
			float spd = max( 340.0, min( Length( p.GetVelocity() ) * 1.05, 1300.0 ) )
			p.SetOrigin( outPos )
			PutEntityInSafeSpot( p, null, null, outPos, p.GetOrigin() )
			vector outVel = Normalize( dstNorm + <0, 0, 0.25> ) * spd
			if( dstNorm.z > 0.7 ) outVel = < p.GetVelocity().x, p.GetVelocity().y, max( spd, 340.0 ) >
			p.SetVelocity( outVel )
			EmitSoundOnEntityOnlyToPlayer( p, p, "PhaseGate_Exit_1p" )
			return
		}
	}
}

void function FS_LaunchStratosphereKick( entity attacker, entity victim )
{
	if( !IsValid( attacker ) || !IsValid( victim ) || !IsAlive( victim ) ) return
	vector dir = Normalize( < AnglesToForward( attacker.EyeAngles() ).x, AnglesToForward( attacker.EyeAngles() ).y, 0.0 > )
	victim.SetVelocity( dir * 1350.0 + <0, 0, 780.0> )
	EmitSoundOnEntityOnlyToPlayer( attacker, attacker, "flesh_bulletimpact_downedshot_1p_vs_3p" )
	entity fx = null
	try { fx = StartParticleEffectOnEntity_ReturnEntity( victim, GetParticleSystemIndex( $"P_impact_shieldbreaker_sparks" ), FX_PATTACH_ABSORIGIN_FOLLOW, -1 ) } catch( e ) {}
	wait 0.12
	float endT = Time() + 1.8
	while( IsValid( victim ) && IsAlive( victim ) && Time() < endT && s_custom.modKick )
	{
		vector v = victim.GetVelocity()
		vector c = victim.GetWorldSpaceCenter()
		bool hit = false
		if( Length( v ) > 80.0 )
		{
			TraceResults tr = TraceLine( c, c + Normalize( v ) * 44.0, [ victim ], TRACE_MASK_SOLID, TRACE_COLLISION_GROUP_NONE )
			if( tr.fraction < 1.0 ) hit = true
		}
		// [PATCH P10 BEGIN]
		entity safeAtt = ( !FS_PatchOn( 10 ) || IsValid( attacker ) ) ? attacker : victim
		// [PATCH P10 END]
		if( !hit )
		{
			foreach( entity other in GetPlayerArray_Alive() )
			{
				if( !IsValid( other ) || other == victim || other == attacker || !other.DoesShareRealms( victim ) ) continue
				if( FS_IsPlayerProtectedAdmin( other ) || FS_IsPlayerInRest( other ) ) continue
				if( Distance( c, other.GetWorldSpaceCenter() ) <= 72.0 )
				{
					// [PATCH P10 BEGIN]
					other.TakeDamage( 999, safeAtt, safeAtt, { scriptType = DF_EXPLOSION, damageSourceId = eDamageSourceId.melee_pilot_emptyhanded } )
					// [PATCH P10 END]
					hit = true
				}
			}
		}
		if( hit )
		{
			StartParticleEffectInWorld( GetParticleSystemIndex( $"xo_spark_bolt" ), c, <0,0,0> )
			// [PATCH P10 BEGIN]
			if( FS_PatchOn( 10 ) )
			{
				foreach( entity sp in GetPlayerArray() )
					if( IsValid( sp ) && sp.DoesShareRealms( victim ) )
						EmitSoundAtPositionOnlyToPlayer( TEAM_ANY, c, sp, "explo_proximityemp_impact_3p" )
			}
			else
			{
				EmitSoundAtPosition( TEAM_ANY, c, "explo_proximityemp_impact_3p" )
			}
			if( IsAlive( victim ) ) victim.TakeDamage( 999, safeAtt, safeAtt, { scriptType = DF_EXPLOSION, damageSourceId = eDamageSourceId.melee_pilot_emptyhanded } )
			// [PATCH P10 END]
			break
		}
		WaitFrame()
	}
	if( IsValid( fx ) ) fx.Destroy()
}

void function FS_ClearPingPongBalls()
{
	foreach( entity b in s_custom.pingPongBalls ) if( IsValid( b ) ) { file.playerSpawnedProps.fastremovebyvalue( b ); b.Destroy() }
	s_custom.pingPongBalls.clear(); s_custom.pingPongOwner.clear(); s_custom.pingPongOwnerGrace.clear(); s_custom.pingPongVel.clear()
}

void function FS_RedirectPingPongBall( entity ball, entity hitter )
{
	if( !IsValid( ball ) || !IsValid( hitter ) || !hitter.IsPlayer() ) return
	s_custom.pingPongOwner[ ball ] <- hitter
	s_custom.pingPongOwnerGrace[ ball ] <- Time() + 1.0
	vector dir = AnglesToForward( hitter.EyeAngles() )
	vector bPos = ball.GetOrigin()
	entity aimTarget = null; float bestDot = 0.80
	foreach( entity e in GetPlayerArray_Alive() )
	{
		if( !IsValid( e ) || e == hitter || !e.DoesShareRealms( ball ) ) continue
		if( FS_IsPlayerProtectedAdmin( e ) || FS_IsPlayerInRest( e ) ) continue
		vector toE = Normalize( e.GetWorldSpaceCenter() - bPos )
		float dp = DotProduct( toE, dir )
		if( dp > bestDot ) { bestDot = dp; aimTarget = e }
	}
	if( IsValid( aimTarget ) ) dir = Normalize( aimTarget.GetWorldSpaceCenter() - bPos )
	float curSpd = ( ball in s_custom.pingPongVel ) ? Length( s_custom.pingPongVel[ ball ] ) : 850.0
	float nextSpd = min( 1750.0, max( 950.0, curSpd + 220.0 ) )
	s_custom.pingPongVel[ ball ] <- dir * nextSpd
	EmitSoundAtPosition( TEAM_ANY, bPos, "Pilot_PhaseShift_Activate_3P" )
}

void function FS_PingPongCheckPlayerHit( entity shooter, vector attackOrigin, vector attackDir )
{
	vector eyePos = shooter.EyePosition()
	vector dir = AnglesToForward( shooter.EyeAngles() )
	foreach( entity b in s_custom.pingPongBalls )
	{
		if( !IsValid( b ) || !b.DoesShareRealms( shooter ) ) continue
		vector toB = b.GetOrigin() - eyePos
		float along = DotProduct( toB, dir )
		if( along > 0.0 && along < 4500.0 && Distance( eyePos + dir * along, b.GetOrigin() ) <= 95.0 )
			FS_RedirectPingPongBall( b, shooter )
	}
}

void function FS_StartPingPongMode( float duration )
{
	FS_ClearPingPongBalls()
	vector center = FS_GetZoneCenter() + <0, 0, 140>
	foreach( int r in s_custom.activeCombatRealms )
	{
		entity ball = CreateEntity( "prop_dynamic" )
		ball.SetValueForModelKey( $"mdl/fx/plasma_sphere_01.rmdl" )
		ball.kv.solid = 0; ball.kv.fadedist = 35000; ball.kv.rendercolor = "255 60 30"
		ball.SetOrigin( center ); ball.SetAngles( <0,0,0> )
		DispatchSpawn( ball )
		ball.NotSolid()
		ball.SetOrigin( center ); ball.SetAngles( <0,0,0> )
		ball.SetModelScale( 2.4 )
		ball.RemoveFromAllRealms(); ball.AddToRealm( r )
		try {
			Highlight_SetNeutralHighlight( ball, "survival_item_common" )
			ball.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 0, <4.0, 0.3, 0.1> )
			ball.Highlight_SetParam( HIGHLIGHT_CONTEXT_NEUTRAL, 1, <1.0, 0, 0> )
		} catch( eH ) {}
		try {
			entity fxB = StartParticleEffectOnEntity_ReturnEntity( ball, GetParticleSystemIndex( $"P_impact_shieldbreaker_sparks" ), FX_PATTACH_ABSORIGIN_FOLLOW, -1 )
			if( IsValid( fxB ) ) { fxB.RemoveFromAllRealms(); fxB.AddToRealm( r ); file.playerSpawnedProps.append( fxB ) }
		} catch( eF ) {}
		s_custom.pingPongBalls.append( ball )
		s_custom.pingPongVel[ ball ] <- Normalize( < RandomFloatRange(-1,1), RandomFloatRange(-1,1), 0.35 > ) * 850.0
		file.playerSpawnedProps.append( ball )
	}
	FS_StartStackableModifier( "pingpong", duration, "EVENT: DEADLY PING-PONG", "Shoot or melee the giant plasma sphere to curve it into enemies!" )

	thread function() : () {
		svGlobal.levelEnt.EndSignal( "FS_StopFunEvent" )
		float prevT = Time()
		while( s_custom.modPingPong && s_custom.pingPongBalls.len() > 0 )
		{
			float now = Time(); float dt = min( 0.06, max( 0.01, now - prevT ) ); prevT = now
			vector arenaC = FS_GetZoneCenter() + <0, 0, 140>
			float zMin = arenaC.z - 420.0
			float zMax = arenaC.z + 750.0
			foreach( entity ball in s_custom.pingPongBalls )
			{
				if( !IsValid( ball ) ) continue
				vector vel = ( ball in s_custom.pingPongVel ) ? s_custom.pingPongVel[ ball ] : <600, 400, 100>
				vector pos = ball.GetOrigin()
				vector nextPos = pos + vel * dt
				if( Length( vel ) > 1.0 )
				{
					TraceResults tr = TraceLine( pos, nextPos + Normalize( vel ) * 55.0, [ ball ], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
					if( tr.fraction < 1.0 )
					{
						vel = vel - tr.surfaceNormal * ( 2.0 * DotProduct( vel, tr.surfaceNormal ) )
						if( fabs( tr.surfaceNormal.z ) > 0.7 && vel.z < 120.0 ) vel = < vel.x, vel.y, 260.0 >
						nextPos = pos + tr.surfaceNormal * 12.0
					}
				}
				if( nextPos.z < zMin ) { nextPos = < nextPos.x, nextPos.y, zMin >; vel = < vel.x, vel.y, fabs( vel.z ) > }
				else if( nextPos.z > zMax ) { nextPos = < nextPos.x, nextPos.y, zMax >; vel = < vel.x, vel.y, -fabs( vel.z ) > }
				if( Distance2D( nextPos, arenaC ) > 1550.0 )
				{
					vector toCenter2D = Normalize( < arenaC.x - nextPos.x, arenaC.y - nextPos.y, 0.0 > )
					nextPos = < arenaC.x - toCenter2D.x * 1480.0, arenaC.y - toCenter2D.y * 1480.0, nextPos.z >
					vel = Normalize( toCenter2D + <0.0, 0.0, 0.15> ) * max( 650.0, Length( vel ) )
				}

				ball.SetOrigin( nextPos )
				ball.SetAngles( ball.GetAngles() + < 2.0, 4.0, 1.0 > )
				s_custom.pingPongVel[ ball ] <- vel

				entity own = ( ball in s_custom.pingPongOwner ) ? s_custom.pingPongOwner[ ball ] : null
				float grace = ( ball in s_custom.pingPongOwnerGrace ) ? s_custom.pingPongOwnerGrace[ ball ] : 0.0
				foreach( entity p in GetPlayerArray_Alive() )
				{
					if( !IsValid( p ) || !p.DoesShareRealms( ball ) || FS_IsPlayerProtectedAdmin( p ) || FS_IsPlayerInRest( p ) ) continue
					float dBall = Distance( p.GetWorldSpaceCenter(), nextPos )
					if( p.IsInputCommandHeld( IN_MELEE ) && dBall <= 155.0 && ( p != own || now >= grace ) )
					{
						FS_RedirectPingPongBall( ball, p )
						break
					}
					if( p == own && now < grace ) continue
					if( dBall <= 78.0 )
					{
						StartParticleEffectInWorld( GetParticleSystemIndex( $"xo_spark_bolt" ), nextPos, <0,0,0> )
						EmitSoundAtPosition( TEAM_ANY, nextPos, "Explo_ThermiteGrenade_Impact_3P" )
						entity att = IsValid( own ) ? own : p
						p.TakeDamage( 999, att, ball, { scriptType = DF_EXPLOSION, damageSourceId = eDamageSourceId.damagedef_suicide } )
						s_custom.pingPongVel[ ball ] = Normalize( vel ) * 850.0
						break
					}
				}
			}
			WaitFrame()
		}
	}()
}

void function FS_StartChaosEvent( float duration )
{
	if( s_custom.endRoundSpidersActive ) return
	if( s_custom.labActive != 0 ) FS_LabCloseAll()
	FS_StopActiveEvent( false )
	s_custom.activeEvent = "chaos"
	s_custom.eventEndTime = Time() + duration + 5.0
	s_custom.funFreezeActive = true
	s_custom.chaosSavedStates.clear()
	s_custom.chaosTempTeams.clear()

	array<entity> participants = []
	foreach( entity p in GetPlayerArray() )
	{
		if( !IsValid( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		// [PATCH P15 BEGIN]
		if( st.adminObs || st.idleHidden || st.mode == MODE_SHADOWBAN ) continue
		if( FS_PatchOn( 15 ) && ( st.mode == MODE_REST || st.adminGod || st.adminInvis || st.adminNoclip || st.adminRealmExcluded || p.p.isSpectating ) ) continue
		// [PATCH P15 END]
		table snap = {
			mode = st.mode,
			realm = st.combatRealm,
			pos = p.GetOrigin(),
			ang = p.GetAngles()
		}
		s_custom.chaosSavedStates[ st.uid ] <- snap
		if( st.mode == MODE_DUEL ) FS_Duel_HandlePlayerLeave( p, false )
		if( st.mode == MODE_TDM ) FS_TDM_HandlePlayerLeave( p, false )
		st.mode = MODE_DM; st.combatRealm = 1
		FS_DetachObserversOfTarget( p, true )
		FS_SetRealmForPlayer( p, 1 )
		participants.append( p )
	}
	if( participants.len() < 2 ) { s_custom.activeEvent = ""; s_custom.funFreezeActive = false; return }
	FS_EnsureRealmDoors( 1 )

	int N = participants.len()
	int teamCount = ( N <= 11 ) ? maxint( 2, N / 2 ) : clamp( int( ceil( float( N ) / 3.0 ) ), 6, 20 ).tointeger()
	for( int t = 0; t < teamCount; t++ ) s_custom.chaosTempTeams.append( FS_AllocTeamSlot() )
	participants.randomize()

	vector roofProbe = <9625.0, 5790.0, -3560.0>
	TraceResults centerTr = TraceLine( roofProbe + <0, 0, 260>, roofProbe - <0, 0, 350>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
	vector roofCenter = ( centerTr.fraction < 1.0 && centerTr.endPos.z >= -3760.0 ) ? centerTr.endPos : <9625.0, 5790.0, -3694.0>
    float radius = clamp( float( teamCount ) * 16.0, 106.0, 165.0 )
    while( radius > 75.0 )
    {
        bool allOnRoof = true
        for( int k = 0; k < 16; k++ )
        {
            float ta = ( float( k ) / 16.0 ) * 2.0 * PI
            vector tp = roofCenter + < cos( ta ) * radius, sin( ta ) * radius, 0.0 >
            TraceResults ttr = TraceLine( tp + <0, 0, 200>, tp - <0, 0, 250>, [], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
            if( ttr.fraction >= 1.0 || ttr.endPos.z < -3760.0 || fabs( ttr.endPos.z - roofCenter.z ) > 40.0 )
            {
                allOnRoof = false
                break
            }
        }
        if( allOnRoof ) break
        radius -= 10.0
    }
    int maxPerTeam = int( ceil( float( N ) / float( teamCount ) ) )
    for( int i = 0; i < N; i++ )
    {
        entity p = participants[ i ]
        if( !IsValid( p ) ) continue
        int teamIdx = i % teamCount
        int slotInTeam = i / teamCount
        SetTeam( p, s_custom.chaosTempTeams[ teamIdx ] )
        if( !IsAlive( p ) ) _HandleRespawn( p )
        if( !IsAlive( p ) ) continue

        float ang = ( float( teamIdx * maxPerTeam + slotInTeam ) / float( maxint( 1, teamCount * maxPerTeam ) ) ) * 2.0 * PI
        array<entity> ignEntsC = clone participants
        FS_RoofSpotResult spotC = FS_FindSafeRoofCircleSpot( roofCenter, radius, ang, 18.0, 78.0, ignEntsC )
        vector pos = spotC.pos
        vector lookIn = ( Distance2D( roofCenter, pos ) > 8.0 ) ? < 0, VectorToAngles( roofCenter - pos ).y, 0 > : < 0, 180.0, 0 >
		p.SetVelocity( <0,0,0> ); p.SetOrigin( pos ); p.SetAngles( lookIn )
		PlayerRestoreHP( p, 100, 125 )
		DisablePlayerCollision( p )
		p.MovementDisable(); p.Server_TurnOffhandWeaponsDisabledOn(); p.LockWeaponChange(); p.SetMeleeDisabled()
		// [PATCH P15 BEGIN]
		if( FS_PatchOn( 15 ) )
		{
			foreach( entity w in p.GetMainWeapons() )
			{
				if( !IsValid( w ) ) continue
				try { w.SetNextAttackAllowedTime( Time() + 5.2 ); w.OverrideNextAttackTime( Time() + 5.2 ) } catch( eCw ) {}
			}
		}
		// [PATCH P15 END]
		FS_EventHUD( p, eMsgUI.WAVE, format( "CHAOS TEAMS (%d TEAMS) IN 5s!", teamCount ), "All server united in Realm #1! No bodyblock! Fight!", 5.0 )
	}

	thread function() : ( duration ) {
		svGlobal.levelEnt.EndSignal( "FS_StopFunEvent" )
		wait 5.0
		if( s_custom.activeEvent != "chaos" ) return
		s_custom.funFreezeActive = false
		foreach( entity p in GetPlayerArray() )
		{
			if( !IsValid( p ) || FS_IsPlayerInAdminObs( p ) ) continue
			p.MovementEnable(); p.Server_TurnOffhandWeaponsDisabledOff(); p.UnlockWeaponChange()
			try { p.ClearMeleeDisabled() } catch( eM ) {}
			// [PATCH P15 BEGIN]
			if( FS_PatchOn( 15 ) )
			{
				foreach( entity w in p.GetMainWeapons() )
				{
					if( !IsValid( w ) ) continue
					try { w.SetNextAttackAllowedTime( Time() ); w.OverrideNextAttackTime( Time() ) } catch( eCw2 ) {}
					if( w.UsesClipsForAmmo() ) w.SetWeaponPrimaryClipCount( w.GetWeaponPrimaryClipCountMax() )
				}
			}
			// [PATCH P15 END]
			Message( p, "CHAOS LIVE!", "Eliminate all enemy teams!", 3.0 )
		}
		wait duration
		if( s_custom.activeEvent == "chaos" ) FS_StopActiveEvent( true, false )
	}()
}

void function FS_Chaos_CheckEnd()
{
	if( s_custom.activeEvent != "chaos" || s_custom.funFreezeActive ) return
	table<int, bool> aliveTeams = {}
	foreach( entity p in GetPlayerArray_Alive() )
	{
		if( !IsValid( p ) || p.p.isSpectating || FS_IsPlayerInAdminObs( p ) ) continue
		// [PATCH P10 BEGIN]
		if( FS_PatchOn( 10 ) && ( FS_IsPlayerExcludedFromRealms( p ) || FS_IsPlayerInRest( p ) || FS_GetState( p ).mode == MODE_SHADOWBAN ) ) continue
		// [PATCH P10 END]
		aliveTeams[ p.GetTeam() ] <- true
	}
	if( aliveTeams.len() <= 1 )
	{
		foreach( entity p in GetPlayerArray() )
			if( IsValid( p ) ) Message( p, "CHAOS FINISHED!", "Last team standing!", 4 )
		thread function() : () {
			wait 2.5
			if( s_custom.activeEvent == "chaos" ) FS_StopActiveEvent( true, false )
		}()
	}
}

void function FS_EndChaosEvent( bool notifyPlayers )
{
	foreach( int t in s_custom.chaosTempTeams ) FS_FreeTeamSlot( t )
	s_custom.chaosTempTeams.clear()
	foreach( string uid, table snap in s_custom.chaosSavedStates )
	{
		entity p = GetPlayerEntityByUID( uid )
		if( !IsValid( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		int savedM = expect int( snap[ "mode" ] )
		int savedR = expect int( snap[ "realm" ] )
		SetTeam( p, st.soloTeam )
		FS_DetachObserversOfTarget( p, true )
		if( savedM == MODE_REST )
		{
			st.mode = MODE_REST
			FS_SetRealmForPlayer( p, REALM_REST ); FS_SetPlayerContentsPeaceful( p, true )
		}
		else
		{
			st.mode = MODE_DM; st.combatRealm = savedR; st.desiredCombatRealm = savedR
			FS_SetRealmForPlayer( p, savedR ); FS_SetPlayerContentsPeaceful( p, false )
		}
		if( IsAlive( p ) )
		{
			p.SetVelocity( <0,0,0> )
			p.SetOrigin( expect vector( snap[ "pos" ] ) )
			p.SetAngles( expect vector( snap[ "ang" ] ) )
		}
	}
	s_custom.chaosSavedStates.clear()
}

void function FS_TickRooftopDrones( float now )
{
	if( file.tdmState != eTDMState.IN_PROGRESS || g_fCurrentRoundEndTime <= now ) return
	if( s_custom.activeArena != "ttv" || FS_HasAnyActiveFun() || s_custom.zip1v1Active ) return
	for( int i = s_custom.rooftopDrones.len() - 1; i >= 0; i-- )
		if( !IsValid( s_custom.rooftopDrones[ i ] ) || !IsAlive( s_custom.rooftopDrones[ i ] ) ) s_custom.rooftopDrones.remove( i )
	if( now < s_custom.nextRoofDroneCheck ) return
	s_custom.nextRoofDroneCheck = now + 8.0
	s_custom.roofFightScore *= 0.90
	s_custom.totalFightScore *= 0.90
	if( s_custom.totalFightScore < 4.0 ) return

	float ratio = s_custom.roofFightScore / max( 1.0, s_custom.totalFightScore )
	if( ratio >= 0.55 && s_custom.rooftopDrones.len() < 5 && GetNPCArray().len() < FS_GetDynamicAICap() )
	{
		vector pos = < 9780.0 + RandomFloatRange( -450.0, 450.0 ), 5400.0 + RandomFloatRange( -450.0, 450.0 ), -3050.0 + RandomFloatRange( 0.0, 220.0 ) >
		entity dr = CoinFlip() ? CreatePlasmaDrone( 99, pos, <0,0,0> ) : CreateGenericDrone( 99, pos, <0,0,0> )
		DispatchSpawn( dr )
		dr.GiveWeapon( CoinFlip() ? "mp_weapon_droneplasma" : "mp_weapon_dronerocket", WEAPON_INVENTORY_SLOT_ANY )
		dr.RemoveFromAllRealms(); dr.AddToRealm( 1 )
		FS_HookNPCForEvents( dr )
		s_custom.rooftopDrones.append( dr ); s_custom.swarmEntities.append( dr ); file.playerSpawnedProps.append( dr )
		if( s_custom.rooftopDrones.len() == 1 )
		{
			foreach( entity p in GetPlayerArray_Alive() )
				if( IsValid( p ) && p.IsInRealm( 1 ) ) Message( p, "ROOFTOP DRONES!", "Heavy roof fighting detected - Drones deployed!", 4 )
		}
	}
	else if( ratio < 0.35 && s_custom.rooftopDrones.len() > 0 )
	{
		entity d = s_custom.rooftopDrones.pop()
		if( IsValid( d ) ) { s_custom.swarmEntities.fastremovebyvalue( d ); file.playerSpawnedProps.fastremovebyvalue( d ); d.Destroy() }
	}
}

bool function FS_SiegeEligible( entity p )
{
	if( !IsValid( p ) ) return false
	FS_PlayerState st = FS_GetState( p )
	return st.mode != MODE_SHADOWBAN && !st.adminObs && !st.adminGod && !st.adminInvis && !st.adminNoclip && !st.adminRealmExcluded
}

void function FS_StartSiege()
{
	FS_SpiderLabStop( "Начало осады" )
	FS_LabCloseAll()
	array<entity> roster = []
	foreach( entity p in GetPlayerArray() )
		if( FS_SiegeEligible( p ) ) roster.append( p )
	if( roster.len() == 0 ) return
	FS_StopActiveEvent( false )
	s_custom.conTakeoverActive = false
	if( s_custom.activeArena != "ttv" ) FS_SwitchArena( null, "ttv" )
	FS_ClearSwarm()
	array<FS_TdmMatch> activeTdms = []
	foreach( int mid, FS_TdmMatch m in s_custom.activeTdmMatches ) activeTdms.append( m )
	foreach( FS_TdmMatch m in activeTdms ) FS_TDM_EndMatch( m, "SIEGE" )
	array<entity> duelPlayers = []
	foreach( int did, FS_DuelMatch d in s_custom.activeDuels )
	{
		entity pA = GetPlayerEntityByUID( d.uidA )
		if( IsValid( pA ) ) duelPlayers.append( pA )
	}
	foreach( entity dp in duelPlayers ) FS_Duel_HandlePlayerLeave( dp, false )
	s_custom.duelInvites.clear()
	s_custom.autoFillCandidateEnd.clear()
	FS_EnsureRealmDoors( 1, "ttv" )
	s_custom.endRoundSpidersActive = true
	s_custom.siegeStaging = true
	s_custom.siegeStart = Time() + 5.0
	s_custom.siegeReleased = false
	roster.randomize()
	int cols = minint( 11, roster.len() )
	int index = 0
	foreach( entity p in roster )
	{
		if( !IsValid( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		st.notices.clear()
		st.siegeStats = [ p.GetPlayerGameStat( PGS_KILLS ), p.GetPlayerGameStat( PGS_DEATHS ), p.GetPlayerNetInt( "kills" ), p.GetPlayerNetInt( "deaths" ), p.GetPlayerNetInt( "assists" ), p.GetPlayerNetInt( "damage" ), p.GetPlayerGameStat( PGS_ASSISTS ) ]
		st.siegeDamage = p.p.playerDamageDealt
		st.siegeRest = st.mode == MODE_REST
		st.siegeMember = true
		st.siegeOut = false
		st.siegeAid = false
		st.siegeKills = 0
		st.siegeReload = 0.0
		FS_ClearIdleHiddenOnCmd( p )
		if( FS_IsPlayerSpectating( p ) ) FS_ExitSpectateSafe( p, false )
		st.mode = MODE_DM
		st.combatRealm = 1
		FS_SetRealmForPlayer( p, 1 )
		if( !IsAlive( p ) || st.needsCodeRespawn ) _HandleRespawn( p )
		if( !IsAlive( p ) ) { st.siegeOut = true; continue }
		if( p.IsZiplining() || p.IsMountingZipline() ) p.Zipline_Stop()
		try { p.GrappleDetach() } catch( err ) {}
		FS_ForceCombatReadyFor1v1( p )
		FS_SetRealmForPlayer( p, 1 )
		SetTeam( p, st.soloTeam == 99 ? 98 : st.soloTeam )
		DisablePlayerCollision( p )
		FS_SetPlayerContentsPeaceful( p, true )
		p.SetPlayerNetBool( "hasDeathFieldImmunity", true )
		if( p.GetMainWeapons().len() == 0 )
		{
			GiveRandomPrimaryWeaponMetagame( p )
			GiveRandomSecondaryWeaponMetagame( p )
			LoadCustomWeapon( p )
		}
		p.SetShieldHealthMax( 125 )
		PlayerRestoreHP( p, 100, 125 )
		WpnAutoReloadOnKill( p )
		int row = index / cols
		float x = 9625.0 + ( ( index % cols ) - ( cols - 1 ) * 0.5 ) * 74.0 + ( row % 2 ) * 31.0
		float y = 5965.0 - row * 60.0
		FS_RoofSpotResult spot = FS_TryDropHullSpot( <x,y,-3694>, -3694.0, -3740.0, -3620.0, 19.0, 80.0, roster )
		if( !spot.isSafe ) spot = FS_FindSafeRoofCircleSpot( <9625,5790,-3694>, 150.0, index * 2.4, 19.0, 80.0, roster )
		if( !spot.isSafe ) throw "No safe roof position"
		FS_Zip1v1_SnapPosAndCamera( p, spot.pos, <22,90,0> )
		p.DeployWeapon()
		p.FreezeControlsOnServer()
		p.Server_TurnOffhandWeaponsDisabledOn()
		index++
	}
	s_custom.siegeDigit = 0
	s_custom.siegeStart = Time() + 5.0
	g_fCurrentRoundEndTime = s_custom.siegeStart + 30.0
	SetGlobalNetTime( "flowstate_DMRoundEndTime", g_fCurrentRoundEndTime )
	FS_SiegeStart( Time(), s_custom.siegeForce || s_custom.monitorEnabled )
	s_custom.siegeStaging = false
}

void function FS_SiegeWatch( entity player, entity specTarget )
{
	FS_PlayerState st = FS_GetState( player )
	if( player.p.isSpectating || st.specSwitchingRealm ) return
	FS_SetRealmForPlayer( player, 1 )
	FS_PreparePlayerForSpectate( player )
	st.specSessionId++
	int sess = st.specSessionId
	player.p.isSpectating = true
	st.specEnteredAt = Time()
	st.specLastStepAt = Time()
	st.specSwitchingRealm = true
	st.specSwitchStartedAt = Time()
	st.specPendingAction = ""
	st.lastMoveTime = Time()
	st.afkWarned = false
	player.p.lastTimeSpectateUsed = Time()
	FS_AddSpecInputCallbacks( player )
	thread FS_SpectateAttachThread( player, specTarget, sess, false )
	if( st.siegeMember ) LocalMsg( player, "#FS_NULL", "#FS_NULL", eMsgUI.IBMM, 6.0, "SPECTATOR ASSIST", "/aid  |  +100 shields once" )
}

void function FS_SiegeAid( entity viewer )
{
	FS_PlayerState st = FS_GetState( viewer )
	if( !st.siegeMember || !st.siegeOut || st.siegeAid || !viewer.IsObserver() || Time() < s_custom.siegeStart ) return
	entity target = viewer.GetObserverTarget()
	if( !FS_IsValidSpectateTarget( viewer, target ) ) return
	int gain = minint( 100, target.GetShieldHealthMax() - target.GetShieldHealth() )
	if( gain <= 0 ) { FS_TTV_Notice( viewer, "Shields are full. Try again later." ); return }
	st.siegeAid = true
	target.SetShieldHealth( target.GetShieldHealth() + gain )
	FS_TTV_Notice( viewer, format( "[SIEGE] Restored %d shields to %s.", gain, target.GetPlayerName() ) )
	LocalEventMsg( target, "#FS_NULL", format( "+%d shields from %s", gain, viewer.GetPlayerName() ), 2.0 )
}

void function FS_SiegeKill( entity attacker, bool queen )
{
	if( !s_custom.endRoundSpidersActive || Time() >= g_fCurrentRoundEndTime || !IsValid( attacker ) || !attacker.IsPlayer() || !IsAlive( attacker ) ) return
	FS_PlayerState st = FS_GetState( attacker )
	if( !st.siegeMember || st.siegeOut ) return
	st.siegeKills++
	if( !queen ) return
	st.siegeReload = Time() + 5.0
	WpnAutoReloadOnKill( attacker )
	FS_EventHUD( attacker, eMsgUI.QUICK, "QUEEN DOWN", "No reload for 5s", 2.5 )
}

void function FS_TickSiege( float now )
{
	if( s_custom.siegeStaging ) return
	if( now >= g_fCurrentRoundEndTime || file.tdmState != eTDMState.IN_PROGRESS )
	{
		FS_FinishSiege()
		return
	}
	array<entity> alive = []
	array<entity> viewers = []
	foreach( entity p in GetPlayerArray() )
	{
		if( !FS_SiegeEligible( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		if( !st.siegeMember || !IsAlive( p ) ) st.siegeOut = true
		if( st.siegeOut ) viewers.append( p )
		else alive.append( p )
	}
	if( alive.len() == 0 )
	{
		FS_FinishSiege()
		EndRound()
		SetGlobalNetTime( "flowstate_DMRoundEndTime", g_fCurrentRoundEndTime )
		return
	}
	foreach( entity viewer in viewers )
		if( !viewer.p.isSpectating ) FS_SiegeWatch( viewer, alive.getrandom() )
	if( now < s_custom.siegeStart )
	{
		FS_SiegeSurvey()
		FS_SiegeStep( alive, FS_GetDynamicAICap(), now )
		int digit = int( ceil( s_custom.siegeStart - now ) )
		if( digit != s_custom.siegeDigit )
		{
			s_custom.siegeDigit = digit
			foreach( entity defender in alive )
				FS_EventHUD( defender, eMsgUI.QUICK, format( "HOLD FOR %d", digit ), "Swarm incoming", 1.0, "HUD_match_start_timer_tick_1P" )
		}
		return
	}
	if( !s_custom.siegeReleased )
	{
		s_custom.siegeReleased = true
		foreach( entity p in alive )
		{
			p.UnfreezeControlsOnServer()
			p.Server_TurnOffhandWeaponsDisabledOff()
			FS_EventHUD( p, eMsgUI.SWEEP, "SURVIVE FOR 30 SECONDS", "Queen kill: 5s without reloading", 2.5 )
		}
	}
	FS_SiegeStep( alive, FS_GetDynamicAICap(), now )
}

void function FS_FinishSiege()
{
	if( !s_custom.endRoundSpidersActive ) return
	s_custom.endRoundSpidersActive = false
	s_custom.siegeStaging = false
	FS_SiegeStop()
	int best = -1
	string winner = ""
	foreach( entity p in GetPlayerArray() )
	{
		if( !IsValid( p ) ) continue
		FS_PlayerState st = FS_GetState( p )
		if( !st.siegeMember ) { st.siegeOut = false; continue }
		if( !st.siegeOut && IsAlive( p ) && FS_SiegeEligible( p ) && st.siegeKills > best )
		{
			best = st.siegeKills
			winner = p.GetPlayerName()
		}
		st.siegeMember = false
		st.siegeOut = false
		st.siegeReload = 0.0
		if( st.siegeRest )
		{
			st.mode = MODE_REST
			FS_SetRealmForPlayer( p, REALM_REST )
		}
		st.siegeRest = false
		p.UnfreezeControlsOnServer()
		p.Server_TurnOffhandWeaponsDisabledOff()
		p.SetPlayerNetBool( "hasDeathFieldImmunity", st.mode == MODE_REST )
		if( IsAlive( p ) && !p.p.isSpectating && st.mode == MODE_DM )
		{
			EnablePlayerCollision( p )
			FS_SetPlayerContentsPeaceful( p, false )
			SetTeam( p, st.soloTeam )
		}
		array<int> saved = st.siegeStats
		if( saved.len() != 7 ) continue
		p.SetPlayerGameStat( PGS_KILLS, saved[0] )
		p.SetPlayerGameStat( PGS_DEATHS, saved[1] )
		p.SetPlayerNetInt( "kills", saved[2] )
		p.SetPlayerNetInt( "deaths", saved[3] )
		p.SetPlayerNetInt( "assists", saved[4] )
		p.SetPlayerNetInt( "damage", saved[5] )
		p.SetPlayerGameStat( PGS_ASSISTS, saved[6] )
		p.p.playerDamageDealt = st.siegeDamage
		saved.clear()
	}
	s_custom.siegeResult = best < 0 ? "Everyone got eaten. The spiders own the roof." : format( "MVP  |  %s survived with %d spider kills!", winner, best )
}
void function FS_TickAutoRoundEvents( float now )
{
	if( ( s_custom.probeRunning || FS_SpiderLabActive() ) && g_fCurrentRoundEndTime - now > 40.0 ) return
	if( file.tdmState != eTDMState.IN_PROGRESS || now >= g_fCurrentRoundEndTime ) return
	float roundDur = max( 60.0, float( FlowState_RoundTime() ) )
	float remEnd = max( 0.0, g_fCurrentRoundEndTime - now )
	float elapsed = roundDur - remEnd
	float frac = elapsed / roundDur
	if( s_custom.roundActualStartTime <= 0.0 ) s_custom.roundActualStartTime = now - elapsed
	if( s_custom.firstLongEventChoice == 0 ) s_custom.firstLongEventChoice = CoinFlip() ? 1 : 2

	if( s_custom.zipWindowA <= 0.0 )
	{
		s_custom.zipWindowA = roundDur * RandomFloatRange( 0.13, 0.32 )
		s_custom.zipWindowB = roundDur * RandomFloatRange( 0.58, 0.79 )
	}
	if( FS_PatchOn( 21 ) && !s_custom.endRoundSpidersChecked && remEnd <= 35.0 && remEnd > 30.0 )
	{
		s_custom.endRoundSpidersChecked = true
		if( s_custom.siegeForce || CoinFlip() )
		{
			try { FS_StartSiege() }
			catch( err )
			{
				s_custom.checkSiege++
				FS_FinishSiege()
				s_custom.siegeResult = "[SIEGE] Setup canceled."
			}
		}
	}
	if( s_custom.endRoundSpidersActive ) return

    // [PATCH P22, P40, P42 BEGIN]
    if( s_custom.conTakeoverActive && FS_PatchOn( 42 ) && !s_custom.conEndWarned && ( s_custom.conTakeoverEndTime - now ) <= 5.0 && ( s_custom.conTakeoverEndTime - now ) > 0.5 )
    {
        s_custom.conEndWarned = true
        FS_DiagLog( 42, "WARN_END_CON", "5s end warning sent for Construction takeover" )
        foreach( entity wp in GetPlayerArray() )
        {
            if( !IsValid( wp ) ) continue
            FS_EventHUD( wp, eMsgUI.WAVE, "RETURNING TO TTV IN 5s!", "Finish your fight — teleporting back to TTV Building!", 4.5, "HUD_match_start_timer_tick_1P" )
        }
    }

    if( s_custom.pendingLongEvent != "" )
    {
        if( now >= s_custom.pendingLongEventStartAt )
        {
            string launchKind = s_custom.pendingLongEvent
            float launchDur = s_custom.pendingLongEventDur
            int launchWhich = s_custom.pendingLongEventConWhich
            s_custom.pendingLongEvent = ""
            s_custom.pendingLongEventStartAt = 0.0
            if( launchKind == "zip" )
            {
                if( s_custom.autoZipPending )
                {
                    s_custom.autoZipPending = false
                    int eligible = 0
                    foreach( entity ep in GetPlayerArray() )
                        if( FS_Zip1v1_IsEligible( ep ) ) eligible++
                    if( !s_custom.autoZipEnabled || !FS_PatchOn( 22 ) || !FS_PatchOn( 23 ) || eligible < 8 || remEnd < 186.0 ) return
                    FS_StartZip1v1Event( launchDur )
                    if( s_custom.zip1v1Active ) s_custom.zipRuns++
                }
                else FS_StartZip1v1Event( launchDur )
            }
            else if( launchKind == "con1" || launchKind == "con2" )
            {
                s_custom.conTakeoverActive = true
                s_custom.conEndWarned = false
                s_custom.conTakeoverStartTime = now
                s_custom.conTakeoverWhich = launchWhich
                s_custom.conTakeoverEndTime = now + launchDur
                FS_SwitchArena( null, "construction" )
                foreach( entity p in GetPlayerArray() )
                {
                    if( !IsValid( p ) ) continue
                    Message( p, format( "CONSTRUCTION BUILDING ACTIVE (%.1f MIN)!", launchDur / 60.0 ), "All DM realms moved here! Zipfights & floors live — back to TTV after timer.", 5.5 )
                }
            }
        }
        return
    }

    int minConPlayers = FS_PatchOn( 40 ) ? 7 : 1

    if( FS_PatchOn( 22 ) )
    {
        if( s_custom.conTakeoverActive && now >= s_custom.conTakeoverEndTime )
        {
            float actualDur = ( s_custom.conTakeoverStartTime > 0.0 ) ? max( 1.0, now - s_custom.conTakeoverStartTime ) : 360.0
            int whichCon = s_custom.conTakeoverWhich
            s_custom.conTakeoverActive = false
            s_custom.conEndWarned = false
            s_custom.conTakeoverWhich = 0
            s_custom.lastLongEventEndTime = now
            s_custom.lastLongEventDuration = actualDur
            if( whichCon == 1 )
            {
                s_custom.con1EndTime = now
                s_custom.con1Duration = actualDur
            }
            if( s_custom.activeArena == "construction" && s_custom.activeEvent != "jumppad" && s_custom.activeEvent != "chaos" )
            {
                FS_SwitchArena( null, "ttv" )
                foreach( entity p in GetPlayerArray() )
                    if( IsValid( p ) ) { FS_EventHUD( p, eMsgUI.SWEEP, "BACK TO TTV BUILDING!", "Construction event finished — main TTV arena & realms restored!", 5.0 ) }
            }
        }
        else if( !s_custom.conTakeoverActive && !s_custom.zip1v1Active && !FS_HasAnyActiveFun() && !s_custom.funFreezeActive )
        {
            float roundElapsed = ( s_custom.roundActualStartTime > 0.0 ) ? ( now - s_custom.roundActualStartTime ) : elapsed
            int N = GetPlayerArray().len()
            int zipEligibleN = 0
            foreach( entity ep in GetPlayerArray() )
            {
                if( FS_Zip1v1_IsEligible( ep ) ) zipEligibleN++
            }
            float avail = ( g_fCurrentRoundEndTime - 41.0 ) - now
            if( roundElapsed >= 240.0 && N >= 1 && avail >= 180.0 )
            {
                float durCon1 = 360.0 + clamp( float( maxint( 1, N ) - 1 ) / 19.0, 0.0, 1.0 ) * 240.0
                float durCon2 = 300.0 + clamp( float( N - 30 ) / 10.0, 0.0, 1.0 ) * 300.0
                float durZip = 120.0

                float due = s_custom.zipRuns == 0 ? s_custom.zipWindowA : s_custom.zipWindowB
                bool gapZip = roundElapsed >= due && ( s_custom.lastLongEventEndTime <= 0.0 || now - s_custom.lastLongEventEndTime >= 180.0 )
                bool gapCon1 = ( s_custom.lastLongEventEndTime <= 0.0 ) || ( ( now - s_custom.lastLongEventEndTime ) >= ( s_custom.lastLongEventDuration + durCon1 ) )
                bool gapCon2 = ( ( s_custom.lastLongEventEndTime <= 0.0 ) || ( ( now - s_custom.lastLongEventEndTime ) >= ( s_custom.lastLongEventDuration + durCon2 ) ) ) && ( s_custom.con1EndTime > 0.0 && ( now - s_custom.con1EndTime ) >= max( 900.0, s_custom.con1Duration + durCon2 ) )

                bool canZip = s_custom.autoZipEnabled && FS_PatchOn( 23 ) && s_custom.zipRuns < 2 && zipEligibleN >= 8 && gapZip
                bool canCon1 = s_custom.autoConstructionEnabled && !s_custom.con1DoneThisRound && zipEligibleN >= minConPlayers && s_custom.activeArena == "ttv" && gapCon1
                bool canCon2 = s_custom.autoConstructionEnabled && s_custom.con1DoneThisRound && !s_custom.con2DoneThisRound && zipEligibleN >= 30 && s_custom.activeArena == "ttv" && gapCon2
                if( s_custom.autoZipEnabled && FS_PatchOn( 23 ) && s_custom.zipRuns < 2 && zipEligibleN >= 8 )
                {
                    if( roundElapsed + durCon1 + 185.0 >= due ) canCon1 = false
                    if( roundElapsed + durCon2 + 185.0 >= due ) canCon2 = false
                }

                string pickLong = ""
                if( s_custom.firstLongEventChoice == 1 )
                {
                    if( canZip ) pickLong = "zip"
                    else if( canCon1 ) pickLong = "con1"
                    else if( canCon2 ) pickLong = "con2"
                }
                else
                {
                    if( canCon1 ) pickLong = "con1"
                    else if( canZip ) pickLong = "zip"
                    else if( canCon2 ) pickLong = "con2"
                }

                if( pickLong == "zip" )
                {
                    float runDur = min( durZip, avail )
                    if( FS_PatchOn( 42 ) )
                    {
                        s_custom.autoZipPending = true
                        s_custom.pendingLongEvent = "zip"
                        s_custom.pendingLongEventStartAt = now + 5.0
                        s_custom.pendingLongEventDur = runDur
                        FS_DiagLog( 42, "WARN_START_ZIP1V1", format( "5s pre-start warning sent for 1v1zip (dur=%.0fs, eligible=%d, total=%d)", runDur, zipEligibleN, N ) )
                        foreach( entity p in GetPlayerArray() )
                        {
                            if( !IsValid( p ) ) continue
                            if( FS_Zip1v1_IsEligible( p ) || FS_IsOwner( p ) )
                                FS_EventHUD( p, eMsgUI.WAVE, "1v1 ZIP-FIGHT IN 5s!", "Finish your fight — teleporting to 1v1 Zipline Arenas!", 4.5, "ui_ingame_markedfordeath_countdowntoyouaremarked" )
                        }
                    }
                    else
                    {
                        FS_StartZip1v1Event( runDur )
                        if( s_custom.zip1v1Active ) s_custom.zipRuns++
                    }
                }
                else if( pickLong == "con1" || pickLong == "con2" )
                {
                    int which = ( pickLong == "con1" ) ? 1 : 2
                    float planned = ( which == 1 ) ? durCon1 : durCon2
                    float runDur = min( planned, avail )
                    if( which == 1 ) s_custom.con1DoneThisRound = true
                    else s_custom.con2DoneThisRound = true
                    s_custom.conTakeoverDoneThisRound = true
                    if( FS_PatchOn( 42 ) )
                    {
                        s_custom.pendingLongEvent = pickLong
                        s_custom.pendingLongEventStartAt = now + 5.0
                        s_custom.pendingLongEventDur = runDur
                        s_custom.pendingLongEventConWhich = which
                        FS_DiagLog( 42, "WARN_START_CON", format( "5s pre-start warning sent for Construction #%d (dur=%.0fs, eligible=%d)", which, runDur, zipEligibleN ) )
                        foreach( entity p in GetPlayerArray() )
                        {
                            if( !IsValid( p ) ) continue
                            FS_EventHUD( p, eMsgUI.WAVE, "CONSTRUCTION ARENA IN 5s!", "Finish your fight — moving to Construction Building!", 4.5, "ui_ingame_markedfordeath_countdowntoyouaremarked" )
                        }
                    }
                    else
                    {
                        s_custom.conTakeoverActive = true
                        s_custom.conEndWarned = false
                        s_custom.conTakeoverStartTime = now
                        s_custom.conTakeoverWhich = which
                        s_custom.conTakeoverEndTime = now + runDur
                        FS_SwitchArena( null, "construction" )
                        foreach( entity p in GetPlayerArray() )
                            if( IsValid( p ) ) { Message( p, format( "CONSTRUCTION #%d (%.1f MIN)!", which, runDur / 60.0 ), "All gameplay moved to Construction Building!", 6 ) }
                    }
                }
            }
        }
    }
    else
    {
        if( s_custom.conTakeoverActive && now >= s_custom.conTakeoverEndTime )
        {
            s_custom.conTakeoverActive = false
            s_custom.conEndWarned = false
            if( s_custom.activeArena == "construction" && s_custom.activeEvent != "jumppad" && s_custom.activeEvent != "chaos" )
            {
                FS_SwitchArena( null, "ttv" )
                foreach( entity p in GetPlayerArray() )
                    if( IsValid( p ) ) { FS_EventHUD( p, eMsgUI.SWEEP, "BACK TO TTV BUILDING!", "Construction event finished — main TTV arena & realms restored!", 5 ) }
            }
        }
        else if( s_custom.autoConstructionEnabled && !s_custom.conTakeoverDoneThisRound && !s_custom.conTakeoverActive && s_custom.activeArena == "ttv" && !FS_HasAnyActiveFun() && !s_custom.funFreezeActive )
        {
            float conDur = max( 30.0, roundDur * 0.10 )
            if( frac >= s_custom.conTakeoverStartFrac && ( g_fCurrentRoundEndTime - now ) > ( conDur + 30.0 ) && GetPlayerArray().len() >= minConPlayers )
            {
                s_custom.conTakeoverDoneThisRound = true
                if( FS_PatchOn( 42 ) )
                {
                    s_custom.pendingLongEvent = "con1"
                    s_custom.pendingLongEventStartAt = now + 5.0
                    s_custom.pendingLongEventDur = conDur
                    s_custom.pendingLongEventConWhich = 1
                    foreach( entity p in GetPlayerArray() )
                        if( IsValid( p ) ) { FS_EventHUD( p, eMsgUI.WAVE, "CONSTRUCTION ARENA IN 5s!", "Finish your fight — moving to Construction Building!", 4.5, "ui_ingame_markedfordeath_countdowntoyouaremarked" ) }
                }
                else
                {
                    s_custom.conTakeoverActive = true
                    s_custom.conEndWarned = false
                    s_custom.conTakeoverEndTime = now + conDur
                    FS_SwitchArena( null, "construction" )
                    foreach( entity p in GetPlayerArray() )
                        if( IsValid( p ) ) { FS_EventHUD( p, eMsgUI.WAVE, format( "CONSTRUCTION EVENT (%d MIN)!", int( conDur / 60.0 ) ), "All gameplay moved to Construction Building!", 6 ) }
                }
            }
        }
    }
    // [PATCH P22, P40, P42 END]

	// A warning scheduled on this tick reserves the start slot, too.
	if( !s_custom.autoEventsEnabled || s_custom.pendingLongEvent != "" ) return
	if( FS_HasAnyActiveFun() || s_custom.funFreezeActive || s_custom.zip1v1Active ) return
	if( FS_PatchOn( 21 ) && ( g_fCurrentRoundEndTime - now ) <= 100.0 ) return
	if( GetPlayerArray().len() < 2 ) return

	int wantTrigger = 0
	if( s_custom.roundAutoEventsDone == 0 && frac >= 0.33 && frac < 0.65 ) wantTrigger = 1
	else if( s_custom.roundAutoEventsDone == 1 && frac >= 0.72 && frac < 0.90 ) wantTrigger = 2
	if( wantTrigger == 0 ) return

	s_custom.roundAutoEventsDone = wantTrigger
	float dur = clamp( roundDur * 0.05, 12.0, 60.0 )
	entity owner = GetPlayerEntityByUID( OWNER_UID )
	if( !IsValid( owner ) && gp().len() > 0 ) owner = gp()[0]
	if( !IsValid( owner ) ) return

	// [PATCH P21 BEGIN]
	int pick = FS_PatchOn( 21 ) ? RandomIntRange( 0, 26 ) : RandomIntRange( 0, 10 )
	switch( pick )
	{
		case 0: s_custom.modSpeed = true; s_custom.modSpeedLevel = 4; FS_StartStackableModifier( "speed", dur, "AUTO EVENT: TURBO SPEED", "Random 5% event!" ); break
		case 1: s_custom.modAkimbo = true; FS_StartStackableModifier( "akimbo", dur, "AUTO EVENT: AKIMBO", "LMB + RMB dual-wield!" ); break
		case 2: s_custom.modVamp = true; s_custom.modVampDyn = true; FS_StartStackableModifier( "vamp", dur, "AUTO EVENT: VAMPIRISM", "Damage heals + Low HP = Faster & Smaller!" ); break
		case 3: s_custom.modPinball = true; FS_StartStackableModifier( "pinball", dur, "AUTO EVENT: PINBALL", "Walls bounce you!" ); break
		case 4: s_custom.modKick = true; FS_StartStackableModifier( "kick", dur, "AUTO EVENT: STRATOSPHERE KICK", "Melee launches enemies!" ); break
		case 5: s_custom.modScaleMode = -1; s_custom.modScaleVal = 0.45; FS_StartStackableModifier( "scale", dur, "AUTO EVENT: TINY LEGENDS", "0.45x Scale!" ); break
		case 6: s_custom.modDash = true; FS_StartStackableModifier( "dash", dur, "AUTO EVENT: TITANFALL DASH", "Tactical Dash (10s cooldown)!" ); break
		case 7: FS_StartTimedEvent( "kraber", dur, false, "AUTO EVENT: KRABER ONLY", "150 Body / 1-Shot Head!" ); break
		case 8: FS_StartTimedEvent( "mozam", dur, false, "AUTO EVENT: DOUBLE MOZAM", "Mozambique here!" ); break
		case 9: FS_StartTimedEvent( "melee", dur, false, "AUTO EVENT: MELEE ONLY", "Swords & Hammers!" ); break
		case 10: FS_StartTimedEvent( "hs", dur, false, "AUTO EVENT: HEADSHOTS ONLY", "2x Headshot Damage!" ); break
		case 11: s_custom.modScaleMode = 1; s_custom.modScaleVal = 1.80; FS_StartStackableModifier( "scale", dur, "AUTO EVENT: GIANT LEGENDS", "1.8x Scale!" ); break
		case 12: s_custom.modAntigravMode = 1; FS_StartStackableModifier( "antigrav", dur, "AUTO EVENT: ANTI-GRAV FLIP", "Press SPACE to flip UP / Heavy DOWN!" ); break
		case 13: s_custom.modAntigravMode = 2; FS_StartStackableModifier( "antigrav", dur, "AUTO EVENT: FLAPPY BIRD", "Tap SPACE in mid-air to flap!" ); break
		case 14: s_custom.modTron = true; FS_StartStackableModifier( "tron", dur, "AUTO EVENT: TRON LASER TRAILS", "30m laser trail behind you slices enemies!" ); break
		case 15: s_custom.modPingPong = true; FS_StartPingPongMode( dur ); break
		case 16: s_custom.modKnockback = true; FS_StartStackableModifier( "knockback", dur, "AUTO EVENT: SUPER KNOCKBACK", "Hits launch enemies!" ); break
		case 17: s_custom.modKillSwap = true; FS_StartStackableModifier( "killswap", dur, "AUTO EVENT: KILL SWAP", "Killing swaps you to victim's position!" ); break
		case 18: s_custom.modRewind = true; FS_StartStackableModifier( "rewind", dur, "AUTO EVENT: PHASE REWIND", "Infinite Phase Rewind (No cooldown)!" ); break
		case 19: s_custom.mod3P = true; FS_StartStackableModifier( "3p", dur, "AUTO EVENT: THIRD PERSON", "3rd Person camera active!" ); break
		case 20: FS_StartTimedEvent( "lg", dur, false, "AUTO EVENT: LIGHTNING GUN", "Laser only!" ); break
		case 21: FS_StartTimedEvent( "lg", dur, true, "AUTO EVENT: LIGHTNING GUN (NOAUTO)", "Laser only (NoAuto)!" ); break
		case 22: FS_StartTimedEvent( "onebullet", dur, false, "AUTO EVENT: ONE IN THE CHAMBER", "1 Bullet = One-Shot! Kill refills +1 bullet." ); break
		case 23: FS_StartTimedEvent( "dodgeball", dur, false, "AUTO EVENT: ARC STAR DODGEBALL", "Infinite Arc Stars, 100 HP, 0 Shield!" ); break
		case 24: s_custom.globalGravityScale = 0.28; s_custom.jumpPadLevel = 5; FS_StartTimedEvent( "lowgrav", dur, false, "AUTO EVENT: LOW GRAVITY", "0.28x Gravity + Instant Grapple!" ); break
		case 25: FS_StartTimedEvent( "portal", dur, false, "AUTO EVENT: PORTAL GUN", "Slot 1 Laser: LMB=Blue/Orange Portal | Slot 2=SMG!" ); break
		default: FS_StartTimedEvent( "hs", dur, false, "AUTO EVENT: HEADSHOTS ONLY", "2x Headshot Damage!" ); break
	}
	// [PATCH P21 END]
}
bool function ClientCommand_FunJuggernaut( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; array<entity> al = GetPlayerArray_Alive(); if( al.len() == 0 ) return true; FS_StartTimedEvent( "juggernaut", FS_ParseEventDuration( args, 60.0 ), false, "EVENT: JUGGERNAUT BOSS", "Hunt the Boss to become the Juggernaut!" ); FS_MakeJuggernaut( al.getrandom() ); return true }
bool function ClientCommand_FunHotPotato( entity player, array<string> args ) { if( !FS_IsOwner( player ) ) return false; array<entity> al = GetPlayerArray_Alive(); if( al.len() == 0 ) return true; FS_StartTimedEvent( "hotpotato", FS_ParseEventDuration( args, 60.0 ), false, "EVENT: HOT POTATO", "Kill to pass the bomb before 15s!" ); FS_SetHotPotatoHolder( al.getrandom() ); return true }

bool function ClientCommand_FunJumpPad( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	int lvl = 5
	float dur = 60.0
	if( args.len() > 0 ) { try { lvl = clamp( args[0].tointeger(), 1, 10 ).tointeger() } catch( e1 ) {} }
	if( args.len() > 1 ) { try { dur = clamp( args[1].tofloat(), 10.0, 600.0 ) } catch( e2 ) {} }
	FS_StartJumpPadEvent( lvl, dur )
	return true
}

bool function ClientCommand_FunJumpPadLevelAlias( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	int lvl = 5
	if( args.len() > 0 ) { try { lvl = clamp( args[0].tointeger(), 1, 10 ).tointeger() } catch( e ) {} }
	// Extract level from ClientCommand fallback if no arg provided via explicit commands
	float dur = 60.0
	if( args.len() > 0 ) { try { dur = clamp( args[0].tofloat(), 10.0, 600.0 ) } catch( e2 ) {} }
	FS_StartJumpPadEvent( lvl, dur )
	return true
}

bool function ClientCommand_FunSwap( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	array<entity> alive = GetPlayerArray_Alive()
	if( alive.len() < 2 ) { Message( player, "FUN SWAP", "Need at least 2 alive players to swap!", 3 ); return true }
	array<vector> posList = []; array<vector> angList = []
	foreach( entity p in alive ) { posList.append( p.GetOrigin() ); angList.append( p.GetAngles() ) }
	for( int i = 0; i < alive.len(); i++ )
	{
		int nextIdx = ( i + 1 ) % alive.len()
		alive[i].SetVelocity( <0,0,0> ); alive[i].SetOrigin( posList[ nextIdx ] ); alive[i].SetAngles( angList[ nextIdx ] )
		Message( alive[i], "SWAPPED!", "Positions shuffled!", 3 )
	}
	return true
}

bool function ClientCommand_FunTroll( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	foreach( entity t in FS_ResolveTargets( player, args[0], true, false ) )
	{
		StatusEffect_AddTimed( t, eStatusEffect.emp, 0.6, 3.0, 0.5 )
		EmitSoundOnEntityOnlyToPlayer( t, t, "explo_proximityemp_impact_3p" )
		t.SetVelocity( <0, 0, 650> )
	}
	return true
}

bool function ClientCommand_FunFreeze( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	// [PATCH P11 BEGIN]
	float dur = 3.0
	if( args.len() > 1 )
	{
		if( FS_PatchOn( 11 ) ) { try { dur = args[1].tofloat() } catch( eArg ) { return true } }
		else { dur = args[1].tofloat() }
	}
	dur = clamp( dur, 0.5, 30.0 )
	// [PATCH P11 END]
	foreach( entity t in FS_ResolveTargets( player, args[0], true, false ) )
		thread function() : ( t, dur ) {
			string u = t.GetPlatformUID(); s_custom.frozenUIDs[ u ] <- true; t.FreezeControlsOnServer()
			wait dur
			if( u in s_custom.frozenUIDs ) delete s_custom.frozenUIDs[ u ]
			if( IsValid( t ) ) t.UnfreezeControlsOnServer()
		}()
	return true
}

// ============================================================================
// COMBAT BOTS & SWARMS (WAVE-CAPPED AT 165, ALL HOOKED FOR FUN EVENTS)
// ============================================================================
int function FS_GetSafeAISpawnRealm( entity player )
{
	if( !IsValid( player ) ) return 1
	FS_PlayerState pst = FS_GetState( player )
	if( pst.mode == MODE_REST ) return REALM_REST
	if( pst.mode == MODE_SHADOWBAN ) return REALM_SHADOWBAN
	if( pst.mode == MODE_TDM && ( pst.activeTdmId in s_custom.activeTdmMatches ) ) return s_custom.activeTdmMatches[ pst.activeTdmId ].realm
	if( pst.mode == MODE_DUEL && ( pst.activeDuelId in s_custom.activeDuels ) ) return s_custom.activeDuels[ pst.activeDuelId ].realm
	if( s_custom.zip1v1Active && pst.zip1v1Realm != -1 ) return pst.zip1v1Realm
	return pst.combatRealm
}

entity function FS_SpawnCombatBotInRealm( vector pos, int realm )
{
	entity dummy = CreateDummy( 99, pos, < 0, RandomIntRange( 0, 360 ), 0 > )
	SetSpawnOption_AISettings( dummy, "npc_combat_wraith" )
	DispatchSpawn( dummy )
	dummy.SetMaxHealth( 100 ); dummy.SetHealth( 100 ); dummy.SetShieldHealthMax( 100 ); dummy.SetShieldHealth( 100 )
	dummy.SetTakeDamageType( DAMAGE_YES ); dummy.SetDamageNotifications( true ); dummy.SetDeathNotifications( true )
	dummy.SetValidHealthBarTarget( true ); dummy.DisableHibernation(); dummy.SetSkin( RandomInt( 6 ) )
	dummy.EnableNPCMoveFlag( NPCMF_PREFER_SPRINT ); dummy.SetTitle( "Wraith Killer" )
	dummy.RemoveFromAllRealms(); dummy.AddToRealm( realm )
	array<string> weps = [ "npc_weapon_hemlok", "npc_weapon_energy_shotgun", "npc_weapon_lstar" ]
	dummy.GiveWeapon( weps.getrandom(), WEAPON_INVENTORY_SLOT_ANY )
	dummy.DisableNPCFlag( NPC_IGNORE_ALL ); dummy.EnableNPCFlag( NPC_USE_SHOOTING_COVER | NPC_CROUCH_COMBAT )
	FS_HookNPCForEvents( dummy )
	s_custom.swarmEntities.append( dummy ); file.playerSpawnedProps.append( dummy )
	return dummy
}

bool function ClientCommand_SpawnBot( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( GetNPCArray().len() >= 175 ) { Message( player, "AI LIMIT", "Too many NPCs! Use swarm_clear.", 3 ); return true }
	vector pos = GetPlayerCrosshairOrigin( player ) + <0, 0, 15>
	if( args.len() > 0 ) { array<entity> targets = FS_ResolveTargets( player, args[0], true, true ); if( targets.len() == 0 ) return true; pos = targets[0].GetOrigin() + <80, 0, 15> }
	FS_SpawnCombatBotInRealm( pos, FS_GetSafeAISpawnRealm( player ) )
	return true
}

bool function ClientCommand_SpawnDummy( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( GetNPCArray().len() >= 175 ) { Message( player, "AI LIMIT", "Too many NPCs! Use swarm_clear.", 3 ); return true }
	vector pos = GetPlayerCrosshairOrigin( player ) + <0, 0, 10>
	entity dummy = CreateDummy( 99, pos, <0,0,0> )
	SetSpawnOption_AISettings( dummy, "npc_dummie_combat_trainer" ); DispatchSpawn( dummy )
	dummy.SetMaxHealth( 100 ); dummy.SetHealth( 100 ); dummy.SetShieldHealthMax( 125 ); dummy.SetShieldHealth( 125 )
	dummy.SetTakeDamageType( DAMAGE_YES ); dummy.SetDamageNotifications( true ); dummy.SetDeathNotifications( true )
	dummy.SetValidHealthBarTarget( true ); dummy.EnableNPCFlag( NPC_IGNORE_ALL | NPC_DISABLE_SENSING ); dummy.SetSkin( RandomIntRangeInclusive( 1, 4 ) )
	dummy.RemoveFromAllRealms(); dummy.AddToRealm( FS_GetSafeAISpawnRealm( player ) )
	FS_HookNPCForEvents( dummy )
	s_custom.swarmEntities.append( dummy ); file.playerSpawnedProps.append( dummy )
	return true
}

bool function ClientCommand_SpawnDrone( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || !IsAlive( player ) || GetNPCArray().len() >= 175 ) return false
	vector pos = GetPlayerCrosshairOrigin( player ) + <0, 0, 50>
	bool isPlasma = ( args.len() > 0 && args[0].tolower() == "plasma" )
	entity drone = isPlasma ? CreatePlasmaDrone( 99, pos, <0,0,0> ) : CreateGenericDrone( 99, pos, <0,0,0> )
	DispatchSpawn( drone ); drone.GiveWeapon( isPlasma ? "mp_weapon_droneplasma" : "mp_weapon_dronerocket", WEAPON_INVENTORY_SLOT_ANY )
	drone.RemoveFromAllRealms(); drone.AddToRealm( FS_GetSafeAISpawnRealm( player ) )
	FS_HookNPCForEvents( drone )
	s_custom.swarmEntities.append( drone ); file.playerSpawnedProps.append( drone )
	return true
}

bool function ClientCommand_SpawnGunship( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || GetNPCArray().len() >= 175 ) return false
	vector pos = GetPlayerCrosshairOrigin( player ) + <0, 0, 350>
	entity gunship = CreateEntity( "npc_gunship" ); SetSpawnOption_AISettings( gunship, "npc_gunship" )
	gunship.SetOrigin( pos ); gunship.SetAngles( <0,0,0> ); SetTeam( gunship, TEAM_NPC_HOSTILE_TO_ALL ); DispatchSpawn( gunship )
	gunship.kv.AccuracyMultiplier = 500; gunship.DisableBehavior( "Follow" )
	gunship.RemoveFromAllRealms(); gunship.AddToRealm( FS_GetSafeAISpawnRealm( player ) )
	FS_HookNPCForEvents( gunship )
	s_custom.swarmEntities.append( gunship ); file.playerSpawnedProps.append( gunship )
	return true
}

vector function FS_GetZoneCenter()
{
	if( s_custom.bHasCustomZoneCenter ) return s_custom.customZoneCenter
	if( IsValid( file.ringBoundary ) ) return file.ringBoundary.GetOrigin()
	if( file.selectedLocation.spawns.len() > 0 ) return file.selectedLocation.spawns[0].origin
	return <9420, 5528, -4236>
}

void function FS_ClearSwarm()
{
	Signal( svGlobal.levelEnt, "FS_StopSwarmSpawn" )
	foreach( entity e in s_custom.swarmEntities ) if( IsValid( e ) ) { file.playerSpawnedProps.fastremovebyvalue( e ); e.Destroy() }
	s_custom.swarmEntities.clear()
	s_custom.rooftopDrones.clear()
}

bool function ClientCommand_SwarmClear( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( s_custom.endRoundSpidersActive )
	{
		FS_FinishSiege()
		s_custom.siegeResult = "[SIEGE] Stopped by the host."
		EndRound()
	}
	FS_ClearSwarm()
	foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) Message( p, "SWARM CLEARED", "All spawned NPCs removed.", 3 )
	return true
}

int function FS_GetDynamicAICap()
{
	return maxint( 20, 160 - GetPlayerArray().len() )
}

bool function FS_WaitForAICap()
{
	float blocked = 0.0
	while( GetNPCArray().len() >= FS_GetDynamicAICap() )
	{
		if( GetGameState() != eGameState.Playing || file.tdmState != eTDMState.IN_PROGRESS ) return false
		wait 0.5; blocked += 0.5
		if( blocked >= 60.0 ) return false
	}
	return true
}

bool function ClientCommand_SwarmBot( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	int count = clamp( args.len() > 0 ? args[0].tointeger() : 100, 1, 500 ).tointeger()
	int realm = FS_GetSafeAISpawnRealm( player ); vector center = FS_GetZoneCenter()
	foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) Message( p, "BOT INVASION!", format( "Spawning %d combat bots!", count ), 4 )
	thread function() : ( player, count, center, realm ) {
		svGlobal.levelEnt.EndSignal( "FS_StopSwarmSpawn" )
		for( int i = 0; i < count; i++ ) {
			if( !FS_WaitForAICap() ) return
			float ang = RandomFloatRange( 0.0, 2.0 * PI ); float rad = RandomFloatRange( 100.0, 850.0 )
			vector probe = center + <cos(ang)*rad, sin(ang)*rad, 450.0>
			TraceResults tr = TraceLine( probe, probe - <0,0,1200>, player )
			vector pos = ( tr.fraction < 1.0 ) ? ( tr.endPos + <0,0,12> ) : ( center + <0,0,30> )
			FS_SpawnCombatBotInRealm( pos, realm )
			if( ( i % 3 ) == 2 ) WaitFrame()
		}
	}()
	return true
}

bool function ClientCommand_SwarmGunship( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	int count = clamp( args.len() > 0 ? args[0].tointeger() : 50, 1, 180 ).tointeger()
	int realm = FS_GetSafeAISpawnRealm( player ); vector center = FS_GetZoneCenter()
	foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) Message( p, "GUNSHIP SWARM!", format( "Spawning %d gunships!", count ), 4 )
	thread function() : ( count, center, realm ) {
		svGlobal.levelEnt.EndSignal( "FS_StopSwarmSpawn" )
		for( int i = 0; i < count; i++ ) {
			if( !FS_WaitForAICap() ) return
			float ang = ( float( i ) / float( count ) ) * 2.0 * PI * 3.0; float rad = 350.0 + float( i % 5 ) * 200.0
			vector pos = center + <cos(ang)*rad, sin(ang)*rad, 750.0 + float(i%4)*160.0>
			entity g = CreateEntity( "npc_gunship" ); SetSpawnOption_AISettings( g, "npc_gunship" )
			g.SetOrigin( pos ); g.SetAngles( <0, RandomIntRange(0,360), 0> ); SetTeam( g, TEAM_NPC_HOSTILE_TO_ALL ); DispatchSpawn( g )
			g.kv.AccuracyMultiplier = 500; g.DisableBehavior( "Follow" )
			g.RemoveFromAllRealms(); g.AddToRealm( realm )
			FS_HookNPCForEvents( g )
			s_custom.swarmEntities.append( g ); file.playerSpawnedProps.append( g )
			if( ( i % 3 ) == 2 ) WaitFrame()
		}
	}()
	return true
}

bool function ClientCommand_SwarmSpider( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	int count = clamp( args.len() > 0 ? args[0].tointeger() : 150, 1, 500 ).tointeger()
	int realm = FS_GetSafeAISpawnRealm( player ); vector center = FS_GetZoneCenter()
	foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) Message( p, "SPIDER SWARM!", format( "Unleashing %d spiders (waves up to 165)!", count ), 4 )
	thread function() : ( player, count, center, realm ) {
		svGlobal.levelEnt.EndSignal( "FS_StopSwarmSpawn" )
		for( int i = 0; i < count; i++ ) {
			if( !FS_WaitForAICap() ) return
			float ang = RandomFloatRange( 0.0, 2.0 * PI ); float rad = RandomFloatRange( 120.0, 1000.0 )
			vector probe = center + <cos(ang)*rad, sin(ang)*rad, 450.0>
			TraceResults tr = TraceLine( probe, probe - <0,0,1200>, player )
			vector pos = ( tr.fraction < 1.0 ) ? ( tr.endPos + <0,0,12> ) : ( center + <0,0,30> )
			entity sp = CreateSpider( 99, pos, <0, RandomIntRange(0,360), 0> ); DispatchSpawn( sp )
			sp.RemoveFromAllRealms(); sp.AddToRealm( realm )
			FS_HookNPCForEvents( sp )
			s_custom.swarmEntities.append( sp ); file.playerSpawnedProps.append( sp )
			if( ( i % 4 ) == 3 ) WaitFrame()
		}
	}()
	return true
}

bool function ClientCommand_SwarmDrone( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	bool isPlasma = args.contains( "plasma" )
	int count = 50; foreach( string a in args ) { if( a.tolower() != "plasma" ) { try { count = clamp( a.tointeger(), 1, 200 ).tointeger() } catch( e ) {} } }
	int realm = FS_GetSafeAISpawnRealm( player ); vector center = FS_GetZoneCenter()
	foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) Message( p, "DRONE SWARM!", format( "Spawning %d %s drones!", count, isPlasma ? "plasma" : "rocket" ), 4 )
	thread function() : ( count, isPlasma, center, realm ) {
		svGlobal.levelEnt.EndSignal( "FS_StopSwarmSpawn" )
		for( int i = 0; i < count; i++ ) {
			if( !FS_WaitForAICap() ) return
			float ang = RandomFloatRange( 0.0, 2.0 * PI ); float rad = RandomFloatRange( 200.0, 800.0 )
			vector pos = center + <cos(ang)*rad, sin(ang)*rad, 350.0 + float(i%4)*150.0>
			entity dr = isPlasma ? CreatePlasmaDrone( 99, pos, <0,0,0> ) : CreateGenericDrone( 99, pos, <0,0,0> )
			DispatchSpawn( dr ); dr.GiveWeapon( isPlasma ? "mp_weapon_droneplasma" : "mp_weapon_dronerocket", WEAPON_INVENTORY_SLOT_ANY )
			dr.RemoveFromAllRealms(); dr.AddToRealm( realm )
			FS_HookNPCForEvents( dr )
			s_custom.swarmEntities.append( dr ); file.playerSpawnedProps.append( dr )
			if( ( i % 3 ) == 2 ) WaitFrame()
		}
	}()
	return true
}

bool function ClientCommand_SwarmTick( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	int count = clamp( args.len() > 0 ? args[0].tointeger() : 50, 1, 200 ).tointeger()
	int realm = FS_GetSafeAISpawnRealm( player ); vector center = FS_GetZoneCenter()
	foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) Message( p, "TICK SWARM!", format( "Spawning %d explosive ticks!", count ), 4 )
	thread function() : ( player, count, center, realm ) {
		svGlobal.levelEnt.EndSignal( "FS_StopSwarmSpawn" )
		for( int i = 0; i < count; i++ ) {
			if( !FS_WaitForAICap() ) return
			float ang = RandomFloatRange( 0.0, 2.0 * PI ); float rad = RandomFloatRange( 120.0, 800.0 )
			vector probe = center + <cos(ang)*rad, sin(ang)*rad, 450.0>
			TraceResults tr = TraceLine( probe, probe - <0,0,1200>, player )
			vector pos = ( tr.fraction < 1.0 ) ? ( tr.endPos + <0,0,12> ) : ( center + <0,0,30> )
			entity tk = CreateFragDrone( 99, pos, <0, RandomIntRange(0,360), 0> ); DispatchSpawn( tk ); tk.SetSkin( RandomInt(2) )
			tk.RemoveFromAllRealms(); tk.AddToRealm( realm )
			FS_HookNPCForEvents( tk )
			s_custom.swarmEntities.append( tk ); file.playerSpawnedProps.append( tk )
			if( ( i % 4 ) == 3 ) WaitFrame()
		}
	}()
	return true
}

// ============================================================================
// ZONE, NEARSPAWN, PUNISHMENTS, ADMIN MISC & WEATHER
// ============================================================================
bool function FS_IsZoneExpanded() { return ( s_custom.bIsZoneBig || s_custom.customZoneRadius > 0.0 || s_custom.bHasCustomZoneCenter ) }
bool function FS_TTV_HasCustomZoneCenter() { return s_custom.bHasCustomZoneCenter }
vector function FS_TTV_GetCustomZoneCenter() { return s_custom.customZoneCenter }
float function FS_TTV_GetCustomZoneRadius() { return s_custom.customZoneRadius }
bool function FS_TTV_IsZoneExpanded() { return FS_IsZoneExpanded() }
void function FS_TTV_SetActiveRingRadius( float r ) { s_custom.activeRingRadius = r }

void function FS_TTV_ZoneRedFadeThread( entity circle, float radius )
{
	Signal( svGlobal.levelEnt, "FS_StopRingFade" )
	EndSignal( svGlobal.levelEnt, "FS_StopRingFade" )
	while( IsValid( circle ) )
	{
		if( !s_custom.endRoundSpidersActive && file.tdmState == eTDMState.IN_PROGRESS && radius < 90000.0 && s_custom.activeEvent != "jumppad" )
		{
			foreach( entity p in GetPlayerArray_Alive() )
			{
				if( IsValid( p ) && ( FS_GetState( p ).labRealm != 0 || FS_GetState( p ).zip1v1InQueue ) ) continue
				if( !IsValid( p ) || p.p.isSpectating || p.IsPhaseShifted() || FS_IsPlayerProtectedAdmin( p ) || FS_IsPlayerInRest( p ) || FS_IsPlayerInActiveTDM( p ) || FS_IsPlayerInActiveDuel( p ) || p.IsNoclipping() ) continue
				if( Distance2D( p.GetOrigin(), circle.GetOrigin() ) > radius )
					ScreenFade( p, 180, 0, 0, 85, 0.25, 0.45, FFADE_IN | FFADE_PURGE )
			}
		}
		wait 0.5
	}
}

void function FS_SavePlayerDeathLocation( entity victim )
{
	if( !IsValid( victim ) ) return
	vector origin = victim.GetOrigin()
	TraceResults downTr = TraceLine( origin + <0,0,32>, origin - <0,0,2500>, victim )
	if( downTr.fraction < 1.0 && downTr.surfaceNormal.z >= 0.6 ) origin = downTr.endPos + <0,0,4>
	s_custom.lastDeathOriginByUID[ victim.GetPlatformUID() ] <- origin
}

bool function FS_IsPosClearForPlayer( vector groundPos, entity ignoreEnt )
{
	if( TraceLine( groundPos + <0,0,6>, groundPos + <0,0,76>, ignoreEnt ).fraction < 0.99 ) return false
	if( TraceLine( groundPos + <0,0,32>, groundPos + <28,0,32>, ignoreEnt ).fraction < 0.99 ) return false
	if( TraceLine( groundPos + <0,0,32>, groundPos + <-28,0,32>, ignoreEnt ).fraction < 0.99 ) return false
	if( TraceLine( groundPos + <0,0,32>, groundPos + <0,28,32>, ignoreEnt ).fraction < 0.99 ) return false
	if( TraceLine( groundPos + <0,0,32>, groundPos + <0,-28,32>, ignoreEnt ).fraction < 0.99 ) return false
	if( IsValid( file.ringBoundary ) && s_custom.activeRingRadius < 90000.0 )
		if( Distance2D( groundPos, file.ringBoundary.GetOrigin() ) > ( s_custom.activeRingRadius - 120.0 ) ) return false
	return true
}

LocPair function FS_GetNearSpawnLocation( entity player )
{
	string uid = player.GetPlatformUID()
	vector anchorPos; bool hasAnchor = false
	if( uid in s_custom.lastDeathOriginByUID ) { anchorPos = s_custom.lastDeathOriginByUID[ uid ]; hasAnchor = true }
	else if( s_custom.bHasCustomZoneCenter ) { anchorPos = s_custom.customZoneCenter; hasAnchor = true }
	if( !hasAnchor ) return Flowstate_GetBestSpawnPointFFA( player )

	array<vector> safeCandidates = []
	vector traceStart = anchorPos + <0,0,48>
	for( int i = 0; i < 12; i++ )
	{
		float angle = ( float( i ) / 12.0 ) * 2.0 * PI + ( float( RandomIntRange( -20, 20 ) ) * 0.01 )
		float dist = float( RandomIntRange( 260, 650 ) )
		vector dir = < cos(angle), sin(angle), 0.0 >; vector target = traceStart + dir * dist
		TraceResults hTr = TraceLine( traceStart, target, player )
		vector checkPt = hTr.endPos
		if( hTr.fraction < 1.0 ) { if( Distance2D( traceStart, hTr.endPos ) < 90.0 ) continue; checkPt = hTr.endPos - dir * 40.0 }
		TraceResults dTr = TraceLine( checkPt, checkPt - <0,0,450>, player )
		if( dTr.fraction < 1.0 && dTr.surfaceNormal.z >= 0.7 ) { vector g = dTr.endPos + <0,0,4>; if( FS_IsPosClearForPlayer( g, player ) ) safeCandidates.append( g ) }
	}
	if( safeCandidates.len() == 0 ) return Flowstate_GetBestSpawnPointFFA( player )
	return NewLocPair( safeCandidates.getrandom(), < 0, RandomIntRange( 0, 360 ), 0 > )
}

void function FS_ApplyZoneSettings( entity caller, bool expandToCity, float customRadius = 0.0 )
{
	s_custom.bIsZoneBig = expandToCity; s_custom.customZoneRadius = customRadius; s_custom.bHasCustomZoneCenter = false
	FS_TTV_ApplyLocationSpawns()
	if( IsValid( file.ringBoundary ) ) file.ringBoundary.Destroy()
	file.ringBoundary = CreateRingBoundary( file.selectedLocation )

	if( customRadius > 0.0 )
	{
		foreach( entity p in GetPlayerArray_Alive() )
			Message( p, "ZONE EXPANDED!", format( "Zone radius set to %.0f!", customRadius ), 4 )
	}
	else if( expandToCity )
	{
		foreach( entity p in GetPlayerArray_Alive() )
			Message( p, "ZONE EXPANDED!", "Capitol City & Construction are now ACTIVE!", 4 )
	}
	else
	{
		s_custom.bRespawnNearDeath = false; s_custom.lastDeathOriginByUID.clear()
		vector ttvCenter = <9420, 5528, -4236>
		foreach( entity p in GetPlayerArray_Alive() )
		{
			if( !p.p.isSpectating && !FS_IsPlayerInAdminObs( p ) && !FS_IsPlayerInRest( p ) && Distance2D( p.GetOrigin(), ttvCenter ) > 1200.0 )
			{
				p.SetVelocity( <0,0,0> ); LocPair tp = FS_TTV_GetCoreSpawns().getrandom()
				p.SetOrigin( tp.origin ); p.SetAngles( tp.angles )
			}
			Message( p, "ZONE SHRUNK!", "Back to TTV Building only!", 4 )
		}
	}
}

bool function ClientCommand_AdminZoneBig( entity p, array<string> a ) { if( !FS_IsOwner(p) ) return false; FS_ApplyZoneSettings(p, true, 0.0); return true }
bool function ClientCommand_AdminZoneSmall( entity p, array<string> a ) { if( !FS_IsOwner(p) ) return false; FS_ApplyZoneSettings(p, false, 0.0); return true }

bool function ClientCommand_AdminZoneToggle( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( args.len() > 0 )
	{
		string arg = args[0].tolower()
		if( arg == "big" || arg == "city" ) FS_ApplyZoneSettings( player, true, 0.0 )
		else if( arg == "small" || arg == "ttv" || arg == "reset" || arg == "0" ) FS_ApplyZoneSettings( player, false, 0.0 )
		else { float r = 0.0; try { r = args[0].tofloat() } catch( e ) { return true }; if( r <= 0.0 ) FS_ApplyZoneSettings( player, false, 0.0 ); else FS_ApplyZoneSettings( player, s_custom.bIsZoneBig, clamp( r, 500.0, 20000.0 ) ) }
	}
	else FS_ApplyZoneSettings( player, !s_custom.bIsZoneBig, 0.0 )
	return true
}

void function FS_ScanCustomZoneIndoorSpawns( vector center, float radius )
{
	s_custom.customZoneIndoorSpawns.clear()
	float maxR = max( 350.0, radius - 140.0 )
	array<LocPair> presetPools = []
	presetPools.extend( FS_TTV_GetTTVIndoorSpawns() )
	presetPools.extend( FS_TTV_GetConstructionIndoorSpawns() )
	presetPools.extend( FS_TTV_GetTTVOutdoorSpawns() )
	foreach( LocPair lp in presetPools )
	{
		if( Distance2D( lp.origin, center ) <= maxR )
		{
			bool dup = false
			foreach( LocPair ex in s_custom.customZoneIndoorSpawns ) { if( Distance( ex.origin, lp.origin ) < 110.0 ) { dup = true; break } }
			if( !dup ) s_custom.customZoneIndoorSpawns.append( lp )
		}
	}
	array<entity> doors = GetEntArrayByClass_Expensive( "prop_door" )
	// [PATCH P17 BEGIN]
	array<vector> seenDoorPos = []
	// [PATCH P17 END]
	foreach( entity d in doors )
	{
		if( !IsValid( d ) ) continue
		vector dPos = d.GetOrigin()
		if( Distance2D( dPos, center ) > maxR ) continue
		// [PATCH P17 BEGIN]
		if( FS_PatchOn( 17 ) )
		{
			bool dupDoor = false
			foreach( vector sp in seenDoorPos )
			{
				if( Distance( sp, dPos ) < 12.0 ) { dupDoor = true; break }
			}
			if( dupDoor ) continue
			seenDoorPos.append( dPos )
		}
		// [PATCH P17 END]
		vector fwd = AnglesToForward( d.GetAngles() )
		array<float> signs = [ 58.0, -58.0 ]
		foreach( float sgn in signs )
		{
			vector cand = dPos + fwd * sgn + <0, 0, 36.0>
			TraceResults trG = TraceLine( cand, cand - <0, 0, 140.0>, [ d ], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
			if( trG.fraction >= 1.0 || trG.surfaceNormal.z < 0.72 ) continue
			vector gPos = trG.endPos + <0, 0, 4.0>
			TraceResults trHull = TraceHull( gPos, gPos + <0, 0, 4.0>, <-18, -18, 0>, <18, 18, 78>, [ d ], TRACE_MASK_PLAYERSOLID, TRACE_COLLISION_GROUP_PLAYER )
			if( trHull.fraction < 1.0 || trHull.startSolid ) continue
			TraceResults trCeil = TraceLine( gPos + <0, 0, 20.0>, gPos + <0, 0, 82.0>, [ d ], TRACE_MASK_SOLID_BRUSHONLY, TRACE_COLLISION_GROUP_NONE )
			if( trCeil.fraction < 1.0 && ( trCeil.endPos.z - gPos.z ) < 78.0 ) continue
			bool tooClose = false
			foreach( LocPair ex in s_custom.customZoneIndoorSpawns )
			{
				if( Distance2D( ex.origin, gPos ) < 145.0 && fabs( ex.origin.z - gPos.z ) < 90.0 ) { tooClose = true; break }
			}
			if( !tooClose )
			{
				vector lookAng = VectorToAngles( < dPos.x - gPos.x, dPos.y - gPos.y, 0.0 > )
				s_custom.customZoneIndoorSpawns.append( NewLocPair( gPos, < 0.0, lookAng.y, 0.0 > ) )
			}
		}
	}
}

bool function ClientCommand_AdminZoneHere( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || !IsAlive( player ) ) return false
	float r = clamp( args.len() > 0 ? args[0].tofloat() : 2200.0, 800.0, 20000.0 )
	s_custom.bIsZoneBig = false; s_custom.bHasCustomZoneCenter = true; s_custom.customZoneCenter = player.GetOrigin(); s_custom.customZoneRadius = r; s_custom.bRespawnNearDeath = false; s_custom.lastDeathOriginByUID.clear()
	FS_ScanCustomZoneIndoorSpawns( s_custom.customZoneCenter, r )
	if( IsValid( file.ringBoundary ) ) file.ringBoundary.Destroy()
	file.ringBoundary = CreateRingBoundary( file.selectedLocation )
	foreach( entity p in GetPlayerArray_Alive() )
	{
		if( !p.p.isSpectating && !FS_IsPlayerInAdminObs( p ) && !FS_IsPlayerInRest( p ) && Distance2D( p.GetOrigin(), s_custom.customZoneCenter ) > ( r - 150.0 ) )
		{
			LocPair tp = Flowstate_GetBestSpawnPointFFA( p ); p.SetVelocity( <0,0,0> ); p.SetOrigin( tp.origin ); p.SetAngles( tp.angles )
		}
		Message( p, "ZONE MOVED HERE!", format( "Found %d floor spawns inside zone!", s_custom.customZoneIndoorSpawns.len() ), 4 )
	}
	return true
}

bool function ClientCommand_AdminNearSpawn( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	if( args.len() > 0 ) { string a = args[0].tolower(); s_custom.bRespawnNearDeath = ( a == "1" || a == "on" || a == "true" ) }
	else s_custom.bRespawnNearDeath = !s_custom.bRespawnNearDeath
	Message( player, "NEAR DEATH SPAWN", s_custom.bRespawnNearDeath ? "ON" : "OFF", 3 ); return true
}

bool function ClientCommand_AdminMapZoom( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	// [PATCH P11 BEGIN]
	if( FS_PatchOn( 11 ) )
	{
		try { s_custom.customMinimapZoom = args[0].tofloat() } catch( eArg ) { return true }
	}
	else { s_custom.customMinimapZoom = args[0].tofloat() }
	// [PATCH P11 END]
	foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) p.SetMinimapZoomScale( s_custom.customMinimapZoom, 0.5 )
	return true
}

bool function ClientCommand_Admin3P( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	bool enable = !args.contains("0") && !args.contains("off")
	array<entity> targets = ( args.len() > 0 && args[0] != "0" && args[0] != "1" && args[0] != "on" && args[0] != "off" ) ? FS_ResolveTargets( player, args[0], false, true ) : [ player ]
	foreach( entity t in targets ) { if( enable ) t.SetThirdPersonShoulderModeOn(); else t.SetThirdPersonShoulderModeOff() }; return true
}

bool function ClientCommand_AdminToss( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	foreach( entity p in ( args.len() == 0 ? FS_ResolveTargets( player, "all", true, false ) : FS_ResolveTargets( player, args[0], true, true ) ) )
		p.SetVelocity( p.GetVelocity() + <0,0,1100> )
	return true
}

bool function ClientCommand_AdminGrav( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	float scale = 1.0
	if( args.len() > 0 )
	{
		string a = args[0].tolower()
		if( a == "default" || a == "reset" || a == "off" || a == "normal" ) scale = 1.0
		else
		{
			try {
				float v = a.tofloat()
				if( v > 5.0 ) scale = clamp( v / 750.0, 0.02, 5.0 )
				else if( v > 0.0 ) scale = clamp( v, 0.02, 5.0 )
			} catch( e ) { scale = 1.0 }
		}
	}
	s_custom.globalGravityScale = scale
	try { SetConVarFloat( "sv_gravity", 750.0 ) } catch( eC ) {}
	foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) FS_ApplyGravityScaleToPlayer( p, scale )
	Message( player, "GRAVITY", format( "Gravity scale set to %.2fx (instant!)", scale ), 3 )
	return true
}
bool function ClientCommand_AdminTP( entity player, array<string> args ) { if( !FS_IsOwner( player ) || args.len() == 0 ) return false; array<entity> t = FS_ResolveTargets( player, args[0], true, false ); if( t.len() > 0 ) { player.SetVelocity(<0,0,0>); player.SetOrigin( t[0].GetOrigin() + <0,0,60> ) }; return true }
bool function ClientCommand_AdminBring( entity player, array<string> args ) { if( !FS_IsOwner( player ) || args.len() == 0 ) return false; vector dst = player.GetOrigin() + <0,0,80>; foreach( entity t in FS_ResolveTargets( player, args[0], true, false ) ) { t.SetVelocity(<0,0,0>); t.SetOrigin( dst ) }; return true }

bool function ClientCommand_AdminKill( entity player, array<string> args )
{
	if( !IsValid( player ) ) return false
	if( args.len() == 0 ) { if( IsAlive( player ) ) player.Die( player, player, { damageSourceId = eDamageSourceId.damagedef_suicide } ); return true }
	if( !FS_IsOwner( player ) ) return false
	foreach( entity t in FS_ResolveTargets( player, args[0], true, true ) ) t.Die( player, player, { damageSourceId = eDamageSourceId.damagedef_suicide } )
	return true
}

void function FS_ApplyPunishmentsOnPlayer( entity player )
{
	if( !IsValid( player ) || !IsAlive( player ) ) return
	string uid = player.GetPlatformUID()
	if( uid in s_custom.disarmedUIDs ) { TakeAllWeapons( player ); HolsterAndDisableWeapons( player ) }
	if( uid in s_custom.jailedUIDs )
	{
		TakeAllWeapons( player ); HolsterAndDisableWeapons( player ); player.FreezeControlsOnServer()
		thread function() : ( player, uid ) {
			wait 2.6
			if( IsValid( player ) && IsAlive( player ) && ( uid in s_custom.jailedUIDs ) ) { TakeAllWeapons( player ); HolsterAndDisableWeapons( player ); player.FreezeControlsOnServer() }
		}()
	}
}

bool function ClientCommand_AdminUIDs( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	printt( "=== ACTIVE & RECENT PLAYERS UIDs ===" )
	int cnt = 0
	string summary = ""
	foreach( entity p in GetPlayerArray() )
	{
		if( !IsValid( p ) ) continue
		string line = format( "[ONLINE] %-20s | UID: %s", p.GetPlayerName(), p.GetPlatformUID() )
		printt( line ); summary += line + "\n"; cnt++
	}
	foreach( string uid, string name in s_custom.knownPlayersByUID )
	{
		if( !IsValid( GetPlayerEntityByUID( uid ) ) )
		{
			string line = format( "[LEFT]   %-20s | UID: %s", name, uid )
			printt( line ); summary += line + "\n"
		}
	}
	printt( "======================================" )
	Message( player, "UIDS IN CONSOLE (~)", format( "Printed %d online + left UIDs to console (~)", cnt ), 4 )
	if( summary != "" ) FS_TTV_Notice( player, summary, true )
	return true
}

bool function ClientCommand_AdminSessionBan( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	foreach( entity t in FS_ResolveTargets( player, args[0], false, false ) )
	{
		if( FS_IsOwner( t ) ) continue
		string uid = t.GetPlatformUID(); s_custom.bannedUIDs[ uid ] <- true
		Warning( format( "[BAN] %s (%s) banned! Permanent: banid %s", t.GetPlayerName(), uid, uid ) )
		Message( player, "SESSION BANNED", format( "%s kicked! Permanent: banid %s", t.GetPlayerName(), uid ), 7 )
		KickPlayerById( uid, "Banned by admin" )
	}
	UpdatePlayerCounts(); return true
}

bool function ClientCommand_AdminSessionUnban( entity player, array<string> args ) { if( !FS_IsOwner( player ) || args.len() == 0 ) return false; string uid = strip( args[0] ); if( uid in s_custom.bannedUIDs ) delete s_custom.bannedUIDs[ uid ]; Message( player, "UNBAN", "Cleared UID: " + uid, 4 ); return true }
bool function ClientCommand_AdminNoDmg( entity player, array<string> args ) { if( !FS_IsOwner( player ) || args.len() == 0 ) return false; foreach( entity t in FS_ResolveTargets( player, args[0], false, false ) ) { string u = t.GetPlatformUID(); if( u in s_custom.noDmgUIDs ) delete s_custom.noDmgUIDs[ u ]; else s_custom.noDmgUIDs[ u ] <- true; Message( player, "NO DAMAGE", t.GetPlayerName() + ( ( u in s_custom.noDmgUIDs ) ? " ON (0 dmg)" : " OFF" ), 3 ) }; return true }
bool function ClientCommand_AdminDisarm( entity player, array<string> args ) { if( !FS_IsOwner( player ) || args.len() == 0 ) return false; foreach( entity t in FS_ResolveTargets( player, args[0], false, false ) ) { string u = t.GetPlatformUID(); if( u in s_custom.disarmedUIDs ) { delete s_custom.disarmedUIDs[ u ]; EnableOffhandWeapons(t); DeployAndEnableWeapons(t) } else { s_custom.disarmedUIDs[ u ] <- true; if( IsAlive(t) ) { TakeAllWeapons(t); HolsterAndDisableWeapons(t) } } }; return true }
bool function ClientCommand_AdminJail( entity player, array<string> args ) { if( !FS_IsOwner( player ) || args.len() == 0 ) return false; foreach( entity t in FS_ResolveTargets( player, args[0], false, false ) ) { string u = t.GetPlatformUID(); if( u in s_custom.jailedUIDs ) { delete s_custom.jailedUIDs[ u ]; t.UnfreezeControlsOnServer(); EnableOffhandWeapons(t); DeployAndEnableWeapons(t) } else { s_custom.jailedUIDs[ u ] <- true; if( IsAlive(t) ) { TakeAllWeapons(t); HolsterAndDisableWeapons(t); t.FreezeControlsOnServer() } } }; return true }

void function FS_CleanupPlayerWeather( string uid )
{
	entity p = GetPlayerEntityByUID( uid )
	if( IsValid( p ) )
	{
		try { StopSoundOnEntity( p, "HoverTank_Emit_EdgeWind" ); StopSoundOnEntity( p, "Beacon_WindBuffet_Player" ) } catch( e ) {}
	}
	if( uid in s_custom.weatherPlayerFX ) { foreach( entity ent in s_custom.weatherPlayerFX[ uid ] ) if( IsValid( ent ) ) { s_custom.weatherEffects.fastremovebyvalue( ent ); ent.Destroy() }; delete s_custom.weatherPlayerFX[ uid ] }
}

void function FS_ClearWeatherEffects()
{
	Signal( svGlobal.levelEnt, "FS_StopWeatherThread" )
	foreach( entity p in GetPlayerArray() )
	{
		if( IsValid( p ) ) { try { StopSoundOnEntity( p, "HoverTank_Emit_EdgeWind" ); StopSoundOnEntity( p, "Beacon_WindBuffet_Player" ) } catch( e ) {} }
	}
	s_custom.weatherPlayerFX.clear()
	foreach( entity fx in s_custom.weatherEffects ) if( IsValid( fx ) ) fx.Destroy()
	s_custom.weatherEffects.clear()
	foreach( entity sp in s_custom.weatherSkyProps ) if( IsValid( sp ) ) sp.Destroy()
	s_custom.weatherSkyProps.clear()
}

void function FS_SpawnWeatherSkyDome( string colorRGB, int skyAlpha, int worldAlpha, bool addFogFx )
{
	if( !FS_PatchOn( 24 ) ) return
	asset domeMdl = $"mdl/fx/ar_edge_sphere_512.rmdl"
	try { PrecacheModel( domeMdl ) } catch( ePm ) {}

	try {
		entity skyCam = GetEnt( "skybox_cam_level" )
		if( IsValid( skyCam ) && skyAlpha > 0 )
		{
			entity skyDome = CreateEntity( "prop_dynamic" )
			skyDome.SetValueForModelKey( domeMdl )
			skyDome.kv.solid = 0
			skyDome.kv.fadedist = -1
			skyDome.kv.rendermode = 4
			skyDome.kv.renderamt = skyAlpha
			skyDome.kv.rendercolor = colorRGB
			try { skyDome.kv.disableshadows = 1 } catch( eDs1 ) {}
			skyDome.SetOrigin( skyCam.GetOrigin() )
			skyDome.SetAngles( <0,0,0> )
			DispatchSpawn( skyDome )
			skyDome.NotSolid()
			skyDome.SetModelScale( 0.8 )
			try { skyDome.kv.rendermode = 4; skyDome.kv.renderamt = skyAlpha; skyDome.kv.rendercolor = colorRGB } catch( eKv1 ) {}
			skyDome.RemoveFromAllRealms()
			for( int rr = 0; rr <= 55; rr++ ) skyDome.AddToRealm( rr )
			s_custom.weatherSkyProps.append( skyDome )
		}
	} catch( eSky ) {}

	vector arenaC = ( s_custom.activeArena == "construction" ) ? <1750.0, 5050.0, -3400.0> : <9650.0, 5600.0, -3900.0>
	if( worldAlpha > 0 )
	{
		try {
			entity wDome = CreateEntity( "prop_dynamic" )
			wDome.SetValueForModelKey( domeMdl )
			wDome.kv.solid = 0
			wDome.kv.fadedist = -1
			wDome.kv.rendermode = 4
			wDome.kv.renderamt = worldAlpha
			wDome.kv.rendercolor = colorRGB
			try { wDome.kv.disableshadows = 1 } catch( eDs2 ) {}
			wDome.SetOrigin( arenaC )
			wDome.SetAngles( <0,0,0> )
			DispatchSpawn( wDome )
			wDome.NotSolid()
			wDome.SetModelScale( 6.0 )
			try { wDome.kv.rendermode = 4; wDome.kv.renderamt = worldAlpha; wDome.kv.rendercolor = colorRGB } catch( eKv2 ) {}
			wDome.RemoveFromAllRealms()
			for( int rr = 0; rr <= 55; rr++ ) wDome.AddToRealm( rr )
			s_custom.weatherSkyProps.append( wDome )
		} catch( eWd ) {}
	}

	if( addFogFx )
	{
		try {
			int fogIdx = GetParticleSystemIndex( $"P_env_room_fog_512" )
			array<vector> fogPts = [
				arenaC + <-420.0, -420.0, -120.0>,
				arenaC + <420.0, 420.0, -120.0>,
				arenaC + <-420.0, 420.0, 180.0>,
				arenaC + <420.0, -420.0, 180.0>
			]
			foreach( vector fp in fogPts )
			{
				entity fFx = StartParticleEffectInWorld_ReturnEntity( fogIdx, fp, <0,0,0> )
				if( IsValid( fFx ) )
				{
					fFx.RemoveFromAllRealms()
					for( int rr = 0; rr <= 55; rr++ ) fFx.AddToRealm( rr )
					s_custom.weatherSkyProps.append( fFx )
				}
			}
		} catch( eFog ) {}
	}
}

void function FS_StartWeatherLoop( string mode )
{
	Signal( svGlobal.levelEnt, "FS_StopWeatherThread" )
	int snowIdx = GetParticleSystemIndex( $"P_snow_atmo_512" ); int sparkIdx = GetParticleSystemIndex( $"xo_spark_bolt" )
	thread function() : ( mode, snowIdx, sparkIdx ) {
		svGlobal.levelEnt.EndSignal( "FS_StopWeatherThread" )
		float nextLightning = Time() + 0.6; float nextThunder = Time() + 2.0
		float nextSnowRefresh = 0.0
		while( s_custom.activeWeatherMode == mode ) {
			float now = Time()
			if( mode == "snow" || mode == "blizzard" )
			{
				bool anyInvalid = ( s_custom.weatherEffects.len() < 6 )
				if( !anyInvalid )
				{
					foreach( entity exFx in s_custom.weatherEffects )
						if( !IsValid( exFx ) ) { anyInvalid = true; break }
				}
				if( anyInvalid || now >= nextSnowRefresh )
				{
					nextSnowRefresh = now + 15.0
					foreach( entity oldFx in s_custom.weatherEffects ) if( IsValid( oldFx ) ) oldFx.Destroy()
					s_custom.weatherEffects.clear()
					vector center = ( s_custom.activeArena == "construction" ) ? <1750.0, 5050.0, -3500.0> : <9650.0, 5600.0, -3550.0>
					array<vector> pts = [
						center + <-450.0, -450.0, 120.0>,
						center + <450.0, -450.0, 120.0>,
						center + <-450.0, 450.0, 120.0>,
						center + <450.0, 450.0, 120.0>,
						center + <0.0, 0.0, -320.0>,
						center + <0.0, 0.0, 320.0>
					]
					foreach( vector pt in pts )
					{
						entity fx = StartParticleEffectInWorld_ReturnEntity( snowIdx, pt, <0,0,0> )
						if( IsValid( fx ) )
						{
							fx.RemoveFromAllRealms()
							for( int rr = 0; rr <= MAX_COMBAT_REALMS; rr++ ) fx.AddToRealm( rr )
							fx.AddToRealm( REALM_REST )
							s_custom.weatherEffects.append( fx )
						}
					}
				}
			}
			if( mode == "blizzard" || mode == "storm" )
			{
				array<entity> alive = GetPlayerArray_Alive(); table<string, bool> activeUIDs = {}
				foreach( entity p in alive ) {
					if( !IsValid( p ) || p.p.isSpectating ) continue
					string uid = p.GetPlatformUID(); activeUIDs[ uid ] <- true
					if( !( uid in s_custom.weatherPlayerFX ) )
					{
						s_custom.weatherPlayerFX[ uid ] <- []
						EmitSoundOnEntityOnlyToPlayer( p, p, "Beacon_WindBuffet_Player" )
					}
				}
				array<string> stale = []
				foreach( string u, array<entity> l in s_custom.weatherPlayerFX ) if( !( u in activeUIDs ) ) stale.append( u )
				foreach( string u in stale ) FS_CleanupPlayerWeather( u )
			}
			if( mode == "storm" && now >= nextLightning ) {
				nextLightning = now + RandomFloatRange( 0.8, 1.8 )
				vector fp = FS_GetZoneCenter() + <float(RandomIntRange(-900,900)), float(RandomIntRange(-900,900)), float(RandomIntRange(480,900))>
				StartParticleEffectInWorld( sparkIdx, fp, <0,0,0> )
				if( now >= nextThunder ) { nextThunder = now + RandomFloatRange( 4.5, 9.5 ); foreach( entity p in GetPlayerArray_Alive() ) if( IsValid( p ) ) EmitSoundAtPositionOnlyToPlayer( TEAM_ANY, fp, p, "explo_proximityemp_impact_3p" ) }
			}
			wait 1.0
		}
	}()
}

void function FS_ApplyWeatherMode( string mode, entity player, array<string> args = [] )
{
	FS_ClearWeatherEffects(); FS_ResetMapLighting()
	switch( mode )
	{
		case "off": case "clear": case "0": s_custom.activeWeatherMode = "off"; if( IsValid( player ) ) Message( player, "WEATHER", "OFF", 3 ); break
		case "snow": s_custom.activeWeatherMode = "snow"; FS_StartWeatherLoop( "snow" ); if( IsValid( player ) ) Message( player, "WEATHER", "SNOW", 3 ); break
		case "blizzard":
			s_custom.activeWeatherMode = "blizzard"
			SetConVarFloat( "mat_sky_scale", 0.8 ); SetConVarString( "mat_sky_color", "0.85 1.05 1.25 1.0" )
			SetConVarFloat( "mat_sun_scale", 0.15 ); SetConVarString( "mat_sun_color", "0.75 0.9 1.1 1.0" )
			SetConVarFloat( "mat_envmap_scale", 0.35 ); SetConVarFloat( "mat_bloom_max_lighting_value", 2.0 )
			SetConVarFloat( "mat_autoexposure_min", 0.55 ); SetConVarFloat( "mat_autoexposure_max", 2.2 )
			try { SetConVarInt("fog_override", 1); SetConVarInt("fog_enable", 1); SetConVarFloat("fog_start", 80.0); SetConVarFloat("fog_end", 1350.0); SetConVarFloat("fog_maxdensity", 0.9); SetConVarString("fog_color", "185 210 235") } catch( e ) {}
			if( FS_PatchOn( 24 ) ) { FS_ApplyServerFog( true, "185 210 235", 80.0, 1350.0, 0.90 ); FS_SpawnWeatherSkyDome( "185 215 240", 200, 140, true ) }
			FS_StartWeatherLoop( "blizzard" ); if( IsValid( player ) ) Message( player, "WEATHER", "BLIZZARD", 3 ); break
		case "storm":
			s_custom.activeWeatherMode = "storm"
			SetConVarFloat("mat_sky_scale", 0.22); SetConVarString("mat_sky_color", "0.35 0.42 0.75 1.0"); SetConVarFloat("mat_sun_scale", 0.12); SetConVarFloat("mat_envmap_scale", 0.2)
			if( FS_PatchOn( 24 ) ) { FS_ApplyServerFog( true, "35 45 75", 250.0, 2200.0, 0.78 ); FS_SpawnWeatherSkyDome( "38 52 95", 220, 145, true ) }
			FS_StartWeatherLoop( "storm" ); if( IsValid( player ) ) Message( player, "WEATHER", "STORM", 3 ); break
		case "night":
			s_custom.activeWeatherMode = "night"
			SetConVarFloat("mat_sky_scale", 0.08); SetConVarString("mat_sky_color", "0.25 0.35 0.65 1.0"); SetConVarFloat("mat_sun_scale", 0.05); SetConVarString("mat_sun_color", "0.3 0.4 0.7 1.0"); SetConVarFloat("mat_envmap_scale", 0.15); SetConVarFloat("mat_autoexposure_min", 0.6); SetConVarFloat("mat_autoexposure_max", 1.2)
			if( FS_PatchOn( 24 ) ) { FS_ApplyServerFog( true, "18 24 44", 350.0, 2600.0, 0.65 ); FS_SpawnWeatherSkyDome( "18 28 65", 230, 130, false ) }
			if( IsValid( player ) ) Message( player, "WEATHER", "EVENING/NIGHT", 3 ); break
		case "midnight":
			s_custom.activeWeatherMode = "midnight"
			SetConVarFloat("mat_sky_scale", 0.01); SetConVarString("mat_sky_color", "0.08 0.12 0.25 1.0")
			SetConVarFloat("mat_sun_scale", 0.0); SetConVarString("mat_sun_color", "0.05 0.08 0.15 1.0")
			SetConVarFloat("mat_envmap_scale", 0.05); SetConVarFloat("mat_autoexposure_min", 0.25); SetConVarFloat("mat_autoexposure_max", 0.5)
			try { SetConVarInt("fog_override", 1); SetConVarInt("fog_enable", 1); SetConVarFloat("fog_start", 120.0); SetConVarFloat("fog_end", 1800.0); SetConVarFloat("fog_maxdensity", 0.65); SetConVarString("fog_color", "10 15 30") } catch( e2 ) {}
			if( FS_PatchOn( 24 ) ) { FS_ApplyServerFog( true, "10 15 30", 120.0, 1800.0, 0.75 ); FS_SpawnWeatherSkyDome( "8 12 26", 248, 165, true ) }
			if( IsValid( player ) ) Message( player, "WEATHER", "MIDNIGHT (DARK)", 3 ); break
		case "sunset":
			s_custom.activeWeatherMode = "sunset"
			SetConVarFloat("mat_sky_scale", 0.7); SetConVarString("mat_sky_color", "2.0 0.85 0.35 1.0"); SetConVarFloat("mat_sun_scale", 1.8)
			if( FS_PatchOn( 24 ) ) { FS_ApplyServerFog( true, "120 65 40", 500.0, 3200.0, 0.55 ); FS_SpawnWeatherSkyDome( "235 110 35", 190, 115, false ) }
			if( IsValid( player ) ) Message( player, "WEATHER", "SUNSET", 3 ); break
		case "red":
			s_custom.activeWeatherMode = "red"
			SetConVarFloat("mat_sky_scale", 0.65); SetConVarString("mat_sky_color", "2.2 0.35 0.25 1.0"); SetConVarFloat("mat_sun_scale", 1.5)
			if( FS_PatchOn( 24 ) ) { FS_ApplyServerFog( true, "95 16 18", 400.0, 2600.0, 0.72 ); FS_SpawnWeatherSkyDome( "210 28 22", 215, 130, false ) }
			if( IsValid( player ) ) Message( player, "WEATHER", "RED SKY", 3 ); break
		case "void":
			s_custom.activeWeatherMode = "void"
			SetConVarFloat("mat_sky_scale", 0.01); SetConVarString("mat_sky_color", "0.03 0.05 0.12 1.0")
			SetConVarFloat("mat_sun_scale", 0.0); SetConVarString("mat_sun_color", "0.02 0.04 0.08 1.0")
			SetConVarFloat("mat_envmap_scale", 0.05)
			try { SetConVarInt("fog_override", 1); SetConVarInt("fog_enable", 1); SetConVarFloat("fog_start", 700.0); SetConVarFloat("fog_end", 2100.0); SetConVarFloat("fog_maxdensity", 1.0); SetConVarString("fog_color", "8 12 24") } catch( eV ) {}
			if( FS_PatchOn( 24 ) ) { FS_SetSkyboxCamVoid( true ); FS_ApplyServerFog( true, "8 12 24", 700.0, 2100.0, 1.0 ); FS_SpawnWeatherSkyDome( "8 12 28", 252, 210, true ) }
			if( IsValid( player ) ) Message( player, "WEATHER", "DARK BLUE VOID", 3 ); break
		case "purple":
			s_custom.activeWeatherMode = "purple"
			SetConVarFloat("mat_sky_scale", 0.18); SetConVarString("mat_sky_color", "0.45 0.12 0.75 1.0")
			SetConVarFloat("mat_sun_scale", 0.10); SetConVarString("mat_sun_color", "0.35 0.10 0.60 1.0")
			SetConVarFloat("mat_envmap_scale", 0.15)
			try { SetConVarInt("fog_override", 1); SetConVarInt("fog_enable", 1); SetConVarFloat("fog_start", 550.0); SetConVarFloat("fog_end", 2400.0); SetConVarFloat("fog_maxdensity", 0.90); SetConVarString("fog_color", "28 10 48") } catch( ePu ) {}
			if( FS_PatchOn( 24 ) ) { FS_ApplyServerFog( true, "28 10 48", 550.0, 2400.0, 0.90 ); FS_SpawnWeatherSkyDome( "115 28 210", 220, 145, true ) }
			if( IsValid( player ) ) Message( player, "WEATHER", "PURPLE NEON", 3 ); break
		case "neon":
			s_custom.activeWeatherMode = "neon"
			SetConVarFloat("mat_sky_scale", 0.15); SetConVarString("mat_sky_color", "0.08 0.45 0.65 1.0")
			SetConVarFloat("mat_sun_scale", 0.08); SetConVarString("mat_sun_color", "0.05 0.35 0.55 1.0")
			SetConVarFloat("mat_envmap_scale", 0.15)
			try { SetConVarInt("fog_override", 1); SetConVarInt("fog_enable", 1); SetConVarFloat("fog_start", 550.0); SetConVarFloat("fog_end", 2400.0); SetConVarFloat("fog_maxdensity", 0.90); SetConVarString("fog_color", "6 26 38") } catch( eNe ) {}
			if( FS_PatchOn( 24 ) ) { FS_ApplyServerFog( true, "6 26 38", 550.0, 2400.0, 0.90 ); FS_SpawnWeatherSkyDome( "12 185 230", 220, 145, true ) }
			if( IsValid( player ) ) Message( player, "WEATHER", "DARK CYAN NEON", 3 ); break
		case "sky":
			if( args.len() >= 4 )
			{
				s_custom.activeWeatherMode = "custom"
				try {
					float rIn = args[1].tofloat(); float gIn = args[2].tofloat(); float bIn = args[3].tofloat()
					SetConVarFloat("mat_sky_scale", args.len()>=5 ? args[4].tofloat() : 1.0)
					SetConVarString("mat_sky_color", format("%s %s %s 1.0", args[1], args[2], args[3]))
					if( FS_PatchOn( 24 ) )
					{
						bool isNorm = ( rIn <= 2.5 && gIn <= 2.5 && bIn <= 2.5 )
						int r255 = clamp( isNorm ? int( rIn * 255.0 ) : int( rIn ), 0, 255 ).tointeger()
						int g255 = clamp( isNorm ? int( gIn * 255.0 ) : int( gIn ), 0, 255 ).tointeger()
						int b255 = clamp( isNorm ? int( bIn * 255.0 ) : int( bIn ), 0, 255 ).tointeger()
						string rgbStr = format( "%d %d %d", r255, g255, b255 )
						FS_ApplyServerFog( true, rgbStr, 450.0, 2600.0, 0.80 )
						FS_SpawnWeatherSkyDome( rgbStr, 215, 135, false )
					}
				} catch( eSky ) {}
			}
			break
		default: if( IsValid( player ) ) Message( player, "WEATHER MODES", "off | snow | blizzard | storm | night | midnight | sunset | red | void | purple | neon | sky R G B", 5 ); break
	}
}

bool function ClientCommand_AdminWeather( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	string mode = ( args.len() > 0 ) ? args[0].tolower() : ( s_custom.activeWeatherMode == "off" ? "snow" : "off" )
	FS_ApplyWeatherMode( mode, player, args )
	return true
}

void function FS_TTV_AnnounceRoundMVP()
{
	int best360 = 0; string name360 = ""; int bestBounty = 0; string nameBounty = ""; int bestDmg = 0; string nameDmg = ""
	foreach( string uid, FS_PlayerState st in s_custom.playersByUID )
	{
		if( !IsValid( st.player ) ) continue
		if( st.air360Kills > best360 ) { best360 = st.air360Kills; name360 = st.player.GetPlayerName() }
		if( st.bountyKills > bestBounty ) { bestBounty = st.bountyKills; nameBounty = st.player.GetPlayerName() }
		if( st.sessionDamage > bestDmg ) { bestDmg = st.sessionDamage; nameDmg = st.player.GetPlayerName() }
	}
	string summary = ""
	if( nameDmg != "" ) summary += format( "Damage King: %s (%d)  ", nameDmg, bestDmg )
	if( nameBounty != "" ) summary += format( "| Bounty Hunter: %s (%d)  ", nameBounty, bestBounty )
	if( name360 != "" ) summary += format( "| 360 Master: %s (%d)", name360, best360 )
	if( summary != "" ) foreach( entity p in GetPlayerArray() ) if( IsValid( p ) ) Message( p, "ROUND AWARDS", summary, 6 )
}

const array<string> FS_MUSIC_TRACKS = [
	"Music_TT_Mirage_PartyTrackButtonPress",
	"music_skyway_04_smartpistolrun",
	"music_timeshift_elevator_bossanova",
	"music_s2s_04_maltabattle_alt",
	"Music_PvE_BossBattle",
	"music_cloudcity_16_enemytitansarrive",
	"mainmenu_music_Octane",
	"UI_Survival_Intro_LaunchCountDown_Finish"
]

bool function ClientCommand_AdminMusic( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) ) return false
	string q = ( args.len() > 0 ) ? args[0].tolower() : "list"
	if( q == "stop" || q == "off" || q == "0" )
	{
		if( s_custom.currentMusicAlias != "" )
		{
			foreach( entity p in GetPlayerArray() )
				if( IsValid( p ) ) { try { StopSoundOnEntity( p, s_custom.currentMusicAlias ) } catch( e ) {} }
		}
		s_custom.currentMusicAlias = ""
		Message( player, "MUSIC", "Stopped server track.", 2.5 )
		return true
	}
	if( q == "list" )
	{
		string listTxt = "Tracks (SFX/Music test): music <1..8|stop|alias>\n"
		for( int i = 0; i < FS_MUSIC_TRACKS.len(); i++ )
			listTxt += format( "%d: %s\n", i + 1, FS_MUSIC_TRACKS[ i ] )
		FS_TTV_Notice( player, listTxt, true )
		return true
	}
	string alias = args[0]
	try {
		int idx = q.tointeger()
		if( idx >= 1 && idx <= FS_MUSIC_TRACKS.len() ) alias = FS_MUSIC_TRACKS[ idx - 1 ]
	} catch( e ) {}
	if( s_custom.currentMusicAlias != "" )
	{
		foreach( entity p in GetPlayerArray() )
			if( IsValid( p ) ) { try { StopSoundOnEntity( p, s_custom.currentMusicAlias ) } catch( e2 ) {} }
	}
	s_custom.currentMusicAlias = alias
	foreach( entity p in GetPlayerArray() )
		if( IsValid( p ) ) { try { EmitSoundOnEntityOnlyToPlayer( p, p, alias ) } catch( e3 ) {} }
	Message( player, "MUSIC PLAYING", alias, 4 )
	return true
}

bool function ClientCommand_AdminSFX( entity player, array<string> args )
{
	if( !FS_IsOwner( player ) || args.len() == 0 ) return false
	string alias = args[0]
	foreach( entity p in GetPlayerArray() )
		if( IsValid( p ) ) { try { EmitSoundOnEntityOnlyToPlayer( p, p, alias ) } catch( e ) {} }
	Message( player, "SFX PLAYED", alias, 3 )
	return true
}



void function FS_SetClassVarSafe( entity p, string key, string val )
{
    if( !IsValid( p ) ) return
    bool alive = p.IsPlayer() && IsAlive( p )
    int maxHp = alive ? p.GetMaxHealth() : 100
    int hp = alive ? p.GetHealth() : 100
    int maxSh = alive ? p.GetShieldHealthMax() : 0
    int sh = alive ? p.GetShieldHealth() : 0
    p.SetClassVar( key, val )
    if( alive && IsValid( p ) && IsAlive( p ) && hp > 0 )
    {
        if( maxHp > 0 && p.GetMaxHealth() != maxHp ) p.SetMaxHealth( maxHp )
        if( p.GetHealth() != hp ) p.SetHealth( hp )
        if( p.GetShieldHealthMax() != maxSh ) p.SetShieldHealthMax( maxSh )
        if( p.GetShieldHealth() != sh ) p.SetShieldHealth( sh )
    }
}
