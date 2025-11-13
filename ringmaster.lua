local KEY = "RINGMASTER_QUEST_KEY_" .. getServerID()
local RINGMASTER_QUEST = {}
local ringmasterId = 1900
local maxStep = 10
local ringExchangeAmount = 5

local function loadRingmasterQuestsData()
    local data = loadDataFromServer(KEY)

    if data and type(data) == "table" then
        RINGMASTER_QUEST = data
        print("[Ringmaster Script]: Ringmaster quest data has been loaded.")
    else
        RINGMASTER_QUEST = {}
        print("[Ringmaster Script]: No Ringmaster quest data was found.")
    end
end

local function saveRingmasterQuestsData()
    saveDataToServer(KEY, RINGMASTER_QUEST)
    print("[Ringmaster Script]: Ringmaster quest data has been saved.")
end

local function formatNumber(number)
    local formatted = tostring(number)
    local n
    while true do
        formatted, n = formatted:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
        if n == 0 then break end
    end
    return formatted
end

local function cleanName(name)
    if type(name) ~= "string" then return "" end
    name = name:gsub("`.", "")
    name = name:gsub("^@", "")
    name = name:gsub("%b[]", "")
    name = name:gsub("^Dr%.", "")
    name = name:gsub(" of Legend", "")
    name = name:gsub("_%d+$", "")
    name = name:gsub("%s+", "")
    return name
end

local rings = {
    { id = 1874 },
    { id = 1876 },
    { id = 1904 },
    { id = 1932 },
    { id = 1986 },
    { id = 1996 },
    { id = 2970 },
    { id = 3174 },
    { id = 6028 },
    { id = 8962 },
}

local SELECTED_RING = {}

local deliverItems = {
    { id = 552, name = getItem(552):getName() },
    { id = 340, name = getItem(340):getName() }
}

