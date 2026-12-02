-- Welcome to WEBtoCC!
-- Write your script here, press "Send to CC",
-- then type  webtocc run hello  in ComputerCraft.

term.clear()
term.setCursorPos(1, 1)

if term.isColour() then term.setTextColour(colours.yellow) end
print("Hello from the web!")
term.setTextColour(colours.white)

print("This computer is #" .. os.getComputerID())
print("Day " .. os.day() .. ", time " .. textutils.formatTime(os.time()))
