<@&1348763062634676377> 
Added new Lua callback for detecting when player tries to convert item (Like 100 World Locks to 1 Diamond Lock), **note** this callback needs to return true / false (Return true if you want to block the default behavior).
This callback works **only on specific items (hard-coded in gt client, cant be changed)** when double tapped in inventory.

```
onPlayerConvertItemCallback(function(world, player, item_id)
    print(item_id)
    return false
end)
```

**HUGE** Tons of added setTileData Lua properties:
You can use getTileData & setTileData to change those properties for tiles!

```
TILE_DATA_TYPE_SEED_FRUITS_COUNT = 0,
TILE_DATA_TYPE_SEED_PLANTED_TIME = 1,
TILE_DATA_TYPE_MAGPLANT_ITEM_COUNT = 2,
TILE_DATA_TYPE_VENDING_ITEM_COUNT = 3,
TILE_DATA_TYPE_SIGN_TEXT = 4,
TILE_DATA_TYPE_DOOR_TEXT = 5,
TILE_DATA_TYPE_DOOR_IS_OPEN = 6,
TILE_DATA_TYPE_DOOR_DESTINATION = 7,
TILE_DATA_TYPE_DOOR_ID = 8,
TILE_DATA_TYPE_VENDING_ITEM_ID = 9,
TILE_DATA_TYPE_VENDING_PRICE = 10,
TILE_DATA_TYPE_VENDING_EARNED = 11,
TILE_DATA_TYPE_DISPLAY_BLOCK_ITEM_ID = 12,
TILE_DATA_TYPE_MAGPLANT_ITEM_ID = 13,
TILE_DATA_TYPE_MAGPLANT_IS_ACTIVE = 14,
TILE_DATA_TYPE_MAGPLANT_IS_MAGNET = 15,
TILE_DATA_TYPE_MAGPLANT_SPACE = 16,
TILE_DATA_TYPE_MAGPLANT_GEMS = 17,
TILE_DATA_TYPE_MAGPLANT_SECOND_ITEM_ID = 18,
TILE_DATA_TYPE_MAGPLANT_IS_ENABLED = 19,
TILE_DATA_TYPE_MAGPLANT_HARVEST_TREES = 20,
TILE_DATA_TYPE_MAGPLANT_COLLECT_SEEDS = 21
```
