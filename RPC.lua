onTileBreakCallback(function(world, player, tile)
    local tileID = tile:getTileID();
    if tileID == 308 then 
        if math.random(1, 10000) == 1 then 
            world:spawnItem(tile:getPosX(), tile:getPosY(), 20234, 1)
            player:onTalkBubble(player:getNetID(), "`2You found something rare!", 0)
        end
    end
    return false
end)

onPlayerHarvestCallback(function(world, player, tile)
    local tileID = tile:getTileID();
    if tileID == 309 then 
        if math.random(1, 3000) == 1 then 
            world:spawnItem(tile:getPosX(), tile:getPosY(), 20234, 1)
            player:onTalkBubble(player:getNetID(), "`2You found something rare!", 0)
        end
    end
    return false
end)