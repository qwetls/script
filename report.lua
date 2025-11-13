print("Loading report script...")

local webhookURL = "https://discord.com/api/webhooks/1432314759218335774/HbNR8UEfnSUmhVckcbrZitJXZ5eaTbc9k5dm0_n9lJci0eDU5t3tWWEHE_z4ucOz2INH"

local Roles = {
    ROLE_NONE = 0,
    ROLE_MODERATOR = 3
}

registerLuaCommand({
    command = "report",
    roleRequired = Roles.ROLE_NONE,
    description = "Reports a world, player, or an issue to moderators."
})

local function cleanLowName(name)
    name = name:lower():gsub("`.", "")
    name = name:gsub("^@", "")
    name = name:gsub("%b[]", "")
    name = name:gsub("^dr%.", "")
    name = name:gsub(" of legend", "")
    name = name:gsub("_%d+$", "")
    name = name:gsub("%s+", "")
    return name
end

local function findPlayer(name)
    local target = cleanLowName(name)
    for _, player in ipairs(getServerPlayers()) do
        if cleanLowName(player:getName()) == target then
            return player
        end
    end
    return nil
end

local function cleanName(name)
    name = name:gsub("`.", "")
    name = name:gsub("^@", "")
    name = name:gsub("%b[]", "")
    name = name:gsub("^Dr%.", "")
    name = name:gsub(" of Legend", "")
    name = name:gsub("_%d+$", "")
    name = name:gsub("%s+", "")
    return name
end

local function buildReportDialog()
    local dialog =
        "set_default_color|`o\n"..
        "add_label_with_icon|big|``Report``|left|3732|\n"..
        "add_spacer|small|\n"..
        "add_textbox|`oWhat would you like to report?``|left|\n"..
        "add_checkbox|reportPlayer|`wPlayer``|0|\n"..
        "add_checkbox|reportWorld|`wWorld``|0|\n"..
        "add_button|continueReport|`wContinue|noflags|0|0|\n"..
        "end_dialog|reportDialog|Cancel||"
    return dialog
end

local function buildReport2Dialog()
    local dialog2 =
        "set_default_color|`o\n"..
        "add_label_with_icon|big|``Report World``|left|3732|\n"..
        "add_text_input|reportMessage|`oReason:``||250|\n"..
        "add_textbox|`1If you are sure you want to report your concern, click Report below!``|left|\n"..
        "add_button|submitReport|`wReport|noflags|0|0|\n"..
        "end_dialog|reportDialog2|Cancel||"
    return dialog2
end

local function buildReportPlayerDialog()
    local dialog3 =
        "set_default_color|`o\n"..
        "add_label_with_icon|big|``Report Player``|left|3732|\n"..
        "add_text_input|reportedName|`oGrowID:||250|\n"..
        "add_spacer|small|\n"..
        "add_text_input|reportMessage|`oReason:``||250|\n"..
        "add_textbox|`1If you are sure you want to report your concern, click Report below!``|left|\n"..
        "add_button|submitReport|`wReport|noflags|0|0|\n"..
        "end_dialog|reportPlayerDialog|Cancel||"
    return dialog3
end

onPlayerCommandCallback(function(_, player, fullCommand)
    local command = fullCommand:match("^(%S+)")

    if command ~= "report" then return false end

    if not player:hasRole(Roles.ROLE_NONE) then return false end

    if player:getMod(0) then
        player:onConsoleMessage("`4Oops: `oYou can't report if you are `4silenced`o.")
    else
        player:onDialogRequest(buildReportDialog())
        return true
    end
    return true
end)

