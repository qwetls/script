print("(Loaded) Fish Selling System by Paboz")

local PFS_COMMANDS = {"sellfish", "sf"}
local PFS_ADMIN_COMMAND = "fishadmin"

local pfs_lock_ids = {
    WL = 242, DL = 1796, BGL = 7188, BBGL = 20628
}

local pfs_config = {
    EVENT_ACTIVE = false,
    EVENT_MULTIPLIER = 2,
    FISH_WORLD = "FISHING",
    WARP_BUTTON_ENABLED = true,
    SAVE_KEY = "PABOZ_SELLFISH_CONFIG_V6_FLAT",
    tier_count = 3,
    tier_1_min = 1, tier_1_max = 50, tier_1_price = 5,
    tier_2_min = 51, tier_2_max = 100, tier_2_price = 12,
    tier_3_min = 101, tier_3_max = 250, tier_3_price = 25
}
local Roles = {
    ROLE_DEVELOPER = 51,
    ROLE_DEFAULT = 0
}

local pfs_sessionState = {}
local pfs_autoSellCatch = {}
local pfs_autoSellPickup = {}
local pfs_FISH_ACTION_TYPE = 64

local function pfs_saveConfig()
    saveDataToServer(pfs_config.SAVE_KEY, pfs_config)
    print("[SellFish] Config saved to server.")
end

local function pfs_loadConfig()
    local loadedData = loadDataFromServer(pfs_config.SAVE_KEY)
    if loadedData and type(loadedData) == "table" then
        for key, value in pairs(loadedData) do
            pfs_config[key] = value
        end
        print("[SellFish] Config loaded and verified.")
    else
         pfs_saveConfig()
    end
end

local function pfs_getSafeItemName(itemID)
    local item = getItem(itemID)
    return (item and item:getName()) or "Invalid Item"
end

local function pfs_isFish(itemID)
    local item = getItem(itemID)
    return item and item:getActionType() == pfs_FISH_ACTION_TYPE
end

local function pfs_calculatePrize(fishToSell)
    local totalPrize = 0
    local eventMultiplier = (pfs_config.EVENT_ACTIVE and pfs_config.EVENT_MULTIPLIER) or 1

    for _, fish in ipairs(fishToSell) do
        local flatPrice = 0
        for i = 1, pfs_config.tier_count do
            local min = pfs_config["tier_"..i.."_min"] or 0
            local max = pfs_config["tier_"..i.."_max"] or 0
            local price = pfs_config["tier_"..i.."_price"] or 0
            if fish.weight >= min and fish.weight <= max then
                flatPrice = price
                break
            end
        end
        totalPrize = totalPrize + (flatPrice * eventMultiplier)
    end
    return math.floor(totalPrize)
end

local function pfs_calculateCurrencyBreakdown(totalWls)
    local breakdown = {bbgl = 0, bgl = 0, dl = 0, wl = 0}
    breakdown.bbgl = math.floor(totalWls / 1000000); local remainder = totalWls % 1000000
    breakdown.bgl = math.floor(remainder / 10000); local remainder2 = remainder % 10000
    breakdown.dl = math.floor(remainder2 / 100); breakdown.wl = remainder2 % 100
    return breakdown
end

