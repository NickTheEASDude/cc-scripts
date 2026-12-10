local function Note(a)
    for _, v in ipairs{peripheral.find("speaker")} do
        v.playNote("harp", 3, a)
    end
end

local a = false
while true do
    if rs.getInput("back") or rs.getInput("bottom") then
        Note(0)
        Note(4)
        sleep(1)
        Note(0)
        Note(5)
        sleep(1)
        Note(0)
        Note(7)
        sleep(1)
        Note(0)
        Note(5)
        sleep(1)
        a = true
    elseif not (rs.getInput("back") or rs.getInput("bottom")) then
        if a then
            Note(0)
            Note(4)
            a = false
        else
            sleep()
        end
    end
end