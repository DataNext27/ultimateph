-- Automatically adds every sound found in:
--   sound/taunts/hunters/        and sound/taunts/props/
--   sound/taunts/<pack>/hunters/ and sound/taunts/<pack>/props/
-- Sounds already added by a .lua file are skipped.
local known = {}
for path in pairs(AllowedTauntSounds) do
  known[path:lower()] = true
end

local function addFolder(folder, pteam, category)
  local files = file.Find("sound/" .. folder .. "/*", "GAME")

  for _, name in ipairs(files or {}) do
    local path = folder .. "/" .. name

    if not known[path:lower()] then
      addTaunt(name, path, pteam, nil, {category})
    end
  end
end

addFolder("taunts/hunters", "hunters", "Auto Hunters")
addFolder("taunts/props", "props", "Auto Props")

local _, packs = file.Find("sound/taunts/*", "GAME")

for _, pack in ipairs(packs or {}) do
  addFolder("taunts/" .. pack .. "/hunters", "hunters", "Auto Hunters")
  addFolder("taunts/" .. pack .. "/props", "props", "Auto Props")
end