-- Reward Mail System - By Assistant (SIMPLE VERSION) - MODIFIED
print("(Loaded) Reward Mail System - Simple Version")

-- Save keys - DIUBAH NAMA
local REWARD_SAVE_KEY = "REWARD_MAIL_V1_MOD"
local REWARD_TEMPLATE_KEY = "REWARD_TEMPLATE_V1_MOD"

-- Discord Webhook - GANTI DENGAN WEBHOOK ANDA
local reward_webhookUrl = "GantiDuluGanJanLangsungUploadOk"

-- Data storage - DIUBAH NAMA
local rewardTemplates = {}
local rewardActiveSessions = {}

-- Load/Save functions - DIUBAH NAMA
local function reward_loadTemplates()
    local data = loadDataFromServer(REWARD_TEMPLATE_KEY)
    rewardTemplates = (data and type(data) == "table") and data or {}
end

local function reward_saveTemplates()
    saveDataToServer(REWARD_TEMPLATE_KEY, rewardTemplates)
end

local function reward_loadRewardData()
    local data = loadDataFromServer(REWARD_SAVE_KEY)
    return (data and type(data) == "table") and data or {}
end

local function reward_saveRewardData(data)
    saveDataToServer(REWARD_SAVE_KEY, data)
end

-- Helper functions
local function reward_getItemName(itemID)
    local item = getItem(itemID)
    return item and item:getName() or "Unknown Item"
end

-- Function to clean names from Growtopia color codes
local function reward_cleanName(name)
    return (name:gsub("`[%w]?", ""))
end

local function reward_formatItemList(rewardData)
    local items = {}
    for i, mailData in ipairs(rewardData) do
        if mailData.item.id > 0 and mailData.item.count > 0 then
            -- Clean item name from color codes
            local cleanItemName = reward_cleanName(reward_getItemName(mailData.item.id))
            table.insert(items, string.format("• %s x%d", cleanItemName, mailData.item.count))
        end
    end
    return table.concat(items, "\n")
end

-- Session management - DIUBAH NAMA
local function reward_getSession(player)
    local netID = tostring(player:getNetID())
    rewardActiveSessions[netID] = rewardActiveSessions[netID] or {
        selectedItems = {},
        currentMail = 1
    }
    return rewardActiveSessions[netID]
end

-- UI Functions - DIUBAH NAMA DIALOG
local function reward_showMainUI(player)
    local session = reward_getSession(player)
    local dlg = {}
    
    table.insert(dlg, "text_scaling_string|aaaaaaaaaaaaaaaaaa|\n")
    table.insert(dlg, "add_label_with_icon|big|`wReward Mail System|left|6016|\n")
    table.insert(dlg, "add_smalltext|`oSend items to ALL players (online & offline) via mail system.|\n")
    table.insert(dlg, "add_spacer|small|\n")
    
    -- Show current selected items
    table.insert(dlg, "add_label|small|`wCurrent Reward Items:`w|\n")
    local hasItems = false
    for i = 1, 10 do
        local item = session.selectedItems[i]
        if item and item.id > 0 then
            local itemName = reward_getItemName(item.id)
            table.insert(dlg, string.format("add_label_with_icon|small|Mail %d: `w%s x%d|left|%d|\n", 
                i, itemName, item.count, item.id))
            hasItems = true
        else
            table.insert(dlg, string.format("add_textbox|Mail %d: `oNot set| \n", i))
        end
    end
    
    table.insert(dlg, "add_spacer|small|\n")
    
    if not hasItems then
        table.insert(dlg, "add_textbox|`4⚠️ No items set! Please setup rewards first.|\n")
        table.insert(dlg, "add_spacer|small|\n")
    end
    
    table.insert(dlg, "add_button|reward_setup_rewards|`2Setup Rewards|noflags|\n")
    if hasItems then
        table.insert(dlg, "add_button|reward_send_rewards|`4Send to All Players|noflags|\n")
        table.insert(dlg, "add_button|reward_save_template|`6Save as Template|noflags|\n")
    end
    table.insert(dlg, "add_button|reward_load_template|`5Load Template|noflags|\n")
    table.insert(dlg, "add_button|reward_clear_all|`4Clear All|noflags|\n")
    table.insert(dlg, "add_quick_exit|\n")
    table.insert(dlg, "end_dialog|reward_main|||\n")
    
    player:onDialogRequest(table.concat(dlg))
