print("(Loaded) Gem Spawn Command — Growtopia Style by chatgpt")

-- Role yang boleh pakai
local ROLE_DEV = 51

-- Daftarkan perintah
registerLuaCommand({
    command = "spawn",
    roleRequired = ROLE_DEV,
    description = "Spawn gems around you like in Growtopia. Usage: /spawn <total_gems>"
})

-- Daftar pecahan gem (seperti Growtopia)
local gemTiers = {
    {value = 100, color = "`5Purple"},
    {value = 50,  color = "`2Green"},
    {value = 10,  color = "`4Red"},
    {value = 5,   color = "`9Blue"},
    {value = 1,   color = "`6Yellow"}
}

onPlayerCommandCallback(function(world, player, fullCommand)
    local cmd, args = fullCommand:match("^(%S+)%s*(.*)$")
    if cmd ~= "spawn" then return false end

    if not player:hasRole(ROLE_DEV) then
        player:onConsoleMessage("`4Access Denied:` Only Developer can use this command.")
        return true
    end

    local totalGems = tonumber(args)
    if not totalGems or totalGems <= 0 then
        player:onConsoleMessage("`oUsage:` /spawn <total_gems>")
        return true
    end

    local px = math.floor(player:getPosX())
    local py = math.floor(player:getPosY())
    local radius = 3  -- area sekitar player (7x7)

    local dropped = 0
    local tiles = {}

    -- Ambil semua tile sekitar player
    for dx = -radius, radius do
        for dy = -radius, radius do
            table.insert(tiles, {x = px + dx, y = py + dy})
        end
    end

    -- Acak urutan tile agar drop menyebar
    for i = #tiles, 2, -1 do
        local j = math.random(i)
        tiles[i], tiles[j] = tiles[j], tiles[i]
    end

    -- Pecah total gems ke dalam pecahan Growtopia
    local index = 1
    while totalGems > 0 and index <= #tiles do
        for _, tier in ipairs(gemTiers) do
            if totalGems >= tier.value then
                local t = tiles[index]
                if t then
                    world:spawnGems(t.x, t.y, tier.value, player)
                    totalGems = totalGems - tier.value
                    dropped = dropped + tier.value
                    index = index + 1
                    break
                end
            end
        end
    end

    player:onConsoleMessage("`2Spawned " .. dropped .. " gems around your position!`o")
    world:useItemEffect(player:getNetID(), 32, player:getNetID(), 0)
    return true
end)