local quests = {
    {
        id = "harvesting_trees",
        description =
        "add_textbox|`oYou must pluck {harvest_trees_goal} rarity worth of delicious fruit from any tree! I don't want the fruit, I'm just mad that it's up there!``|left|\n",
        smallDescription =
        "add_smalltext|`o(For example, if you smash a rarity-50 tree and get 3 fruit from it, you get 150 points)``|left|\n",
        completeText = "The fruit is no more!",
        notCompleteText = "I will go pick fruit!",
        objectives = {
            { type = "harvest_trees", goalRange = { 1, 10000 } }
        }
    },
    {
        id = "breaking_blocks",
        description = "add_textbox|`oYou must crush {break_blocks_goal} blocks for me! I don't care what kind!``|left|\n",
        completeText = "I bashed 'em good!",
        notCompleteText = "Keep on smashing!",
        objectives = {
            { type = "break_blocks", goalRange = { 1, 1000 } }
        }
    },
    {
        id = "delivering_items",
        description = "add_textbox|`oYour task is to bring me {deliver_items_goal} of them {itemName} things!``|left|\n",
        completeText = "Deliver {itemInInventory}",
        notCompleteText = "You have none to deliver!",
        objectives = {
            { type = "deliver_items", goalRange = { 1, 1000 } }
        }
    },
    {
        id = "planting_trees",
        description = "add_textbox|`oYou must plant {plant_trees_goal} rarity worth of trees!``|left|\n",
        smallDescription =
        "add_smalltext|`o(For example, if you plant a tree of rarity 50, you get 50 points. A Dirt Tree is 1 point because it is rarity 1)``|left|\n",
        completeText = "I have planted them all!",
        notCompleteText = "I will go plant more!",
        objectives = {
            { type = "plant_trees", goalRange = { 1, 10000 } }
        }
    },
    {
        id = "breaking_blocks_rarity",
        description = "add_textbox|`oYou must pummel {break_rarity_goal} rarity worth of blocks! Destroy!``|left|\n",
        smallDescription =
        "add_smalltext|`o(For example, if you smash a block of rarity 50, you get 50 points. A Dirt block is 1 point because it is rarity 1)``|left|\n",
        completeText = "No block can beat me!",
        notCompleteText = "I will go smash more!",
        objectives = {
            { type = "break_rarity", goalRange = { 1, 1000 } }
        }
    },
    {
        id = "earning_xp",
        description =
        "add_textbox|`oHere's a freeform quest for you - I don't care what you do, just earn {earn_xp_goal} XP doing it!``|left|\n",
        completeText = "I have learned!",
        notCompleteText = "I'm on my way!",
        objectives = {
            { type = "earn_xp", goalRange = { 1, 10000 } }
        }
    },
    {
        id = "performing_surgeries",
        description =
        "add_textbox|`oDo some good for the world. Save {perform_surgery_goal} ailing Growtopians by performing surgery!``|left|\n",
        completeText = "Saving lives is what I do",
        notCompleteText = "You haven't helped enough!",
        objectives = {
            { type = "perform_surgery", goalRange = { 1, 50 } }
        }
    },
    {
        id = "harvesting_providers",
        description =
        "add_textbox|`oI need you to go pick up some groceries for me. Collect {harvest_provider_goal} items from Providers.``|left|\n",
        smallDescription =
        "add_smalltext|`o(Providers are items like Science Stations and Cows, that give you an item on a regular basis!)``|left|\n",
        completeText = "I'm a cow-puncher!",
        notCompleteText = "I'm on my way!",
        objectives = {
            { type = "harvest_provider", goalRange = { 1, 1000 } }
        }
    },
    {
        id = "earning_growtokens",
        description =
        "add_textbox|`oProve your skill! Earn {earn_growtoken_goal} Growtokens! You can keep the Growtokens, I'm more popular than you can imagine!``|left|\n",
        completeText = "I am talented!",
        notCompleteText = "I will quest onward!",
        objectives = {
            { type = "earn_growtoken", goalRange = { 1, 5 } }
        }
    },
    {
        id = "defeating_villains",
        description = "add_textbox|`oThis town just isn't safe! Can you defeat {defeat_villain_goal} villains?``|left|\n",
        completeText = "My hero!",
        notCompleteText = "I'm on my way!",
        objectives = {
            { type = "defeat_villain", goalRange = { 1, 20 } }
        }
    },
    {
        id = "shattering_crystals",
        description =
        "add_textbox|`oI want you to achieve inner peace. Shatter {shatter_crystal_goal} crystals that are in harmonic resonance.``|left|\n",
        completeText = "Does your hand hurt?",
        notCompleteText = "I'm on my way",
        objectives = {
            { type = "shatter_crystal", goalRange = { 1, 15 } }
        }
    },
    {
        id = "using_geiger_counter",
        description =
        "add_textbox|`oLet's see how good you are at finding stuff. Go collect {find_geiger_goal} radioactive items with a Geiger Counter. You can keep them!``|left|\n",
        completeText = "These feel warm!",
        notCompleteText = "I'm on my way!",
        objectives = {
            { type = "find_geiger", goalRange = { 1, 20 } }
        }
    },
    {
        id = "fishing",
        description =
        "add_textbox|`oI hate fish. Could you go catch {catch_fish_goal}lbs of fish? You can keep them, I just wanna know they suffered.``|left|\n",
        completeText = "I caught 'em!",
        notCompleteText = "Get them no-good fish!",
        objectives = {
            { type = "catch_fish", goalRange = { 1, 2000 } }
        }
    },
    {
        id = "training_fish",
        description =
        "add_textbox|`oI wish someone would whip those unruly fish back into line. Go train {train_fish_goal} fish for me!``|left|\n",
        completeText = "I trained 'em all!",
        notCompleteText = "Train them unruly fish!",
        objectives = {
            { type = "train_fish", goalRange = { 1, 10 } }
        }
    },
    {
        id = "delivering_gems",
        description =
        "add_textbox|`oIt's traditional to grease the palm of an old carnie such as myself if you want to loosen up one of these rings in the hopes of it falling into your pocket... What I mean by that is, give me {deliver_gems_goal} Gems. Now.``|left|\n",
        completeText = "Deliver {playerCurrentGemAmount} Gems",
        notCompleteText = "You have none to deliver!",
        objectives = {
            { type = "deliver_gems", goalRange = { 1, 10000 } }
        }
    },
    {
        id = "delivering_worldlocks",
        description =
        "add_textbox|`oYour task is to bring me {deliver_worldlocks_goal} of them World Lock things!``|left|\n",
        completeText = "Deliver {playerCurrentGemAmount} World Lock",
        notCompleteText = "You have none to deliver!",
        objectives = {
            { type = "deliver_worldlocks", goalRange = { 1, 100 } }
        }
    }
}

local function addRingmasterQuestProgress(player, type, amount)
    local userId = player:getUserID()
    local quest = RINGMASTER_QUEST[userId]

    if not quest or not quest.objectives or not quest.objectives[type] then return end

    local objective = quest.objectives[type]
    local oldProgress = objective.progress
    objective.progress = math.min(objective.progress + amount, objective.goal)

    if oldProgress < objective.goal and objective.progress >= objective.goal then
        if type ~= "deliver_items" and type ~= "deliver_gems" and type ~= "deliver_worldlocks" then
            player:onConsoleMessage("`9Ring Quest task complete! Go tell the Ringmaster!")
            player:onTalkBubble(player:getNetID(), "`9Ring Quest task complete! Go tell the Ringmaster!", 0)
        end
        quest.notified = true
    end
    saveRingmasterQuestsData()
end

