-- Default ATM state
local playerAtmState = {}
local playerGemState = {}
local playerVariantState = {}
local changeAmount = {}

-- ATM Tile ID to State Map
local tileToAtmState = {
    [1008] = "normal",
    [20624] = "golden",
    [20626] = "diamond",
    [20620] = "emerald",
    [20622] = "ruby"
}

-- ATM State to Variant Index Map
local atmStateToVariantIndex = {
    normal = 1,
    golden = 2,
    diamond = 3,
    emerald = 4,
    ruby = 5
}

-- Gem rewards by variant index
local gemRewardMap = {
    [1] = {1, 50},
    [2] = {1, 100},
    [3] = {1, 250},
    [4] = {1, 500},
    [5] = {1, 1000}
}

-- Handle tile punch and store temporary ATM state
onTilePunchCallback(function(world, player, tile)
    local netID = player:getNetID()
    local tileID = tile:getTileID()
    local state = tileToAtmState[tileID]

    if state then
        playerGemState[netID] = player:getGems()
        playerAtmState[netID] = state
    end
end)

-- Handle variant and set player variant state
onPlayerVariantCallback(function(player, variant, delay, _)
    local netID = player:getNetID()
    local atm = playerAtmState[netID]
    local variantIndex = atmStateToVariantIndex[atm]

    if variant[2] and string.find(variant[2], "ATM Machine", 1, true) then
        return true
    end

    if variantIndex then
        playerGemState[netID] = playerGemState[netID] or player:getGems()
        changeAmount[netID] = variant[2]
        playerVariantState[netID] = variantIndex
        playerAtmState[netID] = "NA"
        return true
    end
    return false
end)

-- Handle item provider callback and spawn gems
onPlayerProviderCallback(function(world, player, tile, itemID, itemCount)
    local netID = player:getNetID()
    local state = playerVariantState[netID]
    local rewardRange = gemRewardMap[state]
    local oldGems = playerGemState[netID]
    local newGems = changeAmount[netID]

    if rewardRange and oldGems and newGems then
        local min, max = unpack(rewardRange)
        player:removeGems(newGems - oldGems, 0, 1)
        world:spawnGems(tile:getPosX(), tile:getPosY(), math.random(min, max))
    end

    playerVariantState[netID] = 0
end)

