local recipes = {
    { -- Recipe Golden ATM
        ingredients = {
            { id = 260, amount = 50 },
            { id = 1008, amount = 1 },
            { id = 1052, amount = 1 }
        },
        result = { id = 20624, amount = 1 }
    },
    { -- Recipe Diamond ATM
        ingredients = {
            { id = 262, amount = 4 },
            { id = 20624, amount = 1 },
            { id = 20200, amount = 50 }
        },
        result = { id = 20626, amount = 1 }
    },
    { -- Recipe Emerald ATM
        ingredients = {
            { id = 826, amount = 4 },
            { id = 20626, amount = 1 },
            { id = 542, amount = 50 }
        },
        result = { id = 20620, amount = 1 }
    },
    { -- Recipe Ruby ATM
        ingredients = {
            { id = 828, amount = 4 },
            { id = 20620, amount = 1 },
            { id = 4426, amount = 30 }
        },
        result = { id = 20622, amount = 1 }
    },
    { -- Sales-Man Standee 
        ingredients = {
            { id = getEnumItem("ITEM_FOR_SALE_SIGN"):getID(), amount = 200 },
            { id = getEnumItem("ITEM_TRANSMOG_CRYSTAL"):getID(), amount = 1 },
            { id = getEnumItem("ITEM_MANNEQUIN"):getID(), amount = 1 }
        },
        result = { id = getEnumItem("ITEM_SALESMAN_STANDEE"):getID(), amount = 1 }
    },
    { -- Rainbow Coin
        ingredients = {
            { id = getEnumItem("ITEM_RAINBOW_BLOCK"):getID(), amount = 200 },
            { id = getEnumItem("ITEM_TRANSMOG_CRYSTAL"):getID(), amount = 1 },
            { id = getEnumItem("ITEM_GROWTOKEN"):getID(), amount = 5 }
        },
        result = { id = 20234, amount = 1 }
    },
}

local check = 0

local function tryCrafting(world, player, tile, recipe, dropDataList)
    local multiplier = math.huge
    local validRecipe = true
    local counts = {}
    check = 0

    for _, ingredient in ipairs(recipe.ingredients) do
        local ingredientFound = false
        for _, drop in ipairs(dropDataList) do
            if drop.itemID == ingredient.id and drop.count >= ingredient.amount then
                ingredientFound = true
                local ingredientMultiplier = math.floor(drop.count / ingredient.amount)
                multiplier = math.min(multiplier, ingredientMultiplier)
                counts[ingredient.id] = drop.count
            end
        end
        if not ingredientFound then
            validRecipe = false
            break
        end
    end

    if validRecipe and multiplier > 0 then
        local ghostUIDs = {}
        check = 1

        for _, drop in ipairs(world:getTileDroppedItems(tile)) do
            table.insert(ghostUIDs, drop:getUID())
        end
        for _, uid in ipairs(ghostUIDs) do
            world:removeDroppedItem(uid)
        end

        for _, ingredient in ipairs(recipe.ingredients) do
            local remainingAmount = counts[ingredient.id] - (ingredient.amount * multiplier)
            if remainingAmount > 0 then
                world:spawnItem(tile:getPosX(), tile:getPosY(), ingredient.id, remainingAmount)
            end
        end

        world:spawnItem(tile:getPosX(), tile:getPosY(), recipe.result.id, recipe.result.amount * multiplier)
        player:onTalkBubble(player:getNetID(), "SCIENCE!", 0)
        return true 
    end

    return false 
end

onTilePunchCallback(function(world, player, tile)
    if tile:getTileID() == 912 then
        local drops = world:getTileDroppedItems(tile)
        local dropDataList = {}

        for _, drop in ipairs(drops) do
            table.insert(dropDataList, {
                itemID = drop:getItemID(),
                count = drop:getItemCount(),
                posX = drop:getPosX(),
                posY = drop:getPosY(),
                uid = drop:getUID(),
                flags = drop:getFlags()
            })
        end

        if #dropDataList == 3 then
            for _, recipe in ipairs(recipes) do
                local success = tryCrafting(world, player, tile, recipe, dropDataList)
                if success then
                    break  
                end
            end
        end
    end
end)

onPlayerVariantCallback(function(player, variant, delay, netID)
    if check == 1 then
        check = 0
        return true
    end
    return false
end)
