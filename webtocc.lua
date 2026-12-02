-- WEBtoCC client for ComputerCraft / CC: Tweaked
-- Pulls scripts you wrote on the WEBtoCC website straight onto this computer.
--
-- Install (run once in CC):
--   wget https://raw.githubusercontent.com/fleurmcgrgr-cpu/WEBtoCC/main/webtocc.lua webtocc
--
-- Usage:
--   webtocc list            show every script on the website
--   webtocc get <name>      download a script (saved as <name>)
--   webtocc run <name> ...  download + run it right away (extra args are passed on)
--   webtocc sync            download every script
--   webtocc update          update this program

local OWNER  = "fleurmcgrgr-cpu"
local REPO   = "WEBtoCC"
local BRANCH = "main"
local DIR    = "scripts"

-- The GitHub API is used instead of raw.githubusercontent.com because raw files
-- are cached for ~5 minutes, and you want your edits to show up instantly.
local API = ("https://api.github.com/repos/%s/%s/contents/"):format(OWNER, REPO)
local HEADERS_JSON = { ["Accept"] = "application/vnd.github+json", ["User-Agent"] = "WEBtoCC-CC" }
local HEADERS_RAW  = { ["Accept"] = "application/vnd.github.raw",  ["User-Agent"] = "WEBtoCC-CC" }

local function color(c)
  if term.isColour and term.isColour() then term.setTextColour(c) end
end

local function say(c, msg)
  color(c); print(msg); color(colours.white)
end

local function fail(msg)
  say(colours.red, msg)
  error("", 0)
end

if not http then
  fail("HTTP is disabled. Enable it in the CC: Tweaked config (http.enabled = true).")
end

local function fetch(path, headers)
  local url = API .. path .. "?ref=" .. BRANCH
  local res, err, errRes = http.get(url, headers)
  if not res then
    if errRes then
      local code = errRes.getResponseCode()
      errRes.close()
      if code == 404 then return nil, "not found" end
      if code == 403 then return nil, "GitHub rate limit hit (60/hour). Try again soon." end
      return nil, "HTTP " .. code
    end
    return nil, err or "request failed"
  end
  local body = res.readAll()
  res.close()
  return body
end

local function cleanName(name)
  name = name:gsub("%.lua$", "")
  return name
end

local function listScripts()
  local body, err = fetch(DIR, HEADERS_JSON)
  if not body then
    if err == "not found" then return {} end
    fail("Couldn't list scripts: " .. err)
  end
  local data = textutils.unserialiseJSON(body)
  if type(data) ~= "table" then fail("Unexpected reply from GitHub.") end
  local out = {}
  for _, item in ipairs(data) do
    if item.type == "file" and item.name:match("%.lua$") then
      out[#out + 1] = { name = cleanName(item.name), size = item.size }
    end
  end
  table.sort(out, function(a, b) return a.name < b.name end)
  return out
end

local function download(name, quiet)
  name = cleanName(name)
  if not name:match("^[%w_%-]+$") then fail("Names can only use letters, numbers, - and _") end
  local body, err = fetch(DIR .. "/" .. name .. ".lua", HEADERS_RAW)
  if not body then
    if err == "not found" then fail("No script called '" .. name .. "' on the website.") end
    fail("Download failed: " .. err)
  end
  local f = fs.open(name, "w")
  f.write(body)
  f.close()
  if not quiet then say(colours.lime, "Saved '" .. name .. "' (" .. #body .. " bytes)") end
  return name
end

local args = { ... }
local cmd = args[1]

if cmd == "list" or cmd == "ls" then
  local scripts = listScripts()
  if #scripts == 0 then
    say(colours.yellow, "No scripts yet. Make one on the website!")
    return
  end
  say(colours.cyan, "Scripts on WEBtoCC:")
  for _, s in ipairs(scripts) do
    color(colours.white); write("  " .. s.name)
    color(colours.grey); print("  " .. s.size .. "b")
  end
  color(colours.white)

elseif cmd == "get" and args[2] then
  download(args[2])

elseif cmd == "run" and args[2] then
  local name = download(args[2], true)
  say(colours.lime, "Running '" .. name .. "'...")
  shell.run(name, table.unpack(args, 3))

elseif cmd == "sync" then
  local scripts = listScripts()
  for _, s in ipairs(scripts) do download(s.name) end
  say(colours.cyan, "Synced " .. #scripts .. " script(s).")

elseif cmd == "update" then
  local res = http.get("https://raw.githubusercontent.com/" .. OWNER .. "/" .. REPO .. "/" .. BRANCH .. "/webtocc.lua")
  if not res then fail("Update failed.") end
  local code = res.readAll(); res.close()
  local path = shell.getRunningProgram()
  local f = fs.open(path, "w"); f.write(code); f.close()
  say(colours.lime, "Updated " .. path)

elseif cmd == "moo" then
  -- you found it
  say(colours.orange, "        (__)\n        (oo)\n  /------\\/\n / |    ||\n*  /\\---/\\\n   ~~   ~~")
  say(colours.yellow, "\"Have you mooed today?\"")

else
  say(colours.cyan, "WEBtoCC - scripts from the web")
  print("  webtocc list")
  print("  webtocc get <name>")
  print("  webtocc run <name> [args]")
  print("  webtocc sync")
  print("  webtocc update")
end