onPlayerDialogCallback(function(_, player, data)
    local dialogName = data["dialog_name"]
    local button = data["buttonClicked"]

    if dialogName == "reportDialog" and button == "continueReport" then
        local isPlayerReport = data["reportPlayer"] == "1"
        local isWorldReport = data["reportWorld"] == "1"

        if not isPlayerReport and not isWorldReport then
            player:onConsoleMessage("`4Oops: `oSelect at least one type of report.")
            player:onTalkBubble(player:getNetID(), "`4Oops! `wI must select at least one type of report.", 0)
            return true
        end

        if isPlayerReport and isWorldReport then
            player:onConsoleMessage("`4Oops: `oYou can only select one type of report.")
            player:onTalkBubble(player:getNetID(), "`4Oops! `wI can only select one type of report.", 0)
            return true
        end

        if isPlayerReport then
            player:onDialogRequest(buildReportPlayerDialog())
        else
            player:onDialogRequest(buildReport2Dialog())
            return true
        end
        return true
    end

    if dialogName == "reportDialog2" and button == "submitReport" then
        local reason = data["reportMessage"] or ""

        if reason == "" then
            player:onConsoleMessage("`4Oops: `oYou must provide a valid reason for your report.")
            player:onTalkBubble(player:getNetID(), "`4Oops! `wI must provide a valid reason for my report.", 0)
            return true
        end

        local user = cleanName(player:getName())
        local worldName = player:getWorldName()

        for _, mod in ipairs(getServerPlayers()) do
            if mod:hasRole(Roles.ROLE_MODERATOR) then
                mod:onConsoleMessage("`4** [REPORT] from (`w"..user.."`4 (ID: `w"..tostring(player:getUserID()).."`4)) in [`$"..worldName.."`4] ** : `o"..reason.."``")
                mod:playAudio("siren.wav")
            end
        end

        player:onConsoleMessage("`oYour report has been `2submitted `oto moderators.``")
        player:onTalkBubble(player:getNetID(), "`wReport has been `2submitted `wto moderators.", 0)

        local payload = {
            embeds = {{
                title = "📢 Reported World",
                description = "World "..worldName.." has been reported.",
                color = 16731392,
                fields = {
                    {name = "Reason", value = reason, inline = false},
                    {name = "Report by", value = cleanName(player:getName()).." (ID: "..tostring(player:getUserID())..")", inline = false}
                }
            }}
        }

        coroutine.wrap(function()
            local data = json.encode(payload)
            http.post(
                webhookURL,
                {["Content-Type"] = "application/json"},
                data
            )
        end)()
        return true
    end

    if dialogName == "reportPlayerDialog" and button == "submitReport" then
        local name = data["reportedName"] or ""
        local reason = data["reportMessage"] or ""

        if name == "" then
            player:onConsoleMessage("`4Oops: `oYou must provide the `wGrowID `oof the player you are reporting.")
            player:onTalkBubble(player:getNetID(), "`4Oops! `wI must provide the `wGrowID `wof the player I am reporting.", 0)
            return true
        end

        local user = cleanName(player:getName())
        local target = findPlayer(cleanLowName(name))

        if not target then
            player:onConsoleMessage("`4Oops: `w"..name.." `odoes not exist or is not online.")
            player:onTalkBubble(player:getNetID(), "`4Oops! `w"..name.." does not exist or is not online.", 0)
            return true
        end

        if reason == "" then
            player:onConsoleMessage("`4Oops: `oYou must provide a valid reason for your report.")
            player:onTalkBubble(player:getNetID(), "`4Oops! `wI must provide a valid reason for my report.", 0)
            return true
        end

        for _, mod in ipairs(getServerPlayers()) do
            if mod:hasRole(Roles.ROLE_MODERATOR) then
                mod:onConsoleMessage("`4** [REPORT] from (`w"..user.."`4 (ID: `w"..tostring(player:getUserID()).."`4)) player [`$"..cleanName(target:getName()).."`4 (ID: `$"..tostring(target:getUserID()).."`4) ] ** : `o"..reason.."``")
                mod:playAudio("siren.wav")
            end
        end

        player:onConsoleMessage("`oYour report has been `2submitted `oto moderators.``")
        player:onTalkBubble(player:getNetID(), "`wReport has been `2submitted `wto moderators.", 0)

        local payload = {
            embeds = {{
                title = "📢 Reported Player",
                description = "Player "..cleanName(target:getName()).." (ID: "..tostring(target:getUserID())..") has been reported.",
                color = 16731392,
                fields = {
                    {name = "Reason", value = reason, inline = false},
                    {name = "Report by", value = cleanName(player:getName()).." (ID: "..tostring(player:getUserID())..")", inline = false}
                }
            }}
        }

        coroutine.wrap(function()
            local data = json.encode(payload)
            http.post(
                webhookURL,
                {["Content-Type"] = "application/json"},
                data
            )
        end)()
        return true
    end
    return false
end)