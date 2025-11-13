print("(Loaded) Exchange Script for GrowSoft")

-- ================================
-- KONFIGURASI YANG MUDAH DIUBAH
-- ================================

local CONFIG = {
    -- Konfigurasi Command
    COMMAND = {
        NAME = "exchange",
        DESCRIPTION = "Opens the Exchange Menu",
        AUDIO = "spell1.wav"
    },
    
    -- Konfigurasi Tampilan Dialog
    DIALOG = {
        TITLE = "`w" .. getServerName() .. " Exchange Center",
        TITLE_ICON = 12592,
        WELCOME_TEXT = "`oWelcome to Item Exchange Center! Trade your unwanted or surplus items for something more useful. Choose from a variety of fair and balanced trades to upgrade your inventory.",
        INSTRUCTION_TEXT = "`2(Click the yellow-framed button to exchange your items)",
        ITEMS_PER_ROW = 3,  -- Ubah angka ini untuk mengatur jumlah item per baris (1, 2, 3, dst)
        SPACER_SIZE = "small",
        CUSTOM_BREAK = true
    },
    
    -- Konfigurasi Frame dan Style
    STYLE = {
        REQUIRED_FRAME = "noflags",        -- Frame untuk item yang dibutuhkan
        EXCHANGE_FRAME = "staticYellowFrame", -- Frame untuk item yang diberikan
        ARROW_ICON = 11162,                -- Icon panah antara item
        CONFIRM_ICON = 6292,               -- Icon untuk dialog konfirmasi
        BACKGROUND = nil,                   -- Background dialog (jika ada)
        BORDER = nil                        -- Border dialog (jika ada)
    },
    
    -- Konfigurasi Sistem
    SYSTEM = {
        MAX_ITEM_STACK = 200,
        SUCCESS_AUDIO = "keypad_hit.wav",
        FAIL_AUDIO = "bleep_fail.wav"
    }
}

local ITEM_STORAGE = {
    {itemID = 2244, amountRequired = 5, itemToGiveID = 1796, amount = 1},
    {itemID = 2246, amountRequired = 1, itemToGiveID = 1796, amount = 1},
    {itemID = 2242, amountRequired = 1, itemToGiveID = 1796, amount = 1},
    {itemID = 2248, amountRequired = 1, itemToGiveID = 1796, amount = 5},
    {itemID = 2250, amountRequired = 1, itemToGiveID = 1796, amount = 5},
    {itemID = 3468, amountRequired = 200, itemToGiveID = 20534, amount = 1},
    {itemID = 4298, amountRequired = 100, itemToGiveID = 1486, amount = 1},
    {itemID = 4300, amountRequired = 100, itemToGiveID = 6802, amount = 1},
    {itemID = 4300, amountRequired = 200, itemToGiveID = 1784, amount = 1},
    {itemID = 4300, amountRequired = 200, itemToGiveID = 1782, amount = 1},
    {itemID = 4300, amountRequired = 200, itemToGiveID = 14700, amount = 1},
    {itemID = 4300, amountRequired = 200, itemToGiveID = 14694, amount = 1},
    {itemID = 7188, amountRequired = 100, itemToGiveID = 9006, amount = 1},
}

local Roles = {
    ROLE_DEFAULT = 0
}

local exchangeCommand = {
    command = CONFIG.COMMAND.NAME,
    roleRequired = Roles.ROLE_DEFAULT,
    description = CONFIG.COMMAND.DESCRIPTION
}

registerLuaCommand(exchangeCommand)

-- ================================
-- FUNGSI UTAMA
-- ================================

