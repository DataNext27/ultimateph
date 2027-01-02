if engine.ActiveGamemode() != "ultimateph" then return end

local CATEGORY_NAME = "UltimatePH"

local function commandToUlx(commandName, setupFunc)
    local function func(calling_ply, ...)
        local args = {...}

        for i, v in ipairs(args) do
            if type(v) == "boolean" then
                if v then args[i] = "1" else args[i] = "0" end
            else
                args[i] = tostring(v)
            end
        end

        RunConsoleCommand(commandName, unpack(args))
    end

    local c = ulx.command(CATEGORY_NAME, "ulx " .. commandName, func, "!" .. commandName)
    c:defaultAccess(ULib.ACCESS_ADMIN)

    if setupFunc then setupFunc(c) end

    return c
end

commandToUlx("ph_voice_hearotherteam", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Enable/disable the ability to hear the voice chat of the other team.")
end)

commandToUlx("ph_voice_heardead", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Enable/disable the ability to hear the voice chat of the dead.")
end)

commandToUlx("ph_dead_canroam", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Enable/disable roaming spectator view for dead players.")
end)

commandToUlx("ph_roundlimit", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 10, min = 0, max = 100, hint = "rounds", ULib.cmds.round, ULib.cmds.optional }
    c:help("Set the round limit for the current map.")
end)

commandToUlx("ph_roundtime", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 0, min = 0, max = 3600, hint = "rounds", ULib.cmds.optional }
    c:help("Define the time limit before ending round.")
end)

commandToUlx("ph_mapstartwait", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 30, min = 0, max = 600, hint = "seconds", ULib.cmds.round, ULib.cmds.optional }
    c:help("Set the number of seconds to wait before starting a map.")
end)

commandToUlx("ph_hidingtime", function (c)
    c:addParam{ type = ULib.cmds.NumArg, default = 30, min = 1, max = 1800, hint = "seconds", ULib.cmds.optional }
    c:help("Define time before next round after winning/loosing")
end)

commandToUlx("ph_postroundtime", function (c)
    c:addParam{ type = ULib.cmds.NumArg, default = 15, min = 2, max = 30, hint = "rounds", ULib.cmds.optional }
    c:help("Define time before next round after winning/loosing")
end)

commandToUlx("ph_map_time_limit", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = -1, min = -1, max = 120, hint = "minutes", ULib.cmds.optional }
    c:help("Minutes before declaring the next round to be the last round (-1 to disable)")
end)

commandToUlx("ph_hunter_dmgpenalty", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 3, min = 0, max = 100, hint = "damage", ULib.cmds.round, ULib.cmds.optional }
    c:help("Set the amount of damage taken by hunters for shooting the wrong prop.")
end)

commandToUlx("ph_hunter_smggrenades", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 1, min = 0, max = 5, hint = "damage", ULib.cmds.round, ULib.cmds.optional }
    c:help("Set the number of SMG grenates hunters should spawn with.")
end)

commandToUlx("ph_hunter_deaf_onhiding", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Set whether or not hunters are deaf while hiding duration (black screen)")
end)

commandToUlx("ph_props_onwinstayprops", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Set whether or not the teams swap when the props win.")
end)

commandToUlx("ph_props_small_size", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 200, min = 0, max = 1000, hint = "penalty", ULib.cmds.round, ULib.cmds.optional }
    c:help("Set the speed pentaly for small props.")
end)

commandToUlx("ph_props_jumppower", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 1.2, min = 0, max = 10, hint = "bonus", ULib.cmds.optional }
    c:help("Set the jump power bonus for props.")
end)

commandToUlx("ph_props_camdistance_mult", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 1, min = 1, max = 10, hint = "distance", ULib.cmds.round, ULib.cmds.optional }
    c:help("Set the camera distance multiplier for disguised props.")
end)

commandToUlx("ph_props_camdistance_min", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 60, min = 1, max = 1000, hint = "mindistance", ULib.cmds.round, ULib.cmds.optional }
    c:help("Set the camera minimum camera distance for props.")
end)

commandToUlx("ph_props_camdistance_max", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 160, min = 1, max = 1000, hint = "maxdistance", ULib.cmds.round, ULib.cmds.optional }
    c:help("Set the camera maximum camera distance for props.")
end)

commandToUlx("ph_props_silent_footsteps", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Does props emit footsteps sounds while moving")
end)

commandToUlx("ph_props_tpose", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Should a prop be fully animated or in T pose")
end)

commandToUlx("ph_props_become_hunters", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Should a prop respawn as a hunter on death, recommended with single hunter")
end)

commandToUlx("ph_props_undisguised_thirdperson", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Should props be in thirdperson when undisguised")
end)

