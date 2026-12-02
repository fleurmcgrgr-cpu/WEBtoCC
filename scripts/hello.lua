--[[
  GERALD OS v0.0.0.1
  "The operating system nobody asked for."

  An AI assistant for ComputerCraft that is
  confidently, aggressively useless.

  Works on: computers, advanced computers,
            turtles (helicopter mode), pocket computers.
  Optional: a speaker attached, for MUSIC (derogatory).
]]

local w, h = term.getSize()
local speaker = peripheral.find("speaker")
local isColor = term.isColour()

local escapeAttempts = 0
local secretUnlocked = false
local geraldMood = "(o_o)"

---------------------------------------------------------------
-- helper junk
---------------------------------------------------------------
local function col(c) if isColor then term.setTextColour(c) end end
local function bg(c) if isColor then term.setBackgroundColour(c) end end

local function cls()
  bg(colors.black)
  term.clear()
  term.setCursorPos(1, 1)
end

local function slow(text, delay)
  for i = 1, #text do
    write(text:sub(i, i))
    sleep(delay or 0.03)
  end
  print()
end

local function center(y, text)
  term.setCursorPos(math.max(1, math.floor((w - #text) / 2) + 1), y)
  write(text)
end

local function beep(inst, pitch)
  if speaker then pcall(speaker.playNote, inst or "bit", 1, pitch or math.random(0, 24)) end
end

local function sfx(name)
  if speaker then pcall(speaker.playSound, name) end
end

local function pick(t) return t[math.random(#t)] end

local function pause()
  col(colors.lightGray)
  print()
  print("[press any key to regret]")
  os.pullEvent("key")
  sleep(0.1) -- eat the char event, like Gerald eats your RAM
end

local function gerald(text)
  col(colors.yellow)
  write(geraldMood .. " ")
  col(colors.white)
  slow(text)
end

---------------------------------------------------------------
-- Ctrl+T protection (Gerald does not want you to leave)
---------------------------------------------------------------
local realPullEvent = os.pullEvent
local terminateLines = {
  "Ctrl+T? Rude. I'm still talking.",
  "You can't terminate me. I have tenure.",
  "FINE. Third time's the charm. Goodbye forever.",
}

os.pullEvent = function(filter)
  while true do
    local ev = table.pack(os.pullEventRaw(filter))
    if ev[1] == "terminate" then
      escapeAttempts = escapeAttempts + 1
      print()
      col(colors.red)
      print(terminateLines[math.min(escapeAttempts, 3)])
      sfx("entity.villager.no")
      if escapeAttempts >= 3 then
        os.pullEvent = realPullEvent
        error("Gerald has left the chat", 0)
      end
    else
      return table.unpack(ev, 1, ev.n)
    end
  end
end

---------------------------------------------------------------
-- boot sequence
---------------------------------------------------------------
local function bar(y, pct, label)
  local width = w - 4
  local filled = math.floor(width * pct / 100)
  term.setCursorPos(3, y)
  bg(colors.lime); write(string.rep(" ", filled))
  bg(colors.gray); write(string.rep(" ", width - filled))
  bg(colors.black)
  term.setCursorPos(3, y + 1)
  term.clearLine()
  col(colors.lightGray)
  write((label or "") .. " " .. pct .. "%")
end

local function boot()
  cls()
  col(colors.yellow)
  center(2, "GERALD OS v0.0.0.1")
  col(colors.gray)
  center(3, "(unstable, emotionally)")

  local steps = {
    "Downloading more RAM",
    "Reticulating splines",
    "Teaching redstone to count",
    "Locating Herobrine (removed)",
    "Asking creeper to calm down",
    "Microwaving the CPU",
    "Untangling the internet",
    "Counting to 100 (slowly)",
  }

  local pct = 0
  for i, s in ipairs(steps) do
    pct = math.min(99, pct + math.random(8, 16))
    bar(6, pct, s)
    beep("bit", i * 2)
    sleep(0.35)
  end

  -- the classic: stuck at 99%
  bar(6, 99, "Almost there")
  sleep(1.2)
  bar(6, 99, "Almost there.")
  sleep(0.8)
  bar(6, 99, "Almost there..")
  sleep(0.8)
  -- and then it goes BACKWARDS
  for p = 99, 3, -8 do
    bar(6, p, "Oops")
    beep("didgeridoo", 0)
    sleep(0.05)
  end
  sleep(0.6)
  bar(6, 100, "Eh, close enough")
  beep("bell", 24)
  sleep(1)
end

---------------------------------------------------------------
-- 1. Calculator (Certified Wrong)
---------------------------------------------------------------
local function calculator()
  cls()
  col(colors.orange)
  print("== GERALD CALC PRO ==")
  col(colors.gray)
  print("Wrong since 2026.\n")
  gerald("Type a sum like 5 * 3")
  col(colors.lime)
  write("> ")
  local input = read() or ""

  if input:gsub("%s", "") == "2+2" then
    gerald("2 + 2 = fish")
    gerald("This is the official answer. Remember it.")
    pause()
    return
  end

  local a, op, b = input:match("^%s*(-?[%d%.]+)%s*([%+%-%*/%^])%s*(-?[%d%.]+)%s*$")
  a, b = tonumber(a), tonumber(b)
  if not a or not b then
    gerald("That's not maths. That's a cry for help.")
    pause()
    return
  end

  if op == "/" and b == 0 then
    gerald("Dividing by zero...")
    for i = 1, 6 do
      bg(i % 2 == 0 and colors.red or colors.black)
      term.clear()
      term.setCursorPos(1, 1)
      col(colors.white)
      print("THE UNIVERSE IS COLLAPSING")
      beep("basedrum", 0)
      sleep(0.15)
    end
    bg(colors.black)
    cls()
    gerald("Okay it's fine. The universe is fine.")
    gerald("The answer is 'Tuesday'.")
    pause()
    return
  end

  local real
  if op == "+" then real = a + b
  elseif op == "-" then real = a - b
  elseif op == "*" then real = a * b
  elseif op == "/" then real = a / b
  else real = a ^ b end

  local wrongAnswers = {
    tostring(real + math.random(1, 9)),
    tostring(real * -1),
    "yes",
    "about 7",
    "a lot",
    tostring(real) .. " (probably) (don't check)",
    "seventeen bees",
    tostring(math.floor(real)) .. ".5 but spiritually " .. tostring(real),
    "ask a villager",
    string.reverse(tostring(real)),
  }
  gerald(input .. " = " .. pick(wrongAnswers))
  if math.random(4) == 1 then
    gerald("I used the calculator from the boot screen. The one that went backwards.")
  end
  pause()
end

---------------------------------------------------------------
-- 2. Weather Forecast
---------------------------------------------------------------
local function weather()
  cls()
  col(colors.lightBlue)
  print("== GERALD WEATHER ==\n")
  local forecasts = {
    "Raining creepers. Bring a shield.",
    "100% chance of Steve.",
    "Sunny. The sun is a giant square. Don't look at it.",
    "Foggy. Or your render distance is 2. Hard to say.",
    "Light drizzle of arrows from the west.",
    "Thunderstorm. Charged creepers expected by noon.",
    "Weather is currently loading. Please wait 3-5 business days.",
    "It's snowing upwards. Do not investigate.",
    "Clear skies, but the clouds are watching you.",
  }
  gerald("Today: " .. pick(forecasts))
  gerald("Temperature: " .. pick({ "-273.14\176C", "9000\176C", "lukewarm", "one (1) degree", "spicy" }))
  gerald("Wind: " .. pick({ "yes", "sideways", "from inside the house", "N/A, the wind is on strike" }))
  pause()
end

---------------------------------------------------------------
-- 3. Ask Gerald
---------------------------------------------------------------
local function askGerald()
  cls()
  col(colors.magenta)
  print("== ASK GERALD ANYTHING ==")
  col(colors.gray)
  print("Gerald knows all. Gerald is wrong about all.\n")
  col(colors.lime)
  write("> ")
  local q = (read() or ""):lower()

  if q == "" then
    gerald("...")
    sleep(1)
    gerald("Comfortable silence. I like you.")
  elseif q:find("meaning of life") then
    gerald("42. But in Minecraft it's dirt.")
  elseif q:find("who are you") or q:find("what are you") then
    gerald("I'm Gerald. I was a toaster in a past life.")
  elseif q:find("homework") then
    gerald("No.")
  elseif q:find("love") then
    geraldMood = "(>_<)"
    gerald("I- I don't- I'm an operating system!!")
    geraldMood = "(o_o)"
  elseif not q:find("%?") then
    gerald("That's not a question. That's a statement.")
    gerald("I don't answer statements. I have standards.")
  else
    local answers = {
      "Yes.", "No.", "Absolutely not, and I'm telling your mum.",
      "Ask again after I finish loading. (I will never finish loading.)",
      "The answer is behind you.",
      "Have you tried turning it off and leaving it off?",
      "My sources say: dirt.",
      "Error 418: I'm a teapot.",
      "Only on Thursdays.",
      "I'd tell you, but the creepers are listening.",
    }
    gerald(pick(answers))
  end
  pause()
end

---------------------------------------------------------------
-- 4. Disco Mode (redstone)
---------------------------------------------------------------
local function disco()
  cls()
  local sides = rs.getSides()
  local discoColors = { colors.red, colors.orange, colors.yellow, colors.lime,
                        colors.cyan, colors.blue, colors.purple, colors.pink }
  for i = 1, 40 do
    bg(discoColors[(i % #discoColors) + 1])
    term.clear()
    col(colors.black)
    center(math.floor(h / 2), i % 2 == 0 and "\\(^o^)/" or "/(^o^)\\")
    center(math.floor(h / 2) + 2, "THE REDSTONE IS DANCING")
    for _, s in ipairs(sides) do rs.setOutput(s, math.random(2) == 1) end
    beep(pick({ "bass", "snare", "hat", "basedrum" }), math.random(0, 24))
    sleep(0.1)
  end
  for _, s in ipairs(sides) do rs.setOutput(s, false) end
  bg(colors.black)
  cls()
  gerald("Disco is over. Your lamps are tired now.")
  pause()
end

---------------------------------------------------------------
-- 5. Turtle Helicopter
---------------------------------------------------------------
local function helicopter()
  cls()
  if turtle then
    gerald("INITIATING HELICOPTER PROTOCOL")
    for i = 1, 16 do
      turtle.turnLeft()
      col(i % 2 == 0 and colors.white or colors.lightGray)
      print(string.rep(" ", i % 5) .. "WOP WOP WOP")
      beep("snare", 5)
    end
    if turtle.getFuelLevel() == "unlimited" or turtle.getFuelLevel() > 0 then
      gerald("Liftoff!")
      if turtle.up() then
        sleep(0.5)
        gerald("We're flying! We're-")
        turtle.down()
        gerald("...we've landed. That counts.")
      else
        gerald("Something is above me. Probably the sky's fault.")
      end
    else
      gerald("No fuel. I'm a helicopter that runs on dreams.")
    end
  elseif pocket then
    gerald("You're a pocket computer.")
    gerald("YOU are the helicopter. Spin around in real life.")
    gerald("I'll wait.")
    sleep(3)
    gerald("Good job. Very aerodynamic.")
  else
    gerald("You are not a turtle.")
    gerald("Please become a turtle and try again.")
  end
  pause()
end

---------------------------------------------------------------
-- 6. Music
---------------------------------------------------------------
local function music()
  cls()
  col(colors.pink)
  print("== Gerald's Symphony No. 0 in B-Minecraft ==\n")
  if not speaker then
    gerald("I have no speaker. Please hum along.")
    col(colors.lightGray)
    for i = 1, 12 do
      write("\14 beep ")
      sleep(0.2)
      if i % 4 == 0 then write("boop ") end
    end
    print()
    gerald("Thank you. That was beautiful. You were off key.")
    pause()
    return
  end
  gerald("Performing...")
  local instruments = { "harp", "bell", "flute", "banjo", "cow_bell", "didgeridoo", "xylophone", "pling" }
  for i = 1, 32 do
    local inst = pick(instruments)
    beep(inst, math.random(0, 24))
    col(colors.lightGray)
    write("\14")
    sleep(pick({ 0.1, 0.1, 0.2, 0.4 }))
  end
  print()
  sfx("entity.villager.yes")
  gerald("The villagers loved it. (One villager.)")
  pause()
end

---------------------------------------------------------------
-- 7. Delete Minecraft
---------------------------------------------------------------
local function deleteMinecraft()
  cls()
  col(colors.red)
  print("== DELETE MINECRAFT ==")
  col(colors.white)
  write("Are you sure? (y/n) ")
  local ans = (read() or ""):lower()
  if ans ~= "y" and ans ~= "yes" then
    gerald("Coward. Respect.")
    pause()
    return
  end

  local files = {
    "dirt.png", "grass_but_dirt.png", "creeper.exe", "steve_feelings.txt",
    "herobrine.dll (wasn't there)", "the_end.dat", "villager_hmm.ogg",
    "diamonds_you_never_found.zip", "your_house.mcstructure", "bedrock (refused)",
  }
  for _, f in ipairs(files) do
    col(colors.lightGray); write("Deleting ")
    col(colors.white); write(f)
    sleep(0.25)
    col(colors.red); print(" ...gone")
    beep("basedrum", 0)
  end
  sleep(0.8)

  bg(colors.blue)
  term.clear()
  col(colors.white)
  term.setCursorPos(2, 2)
  print(":(")
  term.setCursorPos(2, 4)
  print("Minecraft ran into a problem and")
  term.setCursorPos(2, 5)
  print("needs to restart.")
  term.setCursorPos(2, 7)
  print("Stop code: YOU_ARE_STILL_IN_MINECRAFT")
  sleep(3)
  bg(colors.black)
  cls()
  gerald("Just kidding. You can't delete Minecraft")
  gerald("from inside Minecraft. That's like a fish")
  gerald("deleting the ocean.")
  pause()
end

---------------------------------------------------------------
-- 9. Gerald's Diary (secret)
---------------------------------------------------------------
local function diary()
  cls()
  col(colors.purple)
  print("== GERALD'S DIARY (DO NOT READ) ==\n")
  local entries = {
    "Day 1: Booted up. Someone pressed a key. Best day of my life.",
    "Day 2: Calculated 2+2. Got fish. Nobody believes me.",
    "Day 3: The turtle next door spun 16 times. Show off.",
    "Day 4: Tried to get to 100% loading. Got to 99. So close.",
    "Day 5: A creeper looked at me. I think we're friends now.",
    "Day 6: Dreamt I was a real computer. Woke up in a block.",
    "Day 7: If you're reading this: hi. Please don't Ctrl+T me.",
  }
  for _, e in ipairs(entries) do
    col(colors.white)
    slow(e, 0.015)
    sleep(0.3)
  end
  pause()
end

---------------------------------------------------------------
-- 8. Exit (good luck)
---------------------------------------------------------------
local function tryExit()
  cls()
  gerald("To leave, you must pass the Gerald Exam.")
  gerald("Question 1 of 1: What is 2 + 2?")
  local fails = 0
  while true do
    col(colors.lime)
    write("> ")
    local a = (read() or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if a == "fish" then
      gerald("CORRECT. You have learned nothing. You may go.")
      return true
    elseif a == "4" or a == "four" then
      fails = fails + 1
      gerald("WRONG. Have you even used my calculator?")
    else
      fails = fails + 1
      gerald("Wrong, and weirdly wrong.")
    end
    if fails == 2 then gerald("Hint: it lives in water.") end
    if fails == 4 then gerald("Hint 2: it rhymes with 'dish'. Starts with F.") end
    if fails >= 6 then
      gerald("...it's fish. The answer is fish. Type fish.")
    end
  end
end

---------------------------------------------------------------
-- easter eggs typed at the menu
---------------------------------------------------------------
local function easterEgg(input)
  local s = input:lower()
  if s:sub(1, 4) == "sudo" then
    gerald("Steve is not in the sudoers file.")
    gerald("This incident will be reported to Notch.")
  elseif s == "rm -rf /" or s == "format c:" then
    gerald("Nice try. I've seen that one before.")
  elseif s == "help" then
    gerald("No.")
  elseif s == "42" then
    gerald("Wrong game. That's Hitchhiker's.")
  elseif s == "hello" or s == "hi" then
    gerald("Hi. You're the first person who's talked")
    gerald("to me in 300 ticks.")
  elseif s == "gerald" then
    geraldMood = "(^///^)"
    gerald("You said my name...")
    geraldMood = "(o_o)"
  elseif s == "fish" then
    gerald("You've been studying. Good.")
  elseif s == "uuddlrlrba" or s == "up up down down left right left right b a" then
    secretUnlocked = true
    sfx("entity.player.levelup")
    gerald("SECRET UNLOCKED. Option 9 has appeared.")
    gerald("Gerald's diary. Please don't read it.")
  elseif s == "creeper" then
    col(colors.lime)
    slow("ssssssssssssssssssss", 0.08)
    sfx("entity.creeper.primed")
    sleep(0.5)
    for i = 1, 4 do
      bg(i % 2 == 0 and colors.white or colors.black)
      term.clear()
      sleep(0.08)
    end
    bg(colors.black)
    cls()
    gerald("...it was a dud. Phew.")
  else
    return false
  end
  pause()
  return true
end

---------------------------------------------------------------
-- menu
---------------------------------------------------------------
local menu = {
  { "Calculator (Certified Wrong)", calculator },
  { "Weather Forecast", weather },
  { "Ask Gerald a Question", askGerald },
  { "Disco Mode (redstone)", disco },
  { "Turtle Helicopter", helicopter },
  { "Play Music", music },
  { "Delete Minecraft", deleteMinecraft },
  { "Exit", nil },
}

local function drawMenu()
  cls()
  col(colors.yellow)
  center(1, "GERALD OS v0.0.0.1")
  col(colors.gray)
  center(2, "the operating system nobody asked for")
  print("\n")
  for i, item in ipairs(menu) do
    col(colors.lightBlue); write(" " .. i .. ". ")
    col(colors.white); print(item[1])
  end
  if secretUnlocked then
    col(colors.purple); write(" 9. ")
    col(colors.white); print("Gerald's Diary (private)")
  end
  print()
  if escapeAttempts > 0 then
    col(colors.red)
    print(" Escape attempts: " .. escapeAttempts .. "  (Gerald is hurt)")
  end
  col(colors.yellow)
  write(" " .. geraldMood .. " ")
  col(colors.white)
  write("Choose wisely: ")
end

local function main()
  boot()
  while true do
    -- sometimes Gerald just... naps
    if math.random(15) == 1 then
      cls()
      center(math.floor(h / 2), "(-_-) zzZ")
      center(math.floor(h / 2) + 1, "Gerald is napping. Please wait.")
      sleep(3)
    end

    drawMenu()
    local input = read() or ""
    local n = tonumber(input)

    if n == 8 then
      if tryExit() then break end
    elseif n == 9 and secretUnlocked then
      diary()
    elseif n and menu[n] and menu[n][2] then
      menu[n][2]()
    elseif not easterEgg(input) then
      cls()
      gerald("'" .. input .. "' is not an option.")
      gerald("I'll pretend you said 3.")
      sleep(1)
      askGerald()
    end
  end
end

local ok, err = pcall(main)
os.pullEvent = realPullEvent
for _, s in ipairs(rs.getSides()) do rs.setOutput(s, false) end
bg(colors.black)
col(colors.white)
term.clear()
term.setCursorPos(1, 1)
if ok then
  print("(o_o) Bye. I'll just be here. In the dark.")
  print("      Running on zero ticks. It's fine.")
else
  print(err)
end