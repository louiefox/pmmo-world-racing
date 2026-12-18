local waiting = {}

ecs.system({"Vehicle"}, function(vehicle)
    local vacant = vehicle:get("Vehicle").vacant_seconds
    if vacant and vacant >= 30 then
        vehicle:despawn()
        if not ecs.spawn(vehicle.id) then waiting[vehicle.id] = true end
    end
end, 0.1)

hook.Add("Update", "Vehicles.retryBlockedSpawns", function()
    for id in pairs(waiting) do
        if ecs.find(id) or ecs.spawn(id) then waiting[id] = nil end
    end
end)
