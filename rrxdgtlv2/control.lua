-- NOTE: Requires https://github.com/NickTheEASDude/cc-scripts/raw/refs/heads/main/apis/alarm.lua (as cross.lua)
local Cross = require("cross")
local crossTX = Cross:new("find", "cross", "Panel")
local crossRX = crossTX

local function rf()
    local f = io.open(disk.getMountPath("left") .. "/state", "r")
    if not f then return nil end
    local c = f:read("*a")
    f:close()
    return c
end

local function wf(file, name)
    local f = io.open(disk.getMountPath("left") .. "/" .. file, "w")
    if not f then return nil end
    local c = f:write(name)
    f:close()
    return c
end

local function err()
    while true do
        term.clear()
        term.setCursorPos(1,1)
        print("Crossing State Unknown or Disk Missing, Please Resolve.")
        if disk.hasData("left") then
            wf("signal", "Fault")
        end
        crossTX:transmit("err")
        sleep()
    end
end

local function noShiftErr()
    while true do
        term.clear()
        term.setCursorPos(1,1)
        print("No Sequenced Gearshift Detected, Please Resolve.")
        if disk.hasData("left") then
            wf("signal", "Fault")
        end
        crossTX:transmit("err")
        sleep()
    end
end

local function checkNewState(bool)
    if not bool then
        return rs.getInput("front")
    else
        return crossRX.alarm and not rs.getInput("front")
    end
end

local function checkRX()
    while true do
        crossRX:receive()
        sleep()
    end
end

local function main()
    local a = false
    local init = false
    local useRS = rs.getInput("bottom")
    while true do
        local gearShift = peripheral.find("Create_SequencedGearshift")
        if not gearShift then noShiftErr() end
        if not disk.hasData("left") then err() end
        if not fs.exists(disk.getMountPath("left") .. "/state") then
            local test = {Up = true, Down = true}
            term.clear()
            term.setCursorPos(1, 1)
            print("Setting Up Statefile.")
            print("What is current state of crossing?")
            print("Acceptable values are Up or Down")
            print("Case is Sensitive.")
            local input = io.read()
            assert(test[input], "Not Valid, Try Again.")
            wf("state", input)
        end
        term.clear()
        term.setCursorPos(1, 1)
        if not init then
            init = true
            if rf() == "Up" then
                crossRX.alarm = false
            elseif rf() == "Down" then
                crossRX.alarm = true
            end
        end
        if checkNewState(useRS) then
            if rf() == "Up" then 
                a = false
                wf("state", "Down")
                wf("signal", "Both")
                crossTX:transmit("alarm")
                sleep(4)
                gearShift.rotate(80)
                while gearShift.isRunning() do sleep() end
                wf("signal", "Visual")
                crossTX:transmit("silence")
            elseif rf() == "Down" then
                if not a then
                    wf("state","Down")
                    wf("signal","Visual")
                    crossTX:transmit("silence")
                    a = true
                end
            else
                err()
            end
            sleep()
        elseif not checkNewState(useRS) then
            if rf() == "Down" then
                a = false
                wf("state", "Up")
                gearShift.rotate(80, -1)
                while gearShift.isRunning() do sleep() end
                wf("signal", "None")
                crossRX.alarm = false
                crossTX:transmit("reset")
            elseif rf() == "Up" then
                if not a then
                    wf("state", "Up")
                    wf("signal", "None")
                    crossRX.alarm = false
                    crossTX:transmit("reset")
                    a = true
                end
            else
                err()
            end
            sleep()
        end
        sleep()
    end
end
parallel.waitForAll(main, checkRX)