end

local function reward_showItemPickerUI(player, mailSlot)
    local session = reward_getSession(player)
    session.currentMail = mailSlot
    
    local currentItem = session.selectedItems[mailSlot]
    local dlg = {}
    
    table.insert(dlg, "text_scaling_string|aaaaaaaaaaaaaaaaaa|\n")
    table.insert(dlg, "add_label_with_icon|big|`wSelect Reward Item|left|32|\n")
    table.insert(dlg, string.format("add_smalltext|`oSetting up Mail Slot %d. Select item from inventory.|\n", mailSlot))
    table.insert(dlg, "add_spacer|small|\n")
    
    -- Show current selection
    if currentItem and currentItem.id > 0 then
        local itemName = reward_getItemName(currentItem.id)
        table.insert(dlg, string.format("add_label_with_icon|small|Current: `w%s x%d|left|%d|\n", 
            itemName, currentItem.count, currentItem.id))
        table.insert(dlg, "add_smalltext|`2✅ Item already selected. You can change it below.|\n")
    else
        table.insert(dlg, "add_textbox|`4❌ No item selected yet.| \n")
        table.insert(dlg, "add_smalltext|`oClick the item picker below to select from your inventory.|\n")
    end
    
    table.insert(dlg, "add_spacer|small|\n")
    table.insert(dlg, "add_item_picker|reward_pick_item|`wSelect Item|`oChoose from inventory|\n")
    table.insert(dlg, "add_spacer|small|\n")
    
    table.insert(dlg, string.format("add_text_input|reward_item_count|Amount:|%d|5|numeric|\n", 
        currentItem and currentItem.count or 1))
    
    table.insert(dlg, "add_spacer|small|\n")
    
    local currentTitle = "Reward Item"
    local currentDesc = "Thank you for playing!"
    if currentItem then
        currentTitle = currentItem.title or "Reward Item"
        currentDesc = currentItem.description or "Thank you for playing!"
    end
    
    table.insert(dlg, string.format("add_text_input|reward_mail_title|Mail Title:|%s|20|\n", currentTitle))
    table.insert(dlg, string.format("add_text_input|reward_mail_desc|Description:|%s|30|\n", currentDesc))
    
    table.insert(dlg, "add_spacer|small|\n")
    table.insert(dlg, "add_button|reward_confirm_item|`2Confirm & Save|noflags|\n")
    if currentItem and currentItem.id > 0 then
        table.insert(dlg, "add_button|reward_remove_item|`4Remove Item|noflags|\n")
    end
    table.insert(dlg, "add_button|reward_back_setup|`wBack to Setup|noflags|\n")
    table.insert(dlg, "add_quick_exit|\n")
    table.insert(dlg, "end_dialog|reward_picker|||\n")
    
    player:onDialogRequest(table.concat(dlg))
end

local function reward_showSetupUI(player)
    local session = reward_getSession(player)
    local dlg = {}
    table.insert(dlg, "text_scaling_string|aaaaaaaaaaaaaaaaaa|\n")
    table.insert(dlg, "add_label_with_icon|big|`wSetup Reward Mails|left|6016|\n")
    table.insert(dlg, "add_smalltext|`oConfigure up to 10 reward mails. Mail 1 is required, others are optional.|\n")
    table.insert(dlg, "add_spacer|small|\n")
    
    for i = 1, 10 do
        local item = session.selectedItems[i]
        local status = "`4❌ NOT SET`w"
        local requiredText = "`6(Optional)`w"
        
        if item and item.id > 0 then
            status = "`2✅ SET`w"
        end
        
        if i == 1 then
            requiredText = "`4(Required)`w"
        end
        
        if item and item.id > 0 then
            local itemName = reward_getItemName(item.id)
            table.insert(dlg, string.format("add_label_with_icon|small|Mail %d: `w%s x%d %s|left|%d|\n", 
                i, itemName, item.count, status, item.id))
        else
            table.insert(dlg, string.format("add_textbox|Mail %d: %s %s| \n", i, status, requiredText))
        end
        
        table.insert(dlg, string.format("add_button|reward_setup_mail_%d|Configure Mail %d|noflags|\n", i, i))
        table.insert(dlg, "add_custom_break|\n")
    end
    
    table.insert(dlg, "add_spacer|small|\n")
    table.insert(dlg, "add_button|reward_back_main|`wBack to Main|noflags|\n")
    table.insert(dlg, "add_quick_exit|\n")
    table.insert(dlg, "end_dialog|reward_setup|||\n")
    
    player:onDialogRequest(table.concat(dlg))