local function pfs_buildPlayerMenu(player)
    local fishList = {}
    for _, item in ipairs(player:getInventoryItems()) do
        if pfs_isFish(item:getItemID()) then table.insert(fishList, { id = item:getItemID(), weight = item:getItemCount() }) end
    end

    local dialog = "set_bg_color|0,50,70,127|\nset_border_color|0,255,255,255|\ntext_scaling_string|aaaaaaaaaaaaaaaaaa|\n"
    dialog = dialog .. "add_label_with_icon|big|`wFish Market|left|3810|\nadd_smalltext|`oTrade your fresh catches for valuable rewards!`o|\nadd_spacer|small|\n"
    if pfs_config.EVENT_ACTIVE then dialog = dialog .. "add_textbox|`2EVENT ACTIVE: `wAll fish sales are worth `2" .. pfs_config.EVENT_MULTIPLIER .. "x`w more right now!`2|\n" end
    
    if #fishList == 0 then
        dialog = dialog .. "add_textbox|`oYou have no fish in your inventory to sell.`o|\n"
        if pfs_config.WARP_BUTTON_ENABLED then dialog = dialog .. "add_button|pfs_warp_fishing|`2Go Fishing in " .. pfs_config.FISH_WORLD .. "|noflags|\n" end
    else
        for _, fish in ipairs(fishList) do dialog = dialog .. "add_button_with_icon|pfs_sell_" .. fish.id .. "_" .. fish.weight .. "|" .. pfs_getSafeItemName(fish.id) .. "|staticYellowFrame|" .. fish.id .. "|" .. fish.weight .. "|left|\n" end
        dialog = dialog .. "add_custom_break|\nadd_spacer|small|\nadd_button|pfs_sell_all|`wSell All Fish|noflags|\n"
    end
    
    dialog = dialog .. "add_spacer|small|\n"
    local isCheckedCatch = pfs_autoSellCatch[player:getUserID()] and "1" or "0"
    dialog = dialog .. "add_checkbox|pfs_autosell_catch|`wAuto-Sell on Catch|" .. isCheckedCatch .. "|\n"
    local isCheckedPickup = pfs_autoSellPickup[player:getUserID()] and "1" or "0"
    dialog = dialog .. "add_checkbox|pfs_autosell_pickup|`wAuto-Sell on Pickup|" .. isCheckedPickup .. "|\n"
    dialog = dialog .. "add_button|pfs_save_settings|`2Save Settings|noflags|\n"
    
    dialog = dialog .. "add_spacer|small|\nadd_label|medium|`9Bonus Tiers (per fish)`w|\n"
    local eventMultiplier = (pfs_config.EVENT_ACTIVE and pfs_config.EVENT_MULTIPLIER) or 1
    for i=1, pfs_config.tier_count do
        local min = pfs_config["tier_"..i.."_min"] or 0
        local max = pfs_config["tier_"..i.."_max"] or 0
        local price = pfs_config["tier_"..i.."_price"] or 0
        local displayPrice = price * eventMultiplier
        dialog = dialog .. "add_textbox|`o" .. min .. " - " .. max .. " lbs: `c" .. displayPrice .. " WLs`o each|\n"
    end
    dialog = dialog .. "add_quick_exit|\nend_dialog|pfs_player_menu|||\n"
    player:onDialogRequest(dialog)
end

local function pfs_buildConfirmDialog(player, fishToSell)
    local dialog = "set_bg_color|0,50,70,127|\nset_border_color|0,255,255,255|\ntext_scaling_string|aaaaaaaaaaaaaaaaaa|\n"
    dialog = dialog .. "add_label_with_icon|big|`wConfirm Sale|left|6292|\nadd_smalltext|`oPlease review your transaction.`o|\nadd_spacer|small|\nadd_textbox|`9You are selling:`w|\n"
    for _, fish in ipairs(fishToSell) do dialog = dialog .. "add_label_with_icon|small|1x " .. fish.weight .. " lbs " .. pfs_getSafeItemName(fish.id) .. "|left|" .. fish.id .. "|\n" end
    local totalPrize = pfs_calculatePrize(fishToSell)
    local prizeBreakdown = pfs_calculateCurrencyBreakdown(totalPrize)
    dialog = dialog .. "add_spacer|small|\nadd_textbox|`9Total Reward:`w|\n"
    if prizeBreakdown.bbgl > 0 then dialog = dialog .. "add_label_with_icon|small|" .. prizeBreakdown.bbgl .. "x " .. pfs_getSafeItemName(pfs_lock_ids.BBGL) .. "|left|" .. pfs_lock_ids.BBGL .. "|\n" end
    if prizeBreakdown.bgl > 0 then dialog = dialog .. "add_label_with_icon|small|" .. prizeBreakdown.bgl .. "x " .. pfs_getSafeItemName(pfs_lock_ids.BGL) .. "|left|" .. pfs_lock_ids.BGL .. "|\n" end
    if prizeBreakdown.dl > 0 then dialog = dialog .. "add_label_with_icon|small|" .. prizeBreakdown.dl .. "x " .. pfs_getSafeItemName(pfs_lock_ids.DL) .. "|left|" .. pfs_lock_ids.DL .. "|\n" end
    if prizeBreakdown.wl > 0 then dialog = dialog .. "add_label_with_icon|small|" .. prizeBreakdown.wl .. "x " .. pfs_getSafeItemName(pfs_lock_ids.WL) .. "|left|" .. pfs_lock_ids.WL .. "|\n" end
    if totalPrize == 0 then dialog = dialog .. "add_textbox|`oThe reward for these fish is 0 World Locks.`o|\n" end
    dialog = dialog .. "add_spacer|small|\nadd_button|pfs_confirm_sale|`2Confirm|noflags|\nadd_button|pfs_cancel_sale|Cancel|noflags|\nend_dialog|pfs_confirm_dialog|Close||\n"
    player:onDialogRequest(dialog)
