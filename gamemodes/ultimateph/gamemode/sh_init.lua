-- former shared.lua
include("sh_config.lua")

local PlayerMeta = FindMetaTable("Player")
local tabFile = file.Read(GM.Folder .. "/ultimateph.txt", "GAME") || ""
local tab = util.KeyValuesToTable(tabFile)

GM.Name = tab["title"] || "Prop Hunters - Utlimate Edition"
GM.Author = "DataNext, Zikaeroh, MechanicalMind"
-- Credits to waddlesworth for the logo and icon
GM.Email   = "N/A"
GM.Website = "N/A"
GM.Version = tab["version"] || "unknown"

ROUND_WAIT = 1
ROUND_HIDE = 2
ROUND_SEEK = 3
ROUND_POST = 4
ROUND_MAPVOTE = 5

TEAM_SPEC = 1
TEAM_HUNTER = 2
TEAM_PROP = 3

WIN_NONE = TEAM_SPEC
WIN_HUNTER = TEAM_HUNTER
WIN_PROP = TEAM_PROP

function PlayerMeta:IsSpectator() return self:Team() == TEAM_SPEC end
function PlayerMeta:IsHunter() return self:Team() == TEAM_HUNTER end
function PlayerMeta:IsProp() return self:Team() == TEAM_PROP end

GM.GameState = GAMEMODE && GAMEMODE.GameState || ROUND_WAIT

team.SetUp(TEAM_SPEC, "Spectators", PHSpec, false) -- Setting Joinable to false allows us to use team.BestAutoJoinTeam and have it only include the Hunters/Props teams.
team.SetUp(TEAM_HUNTER, "Hunters", PHHunters)
team.SetUp(TEAM_PROP, "Props", PHProps)

function GM:GetGameState()
  return self.GameState
end

function GM:PlayerSetNewHull(ply, s, hullz, duckz)
  self:PlayerSetHull(ply, s, s, hullz, duckz)
end

function GM:PlayerSetHull(ply, hullx, hully, hullz, duckz)
  hullx = hullx || 16
  hully = hully || 16
  hullz = hullz || 72
  duckz = duckz || hullz / 2
  ply:SetHull(Vector(-hullx, -hully, 0), Vector(hullx, hully, hullz))
  ply:SetHullDuck(Vector(-hullx, -hully, 0), Vector(hullx, hully, duckz))

  if SERVER then
    net.Start("hull_set")
    net.WriteEntity(ply)
    net.WriteFloat(hullx)
    net.WriteFloat(hully)
    net.WriteFloat(hullz)
    net.WriteFloat(duckz)
    net.Broadcast()
    -- TODO send on player spawn
  end
end

function GM:EntityEmitSound(t)
  if not GetConVar("ph_hunter_deaf_onhiding"):GetBool() or self:GetGameState() ~= ROUND_HIDE then
    return
  end

  for _, ply in ipairs(player.GetHumans()) do -- ipairs is preferred when working with tables. player.GetHumans() to ignore bots
    if not ply:IsHunter() then
      continue -- if the player is not a hunter, ignore them
    end

    return false
  end
end

function GM:PlayerFootstep( ply, pos, foot, sound, volume, filter )
  if not GetConVar("ph_props_silent_footsteps"):GetBool() or not ply:IsProp() then
    return
  end

  return true
end

hook.Add('CalcMainActivity', 'PropTpose', function(ply)
  if not GetConVar("ph_props_tpose"):GetBool() or not ply:IsProp() then
    return
  end

  return ACT_INVALID
end)