local function showExchangeDialog(player)
    local dialog = "add_spacer|" .. CONFIG.DIALOG.SPACER_SIZE .. "|\n"
    dialog = dialog .. "add_label_with_icon|big|" .. CONFIG.DIALOG.TITLE .. "|left|" .. CONFIG.DIALOG.TITLE_ICON .. "||\n"
    
    if CONFIG.DIALOG.CUSTOM_BREAK then
        dialog = dialog .. "add_custom_break|\n"
    end
    
    dialog = dialog .. "add_spacer|" .. CONFIG.DIALOG.SPACER_SIZE .. "|\n"
    dialog = dialog .. "add_textbox|" .. CONFIG.DIALOG.WELCOME_TEXT .. "|\n"
    
    if CONFIG.DIALOG.CUSTOM_BREAK then
        dialog = dialog .. "add_custom_break|\n"
    end
    
    dialog = dialog .. "add_spacer|" .. CONFIG.DIALOG.SPACER_SIZE .. "|\n"
    dialog = dialog .. "add_smalltext|" .. CONFIG.DIALOG.INSTRUCTION_TEXT .. "|\n"
    
    if CONFIG.DIALOG.CUSTOM_BREAK then
        dialog = dialog .. "add_custom_break|\n"
    end
    
    dialog = dialog .. "add_spacer|" .. CONFIG.DIALOG.SPACER_SIZE .. "|\n"
    dialog = dialog .. "text_scaling_string|aaaaaaaaaaaaaa|\n"

    -- Mengelompokkan item ke dalam baris sesuai konfigurasi
    local itemsPerRow = CONFIG.DIALOG.ITEMS_PER_ROW
    for i = 1, #ITEM_STORAGE, itemsPerRow do
        -- Untuk setiap baris, tampilkan item sesuai jumlah yang dikonfigurasi
        for j = 0, itemsPerRow - 1 do
            local itemIndex = i + j
            local item = ITEM_STORAGE[itemIndex]
            
            if item then
                local reqName = getItem(item.itemID):getName()
                local giveName = getItem(item.itemToGiveID):getName()
                
                dialog = dialog .. string.format("add_button_with_icon|req_%d|%s|%s|%d|%d|left|\n",
                    itemIndex, reqName, CONFIG.STYLE.REQUIRED_FRAME, item.itemID, item.amountRequired)
                dialog = dialog .. string.format("add_button_with_icon|click_none||%s|%d||\n",
                    CONFIG.STYLE.REQUIRED_FRAME, CONFIG.STYLE.ARROW_ICON)
                dialog = dialog .. string.format("add_button_with_icon|give_%d|%s|%s|%d|%d|left|\n",
                    itemIndex, giveName, CONFIG.STYLE.EXCHANGE_FRAME, item.itemToGiveID, item.amount)
            end
        end
        
        if CONFIG.DIALOG.CUSTOM_BREAK then
            dialog = dialog .. "add_custom_break|\n"
        end
        dialog = dialog .. "add_spacer|" .. CONFIG.DIALOG.SPACER_SIZE .. "|\n"
    end

    dialog = dialog .. "add_quick_exit|\n"
    dialog = dialog .. "end_dialog|exchange_dialog|Close||\n"
    
    if CONFIG.DIALOG.CUSTOM_BREAK then
        dialog = dialog .. "add_custom_break|\n"
    end
    
    dialog = dialog .. "add_label_with_icon|big||left|0||\n"
    player:onDialogRequest(dialog)
end

local function showQuantityDialog(player, index)
    local data = ITEM_STORAGE[index]
    if not data then return end
    local itemAmt = player:getItemAmount(data.itemID)
    local itemName = getItem(data.itemID):getName()
    local itemReward = getItem(data.itemToGiveID):getName()

    local dialog = "add_spacer|" .. CONFIG.DIALOG.SPACER_SIZE .. "|\n"
    dialog = dialog .. "add_label_with_icon|big|`wConfirm Exchange|left|" .. CONFIG.STYLE.CONFIRM_ICON .. "|\n"
    
    if CONFIG.DIALOG.CUSTOM_BREAK then
        dialog = dialog .. "add_custom_break|\n"
    end
    
    dialog = dialog .. "add_spacer|" .. CONFIG.DIALOG.SPACER_SIZE .. "|\n"
    dialog = dialog .. "add_smalltext|`2You'll give|left|\n"
    dialog = dialog .. "add_label_with_icon|small|(" .. data.amountRequired .. ") " .. itemName .. "|left|" .. data.itemID .. "|\n"
    dialog = dialog .. "add_smalltext|`4You'll get|left|\n"
    dialog = dialog .. "add_label_with_icon|small|(" .. data.amount .. ") " .. itemReward .. "|left|" .. data.itemToGiveID .. "|\n"
    
    if CONFIG.DIALOG.CUSTOM_BREAK then
        dialog = dialog .. "add_custom_break|\n"
    end
    
    dialog = dialog .. "add_spacer|" .. CONFIG.DIALOG.SPACER_SIZE .. "|\n"
    dialog = dialog .. "add_smalltext|`2(You have " .. itemAmt .. " " .. itemName .. ")|left|\n"
    
    if CONFIG.DIALOG.CUSTOM_BREAK then
        dialog = dialog .. "add_custom_break|\n"
    end
    
    dialog = dialog .. "add_spacer|" .. CONFIG.DIALOG.SPACER_SIZE .. "|\n"
    dialog = dialog .. "add_textbox|`wHow many times do you want to perform this exchange?|\n"
    dialog = dialog .. "add_text_input|qty_input|`w:|1|3|\n"
    
    if CONFIG.DIALOG.CUSTOM_BREAK then
        dialog = dialog .. "add_custom_break|\n"
    end
    
    dialog = dialog .. "add_spacer|" .. CONFIG.DIALOG.SPACER_SIZE .. "|\n"
    dialog = dialog .. "end_dialog|confirm_qty_" .. index .. "|Cancel|Confirm|\n"
    
    if CONFIG.DIALOG.CUSTOM_BREAK then
        dialog = dialog .. "add_custom_break|\n"
    end
    
    dialog = dialog .. "add_label_with_icon|small||left||\n"
    player:onDialogRequest(dialog)
