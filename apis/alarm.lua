local Alarm = {}
Alarm.__index = Alarm
function Alarm:new(modemSide, building, pType)
    if not (modemSide and building and pType) then
        error("Not enough arguments, expected 3", 0)
    end
    local instance = setmetatable({}, Alarm)
    instance.modemSide = modemSide
    instance.building = building
    instance.alarm = false
    instance.silence = false
	instance.err = false
    if modemSide == "findWireless" then
        for _, b in ipairs({peripheral.find("modem")}) do
            if b.isWireless() then
                instance.modemSide = peripheral.getName(b)
                print("Set modem side to " .. instance.modemSide)
                break
            end
        end
    elseif modemSide == "find" then
	    local foundModem = peripheral.find("modem")
	    instance.modemSide = peripheral.getName(foundModem)
        print("Set modem side to " .. instance.modemSide)
    elseif modemSide == "none" then
        print("Ignoring modem, any calls to transmit or receive will just immediately return")
        instance.modemSide = "none"
    elseif peripheral.getType(modemSide) ~= "modem" then
        error("Peripheral on side " .. modemSide .. " is not a modem", 0)
    end
    local modem = peripheral.wrap(instance.modemSide)
    if not modem and instance.modemSide ~= "none" then
        error("Modem not found on side " .. instance.modemSide, 0)
    end
    instance.modem = modem
    local inC = 0
    local outC = 0
    if pType == "Panel" then
        inC = 23
        outC = 22
    elseif({IDC = true, NAC = true})[pType] then
        inC = 22
        outC = 23
    else
        error("Invalid device type", 0)
    end
    instance.inC = inC
    instance.outC = outC
    instance.pType = pType
    return instance
end
function Alarm:transmit(tType)
    if not self.modem then
        return nil
    end
    if not ({alarm = true, silence = true, reset = true, err = true})[tType] then
        error("Invalid transmit type", 0)
    end
    self.modem.transmit(self.outC, self.inC, {self.building, tType:gsub("^%l", string.upper)})
end
function Alarm:receive()
    if not self.modem then
        return nil
    end
    self.modem.open(self.inC)
    local events = {os.pullEvent("modem_message")}
    if events[3] == self.inC and events[4] == self.outC then
        local msg = events[5]
        if type(msg) == "table" and msg[1] == self.building then
            if msg[2] == "Alarm" then
                self.alarm = true
                self.silence = false
                self.err = false
            elseif msg[2] == "Silence" then
                self.alarm = true
                self.silence = true
                self.err = false
            elseif msg[2] == "Reset" then
                self.alarm = false
                self.silence = false
                self.err = false
            elseif msg[2] == "Err" then
                self.alarm = false
                self.silence = false
                self.err = true
            end
        end
    end
    self.modem.close(self.inC)
end
return Alarm