commandToUlx("ph_auto_team_balance", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Set whether or not teams should automatically balance.")
end)

commandToUlx("ph_nb_hunter", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 2, min = 1, max = 10, hint = "hunters", ULib.cmds.round, ULib.cmds.optional }
    c:help("Set the number of Hunters (Auto Team Balance should be disable).")
end)

commandToUlx("ph_hunter_aim_laser", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 0, min = 0, max = 2, hint = "choose", ULib.cmds.round, ULib.cmds.optional }
    c:help("Set who can see the hunters aims. 0 = nobody, 1 = spectators only, 2 = props & spectators")
end)

commandToUlx("ph_taunt_menu_phrase", function(c)
    c:addParam{ type = ULib.cmds.StringArg, hint = "phrase", default = "", ULib.cmds.optional }
    c:help("Set the taunt menu phrase.")
end)

commandToUlx("ph_auto_taunt", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Enable/disable auto taunt.")
end)

commandToUlx("ph_walk_speed", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 250, min = 10, max = 1000, hint = "walk", ULib.cmds.optional }
    c:help("Set the default walk speed for hunters and props.")
end)

commandToUlx("ph_run_speed", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 50, min = 10, max = 1000, hint = "run", ULib.cmds.optional }
    c:help("Set the default run speed for hunters and props.")
end)

commandToUlx("ph_jump_power", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 200, min = 10, max = 1000, hint = "jump", ULib.cmds.optional }
    c:help("Set the default jump power for hunters and props.")
end)

commandToUlx("ph_falldmg_mult", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 50, min = 0, max = 1000, hint = "falldmg", ULib.cmds.optional }
    c:help("Adjust fall damage for hunters and props.")
end)

commandToUlx("ph_falldmg_nonlethal", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Set fall damage lethality.")
end)

commandToUlx("ph_push_players", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Set whether or not players can push each other with the use key.")
end)

commandToUlx("ph_break_glass", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Set whether or not players can break glass with the use key.")
end)

commandToUlx("ph_door_delay", function(c)
    c:addParam{ type = ULib.cmds.NumArg, default = 0.5, min = 0, max = 10, hint = "seconds", ULib.cmds.optional }
    c:help("Set how long a player must wait between two door uses (0 to disable).")
end)

commandToUlx("ph_ignore_map_damage", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Ignore damage from map hazards: kill zones, fire and doors.")
end)

function ulx.ultimatephAutoTauntDelay(calling_ply, minimum, maximum)
    if minimum > maximum then
        minimum = maximum
    elseif maximum < minimum then
        maximum = minimum
    end

    RunConsoleCommand("ph_auto_taunt_delay_min", tostring(minimum))
    RunConsoleCommand("ph_auto_taunt_delay_max", tostring(maximum))
end

local autoTauntDelay = ulx.command(CATEGORY_NAME, "ulx ph_auto_taunt_delay", ulx.ultimatephAutoTauntDelay, "!ph_auto_taunt_delay")
autoTauntDelay:defaultAccess(ULib.ACCESS_ADMIN)
autoTauntDelay:addParam{ type = ULib.cmds.NumArg, default = 60, min = 5, max = 600, hint = "minimum", ULib.cmds.round, ULib.cmds.optional }
autoTauntDelay:addParam{ type = ULib.cmds.NumArg, default = 120, min = 5, max = 600, hint = "minimum", ULib.cmds.round, ULib.cmds.optional }
autoTauntDelay:help("Set the auto taunt delay range.")

commandToUlx("ph_auto_taunt_props_only", function(c)
    c:addParam{ type = ULib.cmds.BoolArg, hint = "enabled", ULib.cmds.optional }
    c:help("Enable/disable auto taunt for props only.")
end)

commandToUlx("ph_endround", function(c)
    c:help("Ends the round on a tie.")
end)

-- force team switch for admins. modified from ULX CustomCommands
function ulx.ph_teamswitch(calling_ply, target_plys)
	for _, v in pairs(target_plys) do
		if v:Team() == TEAM_HUNTER then
			v:ConCommand("ph_jointeam 3")
		else
			v:ConCommand("ph_jointeam 2")
		end
	end
	ulx.fancyLogAdmin(calling_ply, "#A forced #T to switch teams", target_plys)
end
local ph_teamswitch = ulx.command("UltimatePH", "ulx ph_teamswitch", ulx.ph_teamswitch, {"!ph_teamswitch", "!ph_teamswitch"})
ph_teamswitch:addParam{type = ULib.cmds.PlayersArg}
ph_teamswitch:defaultAccess(ULib.ACCESS_ADMIN)
ph_teamswitch:help("Force a player to switch teams.")
