function GM:HUDPaint()
  self:DrawGameHUD()
  self:DrawRoundTimer()
end

function GM:HUDShouldDraw(name)
  if PHHudBlacklist[name] then 
    return 
  end

  return true
end

function GM:DrawGameHUD()
  local ply = LocalPlayer()
  
  if self:IsCSpectating() and IsValid(self:GetCSpectatee()) and self:GetCSpectatee():IsPlayer() then
    ply = self:GetCSpectatee()
  end

  self:DrawHealth(ply)

  if ply ~= LocalPlayer() then
    local col = team.GetColor(ply:Team())
    draw.SimpleText(ply:Nick(), "RobotoHUD-30", ScrW() / 2, ScrH() - ScreenScaleH(2), col, 1, 4)
  end

  local eyeTrace = ply:GetEyeTraceNoCursor()
  if GAMEMODE:HUDShouldDraw("PropHuntersPlayerNames") then
    -- draw names
    if IsValid(eyeTrace.Entity) and eyeTrace.Entity:IsPlayer() and eyeTrace.HitPos:Distance(eyeTrace.StartPos) < PHNameDistance then
      -- hunters can only see their teams names
      if not ply:IsHunter() or ply:Team() == eyeTrace.Entity:Team() then
        self.LastLooked = eyeTrace.Entity
        self.LookedFade = CurTime()
      end
    end

    if IsValid(self.LastLooked) and self.LookedFade + 2 > CurTime() then
      local name = self.LastLooked:Nick() or "error"
      local col = table.Copy(team.GetColor(self.LastLooked:Team()))
      col.a = (1 - (CurTime() - self.LookedFade) / 2) * 255
      draw.SimpleText(name, "RobotoHUD-20", ScrW() / 2, ScrH() / 1.85, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
  end

  if not LocalPlayer():Alive() or not LocalPlayer():IsProp() or (not self:GetGameState() == ROUND_HIDE and LocalPlayer():IsDisguised()) then
    return -- skip over the help text if not above conditions
  end

  -- prop help text
  surface.SetFont("RobotoHUD-15") -- set font for surface.GetTextSize later
  local fontSize = draw.GetFontHeight("RobotoHUD-15")
  local disguise = input.LookupBinding("attack") 
  local rotationLock = input.LookupBinding("menu_context")
  local tauntMenu = input.LookupBinding("gm_showspare1")

  if not disguise or not rotationLock or not tauntMenu then
    draw.SimpleText("UNBOUND!", "RobotoHUD-15", ScreenScale(4), ScrH() / 2, PHRed, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT)
    draw.SimpleText(" Please ensure +attack, +menu_context, and gm_showspare1 are bound!", "RobotoHUD-L15", ScreenScale(4) + surface.GetTextSize("UNBOUND!"), ScrH() / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT)
    draw.SimpleText("* MOUSE1, C, and F3 by default.", "RobotoHUD-L12", ScreenScale(4), ScrH() / 2 + fontSize, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT)
    return
  end
  
  local totalWidth = math.max(surface.GetTextSize(disguise), surface.GetTextSize(rotationLock), surface.GetTextSize(tauntMenu))
  
  draw.SimpleText(disguise, "RobotoHUD-15", ScreenScale(4) + totalWidth / 2, ScrH() / 2 - fontSize, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_LEFT)
  draw.SimpleText(" Disguise", "RobotoHUD-L15", ScreenScale(4) + totalWidth, ScrH() / 2 - fontSize, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT)
  
  draw.SimpleText(rotationLock, "RobotoHUD-15", ScreenScale(4) + totalWidth / 2, ScrH() / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_LEFT)
  draw.SimpleText(" Lock Rotation", "RobotoHUD-L15", ScreenScale(4) + totalWidth, ScrH() / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT)
  
  draw.SimpleText(tauntMenu, "RobotoHUD-15", ScreenScale(4) + totalWidth / 2, ScrH() / 2 + fontSize, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_LEFT)
  draw.SimpleText(" Taunt Menu", "RobotoHUD-L15", ScreenScale(4) + totalWidth, ScrH() / 2 + fontSize, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT)
end

function GM:DrawRoundTimer()
  if self:GetGameState() == ROUND_WAIT then
    local time = math.ceil(self.StartWaitTime:GetFloat() - self:GetStateRunningTime())
    if time > 0 then
      draw.SimpleText("Waiting for players to join", "RobotoHUD-25", ScrW() / 2, ScreenScaleH(4), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
      draw.SimpleText("Game starts in " .. tostring(time) .. " second" .. (time > 1 and "s" or ""), "RobotoHUD-15", ScrW() / 2, ScreenScaleH(4) + draw.GetFontHeight("RobotoHUD-25"), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    else
      draw.SimpleText("Not enough players to start", "RobotoHUD-25", ScrW() / 2, ScreenScaleH(4), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
      draw.SimpleText("Waiting for more players to join", "RobotoHUD-15", ScrW() / 2, ScreenScaleH(4) + draw.GetFontHeight("RobotoHUD-25"), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    return
  end

  if self:GetGameState() == ROUND_HIDE then
    local time = math.ceil(self.HidingTime:GetInt() - self:GetStateRunningTime())
    if time > 0 then
      draw.SimpleText("Hunters will be released in", "RobotoHUD-25", ScrW() / 2, ScreenScaleH(4), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
      draw.SimpleText(time, "RobotoHUD-50", ScrW() / 2, ScreenScaleH(4) + draw.GetFontHeight("RobotoHUD-25"), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    return
  end

  if self:GetGameState() ~= ROUND_SEEK then
    return
  end

  if self:GetStateRunningTime() < 2 then
    draw.SimpleText("GO!", "RobotoHUD-50", ScrW() / 2, ScreenScaleH(4), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    return
  end

  local settings = self:GetRoundSettings()
  local roundTime = settings.RoundTime or 5 * 60
  local time = tostring(math.max(0, roundTime - self:GetStateRunningTime()))
  draw.SimpleText("Round "..GAMEMODE.CurrentRound.."/"..GAMEMODE.RoundLimit:GetInt(), "RobotoHUD-L15", ScrW() / 2, ScreenScaleH(4), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
  draw.SimpleText(string.ToMinutesSeconds(time), "RobotoHUD-20", ScrW() / 2, ScreenScaleH(4) + draw.GetFontHeight("RobotoHUD-L15"), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

function GM:PreDrawHUD()
  if self:GetGameState() ~= ROUND_HIDE or not LocalPlayer():IsHunter() then
    return
  end
  
  cam.Start2D()
  surface.SetDrawColor(25, 25, 25, 255)
  surface.DrawRect(0, 0, ScrW(), ScrH())
  cam.End2D()
end

--former cl_killfeed.lua
local killFeedEvents = {}

local KILL_FEED_MESSAGE_TIMEOUT = 10 -- How long a message stays in the kill feed before starting to fade away.
local VISUALS_UPDATE_INTERVAL = 0.05 -- Tick speed of the visual update timer. Smaller number = smoother visuals.
local FADE_TIME = 1.5 -- How long it takes for an expiring kill feed message to fade away.

local NUM_FADE_TICKS = math.floor(FADE_TIME / VISUALS_UPDATE_INTERVAL)
local FADE_AMOUNT = math.floor(255 / NUM_FADE_TICKS)

local FONT = "RobotoHUD-15" -- Font used for kill feed messages.

function GM:ClearKillFeed()
  killFeedEvents = {}
end

-- This timer handles the visual updates for kill feed messages.
-- New messages are given a "slide in" effect wherein they slide in from off-screen.
-- Expiring messages are given a fade out effect.
timer.Create("ph_timer_kill_feed_visuals", VISUALS_UPDATE_INTERVAL, 0, function()
  for i, event in ipairs(killFeedEvents) do
    local finalPos = ScrW() - ScreenScaleH(4) - event.eventWidth
    -- Handle slide in effect.
    if event.new then
      -- The distance to slide in a single "frame" is going to be proportional to how much distance is
      -- left to the final position. This will be scaled up by 50% to make things go faster.
      local subtractAmt = math.floor((event.x - finalPos) * 0.5)
      -- Always move by at least one pixel.
      if subtractAmt < 1 then
        subtractAmt = 1
      end

      event.x = event.x - subtractAmt
      if event.x < finalPos then
        event.x = finalPos
        event.new = false
      end
    -- Handle the fade out effect.
    elseif event.entryTime + KILL_FEED_MESSAGE_TIMEOUT < CurTime() then
      if event.attackerName then
        event.attackerColor.a = event.attackerColor.a - FADE_AMOUNT
      end
      event.victimColor.a = event.victimColor.a - FADE_AMOUNT
      event.messageColor.a = event.messageColor.a - FADE_AMOUNT
      -- Remove message from the kill feed once it is completely transparent.
      if event.messageColor.a < 0 then
        table.remove(killFeedEvents, i)
      end
    end
  end
end)

net.Receive("ph_kill_feed_add", function(len)
  local event = net.ReadTable()
  event.entryTime = CurTime()
  event.new = true -- New events are events that are in the process of "sliding in" to view.

  -- Starting x position. Individual draw statements will be relative to this value.
  event.x = ScrW() - ScreenScaleH(4) -- This will be offscreen.

  -- Calculate the final width of the entire kill feed event.
  surface.SetFont(FONT)
  event.eventWidth = surface.GetTextSize(event.victimName) + surface.GetTextSize(" ") + surface.GetTextSize(event.message)
  if event.attackerName then
    event.eventWidth = event.eventWidth + surface.GetTextSize(event.attackerName) + surface.GetTextSize(" ")
  end

  -- New events will start at the top.
  event.y = ScreenScaleH(4)

  -- Shift existing events downward.
  for _, kfEvent in ipairs(killFeedEvents) do
    kfEvent.y = kfEvent.y + draw.GetFontHeight(FONT)
  end

  table.insert(killFeedEvents, event)
end)

local function drawKillFeedHUD()
  for _, event in ipairs(killFeedEvents) do
    local widthOffset = event.x

    -- If Murder: [Attacker] [Message] [Victim]
    -- If Suicide: [Victim] [Message]

    if event.attackerName then
      widthOffset = widthOffset + draw.SimpleText(event.attackerName .. " ", FONT, widthOffset, event.y, event.attackerColor)
    else
      widthOffset = widthOffset + draw.SimpleText(event.victimName .. " ", FONT, widthOffset, event.y, event.victimColor)
    end

    widthOffset = widthOffset + draw.SimpleText(event.message .. (event.attackerName and " " or ""), FONT, widthOffset, event.y, event.messageColor)

    if event.attackerName then
      draw.SimpleText(event.victimName, FONT, widthOffset, event.y, event.victimColor)
    end
  end
end

hook.Add("HUDPaint", "ph_kill_feed_hud_paint", drawKillFeedHUD)

-- former cl_aimlaser.lua
local beamMat = Material("ultimateph/aim_laser")
local ray_color = PHGreen
local ray_width = 6

local dotMat = Material("ultimateph/aim_dot")
local dot_color = color_white

local hunters_aim = {}

function GM:PostDrawTranslucentRenderables()
  hunters_aim = {}
  self:GetHuntersAim()

  -- When "ph_hunter_aim_laser" set to 0, nobody can see the beam
  -- set to 1 == spectator only, set to 2 == props and spectator
  -- Also, we don't want the hunters to see the ray, to prevent eventual visual bugs
  local visibility = GetConVar("ph_hunter_aim_laser"):GetInt()

  if visibility == 0 or (visibility == 1 and not LocalPlayer():IsSpectator()) or (visibility == 2 and not (LocalPlayer():IsSpectator() or LocalPlayer():IsProp()))  then 
    return 
  end
  
  for _, h_aim in pairs(hunters_aim) do
    render.SetMaterial(beamMat)
    render.DrawBeam(h_aim.eye_pos, h_aim.looking.HitPos, ray_width, 0, 1, ray_color)

    render.SetMaterial(dotMat)
    local size = math.random(8, 16)
    render.DrawQuadEasy(h_aim.looking.HitPos + h_aim.looking.HitNormal, h_aim.looking.HitNormal, size, size, dot_color, 0)
  end
end

function GM:GetHuntersAim()
  for _, ply in ipairs(player.GetAll()) do
    if not ply:IsHunter() then
      continue
    end

    local t = {}
    t.eye_pos = ply:EyePos()
    t.looking = ply:GetEyeTrace()
    table.insert(hunters_aim, t)
  end
end

local polyTex = surface.GetTextureID("VGUI/white.vmt")

local function drawPoly(x, y, w, h, percent)
  local points = 40
  if percent > 0.5 then
    local vertexes = {}
    local hpoints = points / 2
    local base = math.pi * 1.5
    local mul = 1 / hpoints * math.pi
    for i = (1 - percent) * 2 * hpoints, hpoints do
      table.insert(vertexes, {x = x + w / 2 + math.cos(i * mul + base) * w / 2, y = y + h / 2 + math.sin(i * mul + base) * h / 2})
    end

    table.insert(vertexes, {x = x + w / 2, y = y + h})
    table.insert(vertexes, {x = x + w / 2, y = y + h / 2})

    surface.SetTexture(polyTex)
    surface.DrawPoly(vertexes)
  end

  local vertexes = {}
  local hpoints = points / 2
  local base = math.pi * 0.5
  local mul = 1 / hpoints * math.pi
  local p = 0
  if percent < 0.5 then
    p = (1 - percent * 2)
  end

  for i = p * hpoints, hpoints do
    table.insert(vertexes, {x = x + w / 2 + math.cos(i * mul + base) * w / 2, y = y + h / 2 + math.sin(i * mul + base) * h / 2})
  end
  table.insert(vertexes, {x = x + w / 2, y = y})
  table.insert(vertexes, {x = x + w / 2, y = y + h / 2})

  surface.SetTexture(polyTex)
  surface.DrawPoly(vertexes)
end

function GM:DrawHealth(ply)
  local x = 20
  local w, h = math.ceil(ScrW() * 0.09), 80
  h = w
  local y = ScrH() - 20 - h
  local ps = 0.05

  surface.SetDrawColor(50, 50, 50, 180)
  drawPoly(x, y, w, h, 1)

  render.ClearStencil()
  render.SetStencilEnable(true)
  render.SetStencilFailOperation(STENCILOPERATION_KEEP)
  render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
  render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
  render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
  render.SetStencilWriteMask(1)
  render.SetStencilTestMask(1)
  render.SetStencilReferenceValue(1)
  render.SetBlend(0)
  render.OverrideDepthEnable(true, false)

  surface.SetDrawColor(26, 120, 245, 1)
  drawPoly(x + w * ps, y + h * ps, w * (1 - 2 * ps), h * (1 - 2 * ps), 1)

  render.SetStencilEnable(true)
  render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
  render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
  render.SetStencilReferenceValue(1)

  local health = ply:Health()
  local maxhealth = math.max(health, ply:GetHMaxHealth())
  local nh = math.Round((h - ps * 2) * math.Clamp(health / maxhealth, 0, 1))
  local tcol = table.Copy(team.GetColor(ply:Team()))
  tcol.a = 150
  surface.SetDrawColor(tcol)
  surface.DrawRect(x, y + h - ps - nh, w, nh)

  draw.SimpleText(math.Round(health) .. "", "RobotoHUD-25", x + w / 2, y + h / 2, color_white, 1, 1)

  render.SetStencilEnable(false)
  render.SetStencilWriteMask(0)
  render.SetStencilReferenceValue(0)
  render.SetStencilTestMask(0)
  render.SetStencilEnable(false)
  render.OverrideDepthEnable(false)
  render.SetBlend(1)

  cam.IgnoreZ(false)

  if ply:IsDisguised() && ply:DisguiseRotationLocked() then
    local fg = draw.GetFontHeight("RobotoHUD-15")
    draw.ShadowText("ROTATION", "RobotoHUD-15", x + w + 20, y + h / 2 - fg / 2, color_white, 0, 1)
    draw.ShadowText("LOCK", "RobotoHUD-15", x + w + 20, y + h / 2 + fg / 2, color_white, 0, 1)
  end
end
