local gates = {"start", "north", "west", "south"}
local drivers = {}
local function seconds(ticks)
    return tostring(math.floor(ticks * 100 / HZ) / 100) .. "s"
end

local function event(name, player, subject, world)
    if name ~= "join" and name ~= "tick" and not (name == "zone_enter" and subject == "start") then
        return
    end
    local car = drivers[player.id]
    if not car then
        return
    end
    car.record = world.record
    if player.saved.best then
        car.best = math.min(car.best or player.saved.best, player.saved.best)
    end
    if car.best then
        local update = {}
        if car.best ~= player.saved.best then
            update.save_key, update.save_value = "best", car.best
        end
        if not world.record or car.best < world.record then
            update.key, update.value = "record", car.best
            update.notice = "Track record   " .. seconds(car.best)
            car.record = car.best
        end
        return update
    end
end

local function step(tick, players)
    local present = {}
    for _, player in ipairs(players) do
        local car = drivers[player.id] or {gate = 1, laps = 0}
        present[player.id] = car
        if not player.seated then
            car.start, car.gate = nil, 1
            player.banner = {{{text = "Board a GT to start a time trial"}}}
        else
            if player.zones[gates[car.gate]] then
                if car.gate == 1 then
                    if car.start then
                        local lap = tick - car.start
                        car.laps += 1
                        car.best = math.min(car.best or lap, lap)
                        player.notice = "Lap " .. car.laps .. "   " .. seconds(lap)
                    end
                    car.start = tick
                end
                car.gate = car.gate % #gates + 1
            end
            local time = car.start and seconds(tick - car.start) or "Cross the line"
            local best = car.best and seconds(car.best) or "--"
            player.banner = {
                {{text = time, color = "ffcd58"}, {text = "Best " .. best}},
                {{text = "Next gate   /   " .. gates[car.gate], color = "56dfcf"}},
            }
            if car.record then
                player.banner[3] = {{text = "Track record   " .. seconds(car.record)}}
            end
        end
    end
    drivers = present
    return false
end

return event, step