end

local function pfs_buildAdminMainMenu(player)
    local dialog = "set_bg_color|0,50,70,127|\nset_border_color|0,255,255,255|\ntext_scaling_string|aaaaaaaaaaaaaaaaaa|\nadd_label_with_icon|big|`wFish Sell Admin|left|2426|\n"
    dialog = dialog .. "add_smalltext|`oConfigure the fish selling system.`o|\nadd_spacer|small|\nadd_button|pfs_admin_open_prices|`wConfigure Tiers & Prices|noflags|\n"
    dialog = dialog .. "add_button|pfs_admin_open_event|`wManage Global Event|noflags|\nadd_button|pfs_admin_open_general|`wGeneral Settings|noflags|\n"
    dialog = dialog .. "add_quick_exit|\nend_dialog|pfs_admin_main|Close||\n"
    player:onDialogRequest(dialog)
end

local function pfs_buildPriceAdminDialog(player)
    local dialog = "set_bg_color|0,50,70,127|\nset_border_color|0,255,255,255|\ntext_scaling_string|aaaaaaaaaaaaaaaaaa|\nadd_label_with_icon|big|`wPrice & Tier Config|left|2426|\n"
    dialog = dialog .. "add_smalltext|`oSet the flat price for each weight tier.`o|\nadd_spacer|small|\nadd_label|medium|`9Current Tiers`w|\n"
    for i = 1, pfs_config.tier_count do
        local min = pfs_config["tier_"..i.."_min"]; local max = pfs_config["tier_"..i.."_max"]; local price = pfs_config["tier_"..i.."_price"]
        dialog = dialog .. "add_textbox|`oTier " .. i .. ": `w" .. min .. " - " .. max .. " lbs = `c" .. price .. " WLs`o|\n"
        dialog = dialog .. "add_text_input|pfs_admin_tier_"..i.."_min|Min Lbs:|"..min.."|5|numeric|\n"
        dialog = dialog .. "add_text_input|pfs_admin_tier_"..i.."_max|Max Lbs:|"..max.."|5|numeric|\n"
        dialog = dialog .. "add_text_input|pfs_admin_tier_"..i.."_price|Price (WLs):|"..price.."|5|numeric|\n"
    end
    dialog = dialog .. "add_spacer|small|\nadd_button|pfs_admin_save_prices|`2Save Price Settings|noflags|\nadd_spacer|small|\n"
    dialog = dialog .. "add_button|pfs_admin_add_tier|`2Add New Tier|noflags|\nadd_button|pfs_admin_remove_tier|`4Remove Last Tier|noflags|\n"
    dialog = dialog .. "add_button|pfs_admin_back|Back to Admin Menu|noflags|\nend_dialog|pfs_admin_prices|Close||\n"
    player:onDialogRequest(dialog)
end

