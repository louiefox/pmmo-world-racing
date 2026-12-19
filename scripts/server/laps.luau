local gates = {"start", "north", "west", "south"}
local drivers = {}

hook.Add("Start", "Trial.sign", function()
    local sign = ecs.find("circuit") or ecs.spawn("circuit")
    sign:set("Position", {x = 18, z = 0})
    sign:set("Sign", {title = "TIME TRIAL", height = 4.8})
end)

local function seconds(ticks)
    return math.floor(ticks * 100 / HZ) / 100
end

hook.Add("Step", "Trial.gates", function(tick, players, world)
    for _, player in ipairs(players) do
        local car = drivers[player.id] or {gate = 1, laps = 0}
        drivers[player.id] = car
        if not player.seated or not player:inside("circuit") then
            car.start, car.gate = nil, 1
            player.view = {driving = player.seated}
        else
            if player:inside(gates[car.gate]) then
                if car.gate == 1 then
                    if car.start then
                        local lap = tick - car.start
                        car.laps += 1
                        car.best = math.min(car.best or lap, lap)
                        player.notice = "Lap " .. car.laps .. "   " .. seconds(lap) .. "s"
                    end
                    car.start = tick
                end
                car.gate = car.gate % #gates + 1
            end
            player.view = {
                driving = true, gate = gates[car.gate], laps = car.laps,
                elapsed = car.start and seconds(tick - car.start),
                best = car.best and seconds(car.best),
                record = world.record and seconds(world.record),
            }
        end
    end
end)

hook.Add("Leave", "Trial.leave", function(id)
    drivers[id] = nil
end)

local function syncBest(player)
    local car = drivers[player.id]
    if not car then return end
    local saved = player:read("best")
    if saved then car.best = math.min(car.best or saved, saved) end
    if not car.best then return end
    if car.best ~= saved then player:save("best", car.best) end
    local record = ecs.read("record")
    if not record or car.best < record then
        ecs.save("record", car.best)
        player:notice("Track record   " .. seconds(car.best) .. "s")
    end
end

hook.Add("Join", "Trial.load", syncBest)
hook.Add("ProfileReady", "Trial.load", syncBest)
hook.Add("Tick", "Trial.sync", syncBest)
hook.Add("TriggerEnter", "Trial.finish", function(id, other)
    if id == "start" and other.kind == "vehicle" then
        local player = other:player()
        if player then syncBest(player) end
    end
end)