-- NOTE: Make sure to sync default changes over to ULX.
GM.VoiceHearTeam = CreateConVar("ph_voice_hearotherteam", 0, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Can we hear the voices of opposing teams")
GM.VoiceHearDead = CreateConVar("ph_voice_heardead", 1, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Can we hear the voices of dead players and spectators")
GM.DeadSpectateRoam = CreateConVar("ph_dead_canroam", 0, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Can dead players use the roam spectate mode")

GM.RoundLimit = CreateConVar("ph_roundlimit", 10, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Number of rounds before mapvote")
GM.RoundTime = CreateConVar("ph_roundtime", 0, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Time limit before ending the round (0 for automatic time)")
GM.StartWaitTime = CreateConVar("ph_mapstartwait", 30, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Number of seconds to wait for players on map start before starting round")
GM.HidingTime = CreateConVar("ph_hidingtime", 30, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Time before hunters are released")
GM.PostRoundTime = CreateConVar("ph_postroundtime", 15, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Time before next round after end of the round")
GM.MapTimeLimit = CreateConVar("ph_map_time_limit", -1, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Minutes before declaring the next round to be the last round (-1 to disable)")

GM.HunterDamagePenalty = CreateConVar("ph_hunter_dmgpenalty", 3, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Amount of damage a hunter should take for shooting an incorrect prop")
GM.HunterGrenadeAmount = CreateConVar("ph_hunter_smggrenades", 1, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Amount of SMG grenades hunters should spawn with")
GM.HunterDeafOnHiding = CreateConVar("ph_hunter_deaf_onhiding", 1, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Set if hunters can hear while props are hiding (during black screen)")
GM.HunterAimRay = CreateConVar("ph_hunter_aim_laser", 0, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "0 for none, 1 for spectators, 2 for props and spectators")

GM.PropsWinStayProps = CreateConVar("ph_props_onwinstayprops", 0, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "If the props win, they stay on the props team")
GM.PropsSmallSize = CreateConVar("ph_props_small_size", 200, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Size that speed penalty for small size starts to apply (0 to disable)")
GM.PropsJumpPower = CreateConVar("ph_props_jumppower", 1.2, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Jump power bonus for when props are disguised")
GM.PropsCamDistanceMult = CreateConVar("ph_props_camdistance_mult", 1, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "The camera distance multiplier for props when disguised")
GM.PropsCamDistanceMin = CreateConVar("ph_props_camdistance_min", 60, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "The minimum camera distance for props when disguised")
GM.PropsCamDistanceMax = CreateConVar("ph_props_camdistance_max", 160, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "The maximum camera distance for props when disguised")
GM.PropsSilentFootsteps = CreateConVar("ph_props_silent_footsteps", 0, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Does props emit footsteps sounds while moving")
GM.PropTpose = CreateConVar("ph_props_tpose", 0, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Should props be fully animated or Tpose")
GM.PropUndisguisedThirdperson = CreateConVar("ph_props_undisguised_thirdperson", 0, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Should props start in thirdperson")

GM.AutoTeamBalance = CreateConVar("ph_auto_team_balance", 1, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Automatically balance teams")
GM.PropBecomeHunter = CreateConVar("ph_props_become_hunters", 0, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Props become a hunter on death")
GM.NumberHunter = CreateConVar("ph_nb_hunter", 2, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Set the maximum number of hunters, only works if auto team balance is disable")

GM.TauntMenuPhrase = CreateConVar("ph_taunt_menu_phrase", "make annoying fart sounds", bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Phrase shown at the top of the taunt menu")
GM.AutoTauntEnabled = CreateConVar("ph_auto_taunt", 0, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "1 if auto taunts should be enabled")
GM.AutoTauntMin = CreateConVar("ph_auto_taunt_delay_min", 60, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Mininum time to go without taunting")
GM.AutoTauntMax = CreateConVar("ph_auto_taunt_delay_max", 120, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Maximum time to go without taunting")
GM.AutoTauntPropsOnly = CreateConVar("ph_auto_taunt_props_only", 1, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Enable auto taunt for props only")

GM.Secrets = CreateConVar("ph_secrets", 0, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Enable secrets")

GM.WalkSpeed = CreateConVar("ph_walk_speed", 250, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Walk Speed")
GM.RunSpeed = CreateConVar("ph_run_speed", 50, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Run Speed") -- Lower than walk speed so you walk even slower but without emitting footsteps
GM.JumpPower = CreateConVar("ph_jump_power", 200, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Jump Power")
GM.FallDMGMult = CreateConVar("ph_falldmg_mult", 50, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Adjust fall damage")
GM.FallDMGNonLethal = CreateConVar("ph_falldmg_nonlethal", 0, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Should fall damage kill")
GM.PushPlayers = CreateConVar("ph_push_players", 1, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Players can push each other with the use key")
GM.BreakGlass = CreateConVar("ph_break_glass", 1, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Players can break glass with the use key")
GM.DoorDelay = CreateConVar("ph_door_delay", 0.5, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Seconds a player must wait between two door uses (0 to disable)", 0)
GM.IgnoreMapDamage = CreateConVar("ph_ignore_map_damage", 0, bit.bor(FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE), "Ignore damage from map hazards: kill zones, fire and doors")