local function pfs_buildEventAdminDialog(player)
    local dialog = "set_bg_color|0,50,70,127|\nset_border_color|0,255,255,255|\ntext_scaling_string|aaaaaaaaaaaaaaaaaa|\nadd_label_with_icon|big|`wGlobal Event Config|left|1430|\n"
    dialog = dialog .. "add_smalltext|`oManage the server-wide sell price multiplier event.`o|\nadd_spacer|small|\n"
    local status = pfs_config.EVENT_ACTIVE and "`2ACTIVE" or "`4INACTIVE"; dialog = dialog .. "add_textbox|`oEvent Status: " .. status .. "`o|\n"
    dialog = dialog .. "add_text_input|pfs_admin_multiplier|Event Multiplier (e.g., 2 for 2x):|" .. pfs_config.EVENT_MULTIPLIER .. "|4|numeric|\n"
    if pfs_config.EVENT_ACTIVE then dialog = dialog .. "add_button|pfs_admin_disable_event|`4Disable Event|noflags|\n"
    else dialog = dialog .. "add_button|pfs_admin_enable_event|`2Enable Event|noflags|\n" end
    dialog = dialog .. "add_spacer|small|\nadd_button|pfs_admin_save_event|`2Save Event Settings|noflags|\nadd_button|pfs_admin_back|Back to Admin Menu|noflags|\nend_dialog|pfs_admin_event|Close||\n"
    player:onDialogRequest(dialog)
end

local function pfs_buildGeneralAdminDialog(player)
    local dialog = "set_bg_color|0,50,70,127|\nset_border_color|0,255,255,255|\ntext_scaling_string|aaaaaaaaaaaaaaaaaa|\nadd_label_with_icon|big|`wGeneral Settings|left|7070|\n"
    dialog = dialog .. "add_smalltext|`oManage general settings for the fish selling system.`o|\nadd_spacer|small|\nadd_text_input|pfs_admin_fish_world|Fishing World Name:|" .. pfs_config.FISH_WORLD .. "|24|\nadd_spacer|small|\n"
    dialog = dialog .. "add_checkbox|pfs_admin_warp_toggle|Enable 'Go Fishing' Button|" .. (pfs_config.WARP_BUTTON_ENABLED and "1" or "0") .. "|\nadd_spacer|small|\n"
    dialog = dialog .. "add_button|pfs_admin_save_general|`2Save General Settings|noflags|\nadd_button|pfs_admin_back|Back to Admin Menu|noflags|\nend_dialog|pfs_admin_general|Close||\n"
    player:onDialogRequest(dialog)
end

for _, cmd in ipairs(PFS_COMMANDS) do registerLuaCommand({command = cmd, roleRequired = Roles.ROLE_DEFAULT, description = "Exchange fish for rewards."}) end
registerLuaCommand({command = PFS_ADMIN_COMMAND, roleRequired = Roles.ROLE_DEVELOPER, description = "Configure the fish selling system."})

onPlayerCommandCallback(function(world, player, fullCommand)
    local command = fullCommand:match("^(%S+)"); for _, cmd in ipairs(PFS_COMMANDS) do if command == cmd then pfs_buildPlayerMenu(player); return true end end
    if command == PFS_ADMIN_COMMAND and player:hasRole(Roles.ROLE_DEVELOPER) then pfs_buildAdminMainMenu(player); return true end; return false
end)

