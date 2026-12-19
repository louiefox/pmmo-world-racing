local function returnVehicle(id)
    local vehicle = ecs.find(id)
    if vehicle then
        if vehicle:get("Vehicle").pilot then return end
        vehicle:despawn()
    end
    if not ecs.spawn(id) then world.after(id, 1, returnVehicle) end
end

local function schedule(vehicle)
    local empty = vehicle:get("Vehicle").vacant_seconds
    if empty then world.after(vehicle.id, math.max(1 / HZ, 30 - empty), returnVehicle) end
end

hook.Add("Start", "Vehicles.resume", function()
    for _, vehicle in ipairs(ecs.query({"Vehicle"})) do schedule(vehicle) end
end)

hook.Add("VehicleEnter", "Vehicles.cancel", function(_, id)
    world.cancel("vehicle:" .. id)
end)

hook.Add("VehicleExit", "Vehicles.park", function(_, id)
    local vehicle = ecs.find("vehicle:" .. id)
    if vehicle then schedule(vehicle) end
end)

hook.Add("Leave", "Vehicles.disconnect", function(id)
    for _, vehicle in ipairs(ecs.query({"Vehicle"})) do
        if vehicle:get("Vehicle").pilot == id then world.after(vehicle.id, 30, returnVehicle) end
    end
end)
