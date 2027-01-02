-- how many hunters there should be with this number of players
function GM:GetHunterCount(total)
  local wanted = self.NumberHunter:GetInt()

  -- half of the players, the extra one is a prop
  if self.AutoTeamBalance:GetBool() or wanted >= total then
    return math.floor(total / 2)
  end

  return math.max(wanted, 1)
end

-- team given to a player who has just joined the server
function GM:GetAutoJoinTeam()
  local hunters, props = team.NumPlayers(TEAM_HUNTER), team.NumPlayers(TEAM_PROP)
  if hunters < self:GetHunterCount(hunters + props + 1) then
    return TEAM_HUNTER
  end

  return TEAM_PROP
end

-- can the player choose this team by himself?
function GM:CanJoinTeam(ply, newTeam)
  if newTeam == TEAM_SPEC then
    return true
  elseif newTeam ~= TEAM_HUNTER and newTeam ~= TEAM_PROP then
    return false
  end

  local hunters, props = team.NumPlayers(TEAM_HUNTER), team.NumPlayers(TEAM_PROP)

  -- only the smaller team, or any team if they are equal
  if self.AutoTeamBalance:GetBool() then
    if newTeam == TEAM_HUNTER then
      return hunters <= props
    end
    return props <= hunters
  end

  -- fixed number of hunters: props are always open, hunters only until the number is reached
  if newTeam == TEAM_PROP then
    return true
  end

  local total = hunters + props + (ply:IsSpectator() and 1 or 0)
  return hunters < self:GetHunterCount(total)
end

-- move a player to another team, without checking if there is room
function GM:ChangeTeam(ply, newTeam)
  if ply:Alive() then
    ply:Kill()
  end

  ply:SetTeam(newTeam)
  GlobalChatMsg(ply:Nick(), " changed team to ", team.GetColor(newTeam), team.GetName(newTeam))

  -- inform the client, currently only for scob updates
  net.Start("TeamChanged")
  net.WriteEntity(ply)
  net.Broadcast()
end

concommand.Add("ph_jointeam", function(ply, com, args)
  if not IsValid(ply) then
    return
  end

  local newTeam = tonumber(args[1]) or TEAM_SPEC -- Default to spectators if there's a problem
  if ply:Team() == newTeam then
    return
  end

  if GAMEMODE:CanJoinTeam(ply, newTeam) then
    GAMEMODE:ChangeTeam(ply, newTeam)
  else
    ply:PlayerChatMsg("Team full, you cannot join")
  end
end)

