--==============================================================--
-- 🧩 GrowSoft Maintenance Mode Script
-- 🛠️ Safe Webhook Delay (5s) + Role Restricted Access
-- ✨ Made by Krand
--==============================================================--

print("(Loaded) Maintenance mode for GrowSoft - 5s Webhook Delay (Sandbox Safe)")

local WEBHOOK_URL = "https://discord.com/api/webhooks/1431570062653001793/plVwIGZKuSR-5pD5mgjv4_JvzZgi774p6-OpzXlpDe0qTK4J2pUXrpSVrkmlnXdYVNfk"
local REQUIRED_ROLES = {51}
local WEBHOOK_DELAY_SEC = 5 -- delay before sending webhook

local maintenanceCommand = {
    command = "mt",
    roleRequired = 51,
    description = "Toggle or set maintenance mode"
}
registerLuaCommand(maintenanceCommand)

-- ✅ universal wait without os.clock or coroutine
local function wait(seconds)
    local start = (getTime and getTime()) or os.time()
    while (((getTime and getTime()) or os.time()) - start) < seconds do end
end

-- ✅ safe webhook sender
local function sendDiscordEmbed(title, description, color, mention)
    local payload = {
        embeds = { {
            title = title,
            description = description,
            color = color or 16734296,
            footer = { text = "NexTopia Maintenance System" }
        } }
    }
    if mention then
        payload.content = "<@&1422993122169716787>"
    end

    local jsonPayload = json.encode(payload)
    local headers = { ["Content-Type"] = "application/json" }

    print("[Maintenance] Waiting " .. WEBHOOK_DELAY_SEC .. "s before sending webhook...")
    wait(WEBHOOK_DELAY_SEC)

    if http and http.post then
        http.post(WEBHOOK_URL, headers, jsonPayload)
        print("[Maintenance] Webhook sent successfully.")
    else
        print("[Maintenance] HTTP not available — webhook skipped.")
    end
end

-- ✅ role check
local function hasRequiredRole(player)
    for _, role in ipairs(REQUIRED_ROLES) do
        if player:hasRole(role) then return true end
    end
    return false
end

-- ✅ lock server
local function lockServer(reason)
    for _, p in ipairs(getServerPlayers() or {}) do
        if not hasRequiredRole(p) then
            p:disconnect("Server is under maintenance. Please check back later.")
        end
    end
    local msg = string.format(
        "<@&1422993122169716787>\n# Server Status : **Maintenance**\n**Reason:** %s",
        reason or "No reason provided."
    )
    sendDiscordEmbed("🔧 Maintenance Mode Enabled", msg, 16753920, true)
end

-- ✅ unlock server
local function unlockServer()
    local msg = "<@&1422993122169716787>\n# Server Status : **UP**\nYou can play now! Thank you for waiting ❤️"
    sendDiscordEmbed("✅ Server Reopened", msg, 65280, true)
end

-- ✅ toggle maintenance
local function toggleMaintenance(player, reason)
    local maintenanceData = loadDataFromServer("maintenance_settings") or {}
    local isMaintenanceMode = maintenanceData.enabled or false

    if not isMaintenanceMode then
        maintenanceData.enabled = true
        maintenanceData.reason = reason or "No reason provided"
        saveDataToServer("maintenance_settings", maintenanceData)
        player:onConsoleMessage("`4Server locked for maintenance.`o")
        lockServer(maintenanceData.reason)
    else
        maintenanceData.enabled = false
        saveDataToServer("maintenance_settings", maintenanceData)
        player:onConsoleMessage("`2Server unlocked.`o")
        unlockServer()
    end
end

-- ✅ handle /maintenance command
onPlayerCommandCallback(function(world, player, fullCommand)
    local cmd, args = fullCommand:match("^(%S+)%s*(.*)")
    if cmd ~= "maintenance" then return false end

    if not hasRequiredRole(player) then
        player:onConsoleMessage("`4You don't have permission to use this command.`")
        return true
    end

    toggleMaintenance(player, args)
    return true
end)

-- ✅ kick non-admins on login if maintenance active
onPlayerLoginCallback(function(player)
    local maintenanceData = loadDataFromServer("maintenance_settings") or {}
    if maintenanceData.enabled and not hasRequiredRole(player) then
        player:sendVariant({
            "OnConsoleMessage",
            "`$Server is currently on maintenance, please check #server-status for updates.`"
        })
        player:disconnect()
        return true
    end
    return false
end)

--==============================================================--
-- ✅ Script loaded successfully | Made by Krand
--==============================================================--
