-- News script
print("(Loaded) News script for GrowSoft")

-- ===== Release Meta =====
local RELEASE_VERSION = "v0.2.0"
local RELEASE_DATE    = "Oct 11, 2025"
local CHANGELOG_URL   = "https://eps.xeyyzu.my.id/changelog"  -- ganti ke URL kamu

-- ===== Patch Notes (edit di sini) =====
-- tag: "NEW", "IMPROVED", "FIXED", "REMOVED", "COMING SOON"
local PATCH_NOTES = {
  { tag = "NEW",          text = "Introduced the `/market` command — list, browse, and purchase items via an integrated marketplace UI." },
  { tag = "NEW",          text = "Added `/exchange` feature — trade `#Lava Seeds`` into curated farmable blocks with confirmation dialog." },
  { tag = "NEW",          text = "Prisoner NPC arrives and is obsessed with `#Rare Locks`` — track him down!" },
  { tag = "NEW",          text = "Blessings Update — unlock various buffs using `#Soul Stones``." },
  { tag = "NEW",          text = "Gembot is waiting in `8GROWMINES`` with shiny gems for your `2Ores``." },
  { tag = "NEW",          text = "New premium items are now available in the `2Store``." },
  { tag = "COMING SOON",  text = "Fresh events and QoL features are shipping soon on `2%SERVER_NAME%`` — stay tuned!" },
}

-- tag -> style color
local TAG_STYLE = {
  ["NEW"]         = "`2NEW``",
  ["IMPROVED"]    = "`9IMPROVED``",
  ["FIXED"]       = "`#FIXED``",
  ["REMOVED"]     = "`4REMOVED``",
  ["COMING SOON"] = "`6COMING SOON``",
}

local function buildPatchNotes(serverName)
  local buf = {}
  for _, note in ipairs(PATCH_NOTES) do
    local tag = TAG_STYLE[note.tag] or "`#NOTE``"
    local text = note.text:gsub("%%SERVER_NAME%%", serverName or "Server")
    table.insert(buf, "add_label_with_icon|small|" .. tag .. ": " .. text .. "``|left|482|\n")
  end
  return table.concat(buf)
end

function onShowNews(player)
  local serverName = getServerName()
  local newsBanner = getNewsBanner()
  local newsBannerDimensions = getNewsBannerDimensions()
  local todaysDate = getTodaysDate()
  local todaysEvents = getTodaysEvents()
  local currentEventDescription = getCurrentEventDescription()
  local currentDailyEventDescription = getCurrentDailyEventDescription()
  local currentRoleDayDescription = getCurrentRoleDayDescription()
  local topWorld = getTopWorldByVisitors()

  local topWorldStr = (topWorld ~= nil)
    and ("add_button|warpwotd|`#World of the Week:`` `$" .. topWorld:getName() .. "``|noflags|0|0|\nadd_spacer|small|\n")
    or ""

  local patchBlock = buildPatchNotes(serverName)

  player:onDialogRequest(
    "set_default_color|`o\n" ..
    "add_label_with_icon|big|`wThe " .. serverName .. " Gazette``|left|5016|\n" ..
    "add_custom_button|game_title|image:" .. newsBanner .. ";image_size:" .. newsBannerDimensions .. ";width:0.5;state:disabled;|\n" ..
    "reset_placement_x|\n" ..

    -- ===== Version Header =====
    "add_textbox|`wRelease: ``" .. RELEASE_VERSION .. " `7(" .. RELEASE_DATE .. ")``|left|\n" ..
    "add_spacer|small|\n" ..

    "add_textbox|`w" .. todaysDate .. ": ``" .. todaysEvents .. "|left|\n" ..
    "add_spacer|small|\n" ..
    "add_textbox|" .. resetColor(currentEventDescription) .. "|left|\n" ..
    "add_textbox|" .. resetColor(currentDailyEventDescription) .. "|left|\n" ..
    "add_spacer|small|\n" ..

    -- ===== PATCH NOTES =====
    "add_label_with_icon|medium|`wPatch Notes``|left|6016|\n" ..
    patchBlock ..
    "add_spacer|small|\n" ..

    -- ===== Changelog Button =====
    -- Catatan: jika engine kamu support URL button, pakai add_url_button di bawah.
    -- Kalau tidak, ganti jadi add_button|view_changelog|... dan handle di onDialogCallback untuk open URL.
    "add_url_button|open_changelog|`wView Full Changelog``|" .. CHANGELOG_URL .. "|\n" ..
    "add_spacer|small|\n" ..

    "add_textbox|" .. resetColor(currentRoleDayDescription) .. "|\n" ..
    "add_spacer|small|\n" ..
    topWorldStr ..
    "add_label_with_icon|small|`8NOTE:`` This server is `#stable`` and never has rollback because of Anti-Rollback system.|left|4|\n" ..
    "add_spacer|small|\n" ..
    "add_label_with_icon|small|Need support? Type `$/discord`` or send in-game message to `pModerators````|left|482|\n" ..
    "add_spacer|small|\n" ..
    "add_button|rules|`wRules``|left|\n" ..
    "add_spacer|small|\n" ..
    "add_button|joinus|`wOK``|left|\n" ..
    "add_quick_exit|\n" ..
    "end_dialog|gazette|||"
  )
end

onPlayerLoginCallback(function(player)
  onShowNews(player)
end)

onPlayerCommandCallback(function(world, player, command)
  local cmd = command:lower()
  if cmd == "news" or cmd == "patch" or cmd == "patchnotes" then
    onShowNews(player)
    return true
  end
  return false
end)