local function buildRingmasterFirstDialog(player)
    local dialog =
        "add_default_color|`o\n" ..
        "add_label_with_icon|big|`9The Ringmaster|left|" .. ringmasterId .. "|\n" ..
        "add_smalltext|`oCome one, come all, to the most extraordinary show in Growtopia! I am the Ringmaster. That means I know a lot about Rings! For 10 Golden Tickets, I might even tell you how you can get a Ring of your own...``|left|\n" ..
        "add_spacer|small|\n"

    local hasEnoughGoldenTickets = false
    local inventoryItems = player:getInventoryItems()
    for i = 1, #inventoryItems do
        local item = inventoryItems[i]
        if item:getItemID() == 1898 and item:getItemCount() >= 10 then
            hasEnoughGoldenTickets = true
            break
        end
    end

    if hasEnoughGoldenTickets then
        dialog = dialog ..
            "add_button|ringmasterContinueDialog|`9Give 10 Golden Tickets``|noflags|0|0|\n"
    else
        dialog = dialog .. "add_smalltext|`oYou don't have enough Golden Tickets.``|left|\n"
    end

    local ringIdSet = {}
    for _, ring in ipairs(rings) do
        ringIdSet[ring.id] = true
    end

    local hasEnoughRings = false
    for _, item in ipairs(inventoryItems) do
        if ringIdSet[item:getItemID()] and item:getItemCount() >= ringExchangeAmount then
            hasEnoughRings = true
            break
        end
    end

    if hasEnoughRings then
        dialog = dialog ..
            "add_spacer|small|\nadd_smalltext|`oYou can exchange " ..
            ringExchangeAmount .. " rings of the same type for one ring picked randomly at my discretion.``|left|\n"
        dialog = dialog .. "add_button|exchangeRings|`oExchange Rings``|noflags|0|0|\n"
    else
        dialog = dialog ..
            "add_spacer|small|\nadd_smalltext|`oIf you had " ..
            ringExchangeAmount .. " rings of the same type maybe we could have made a deal...``|left|\n"
    end

    dialog = dialog .. "add_spacer|small|\nend_dialog|ringmasterFirstDialog|Goodbye!||"

    player:onDialogRequest(dialog)
end

local function buildRingmasterSecondDialog()
    return
        "set_default_color|`o\n" ..
        "add_label_with_icon|big|`9Quest For The Ring``|left|" .. ringmasterId .. "|\n" ..
        "add_smalltext|`oYou are about to embark on a magical journey! It won't be easy, but the reward is one of the fine rings from my vast collection. You don't get to pick which one, mind you.``|left|\n" ..
        "add_smalltext|`oI've got a lot of rings sitting in my bag, with a lot of magical properties. If you want one, picked randomly at my discretion, you'll need to complete " ..
        maxStep .. " little tasks for me.``|left|\n" ..
        "add_smalltext|`oDoesn't sound so bad does it?``|left|\n" ..
        "add_smalltext|`oRemember that I travel with the carnival, so if you don't get your quest done this time, be sure to catch me again next month!``|left|\n" ..
        "add_smalltext|`oThere's one last thing you should know before you begin. You can quit your quest at any time, but be aware that if you do, you'll lose all your progress, and you'll have to pay another 10 Golden Tickets to start again!``|left|\n" ..
        "add_spacer|small|\n" ..
        "add_textbox|`oSo... now that you've received the official disclaimer, are you truly prepared to hand over 10 Golden Tickets and embark on the Quest For The Ring?``|left|\n" ..
        "end_dialog|ringmasterSecondDialog|No!|Yes!|"
end

