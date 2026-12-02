-- Example script from WEBtoCC
-- Run it in ComputerCraft with:  webtocc run hello

term.clear()
term.setCursorPos(1, 1)
if term.isColour() then term.setTextColour(colours.yellow) end
print("Hello from the web!")
term.setTextColour(colours.white)
print("This computer is #" .. os.getComputerID())
