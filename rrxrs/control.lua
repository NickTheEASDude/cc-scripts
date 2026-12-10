local function rf()
    local f = io.open(disk.getMountPath("left") .. "/state", "r")
    if not f then return nil end
    local c = f:read("*a")
    f:close()
    return c
end

local function wf(name)
    local f = io.open(disk.getMountPath("left") .. "/state", "w")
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
        rs.setAnalogOutput("left", 5)
        sleep()
    end
end

while true do
    if not disk.hasData("left") then err() end
    if not fs.exists(disk.getMountPath("left") .. "/state") then
        local test = {Up = true, Down = true}
        term.clear()
        term.setCursorPos(1,1)
        print("Setting Up Statefile.")
        print("What is current state of crossing?")
        print("Acceptable values are Up or Down")
        print("Case is Sensitive.")
        local input = io.read()
        assert(test[input], "Not Valid, Try Again.")
        wf(input)
    end
    term.clear()
    term.setCursorPos(1, 1)
    if rs.getInput("front") then
        if rf() == "Up" then 
            wf("Down")
            rs.setOutput("top", true)
            rs.setOutput("left", true)
            rs.setOutput("right", false)
            sleep(4)
            rs.setOutput("back", true)
            sleep(20/3)
            rs.setOutput("back", false)
            rs.setOutput("top", false)
        elseif rf() == "Down" then
            wf("Down")
            rs.setOutput("left", true)
        else
            err()
        end
        sleep()
    elseif not rs.getInput("front") then
        if rf() == "Down" then
            wf("Up")
            rs.setOutput("right", true)
            sleep()
            rs.setOutput("back", true)
            sleep(20/3)
            rs.setOutput("back", false)
            rs.setOutput("left", false)
        elseif rf() == "Up" then
            wf("Up")
            rs.setOutput("back", false)
            rs.setOutput("left", false)
            rs.setOutput("top", false)
            rs.setOutput("right", false)
        else
            err()
        end
        sleep()
    end
    sleep()
end