local function buildRingmasterActiveQuestDialog(questData, player)
    local dialog =
        "set_default_color|`o\n" ..
        "add_label_with_icon|big|`9Quest For The Ring``|left|" .. ringmasterId .. "|\n"

    dialog = dialog .. string.format("add_smalltext|`o(Step %d/%d)``|left|\n", questData.step or 1, maxStep)

    dialog = dialog .. "add_spacer|small|\n" .. questData.description

    if questData.smallDescription then
        dialog = dialog .. questData.smallDescription
    end

    dialog = dialog .. "add_spacer|small|\n"

    local complete = true
    for _, objective in pairs(questData.objectives or {}) do
        if objective.progress < objective.goal then
            complete = false
            break
        end
    end

    local baseQuest
    for _, quest in ipairs(quests) do
        if quest.id == questData.id then
            baseQuest = quest
            break
        end
    end

    for _, objective in pairs(questData.objectives) do
        dialog = dialog ..
            string.format("add_smalltext|`o(Current progress %s/%s)``|left|\n", formatNumber(objective.progress or 0),
                formatNumber(objective.goal or 0))
    end

    if baseQuest then
        if baseQuest.id == "delivering_items" or baseQuest.id == "delivering_gems" or baseQuest.id == "delivering_worldlocks" then
            local typeKey = baseQuest.objectives[1].type
            local objective = questData.objectives[typeKey]
            local owned = 0
            local name = ""

            if typeKey == "deliver_items" then
                local itemId = questData.itemID
                name = getItem(itemId):getName()
                for _, item in ipairs(player:getInventoryItems()) do
                    if item:getItemID() == itemId then
                        owned = item:getItemCount()
                        break
                    end
                end
            elseif typeKey == "deliver_gems" then
                owned = player:getGems()
                name = "Gems"
            elseif typeKey == "deliver_worldlocks" then
                for _, item in ipairs(player:getInventoryItems()) do
                    if item:getItemID() == 242 then
                        owned = item:getItemCount()
                        break
                    end
                end
                name = "World Lock"
            end

            if owned > 0 then
                local deliverable = math.min(owned, objective.goal - objective.progress)
                dialog = dialog ..
                    string.format("add_button|deliverItem|`oDeliver %s %s``|noflags|0|0|\n", formatNumber(deliverable),
                        name)
            else
                dialog = dialog .. "add_button|notCompleteStep|`oYou have none to deliver!``|noflags|0||\n"
            end
        else
            if complete then
                dialog = dialog .. string.format("add_button|completeStep|`o%s``|noflags|0|0|\n", baseQuest.completeText)
            else
                dialog = dialog ..
                    string.format("add_button|notCompleteStep|`o%s``|noflags|0|0|\n", baseQuest.notCompleteText)
            end
        end
    end

    local ringIdSet = {}
    for _, ring in ipairs(rings) do
        ringIdSet[ring.id] = true
    end

    dialog = dialog .. "add_button|giveupQuest|`oGive up this quest``|noflags|0|0|\n"

    local inventoryItems = player:getInventoryItems()
    local hasEnoughRings = false
    for _, item in ipairs(inventoryItems) do
        if ringIdSet[item:getItemID()] and item:getItemCount() >= ringExchangeAmount then
            hasEnoughRings = true
            break
        end
    end

    if hasEnoughRings then
        dialog = dialog ..
            "add_spacer|small|\nadd_smalltext|`oYou can exchange " ..
            ringExchangeAmount .. " rings of the same type for one ring picked randomly at my discretion.``|left|\n"
        dialog = dialog .. "add_button|exchangeRings|`oExchange Rings``|noflags|0|0|\n"
    else
        dialog = dialog ..
            "add_spacer|small|\nadd_smalltext|`oIf you had " ..
            ringExchangeAmount .. " rings of the same type maybe we could have made a deal...``|left|\n"
    end

    dialog = dialog .. "add_spacer|small|\nend_dialog|ringmasterActiveQuestDialog|Goodbye!||"
    return dialog
end

local function buildRingmasterEndQuestConfirmationDialog()
    return
        "set_default_color|`o\n" ..
        "add_label_with_icon|big|`9Quest For The Ring``|left|" .. ringmasterId .. "|\n" ..
        "add_smalltext|`oIf you quit, any progress you've made will be lost forever.``|left|\n" ..
        "add_smalltext|`oThere is no benefit to quitting the Ring Quest, except that you can start over and hope for easier tasks (not likely!). You'll also have to pay 10 more Golden Tickets when you start again.``|left|\n" ..
        "add_spacer|small|\n" ..
        "add_textbox|`4Are you absolutely sure you want to quit this quest?``|left|\n" ..
        "end_dialog|ringmasterEndQuestConfirmationDialog|No!|Yes!|"
end

local function buildRingmasterExchangeConfirmationDialog()
    return
        "set_default_color|`o\n" ..
        "add_label_with_icon|big|`9Exchange Rings``|left|" .. ringmasterId .. "|\nadd_spacer|small|\n" ..
        "add_smalltext|`oYou can exchange " ..
        ringExchangeAmount ..
        " rings of the same type for one ring picked randomly at my discretion. Remember, once the rings go back to my bag you can't take them back!``|left|\nadd_spacer|small|\n" ..
        "add_item_picker|selectRing|`wPick Rings To Exchange!``|`wChoose a ring type to exchange!``|\nadd_spacer|small|\n" ..
        "end_dialog|ringmasterExchangeConfirmationDialog|No Thanks||"
end

