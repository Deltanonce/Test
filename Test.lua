-- set_debug_flags.lua
-- Change les flags comme DEBUG, DISABLE_ACSDK, etc. partout dans l'environnement.

-- ========= CONFIG =========
local FLAGS_TO_SET = {
  DEBUG                   = true,
  DISABLE_ACSDK           = true,
  ENABLE_DEBUG_PRINT      = true,
  ENABLE_FORCE_SHOW_GM    = true,
  FORCE_OPEN_DEBUG_SHORTCUT = true,
  GM_IS_OPEN_GUIDE        = true,
  GM_USE_PUBLISH          = true,
  acsdk_info_has_inited   = false,
}

local MAX_DEPTH = 10
local ROOT = rawget(_G, "DUMP_ROOT") or package.loaded
local ROOT_NAME = rawget(_G, "DUMP_ROOT_NAME") or "ROOT"

-- ========= LOGIC =========
local visited = setmetatable({}, { __mode = "k" })
local rawget, rawset, type, tostring = rawget, rawset, type, tostring
local next, pcall = next, pcall

local function modify_flags(tbl, path, depth)
  if depth > MAX_DEPTH then return end
  if visited[tbl] then return end
  visited[tbl] = true

  for k, _ in next, tbl do
    local ok, v = pcall(rawget, tbl, k)
    if not ok then goto continue end

    if type(k) == "string" and FLAGS_TO_SET[k] ~= nil then
      local old_val = tostring(v)
      rawset(tbl, k, FLAGS_TO_SET[k])
      print(string.format("[✓] %s%s = %s → %s", path, k, old_val, tostring(FLAGS_TO_SET[k])))
    end

    if type(v) == "table" then
      local child_path = string.format("%s%s.", path, tostring(k))
      modify_flags(v, child_path, depth + 1)
    end

    ::continue::
  end
end

-- ========= EXECUTION =========
print("[Test.lua] Starting flag modification...")
modify_flags(ROOT, ROOT_NAME .. ".", 0)
print("[OK] Modification des flags terminée.")

-- ========= GM FUNCTIONS =========
print("[Test.lua] Activating GM features...")

-- Open GM Combat Training Menu
local function open_combat_menu()
  local ok, err = pcall(function()
    local gm_combat = package.loaded["hexm.client.debug.gm.gm_commands.gm_combat"]
    if not gm_combat then
      error("GM combat module not loaded yet - inject earlier?")
    end
    gm_combat.gm_open_combat_train()
  end)
  if ok then
    print("[✓] Combat Training Menu OPENED")
  else
    print(string.format("[✗] Combat Menu ERROR: %s", tostring(err)))
  end
end

-- Invincibility (god mode)
local function toggle_invincible(enabled)
  local ok, err = pcall(function()
    local gm_combat = package.loaded["hexm.client.debug.gm.gm_commands.gm_combat"]
    if not gm_combat then
      error("GM combat module not loaded yet - inject earlier?")
    end
    gm_combat.gm_set_invincible(enabled and 1 or nil)
  end)
  if ok then
    print(string.format("[✓] Invincibility %s", enabled and "ENABLED" or "DISABLED"))
  else
    print(string.format("[✗] Invincibility ERROR: %s", tostring(err)))
  end
end

-- Execute GM functions
open_combat_menu()
toggle_invincible(true)

-- To disable invincibility, change true to false above and re-inject

print("[Test.lua] Script completed! Check in-game for results.")