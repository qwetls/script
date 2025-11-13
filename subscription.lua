-- Define subscription mods
subscriptionMods = {
    {
        modID = -2001, 
        modName = "1 Day Free Subscription", 
        iconID = 9266, 
        days = 1,
        tokenEnum = "ITEM_1DAY_FREE_SUBSCRIPTION_TOKEN", 
        onAddMessage = "You have Subscribed For 1 Day", 
        onRemoveMessage = "Your Subscription has Expired"
    },
    {
        modID = -2002, 
        modName = "3 Day Free Subscription", 
        iconID = 6856, 
        days = 3,
        tokenEnum = "ITEM_3DAY_FREE_SUBSCRIPTION_TOKEN", 
        onAddMessage = "You have Subscribed For 3 Days", 
        onRemoveMessage = "Your Subscription has Expired"
    },
    {
        modID = -2003, 
        modName = "14 Day Free Subscription", 
        iconID = 6858, 
        days = 14,
        tokenEnum = "ITEM_14DAY_FREE_SUBSCRIPTION_TOKEN", 
        onAddMessage = "You have Subscribed For 14 Days", 
        onRemoveMessage = "Your Subscription has Expired"
    },
    {
        modID = -2004, 
        modName = "30 Day Premium Subscription", 
        iconID = 6860, 
        days = 30,
        tokenEnum = "ITEM_30DAY_PREMIUM_SUBSCRIPTION_TOKEN", 
        onAddMessage = "You have Subscribed For 30 Days", 
        onRemoveMessage = "Your Subscription has Expired"
    },
    {
        modID = -2005, 
        modName = "365 Day Premium Subscription", 
        iconID = 6862, 
        days = 365,
        tokenEnum = "ITEM_365DAY_PREMIUM_SUBSCRIPTION_TOKEN", 
        onAddMessage = "You have Subscribed For 365 Days", 
        onRemoveMessage = "Your Subscription has Expired"
    },
}

-- Setup registry tables
local registeredSubscriptionMods = {}
local subscriptionModIDsList = {}
local itemIDToModData = {}

for _, modData in ipairs(subscriptionMods) do
    local regID = registerLuaPlaymod(modData)
    registeredSubscriptionMods[modData.modID] = regID
    table.insert(subscriptionModIDsList, regID)

    local itemEnum = getEnumItem(modData.tokenEnum)
    if itemEnum then
        itemIDToModData[itemEnum:getID()] = modData
    end
end

-- Utility: Get seconds till midnight PHT
local function getSecondsUntilMidnightPHT()
    local phtTime = os.time() + 8 * 3600
    return 86400 - (phtTime % 86400)
end

-- Utility: Add cooldown mod until next PHT midnight
local function addDailyCooldownMod(player, modID)
    local phtTime = os.time() + 8 * 3600
    local remaining = 86400 - (phtTime % 86400)
    player:addMod(modID, remaining)
end

-- Reward logic
local function handleSubscriptionRewards(player, modData)
    for _, reward in ipairs(SubscriptionRewards) do
        if reward.modID == modData.modID then
            local messages = {}

            -- Gems
            if reward.daily.gems and reward.daily.gems > 0 then
                player:addGems(reward.daily.gems, 0, 1)
                table.insert(messages, reward.daily.gems .. " gems")
            end

            -- Items
            if reward.daily.items then
                for _, item in ipairs(reward.daily.items) do
                    if item.amount and item.amount > 0 then
                        giveItemsWithOverflow(player, item.itemID, item.amount)
                        local itemName = getItem(item.itemID):getName()
                        table.insert(messages, item.amount .. "x " .. itemName)
                    end
                end
            end

            -- Cooldown check
            if not player:hasMod(cdModID) then
                giveRoleRewards(player, messages)
                addDailyCooldownMod(player, cdModID)
            end

            -- Message
            if #messages > 0 then
                player:onTalkBubble(player:getNetID(), "`9You've claimed your daily rewards: `2" .. table.concat(messages, ", ") .. "``", 0)
            end
            break
        end
    end
end

-- Consumable handler
onPlayerConsumableCallback(function(world, player, tile, clickedPlayer, itemID)
    local modData = itemIDToModData[itemID]
    if not modData then return false end

    if not clickedPlayer or clickedPlayer:getUserID() ~= player:getUserID() then
        player:onTalkBubble(player:getNetID(), "`wMust be used on yourself.``", 1)
        return true
    end

    for _, mod_id in ipairs(subscriptionModIDsList) do
        if player:hasMod(mod_id) then
            player:onTalkBubble(player:getNetID(), "`wYou already have an active subscription.``", 1)
            return true
        end
    end

    if not player:changeItem(itemID, -1, 0) then return false end

    -- Add mod for duration
    local duration = getSecondsUntilMidnightPHT() + 86400 * (modData.days - 1)
    player:addMod(registeredSubscriptionMods[modData.modID], duration)

    -- Give rewards
    handleSubscriptionRewards(player, modData)

    -- Show effect + stats
    world:useItemEffect(player:getNetID(), itemID, player:getNetID(), 0)
    player:updateStats(world, PlayerStats.ConsumablesUsed, 1)
    return true
end)

-- Unsubscribe dialog
local function unsub(player)
    return table.concat({
        "set_default_color|`o",
        "add_label_with_icon|big|`9Unsubscribe``|left|6802|",
        "reset_placement_x|",
        "add_spacer|small|",
        "add_custom_textbox| `oAre you sure you want to unsubscribe?|size:medium|left|",
        "add_spacer|medium|",
        "add_button|yes|Yes|",
        "end_dialog|unsub|Nevermind||"
    }, "\n")
end

-- Dialog callback
onPlayerDialogCallback(function(_, player, data)
    if data.dialog_name == "unsub" and data.buttonClicked == "yes" then
        for _, mod_id in ipairs(subscriptionModIDsList) do
            if player:hasMod(mod_id) then
                player:removeMod(mod_id, 1)
                break
            end
        end
    end
end)

-- Command to open unsubscribe dialog
registerLuaCommand({
    command = "unsubscribe",
    roleRequired = Roles.ROLE_NONE,
    description = "Removes all subscriptions."
})

onPlayerCommandCallback(function(world, player, command)
    if command == "unsubscribe" then
        for _, mod_id in ipairs(subscriptionModIDsList) do
            if player:hasMod(mod_id) then
                player:onDialogRequest(unsub(player))
                return true
            end
        end
        player:onConsoleMessage("`wYou're not currently subscribed to anything.``")
        return true
    end
    return false
end)