onPlayerDialogCallback(function(world, player, data)
    local netID = player:getNetID(); pfs_sessionState[netID] = pfs_sessionState[netID] or {}; local state = pfs_sessionState[netID]
    local dialogName = data.dialog_name; local button = data.buttonClicked
    if dialogName == "pfs_player_menu" then
        if button == "pfs_save_settings" then
            pfs_autoSellCatch[player:getUserID()] = (data.pfs_autosell_catch == "1")
            pfs_autoSellPickup[player:getUserID()] = (data.pfs_autosell_pickup == "1")
            player:onConsoleMessage("`2Auto-sell settings saved!`o")
            player:playAudio("success.wav")
            pfs_buildPlayerMenu(player)
        elseif button == "pfs_sell_all" then local allFish = {}; for _, item in ipairs(player:getInventoryItems()) do if pfs_isFish(item:getItemID()) then table.insert(allFish, { id = item:getItemID(), weight = item:getItemCount() }) end end; if #allFish > 0 then state.fishToSell = allFish; pfs_buildConfirmDialog(player, allFish) else player:onConsoleMessage("`4You have no fish to sell.`o") end
        elseif button == "pfs_warp_fishing" then player:enterWorld(pfs_config.FISH_WORLD, "")
        else local fishId, fishWeight = button:match("pfs_sell_(%d+)_(%d+)"); if fishId and fishWeight then fishId, fishWeight = tonumber(fishId), tonumber(fishWeight); state.fishToSell = { { id = fishId, weight = fishWeight } }; pfs_buildConfirmDialog(player, state.fishToSell) end end; return true
    elseif dialogName == "pfs_confirm_dialog" then
        if button == "pfs_cancel_sale" then pfs_buildPlayerMenu(player)
        elseif button == "pfs_confirm_sale" then
            local totalPrize = pfs_calculatePrize(state.fishToSell); local prizeBreakdown = pfs_calculateCurrencyBreakdown(totalPrize)
            local totalFishSold = #state.fishToSell; local totalWeightSold = 0
            for _, fish in ipairs(state.fishToSell) do 
                player:changeItem(fish.id, -fish.weight, 0); 
                totalWeightSold = totalWeightSold + fish.weight 
            end
            if prizeBreakdown.bbgl > 0 then player:changeItem(pfs_lock_ids.BBGL, prizeBreakdown.bbgl, 0) end; if prizeBreakdown.bgl > 0 then player:changeItem(pfs_lock_ids.BGL, prizeBreakdown.bgl, 0) end
            if prizeBreakdown.dl > 0 then player:changeItem(pfs_lock_ids.DL, prizeBreakdown.dl, 0) end; if prizeBreakdown.wl > 0 then player:changeItem(pfs_lock_ids.WL, prizeBreakdown.wl, 0) end
            player:onConsoleMessage("`2Successfully sold " .. totalFishSold .. " fish (" .. totalWeightSold .. " lbs)!`o"); pfs_buildPlayerMenu(player)
        end; return true
    end
    if not player:hasRole(Roles.ROLE_DEVELOPER) then return false end
    if button == "pfs_admin_back" then pfs_buildAdminMainMenu(player); return true end
    if dialogName == "pfs_admin_main" then
        if button == "pfs_admin_open_prices" then pfs_buildPriceAdminDialog(player) elseif button == "pfs_admin_open_event" then pfs_buildEventAdminDialog(player) elseif button == "pfs_admin_open_general" then pfs_buildGeneralAdminDialog(player) end; return true
    elseif dialogName == "pfs_admin_prices" then
        if button == "pfs_admin_save_prices" then
            for i = 1, pfs_config.tier_count do
                local newMin = tonumber(data["pfs_admin_tier_"..i.."_min"]); local newMax = tonumber(data["pfs_admin_tier_"..i.."_max"]); local newPrice = tonumber(data["pfs_admin_tier_"..i.."_price"])
                if newMin and newMax and newPrice and newMin <= newMax and newPrice >= 0 then pfs_config["tier_"..i.."_min"] = newMin; pfs_config["tier_"..i.."_max"] = newMax; pfs_config["tier_"..i.."_price"] = newPrice
                else player:onConsoleMessage("`4Invalid input for Tier " .. i .. ". Keeping current values.`o") end
            end; pfs_saveConfig(); player:onConsoleMessage("`2Price and tier settings have been saved.`o"); pfs_buildPriceAdminDialog(player)
        elseif button == "pfs_admin_add_tier" then local newIndex = pfs_config.tier_count + 1; local lastTier = pfs_config.tier_count > 0 and pfs_config["tier_"..pfs_config.tier_count.."_max"] or 0; pfs_config["tier_"..newIndex.."_min"] = lastTier + 1; pfs_config["tier_"..newIndex.."_max"] = lastTier + 50; pfs_config["tier_"..newIndex.."_price"] = 0; pfs_config.tier_count = newIndex; pfs_saveConfig(); pfs_buildPriceAdminDialog(player)
        elseif button == "pfs_admin_remove_tier" and pfs_config.tier_count > 1 then local lastIndex = pfs_config.tier_count; pfs_config["tier_"..lastIndex.."_min"] = nil; pfs_config["tier_"..lastIndex.."_max"] = nil; pfs_config["tier_"..lastIndex.."_price"] = nil; pfs_config.tier_count = lastIndex - 1; pfs_saveConfig(); pfs_buildPriceAdminDialog(player) end; return true
    elseif dialogName == "pfs_admin_event" then
        if button == "pfs_admin_enable_event" then pfs_config.EVENT_ACTIVE = true; pfs_saveConfig(); pfs_buildEventAdminDialog(player)
        elseif button == "pfs_admin_disable_event" then pfs_config.EVENT_ACTIVE = false; pfs_saveConfig(); pfs_buildEventAdminDialog(player)
        elseif button == "pfs_admin_save_event" then local newMultiplier = tonumber(data.pfs_admin_multiplier); if newMultiplier and newMultiplier > 1 then pfs_config.EVENT_MULTIPLIER = newMultiplier; pfs_saveConfig(); player:onConsoleMessage("`2Event multiplier saved.`o") else player:onConsoleMessage("`4Invalid multiplier.`o") end; pfs_buildEventAdminDialog(player) end; return true
    elseif dialogName == "pfs_admin_general" then
        if button == "pfs_admin_save_general" then local newWorldName = data.pfs_admin_fish_world; if newWorldName and newWorldName ~= "" then pfs_config.FISH_WORLD = newWorldName:upper() end; pfs_config.WARP_BUTTON_ENABLED = (data.pfs_admin_warp_toggle == "1"); pfs_saveConfig(); player:onConsoleMessage("`2General settings have been saved.`o"); pfs_buildGeneralAdminDialog(player) end; return true
    end; return false
end)