end

-- ================================
-- EVENT HANDLERS
-- ================================

onPlayerCommandCallback(function(world, player, fullCommand)
    local command, args = fullCommand:match("^(%S+)%s*(.*)")
    if command == exchangeCommand.command then
        showExchangeDialog(player)
        player:playAudio(CONFIG.COMMAND.AUDIO)
        return true
    end
    return false
end)

onPlayerDialogCallback(function(world, player, data)
    local dialogName = data["dialog_name"] or ""
    local buttonClicked = data["buttonClicked"] or ""

    if dialogName == "exchange_dialog" and buttonClicked:match("^give_%d+") then
        local index = tonumber(buttonClicked:match("^give_(%d+)"))
        showQuantityDialog(player, index)
        return true
    end

    local index = tonumber(dialogName:match("^confirm_qty_(%d+)$"))
    if index then
        local exchange = ITEM_STORAGE[index]
        if not exchange then return true end

        local qtyInput = data["qty_input"] or "1"

        if not qtyInput:match("^%d+$") then
            player:onConsoleMessage("Please enter a valid number.")
            player:onTalkBubble(player:getNetID(), "`4Invalid Input", 0)
            player:playAudio(CONFIG.SYSTEM.FAIL_AUDIO)
            return true
        end

        local qty = tonumber(qtyInput) or 1
        if qty < 1 then qty = 1 end
        if qty > CONFIG.SYSTEM.MAX_ITEM_STACK then
            player:onConsoleMessage("Invalid Input")
            player:onTalkBubble(player:getNetID(), "`4Invalid Input", 0)
            player:playAudio(CONFIG.SYSTEM.FAIL_AUDIO)
            return true 
        end

        local totalCost = exchange.amountRequired * qty
        local totalReward = exchange.amount * qty

        local playerHas = player:getItemAmount(exchange.itemID)
        local playerRewardCount = player:getItemAmount(exchange.itemToGiveID)

        if playerHas < totalCost then
            player:onConsoleMessage("Not enough items for exchange")
            player:onTalkBubble(player:getNetID(), "`4Not enough items for exchange", 0)
            player:playAudio(CONFIG.SYSTEM.FAIL_AUDIO)
            return true
        end

        if playerRewardCount + totalReward > CONFIG.SYSTEM.MAX_ITEM_STACK then
            player:onConsoleMessage("Not enough space in your inventory for this item")
            player:onTalkBubble(player:getNetID(), "`4Not enough space in your inventory for this item", 0)
            player:playAudio(CONFIG.SYSTEM.FAIL_AUDIO)
            return true
        end

        player:changeItem(exchange.itemID, -totalCost, 0)
        player:changeItem(exchange.itemToGiveID, totalReward, 0)

        player:onConsoleMessage("Exchanged " .. totalCost .. " " .. getItem(exchange.itemID):getName() .. " for " .. totalReward .. " " .. getItem(exchange.itemToGiveID):getName())
        player:onTalkBubble(player:getNetID(), "`2Exchange Complete", 0)
        world:useItemEffect(player:getNetID(), exchange.itemID, 0, 100)
        player:playAudio(CONFIG.SYSTEM.SUCCESS_AUDIO)

        showExchangeDialog(player)
        return true
    end
end)