local function buildRingmasterTradeDialog(ring)
    local dialog =
        "set_default_color|`o\n" ..
        "add_label_with_icon|big|`9Exchange Rings``|left|" .. ringmasterId .. "|\nadd_spacer|small|\n" ..
        "add_textbox|`oAre you sure you want to exchange `8" ..
        ringExchangeAmount .. " " .. getItem(ring):getName() .. " `ofor a random ring?``|left|\nadd_spacer|small|\n" ..
        "add_textbox|`4You'll Give:``|left|\nadd_spacer|small|\n"

    dialog = dialog ..
        string.format("add_label_with_icon|small|`o(`w%d`o) `8%s``|left|%d|\nadd_spacer|small|\n", ringExchangeAmount,
            getItem(ring):getName(),
            ring)

    dialog = dialog .. "add_textbox|`2You'll Get:``|left|\nadd_spacer|small|\n" ..
        "add_label_with_icon|small|`o(`w1`o) `2Random Ring``|left|120|\nadd_spacer|small|\n" ..
        "add_smalltext|`4WARNING: Once the rings go back into my bag you can't take them back!``|left|\nadd_spacer|small|\n" ..
        "add_item_picker|selectRing|`wPick A Different Ring``|`wChoose a ring type to exchange!``|\n" ..
        "end_dialog|ringmasterTradeDialog|No Thanks|Let's Do This|"
    return dialog
end

local function buildRingmasterDoneTradeDialog(ring)
    local dialog =
        "set_default_color|`o\n" ..
        "add_label_with_icon|big|`9Exchange Rings``|left|" .. ringmasterId .. "|\nadd_spacer|small|\n"

    dialog = dialog ..
        string.format(
            "add_label_with_icon|small|`oCongratulations! You received a `2%s`o!``|left|%d|\nadd_spacer|small|\n",
            getItem(ring):getName(), ring)

    dialog = dialog .. "end_dialog|ringmasterDoneTradeDialog||Hurray!|"
    return dialog
end

onTileWrenchCallback(function(world, player, tile)
    local userId = player:getUserID()
    local activeQuest = RINGMASTER_QUEST[userId]

    if tile:getTileID() ~= ringmasterId then return false end

    if player:getLevel() < 10 then
        player:onTalkBubble(player:getNetID(), "`wYou are not ready yet. Maybe come back when you've reached level 10.``",
            0)
        return true
    end

    if activeQuest then
        player:onDialogRequest(buildRingmasterActiveQuestDialog(activeQuest, player))
    else
        buildRingmasterFirstDialog(player)
    end

    return true
end)

onTilePunchCallback(function(world, player, tile)
    local userId = player:getUserID()
    local activeQuest = RINGMASTER_QUEST[userId]

    if tile:getTileID() ~= ringmasterId then return false end

    if player:getLevel() < 10 then
        player:onTalkBubble(player:getNetID(), "`wYou are not ready yet. Maybe come back when you've reached level 10.``",
            0)
        return true
    end

    if activeQuest then
        player:onDialogRequest(buildRingmasterActiveQuestDialog(activeQuest, player))
    else
        buildRingmasterFirstDialog(player)
    end

    if player:hasRole(51) then
        return false
    else
        player:onTalkBubble(player:getNetID(), "`wI cannot break that!", 0)
        return true
    end
end)