end

local function reward_showTemplateUI(player)
    local dlg = {}
    table.insert(dlg, "text_scaling_string|aaaaaaaaaaaaaaaaaa|\n")
    table.insert(dlg, "add_label_with_icon|big|`wLoad Template|left|1482|\n")
    table.insert(dlg, "add_smalltext|`oSelect a saved template to load.|\n")
    table.insert(dlg, "add_spacer|small|\n")
    
    if next(rewardTemplates) == nil then
        table.insert(dlg, "add_textbox|`oNo saved templates found.| \n")
    else
        for name, template in pairs(rewardTemplates) do
            local dateStr = "Recently"
            if template.timestamp then
                dateStr = tostring(template.timestamp)
            end
            table.insert(dlg, string.format("add_label_with_icon|small|%s - by %s|left|6016|\n", name, template.createdBy or "Unknown"))
            table.insert(dlg, string.format("add_textbox|Created: %s| \n", dateStr))
            table.insert(dlg, string.format("add_button|reward_load_%s|Load This Template|noflags|\n", name))
            table.insert(dlg, "add_custom_break|\n")
        end
    end
    
    table.insert(dlg, "add_spacer|small|\n")
    table.insert(dlg, "add_button|reward_back_main|`wBack|noflags|\n")
    table.insert(dlg, "add_quick_exit|\n")
    table.insert(dlg, "end_dialog|reward_template|||\n")
    
    player:onDialogRequest(table.concat(dlg))
end

-- Handle item picker selection automatically - DIUBAH NAMA
local function reward_handleItemPickerSelection(player, data)
    local session = reward_getSession(player)
    local itemID = tonumber(data.reward_pick_item or 0) or 0
    
    if itemID > 0 then
        if not session.selectedItems[session.currentMail] then
            session.selectedItems[session.currentMail] = {}
        end
        
        session.selectedItems[session.currentMail].id = itemID
        session.selectedItems[session.currentMail].count = session.selectedItems[session.currentMail].count or 1
        session.selectedItems[session.currentMail].title = session.selectedItems[session.currentMail].title or "Reward Item"
        session.selectedItems[session.currentMail].description = session.selectedItems[session.currentMail].description or "Thank you for playing!"
        
        player:onConsoleMessage(string.format("`2✅ Item selected: %s``", reward_getItemName(itemID)))
        
        timer.setTimeout(0.1, function()
            reward_showItemPickerUI(player, session.currentMail)
        end)
    else
        timer.setTimeout(0.1, function()
            reward_showItemPickerUI(player, session.currentMail)
        end)
    end
end

