-- NOTE: Requires https://github.com/NickTheEASDude/cc-scripts/raw/refs/heads/main/apis/alarm.lua (as cross.lua)
local Cross = require("cross")
local cross1 = Cross:new("find", "cross", "NAC")

local function spkPlay(inst, vol, pitch)
    for _,b in ipairs{peripheral.find("speaker")} do
        b.playNote(inst, vol, pitch)
    end
end

local function checkRX()
    while true do
        cross1:receive()
        sleep()
    end
end

local function main()
    local a = false
    while true do
        if cross1.err then
            a = false
            sleep()
        elseif cross1.alarm and not cross1.silence then
            a = true
            spkPlay("harp",3,0)
            spkPlay("harp",3,4)
            sleep(1)
            spkPlay("harp",3,0)
            spkPlay("harp",3,5)
            sleep(1)
            spkPlay("harp",3,0)
            spkPlay("harp",3,7)
            sleep(1)
            spkPlay("harp",3,0)
            spkPlay("harp",3,5)
            sleep(1)
        else
            if a then
                a = false
                spkPlay("harp",3,0)
                spkPlay("harp",3,4)
                sleep()
            else
                sleep()
            end
        end
    end
end
parallel.waitForAll(main,checkRX)