onPlayerDialogCallback(function(world, player, data)
    local action = data["action"]
    local dialog = data["dialog_name"]
    local button = data["buttonClicked"]

    if dialog ~= "ringmasterFirstDialog"
        and dialog ~= "ringmasterSecondDialog"
        and dialog ~= "ringmasterActiveQuestDialog"
        and dialog ~= "ringmasterEndQuestConfirmationDialog"
        and dialog ~= "ringmasterExchangeConfirmationDialog"
        and dialog ~= "ringmasterTradeDialog"
        and dialog ~= "ringmasterDoneTradeDialog" then
        return false
    end

    if button == "ringmasterContinueDialog" then
        player:onDialogRequest(buildRingmasterSecondDialog())
    elseif button == "giveupQuest" then
        player:onDialogRequest(buildRingmasterEndQuestConfirmationDialog())
    elseif button == "notCompleteStep" then
        player:onTextOverlay("`9Good luck! You can do it!``")
    elseif button == "completeStep" then
        local userId = player:getUserID()
        local quest = RINGMASTER_QUEST[userId]
        if not quest then return true end

        if (quest.step or 1) >= maxStep then
            local reward = rings[math.random(1, #rings)]
            local ringItemId = reward.id
            local ringName = getItem(ringItemId):getName() or ("Item ID: " .. ringItemId)

            player:onTextOverlay("`9Quest step complete!!``")
            player:changeItem(ringItemId, 1, 0)
            world:setClothing(player, ringItemId)
            world:updateClothing(player)
            world:sendPlayerMessage(player, "/cheer")

            for _, players in pairs(world:getPlayers()) do
                players:onConsoleMessage("`9>> `w" ..
                    cleanName(player:getName()) .. " `9has completed the Quest For The Ring and earned the " ..
                    ringName .. "!``")
                local x, y = player:getPosX(), player:getPosY()
                players:onParticleEffect(90, x, y, 0, 0, 0)
            end

            RINGMASTER_QUEST[userId] = nil
            saveRingmasterQuestsData()
            return true
        end

        local base = quests[math.random(1, #quests)]
        local description = base.description
        local smallDescription = base.smallDescription
        local objectiveData = {}

        for _, objective in ipairs(base.objectives) do
            local goal = math.random(objective.goalRange[1], objective.goalRange[2])
            objectiveData[objective.type] = { goal = goal, progress = 0 }
            description = description:gsub("{" .. objective.type .. "_goal}", formatNumber(goal))
        end

        if base.id == "delivering_items" then
            base.itemID = deliverItems[math.random(1, #deliverItems)].id
            description = description:gsub("{itemName}", getItem(base.itemID):getName())
        end

        local nextStep = (quest.step or 1) + 1

        RINGMASTER_QUEST[userId] = {
            id = base.id,
            description = description,
            smallDescription = smallDescription or nil,
            objectives = objectiveData,
            notified = false,
            itemID = base.itemID,
            step = nextStep
        }

        player:onTextOverlay("`9Quest step complete!!``")
        saveRingmasterQuestsData()
        player:onDialogRequest(buildRingmasterActiveQuestDialog(RINGMASTER_QUEST[userId], player))
        return true
    end

    if dialog == "ringmasterSecondDialog" and action == "dialog_return" then
        local userId = player:getUserID()
        local base = quests[math.random(1, #quests)]
        local description = base.description
        local smallDescription = base.smallDescription
        local objectiveData = {}

        local hasEnoughGoldenTickets = false
        local inventoryItems = player:getInventoryItems()
        for i = 1, #inventoryItems do
            local item = inventoryItems[i]
            if item:getItemID() == 1898 and item:getItemCount() >= 10 then
                hasEnoughGoldenTickets = true
                break
            end
        end

        if not hasEnoughGoldenTickets then
            player:onTalkBubble(player:getNetID(), "`wI don't have enough Golden Tickets!``", 0)
            return true
        end

        player:changeItem(1898, -10, 0)

        for _, objective in ipairs(base.objectives) do
            local goal = math.random(objective.goalRange[1], objective.goalRange[2])
            objectiveData[objective.type] = { goal = goal, progress = 0 }
            description = description:gsub("{" .. objective.type .. "_goal}", formatNumber(goal))
        end

        if base.id == "delivering_items" then
            base.itemID = deliverItems[math.random(1, #deliverItems)].id
            description = description:gsub("{itemName}", getItem(base.itemID):getName())
        end

        RINGMASTER_QUEST[userId] = {
            id = base.id,
            description = description,
            smallDescription = smallDescription or nil,
            objectives = objectiveData,
            notified = false,
            step = 1,
            itemID = base.itemID
        }

        player:onTalkBubble(player:getNetID(), "`wThe Ringmaster collects your Golden Tickets!", 0)
        saveRingmasterQuestsData()
        player:onDialogRequest(buildRingmasterActiveQuestDialog(RINGMASTER_QUEST[userId], player))
        return true
    end

    if dialog == "ringmasterEndQuestConfirmationDialog" and action == "dialog_return" then
        local userId = player:getUserID()
        RINGMASTER_QUEST[userId] = nil
        saveRingmasterQuestsData()
        player:onTextOverlay("`9Okay! You are no longer on the Ring Quest! Good luck!``")
        return true
    end

    if (dialog == "ringmasterFirstDialog" or dialog == "ringmasterActiveQuestDialog") and button == "exchangeRings" then
        player:onDialogRequest(buildRingmasterExchangeConfirmationDialog())
        return true
    end

    if (dialog == "ringmasterExchangeConfirmationDialog" or dialog == "ringmasterTradeDialog") and data["selectRing"] then
        local selectedItem = tonumber(data["selectRing"])
        local ringIdSet = {}
        for _, ring in ipairs(rings) do ringIdSet[ring.id] = true end

        if not ringIdSet[selectedItem] then
            player:onTalkBubble(player:getNetID(), "`wThat is not a valid ring!``", 0)
            return true
        end

        local hasEnoughRings = false
        for _, item in ipairs(player:getInventoryItems()) do
            if item:getItemID() == selectedItem and item:getItemCount() >= ringExchangeAmount then
                hasEnoughRings = true
                break
            end
        end

        if not hasEnoughRings then
            player:onTalkBubble(player:getNetID(),
                "`wI need " .. ringExchangeAmount .. " of that ring type to exchange!``", 0)
            return true
        end

        SELECTED_RING[player:getUserID()] = selectedItem
        player:onDialogRequest(buildRingmasterTradeDialog(selectedItem))
        return true
    end


    if dialog == "ringmasterTradeDialog" and action == "dialog_return" then
        local userId = player:getUserID()
        local selectedRing = SELECTED_RING[userId]
        if not selectedRing then
            player:onTalkBubble(player:getNetID(), "`wThat is not a valid ring!``", 0)
            return true
        end

        local confirmed = false
        for _, item in ipairs(player:getInventoryItems()) do
            if item:getItemID() == selectedRing and item:getItemCount() >= ringExchangeAmount then
                confirmed = true
                break
            end
        end

        if not confirmed then
            player:onTalkBubble(player:getNetID(), "`wI need " .. ringExchangeAmount ..
                " of that ring type to exchange!``", 0)
            return true
        end

        player:changeItem(selectedRing, -ringExchangeAmount, 0)

        local newRing
        repeat
            newRing = rings[math.random(1, #rings)].id
        until newRing ~= selectedRing

        player:changeItem(newRing, 1, 0)
        player:onConsoleMessage("`oCongratulations! You received a `2" .. getItem(newRing):getName() .. "`o!``")
        player:onDialogRequest(buildRingmasterDoneTradeDialog(newRing))

        SELECTED_RING[userId] = nil
        return true
    end

    if button == "deliverItem" then
        local userId = player:getUserID()
        local quest = RINGMASTER_QUEST[userId]

        if not quest then return true end

        local deliverType = quest.id
        local typeKey = nil
        if deliverType == "delivering_items" then
            typeKey = "deliver_items"
        elseif deliverType == "delivering_gems" then
            typeKey = "deliver_gems"
        elseif deliverType == "delivering_worldlocks" then
            typeKey = "deliver_worldlocks"
        end

        if not typeKey then return true end
        local objective = quest.objectives[typeKey]

        local deliverAmount = 0
        if deliverType == "delivering_items" then
            local itemId = quest.itemID
            for _, item in ipairs(player:getInventoryItems()) do
                if item:getItemID() == itemId then
                    deliverAmount = math.min(item:getItemCount(), objective.goal - objective.progress)
                    if deliverAmount > 0 then
                        player:changeItem(itemId, -deliverAmount, 0)
                    end
                    break
                end
            end
        elseif deliverType == "delivering_gems" then
            local gems = player:getGems()
            deliverAmount = math.min(gems, objective.goal - objective.progress)
            if deliverAmount > 0 then
                player:removeGems(deliverAmount, 1, 0)
            end
        elseif deliverType == "delivering_worldlocks" then
            for _, item in ipairs(player:getInventoryItems()) do
                if item:getItemID() == 242 then
                    deliverAmount = math.min(item:getItemCount(), objective.goal - objective.progress)
                    if deliverAmount > 0 then
                        player:changeItem(242, -deliverAmount, 0)
                    end
                    break
                end
            end
        end

        addRingmasterQuestProgress(player, typeKey, deliverAmount)

        if objective.progress < objective.goal then
            player:onTextOverlay("`9Thanks, keep it coming!``")
            return true
        end

        if (quest.step or 1) >= maxStep then
            local reward = rings[math.random(1, #rings)]
            local ringItemId = reward.id
            local ringName = getItem(ringItemId):getName() or ("Item ID: " .. ringItemId)

            player:onTextOverlay("`9Quest step complete!!``")
            player:changeItem(ringItemId, 1, 0)
            world:setClothing(player, ringItemId)
            world:updateClothing(player)
            world:sendPlayerMessage(player, "/cheer")

            for _, players in pairs(world:getPlayers()) do
                players:onConsoleMessage("`9>> `w" ..
                    cleanName(player:getName()) .. " `9has completed the Quest For The Ring and earned the " ..
                    ringName .. "!``")
                local x, y = player:getPosX(), player:getPosY()
                players:onParticleEffect(90, x, y, 0, 0, 0)
            end

            RINGMASTER_QUEST[userId] = nil
            saveRingmasterQuestsData()
            return true
        end

        local base = quests[math.random(1, #quests)]
        local description = base.description
        local smallDescription = base.smallDescription
        local objectiveData = {}

        for _, objective in ipairs(base.objectives) do
            local goal = math.random(objective.goalRange[1], objective.goalRange[2])
            objectiveData[objective.type] = { goal = goal, progress = 0 }
            description = description:gsub("{" .. objective.type .. "_goal}", formatNumber(goal))
        end

        if base.id == "delivering_items" then
            base.itemID = deliverItems[math.random(1, #deliverItems)].id
            description = description:gsub("{itemName}", getItem(base.itemID):getName())
        end

        local nextStep = (quest.step or 1) + 1

        RINGMASTER_QUEST[userId] = {
            id = base.id,
            description = description,
            smallDescription = smallDescription or nil,
            objectives = objectiveData,
            notified = false,
            itemID = base.itemID,
            step = nextStep
        }

        player:onTextOverlay("`9Quest step complete!!``")
        saveRingmasterQuestsData()
        player:onDialogRequest(buildRingmasterActiveQuestDialog(RINGMASTER_QUEST[userId], player))
        return true
    end
    return true
end)

onTileBreakCallback(function(world, player, tile)
    local userId = player:getUserID()
    local quest = RINGMASTER_QUEST[userId]
    local brokenId = tile:getTileID()

    if quest then
        if quest.objectives["break_blocks"] then
            addRingmasterQuestProgress(player, "break_blocks", 1)
        elseif quest.objectives["break_rarity"] then
            local rarity = getItem(brokenId):getRarity() or 0
            if rarity > 0 then
                addRingmasterQuestProgress(player, "break_rarity", rarity)
            end
        end
    end
end)

onPlayerHarvestCallback(function(world, player, tile)
    local userId = player:getUserID()
    local quest = RINGMASTER_QUEST[userId]
    local harvestedId = tile:getTileID()

    if quest then
        if quest.objectives["harvest_trees"] then
            local rarity = getItem(harvestedId):getRarity() or 0
            if rarity > 0 then
                addRingmasterQuestProgress(player, "harvest_trees", rarity)
            end
        end
    end
end)

onPlayerPlantCallback(function(world, player, tile)
    local userId = player:getUserID()
    local quest = RINGMASTER_QUEST[userId]
    local plantedId = tile:getTileID()

    if quest then
        if quest.objectives["plant_trees"] then
            local rarity = getItem(plantedId):getRarity() or 0
            if rarity > 0 then
                addRingmasterQuestProgress(player, "plant_trees", rarity)
            end
        end
    end
end)

onPlayerXPCallback(function(world, player, amount)
    local userId = player:getUserID()
    local quest = RINGMASTER_QUEST[userId]

    if quest then
        addRingmasterQuestProgress(player, "earn_xp", amount)
    end
end)

onPlayerSurgeryCallback(function(world, player, itemID, itemCount)
    local userId = player:getUserID()
    local quest = RINGMASTER_QUEST[userId]

    if quest then
        addRingmasterQuestProgress(player, "perform_surgery", 1)
    end
end)

onPlayerProviderCallback(function(world, player, tile, itemID, itemCount)
    local userId = player:getUserID()
    local quest = RINGMASTER_QUEST[userId]

    if quest then
        addRingmasterQuestProgress(player, "harvest_provider", itemCount)
    end
end)

onPlayerEarnGrowtokenCallback(function(world, player, itemCount)
    local userId = player:getUserID()
    local quest = RINGMASTER_QUEST[userId]

    if quest then
        addRingmasterQuestProgress(player, "earn_growtoken", itemCount)
    end
end)

onPlayerCrimeCallback(function(world, player, itemID, itemCount)
    local userId = player:getUserID()
    local quest = RINGMASTER_QUEST[userId]

    if quest then
        addRingmasterQuestProgress(player, "defeat_villain", 1)
    end
end)

onPlayerHarmonicCallback(function(world, player, tile, itemID, itemCount)
    local userId = player:getUserID()
    local quest = RINGMASTER_QUEST[userId]

    if quest then
        addRingmasterQuestProgress(player, "shatter_crystal", 1)
    end
end)

onPlayerGeigerCallback(function(world, player, itemID, itemCount)
    local userId = player:getUserID()
    local quest = RINGMASTER_QUEST[userId]

    if quest then
        addRingmasterQuestProgress(player, "find_geiger", 1)
    end
end)

onPlayerCatchFishCallback(function(world, player, itemID, itemCount)
    local userId = player:getUserID()
    local quest = RINGMASTER_QUEST[userId]

    if quest then
        addRingmasterQuestProgress(player, "catch_fish", itemCount)
    end
end)

onPlayerTrainFishCallback(function(world, player)
    local userId = player:getUserID()
    local quest = RINGMASTER_QUEST[userId]

    if quest then
        addRingmasterQuestProgress(player, "train_fish", 1)
    end
end)

--===========================================================================================================================--
--[[registerLuaCommand({
    command = "resetringmasterquestdata",
    roleRequired = 51,
    description = "Resets RINGMASTER_QUEST data."
})

onPlayerCommandCallback(function(world, player, fullCommand)
    local command = fullCommand:match("^(%S+)$")
    if command ~= "resetringmasterquestdata" then return false end
    if not player:hasRole(51) then return false end

    if next(RINGMASTER_QUEST) == nil then
        print("[Ringmaster Quest]: RINGMASTER_QUEST is already empty! Nothing to reset here.")
        player:onConsoleMessage("`o[Ringmaster Quest]: `wRINGMASTER_QUEST `ois already empty! Nothing to reset here.``")
    else
        RINGMASTER_QUEST = {}
        print("[Ringmaster Quest]: RINGMASTER_QUEST has been reset.")
        saveRingmasterQuestsData()
        player:onConsoleMessage("`o[Ringmaster Quest]: `wRINGMASTER_QUEST `ohas been reset.``")
    end

    return true
end)]]
--===========================================================================================================================--

loadRingmasterQuestsData()
