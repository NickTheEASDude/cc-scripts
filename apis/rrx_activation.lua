local function tableContains(tbl, str)
    for _, b in ipairs(tbl) do
        if b == str then
            return true
        end
    end
    return false
end
local Crossing = {}
Crossing.__index = Crossing
function Crossing:new(modemSide, driveSide, CID)
    if not (modemSide and driveSide and CID) then
        error("Not enough arguments, expected 3", 0)
    end
    local instance = setmetatable({}, Crossing)
    instance.modemSide = modemSide
    instance.driveSide = driveSide
    instance.isActive = false
    instance.activeTargets = {}
    if modemSide == "findWireless" then
        for _, b in ipairs({peripheral.find("modem")}) do
            if b.isWireless() then
                instance.modemSide = peripheral.getName(b)
                print("Set modem side to " .. instance.modemSide)
                break
            end
        end
    end
    local modem = peripheral.wrap(instance.modemSide)
    if not modem then
        error("Modem not found on side " .. instance.modemSide, 0)
    end
    instance.modem = modem
    if driveSide == "find" then
        for _, b in ipairs({peripheral.find("drive")}) do
            if b.hasData() then
                instance.driveSide = peripheral.getName(b)
                print("Set disk drive side to " .. instance.driveSide)
                break
            end
        end
    end
    local drive = peripheral.wrap(instance.driveSide)
    if not drive then
        error("Disk drive not found on side " .. instance.driveSide, 0)
    elseif not drive.hasData() then
        error("Disk drive on side " .. instance.driveSide .. " has no disk", 0)
    end
    instance.drive = drive
    
    print("Instance ID " .. CID)
    local targets = {}
    instance.targetsPath = drive.getMountPath() .. "/targets" .. CID
    if not fs.exists(instance.targetsPath) then
        local targetFile = io.open(instance.targetsPath, "w")
		print("\nEnter crossing targets.")
        print('Type "done" when finished')
        local entry = io.read()
        while entry:lower() ~= "done" do
            targetFile:write(entry .. "\n")
            table.insert(targets, entry)
            entry = io.read()
        end
        targetFile:close()
    else
        print("Crossing targets:")
        for line in io.lines(instance.targetsPath) do
            table.insert(targets, line)
            print(line)
        end
    end
    instance.targets = targets
    return instance
end

function Crossing:transmit()
    self.modem.transmit(20, 20, {self.targets, "Active"})
end

function Crossing:receive()
    self.modem.open(20)
    local events = {os.pullEvent("modem_message")}
    if events[3] == 20 and events[4] == 20 then
        local payload = events[5]
        local condition = (
            type(payload) == "table"
            and payload[2] == "Active"
            and type(payload[1]) == "table"
        )
        if condition then
            local isActive = false
            for _, b in ipairs(payload[1]) do
                if tableContains(self.targets, b) then
                    isActive = true
                    table.insert(self.activeTargets, b)
                end
            end
            self.isActive = isActive
        end
    end
    self.modem.close(20)
end
return Crossing
