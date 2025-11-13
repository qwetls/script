-- Constants
Roles = {
    ROLE_NONE = 0, 
    ROLE_VIP = 1, 
    ROLE_SUPER_VIP = 2,
    ROLE_MODERATOR = 3, 
    ROLE_ADMIN = 4,
    ROLE_COMMUNITY_MANAGER = 5, 
    ROLE_CREATOR = 6,
    ROLE_GOD = 7, 
    ROLE_DEVELOPER = 51
}

local ITEM_WL = getEnumItem("ITEM_WORLD_LOCK"):getID()
local ITEM_DL = getEnumItem("ITEM_DIAMOND_LOCK"):getID()
local ITEM_BGL = 7188 -- Hardcoded as in the original

SubscriptionRewards = {
    { modID = -2001, daily = { gems = 500, items = { { itemID = ITEM_WL, amount = 0 }, { itemID = ITEM_DL, amount = 0 } } } },
    { modID = -2002, daily = { gems = 500, items = { { itemID = ITEM_WL, amount = 0 }, { itemID = ITEM_DL, amount = 0 } } } },
    { modID = -2003, daily = { gems = 1000, items = { { itemID = ITEM_WL, amount = 0 }, { itemID = ITEM_DL, amount = 0 } } } },
    { modID = -2004, daily = { gems = 4000, items = { { itemID = ITEM_WL, amount = 0 }, { itemID = ITEM_DL, amount = 0 } } } },
    { modID = -2005, daily = { gems = 9600, items = { { itemID = ITEM_WL, amount = 1 }, { itemID = ITEM_DL, amount = 0 } } } },
}

RoleRewards = {
    NONE =   { { itemID = ITEM_WL, amount = 0 },  { itemID = ITEM_DL, amount = 0 } },
    VIP =    { { itemID = ITEM_WL, amount = 10 }, { itemID = ITEM_DL, amount = 0 } },
    SUPER_VIP = { { itemID = ITEM_WL, amount = 20 }, { itemID = ITEM_DL, amount = 0 } },
    MODERATOR = { { itemID = ITEM_WL, amount = 50 }, { itemID = ITEM_DL, amount = 0 } },
    ADMIN =  { { itemID = ITEM_WL, amount = 0 },  { itemID = ITEM_DL, amount = 1 } },
    COMMUNITY_MANAGER = { { itemID = ITEM_WL, amount = 0 },  { itemID = ITEM_DL, amount = 3 } },
    CREATOR = { { itemID = ITEM_WL, amount = 0 },  { itemID = ITEM_DL, amount = 5 } },
    GOD =    { { itemID = ITEM_WL, amount = 0 },  { itemID = ITEM_DL, amount = 6 } },
    DEVELOPER = { { itemID = ITEM_WL, amount = 0 },  { itemID = ITEM_DL, amount = 0 } },
}

-- Helper to format time
function formatTime(target, now)
    local seconds = target - now
    local days = math.floor(seconds / 86400)
    local hours = math.floor(seconds % 86400 / 3600)
    local minutes = math.floor(seconds % 3600 / 60)
    local secs = seconds % 60

    local parts = {}
    if days > 0 then table.insert(parts, days .. " day" .. (days > 1 and "s" or "")) end
    if hours > 0 then table.insert(parts, hours .. " hour" .. (hours > 1 and "s" or "")) end
    if minutes > 0 then table.insert(parts, minutes .. " min" .. (minutes > 1 and "s" or "")) end
    if secs > 0 then table.insert(parts, secs .. " sec" .. (secs > 1 and "s" or "")) end

    return #parts > 0 and table.concat(parts, " ") or "0s"
end

-- Shared logic for giving currency-based items
function giveItemsWithOverflow(player, itemID, amount)
    local price = itemID == ITEM_DL and amount * 100 or amount
    local bgl = math.floor(price / 10000)
    local dl = math.floor((price % 10000) / 100)
    local wl = price % 100

    local wlNow, dlNow, bglNow = player:getItemAmount(ITEM_WL), player:getItemAmount(ITEM_DL), player:getItemAmount(ITEM_BGL)
    local wlNew, dlNew, bglNew = wlNow + wl, dlNow + dl, bglNow + bgl

    -- Overflow logic
    if wlNew > 200 then
        wlNew = wlNew - 100
        dlNew = dlNew + 1
    end
    if dlNew > 200 then
        dlNew = dlNew - 100
        bglNew = bglNew + 1
    end
    if bglNew > 200 then
        player:onTalkBubble(player:getNetID(), "`4Inventory full.", 1)
        return false
    end

    player:changeItem(ITEM_WL, wlNew - wlNow, 0)
    player:changeItem(ITEM_DL, dlNew - dlNow, 0)
    player:changeItem(ITEM_BGL, bglNew - bglNow, 0)
    return true
