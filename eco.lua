-- Estacao Eco, gameplay for Lior Engine 0.5
local sin, cos, rad = math.sin, math.cos, math.rad
local botCount = 6
local guns = {
    {name = "Pulso", capacity = 12, damage = 1, cooldown = 0.16, reload = 0.8},
    {name = "Impacto", capacity = 5, damage = 2, cooldown = 0.42, reload = 1.15},
}

local function botName(i)
    return "Bot " .. i
end

local function status(s)
    if s.remaining == 0 then
        hud("ESTACAO SEGURA  |  R: nova rodada")
    elseif s.health == 0 then
        hud("ESCUDO ESGOTADO  |  R: tentar de novo")
    else
        local ammo = s.reload > 0 and "RECARGA" or string.format("%02d/%02d", s.ammo[s.gun], guns[s.gun].capacity)
        hud(string.format("ESC %03d  |  BOTS %d/%d\n%s %s", s.health, s.remaining, botCount, guns[s.gun].name, ammo))
    end
end

local function weapons(player, s)
    local yaw, pitch = rad(player.rot.y), rad(player.rot.x)
    local x, z, cp, sp = cos(yaw), sin(yaw), cos(pitch), sin(pitch)
    local ahead = 0.67 - s.kick * 0.65
    local drop = 0.26 + (s.reload > 0 and 0.19 or 0)
    local side = 0.34
    for i = 1, #guns do
        local gun = find("Arma " .. i)
        if gun then
            if i == s.gun then
                gun.pos.x = player.pos.x + x * cp * ahead - z * side + x * sp * drop
                gun.pos.y = player.pos.y + sp * ahead - cp * drop
                gun.pos.z = player.pos.z + z * cp * ahead + x * side + z * sp * drop
                gun.rot.x = player.rot.x
                gun.rot.y = -90 - player.rot.y
            else
                gun.pos.y = -10
            end
        end
    end
end

local function botPosition(i, elapsed)
    local lane = ((i - 1) % 3 - 1) * 5.5
    local row = i <= 3 and -2 or -7
    return lane + sin(elapsed * 1.1 + i) * 1.55, row + cos(elapsed * 0.7 + i) * 1.25
end

function onStart(player)
    local s = player.vars
    s.health, s.remaining, s.elapsed = 100, botCount, 0
    s.gun, s.reload, s.cooldown, s.kick = 1, 0, 0, 0
    s.ammo = {guns[1].capacity, guns[2].capacity}
    s.bots = {}
    s.cover = {}
    player.pos = {x = 0, y = 1.65, z = 9}
    player.rot = {x = 0, y = -90, z = 0}
    for i = 1, 2 do
        local cover = find("Cobertura " .. i)
        if cover then s.cover[#s.cover + 1] = {pos = cover.pos, scl = cover.scl} end
    end
    for i = 1, botCount do
        s.bots[i] = {health = 2, nextShot = 3.8 + i * 0.80}
        local bot = find(botName(i))
        if bot then
            bot.pos.x, bot.pos.z = botPosition(i, 0)
            bot.pos.y = 0
        end
    end
    weapons(player, s)
    status(s)
end

local function walkable(s, x, z)
    if math.abs(x) > 11.3 or math.abs(z) > 11.3 then return false end
    for _, cover in ipairs(s.cover) do
        if math.abs(x - cover.pos.x) < cover.scl.x + 0.32 and
           math.abs(z - cover.pos.z) < cover.scl.z + 0.32 then return false end
    end
    return true
end

local function movePlayer(player, s, dt)
    local dx, dy = input.mouseDelta()
    player.rot.y = (player.rot.y + dx * 0.19 + 180) % 360 - 180
    player.rot.x = math.max(-83, math.min(83, player.rot.x - dy * 0.19))
    local forward = (input.down("w") and 1 or 0) - (input.down("s") and 1 or 0)
    local side = (input.down("d") and 1 or 0) - (input.down("a") and 1 or 0)
    local speed = input.down("shift") and 7.0 or 4.4
    local step = speed * dt / math.max(1, math.sqrt(forward * forward + side * side))
    local yaw = rad(player.rot.y)
    local x = player.pos.x + (cos(yaw) * forward - sin(yaw) * side) * step
    local z = player.pos.z + (sin(yaw) * forward + cos(yaw) * side) * step
    if walkable(s, x, player.pos.z) then player.pos.x = x end
    if walkable(s, player.pos.x, z) then player.pos.z = z end
end

local function updateBots(player, s)
    for i, state in ipairs(s.bots) do
        local bot = state.health > 0 and find(botName(i))
        if bot then
            bot.pos.x, bot.pos.z = botPosition(i, s.elapsed)
            bot.pos.y = 0.025 * sin(s.elapsed * 6 + i)
            local dx, dz = player.pos.x - bot.pos.x, player.pos.z - bot.pos.z
            local distance = math.sqrt(dx * dx + dz * dz)
            bot.rot.y = math.deg(math.atan(dx, dz))
            if s.elapsed >= state.nextShot then
                state.nextShot = s.elapsed + 4.3 + i * 0.16
                if distance > 1.2 and distance < 16 then
                    local step = 1.05 / distance
                    local start = {x = bot.pos.x + dx * step, y = 1.55, z = bot.pos.z + dz * step}
                    local aim = {x = player.pos.x - start.x, y = player.pos.y - start.y, z = player.pos.z - start.z}
                    local hit = raycast(start, aim, distance - 1.06)
                    if not hit or hit.name:match("^Arma ") then
                        s.health = math.max(0, s.health - 5)
                    end
                end
            end
        end
    end
end

local function fire(player, s, gun)
    s.ammo[s.gun] = s.ammo[s.gun] - 1
    s.cooldown, s.kick = gun.cooldown, 0.16
    local yaw, pitch = rad(player.rot.y), rad(player.rot.x)
    local hit = raycast(player.pos,
        {x = cos(yaw) * cos(pitch), y = sin(pitch), z = sin(yaw) * cos(pitch)}, 55)
    local index = hit and tonumber(hit.name:match("^Bot (%d+)$"))
    if index and s.bots[index] and s.bots[index].health > 0 then
        local state = s.bots[index]
        state.health = state.health - gun.damage
        if state.health <= 0 then
            s.remaining = s.remaining - 1
            local bot = find(botName(index))
            if bot then bot.pos.y = -10 end
        end
        shotFlash(true)
    else
        shotFlash(false)
    end
end

function onUpdate(player, dt)
    local s = player.vars
    if input.pressed("r") then
        onStart(player)
        return
    end
    if s.health == 0 or s.remaining == 0 then return end
    s.elapsed = s.elapsed + dt
    s.cooldown, s.kick = math.max(0, s.cooldown - dt), math.max(0, s.kick - dt)
    movePlayer(player, s, dt)
    local gun = input.pressed("1") and 1 or (input.pressed("2") and 2 or s.gun)
    if gun ~= s.gun then s.gun, s.reload = gun, 0 end
    local weapon = guns[s.gun]
    if s.reload > 0 then
        s.reload = math.max(0, s.reload - dt)
        if s.reload == 0 then s.ammo[s.gun] = weapon.capacity end
    elseif (input.pressed("e") and s.ammo[s.gun] < weapon.capacity) or
           (input.pressed("mouse1") and s.ammo[s.gun] == 0) then
        s.reload = weapon.reload
    elseif input.pressed("mouse1") and s.cooldown == 0 then
        fire(player, s, weapon)
    end
    updateBots(player, s)
    weapons(player, s)
    status(s)
end
