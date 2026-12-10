local a = false
local monitor = peripheral.find("monitor")
monitor.clear()
while true do
    if rs.getInput("right") or rs.getInput("bottom") then
        if rs.getAnalogInput("right") == 5 or rs.getAnalogInput("bottom") == 5 then
            monitor.setBackgroundColor(colors.red)
            monitor.clear()
            sleep(0.5)
            monitor.setBackgroundColor(colors.black)
            monitor.clear()
            sleep(0.5)
        elseif not a then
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
    elseif not (rs.getInput("right") or rs.getInput("bottom")) then
        monitor.setBackgroundColor(colors.black)
        monitor.clear()
        a = false 
    end
    sleep()
end