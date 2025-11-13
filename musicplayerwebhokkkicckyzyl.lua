print("(loaded) Music stream platform successfully load! No errors.")
print("(loaded) Made by kyzyllllll truely Modified ICC.")

local WEBHOOK_URL = "INPUT_WEBHOOK_URL" -- Must copy webhook url thru channel setting and integration
local PAYLOAD_HOOK_ICC = 5
local commandName = "music"

-- Configurable music must it select in resource manager first and compress it by using mp3 compressor

local categorizedSongs = {
    ["`$Relapsenation"] = {
        {name = "`$Multo - Cup of joe", path = "audio/server_128/multo.mp3"}
    },

    ["`oInternational"] = {
        {name = "`oAutumn - Niki", path = "audio/server_128/autumn.mp3"}
    },
}

local musicCommandData = {
    command = "music",
    roleRequired = 2, -- Role id you can adjust it to your desire
    description = "Better variety. No commercial interruptions like other services. Artists you know and love!"
}

registerLuaCommand(musicCommandData)

local function debug(seconds)
    local start = (getTime and getTime()) or os.time()
    while (((getTime and getTime()) or os.time()) - start) < seconds do end
end

local function sendDiscordEmbed(title, description, color, mention)
    local payload = {
        embeds = { {
            title = title,
            description = description,
            color = color or 16734296,
            footer = { text = "💻 Kyzylllllllllll Hook Icc" }
        } }
    }
    if mention then
        payload.content = "@everyone" -- if you don't want mention all then make it ""
    end

    local jsonPayload = json.encode(payload)
    local headers = { ["Content-Type"] = "application/json" }

    print("[Podcast] Waiting " .. PAYLOAD_HOOK_ICC .. "s before sending payload...")
    debug(PAYLOAD_HOOK_ICC)

    if http and http.post then
        http.post(WEBHOOK_URL, headers, jsonPayload)
        print("[Music] Webhook sent successfully.")
    else
        print("[Music] HTTP not available — webhook skipped.")
    end
end

local function showCategoryMenu(player)
    local dialog = "set_bg_color|245,60,24,80\nset_border_color|245,5,5,110|\n"
    dialog = dialog .. "add_label_with_icon|big|`9Music Playlist|left|10518|\n"
    dialog = dialog .. "add_spacer|small|\n"
    dialog = dialog .. "add_textbox|`2Select a music category :|left|\n"
    dialog = dialog .. "add_spacer|small|\n"

    local sortedCategories = {}
    for category in pairs(categorizedSongs) do
        table.insert(sortedCategories, category)
    end
    table.sort(sortedCategories)

    for _, category in ipairs(sortedCategories) do
        dialog = dialog .. "add_button|category_" .. category .. "|" .. category .. "|noflags|0|0|\n"
    end

    dialog = dialog .. "add_spacer|small|\n"
    dialog = dialog .. "add_button|stop_music|Stop Music|noflags|0|0|\n"
    dialog = dialog .. "add_quick_exit|\n"
    dialog = dialog .. "end_dialog|music_categories||\n"

    player:onDialogRequest(dialog)
end

local function showSongsForCategory(player, category)
    local songs = categorizedSongs[category]
    if not songs then return end

    local dialog = "set_default_color|`o\n"
    dialog = dialog .. "add_label_with_icon|big|`9" .. category .. " Songs|left|14892|\n"
    dialog = dialog .. "add_textbox|Select a song to play:|left|\n"
    dialog = dialog .. "add_spacer|small|\n"

    for i, song in ipairs(songs) do
        dialog = dialog .. "add_button|play_" .. category .. "_" .. i .. "|" .. song.name .. "|noflags|0|0|\n"
    end

    dialog = dialog .. "add_spacer|small|\n"
    dialog = dialog .. "add_button|music_main|Back to Categories|noflags|0|0|\n"
    dialog = dialog .. "end_dialog|music_songs_" .. category .. "|Cancel||\n"

    player:onDialogRequest(dialog)
end

local function stopMusic(player)
    player:sendAction("action|play_music\nfile|audio/blank.mp3\ndelayMS|0")
    player:onConsoleMessage("`oMusic stopped.")
    local name = string.format(
        "Music stopped by " .. player:getName() .. "|\n"
    )
    sendDiscordEmbed("🎶 Music is stopped ", name, 16753920, true)
end

onPlayerCommandCallback(function(_, player, command)
    if command == "music" then
        showCategoryMenu(player)
        return true
    end
    return false
end)

onPlayerDialogCallback(function(world, player, data)
    local dialog = data.dialog_name
    local button = data.buttonClicked
    if not dialog or not button then return false end

    if dialog == "music_categories" then
        if button == "stop_music" then
            stopMusic(player)
            return true
        end
        if button:match("^category_") then
            showSongsForCategory(player, button:sub(10))
            return true
        end
    elseif button == "music_main" then
        showCategoryMenu(player)
    elseif dialog:match("^music_songs_") then
        for category, songs in pairs(categorizedSongs) do
            if button:match("^play_" .. category .. "_") then
                local index = tonumber(button:match("^play_" .. category .. "_(%d+)$"))
                if index and songs[index] then
                    local song = songs[index]
                    player:sendAction("action|play_music\nfile|" .. song.path .. "\ndelayMS|0")
                    player:onConsoleMessage("`$Now playing : " .. song.name .. " `2(Podcast)")
                    local name = string.format(
                        "Music play by " .. player:getCleanName() .. "|\n",
                        "",
                        "Play Music via /" .. commandName .. " in game |\n"
                    )
                    sendDiscordEmbed("🎶 Music now playing : " .. song.name .. "", name, 16753920, true)
                    print("(loaded) Music is now playing!")
                    return true
                end
            end
        end
        return true
    end
    return false
end)