-- Discord Webhook URLs so put here yours
local webhookUrlGem = "https://discord.com/api/webhooks/1432314174356193333/j4VSKy9IQnZ56-qj0vot2L3Uogi4XG9xaQFYtqx9Bur72E5M12imks_8v0hi507pZ8Oq"
local webhookUrlXp = "https://discord.com/api/webhooks/1432314174356193333/j4VSKy9IQnZ56-qj0vot2L3Uogi4XG9xaQFYtqx9Bur72E5M12imks_8v0hi507pZ8Oq"

local embedConfig = {
    gem = {
        icon = "<:gemsevent:1378741987431153746>",
        infoIcon = "<:informationbox:1378743560274317434>",
        activeColor = 65280,    -- Green
        endColor = 16711680,    -- Red
    },
    xp = {
        icon = "<:xpevent:1378747000417292418>",
        activeColor = 65280,    -- Green  
        endColor = 16711680,    -- Red
    }
}

local function sendDiscordEmbed(webhookUrl, title, description, color, footerText, shouldMentionEveryone)
    local payload = {
        embeds = {
            {
                title = title,
                description = description,
                color = color,
                footer = {
                    text = footerText
                }
            }
        }
    }
    
    if shouldMentionEveryone then
        payload.content = "@everyone"
    end
    
    coroutine.wrap(function()
        local jsonData = json.encode(payload)
        local headers = {
            ["Content-Type"] = "application/json"
        }
        http.post(webhookUrl, headers, jsonData)
        print("Discord webhook sent successfully")
    end)()
end

-- Handle Gem Event notifications
local function handleGemEvent(world, player, multiplier)
    local config = embedConfig.gem
    
    if multiplier == 0 or multiplier == 1 then
        local title = string.format(
            "%s Gems Boost Event Ended %s", 
            config.icon, 
            config.icon
        )
        
        local description = "Thanks for participating, we will see you again soon!"
        
        sendDiscordEmbed(
            webhookUrlGem, 
            title, 
            description, 
            config.endColor, 
            "Event Announcement System", 
            false
        )
        
        player:onConsoleMessage("`2Event ended notification sent!``")
    else
        local title = string.format(
            "%s GEM EVENT STARTED %s", 
            config.icon, 
            config.icon
        )
        
        local description = string.format(
            "%s **%dx Gems Boost**\n\n" ..
            "%s During this time all gem drops are %dx! Breaking, Harvesting or even using consumables!\n" ..
            "%s Hurry up! This won't last forever!",
            config.icon,
            multiplier,
            config.infoIcon,
            multiplier,
            config.infoIcon
        )
        
        sendDiscordEmbed(
            webhookUrlGem, 
            title, 
            description, 
            config.activeColor, 
            "Event Announcement System", 
            true
        )
        
        player:onConsoleMessage(string.format(
            "`2Discord notification sent for %dx gem event!``", 
            multiplier
        ))
    end
end

-- Handle XP Event notifications
local function handleXpEvent(world, player, multiplier)
    local config = embedConfig.xp
    
    if multiplier == 0 or multiplier == 1 then
        local title = string.format(
            "%s Experience Boost Event Ended %s", 
            config.icon, 
            config.icon
        )
        
        local description = "Thanks for participating, we will see you again soon!"
        
        sendDiscordEmbed(
            webhookUrlXp, 
            title, 
            description, 
            config.endColor, 
            "Event Announcement System", 
            false
        )
        
        player:onConsoleMessage("`2Event ended notification sent!``")
    else
        local title = string.format(
            "%s XP EVENT STARTED %s", 
            config.icon, 
            config.icon
        )
        
        local description = string.format(
            "**All XP drops are now %dx**\n" ..
            "During this time all activities give %dx XP! Breaking, Harvesting, Fishing, Ghost Hunting or even using consumables!\n\n" ..
            "%s Hurry up! This won't last forever!",
            multiplier,
            multiplier,
            config.icon
        )
        
        sendDiscordEmbed(
            webhookUrlXp, 
            title, 
            description, 
            config.activeColor, 
            "Event Announcement System", 
            true
        )
        
        player:onConsoleMessage(string.format(
            "`2Discord notification sent for %dx XP event!``", 
            multiplier
        ))
    end
end

onPlayerCommandCallback(function(world, player, fullCommand)
    local command, args = fullCommand:match("^(%S+)%s*(.*)")
    
    if command:lower() == "gemevent" then
        local multiplier = tonumber(args:match("^(%d+)"))
        if multiplier then
            handleGemEvent(world, player, multiplier)
        end
        
    elseif command:lower() == "xpevent" then
        local multiplier = tonumber(args:match("^(%d+)"))
        if multiplier then
            handleXpEvent(world, player, multiplier)
        end
    end
    
    return false
end)