end

-- Applies role rewards
function giveRoleRewards(player, rewardsList)
    local priority = { "GOD", "CREATOR", "COMMUNITY_MANAGER", "ADMIN", "MODERATOR", "SUPER_VIP", "VIP", "NONE" }

    for _, role in ipairs(priority) do
        if player:hasRole(Roles["ROLE_" .. role]) then
            for _, item in ipairs(RoleRewards[role]) do
                if item.amount > 0 and giveItemsWithOverflow(player, item.itemID, item.amount) then
                    table.insert(rewardsList, item.amount .. "x " .. getItem(item.itemID):getName())
                end
            end
            break
        end
    end
end

-- Cooldown mod
local dailyCommand = { command = "daily", roleRequired = Roles.ROLE_NONE, description = "This command gives you `$Random Item`` as a daily reward!" }
local cdModID = registerLuaPlaymod({ modID = -1001, modName = "Daily Reward Cooldown", onAddMessage = "Next reward tomorrow!", onRemoveMessage = "You can claim your daily reward again, use - /daily", iconID = 242 })
registerLuaCommand(dailyCommand)

-- Reward granting logic
function processDailyRewards(player)
    -- Check eligibility
    local isSubscribed = false
    for _, sub in ipairs(SubscriptionRewards) do
        if player:hasMod(sub.modID) then
            isSubscribed = true
            break
        end
    end

    local hasHigherRole = false
    for roleName, roleID in pairs(Roles) do
        if roleName ~= "ROLE_NONE" and player:hasRole(roleID) then
            hasHigherRole = true
            break
        end
    end

    if not isSubscribed and not hasHigherRole then
        player:onConsoleMessage("`4You need a subscription or higher role to claim daily rewards.")
        return
    end

    local rewards = {}

    -- Subscription-based rewards
    for _, sub in ipairs(SubscriptionRewards) do
        if player:hasMod(sub.modID) then
            if sub.daily.gems and sub.daily.gems > 0 then
                player:addGems(sub.daily.gems, 0, 1)
                table.insert(rewards, sub.daily.gems .. " gems")
            end
            for _, item in ipairs(sub.daily.items or {}) do
                if item.amount > 0 and giveItemsWithOverflow(player, item.itemID, item.amount) then
                    table.insert(rewards, item.amount .. "x " .. getItem(item.itemID):getName())
                end
            end
            break
        end
    end

    -- Role-based rewards
    giveRoleRewards(player, rewards)

    local text = #rewards > 0 and table.concat(rewards, ", ") or "no rewards"
    player:onTalkBubble(player:getNetID(), "`9You've claimed your daily rewards: `2" .. text .. "``", 0)

    -- Add cooldown until next PHT midnight
    local time = os.time()
    player:addMod(cdModID, 86400 - ((time + 28800) % 86400)) -- 8h offset
end


-- Command handler
onPlayerCommandCallback(function(_, player, command)
    if command == dailyCommand.command then
        if not player:hasRole(dailyCommand.roleRequired) then return false end

        if player:hasMod(cdModID) then
            local mod = player:getMod(cdModID)
            player:onConsoleMessage("`4Oops: `6You can claim `#daily reward`` again in `#" .. formatTime(mod:getExpireTime(), os.time()) .. "``.")
            return true
        end

        processDailyRewards(player)
        return true
    end
    return false
end)

-- World entry handler
onPlayerEnterWorldCallback(function(_, player)
    if player:hasMod(cdModID) then return true end

    local isSubscribed = false
    for _, sub in ipairs(SubscriptionRewards) do
        if player:hasMod(sub.modID) then
            isSubscribed = true
            break
        end
    end

    local hasHigherRole = false
    for roleName, roleID in pairs(Roles) do
        if roleName ~= "ROLE_NONE" and player:hasRole(roleID) then
            hasHigherRole = true
            break
        end
    end

    if isSubscribed or hasHigherRole then
        processDailyRewards(player)
    end

    return true
end)