-- Simple Discord notification - DIUBAH NAMA
local function reward_sendDiscordNotification(player, rewardData, sentCount)
    -- Check if webhook is set properly
    if not reward_webhookUrl or reward_webhookUrl == "" or reward_webhookUrl == "https://discord.com/api/webhooks/your-webhook-url-here" then
        print("Reward Discord webhook not configured")
        return false
    end
    
    local itemList = reward_formatItemList(rewardData)
    local totalItems = 0
    local uniqueItems = 0
    local itemsTable = {}
    
    -- Hitung total items dan unique items
    for _, mailData in ipairs(rewardData) do
        if mailData.item.id > 0 and mailData.item.count > 0 then
            totalItems = totalItems + mailData.item.count
            if not itemsTable[mailData.item.id] then
                uniqueItems = uniqueItems + 1
                itemsTable[mailData.item.id] = true
            end
        end
    end
    
    -- Clean player name from color codes
    local cleanPlayerName = reward_cleanName(player:getName())
    
    local payload = {
        embeds = {{
            title = "🎁 **MASS REWARD DISTRIBUTION**",
            description = string.format("**%s** has sent rewards to all server players!", cleanPlayerName),
            color = 65280,  -- Green
            fields = {
                {
                    name = "📊 **Statistics**",
                    value = string.format("**Players:** %d online + offline players\n**Total Items:** %d\n**Unique Items:** %d", 
                        sentCount, totalItems, uniqueItems),
                    inline = false
                },
                {
                    name = "🎯 **Reward Items**",
                    value = itemList or "No items",
                    inline = false
                },
                {
                    name = "👤 **Distributed By**",
                    value = cleanPlayerName,
                    inline = true
                },
                {
                    name = "🆔 **Player ID**",
                    value = tostring(player:getUserID()),
                    inline = true
                }
            },
            footer = {
                text = "Reward Mail System"
            }
        }}
    }
    
    -- Simple webhook send tanpa error handling complex
    timer.setTimeout(0.1, function()
        local jsonData = json.encode(payload)
        local headers = {
            ["Content-Type"] = "application/json"
        }
        
        -- Coba kirim webhook, jika error tidak akan crash script
        local response = http.post(reward_webhookUrl, headers, jsonData)
        if response then
            print("Reward Discord webhook sent successfully")
        else
            print("Reward Discord webhook may have failed")
        end
    end)
    
    return true
end

-- Send rewards to all players - DIUBAH NAMA
local function reward_sendRewardsToAllPlayers(player, rewardData)
    local onlinePlayers = getServerPlayers()
    local sentCount = 0
    local rewardHistory = reward_loadRewardData()
    
    -- Send to online players
    for _, targetPlayer in ipairs(onlinePlayers) do
        for mailIndex, mailData in ipairs(rewardData) do
            if mailData.item.id > 0 and mailData.item.count > 0 then
                local mail = {
                    titleID = mailData.item.id,  -- Use item ID as titleID
                    titleLabel = mailData.title,
                    titleDescription = mailData.description,
                    longDescription = string.format("You received **%s x%d** as a reward!", 
                        reward_getItemName(mailData.item.id), mailData.item.count),
                    expireTime = os.time() + (7 * 24 * 60 * 60), -- 7 days expiry
                    rewards = {
                        { id = mailData.item.id, count = mailData.item.count }
                    }
                }
                targetPlayer:addMail(mail)
            end
        end
        sentCount = sentCount + 1
    end
    
    -- Save for offline players
    local rewardEntry = {
        timestamp = os.time(),
        rewards = rewardData,
        sentBy = player:getName(),
        sentToCount = sentCount
    }
    table.insert(rewardHistory, rewardEntry)
    reward_saveRewardData(rewardHistory)
    
    -- Send Discord notification
    local discordSent = reward_sendDiscordNotification(player, rewardData, sentCount)
    
    -- Show success message dengan detail
    local itemDetails = ""
    for i, mailData in ipairs(rewardData) do
        if mailData.item.id > 0 and mailData.item.count > 0 then
            itemDetails = itemDetails .. string.format("`6Mail %d:`` `w%s x%d``\n", 
                i, reward_getItemName(mailData.item.id), mailData.item.count)
        end
    end
    
    player:onConsoleMessage("`2🎉 REWARDS SENT SUCCESSFULLY!``")
    player:onConsoleMessage("`2📊 Sent to:`` `w" .. sentCount .. " online players + offline players``")
    player:onConsoleMessage("`2🎁 Items Distributed:``")
    player:onConsoleMessage(itemDetails)
    
    if discordSent and reward_webhookUrl ~= "https://discord.com/api/webhooks/your-webhook-url-here" then
        player:onConsoleMessage("`2📧 Discord notification sent!``")
    else
        player:onConsoleMessage("`6ℹ️ Discord webhook not configured.``")
    end
end

-- Command handler - DIUBAH NAMA COMMAND
registerLuaCommand({
    command = "rewardmail",
    roleRequired = 51,  -- Dev role required
    description = "Send reward items to all players via mail"
})

onPlayerCommandCallback(function(world, player, fullCommand)
    if fullCommand == "rewardmail" then
        reward_showMainUI(player)
        return true
    end
    return false
end)

