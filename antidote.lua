local irradiated_mod_id = -25
local curse_duration_sec = 1

onPlayerConsumableCallback(function(world, player, tile, clickedPlayer, itemID)
    if itemID == getEnumItem("ITEM_ANTIDOTE"):getID() then
        if clickedPlayer == nil then
            player:onTalkBubble(player:getNetID(), "`wMust be used on a person.``", 1)
            return true
        end
        if not clickedPlayer:hasMod(irradiated_mod_id) then
            player:onTalkBubble(player:getNetID(), "`wThis player is already cured.``", 1)
            return true
        end
        if player:changeItem(itemID, -1, 0) then
            clickedPlayer:removeMod(irradiated_mod_id, curse_duration_sec)
            world:useItemEffect(player:getNetID(), itemID, clickedPlayer:getNetID(), 0)
            player:updateStats(world, PlayerStats.ConsumablesUsed, 1)
            return true
        end
        return true
    end
    return false
end)