local function handleAutoSell(player, itemID, itemCount)
    local fishToSell = {{id = itemID, weight = itemCount}}; local prize = pfs_calculatePrize(fishToSell)
    if prize > 0 then
        local prizeBreakdown = pfs_calculateCurrencyBreakdown(prize)
        player:changeItem(itemID, -itemCount, 0)
        if prizeBreakdown.bbgl > 0 then player:changeItem(pfs_lock_ids.BBGL, prizeBreakdown.bbgl, 0) end
        if prizeBreakdown.bgl > 0 then player:changeItem(pfs_lock_ids.BGL, prizeBreakdown.bgl, 0) end
        if prizeBreakdown.dl > 0 then player:changeItem(pfs_lock_ids.DL, prizeBreakdown.dl, 0) end
        if prizeBreakdown.wl > 0 then player:changeItem(pfs_lock_ids.WL, prizeBreakdown.wl, 0) end
        player:onConsoleMessage("`2Auto-sold `w"..itemCount.." lbs "..pfs_getSafeItemName(itemID).."`2 for `w"..prize.." WLs`2!`o"); player:playAudio("cash_register.wav")
    end
end

onPlayerCatchFishCallback(function(world, player, itemID, itemCount)
    if pfs_autoSellCatch[player:getUserID()] and pfs_isFish(itemID) then handleAutoSell(player, itemID, itemCount) end
end)

onPlayerPickupItemCallback(function(world, player, itemID, itemCount)
    if pfs_autoSellPickup[player:getUserID()] and pfs_isFish(itemID) then
        local state = pfs_sessionState[player:getNetID()]
        if state then state.pendingPickupSell = { id = itemID, count = itemCount } end
    end
    return false
end)

onPlayerTick(function(player)
    local netID = player:getNetID(); local state = pfs_sessionState[netID]
    if state and state.pendingPickupSell then
        local item = state.pendingPickupSell
        state.pendingPickupSell = nil
        if player:getItemAmount(item.id) >= item.count then handleAutoSell(player, item.id, item.count) end
    end
end)

onPlayerDisconnectCallback(function(player)
    local userID = player:getUserID()
    if pfs_sessionState[userID] then pfs_sessionState[userID] = nil end
    if pfs_autoSellCatch[userID] then pfs_autoSellCatch[userID] = nil end
    if pfs_autoSellPickup[userID] then pfs_autoSellPickup[userID] = nil end
end)

onAutoSaveRequest(function()
    pfs_saveConfig()
end)

pfs_loadConfig()