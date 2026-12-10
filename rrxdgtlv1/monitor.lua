local a = false
local monitor = peripheral.find("monitor")
monitor.clear()

local function err()
    monitor.setBackgroundColor(colors.red)
    monitor.clear()
    sleep(0.5)
    monitor.setBackgroundColor(colors.black)
    monitor.clear()
    sleep(0.5)
end

while true do
    local drive = peripheral.find("drive")
    local diskName = ({pcall(peripheral.getName, drive)})[2]
    if not disk.hasData(diskName) then
        term.clear()
        term.setCursorPos(1, 1)
        print("No Disk Found!")
        err()
    else
        local stat, signal = pcall(io.input, (disk.getMountPath(diskName) or "none").."/signal")
        if not stat then
            term.clear()
            term.setCursorPos(1, 1)
            print("Signalfile Not Found!")
            err()
        else
            term.clear()
            local msg = signal:read()
            signal:close()
            if ({Both = true, Visual = true})[msg] then
                if not a then
                    monitor.setBackgroundColor(colors.yellow)
                    monitor.clear()
                    sleep(2)
                    monitor.setBackgroundColor(colors.red)
                    monitor.clear()
                    a = true
                elseif a then
                    monitor.setBackgroundColor(colors.red)
                    monitor.clear()
                end
            elseif msg == "None" then
                monitor.setBackgroundColor(colors.black)
                monitor.clear()
                a = false
            else
                term.clear()
                term.setCursorPos(1, 1)
                print("Bad Signal State!")
                err()
            end
        end
    end
    sleep()
end