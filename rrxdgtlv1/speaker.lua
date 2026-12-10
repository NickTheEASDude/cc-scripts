local function Note(a)
    for _, v in ipairs{peripheral.find("speaker")} do
        v.playNote("harp", 3, a)
    end
end

local a = false
while true do
    local drive = peripheral.find("drive")
    local diskName = ({pcall(peripheral.getName, drive)})[2]
    if not disk.hasData(diskName) then
        term.clear()
        term.setCursorPos(1, 1)
        print("No Disk Found!")
        sleep()
    else
        local stat, signal = pcall(io.input, (disk.getMountPath(diskName) or "none") .. "/signal")
        if not stat then
            term.clear()
            term.setCursorPos(1, 1)
            print("Signalfile Not Found!")
            sleep()
        else
            term.clear()
            local msg = signal:read()
            signal:close()
            if msg == "Both" then 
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
            elseif ({None = true, Visual = true})[msg] then
                if a then
                    Note(0)
                    Note(4)
                    a = false
                else
                    sleep()
                end
            else
                term.clear()
                term.setCursorPos(1, 1)
                print("Bad Signal State!")
                sleep()
            end
        end
    end
end