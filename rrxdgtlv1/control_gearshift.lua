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
        term.setCursorPos(1, 1)
        print("Crossing State Unknown or Disk Missing, Please Resolve.")
        if disk.hasData("left") then
            wf("signal", "Fault")
        end
        sleep()
    end
end

function noShiftErr()
    while true do
        term.clear()
        term.setCursorPos(1, 1)
        print("No Sequenced Gearshift Detected, Please Resolve.")
        if disk.hasData("left") then
            wf("signal", "Fault")
        end
        sleep()
    end
end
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
    if rs.getInput("front") then
        if rf() == "Up" then 
            wf("state", "Down")
            wf("signal", "Both")
            sleep(4)
            gearShift.rotate(80)
            while gearShift.isRunning() do sleep() end
            wf("signal", "Visual")
        elseif rf() == "Down" then
            wf("state", "Down")
            wf("signal", "Visual")
        else
            err()
        end
        sleep()
    elseif not rs.getInput("front") then
        if rf() == "Down" then
            wf("state", "Up")
            gearShift.rotate(80, -1)
            while gearShift.isRunning() do sleep() end
            wf("signal", "None")
        elseif rf() == "Up" then
            wf("state", "Up")
            wf("signal", "None")
        else
            err()
        end
        sleep()
    end
    sleep()
end