-- choose the hunters of the next round: those who have not started as a hunter for the longest time
function GM:AssignTeams()
  local lobby = self:GetGameState() == ROUND_WAIT
  local keepTeams = not lobby and self.LastRoundResult == WIN_PROP and self.PropsWinStayProps:GetBool()

  -- the lowest number becomes hunter first, the random part is only there to break ties
  local players, order = {}, {}
  for _, ply in ipairs(player.GetAll()) do
    if not ply:IsSpectator() then
      local turn = ply.LastHunterTime or 0

      if keepTeams and ply.StartedAsHunter then
        turn = -2 -- props won and stay props, so the same hunters play again
      elseif lobby and turn == 0 and ply:IsHunter() then
        turn = -1 -- first round, respect the team chosen while waiting
      end

      order[ply] = turn + math.random() * 0.9
      table.insert(players, ply)
    end

    ply.StartedAsHunter = false
  end

  table.sort(players, function(a, b) return order[a] < order[b] end)

  local hunterCount = self:GetHunterCount(#players)
  for i, ply in ipairs(players) do
    ply:SetTeam(i <= hunterCount and TEAM_HUNTER or TEAM_PROP)
  end

  if not lobby and not keepTeams then
    GlobalChatMsg(Color(50, 220, 150), "Teams have been swapped")
  end
end

-- former sv_spectate.lua
local PlayerMeta = FindMetaTable("Player")

function PlayerMeta:CSpectate(mode, spectatee)
  mode = mode || OBS_MODE_IN_EYE
  self:Spectate(mode)
  if IsValid(spectatee) then
    self:SpectateEntity(spectatee)
    self.Spectatee = spectatee
  else
    self:SpectateEntity(Entity(-1))
    self.Spectatee = nil
  end

  self.SpectateMode = mode
  self.Spectating = true
  net.Start("spectating_status")
  net.WriteInt(self.SpectateMode || -1, 8)
  net.WriteEntity(self.Spectatee || Entity(-1))
  net.Send(self)
end

function PlayerMeta:UnCSpectate(mode, spectatee)
  self:UnSpectate()
  self.SpectateMode = nil
  self.Spectatee = nil
  self.Spectating = false
  net.Start("spectating_status")
  net.WriteInt(-1, 8)
  net.WriteEntity(Entity(-1))
  net.Send(self)
end

function PlayerMeta:IsCSpectating()
  return self.Spectating
end

function PlayerMeta:GetCSpectatee()
  return self.Spectatee
end

function PlayerMeta:GetCSpectateMode()
  return self.SpectateMode
end

function GM:SpectateThink()
  for k, ply in pairs(player.GetAll()) do
    if ply:IsCSpectating() && IsValid(ply:GetCSpectatee()) && (!ply.LastSpectatePosSet || ply.LastSpectatePosSet < CurTime()) then
      ply.LastSpectatePosSet = CurTime() + 0.25
      ply:SetPos(ply:GetCSpectatee():GetPos())
    end
  end
end

function GM:SpectateNext(ply, direction)
  direction = direction || 1
  local players = {}
  local index = 1
  for k, v in pairs(player.GetAll()) do
    if v != ply then
      -- can only spectate same team and alive
      if v:Alive() && (v:Team() == ply:Team() || ply:IsSpectator()) then
        table.insert(players, v)
        if v == ply:GetCSpectatee() then
          index = #players
        end
      end
    end
  end

  if #players > 0 then
    index = index + direction
    if index > #players then
      index = 1
    end

    if index < 1 then
      index = #players
    end

    local ent = players[index]
    if IsValid(ent) then
      if ent:IsPlayer() && ent:IsHunter() then
        ply:CSpectate(OBS_MODE_IN_EYE, ent)
      else
        ply:CSpectate(OBS_MODE_CHASE, ent)
      end
    else
      if IsValid(ply:GetRagdollEntity()) then
        if ply:GetCSpectatee() != ply:GetRagdollEntity() then
          ply:CSpectate(OBS_MODE_CHASE, ply:GetRagdollEntity())
        end
      else
        ply:CSpectate(OBS_MODE_ROAMING)
      end
    end
  else
    if IsValid(ply:GetRagdollEntity()) then
      if ply:GetCSpectatee() != ply:GetRagdollEntity() then
        ply:CSpectate(OBS_MODE_CHASE, ply:GetRagdollEntity())
      end
    else
      ply:CSpectate(OBS_MODE_ROAMING)
    end
  end
end

function GM:ChooseSpectatee(ply)
  if !ply.SpectateTime || ply.SpectateTime < CurTime() then
    if ply:KeyPressed(IN_JUMP) then
      if ply:GetCSpectateMode() != OBS_MODE_ROAMING && (ply:IsSpectator() || self.DeadSpectateRoam:GetBool()) then
        ply:CSpectate(OBS_MODE_ROAMING)
      end
    else
      local direction
      if ply:KeyPressed(IN_ATTACK) then
        direction = 1
      elseif ply:KeyPressed(IN_ATTACK2) then
        direction = -1
      end

      if direction then
        self:SpectateNext(ply, direction)
      end
    end
  end

  -- if invalid or dead
  if !IsValid(ply:GetCSpectatee()) && ply:GetCSpectateMode() != OBS_MODE_ROAMING then
    self:SpectateNext(ply)
  end
end
