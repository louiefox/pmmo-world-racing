hook.Add("Draw", "Trial.timing", function()
    local race = view.data
    if race.driving == nil then return end
    local left = view.width / 2 - 166
    local top = 16
    if view.width <= 710 then top = 86 end
    if not race.driving then
        draw.rect(left, top, 332, 38, "101a29ed")
        draw.text(left + 22, top + 25, "Drive a GT or fly a helicopter", 16, "ffcd58")
        return
    end
    if not race.elapsed then return end

    draw.rect(left, top, 332, 94, "101a29ed")
    draw.rect(left, top, 4, 94, "ffcd58")
    local elapsed = race.elapsed .. "s"
    local best = race.best and race.best .. "s" or "--"
    local record = race.record and race.record .. "s" or "--"
    draw.text(left + 16, top + 26, elapsed, 18, "ffcd58")
    draw.text(left + 180, top + 26, "Best  " .. best, 15, "f3f8ff")
    draw.text(left + 16, top + 53, "Next gate   /   " .. race.gate, 15, "56dfcf")
    draw.text(left + 245, top + 53, "Lap " .. (race.laps + 1), 15, "56dfcf")
    draw.text(left + 16, top + 79, "Track record   " .. record, 14, "f3f8ff")
end)