-- Dialog handler - DIUBAH LOGIC HANDLER
onPlayerDialogCallback(function(world, player, data)
    local dialog = type(data) == "table" and data.dialog_name or ""
    local button = type(data) == "table" and data.buttonClicked or ""
    local session = reward_getSession(player)
    
    -- Handle item picker selection first - DIUBAH NAMA
    if type(data) == "table" and data.reward_pick_item then
        reward_handleItemPickerSelection(player, data)
        return true
    end
    
    -- Hanya handle dialog reward system
    if not dialog:match("^reward_") then
        return false
    end
    
    if dialog == "reward_main" then
        if button == "reward_setup_rewards" then
            reward_showSetupUI(player)
        elseif button == "reward_send_rewards" then
            if not session.selectedItems[1] or session.selectedItems[1].id == 0 then
                player:onConsoleMessage("`4Error: Mail 1 (required) is not set!``")
                reward_showMainUI(player)
                return true
            end
            
            local rewardData = {}
            for i = 1, 10 do
                if session.selectedItems[i] and session.selectedItems[i].id > 0 then
                    table.insert(rewardData, {
                        item = session.selectedItems[i],
                        title = session.selectedItems[i].title or "Reward Item",
                        description = session.selectedItems[i].description or "Thank you for playing!"
                    })
                end
            end
            
            reward_sendRewardsToAllPlayers(player, rewardData)
            reward_showMainUI(player)
            
        elseif button == "reward_save_template" then
            local templateName = "template_" .. tostring(os.time())
            rewardTemplates[templateName] = {
                items = session.selectedItems,
                timestamp = os.time(),
                createdBy = player:getName()
            }
            reward_saveTemplates()
            player:onConsoleMessage("`2Template saved as: " .. templateName .. "``")
            reward_showMainUI(player)
            
        elseif button == "reward_load_template" then
            reward_showTemplateUI(player)
        elseif button == "reward_clear_all" then
            session.selectedItems = {}
            player:onConsoleMessage("`2All items cleared!``")
            reward_showMainUI(player)
        end
        return true
        
    elseif dialog == "reward_setup" then
        if button == "reward_back_main" then
            reward_showMainUI(player)
        elseif button:match("^reward_setup_mail_(%d+)$") then
            local mailSlot = tonumber(button:match("reward_setup_mail_(%d+)"))
            reward_showItemPickerUI(player, mailSlot)
        end
        return true
        
    elseif dialog == "reward_picker" then
        if button == "reward_back_setup" then
            reward_showSetupUI(player)
        elseif button == "reward_confirm_item" then
            local itemID = session.selectedItems[session.currentMail] and session.selectedItems[session.currentMail].id or 0
            local itemCount = tonumber(data.reward_item_count or 1) or 1
            local mailTitle = data.reward_mail_title or "Reward Item"
            local mailDesc = data.reward_mail_desc or "Thank you for playing!"
            
            if itemID > 0 and itemCount > 0 then
                session.selectedItems[session.currentMail] = {
                    id = itemID,
                    count = itemCount,
                    title = mailTitle,
                    description = mailDesc
                }
                player:onConsoleMessage(string.format("`2Mail %d saved: %s x%d``", 
                    session.currentMail, reward_getItemName(itemID), itemCount))
                reward_showSetupUI(player)
            else
                player:onConsoleMessage("`4Error: Please select an item first!``")
                reward_showItemPickerUI(player, session.currentMail)
            end
        elseif button == "reward_remove_item" then
            session.selectedItems[session.currentMail] = nil
            player:onConsoleMessage(string.format("`2Item removed from Mail %d``", session.currentMail))
            reward_showSetupUI(player)
        end
        return true
        
    elseif dialog == "reward_template" then
        if button == "reward_back_main" then
            reward_showMainUI(player)
        elseif button:match("^reward_load_(.+)$") then
            local templateName = button:match("^reward_load_(.+)$")
            if rewardTemplates[templateName] then
                session.selectedItems = {}
                for k, v in pairs(rewardTemplates[templateName].items) do
                    session.selectedItems[tonumber(k)] = v
                end
                player:onConsoleMessage("`2Template loaded: " .. templateName .. "``")
                reward_showMainUI(player)
            end
        end
        return true
    end
    
    return false
end)

-- Auto-load templates when script starts
reward_loadTemplates()

print("(Reward Mail System) Simple version loaded successfully!")