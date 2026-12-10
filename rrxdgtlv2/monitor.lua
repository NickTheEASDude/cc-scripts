-- NOTE: Requires https://github.com/NickTheEASDude/cc-scripts/raw/refs/heads/main/apis/alarm.lua (as cross.lua)
local Cross = require("cross")
local cross1 = Cross:new("find", "cross", "NAC")

local function checkRX()
    while true do
        cross1:receive()
        sleep()
    end
end

local function main()
    local monitor = peripheral.wrap("top")
    local a = false
    while true do
        if cross1.err then
            monitor.setBackgroundColor(colors.red)
            monitor.clear()
            sleep(0.5)
            monitor.setBackgroundColor(colors.black)
            monitor.clear()
            sleep(0.5)
        elseif cross1.alarm then
            if not a then
                true
                monitor.setBackgroundColor(colors.yellow)
                monitor.clear()
                sleep(2)
            else
                monitor.setBackgroundColor(colors.red)
                monitor.clear()
                sleep()
            end
        else
            a = false
            monitor.setBackgroundColor(colors.black)
            monitor.clear()
            sleep()
        end
    end
end
parallel.waitForAll(main, checkRX)
