-- ใส่ลิงก์เว็บ Saimai Fleet ของคุณในเครื่องหมายคำพูดบรรทัดล่าง เช่น "https://wispy-wind-d3a9.ชื่อบัญชี.workers.dev"
local WEB_URL = "https://wispy-wind-d3a9.cenaa12345678.workers.dev"
;(getgenv and getgenv() or _G).SaimaiWebURL = WEB_URL
local LS = loadstring or load
_G.JustHubCache = _G.JustHubCache or {}

local REQUIRE_KEY = true      -- validate key กับ PandaAuth (กัน bypass)
local ANTI_HOOK   = false     -- ปิด anti-hook (ไม่เตะใคร)
local TEST_MODE   = true      -- ยอมรับแมพที่ยังเป็น Lua ธรรมดา (ตอน migrate)
local SERVICE_ID  = "justhubkey"

-- แต่ละเกม = ชื่อเดียว ใส่ ID ได้หลายตัว (GameId หรือ PlaceId)
-- ใส่สคริปต์ได้ 2 แบบ:  url = ดึงจากลิงก์  |  run = function() วางโค้ดตรงนี้ end
local GAME_LIST = {
    {
        name = "Saimai Town",
        ids  = { "92008398898600", "94073499984480" }, -- แมพฟาร์ม, ล็อบบี้
        run  = function()
------------------ สคริปต์เริ่ม ------------------
-- Saimai Tide รุ่น 02/01-46 ฟาร์มตกปลา 24 ชม. รันไฟล์นี้ไฟล์เดียว
local SRC = [==[


local genv = (getgenv and getgenv()) or _G
genv.SaimaiGen = (genv.SaimaiGen or 0) + 1
local gen = genv.SaimaiGen
local viaHub = type(genv.JustHubSession) == "table"
genv.SaimaiMainAt, genv.SaimaiMainGame = os.clock(), game

local Boot
do
local GUARD = [=[local SELF, HOW = ...
HOW = HOW or "queue"
local g = (getgenv and getgenv()) or _G
local LOBBY, FARM, V = 94073499984480, 92008398898600, 39
local LOADER = "https://raw.githubusercontent.com/oveearn20/Game/main/GameLoader.lua"
local clock = os.clock
local old = g.SaimaiGuard
if type(old) == "table" then
if old.game == game and old.mode == MODE and old.v == V and old.on and clock() - old.beat < 60 then
if HOW == "auto" then old.auto = true end
return old
end
old.on = false
end
local S = { v = V, mode = MODE, game = game, on = true, beat = clock(), last = clock(), born = clock(), how = HOW, auto = HOW == "auto", log = {}, says = "", tries = 0 }
g.SaimaiGuard = S
if type(old) == "table" and old.game == game then
for _, k in ipairs({ "up", "pulse", "main", "onLost", "onTell", "sent" }) do S[k] = old[k] end
for k in pairs(old) do old[k] = nil end
old.on = false
setmetatable(old, { __index = S, __newindex = S })
end
local function svc(name)
local ok, s = pcall(function() return game:GetService(name) end)
return ok and s or nil
end
local function me()
local p = svc("Players")
return p and p.LocalPlayer
end
local function read(name)
local ok, v = pcall(function() return readfile(name) end)
return ok and type(v) == "string" and v or nil
end
local function write(name, v) return (pcall(function() writefile(name, v) end)) end
local function decode(s)
local ok, v = pcall(function() return game:GetService("HttpService"):JSONDecode(s) end)
return ok and type(v) == "table" and v or nil
end
local function encode(t)
local ok, v = pcall(function() return game:GetService("HttpService"):JSONEncode(t) end)
return ok and v or "{}"
end
local function uid()
local p = me()
return p and tostring(p.UserId) or "0"
end
local function short(t, n)
t = tostring(t):gsub("%s+", " ")
local ok, at = pcall(utf8.offset, t, (n or 90) + 1)
return ok and at and t:sub(1, at - 1) .. "…" or t
end
function S.note(t)
S.log[#S.log + 1] = os.date("%d/%m %H:%M:%S ") .. short(t, 200)
S.dirty = true
end
local merged
local function flush()
if not S.dirty then return end
local id = uid()
local file = "Saimai_Rejoin_" .. id .. ".txt"
if merged ~= id then
merged = id
local all = {}
for line in (read(file) or ""):gmatch("[^\n]+") do all[#all + 1] = line end
local lost = id ~= "0" and read("Saimai_Rejoin_0.txt") or ""
if lost ~= "" then
for line in lost:gmatch("[^\n]+") do all[#all + 1] = line end
write("Saimai_Rejoin_0.txt", "")
end
for _, line in ipairs(S.log) do all[#all + 1] = line end
S.log = all
end
while #S.log > 80 do table.remove(S.log, 1) end
S.dirty = false
write(file, table.concat(S.log, "\n"))
end
S.flush = flush
local BOOT = MODE == "hub" and "JustHub_Boot" or "Saimai_Boot"
local queue = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
function S.arm(again)
if S.armed and not again then return true end
local code
if read(BOOT .. ".lua") == SELF or read(BOOT .. "2.lua") == SELF then
code = [[
task.spawn(function()
	for _ = 1, 60 do
		for _, n in ipairs({ "@.lua", "@2.lua" }) do
			local ok, s = pcall(readfile, n)
			local f = ok and type(s) == "string" and s:sub(-5) == "--END" and loadstring(s)
			if f then return f(s, "queue") end
		end
		task.wait(1)
	end
end)]]
code = code:gsub("@", BOOT)
else code = ("do local s = %q\ntask.spawn(function() loadstring(s)(s, \"queue\") end) end"):format(SELF) end
S.armed = queue ~= nil and pcall(queue, code)
return S.armed
end
S.arm()
local function linked()
local ok, r = pcall(function()
local n = game:GetService("NetworkClient")
return n:FindFirstChildOfClass("ClientReplicator") or n:FindFirstChild("ClientReplicator")
end)
if not ok then return nil end
if r then S.met = true return true end
if S.met then return false end
return nil
end
local function box()
local found, text = nil, ""
pcall(function()
local gui = game:GetService("CoreGui"):FindFirstChild("RobloxPromptGui")
local over = gui:FindFirstChild("promptOverlay") or gui
for _, b in ipairs(over:GetChildren()) do
if b.Name == "ErrorPrompt" and b.Visible then found = b end
end
for _, d in ipairs(found and found:GetDescendants() or {}) do
if d:IsA("TextLabel") and not d:FindFirstAncestorWhichIsA("GuiButton") then text = text .. d.Text .. " " end
end
end)
return found and text or nil
end
local function fault()
local text, code = box(), nil
pcall(function() code = tonumber(game:GetService("GuiService"):GetErrorCode().Value) end)
if code == 0 then code = nil end
if text then return text, tonumber(text:match("(%d+)%s*%)")) or code, true end
if not code then return nil end
pcall(function() text = game:GetService("GuiService"):GetErrorMessage() end)
return tostring(text or ""), code, false
end
function S.clear() pcall(function() game:GetService("GuiService"):ClearError() end) end
S.linked, S.fault = linked, fault
local http = (syn and syn.request) or http_request or request
local function answers(f)
local ok, r = pcall(f)
if not ok then return tostring(r):find("HTTP %d%d%d") ~= nil end
if type(r) == "table" then return r.StatusCode == nil or (tonumber(r.StatusCode) or 0) >= 100 end
return type(r) == "string" and #r > 0
end
function S.online()
local yes, left = false, 0
local function go(f)
left = left + 1
task.spawn(function()
if answers(f) then yes = true end
left = left - 1
end)
end
if http then go(function() return http({ Url = "https://www.gstatic.com/generate_204", Method = "GET" }) end) end
go(function() return game:HttpGet("https://www.cloudflare.com/cdn-cgi/trace") end)
go(function() return game:HttpGet("https://www.roblox.com/robots.txt") end)
go(function() return game:GetService("MarketplaceService"):GetProductInfo(math.random(1000000, 900000000)) end)
local t = clock()
while not yes and left > 0 and clock() - t < 8 do task.wait(0.2) end
if yes and not S.netOK then
S.netOK = true
write("Saimai_NetOK.txt", "1")
end
return yes
end
local function banner(t)
if not t then
if S.bar then pcall(function() S.bar.Parent:Destroy() end) end
S.bar = nil
return
end
if not (S.bar and S.bar.Parent and S.bar.Parent.Parent) then
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "SaimaiRejoin", false, true, 2147483647
pcall(function() gui.OnTopOfCoreBlur = true end)
local l = Instance.new("TextLabel")
l.AnchorPoint, l.Position, l.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 8), UDim2.fromOffset(340, 36)
l.BackgroundColor3, l.BackgroundTransparency, l.BorderSizePixel = Color3.fromRGB(14, 20, 38), 0.05, 0
l.TextColor3, l.TextSize, l.Font, l.TextWrapped = Color3.fromRGB(241, 245, 255), 13, Enum.Font.GothamBold, true
local r = Instance.new("UICorner")
r.CornerRadius, r.Parent = UDim.new(0, 12), l
l.Parent = gui
if not pcall(function() gui.Parent = game:GetService("CoreGui") end) then
if not pcall(function() gui.Parent = gethui() end) then gui.Parent = me():FindFirstChild("PlayerGui") end
end
S.bar = l
end
S.bar.Text = t
end
local function tell(t)
S.says = t
pcall(banner, t)
local plain = t:gsub(" · อีก %d+ วิลองใหม่", "")
local key = plain:gsub("%d+ วิ", "")
if key ~= S.told and S.onTell then task.spawn(pcall, S.onTell, plain) end
S.told = key
end
local function rest(code, text)
local file, list, now = "Saimai_Kicks_" .. uid() .. ".json", {}, os.time()
for _, t in ipairs(decode(read(file) or "") or {}) do
if tonumber(t) and now >= t and now - t < 600 then list[#list + 1] = t end
end
list[#list + 1] = now
write(file, encode(list))
local low = tostring(text):lower()
if low:find("banned", 1, true) or low:find("ถูกแบน", 1, true) or low:find("โดนแบน", 1, true) then return 300, "เกมขึ้นว่าโดนแบน" end
if #list <= 5 then return 0 end
local twin = code == 264 or code == 273 or code == 276
return #list > 10 and 90 or 30, twin and "ไอดีนี้เปิดอยู่ที่เครื่องอื่นด้วย" or "หลุดถี่ " .. #list .. " ครั้งใน 10 นาที"
end
local function launch(n, stay)
pcall(function() (setthreadidentity or setidentity or set_thread_identity or syn.set_thread_identity)(8) end)
S.refused = nil
local function open() game:GetService("ExperienceService"):LaunchExperience({ placeId = LOBBY }) end
local function warp()
if not stay then S.clear() end
game:GetService("TeleportService"):Teleport(LOBBY, me())
end
local a, b = { open, "เปิดเกมใหม่" }, { warp, "วาปเข้าล็อบบี้" }
if game.PlaceId == LOBBY and n % 2 == 1 or game.PlaceId ~= LOBBY and (stay and n % 2 == 0 or not stay and n % 4 == 0) then a, b = b, a end
for _, way in ipairs({ a, b }) do
local ok, err = pcall(way[1])
if ok then return way[2] end
S.note("สั่ง" .. way[2] .. "ไม่ได้: " .. short(err))
end
return "สั่งไม่ได้เลย"
end
pcall(function()
game:GetService("TeleportService").TeleportInitFailed:Connect(function(who, result, msg)
if who == nil or who == me() then S.refused = tostring(result) .. " " .. tostring(msg) end
end)
end)
local function alive() -- ถามเซิร์ฟเกมตรง ๆ: true = ตอบ (ยังไม่หลุดแน่นอน), false = ไม่ตอบ, nil = ยังถามไม่ได้
if not S.probe then return nil end
local ok, v = pcall(S.probe)
if ok then return v end
return nil
end
local function still() -- เข้าใจผิดว่าหลุด: ยังอยู่ในเกม ไม่ต้องเข้าใหม่
if not S.guess or S.soft or S.tries == 0 and S.code and S.code >= 256 then return false end
if alive() ~= true and not (S.code and S.code < 256 and linked() == true) then return false end
S.leaving, S.guess = false, nil
S.clear()
S.note("เช็กแล้วยังอยู่ในเกม ไม่ได้หลุด เลิกเข้าใหม่")
banner(nil)
return true
end
local function round()
if still() then return end
local from, down = clock(), false
while S.on and S.leaving and not S.online() do
if not down then S.note("เน็ตหลุด รอเน็ต") end
down = true
tell("เน็ตหลุด รอเน็ตกลับมาแล้วจะเข้าเกมเอง")
if not (S.netOK or read("Saimai_NetOK.txt") == "1") and clock() - from > 45 then break end
task.wait(3)
end
if down then
S.note(("เน็ตกลับมาแล้ว หายไป %d วิ"):format(clock() - from))
task.wait(2)
end
while S.on and S.leaving and clock() - (S.sent or -99) < 25 do task.wait(0.5) end
if not (S.on and S.leaving) then return end
S.tries = S.tries + 1
local stay = S.soft and linked() ~= false
if stay and S.tries > 3 then
S.leaving, S.soft = false, false
S.note("ย้ายไม่สำเร็จ อยู่ห้องเดิมต่อ")
return banner(nil)
end
if game.PlaceId == 0 and S.tries > 8 then
S.on, S.leaving = false, false
return banner(nil)
end
write("Saimai_Going.txt", os.time() .. " " .. (S.loads or 0))
S.arm(true)
S.note("ครั้งที่ " .. S.tries .. " กำลังสั่ง")
flush()
S.sent = clock()
local how = launch(S.tries, stay)
S.note("สั่งแล้ว: " .. how)
flush()
for left = math.min(30 + S.tries * 5, 60), 1, -1 do
if not (S.on and S.leaving) then return end
if S.refused then
S.note("วาปไม่ผ่าน: " .. S.refused)
S.refused, S.sent = nil, nil
S.clear()
return task.wait(1)
end
tell(("%s เข้าใหม่เอง ครั้งที่ %d · อีก %d วิลองใหม่"):format(S.soft and "กำลังย้ายห้อง" or "หลุดจากเกม" .. (S.code and " (" .. S.code .. ")" or ""), S.tries, left))
task.wait(1)
end
end
function S.leave(text, code, soft, guess)
if not S.on then return end
if S.leaving then
if S.soft and not soft then
S.soft, S.text, S.code, S.guess = false, text, code, guess
S.note("หลุด: " .. text)
if S.onLost then task.spawn(pcall, S.onLost, text, code) end
end
return
end
S.leaving, S.soft, S.text, S.code, S.tries, S.guess = true, soft == true, text, code, 0, guess
S.note((soft and "ย้ายห้อง: " or "หลุด: ") .. text .. (code and not text:find(tostring(code), 1, true) and " (" .. code .. ")" or ""))
if not soft and S.onLost then task.spawn(pcall, S.onLost, text, code) end
task.spawn(function()
local hold, why = 0, nil
if not soft then
local ok, a, b = pcall(rest, code, text)
if ok then hold, why = a, b end
end
for left = hold, 1, -1 do
if not (S.on and S.leaving) then return end
tell(("%s เข้าใหม่เองใน %d วิ"):format(why or "พัก", left))
task.wait(1)
end
while S.on and S.leaving do
local ok, err = pcall(round)
if not ok then S.note("พลาด: " .. tostring(err)) end
task.wait(0.5)
end
end)
end
local going, loads = (read("Saimai_Going.txt") or ""):match("^(%d+) (%d+)")
going, S.loads = tonumber(going) or 0, 0
if os.time() - going < 900 then S.loads = tonumber(loads) or 0 end
local function stage()
local p = me()
if S.up or p and p:FindFirstChild("PlayerGui") and game:IsLoaded() then return 4 end
return p and p:FindFirstChild("PlayerGui") and 3 or p and 2 or game.PlaceId ~= 0 and 1 or 0
end
local seen, since
local function look()
local now = clock()
if now - S.last > 10 then
local gap = now - S.last
S.born, S.cut = S.born + gap, nil
if S.pulse and S.pulse < now then S.pulse = now end
if S.jump then S.jump = S.jump + gap end
end
S.last = now
if S.leaving then return end
local text, code, shown = fault()
local key = text and text .. "|" .. tostring(code)
if text and not (key == S.okKey and now < S.okTill) then
if key ~= seen then
seen, since = key, now
return
end
if now - since < 0.8 then return end
local link = linked()
if code and code >= 768 and code <= 775 and link ~= false then
S.jump, seen = nil, nil
if now - (S.skipAt or -99) > 30 then
S.skipAt, S.skips = now, 0
S.note("ย้ายแมพไม่ผ่าน (" .. code .. ") ตัวยังอยู่")
end
S.skips = S.skips + 1
if link == nil and S.skips > 5 then return S.leave(text, code, false, true) end
return S.clear()
end
-- รหัสหลุดจริงของ Roblox เริ่มที่ 256 และมีกล่องขึ้น นอกนั้นต้องเช็กก่อนว่าหลุดจริง
local weak = code ~= nil and code < 256
if weak or link ~= true or shown and code or now - since > 6 then
if weak and link == true or not (shown and code and not weak) and alive() == true then
if S.okKey ~= key then S.note(("เกมแจ้ง%s แต่ยังต่อเซิร์ฟอยู่ ไม่ย้าย: %s"):format(code and "รหัส " .. code or "ข้อความ", text)) end
S.okKey, S.okTill, seen = key, clock() + 60, nil
if shown then S.clear() end
return
end
return S.leave(text, code, false, true)
end
return
end
seen = nil
if linked() == false then
S.cut = S.cut or now
if now - S.cut > (S.jump and now - S.jump < 120 and 100 or 20) then
if alive() == true then S.cut = clock() return end
return S.leave("ขาดจากเซิร์ฟเงียบ ๆ ไม่มีกล่องขึ้น", nil, false, true)
end
return
end
S.cut = nil
if S.loaded then return end
if game.PlaceId == 0 then
if os.time() - going < 300 and now - S.born > 40 then return S.leave("เปิดเกมแล้วไม่เข้า") end
if now - S.born > 600 then S.on = false end
return
end
local at = stage()
if at ~= S.stage then S.stage, S.born = at, now end
if at == 4 then
S.loaded, S.loads = true, 0
if read("Saimai_NetOK.txt") ~= "1" then task.spawn(S.online) end
elseif now - S.born > 150 + math.min(S.loads, 2) * 75 then
S.loads = S.loads + 1
return S.leave(("โหลดเกมค้างขั้นที่ %d นาน %d วิ"):format(at, now - S.born))
end
end
task.spawn(function()
while S.on do
local ok, err = pcall(look)
if not ok and S.err ~= tostring(err) then
S.err = tostring(err)
S.note("ตัวเฝ้าสะดุด: " .. S.err)
end
S.beat = clock()
pcall(flush)
task.wait(0.5)
end
banner(nil)
end)
function S.quit(why)
S.note("เลิกเฝ้า: " .. tostring(why))
pcall(flush)
S.on, S.leaving = false, false
end
local function started() return g.SaimaiMainGame == game and clock() - (g.SaimaiMainAt or -999) < 180 end
local function open(name)
local s = read(name)
if not s or #s < 1000 or s:find("SaimaiMainAt", 1, true) and not s:find("--END%s*$") then return nil end
return (loadstring(s))
end
local RUN = {}
function RUN.own()
local fn = open("Saimai_Main.lua") or open("Saimai_Main2.lua")
if not fn then return false, "อ่านไฟล์สคริปต์ไม่ได้" end
g.SaimaiBoot, g.SaimaiMainAt, g.SaimaiMainGame = tostring(game.JobId), clock(), game
task.spawn(function()
local ok, err = pcall(fn)
if not ok then S.crash = short(err, 150) end
end)
return true
end
function RUN.hub()
local saved = decode(read("JustHub_SavedKey.json") or "")
if not (saved and saved.key) then return false, "ไม่มีคีย์ที่จำไว้", true end
local expiry = tonumber(saved.expiry) or 0
local ok, src = pcall(function() return game:HttpGet(LOADER .. "?t=" .. os.time()) end)
local fn = ok and type(src) == "string" and #src > 5000 and loadstring(src) or nil
if fn then write("JustHub_Loader.lua", src) else fn = open("JustHub_Loader.lua") end
if not fn then return false, "โหลดจาก GitHub ไม่ได้" end
g.JustHubSession = { key = saved.key, t = os.time() }
_G.JustHubExpiry = expiry
g.SaimaiBoot = tostring(game.JobId)
local done, why = fn()
if done == true then return true end
if why == "UNSUPPORTED" then S.on = false end
return false, "ตัวโหลดไม่ผ่าน " .. tostring(why), why == "INVALID_KEY" and expiry > 0 and expiry < os.time()
end
task.spawn(function()
while S.on and game.PlaceId == 0 do task.wait(0.3) end
local id, file = game.PlaceId, "Saimai_GameId.txt"
if id == LOBBY or id == FARM then
if game.GameId ~= 0 and read(file) ~= tostring(game.GameId) then write(file, tostring(game.GameId)) end
elseif HOW ~= "main" then
local ours, t = false, clock()
while S.on and read(file) == tostring(game.GameId) and not ours and clock() - t < 60 do
pcall(function() ours = game:GetService("ReplicatedStorage"):FindFirstChild("RPSet2") ~= nil or me().PlayerGui:FindFirstChild("SaimaiRoomBrowser") ~= nil end)
task.wait(1)
end
if not ours then
S.on = false
return
end
end
S.note(("เข้าเกม %s เปิดจาก %s"):format(id == LOBBY and "ล็อบบี้" or id == FARM and "แมพฟาร์ม" or tostring(id), HOW == "auto" and "Autoexecute" or HOW == "queue" and "คิวของตัวรัน" or "กดรันเอง"))
pcall(function()
while S.on and not me() do task.wait(0.2) end
me().OnTeleport:Connect(function(state) S.jump = not tostring(state):find("Failed", 1, true) and clock() or nil end)
end)
while S.on and not me():FindFirstChild("PlayerGui") do task.wait(0.2) end
local runs = 0
while S.on do
local now = clock()
if S.leaving then
elseif S.up then
runs = 0
if now - S.pulse > 120 then
S.note("สคริปต์เงียบไปเกิน 2 นาที เปิดใหม่")
S.up, g.SaimaiMainAt = nil, nil
end
elseif S.crash or not started() then
if S.crash then S.note("สคริปต์พัง: " .. S.crash) elseif runs > 0 then S.note("สคริปต์ยังไม่ขึ้น เปิดใหม่") end
S.crash, runs = nil, runs + 1
if runs == 6 and os.time() - (tonumber(read("Saimai_Reopen.txt")) or 0) > 900 then
write("Saimai_Reopen.txt", tostring(os.time()))
S.leave("เปิดสคริปต์ 5 รอบไม่ขึ้น")
else
S.main = nil
local ok, good, why, over = pcall(RUN[MODE])
if not ok then good, why = false, good end
if good then
task.wait(4)
if not S.main and not S.crash then S.up, S.pulse = clock(), math.huge end
end
if not good then
S.note("เปิดสคริปต์ไม่ได้: " .. tostring(why))
if over then
tell(tostring(why) .. " เปิดหน้าใส่คีย์ใหม่")
task.wait(12)
return S.quit(why)
end
g.SaimaiMainAt = nil
task.wait(math.min(3 * runs, 30))
end
end
end
task.wait(1)
end
end)
return S
]=]
local src = ('local MODE = "%s"\n'):format(viaHub and "hub" or "own") .. GUARD .. "\n--END"

local name = viaHub and "JustHub" or "Saimai"
local AUTO = [[
-- ย้ายไฟล์นี้ไปไว้ในโฟลเดอร์ Autoexecute ของตัวรัน ครั้งเดียวพอ เข้าเกมเมื่อไหร่สคริปต์เปิดเอง
for _ = 1, 40 do
	for _, n in ipairs({ "@_Boot.lua", "@_Boot2.lua" }) do
		local ok, s = pcall(readfile, n)
		local fn = ok and type(s) == "string" and s:sub(-5) == "--END" and loadstring(s)
		if fn then return fn(s, "auto") end
	end
	task.wait(0.5)
end]]
for _, it in ipairs({ { "_Boot.lua", src }, { "_Boot2.lua", src }, { "_AutoExec.lua", (AUTO:gsub("@", name)) } }) do
local file, text = name .. it[1], it[2]
pcall(function()
local same, now = pcall(readfile, file)
if not (same and now == text) then writefile(file, text) end
end)
end
local ok, b = pcall(function() return loadstring(src)(src, "main") end)
Boot = ok and type(b) == "table" and b or { log = {}, says = "", how = "main", arm = function() return false end, leave = function() end, clear = function() end, quit = function() end }
Boot.up, Boot.main = nil, true
Boot.file = name
end
do
local t = os.clock()
while not game:IsLoaded() and os.clock() - t < 60 do task.wait(0.2) end
end
local Players = game:GetService("Players")
while not Players.LocalPlayer do task.wait(0.1) end
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local PC = { on = not UIS.TouchEnabled }

function PC.hit(x, y)
local ok, found = pcall(function()
local top = game:GetService("GuiService"):GetGuiInset()
local list = game:GetService("Players").LocalPlayer.PlayerGui:GetGuiObjectsAtPosition(x - top.X, y - top.Y)
for _, o in ipairs(list) do
if o:IsA("TextLabel") and o.Text == "BACK HOSPITAL" then return true end
local p = o
while p and p:IsA("GuiObject") do
if p:IsA("GuiButton") or p.Active then return true end
p = p.Parent
end
end
return false
end)
return not ok or found == true
end
function PC.mouse(input, x, y, down)
if PC.on then
if down then
PC.held = PC.hit(x, y)
if not PC.held then return end
elseif not PC.held then return
else PC.held = false end
end
input:SendMouseButtonEvent(x, y, 0, down, game, 0)
end
function PC.touch(input, id, state, x, y)
if not PC.on then input:SendTouchEvent(id, state, x, y)
elseif state == 0 or state == 2 then PC.mouse(input, x, y, state == 0) end
end
local PathfindingService = game:GetService("PathfindingService")
local HttpService = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer
lp:WaitForChild("PlayerGui")


task.spawn(function()
local solverFn = function()



local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")
local G = (getgenv and getgenv()) or _G
if G.__FCS_STOP then pcall(G.__FCS_STOP) end
local conns, alive = {}, true
local errLog = {}
local function noteErr(err)
G.__FCS_ERR = tostring(err)
errLog[#errLog + 1] = string.format("%.1f %s", os.clock(), tostring(err):sub(1, 160))
if #errLog > 6 then table.remove(errLog, 1) end
end

local function C(sig, f)
local c = sig:Connect(function(...)
local ok, err = pcall(f, ...)
if not ok then noteErr(err) end
end)
conns[#conns + 1] = c
return c
end

local function spawnSafe(f, ...)
local args = table.pack(...)
return task.spawn(function()
local ok, err = pcall(f, table.unpack(args, 1, args.n))
if not ok then noteErr(err) end
end)
end
G.__FCS_STOP = function()
alive = false
G.__FCS_ACTIVE_UNTIL = 0
for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
end
if G.FishCheckAuto == nil then G.FishCheckAuto = true end
if G.__FCS_NEED_HUMAN == nil then G.__FCS_NEED_HUMAN = false end -- true = เกมค้างรอคนกดเลขจริง ๆ (AUTO ช่วยไม่ได้แล้ว)
G.__FCS_BEAT = os.clock(); G.__FCS_DEAD = false; G.__FCS_READY = false
local RPSet2 = RS:WaitForChild("RPSet2")
local push = RPSet2:WaitForChild("Push")
local Request = RPSet2:WaitForChild("Request")

local LAST_TRY_AUTO = true
local UNSURE_TRY = true
local MARGIN_MIN = 8
local MISMATCH_MAX = 26
local EMERGENCY = 2.5
local FILE = "FishCheckLog.txt"





local FONT = {
[0] = {"01110","10001","10011","10101","11001","10001","01110"},
[1] = {"00100","01100","00100","00100","00100","00100","01110"},
[2] = {"01110","10001","00001","00010","00100","01000","11111"},
[3] = {"11110","00001","00001","01110","00001","00001","11110"},
[4] = {"00010","00110","01010","10010","11111","00010","00010"},
[5] = {"11111","10000","11110","00001","00001","10001","01110"},
[6] = {"00110","01000","10000","11110","10001","10001","01110"},
[7] = {"11111","00001","00010","00100","01000","01000","01000"},
[8] = {"01110","10001","10001","01110","10001","10001","01110"},
[9] = {"01110","10001","10001","01111","00001","00010","01100"},
}
local band, bor, lshift, rshift = bit32.band, bit32.bor, bit32.lshift, bit32.rshift

local POP = {}
for i = 0, 4095 do
local n, v = 0, i
while v > 0 do n = n + v % 2; v = math.floor(v / 2) end
POP[i] = n
end
local function pop(v) return POP[band(v, 4095)] + POP[band(rshift(v, 12), 4095)] + POP[rshift(v, 24)] end


local SLANT_MAX = 0.40
local PAD = 4
local TEMPL = {}
do
local seen = {}
for d = 0, 9 do
for ai = -32, 32 do
local a = ai * SLANT_MAX / 32
for phase = 0, 3 do
local rows, rc, count, minX, maxX = {}, {}, 0, 99, -99
for r = 0, 13 do
local sh = math.floor(a * (r - 6.5) + phase / 4)
local line = FONT[d][math.floor(r / 2) + 1]
local mask, rcount = 0, 0
for c = 0, 9 do
if line:sub(math.floor(c / 2) + 1, math.floor(c / 2) + 1) == "1" then

local x = c - sh
mask = bor(mask, lshift(1, x + PAD))
count = count + 1
rcount = rcount + 1
if x < minX then minX = x end
if x > maxX then maxX = x end
end
end
rows[r + 1] = mask
rc[r + 1] = rcount
end
local key = d .. ":" .. table.concat(rows, ",")
if not seen[key] then
local suf = {[15] = 0}
for r = 14, 1, -1 do suf[r] = suf[r + 1] + rc[r] end
local t = {d = d, a = a, rows = rows, n = count, mid = (minX + maxX + 1) / 2, suf = suf}
seen[key] = t
TEMPL[#TEMPL + 1] = t
end

if ai % 4 == 0 and phase % 2 == 0 then seen[key].coarse = true end
end
end
end
end

local function toImage(rows)
local H, W = #rows, #rows[1]
local g = {}
for y = 1, H do
g[y] = {}
for x = 1, W do g[y][x] = (rows[y]:sub(x, x) == "1") and 1 or 0 end
end
return g, H, W
end


local function findLine(g, H, W)
local odd = {}
for y = 1, H do
odd[y] = {}
for x = 1, W do
local v = g[y][x]
local up = y > 1 and g[y - 1][x] or g[y + 1][x]
local dn = y < H and g[y + 1][x] or g[y - 1][x]
odd[y][x] = (v ~= up and v ~= dn) and 1 or 0
end
end
local best, b0, b1 = -1, 0, 0
for y0 = 0, H - 1 do
for y1 = 0, H - 1 do
local s, step = 0, (y1 - y0) / (W - 1)
for x = 1, W do
s = s + odd[math.floor(y0 + step * (x - 1) + 0.5) + 1][x]
end
if s > best then best, b0, b1 = s, y0, y1 end
end
end
return best, b0, b1
end

local function cleanImage(rows)
local g, H, W = toImage(rows)
local lines = 0
for _ = 1, 2 do
local score, y0, y1 = findLine(g, H, W)
if score < W * 0.6 then break end
lines = lines + 1
local step = (y1 - y0) / (W - 1)
for x = 1, W do
local y = math.floor(y0 + step * (x - 1) + 0.5) + 1
g[y][x] = 1 - g[y][x]
end
end

local o = {}
for y = 1, H do
o[y] = {}
for x = 1, W do
local u = (y > 1) and g[y - 1][x] or 0
local d = (y < H) and g[y + 1][x] or 0
local l = (x > 1) and g[y][x - 1] or 0
local r = (x < W) and g[y][x + 1] or 0
local n = u + d + l + r
if n == 0 then o[y][x] = 0 elseif n == 4 then o[y][x] = 1 else o[y][x] = g[y][x] end
end
end
return o, H, W, lines
end




local FAST_MARGIN, FAST_FIT = 10, 20
local function solveSlot(img, H, W, s, yieldFn, fast)
local slotW = W / 3
local lo = math.floor(s * slotW)
local left, width = lo - 6, math.floor(slotW) + 12
local sw = math.floor(slotW)
local mask, ink = {}, 0
local colc, rowc = {}, {}
for i = 0, sw - 1 do colc[i] = 0 end
for y = 1, H do
local m, rcn = 0, 0
for i = 0, width - 1 do
local x = left + i + 1
if x >= 1 and x <= W and img[y][x] == 1 then
m = bor(m, lshift(1, i))
if i >= 6 and i <= sw + 5 then colc[i - 6] = colc[i - 6] + 1; rcn = rcn + 1 end
end
end
mask[y] = m
rowc[y] = rcn
ink = ink + rcn
end

local xs, ys = nil, nil
if fast then
local cxl, cxr
for i = 0, sw - 1 do
if colc[i] >= 2 then cxl = cxl or i; cxr = i end
end
local ymin, ymax
for y = 1, H do
if rowc[y] >= 2 then ymin = ymin or y; ymax = y end
end
if cxl and cxr and ymin and cxr - cxl >= 5 and ymax - ymin >= 11 and ymax - ymin <= 15 then
xs = (cxl + cxr + 1) / 2
ys = {}
local seen = {}
for _, y0 in ipairs({ymin - 2, ymin - 1, ymin, ymax - 14, ymax - 13, ymax - 12}) do

if y0 >= 0 and y0 <= H - 14 and not seen[y0] then seen[y0] = true; ys[#ys + 1] = y0 end
end
if #ys == 0 then xs, ys = nil, nil end
end
end
local best, at = {}, {}
for d = 0, 9 do best[d] = -1000 end
local function scan(t, xa, xb, y0a, y0b, yl)
local tr, suf, n, d = t.rows, t.suf, t.n, t.d
local bd = best[d]
for x = xa, xb do
local shift = x + 6 - PAD
local left_ = shift >= 0
local nshift = -shift
local function yloop(y0)
local ov = 0
for r = 1, 14 do
local tm = left_ and lshift(tr[r], shift) or rshift(tr[r], nshift)
ov = ov + pop(band(mask[y0 + r], tm))
if 2 * (ov + suf[r + 1]) - n <= bd then return end
end
local score = 2 * ov - n
if score > bd then bd = score; best[d] = score; at[d] = {x = x, y = y0, a = t.a} end
end
if yl then
for k = 1, #yl do yloop(yl[k]) end
else
for y0 = y0a, y0b do yloop(y0) end
end
end
end
local function range(t) return math.ceil(3 - t.mid), math.floor(slotW - 3 - t.mid) end

local count = 0
for _, t in ipairs(TEMPL) do
if t.coarse then
local x0, x1 = range(t)
if xs then
local c0 = math.floor(xs - t.mid + 0.5)
x0, x1 = math.max(x0, c0 - 3), math.min(x1, c0 + 3)
end
if x0 <= x1 then scan(t, x0, x1, 0, H - 14, ys) end
count = count + 1
if yieldFn and count % 25 == 0 then yieldFn() end
end
end
local order = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9}
for d = 0, 9 do
if not at[d] then return nil end
end
table.sort(order, function(p, q) return best[p] > best[q] end)

for k = 1, 5 do
local d = order[k]
local c = at[d]
local cx, cy, ca = c.x, c.y, c.a
for _, t in ipairs(TEMPL) do
if t.d == d and math.abs(t.a - ca) <= 0.11 then
local x0, x1 = range(t)
scan(t, math.max(x0, cx - 3), math.min(x1, cx + 3), math.max(0, cy - 1), math.min(H - 14, cy + 1), nil)
end
end
if yieldFn then yieldFn() end
end
local d1, v1, d2, v2 = 0, -1000, 0, -1000
for d = 0, 9 do
if best[d] > v1 then v2 = v1; d2 = d1; v1 = best[d]; d1 = d
elseif best[d] > v2 then v2 = best[d]; d2 = d end
end
return tostring(d1), v1 - v2, ink - v1, tostring(d2)
end

local function solveRows(rows, yieldFn, hurry)
if #rows < 14 or #rows[1] < 36 then return nil end

local fm, ff = FAST_MARGIN, FAST_FIT
if hurry then fm, ff = 8, 26 end
local img, H, W = cleanImage(rows)
local digits, margins, fits, alts = {}, {}, {}, {}
for s = 0, 2 do
local d, mg, ft, al = solveSlot(img, H, W, s, yieldFn, true)
if not d or mg < fm or ft > ff then
d, mg, ft, al = solveSlot(img, H, W, s, yieldFn, false)
end
digits[s + 1], margins[s + 1], fits[s + 1], alts[s + 1] = d, mg, ft, al
end
return table.concat(digits), margins, fits, alts
end



local log = {}
local stats = {n = 0, whole = 0, digitOK = 0, digitAll = 0, cN = 0, cOK = 0, aOK = 0, aBad = 0, skip = 0}
local note = "รอเจอเช็คปลา"

local function shortStr(v, depth)
depth = depth or 0
if type(v) == "table" then
if depth >= 2 then return "{...}" end
local t, n = {}, 0
for k, x in pairs(v) do
n = n + 1
if n > 8 then t[#t + 1] = "..." break end
if k ~= "rows" then t[#t + 1] = tostring(k) .. "=" .. shortStr(x, depth + 1) else t[#t + 1] = "rows=<..>" end
end
return "{" .. table.concat(t, ", ") .. "}"
end
return tostring(v)
end

local function findCheck(v, depth)
depth = depth or 0
if type(v) ~= "table" or depth > 3 then return nil end
if type(v.rows) == "table" then return v end
for _, x in pairs(v) do
local r = findCheck(x, depth + 1)
if r then return r end
end
end

local function refresh(msg)
if msg then note = msg end
if G.__FCS_TRACE then print(string.format("[%.2f] %s", os.clock(), tostring(msg))) end
end
G.FishCheckCopy = function()
if setclipboard and #log > 0 then setclipboard(table.concat(log, "\n")) return true end
return false
end

local function pushLog(text)
log[#log + 1] = text
if #log > 40 then table.remove(log, 1) end
if writefile then pcall(writefile, FILE, table.concat(log, "\n")) end
end



local dt = 1 / 30
local function measureDt(n)
n = n or 4
local t0 = os.clock()
for _ = 1, n do task.wait() end
local d = (os.clock() - t0) / n
if d > 0.002 and d < 3 then dt = dt * 0.4 + d * 0.6 end
end
local function poll() return math.max(0.05, dt) end

local ENV = "?"
pcall(function()
local ex = identifyexecutor and tostring((identifyexecutor())) or "?"
ENV = string.format("ตัวรัน=%s getconnections=%s firesignal=%s", ex, tostring(getconnections ~= nil), tostring(firesignal ~= nil))
end)


local cur = nil
local seq = 0
local goodMethod = nil
local goodIdx = 1
local badCombo = {}
local modProbed = false

local function rowsOf(ch)
local rows = {}
for i = 1, 22 do
local s = ch.rows and (ch.rows[i] or ch.rows[tostring(i)])
rows[i] = tostring(s or "")
end
return rows
end

local function confident(m, f)
if not m or not f then return false end
for i = 1, 3 do if m[i] < MARGIN_MIN or f[i] > MISMATCH_MAX then return false end end
return true
end


local function timeLeft(c) return (c.dl or (os.clock() + 15)) - os.clock() end


local function pace(c, base)
if c.depth then base = base * 0.4 end
local need = 3 * (0.8 + 5 * dt) + 1.5
local slack = timeLeft(c) - need
if slack <= 1 then return 0 end
return math.min(base, slack * 0.25)
end

local function summary(c, result)
local t = {string.format("=== รอบ %d pred=%s margins=%d/%d/%d human=%s auto=%s ผล=%s",
c.id, c.pred or "-", c.m and c.m[1] or -1, c.m and c.m[2] or -1, c.m and c.m[3] or -1,
tostring(c.human or "-"), tostring(c.autoPressed and goodMethod or 0), result)}
if c.autoRes then t[#t + 1] = "  verify -> " .. c.autoRes end
t[#t + 1] = string.format("  เครื่อง: %s เฟรม=%.0ffps อ่านภาพใช้ %.1f วิ เวลาที่เหลือตอนจบ %.1f วิ ที่มา=%s%s",
ENV, 1 / math.max(dt, 0.001), c.solveT or 0, timeLeft(c), c.src or "?", c.depth and (" ลองใหม่ครั้งที่ " .. c.depth) or "")
if c.guiInfo then t[#t + 1] = "  จอ: " .. c.guiInfo end
if c.verifyRet then t[#t + 1] = "  เกมตอบกลับ: " .. c.verifyRet end
if c.autoErr then t[#t + 1] = "  AUTO ติดขัด: " .. c.autoErr end
if #errLog > 0 then t[#t + 1] = "  ข้อผิดพลาดในระบบ: " .. table.concat(errLog, " | ") end
for _, l in ipairs(c.pressLog or {}) do t[#t + 1] = l end
t[#t + 1] = "  ช่องกรอกขึ้นทั้งหมด: " .. table.concat(c.typed or {}, ",")
if c.guiDump then t[#t + 1] = c.guiDump end
for r = 1, 22 do t[#t + 1] = string.format("R%02d %s", r, c.rows[r]) end
pushLog(table.concat(t, "\n"))
end

local lastClose = -100
local function closeRound(success)
local c = cur
if not c then return end
cur = nil
lastClose = os.clock()
c.closed = true
G.__FCS_ACTIVE_UNTIL = 0
G.__FCS_NEED_HUMAN = false
for _, cn in ipairs(c.conns) do pcall(function() cn:Disconnect() end) end
if not success then summary(c, "ไม่จบ"); stats.skip = stats.skip + 1; refresh("รอบนี้ไม่จบ ข้าม") return end
if c.autoPressed and not c.autoErr then
if c.wrongSeen then
stats.aBad = stats.aBad + 1
summary(c, "AUTO ตอบผิด")
refresh("AUTO ตอบผิด ดูบันทึก")
else
stats.aOK = stats.aOK + 1
summary(c, "AUTO ผ่าน")
refresh("AUTO ตอบถูกแล้ว")
end
return
end
if c.wrongSeen or not c.human then
stats.skip = stats.skip + 1
summary(c, "มีตอบผิด ภาพอาจเปลี่ยน ไม่นับสถิติ")
refresh("รอบนี้มีตอบผิด ไม่นับ")
return
end
if not c.pred then
stats.skip = stats.skip + 1
summary(c, "อ่านไม่ทัน/อ่านไม่ได้")
refresh("รอบนี้อ่านไม่ทัน")
return
end
stats.n = stats.n + 1
if c.pred == c.human then stats.whole = stats.whole + 1 end
for i = 1, 3 do
stats.digitAll = stats.digitAll + 1
if c.pred:sub(i, i) == c.human:sub(i, i) then stats.digitOK = stats.digitOK + 1 end
end
if c.conf then
stats.cN = stats.cN + 1
if c.pred == c.human then stats.cOK = stats.cOK + 1 end
end
summary(c, c.pred == c.human and "ทายถูก" or "ทายพลาด")
refresh(c.pred == c.human and "ทายถูก" or ("ทายพลาด เฉลย " .. c.human))
end




local KEYBTN = {[0] = "Key_11", [1] = "Key_1", [2] = "Key_2", [3] = "Key_3", [4] = "Key_4",
[5] = "Key_5", [6] = "Key_6", [7] = "Key_7", [8] = "Key_8", [9] = "Key_9"}
local METHODS = {"actA", "actC", "actD", "actU", "sigA", "sigC"}
local SIGNAME = {actA = "Activated", actC = "MouseButton1Click", actD = "MouseButton1Down", actU = "MouseButton1Up",
sigA = "Activated", sigC = "MouseButton1Click"}

local function validGui(g)
if not g then return false end
local ok, r = pcall(function() return g.Parent ~= nil and g:IsDescendantOf(game) end)
return ok and r
end



local guiCache, lastScan = nil, -10
local function getFishGui(allowScan)
local r = PG:FindFirstChild("RPSet2Gui")
local g = r and r:FindFirstChild("FishCheck")
if g then guiCache = g return g end
if guiCache then
if validGui(guiCache) then return guiCache end
guiCache = nil
end
if not allowScan or os.clock() - lastScan < 0.7 then return nil end
lastScan = os.clock()
for _, o in ipairs(PG:GetDescendants()) do
if o.Name == "Key_11" and o.ClassName == "TextButton" and o.Parent and o.Parent.Parent and o.Parent.Parent ~= PG then
guiCache = o.Parent.Parent
return guiCache
end
end
return nil
end

local function isUnderKey(o, gui)
local p = o
while p and p ~= gui do
if p.Name:sub(1, 4) == "Key_" then return true end
p = p.Parent
end
return false
end


local function findKey(c, gui, digit)
c.keys = c.keys or {}
local d = tostring(digit)
local kc = c.keys[d]
if kc and kc.Parent then return kc end
local want = KEYBTN[tonumber(digit)]
local byText
for _, o in ipairs(gui:GetDescendants()) do
local cn = o.ClassName
if cn == "TextButton" or cn == "ImageButton" then
local txt = (cn == "TextButton") and o.Text or nil
if o.Name == want and (txt == nil or txt == d) then c.keys[d] = o return o end
if txt == d and not byText then byText = o end
end
end
if byText then c.keys[d] = byText end
return byText
end

local function describeGui(gui)
local t = {"  โครงสร้างหน้าต่างเช็ค:"}
local n, fr = 0, 0
for _, o in ipairs(gui:GetDescendants()) do
local cn = o.ClassName
if cn == "Frame" then fr = fr + 1 end
if cn ~= "Frame" or fr <= 12 then
n = n + 1
if n > 70 then t[#t + 1] = "  ..." break end
local txt = ""
if cn == "TextButton" or cn == "TextLabel" then txt = ' text="' .. tostring(o.Text) .. '"' end
t[#t + 1] = "  " .. cn .. " " .. o:GetFullName():gsub("^.*FishCheck", "FishCheck") .. txt
end
end
if fr > 12 then t[#t + 1] = "  (Frame ทั้งหมด " .. fr .. " ชิ้น)" end
return table.concat(t, "\n")
end


local function slotObjs(c, gui, force)
local list = c.slotList
if list and not force and os.clock() - c.slotAt < 0.6 then
local okAll = true
for i = 1, #list do if not list[i].Parent then okAll = false break end end
if okAll then return list end
end
list = {}
for _, o in ipairs(gui:GetDescendants()) do
local cn = o.ClassName
if (cn == "TextLabel" or cn == "TextButton") and not isUnderKey(o, gui) then list[#list + 1] = o end
end
c.slotList, c.slotAt = list, os.clock()
return list
end

local function slotDigits(c, gui)
local list = slotObjs(c, gui, false)
local t = {}
for i = 1, #list do
local o = list[i]
local tx = o.Text
if #tx == 1 and tx:match("^%d$") then t[#t + 1] = {x = o.AbsolutePosition.X, d = tx} end
end
table.sort(t, function(a, b) return a.x < b.x end)
local r = {}
for i, v in ipairs(t) do r[i] = v.d end
return r
end

local function labelText(c)
local l = c.label
if l and l.Parent then return l.Text end
return ""
end



local function connsOf(method, btn)
if method:sub(1, 3) ~= "act" or not getconnections then return nil end
local ok, cs = pcall(function() return getconnections(btn[SIGNAME[method]]) end)
if not ok or not cs then return nil end
return cs
end

local function pressWith(method, btn, idx)
if not btn then return false end
if method:sub(1, 3) == "act" then
local cs = connsOf(method, btn)
if not cs or not cs[idx] then return false end
return (pcall(function() cs[idx]:Fire() end))
end
if idx ~= 1 or not firesignal then return false end
return (pcall(function() firesignal(btn[SIGNAME[method]]) end))
end

local SUBMIT_WORDS = {"กำลังตรวจ", "ตอบผิดได้อีก"}
local function isSubmitText(t)
for _, w in ipairs(SUBMIT_WORDS) do if t:find(w, 1, true) then return true end end
return false
end

local function stillHere(c, gui) return alive and cur == c and validGui(gui) end



local function pressDigit(c, gui, digit, idx)
local btn = findKey(c, gui, digit)
if not btn then return false, "ไม่เจอปุ่ม " .. digit end
local last = (idx == 3)
local tried = {}
local function try(mth, id)
local key = mth .. "#" .. id
if tried[key] or badCombo[key] then return nil end
tried[key] = true
local n0 = #c.typed
local s0 = #slotDigits(c, gui)
local lab0 = labelText(c)
if not pressWith(mth, btn, id) then return nil end

local t0, moved = os.clock(), false

local base = goodMethod and math.max(3.5, 12 * dt) or math.max(2.2, 12 * dt)
local limit = math.min(base, math.max(1.0, timeLeft(c) - EMERGENCY))
while os.clock() - t0 < limit do
task.wait(poll())
if not alive or cur ~= c then return false, "รอบถูกยกเลิก" end
if not validGui(gui) then
if last then moved = true break end
return false, "หน้าต่างหาย"
end
if #slotDigits(c, gui) ~= s0 or #c.typed ~= n0 or labelText(c) ~= lab0 then moved = true break end
end
if not moved then return nil end
if validGui(gui) then task.wait(math.max(0.3, 2.5 * dt)) end
local sl = validGui(gui) and slotDigits(c, gui) or {}
local lab = validGui(gui) and labelText(c) or ""
c.pressLog[#c.pressLog + 1] = string.format("  กด %s ด้วย %s ตัวที่ %d -> ช่องคำตอบ: %s | ป้าย: %s | ข้อความ: %s",
digit, mth, id, table.concat(sl, ","), table.concat(c.typed, ","), lab)
if last then

if #sl == s0 + 1 or #sl < s0 or isSubmitText(lab) or not validGui(gui) or #c.typed ~= n0 then
goodMethod, goodIdx = mth, id
return true
end
return false, "ตัวสุดท้ายกดแล้วไม่เห็นการส่ง"
end
local added = #sl - s0
if #sl == s0 then added = #c.typed - n0 end
if added ~= 1 then
if added > 1 then badCombo[key] = true end
return false, (added > 1) and ("เลขเบิ้ล (" .. key .. " ขึ้น " .. added .. " ตัว)") or ("ช่องคำตอบผิดปกติ (ขึ้น " .. added .. ")")
end
local shown = (#sl > s0) and sl[#sl] or c.typed[#c.typed]
if shown ~= tostring(digit) then return false, "กดแล้วขึ้นเลข " .. tostring(shown) .. " ไม่ตรง" end
goodMethod, goodIdx = mth, id
return true
end
for pass = 1, 2 do
if goodMethod then
local r, why = try(goodMethod, goodIdx)
if r ~= nil then return r, why end
end
for _, mth in ipairs(METHODS) do
local n = 1
if mth:sub(1, 3) == "act" then
local cs = connsOf(mth, btn)
n = cs and #cs or 0
end
for id = 1, n do
if timeLeft(c) < EMERGENCY and c.token then return false, "เวลาใกล้หมด" end
local r, why = try(mth, id)
if r ~= nil then return r, why end
end
end

if pass == 1 and timeLeft(c) > EMERGENCY + 3 then
task.wait(math.max(0.6, 3 * dt))
tried = {}
if not stillHere(c, gui) then return false, "รอบถูกยกเลิก" end
else
break
end
end
return false, "กดปุ่ม " .. digit .. " ไม่ติดทุกวิธี"
end

local startRound


local function directVerify(c, pred, why)
if not c.token or c.directDone or cur ~= c then return false end
c.directDone = true
c.autoPressed = true
local okR, res = pcall(function() return Request:InvokeServer("fishVerify", c.token, pred) end)
c.autoRes = okR and shortStr(res) or ("error " .. tostring(res))
c.autoErr = (c.autoErr and (c.autoErr .. " -> ") or "") .. why .. " -> ส่ง fishVerify ตรง"
refresh("ส่งคำตอบตรง: " .. why)

if okR and cur == c then
local nc = findCheck(res)
if nc and nc.token ~= c.token then
local nd = c.depth
closeRound(true)
if (nd or 0) < 4 then startRound(nc, {dl = c.dl, depth = (nd or 0) + 1}) end
end
end
return true
end

local function runAuto(c, pred)
if G.FishCheckAuto == false then return end

local gui
local t0 = os.clock()
local waitMax = math.max(1.5, math.min(8, timeLeft(c) - EMERGENCY))
while os.clock() - t0 < waitMax do
if cur ~= c or not alive then return end
gui = getFishGui(true)
if gui and gui.Visible ~= false then break end
gui = nil
task.wait(poll())
end
if cur ~= c then return end
if not gui then
if c.token then directVerify(c, pred, "ไม่เจอหน้าต่าง") else G.__FCS_NEED_HUMAN = true refresh("หาหน้าต่างไม่เจอ ตอบเองครับ") end
return
end
c.gui = gui
c.label = gui:FindFirstChild("TextLabel")

local think = pace(c, 1.2 + math.random() * 1.6) - (os.clock() - (c.guiAt or os.clock()))
if think > 0 then task.wait(think) end
if cur ~= c or not validGui(gui) then return end
local left = c.label and tonumber(tostring(c.label.Text):match("ตอบผิดได้อีก%s*(%d+)"))
if left == 0 and not LAST_TRY_AUTO then
G.__FCS_NEED_HUMAN = true
refresh("โอกาสสุดท้าย AUTO ไม่กด อ่านได้ " .. pred .. " ตอบเองครับ")
return
end

if not c.conf and not UNSURE_TRY then
G.__FCS_NEED_HUMAN = true
refresh("อ่านได้ " .. pred .. " แต่ไม่ชัวร์ ตอบเองครับ")
return
end

local first = 1
local pre = slotDigits(c, gui)
if #pre > 0 then
if #pre < 3 and table.concat(pre) == pred:sub(1, #pre) then
first = #pre + 1
else
G.__FCS_NEED_HUMAN = true
refresh("มีเลขค้างอยู่ในช่อง (" .. table.concat(pre) .. ") ไม่ตรงที่อ่านได้ ตอบเองครับ")
c.autoErr = "มีเลขค้างอยู่ในช่อง " .. table.concat(pre)
return
end
end
c.autoPressed = true
for i = first, 3 do
if not stillHere(c, gui) or c.wrongSeen then return end
if c.token and timeLeft(c) < EMERGENCY and not c.submitted then
directVerify(c, pred, "เวลาใกล้หมดก่อนกดครบ")
return
end
refresh("AUTO กดเลข " .. pred:sub(i, i) .. " (" .. i .. "/3)")
local ok, why = pressDigit(c, gui, pred:sub(i, i), i)
if not ok then
if cur ~= c or not alive then return end
if c.submitted or c.wrongSeen then return end
if c.token and (#slotDigits(c, gui) == 0 or timeLeft(c) < EMERGENCY + 2) then
directVerify(c, pred, why)
return
end
c.autoErr = why
c.guiDump = describeGui(gui)
G.__FCS_NEED_HUMAN = true
refresh("AUTO ติดขัด: " .. why .. " ตอบต่อเองได้")
return
end
if i < 3 then
local d = pace(c, 0.5 + math.random() * 0.9)
if d > 0 then task.wait(d) end
end
end
end


local COLS, ROWS = 54, 22
local function findPanel(gui)
local best, bestA
for _, o in ipairs(gui:GetDescendants()) do
if o:IsA("GuiObject") and o.ClassName ~= "TextButton" then
local s = o.AbsoluteSize
if s.X > 200 and s.Y > 80 and math.abs(s.X / s.Y - COLS / ROWS) < 0.15 then
local a = s.X * s.Y
if not bestA or a > bestA then best, bestA = o, a end
end
end
end
return best
end

local function panelInfo(gui)
local p = findPanel(gui)
if not p then return "ไม่เจอกรอบภาพ (อัตราส่วน 54:22)" end
local n, cls = 0, {}
for _, o in ipairs(p:GetDescendants()) do
n = n + 1
cls[o.ClassName] = (cls[o.ClassName] or 0) + 1
end
local t = {}
for k, v in pairs(cls) do t[#t + 1] = k .. "=" .. v end
return string.format("กรอบภาพ %s %s ขนาด %dx%d ลูก=%d (%s)", p.ClassName, p.Name,
math.floor(p.AbsoluteSize.X), math.floor(p.AbsoluteSize.Y), n, table.concat(t, ","))
end

local function frameValue(o)
local c = o.BackgroundColor3
return (1 - o.BackgroundTransparency) * (c.R + c.G + c.B) / 3
end

local function newGrid()
local g = {}
for r = 1, ROWS do g[r] = {} for c = 1, COLS do g[r][c] = 0 end end
return g
end




local function readByFrames(p)
local ox, oy = p.AbsolutePosition.X, p.AbsolutePosition.Y
local cw, chh = p.AbsoluteSize.X / COLS, p.AbsoluteSize.Y / ROWS
local items, n = {}, 0
for _, o in ipairs(p:GetDescendants()) do
if o.ClassName == "Frame" and o.Visible then n = n + 1 items[n] = o end
end
if n == 0 then return nil end
local g = newGrid()
if n >= 0.8 * COLS * ROWS then
local vals, lo, hi = {}, 2, -1
for i = 1, n do
local v = frameValue(items[i])
vals[i] = v
if v < lo then lo = v end
if v > hi then hi = v end
end
if hi - lo < 0.15 then return nil end
local thr = (lo + hi) / 2
local cells, on = {}, 0
for i = 1, n do
local o = items[i]
local x = math.floor((o.AbsolutePosition.X - ox) / cw + 0.5)
local y = math.floor((o.AbsolutePosition.Y - oy) / chh + 0.5)
if x >= 0 and x < COLS and y >= 0 and y < ROWS then
local lit = vals[i] > thr
cells[#cells + 1] = {y + 1, x + 1, lit}
if lit then on = on + 1 end
end
end
local invert = on > #cells / 2
for _, e in ipairs(cells) do
if e[3] ~= invert then g[e[1]][e[2]] = 1 end
end
return g
end
local cnt = 0
for i = 1, n do
local o = items[i]
if frameValue(o) > 0.5 then
local x0 = math.floor((o.AbsolutePosition.X - ox) / cw + 0.5)
local y0 = math.floor((o.AbsolutePosition.Y - oy) / chh + 0.5)
local x1 = math.floor((o.AbsolutePosition.X + o.AbsoluteSize.X - ox) / cw + 0.5) - 1
local y1 = math.floor((o.AbsolutePosition.Y + o.AbsoluteSize.Y - oy) / chh + 0.5) - 1
for r = math.max(0, y0), math.min(ROWS - 1, y1) do
for c = math.max(0, x0), math.min(COLS - 1, x1) do g[r + 1][c + 1] = 1 end
end
cnt = cnt + 1
end
end
if cnt == 0 then return nil end
return g
end


local function readByPixels(p)
local ok, g = pcall(function()
local img = p.ImageContent.Object
if not img then return nil end
local sz = img.Size
local buf = img:ReadPixels(Vector2.new(0, 0), sz)
local out, vals, lo, hi = newGrid(), {}, 2, -1
for r = 1, ROWS do
vals[r] = {}
for c = 1, COLS do
local x = math.floor((c - 0.5) * sz.X / COLS)
local y = math.floor((r - 0.5) * sz.Y / ROWS)
local i = (y * sz.X + x) * 4
local v = (buf[i + 1] + buf[i + 2] + buf[i + 3]) / 3
vals[r][c] = v
if v < lo then lo = v end
if v > hi then hi = v end
end
end
if hi - lo < 0.15 then return nil end
local thr, on = (lo + hi) / 2, 0
for r = 1, ROWS do for c = 1, COLS do if vals[r][c] > thr then on = on + 1 end end end
local invert = on > ROWS * COLS / 2
for r = 1, ROWS do for c = 1, COLS do if (vals[r][c] > thr) ~= invert then out[r][c] = 1 end end end
return out
end)
return ok and g or nil
end

local function readGuiRows(gui, c)
local p = c and c.panel
if not (p and p.Parent) then
p = findPanel(gui)
if c then c.panel = p end
end
if not p then return nil end
local g = readByFrames(p) or readByPixels(p)
if not g then return nil end
local rows, ink = {}, 0
for r = 1, ROWS do
local t = {}
for cc = 1, COLS do t[cc] = g[r][cc] ink = ink + g[r][cc] end
rows[r] = table.concat(t)
end
if ink < 25 or ink > 700 then return nil, "หมึก=" .. ink end
return rows
end

local function diffCells(a, b)
local n = 0
for r = 1, ROWS do
local x, y = a[r] or "", b[r] or ""
for c = 1, COLS do if x:sub(c, c) ~= y:sub(c, c) then n = n + 1 end end
end
return n
end


local function handleWrong(c, gui)
local t0 = os.clock()
refresh("[trace] เริ่มอ่านภาพใหม่")
local old, rr, d = c.rows, nil, nil
local limit = math.max(6, 25 * dt)
while os.clock() - t0 < limit do
task.wait(math.max(0.25, 2 * poll()))
if cur ~= c or not alive or not validGui(gui) then return end
local r2 = readGuiRows(gui, c)
if r2 then
rr, d = r2, diffCells(r2, old)
if d >= 20 then break end
end
end
if cur ~= c then return end
refresh("[trace] อ่านภาพใหม่เสร็จ d=" .. tostring(d))
local depth = c.depth or 0
if not rr then
c.guiInfo = (c.guiInfo or "") .. " | อ่านภาพใหม่จากจอไม่ได้: " .. panelInfo(gui)
return
end
if depth >= 4 then c.guiInfo = (c.guiInfo or "") .. " | ลองครบแล้ว ปล่อยให้ตอบเอง" return end
if d >= 20 then
c.guiInfo = (c.guiInfo or "") .. " | ภาพใหม่ต่างจากเดิม " .. d .. " ช่อง"
closeRound(true)
startRound({rows = rr}, {dl = c.dl, depth = depth + 1, src = "screen-retry"})
return
end

if c.pred and c.alts and c.m then
local k = 1
for i = 2, 3 do if c.m[i] < c.m[k] then k = i end end
local p2 = c.pred:sub(1, k - 1) .. tostring(c.alts[k]) .. c.pred:sub(k + 1)
c.guiInfo = (c.guiInfo or "") .. " | ภาพเดิม ลองเลขรอง หลักที่ " .. k .. " -> " .. p2
closeRound(true)
startRound({rows = old}, {dl = c.dl, depth = depth + 1, forcePred = p2, src = "alt"})
end
end


function startRound(ch, opts)
if not alive then return end
opts = opts or {}
if cur then
if ch.token and cur.token == ch.token then return end
if cur.fromScreen and cur.autoPressed and ch.token and not opts.depth then
cur.token = cur.token or ch.token
return
end
closeRound(false)
end
seq = seq + 1
local now = os.clock()
local secs = tonumber(ch.seconds) or (ch.token and 20 or 14)
local c = {id = seq, t = now, dl = opts.dl or (now + math.min(math.max(secs, 5), 30) - 0.5), rows = rowsOf(ch), typed = {},
pressLog = {}, token = ch.token, conns = {}, depth = opts.depth, src = opts.src or (ch.token and "push" or "screen"),
fromScreen = (ch.token == nil)}
cur = c
G.__FCS_ACTIVE_UNTIL = now + 100
G.__FCS_NEED_HUMAN = false
refresh("เจอเช็คแล้ว กำลังอ่านเลข...")
local function RC(sig, f)
local cn = sig:Connect(function(...)
local ok, err = pcall(f, ...)
if not ok then noteErr(err) end
end)
c.conns[#c.conns + 1] = cn
return cn
end
spawnSafe(function()
local gui
local t0 = os.clock()
while os.clock() - t0 < math.max(8, 40 * dt) do
gui = getFishGui(true)
if gui then break end
task.wait(poll())
if cur ~= c then return end
end
if not gui then return end
c.guiAt = c.guiAt or os.clock()
c.gui = gui
RC(gui.AncestryChanged, function()
if cur == c and not validGui(gui) then
c.human = c.pending
closeRound(true)
end
end)
local tl = gui:FindFirstChild("TextLabel")
if not tl then return end
c.label = tl
c.leftSeen = tonumber(tostring(tl.Text):match("ตอบผิดได้อีก%s*(%d+)"))
RC(tl:GetPropertyChangedSignal("Text"), function()
if cur ~= c then return end
local t = tl.Text
if t:match("^%d$") then
c.typed[#c.typed + 1] = t
elseif t:find("กำลังตรวจ", 1, true) then
local n = #c.typed
c.submitted = true
if n >= 3 then c.pending = table.concat(c.typed, "", n - 2, n) end
elseif t:find("ตอบผิดได้อีก", 1, true) then
local nleft = tonumber(t:match("ตอบผิดได้อีก%s*(%d+)"))

if not c.wrongSeen and (c.submitted or (nleft and c.leftSeen and nleft < c.leftSeen)) then
c.wrongSeen = true
c.pending = nil
c.typed = {}
spawnSafe(handleWrong, c, gui)
end
if nleft and not c.leftSeen then c.leftSeen = nleft end
end
end)

if opts.depth then return end
task.wait(math.max(0.7, 3 * dt))
if cur ~= c or not validGui(gui) then return end
local rr = readGuiRows(gui, c)
c.guiInfo = rr and ("อ่านจากจอได้ ต่างจาก Push " .. diffCells(rr, c.rows) .. " ช่อง") or ("อ่านจากจอไม่ได้: " .. panelInfo(gui))
if not modProbed then
modProbed = true
pcall(function()
local sh = RS:FindFirstChild("Shared")
local m = sh and sh:FindFirstChild("FishCheckUI")
if m and require then
local t = require(m)
if type(t) == "table" then
local ks = {}
for k, v in pairs(t) do ks[#ks + 1] = tostring(k) .. ":" .. type(v) end
table.sort(ks)
c.guiInfo = c.guiInfo .. " | FishCheckUI=" .. table.concat(ks, ",")
end
end
end)
end
end)
spawnSafe(function()
local t0 = os.clock()
local pred, m, f, alts
if opts.forcePred then
pred = opts.forcePred
m, f = {0, 0, 0}, {0, 0, 0}
else

local slice = math.max(0.03, math.min(0.2, dt * 1.5))
local last = os.clock()
pred, m, f, alts = solveRows(c.rows, function()
if os.clock() - last > slice then task.wait(); last = os.clock() end
end, timeLeft(c) < 12)
end
if cur ~= c then return end
if not pred then G.__FCS_NEED_HUMAN = true refresh("อ่านภาพไม่ได้ ตอบเองครับ") return end
c.pred, c.m, c.f, c.alts = pred, m, f, alts
c.conf = opts.forcePred and false or confident(m, f)
c.solveT = os.clock() - t0
refresh("อ่านได้ " .. pred .. (c.conf and " (มั่นใจ)" or " (ไม่ชัวร์)") .. "")
runAuto(c, pred)
end)
end

C(push.OnClientEvent, function(p)
if type(p) ~= "table" or p.kind ~= "fishCheck" then return end
startRound(p.check or p)
end)


local openBusy = false
local function onOpened(byGui)
if openBusy then return end
openBusy = true
local ok, err = pcall(function()

task.wait((os.clock() - lastClose < 6) and math.max(0.5, 2 * dt) or math.max(1.6, 4 * dt))
if not alive then return end
if not byGui and LP:GetAttribute("SaimaiFishCheckOpen") ~= true then return end
local gui = getFishGui(true)
if not gui or not validGui(gui) then return end
if cur and os.clock() - cur.t < 45 then return end
local rr
for _ = 1, 10 do
rr = readGuiRows(gui)
if rr then break end
task.wait(math.max(0.3, 2 * dt))
gui = getFishGui(true)
if not gui then return end
end
if not rr then
pushLog("เจอหน้าต่างเช็คแต่อ่านภาพจากจอไม่ได้: " .. panelInfo(gui) .. "\n" .. describeGui(gui))
return
end
if cur and os.clock() - cur.t < 45 then return end
startRound({rows = rr})
end)
openBusy = false
if not ok then noteErr(err) end
end


C(LP:GetAttributeChangedSignal("SaimaiFishCheckOpen"), function()
if LP:GetAttribute("SaimaiFishCheckOpen") == true then spawnSafe(onOpened) end
end)

local function watchGui(r)
C(r.ChildAdded, function(ch)
if ch.Name == "FishCheck" then spawnSafe(onOpened, true) end
end)
end
local rg = PG:FindFirstChild("RPSet2Gui")
if rg then watchGui(rg) end
C(PG.ChildAdded, function(ch)
if ch.Name == "RPSet2Gui" then watchGui(ch) end
end)


conns[#conns + 1] = PG.DescendantAdded:Connect(function(o)
if o.Name == "Key_11" and o.ClassName == "TextButton" then spawnSafe(onOpened, true) end
end)
if LP:GetAttribute("SaimaiFishCheckOpen") == true then spawnSafe(onOpened) end

spawnSafe(measureDt, 6)

task.spawn(function()
local k = 0
while alive do
G.__FCS_BEAT = os.clock()
local okp, inGame = pcall(function() return push:IsDescendantOf(game) and Request:IsDescendantOf(game) end)
if okp and not inGame then G.__FCS_DEAD = true alive = false break end
local okb, errb = pcall(function()
if cur and os.clock() - cur.t > 8 and cur.gui and cur.gui.Visible == false then
closeRound(true)
end
if cur and os.clock() - cur.t > 20 and not getFishGui(false) then
closeRound(false)
end
if cur and os.clock() - cur.t > 90 then closeRound(false) end
if not cur then G.__FCS_ACTIVE_UNTIL = 0 end
k = k + 1
if not cur and k % 3 == 0 then measureDt(4) end
end)
if not okb then noteErr(errb) end
task.wait(10)
end
end)
G.__FCS_READY = true
print("[Solver v8] ทำงานพื้นหลัง AUTO เปิด (ปิด: getgenv().FishCheckAuto=false)")
end
local tries = 0
while gen == genv.SaimaiGen do
genv.__FCS_DEAD = false
genv.__FCS_BEAT = os.clock()
task.spawn(function()
local okS, errS = pcall(solverFn)
if not okS then
genv.__FCS_DEAD = true
warn("[Saimai] ตัวตอบเช็คเลขสะดุด จะสตาร์ทใหม่: " .. tostring(errS))
end
end)
while gen == genv.SaimaiGen do
task.wait(3)
if genv.__FCS_DEAD == true then break end
if genv.__FCS_READY == true and os.clock() - (genv.__FCS_BEAT or 0) > 45 then break end
end
if gen ~= genv.SaimaiGen then break end
tries = tries + 1
pcall(function() if genv.__FCS_STOP then genv.__FCS_STOP() end end)
task.wait(math.min(60, 3 * tries))
end
end)

local Kit = { conns = {}, tints = {}, VERSION = "02/01-46" }
do
local TweenService = game:GetService("TweenService")
local rgb = Color3.fromRGB
local c = {
bg = rgb(8, 12, 23), bg2 = rgb(20, 27, 48), white = rgb(255, 255, 255), ink = rgb(7, 11, 21),
text = rgb(241, 245, 255), dim = rgb(157, 169, 201), faint = rgb(104, 117, 152),
good = rgb(66, 228, 154), warn = rgb(255, 199, 92), bad = rgb(255, 98, 120), off = rgb(130, 143, 176),
}
Kit.c = c
Kit.themes = {
{ rgb(46, 229, 205), rgb(76, 137, 255) },
{ rgb(178, 128, 255), rgb(255, 102, 188) },
{ rgb(255, 190, 86), rgb(255, 94, 122) },
{ rgb(156, 240, 112), rgb(26, 194, 154) },
}
Kit.a, Kit.b = Kit.themes[1][1], Kit.themes[1][2]

Kit.art = {
Fish = { 129595512758002, "🐟" }, Mackerel = { 123607276011659, "🐠" }, Squid = { 86679137646060, "🦑" },
Salmon = { 87562745644443, "🍣" }, Crab = { 127125845154558, "🦀" }, Tuna = { 72193078827342, "🐡" },
Shark = { 83089427325279, "🦈" }, Balt = { 113460852218523, "🐛" }, Water = { 96338023499792, "💧" },
Food = { 137831713924698, "🍱" }, Rod = { 139394498964574, "🎣" }, Money = { 123044234095764, "💵" }, Car = { 77924529369987, "🚗" },
}

local function make(class, props, par)
local o = Instance.new(class)
for k, v in pairs(props or {}) do o[k] = v end
o.Parent = par
return o
end
Kit.make = make
function Kit.on(signal, fn)
local con = signal:Connect(fn)
Kit.conns[#Kit.conns + 1] = con
return con
end
function Kit.tween(o, sec, goal, style, dir)
local t = TweenService:Create(o, TweenInfo.new(sec, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), goal)
t:Play()
return t
end
function Kit.round(o, r)
make("UICorner", { CornerRadius = r == true and UDim.new(1, 0) or UDim.new(0, r) }, o)
return o
end
function Kit.stroke(o, color, clear, thick)
return make("UIStroke", { Color = color or c.white, Transparency = clear or 0.9, Thickness = thick or 1,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end

function Kit.tint(fn)
Kit.tints[#Kit.tints + 1] = fn
fn(Kit.a, Kit.b)
end
function Kit.theme(n)
local t = Kit.themes[n] or Kit.themes[1]
Kit.a, Kit.b = t[1], t[2]
for _, fn in ipairs(Kit.tints) do pcall(fn, Kit.a, Kit.b) end
end
function Kit.glow(o, angle, once)
local g = make("UIGradient", { Rotation = angle or 0, Color = ColorSequence.new(Kit.a, Kit.b) }, o)
if not once then Kit.tint(function(a, b) g.Color = ColorSequence.new(a, b) end) end
return g
end
function Kit.frame(par, x, y, w, h, color, clear, r)
local f = make("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color or c.white,
BackgroundTransparency = clear or 0, BorderSizePixel = 0 }, par)
if r then Kit.round(f, r * 2 >= math.min(w, h) - 1 or r) end
return f
end
function Kit.text(par, t, x, y, w, h, size, props)
local l = make("TextLabel", { BackgroundTransparency = 1, BorderSizePixel = 0, Text = t, TextColor3 = c.text, Font = Enum.Font.GothamMedium,
TextSize = size or 12, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, par)
for k, v in pairs(props or {}) do l[k] = v end
return l
end
function Kit.card(par, x, y, w, h, r)
local f = Kit.frame(par, x, y, w, h, c.white, 0.925, r or 13)
make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 0.5) }, f)
Kit.stroke(f, c.white, 0.9)
return f
end
function Kit.icon(par, name, x, y, size)
local art = Kit.art[name]
local back = Kit.text(par, art[2], x, y, size, size, math.floor(size * 0.74), { TextXAlignment = Enum.TextXAlignment.Center,
TextTruncate = Enum.TextTruncate.None })
local img = make("ImageLabel", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Image = "rbxassetid://" .. art[1],
Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(size, size), ScaleType = Enum.ScaleType.Fit }, par)
task.spawn(function()
for _ = 1, 60 do
if img.IsLoaded then back.Visible = false break end
task.wait(1)
end
end)
return img, back
end
function Kit.button(par, t, x, y, w, h, style, fn)
local b = make("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, Position = UDim2.fromOffset(x, y),
Size = UDim2.fromOffset(w, h), BackgroundColor3 = style == "danger" and c.bad or c.white,
BackgroundTransparency = style == "main" and 0 or style == "danger" and 0.82 or 0.9 }, par)
local corner = h <= 25 or 12
Kit.round(b, corner)
if style == "main" then Kit.glow(b, 20) else Kit.stroke(b, style == "danger" and c.bad or c.white, style == "danger" and 0.55 or 0.86) end
local label = Kit.text(b, t, 0, 0, 0, 0, h >= 36 and 14 or 12, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center,
Font = Enum.Font.GothamBold, TextColor3 = style == "main" and c.ink or style == "danger" and c.bad or c.text })
local flash = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = c.white, BackgroundTransparency = 1, BorderSizePixel = 0 }, b)
Kit.round(flash, corner)
b.Activated:Connect(function()
flash.BackgroundTransparency = 0.65
Kit.tween(flash, 0.35, { BackgroundTransparency = 1 })
if fn then fn(b, label) end
end)
return b, label
end
function Kit.bar(par, x, y, w, h)
local rail = Kit.frame(par, x, y, w, h, c.white, 0.88, math.ceil(h / 2))
local fill = Kit.frame(rail, 0, 0, 0, h, c.white, 0, math.ceil(h / 2))
local g = Kit.glow(fill, 0)
local shown
return function(v, color)
v = math.clamp(tonumber(v) or 0, 0, 1)
g.Enabled = color == nil
fill.BackgroundColor3 = color or c.white
if v ~= shown then
shown = v
fill.Visible = v > 0
Kit.tween(fill, 0.4, { Size = UDim2.fromOffset(math.max(w * v, v > 0 and h or 0), h) })
end
end
end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
function Kit.slider(par, x, y, w, lo, hi, step, get, set, lock)
local hit = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 28) }, par)
local rail = Kit.frame(hit, 0, 11, w, 6, c.white, 0.86, 3)
local fill = Kit.frame(rail, 0, 0, 6, 6, c.white, 0, 3)
Kit.glow(fill, 0)
local knob = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = c.white, BorderSizePixel = 0 }, hit)
Kit.round(knob, true)
local ring = Kit.stroke(knob, c.white, 0, 3)
Kit.tint(function(a) ring.Color = a end)
local function show()
local v = math.clamp(((tonumber(get()) or lo) - lo) / (hi - lo), 0, 1)
fill.Size = UDim2.fromOffset(math.max(6, w * v), 6)
knob.Position = UDim2.fromOffset(9 + (w - 18) * v, 14)
end

local from, sliding
local function move(px, final)
local v = math.clamp((px - rail.AbsolutePosition.X) / math.max(rail.AbsoluteSize.X, 1), 0, 1)
set(math.floor((lo + v * (hi - lo)) / step + 0.5) * step, final == true)
show()
end
hit.InputBegan:Connect(function(i) if isPress(i) then from, sliding = i.Position, false end end)
Kit.on(UIS.InputChanged, function(i)
if not (from and isMove(i)) then return end
local dx, dy = math.abs(i.Position.X - from.X), math.abs(i.Position.Y - from.Y)
if not sliding then
if dy > 8 and dy > dx then from = nil return end
if dx < 5 then return end
sliding = true
if lock then lock(true) end
end
move(i.Position.X)
end)
Kit.on(UIS.InputEnded, function(i)
if not (from and isPress(i)) then return end
move(i.Position.X, true)
if sliding and lock then lock(false) end
from, sliding = nil, false
end)
show()
return show
end
function Kit.switch(par, x, y, get)
local f = Kit.frame(par, x, y, 42, 24, c.white, 0.84, 12)
local g = Kit.glow(f, 0)
local knob = Kit.frame(f, 3, 3, 18, 18, c.white, 0, 9)
return function(quick)
local on = get() == true
g.Enabled = on
local sec = quick and 0 or 0.2
Kit.tween(f, sec, { BackgroundTransparency = on and 0 or 0.84 })
Kit.tween(knob, sec, { Position = UDim2.fromOffset(on and 21 or 3, 3) })
end
end
function Kit.spinner(par, x, y, size, once)
local f = Kit.frame(par, x, y, size, size, c.white, 1, math.ceil(size / 2))
local s = Kit.stroke(f, c.white, 0, math.max(2, math.floor(size / 9)))
local g = make("UIGradient", { Color = ColorSequence.new(Kit.a, Kit.b), Transparency = NumberSequence.new(0, 1) }, s)
if not once then Kit.tint(function(a, b) g.Color = ColorSequence.new(a, b) end) end
local spin
return function(on)
f.Visible = on
if on and not spin then
g.Rotation = 0
spin = TweenService:Create(g, TweenInfo.new(1.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 })
spin:Play()
elseif not on and spin then
spin:Cancel()
spin = nil
end
end, f
end

function Kit.glyph(par, kind, x, y)
local box = Kit.frame(par, x, y, 18, 18, c.white, 1)
local parts = {}
local function p(px, py, w, h, r, ink)
local f = Kit.frame(box, px, py, w, h, ink and c.bg or c.white, 0, r)
if not ink then parts[#parts + 1] = f end
end
if kind == "home" then
p(1, 1, 7, 7, 2) p(10, 1, 7, 7, 2) p(1, 10, 7, 7, 2) p(10, 10, 7, 7, 2)
elseif kind == "stats" then
p(1, 9, 4, 8, 1) p(7, 4, 4, 13, 1) p(13, 1, 4, 16, 1)
elseif kind == "gear" then
p(1, 3, 16, 2, 1) p(1, 8, 16, 2, 1) p(1, 13, 16, 2, 1) p(4, 1, 6, 6, 3) p(10, 6, 6, 6, 3) p(3, 11, 6, 6, 3)
elseif kind == "send" then
p(1, 2, 16, 11, 4) p(4, 11, 5, 5, 1) p(5, 6, 2, 2, 1, true) p(8, 6, 2, 2, 1, true) p(11, 6, 2, 2, 1, true)
else
for i = 0, 2 do p(1, 2 + i * 6, 3, 3, 1) p(6, 2 + i * 6, 11, 3, 1) end
end
return function(color, clear)
for _, f in ipairs(parts) do f.BackgroundColor3, f.BackgroundTransparency = color, clear or 0 end
end
end

function Kit.drag(handle, target, onTap, onMoved)
local start, origin, moved
handle.InputBegan:Connect(function(i)
if not isPress(i) then return end
start, origin, moved = i.Position, target.Position, false
local con
con = i.Changed:Connect(function()
if i.UserInputState ~= Enum.UserInputState.End then return end
con:Disconnect()
start = nil
if moved then
Kit.keep(target)
if onMoved then onMoved(target.Position) end
elseif onTap then
onTap()
end
end)
end)
Kit.on(UIS.InputChanged, function(i)
if not (start and isMove(i)) then return end
local d = i.Position - start
if d.Magnitude > 6 then moved = true end
target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
end)
end
function Kit.keep(target, w, h)
local gui = target:FindFirstAncestorWhichIsA("ScreenGui")
if not gui then return end
local screen, p = gui.AbsoluteSize, target.Position
if screen.X < 50 or screen.Y < 50 then return end
local half = w and Vector2.new(w, h) / 2 or target.AbsoluteSize / 2
local mx, my = (0.5 - target.AnchorPoint.X) * half.X * 2, (0.5 - target.AnchorPoint.Y) * half.Y * 2
local x = p.X.Scale * screen.X + p.X.Offset + mx
local y = p.Y.Scale * screen.Y + p.Y.Offset + my
local fx, fy = math.min(half.X, screen.X / 2), math.min(half.Y, screen.Y / 2)
local nx, ny = math.clamp(x, fx, screen.X - fx), math.clamp(y, fy, screen.Y - fy)
target.Position = UDim2.new(p.X.Scale, math.floor(p.X.Offset + nx - x + 0.5), p.Y.Scale, math.floor(p.Y.Offset + ny - y + 0.5))
end
function Kit.toast(gui, t, kind)
if Kit.lastToast then pcall(function() Kit.lastToast:Destroy() end) end
local wide = math.clamp((utf8.len(t) or #t) * 7.2 + 44, 120, 420)
local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -44), Size = UDim2.fromOffset(wide, 34),
BackgroundColor3 = c.bg2, BackgroundTransparency = 0.04, BorderSizePixel = 0, ZIndex = 50 }, gui)
Kit.lastToast = f
Kit.round(f, true)
Kit.stroke(f, kind and c[kind] or Kit.a, 0.45, 1.2)
Kit.frame(f, 13, 13, 8, 8, kind and c[kind] or Kit.a, 0, 4)
Kit.text(f, t, 29, 0, wide - 42, 34, 12, { Font = Enum.Font.GothamBold })
Kit.tween(f, 0.35, { Position = UDim2.new(0.5, 0, 0, 12) }, Enum.EasingStyle.Back)
task.delay(2.6, function()
pcall(function()
Kit.tween(f, 0.3, { Position = UDim2.new(0.5, 0, 0, -44) })
task.wait(0.35)
f:Destroy()
end)
end)
end
function Kit.comma(n)
local s = tostring(math.floor((tonumber(n) or 0) + 0.5))
local sign, digits = s:match("^(%-?)(%d+)$")
if not digits then return s end
return sign .. digits:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end
function Kit.short(n)
n = tonumber(n) or 0
if n >= 1e6 then return ("%.2fM"):format(n / 1e6) elseif n >= 1e4 then return ("%.1fk"):format(n / 1e3) end
return Kit.comma(n)
end
function Kit.holder() return (gethui and gethui()) or game:GetService("CoreGui") end
function Kit.cutText(t, n)
t = tostring(t)
if (utf8.len(t) or 0) <= n then return t end
return t:sub(1, utf8.offset(t, n + 1) - 1) .. "…"
end
function Kit.boot(t)
if not t then
if Kit.bootGui then
Kit.bootSpin(false)
Kit.bootGui:Destroy()
end
Kit.bootGui = nil
return
end
if not Kit.bootGui then
local old = Kit.holder():FindFirstChild("SaimaiBoot")
if old then old:Destroy() end
local g = make("ScreenGui", { Name = "SaimaiBoot", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, Kit.holder())
local f = Kit.frame(g, 0, 0, 250, 52, c.white, 0, 16)
f.AnchorPoint, f.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 12)
make("UIGradient", { Rotation = 70, Color = ColorSequence.new(c.bg2, c.bg) }, f)
Kit.glow(Kit.stroke(f, c.white, 0.2, 1.4), 35, true)
Kit.bootSpin = Kit.spinner(f, 14, 13, 26, true)
Kit.bootSpin(true)
Kit.text(f, "Saimai Tide", 54, 8, 180, 18, 14, { Font = Enum.Font.GothamBlack })
Kit.bootLabel = Kit.text(f, "", 54, 27, 186, 15, 11, { TextColor3 = c.dim })
Kit.bootGui = g
end
Kit.bootLabel.Text = t
end
end

local Net = setmetatable({ lobby = 94073499984480, farm = 92008398898600, id = tostring(lp.UserId) }, { __index = function(_, k)
if k == "leaving" then return Boot.leaving == true and not Boot.soft end
return nil
end })
do
function Net.arm(again) return Boot.arm(again) end
function Net.clear() Boot.clear() end

function Net.moveRoom(why)
pcall(function() writefile("Saimai_Move_" .. Net.id .. ".txt", tostring(os.time())) end)
Boot.leave(why or "กดเปลี่ยนห้อง", nil, true)
end

-- ===== กันหลุดตอนเซิร์ฟรีสตาร์ท (เที่ยง, 17:00, ตี 2 เวลาไทย) =====
-- ออกจากห้องก่อนถึงเวลา RESTART_LEAD วิ แล้วรอจนพ้นเวลานั้นไปอีก RESTART_HOLD วิ ค่อยหาห้องใหม่
local RESTART_TOD = { 12 * 3600, 17 * 3600, 2 * 3600 } -- เวลาไทย (วินาทีนับจากเที่ยงคืน): เที่ยงวัน, ห้าโมงเย็น, ตีสอง
local RESTART_LEAD, RESTART_HOLD, BKK, DAY = 120, 90, 7 * 3600, 86400
function Net.restartSlot(now) -- เวลารีรอบที่ใกล้ now ที่สุด (epoch UTC เหมือน os.time())
local mid = (now + BKK) - (now + BKK) % DAY
local best, gap
for _, tod in ipairs(RESTART_TOD) do
for _, day in ipairs({ mid - DAY, mid, mid + DAY }) do
local at = day + tod - BKK
if not gap or math.abs(at - now) < gap then best, gap = at, math.abs(at - now) end
end
end
return best
end
function Net.nextMove(now) -- เวลาไทยที่จะย้ายออกรอบถัดไป
local day, best = (now + BKK) % DAY, nil
for _, tod in ipairs(RESTART_TOD) do
local left = (tod - RESTART_LEAD - day) % DAY
if not best or left < best then best = left end
end
local at = (day + best) % DAY
return ("%02d:%02d"):format(at // 3600, at % 3600 // 60)
end
function Net.inRestartHold(now) -- อยู่ในช่วงกันหลุดอยู่ไหม, คืนเวลารีของรอบนั้นด้วย (ไว้กันสั่งย้ายซ้ำ)
local at = Net.restartSlot(now)
return at and now >= at - RESTART_LEAD and now <= at + RESTART_HOLD, at
end

Net.avoid = {}
for _, n in ipairs({
"ORCA_ZERO0102", "tatargrounded", "PeeT_XR", "Billaboltz", "Lomnaow_2", "NONSUTKO",
"myfirstxx", "aatop45666", "Josave4575", "weoqor6", "UziLP23", "sAJqdd8",
"Daruny2006", "Yong_nm", "TTON190", "Jayz_11122", "zaza7781", "Aungpaodemo",
"Bunnyyy_230101", "JaoNam55", "MT543285", "GTRs22329", "Lunglueang", "123noahyusa",
"yieoss" }) do Net.avoid[n:lower()] = true end
function Net.met()
for _, other in ipairs(game:GetService("Players"):GetPlayers()) do
if other ~= lp and Net.avoid[other.Name:lower()] then return other.Name end
end
return nil
end
function Net.badRooms(add)
local list, now = {}, os.time()
pcall(function()
for id, at in pairs(HttpService:JSONDecode(readfile("Saimai_BadRooms.json"))) do
if tonumber(id) and now - at < 3600 and at <= now then list[tostring(id)] = at end
end
end)
if add then
list[tostring(add)] = now
pcall(function() writefile("Saimai_BadRooms.json", HttpService:JSONEncode(list)) end)
end
return list
end
function Net.lastRoom()
local id
pcall(function()
local at = tonumber(readfile("Saimai_Move_" .. Net.id .. ".txt"))
if at and math.abs(os.time() - at) < 600 then id = tonumber(readfile("Saimai_Room_" .. Net.id .. ".txt")) end
end)
return id
end
function Net.boots()
local ok, v = pcall(readfile, "Saimai_AutoOK.txt")
return ok and v == "1"
end
function Net.where()
if game.PlaceId == Net.lobby then return "lobby" end
if game.PlaceId == Net.farm then return "farm" end
local t = os.clock()
while os.clock() - t < 20 do
if lp.PlayerGui:FindFirstChild("SaimaiRoomBrowser") then return "lobby" end
if RS:FindFirstChild("RPSet2") then return "farm" end
task.wait(0.3)
end
return "farm"
end

Net.web = ""
function Net.site(text)
text = tostring(text)
local link = text:match("https://[%w%-%.]+%.pages%.dev") or text:match("https://[%w%-%.]+%.workers%.dev")
return link and (link:gsub("^https://%x%x%x%x%x%x%x%x%.([%w%-]+%.pages%.dev)$", "https://%1"))
end
pcall(function() Net.web = Net.site(readfile("Saimai_Web.txt")) or "" end)
Net.web = Net.site(genv.SaimaiWebURL or "") or Net.web
function Net.setWeb(link)
link = Net.site(link)
if link and link ~= Net.web then
Net.web = link
pcall(function() writefile("Saimai_Web.txt", link) end)
end
return link ~= nil
end

Net.sw, Net.acks = {}, {}
pcall(function()
local d = HttpService:JSONDecode(readfile("Saimai_Power_" .. lp.UserId .. ".json"))
if type(d) == "table" and type(d.on) == "boolean" then Net.sw = d end
end)
function Net.power(on, n)
Net.sw = { on = on == true, web = n ~= nil, n = n or Net.sw.n }
pcall(function() writefile("Saimai_Power_" .. lp.UserId .. ".json", HttpService:JSONEncode(Net.sw)) end)
end
function Net.halted() return Net.sw.web == true and Net.sw.on == false end
function Net.report(kind, t)
Net.acks[kind], Net.wake = t, true
end
function Net.push(http, data)
local sent = {}
for k, v in pairs(Net.acks) do sent[k] = v end
data.can, data.own = 2, Net.own
if next(sent) then data.ack = sent end
if viaHub and type(genv.JustHubSession) == "table" then data.key, data.hwid, data.exp = genv.JustHubSession.key, genv.JustHubHWID, genv.JustHubExpiry end
local ok, res = pcall(http, { Url = Net.web .. "/push?k=" .. "4d22bcb9b8", Method = "POST",
Headers = { ["Content-Type"] = "application/json" }, Body = HttpService:JSONEncode(data) })
local code = ok and type(res) == "table" and tonumber(res.StatusCode) or 0
if code ~= 200 then return nil, code end
local good, body = pcall(function() return HttpService:JSONDecode(res.Body) end)
for k, v in pairs(sent) do if Net.acks[k] == v then Net.acks[k] = nil end end
return good and type(body) == "table" and tonumber(body.next) or 15, code, good and body or nil
end


function Net.feed(alive, http, read, tell, obey)
local every, quota, last, seen, at = 10, 3, -1000, nil, os.clock()
local seenHot, hotAt = nil, -1000
while alive() do
local now = os.clock()
quota, at = math.min(quota + (now - at) / every, 3), now
local ok, doing, make, hot = pcall(read)
local urgent = hot ~= seenHot and now - hotAt >= 15
if ok and doing and Net.web ~= "" and now - last >= 3 and (Net.wake or urgent or quota >= 1 and (doing ~= seen or now - last >= every * 1.5)) then
if urgent then hotAt = now end
quota, last, seen, seenHot = math.max(quota - 1, -2), now, doing, hot
Net.wake = nil
local good, data = pcall(make)
local nextIn, code, body = nil, "ข้อมูลไม่พร้อม", nil
if good then nextIn, code, body = Net.push(http, data) end
every = nextIn and math.clamp(nextIn, 5, 300) or math.min(every * 2, 120)
if tell then pcall(tell, nextIn ~= nil, code) end
if nextIn and obey and body and type(body.cmd) == "table" then task.spawn(pcall, obey, body.cmd) end
end
task.wait(1)
end
end
end
Net.arm()

task.spawn(function() -- ใกล้เซิร์ฟรีสตาร์ท: ถ้ายังอยู่ฟาร์มอยู่ ให้ออกไปรอที่ล็อบบี้ก่อน
local handled
while gen == genv.SaimaiGen do
local now = os.time()
local hold, at = Net.inRestartHold(now)
-- กำลังโอนเงินอยู่: รอให้จบก่อน แต่ไม่เกิน 40 วิก่อนเซิร์ฟรี
local paying = Net.busy ~= nil and Net.busy() and now < at - 40
if hold and now < at and handled ~= at and not paying and not Boot.leaving and Net.where() == "farm" then
handled = at
Net.moveRoom("กันหลุดก่อนเซิร์ฟรีสตาร์ท")
end
task.wait(2)
end
end)

if Net.where() == "lobby" then
while Net.inRestartHold(os.time()) do -- รอให้พ้นช่วงรีสตาร์ทก่อนเริ่มหาห้องใหม่
if gen ~= genv.SaimaiGen then return end
Boot.up, Boot.pulse = os.clock(), os.clock() -- บอกตัวเฝ้าว่ายังทำงานอยู่ จะได้ไม่เปิดสคริปต์ซ้อน
Kit.boot("รอเซิร์ฟรีสตาร์ทเสร็จก่อนเข้าห้อง")
task.wait(2)
end
Kit.boot()
local function lobby()
pcall(function() setfpscap(30) end)
local pg = lp:WaitForChild("PlayerGui")
if Boot.how ~= "main" then pcall(function() writefile("Saimai_AutoOK.txt", "1") end) end
if genv.SaimaiStop then task.spawn(pcall, genv.SaimaiStop) end
if genv.JoinRoomStop then pcall(genv.JoinRoomStop) end
pcall(function()
local ok, saved = pcall(function() return HttpService:JSONDecode(readfile("Saimai_Config.json")) end)
saved = ok and type(saved) == "table" and saved or { ver = 2 }
saved.auto = not Net.halted()
if saved.auto and Net.sw.on ~= true then Net.power(true) end
Kit.theme(saved.theme)
writefile("Saimai_Config.json", HttpService:JSONEncode(saved))
end)

local log, conns, run = {}, {}, 0
local c, text = Kit.c, Kit.text
local gui = Kit.make("ScreenGui", { Name = "JoinRoom", ResetOnSpawn = false, DisplayOrder = 9999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, Kit.holder())
local panel = Kit.frame(gui, 0, 0, 284, 136, c.white, 0, 16)
panel.AnchorPoint, panel.Position = Vector2.new(1, 0), UDim2.new(1, -12, 0, 8)
Kit.make("UIGradient", { Rotation = 70, Color = ColorSequence.new(c.bg2, c.bg) }, panel)
Kit.glow(Kit.stroke(panel, c.white, 0.2, 1.4), 35)
local zoom = Kit.make("UIScale", {}, panel)
local function fit()
local s = gui.AbsoluteSize
if s.X > 50 and s.Y > 50 then zoom.Scale = math.clamp(math.min(s.X, s.Y) / 390, 0.9, PC.on and 1 or 1.6) end
end
conns[1] = gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
local spin = Kit.spinner(panel, 14, 13, 28)
local title = text(panel, "กำลังหาห้องให้", 54, 9, 180, 18, 14, { Font = Enum.Font.GothamBlack })
Kit.glow(text(panel, "ล็อบบี้", 214, 9, 58, 18, 11, { Font = Enum.Font.GothamBold, TextColor3 = c.white, TextXAlignment = Enum.TextXAlignment.Right }), 0)
local info = text(panel, "เปิดหน้าเลือกห้อง...", 54, 28, 218, 30, 12, { TextColor3 = c.dim, TextWrapped = true,
TextYAlignment = Enum.TextYAlignment.Top })
local bars = {}
for i, name in ipairs({ "เปิดหน้า", "โรลเพลย์", "เรียงห้อง", "เข้าห้อง" }) do
local x = 14 + (i - 1) * 65
local fill = Kit.frame(Kit.frame(panel, x, 64, 61, 4, c.white, 0.86, 2), 0, 0, 61, 4, c.white, 1, 2)
Kit.glow(fill, 0)
bars[i] = { fill = fill, label = text(panel, name, x - 4, 71, 69, 14, 11, { TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = c.faint }) }
end
local function step(n)
for i, b in ipairs(bars) do
b.fill.BackgroundTransparency = i <= n and 0 or 1
b.label.TextColor3 = i == n and c.text or c.faint
end
end
local function say(t)
if #log < 600 then log[#log + 1] = os.date("%X ") .. t end
info.Text = t
end


local function browser() return pg:FindFirstChild("SaimaiRoomBrowser") end
local function page()
local b = browser()
local s = b and b:FindFirstChild("Scroll")
return s and s:FindFirstChild("Page")
end
local function find(root, ...)
for _, name in ipairs({ ... }) do root = root and root:FindFirstChild(name) end
return root
end
local function texts(root)
local out = {}
for _, d in ipairs(root and root:GetDescendants() or {}) do
if d:IsA("TextLabel") or d:IsA("TextButton") then out[#out + 1] = d.Text end
end
return out
end

local function readRooms()
local list = {}
local rooms = find(page(), "Rooms")
for _, card in ipairs(rooms and rooms:GetChildren() or {}) do
local join = card:FindFirstChild("JoinButton")
if join then
local id, story
for _, t in ipairs(texts(card)) do
id = id or tonumber(t:match("^RP #0*(%d+)"))
if t:find("สตอรี่", 1, true) or t:lower():find("story", 1, true) then story = true end
end
local count
for _, t in ipairs(texts(find(card, "FillRing"))) do count = count or tonumber(t:match("^(%d+)$")) end
local label = join:FindFirstChildWhichIsA("TextLabel", true)
local at = card.AbsolutePosition
if id and count then
list[#list + 1] = { id = id, count = count, story = story, join = join, label = label and label.Text or "",
open = join.Active ~= false and label ~= nil and label.Text == "เข้าร่วม", x = at.X, y = at.Y }
end
end
end
table.sort(list, function(a, b)
if a.y ~= b.y then return a.y < b.y end
return a.x < b.x
end)
return list
end
local function sorted(list)
for i = 2, #list do
if list[i].count < list[i - 1].count then return false end
end
return #list > 1
end
local function waitFor(my, sec, cond)
local t = os.clock()
while run == my and os.clock() - t < sec do
local ok, v = pcall(cond)
if ok and v then return v end
task.wait(0.2)
end
return nil
end


local good = 1
local function wayOf(n) return (good + (n or 1) - 2) % 3 + 1 end
local function press(from, n)
local function now() if type(from) == "function" then return from() end return from end
local btn = now()
if not btn then return end
local way = wayOf(n)
if way == 1 and firesignal then
task.spawn(pcall, firesignal, btn.Activated)
return
elseif way == 1 and getconnections then
for _, c in ipairs(getconnections(btn.Activated)) do task.spawn(pcall, function() c:Fire() end) end
return
end
pcall(function()
local scroll = browser():FindFirstChild("Scroll")
for _ = 1, 3 do
local mid = btn.AbsolutePosition.Y + btn.AbsoluteSize.Y / 2
local top, tall = scroll.AbsolutePosition.Y, scroll.AbsoluteSize.Y
if mid >= top + 15 and mid <= top + tall - 15 then break end
scroll.CanvasPosition = Vector2.new(0, math.max(0, scroll.CanvasPosition.Y + mid - top - tall / 2))
task.wait(0.2)
btn = now() or btn
end
local at = btn.AbsolutePosition + btn.AbsoluteSize / 2 + game:GetService("GuiService"):GetGuiInset()
local input = game:GetService("VirtualInputManager")
gui.Enabled = false
if way == 3 then
PC.mouse(input, at.X, at.Y, true)
task.wait(0.06)
PC.mouse(input, at.X, at.Y, false)
else
PC.touch(input, 6, 0, at.X, at.Y)
task.wait(0.06)
PC.touch(input, 6, 2, at.X, at.Y)
end
end)
gui.Enabled = true
end


local answer, moving
local remote = RS:FindFirstChild("SaimaiRoomRemote")
if remote then
conns[#conns + 1] = remote.OnClientEvent:Connect(function(kind, data)
if type(kind) == "table" then kind, data = kind.kind or kind.type, kind end
if kind == "rpError" or kind == "rpRetry" then answer = { kind = kind, data = type(data) == "table" and data or {} } end
local out = {}
for k, v in pairs(type(data) == "table" and data or {}) do
out[#out + 1] = tostring(k) .. "=" .. (type(v) == "table" and "{" .. #v .. "}" or tostring(v))
if #out >= 12 then break end
end
if #log < 400 then log[#log + 1] = os.date("%X ") .. "IN " .. tostring(kind) .. " " .. table.concat(out, ", ") end
end)
end
pcall(function()
conns[#conns + 1] = game:GetService("TeleportService").TeleportInitFailed:Connect(function(who, result, msg)
if who == lp then answer, moving = { kind = "teleport", data = { message = tostring(result) .. " " .. tostring(msg) } }, nil end
end)
end)
pcall(function()
conns[#conns + 1] = lp.OnTeleport:Connect(function(state)
if tostring(state):find("Failed", 1, true) then
answer, moving = { kind = "teleport", data = { message = "ย้ายแมพไม่สำเร็จ" } }, nil
else
moving = moving or os.clock()
end
end)
end)
pcall(function()
conns[#conns + 1] = lp.Idled:Connect(function()
pcall(function()
local vu = game:GetService("VirtualUser")
vu:CaptureController()
vu:ClickButton2(Vector2.new())
end)
end)
end)


local function attempt(my)
local function live() return run == my end

local t, nextOpen = os.clock(), 0
while live() and not (page() and browser().Enabled) do
local now = os.clock()
if now >= nextOpen and (page() or now - t > 3) then
nextOpen = now + 3
local open = find(RS, "SaimaiUI", "OpenServerSelect")
if open then pcall(function() open:Fire() end) end
end
if page() and now - t > 7 then browser().Enabled = true end
if now - t > 45 then return "หน้าเลือกห้องยังไม่ขึ้น" end
info.Text = ("รอหน้าเลือกห้อง... %d วิ"):format(now - t)
task.wait(0.2)
end
if not live() then return end


step(2)
local rp = find(page(), "Roleplay")
local pill = rp and find(rp, "ModePill")
local function ready() return #readRooms() > 0 end
for n = 1, 5 do
if ready() or not live() then break end
say("เลือกโหมดโรลเพลย์..." .. (n > 1 and " ครั้งที่ " .. n or ""))
local function asking() return pill ~= nil and pill.Text:find("กำลัง", 1, true) ~= nil end
if not asking() then
press(rp, n)
if waitFor(my, 2, function() return ready() or asking() end) then good = wayOf(n) end
end

waitFor(my, asking() and 15 or 1, function() return ready() or not asking() end)
waitFor(my, 1, ready)
end
if not live() then return end
if not ready() then return "ห้องโรลเพลย์ยังไม่ขึ้น (" .. (pill and pill.Text or "?") .. ")" end


step(3)
local bar = find(page(), "Toolbar")
for n = 1, 3 do
local on = false
for _, d in ipairs(bar and bar:GetChildren() or {}) do
if d:IsA("TextLabel") and d.Text:find("แก๊ง / ครอบครัว", 1, true) then on = true end
end
if not on then break end
press(find(bar, "StoryFilter"), n)
task.wait(0.8)
end
local free = find(bar, "Segmented", "Row", "free")
for n = 1, 3 do
if not free or not live() or sorted(readRooms()) then break end
say("เรียงห้องคนน้อยขึ้นก่อน...")
press(free, n)
if waitFor(my, 2.5, function() return sorted(readRooms()) end) then good = wayOf(n) end
end


local bad, old = {}, Net.lastRoom()
if old then bad[old] = true end
for id in pairs(Net.badRooms()) do bad[tonumber(id)] = true end
local function choices(list)
local out = {}
for _, r in ipairs(list) do
if r.open and not r.story and not bad[r.id] then out[#out + 1] = r end
end
table.sort(out, function(a, b)
if a.count ~= b.count then return a.count < b.count end
return a.id < b.id
end)
return out
end
local function load()
for _ = 1, 9 do
local list = readRooms()
if #choices(list) >= 5 and sorted(list) then return end
local more = find(page(), "More")
if not live() or not (more and more.Visible) then return end
for n = 1, 2 do
press(more, n)
if waitFor(my, 2, function() return #readRooms() > #list end) then
good = wayOf(n)
break
end
end
if #readRooms() <= #list then return end
end
end


local pressedAt = 0
for try = 1, 6 do
while live() and os.clock() - pressedAt < 2.6 do task.wait(0.1) end
load()
if not live() then return end
local list = readRooms()
local pick = choices(list)
if try == 1 then
local story = 0
for _, r in ipairs(list) do
if r.story then story = story + 1 end
end
log[#log + 1] = ("อ่านได้ %d ห้อง สตอรี่ %d เข้าได้ %d เรียงแล้ว=%s"):format(#list, story, #pick, tostring(sorted(list)))
for i = 1, math.min(10, #list) do
local r = list[i]
log[#log + 1] = ("  #%d คน %d สตอรี่=%s ปุ่ม=%s"):format(r.id, r.count, tostring(r.story == true), r.label)
end
end
if #pick == 0 then return "ตอนนี้ไม่มีห้องที่เข้าได้" end

local same = {}
for _, r in ipairs(pick) do if r.count == pick[1].count then same[#same + 1] = r end end
local room = same[math.random(#same)]
local function button()
for _, r in ipairs(readRooms()) do if r.id == room.id then return r.join end end
return nil
end
step(4)
say(("เข้าห้อง #%d (%d คน)"):format(room.id, room.count))
pcall(function() writefile("Saimai_Room_" .. Net.id .. ".txt", tostring(room.id)) end)
Net.arm()
answer, moving = nil, nil
local n, got = 1, nil
Boot.jump = os.clock()
press(button, 1)
pressedAt = os.clock()
local untilAt = os.clock() + 10
while live() do
if answer and answer.kind == "rpRetry" then
untilAt = os.clock() + (tonumber(answer.data.seconds) or 5) + 25
say(("เกมกำลังลองเข้าห้อง #%d ซ้ำให้เอง..."):format(room.id))
answer = nil
elseif answer then
got = answer
break
end
if moving and untilAt < moving + 90 then
untilAt = moving + 90
say(("กำลังย้ายเข้าห้อง #%d..."):format(room.id))
end
if os.clock() > untilAt then
if n >= 3 or moving then break end
n = n + 1
press(button, n)
pressedAt = os.clock()
untilAt = pressedAt + 7
end
task.wait(0.2)
end
if not live() then return end
bad[room.id] = true
say(("ห้อง #%d เข้าไม่ได้: %s"):format(room.id, got and tostring(got.data.message or got.data.reason or got.kind) or "เกมไม่ตอบ"))
Net.clear()
if got and got.kind == "teleport" then Net.arm(true) end
task.wait(0.5)
end
return "ลองหลายห้องแล้วยังเข้าไม่ได้"
end

local searching, toggle, toggleText = false, nil, nil
local function mark(on)
searching = on
spin(on)
title.Text = on and "กำลังหาห้องให้" or "หยุดอยู่"
toggleText.Text = on and "หยุด" or "เริ่มหา"
end
local function go()
run = run + 1
local my = run
mark(true)
task.spawn(function()
local round = 0
while run == my do
round = round + 1
step(1)
local ok, why = pcall(attempt, my)
if run ~= my then return end
why = ok and why or "พลาด: " .. tostring(why)
log[#log + 1] = os.date("%X ") .. "รอบ " .. round .. ": " .. tostring(why)
pcall(function() writefile("JoinRoom.txt", table.concat(log, "\n")) end)
pcall(function() press(find(page(), "Header", "Right", "Refresh"), 1) end)
for left = math.min(3 + round, 15), 1, -1 do
info.Text = ("%s\nหาใหม่เองในอีก %d วิ (รอบที่ %d)"):format(tostring(why), left, round)
task.wait(1)
if run ~= my then return end
end
end
end)
end
toggle, toggleText = Kit.button(panel, "หยุด", 14, 96, 82, 28, "main", function()
if searching then
run = run + 1
mark(false)
say("หยุดแล้ว กดเริ่มหาเมื่อพร้อม")
else
go()
end
end)
Kit.button(panel, "คัดลอก log", 101, 96, 82, 28, "glass", function()
local out = table.concat(log, "\n") .. "\n— หลุด/เข้าใหม่ —\n" .. table.concat(Boot.log, "\n")
pcall(writefile, "JoinRoom.txt", out)
local copy = setclipboard or toclipboard
info.Text = (copy and pcall(copy, out)) and "คัดลอกแล้ว วางส่งได้เลย" or "คัดลอกไม่ได้ เปิดไฟล์ JoinRoom.txt แทน"
end)
genv.JoinRoomStop = function()
run = run + 1
for _, con in ipairs(conns) do con:Disconnect() end
for _, con in ipairs(Kit.conns) do con:Disconnect() end
spin(false)
gui:Destroy()
end
Kit.button(panel, "ปิด", 188, 96, 82, 28, "danger", function()
Boot.quit("กดปิดในล็อบบี้")
genv.JoinRoomStop()
end)

local function back(t)
say(t)
pcall(function() writefile("JoinRoom.txt", table.concat(log, "\n")) end)
end

Boot.onLost = function(t, code)
if not gui.Parent then return end
run = run + 1
spin(true)
searching, title.Text = false, "หลุด กำลังกลับ"
back(Kit.cutText(t, 90))
end
Boot.onTell = function(t) if gui.Parent then say(t) end end
Boot.up, Boot.pulse = os.clock(), os.clock()
task.spawn(function()
local from = os.clock()
while gui.Parent do
Boot.pulse = os.clock()
if not searching or Boot.leaving then from = os.clock() end
if os.clock() - from > 360 then
from = os.clock()
Boot.leave("อยู่ล็อบบี้ 6 นาทีแล้วเข้าห้องไม่ได้", nil, true)
end
task.wait(1)
end
end)
go()
task.spawn(function()
local http = (syn and syn.request) or http_request or request
local share = true -- ส่งสถานะเข้าเว็บเสมอ (ใช้ตรวจคีย์) ปิดไม่ได้
if not (http and share) then return end
local function data(status, on, off)
return { id = tostring(lp.UserId), name = lp.Name, v = Kit.VERSION, place = "lobby", status = status, note = off and "" or info.Text,
on = on, off = off, bad = Net.out == true, sw = not Net.halted() }
end
Net.feed(function() return gui.Parent ~= nil end, http, function()
local doing = Net.out and "โดนออกจากเกม ต้องเข้าเอง" or Net.leaving and "เน็ตหลุด กำลังกลับล็อบบี้"
or searching and "อยู่ล็อบบี้ กำลังหาห้อง" or "อยู่ล็อบบี้ หยุดหาห้องไว้"
return doing, function() return data(doing, searching or Net.out == true or Net.leaving == true, false) end, tostring(Net.out) .. tostring(searching)
end, nil, function(cmd)
if type(cmd.sw) ~= "table" or not cmd.sw.n then return end
local n, on = tostring(cmd.sw.n), cmd.sw.on == true
if Net.sw.n ~= n then
Net.power(on, n)
pcall(function()
local saved = HttpService:JSONDecode(readfile("Saimai_Config.json"))
saved.auto = on
writefile("Saimai_Config.json", HttpService:JSONEncode(saved))
end)
end
Net.report("sw", { n = n, on = Net.sw.on })
end)
if Net.web ~= "" and genv.SaimaiGen == gen then Net.push(http, data("ปิดสคริปต์", false, true)) end
end)
end
lobby()
return
end
if genv.JoinRoomStop then pcall(genv.JoinRoomStop) end
do
local t = os.clock()
pcall(function() Kit.theme(HttpService:JSONDecode(readfile("Saimai_Config.json")).theme) end)
pcall(Kit.boot, "กำลังรอเกมโหลด")
for i, name in ipairs({ "RPSet2", "SaimaiVending", "SaimaiFarmSell", "VehicleGarageAction" }) do
while not RS:FindFirstChild(name) and os.clock() - t < 40 do
pcall(Kit.boot, ("กำลังรอเกมโหลด %d/4  ·  %d วิ"):format(i, os.clock() - t))
task.wait(0.2)
end
end
local set = RS:FindFirstChild("RPSet2")
while set and not (set:FindFirstChild("Push") and set:FindFirstChild("Request")) and os.clock() - t < 40 do task.wait(0.2) end
end

if gen ~= genv.SaimaiGen then pcall(Kit.boot) return end


local DEST = {
{ key = "fish", label = "🎣 จุดตกปลา", x = 7123.21, y = 637.00, z = -152.72 },
{ key = "sell", label = "฿ Economy (ขายของ)", x = 4630.2, y = 637.20, z = -397.0 },

{ key = "fish", label = "ตู้สำรอง 1", x = 5259.2, y = 637.0, z = -535.7, vend = Vector3.new(5253.5, 637.1, -410.0) },
{ key = "fish", label = "ตู้สำรอง 2", x = 6538.1, y = 637.0, z = -543.6, vend = Vector3.new(6541.2, 637.1, -332.1) },
}


local RECORD_FILE_PREFIX = "Saimai_Route_"

local savedRoutes = {}
local function routeFile(key) return RECORD_FILE_PREFIX .. key .. ".json" end

local function loadRoute(key)
local ok, raw = pcall(readfile, routeFile(key))
if not ok or type(raw) ~= "string" then return nil end
local ok2, data = pcall(HttpService.JSONDecode, HttpService, raw)
if not ok2 or type(data) ~= "table" or #data < 2 then return nil end
local pts = table.create(#data)
for i, p in ipairs(data) do
pts[i] = Vector3.new(p[1], p[2], p[3])
end
return pts
end


local POUND_ROUTES = {
{
{6495.5,635.4,-251.8}, {6502.4,635.4,-250.9}, {6510.3,635.4,-249.9}, {6517.6,635.4,-248.9}, {6525.6,635.4,-247.9},
{6533.5,635.4,-246.9}, {6541.0,635.4,-245.9}, {6549.4,635.4,-245.1}, {6557.9,635.4,-244.6}, {6565.7,635.4,-244.2},
{6573.9,635.4,-243.9}, {6582.5,635.4,-243.5}, {6589.7,635.4,-243.2}, {6596.8,635.4,-242.8}, {6604.4,635.4,-242.5},
{6612.8,635.4,-242.1}, {6621.4,635.4,-241.7}, {6630.0,635.4,-241.3}, {6638.5,635.4,-240.9}, {6646.8,635.4,-240.5},
{6655.1,635.4,-240.0}, {6663.2,635.4,-239.6}, {6671.2,635.4,-239.2}, {6679.1,635.4,-238.9}, {6686.9,635.4,-238.9},
{6694.5,635.4,-239.5}, {6701.7,635.5,-241.3}, {6708.3,635.5,-244.1}, {6715.1,635.5,-248.9}, {6720.4,635.5,-254.7},
{6724.1,635.5,-261.6}, {6726.3,635.5,-269.4}, {6727.6,635.5,-277.3}, {6728.8,635.4,-285.1}, {6729.8,635.4,-292.6},
{6730.4,635.4,-300.0}, {6729.8,635.5,-307.0}, {6728.1,635.4,-314.5}, {6726.3,635.4,-321.7}, {6724.6,635.4,-328.7},
{6722.8,635.4,-336.1}, {6721.2,635.4,-343.3}, {6719.8,635.4,-350.8}, {6718.9,635.4,-358.0}, {6717.9,635.4,-365.4},
{6716.8,635.4,-372.9}, {6715.8,635.4,-380.3}, {6714.8,635.4,-387.4}, {6714.2,635.4,-394.7}, {6714.7,635.4,-401.9},
{6715.1,635.4,-409.1}, {6715.6,635.4,-416.8}, {6716.0,635.4,-423.9}, {6716.5,635.4,-431.4}, {6717.0,635.4,-438.6},
{6717.5,635.4,-446.1}, {6717.9,635.4,-453.2}, {6718.4,635.4,-460.5}, {6718.9,635.4,-467.9}, {6719.4,635.4,-475.2},
{6719.9,635.4,-482.2}, {6720.4,635.4,-489.3}, {6720.9,635.4,-496.5}, {6721.4,635.4,-503.6}, {6721.9,635.4,-510.8},
{6721.7,635.4,-518.1}, {6718.6,635.4,-525.1}, {6712.4,635.4,-529.2}, {6705.1,635.4,-530.2}, {6697.9,635.4,-531.1},
{6690.6,635.4,-532.0}, {6683.4,635.4,-532.9}, {6676.4,635.4,-533.8}, {6669.3,635.4,-534.7}, {6661.7,635.4,-535.7},
{6654.2,635.4,-536.4}, {6646.8,635.4,-536.2}, {6639.6,635.4,-536.0}, {6632.5,635.4,-535.8}, {6625.4,635.4,-535.7},
{6618.3,635.4,-535.5},
},
{
{4874.9,635.6,-1422.6}, {4881.8,635.6,-1424.1}, {4888.4,635.6,-1427.4}, {4894.9,635.6,-1430.5}, {4901.6,635.6,-1433.8},
{4908.3,635.6,-1436.9}, {4915.4,635.6,-1439.5}, {4923.0,635.6,-1440.2}, {4930.0,635.6,-1438.1}, {4935.4,635.5,-1433.4},
{4940.1,635.4,-1427.8}, {4944.8,635.4,-1422.3}, {4949.3,635.4,-1416.6}, {4951.8,635.4,-1409.6}, {4952.8,635.4,-1402.4},
{4954.0,635.4,-1395.4}, {4955.2,635.4,-1388.3}, {4956.4,635.4,-1380.7}, {4957.5,635.4,-1373.6}, {4958.6,635.4,-1365.9},
{4959.3,635.4,-1358.2}, {4959.5,635.4,-1349.6}, {4959.6,635.4,-1341.9}, {4959.7,635.4,-1334.8}, {4959.8,635.4,-1327.2},
{4959.9,635.4,-1318.8}, {4960.0,635.4,-1310.4}, {4960.1,635.4,-1301.5}, {4960.1,635.4,-1292.3}, {4960.2,635.4,-1285.1},
{4960.3,635.5,-1276.6}, {4960.4,635.8,-1268.4}, {4960.5,636.5,-1260.0}, {4960.7,637.3,-1251.3}, {4960.8,638.1,-1242.8},
{4960.8,638.9,-1235.3}, {4960.9,639.8,-1228.3}, {4961.0,641.3,-1219.2}, {4961.0,642.7,-1211.8}, {4961.1,644.2,-1203.5},
{4961.1,645.6,-1196.4}, {4961.1,647.3,-1188.5}, {4961.1,649.5,-1179.9}, {4961.1,651.8,-1171.7}, {4961.1,654.2,-1163.4},
{4961.0,656.3,-1155.5}, {4960.9,658.4,-1146.8}, {4960.8,660.3,-1137.0}, {4960.4,661.6,-1128.5}, {4959.9,662.6,-1121.5},
{4959.0,664.0,-1112.0}, {4958.1,665.0,-1103.2}, {4957.3,665.6,-1095.8}, {4956.3,666.2,-1085.9}, {4955.2,666.8,-1076.8},
{4953.9,667.3,-1065.9}, {4952.7,667.3,-1055.7}, {4951.4,667.1,-1045.5}, {4950.4,666.8,-1036.1}, {4949.7,666.7,-1028.3},
{4949.1,666.6,-1017.9}, {4948.7,666.6,-1007.4}, {4948.5,666.6,-997.7}, {4948.4,666.6,-989.7}, {4948.5,666.6,-979.1},
{4948.7,666.6,-968.4}, {4948.9,666.6,-961.3}, {4949.1,666.6,-954.2}, {4949.3,666.6,-947.0}, {4949.7,666.6,-936.2},
{4949.9,666.6,-929.0}, {4950.2,666.6,-921.8}, {4950.5,666.5,-911.9}, {4950.8,666.2,-903.7}, {4951.0,665.8,-896.5},
{4951.3,665.1,-889.2}, {4951.5,664.3,-882.0}, {4951.8,663.4,-874.7}, {4952.0,662.3,-867.4}, {4952.3,661.1,-860.2},
{4952.5,659.7,-853.0}, {4952.7,658.2,-845.8}, {4953.0,656.7,-838.6}, {4953.4,654.4,-827.8}, {4953.8,651.9,-818.0},
{4954.1,649.7,-810.0}, {4954.3,647.7,-802.9}, {4954.6,645.7,-795.9}, {4954.9,643.8,-788.8}, {4955.2,641.7,-778.0},
{4955.4,640.5,-770.8}, {4955.8,638.8,-759.9}, {4956.0,637.5,-749.9}, {4956.3,636.9,-742.6}, {4956.5,636.3,-734.4},
{4956.7,635.7,-727.1}, {4957.0,635.3,-719.8}, {4957.3,634.9,-709.7}, {4957.5,634.8,-702.5}, {4957.8,634.9,-694.4},
{4958.0,634.9,-687.1}, {4958.2,635.0,-680.0}, {4958.5,635.0,-669.2}, {4958.7,635.1,-662.1}, {4959.1,635.1,-651.4},
{4959.4,635.1,-640.9}, {4959.8,635.1,-631.0}, {4960.2,635.1,-621.8}, {4960.7,635.2,-613.1}, {4961.1,635.3,-605.7},
{4961.7,635.4,-597.7}, {4962.2,635.4,-588.7}, {4962.6,635.4,-581.3}, {4963.1,635.4,-573.9}, {4963.5,635.4,-566.9},
{4963.9,635.4,-559.4}, {4962.6,635.4,-552.4}, {4958.1,635.4,-546.9}, {4951.7,635.4,-544.1}, {4945.1,635.4,-541.6},
{4937.8,635.4,-541.1}, {4931.1,635.5,-544.2}, {4924.9,635.4,-548.1}, {4918.4,635.4,-550.8}, {4911.2,635.4,-552.1},
{4904.1,635.4,-553.5}, {4896.5,635.4,-555.0}, {4888.6,635.4,-556.5}, {4881.4,635.4,-558.0}, {4873.6,635.4,-559.3},
{4865.0,635.4,-560.2}, {4857.9,635.5,-560.4}, {4849.5,635.4,-560.3}, {4841.6,635.4,-560.0}, {4834.2,635.4,-559.5},
{4826.1,635.4,-558.6}, {4817.9,635.4,-556.6}, {4809.7,635.4,-553.7}, {4802.5,635.4,-550.9}, {4795.1,635.4,-547.8},
{4787.8,635.4,-544.8}, {4780.6,635.4,-541.8}, {4773.1,635.4,-538.7}, {4766.1,635.4,-535.8}, {4759.6,635.4,-533.0},
{4752.6,635.4,-529.7}, {4745.6,635.4,-525.9}, {4740.1,635.4,-521.2}, {4736.6,635.5,-514.7},
},
}
savedRoutes.pounds = {}
do
for _, r in ipairs(POUND_ROUTES) do
local pts = {}
for i, v in ipairs(r) do pts[i] = Vector3.new(v[1], v[2], v[3]) end
table.insert(savedRoutes.pounds, pts)
end

function savedRoutes.cutIn(join, route)
local rem = { [#route] = 0 }
for j = #route - 1, 1, -1 do rem[j] = rem[j + 1] + (route[j + 1] - route[j]).Magnitude end
local pre, best, ci, cj = 0, math.huge, nil, nil
for i, a in ipairs(join) do
if i > 1 then pre = pre + (a - join[i - 1]).Magnitude end
for j, b in ipairs(route) do
local d = (a - b).Magnitude
if d <= 45 and math.abs(a.Y - b.Y) < 8 and pre + d * 1.5 + rem[j] < best then
best, ci, cj = pre + d * 1.5 + rem[j], i, j
end
end
end
if not ci then
local bd = math.huge
for j, b in ipairs(route) do
local d = (b - join[#join]).Magnitude
if d < bd then cj, bd = j, d end
end
return join, cj
end
local out = {}
for i = 1, ci do out[i] = join[i] end
return out, cj
end

function savedRoutes.fromPound(pos, radius)
local best, at, dist = nil, 1, radius or 200
for _, r in ipairs(savedRoutes.pounds) do
for i, v in ipairs(r) do
if (v - pos).Magnitude < dist then best, at, dist = r, i, (v - pos).Magnitude end
end
end
if not best then return nil end
local out = {}
for i = at, #best do out[#out + 1] = best[i] end
return out
end
end


local EMBEDDED_ROUTES = {
sell = {{7130.1,635.4,-290.8},{7123,635.4,-289.8},{7116.8,635.5,-285.3},{7112.6,635.4,-279.5},{7108.2,635.4,-273.8},{7102.9,635.4,-268.7},{7095.6,635.4,-264.6},{7088.9,635.4,-262.3},{7082.1,635.4,-260.2},{7074.2,635.4,-258},{7066.9,635.4,-255.9},{7058.8,635.4,-253.6},{7051,635.4,-251.3},{7044.2,635.4,-249.4},{7036.7,635.4,-247.3},{7029.4,635.4,-245.2},{7022.4,635.4,-243.2},{7014.6,635.4,-240.9},{7006.6,635.4,-238.7},{6998.2,635.4,-236.6},{6989,635.4,-234.7},{6980,635.4,-233.7},{6971.3,635.4,-233.4},{6964.2,635.4,-233.5},{6957,635.4,-233.6},{6949.6,635.4,-233.9},{6941.5,635.4,-234.3},{6934.4,635.4,-234.7},{6926.6,635.4,-235.2},{6918.7,635.4,-235.8},{6910.7,635.4,-236.4},{6902.4,635.4,-237},{6893.4,635.4,-237.7},{6884.9,635.4,-238.3},{6876.3,635.4,-238.9},{6867.5,635.4,-239.6},{6859.3,635.4,-240.2},{6849.5,635.4,-240.9},{6840.3,635.4,-241.6},{6831,635.4,-242.3},{6821.5,635.4,-242.9},{6812.7,635.4,-243.4},{6805.4,635.4,-243.7},{6796.4,635.4,-244},{6786.5,635.4,-244.2},{6779,635.4,-244.4},{6769.8,635.4,-244.5},{6762.2,635.4,-244.7},{6752.9,635.4,-244.9},{6741.8,635.4,-245.2},{6732.3,635.4,-245.4},{6721.9,635.4,-245.5},{6714,635.4,-245.6},{6704.4,635.4,-245.7},{6696.5,635.4,-245.7},{6689.5,635.4,-245.7},{6682.4,635.4,-245.7},{6672.7,635.4,-245.8},{6665.5,635.4,-245.8},{6657.5,635.4,-245.9},{6650.4,635.4,-246.1},{6640.5,635.4,-246.3},{6632.4,635.4,-246.5},{6625.2,635.4,-246.7},{6618,635.4,-246.9},{6607.2,635.4,-247.4},{6600,635.4,-247.7},{6589.1,635.4,-248.1},{6580.9,635.4,-248.5},{6570,635.4,-248.9},{6562.7,635.4,-249.3},{6552.7,635.4,-249.8},{6545.4,635.4,-250.1},{6537.2,635.4,-250.6},{6529.9,635.4,-251},{6521.6,635.4,-251.4},{6512.5,635.4,-251.8},{6501.5,635.4,-252.1},{6491.4,635.4,-252.2},{6482.2,635.4,-252.2},{6473.9,635.4,-252.2},{6466.6,635.4,-252.2},{6457.4,635.4,-252.2},{6450.1,635.4,-252.1},{6442.7,635.4,-252},{6434.5,635.4,-251.9},{6426.2,635.4,-251.8},{6418.9,635.4,-251.7},{6407.9,635.4,-251.6},{6400.5,635.4,-251.5},{6391.3,635.4,-251.3},{6382.2,635.4,-251.1},{6373,635.4,-250.9},{6365.6,635.4,-250.7},{6357.4,635.4,-250.4},{6347.3,635.4,-250.2},{6340,635.4,-250},{6332.6,635.4,-249.8},{6324.4,635.4,-249.6},{6316.1,635.4,-249.4},{6306.9,635.4,-249.2},{6298.7,635.4,-249},{6290.4,635.4,-248.8},{6283.1,635.4,-248.6},{6274.8,635.4,-248.4},{6264.7,635.4,-248.2},{6256.5,635.4,-247.9},{6249.1,635.4,-247.7},{6239,635.4,-247.4},{6230.8,635.4,-247.2},{6223.4,635.4,-246.9},{6214.2,635.4,-246.7},{6206.9,635.4,-246.5},{6196.8,635.4,-246.2},{6186.7,635.4,-245.9},{6179.4,635.4,-245.7},{6170.2,635.4,-245.4},{6160.1,635.4,-245.1},{6150.9,635.4,-244.9},{6140.8,635.4,-244.6},{6129.8,635.4,-244.3},{6119.7,635.4,-244.1},{6106,635.4,-243.7},{6095.9,635.4,-243.4},{6088.5,635.4,-243.2},{6077.5,635.4,-242.9},{6067.4,635.4,-242.6},{6057.3,635.4,-242.3},{6049.1,635.4,-242.1},{6041.7,635.4,-241.8},{6032.6,635.4,-241.5},{6025.2,635.4,-241.3},{6017,635.4,-240.9},{6009.6,635.4,-240.6},{6002.3,635.4,-240.4},{5995,635.4,-240},{5986.7,635.4,-239.6},{5976.6,635.4,-239.1},{5969.3,635.4,-238.7},{5962,635.4,-238.3},{5953.7,635.4,-237.8},{5943.6,635.4,-237.2},{5933.6,635.4,-236.7},{5924.4,635.4,-236.1},{5914.3,635.4,-235.5},{5907,635.4,-235.1},{5899.7,635.4,-234.6},{5889.6,635.4,-233.9},{5880.4,635.4,-233.3},{5870.3,635.4,-232.7},{5863,635.4,-232.2},{5854.8,635.4,-231.7},{5847.4,635.4,-231.2},{5839.2,635.4,-230.6},{5829.1,635.4,-230},{5821.8,635.4,-229.5},{5813.5,635.4,-229},{5806.2,635.4,-228.6},{5795.2,635.4,-227.9},{5787,635.4,-227.3},{5775.1,635.4,-226.5},{5763.2,635.4,-225.6},{5755,635.4,-225},{5744.9,635.4,-224.2},{5737.6,635.4,-223.6},{5728.4,635.4,-222.7},{5721.1,635.4,-222.1},{5711.1,635.4,-221.2},{5701,635.4,-220.2},{5693.7,635.4,-219.5},{5686.4,635.4,-218.8},{5679.1,635.4,-218},{5671.8,635.4,-217.2},{5662.7,635.4,-216.2},{5653.5,635.4,-215.4},{5646.2,635.4,-214.8},{5638,635.4,-214.3},{5627.9,635.4,-213.8},{5620.6,635.4,-213.5},{5613.3,635.4,-213.2},{5605,635.4,-212.9},{5595.9,635.4,-212.6},{5587.6,635.4,-212.4},{5580.3,635.4,-212.1},{5569.3,635.4,-211.8},{5561.9,635.4,-211.5},{5551.8,635.4,-211.2},{5543.6,635.4,-210.9},{5532.6,635.4,-210.6},{5522.5,635.4,-210.3},{5514.2,635.4,-210},{5506.9,635.4,-209.9},{5499.6,635.4,-209.7},{5488.5,635.4,-209.5},{5478.4,635.4,-209.4},{5470.2,635.4,-209.5},{5458.3,635.4,-209.7},{5448.2,635.4,-210},{5438.1,635.4,-210.3},{5430.7,635.4,-210.6},{5423.4,635.4,-210.9},{5415.2,635.4,-211.3},{5407.8,635.4,-211.6},{5400.5,635.4,-211.9},{5389.5,635.4,-212.4},{5379.4,635.4,-212.8},{5372.1,635.4,-213.1},{5364.7,635.4,-213.5},{5356.5,635.4,-213.8},{5345.5,635.4,-214.2},{5335.4,635.4,-214.5},{5328,635.4,-214.8},{5320.7,635.4,-215},{5313.4,635.4,-215.2},{5306,635.4,-215.4},{5298.7,635.4,-215.6},{5291.4,635.4,-215.7},{5284,635.4,-215.9},{5274,635.4,-216.2},{5265.7,635.4,-216.3},{5257.5,635.4,-216.4},{5250.1,635.4,-216.5},{5240,635.4,-216.6},{5232.7,635.4,-216.7},{5225.4,635.4,-216.7},{5218,635.4,-216.7},{5210.7,635.4,-216.7},{5202.4,635.4,-216.8},{5192.4,635.4,-216.7},{5185,635.4,-216.7},{5177.7,635.4,-216.6},{5170.3,635.4,-216.6},{5163,635.4,-216.5},{5155.6,635.4,-216.4},{5148.3,635.4,-216.4},{5140.9,635.4,-216.3},{5133.6,635.4,-216.3},{5126.3,635.4,-216.2},{5118.9,635.4,-216.2},{5111.6,635.4,-216.1},{5104.2,635.4,-216.1},{5096.9,635.4,-216},{5089.5,635.4,-216},{5082.2,635.4,-215.9},{5074.9,635.4,-215.9},{5067.5,635.4,-215.8},{5060.2,635.4,-215.8},{5052.8,635.4,-215.8},{5045.5,635.4,-215.8},{5038.1,635.4,-215.8},{5030.8,635.4,-215.7},{5023.4,635.4,-215.7},{5016.1,635.4,-215.7},{5008.8,635.4,-215.7},{5001.4,635.4,-215.7},{4994.1,635.4,-215.7},{4986.7,635.4,-215.7},{4979.4,635.4,-215.7},{4972,635.4,-215.7},{4964.7,635.4,-215.7},{4957.4,635.4,-215.7},{4950,635.4,-215.7},{4939.9,635.4,-215.7},{4932.6,635.4,-215.7},{4925.2,635.4,-215.7},{4917.9,635.4,-215.7},{4910.5,635.4,-215.7},{4902.3,635.4,-215.7},{4895,635.4,-215.8},{4884.9,635.4,-215.8},{4876.7,635.4,-215.8},{4869.5,635.4,-215.9},{4862.2,635.4,-215.9},{4855,635.4,-215.9},{4844.2,635.4,-215.9},{4837,635.4,-215.9},{4829.9,635.4,-216},{4822.8,635.4,-216},{4812.7,635.4,-216},{4804.1,635.4,-216.1},{4794.5,635.4,-216.1},{4786,635.4,-216.2},{4777.5,635.4,-216.2},{4769.1,635.4,-216.2},{4761.4,635.4,-216.2},{4752.4,635.4,-216.4},{4744.7,635.4,-216.7},{4736.5,635.4,-217.1},{4728.3,635.4,-217.8},{4719.5,635.4,-218.9},{4711.5,635.4,-220},{4703.5,635.4,-221.2},{4695.6,635.4,-222.6},{4688.4,635.4,-224},{4680.1,635.4,-226.1},{4673.1,635.4,-228.2},{4665.8,635.4,-230.9},{4658.1,635.4,-234.2},{4651.2,635.4,-237.8},{4644.7,635.4,-241.7},{4638.4,635.4,-245.9},{4632.3,635.4,-250.2},{4624.7,635.4,-255.7},{4618.3,635.4,-260.5},{4612.5,635.4,-264.9},{4605,635.4,-271},{4599.4,635.4,-275.6},{4593.9,635.4,-280.3},{4588.5,635.4,-284.9},{4581.8,635.4,-290.7},{4576.1,635.4,-295.7},{4569.6,635.4,-301.6},{4562.5,635.4,-308.3},{4556.5,635.4,-314.5},{4550.8,635.4,-321.5},{4545.5,635.4,-329.4},{4541.4,635.5,-337.2},{4538.1,635.5,-344.6},{4535.5,635.5,-351.1},{4532.5,635.5,-359.2},{4530.2,635.5,-367.3},{4528.1,635.5,-375.4},{4526.4,635.4,-383},{4524.8,635.4,-391.1},{4523.4,635.3,-399.6},{4522.7,635.1,-407.7},{4522.8,635.1,-415.1},{4523.4,635.1,-422.8},{4524.5,635.2,-430.3},{4525.7,635.3,-437.5},{4527.1,635.4,-444.5},{4528.8,635.4,-451.4},{4530.4,635.4,-458.6},{4532.1,635.4,-466.7},{4533.7,635.4,-475},{4535.4,635.4,-483.7},{4537.1,635.4,-491.4},{4539,635.4,-499.4},{4541.7,635.4,-507},{4545.2,635.4,-513.9},{4550,635.5,-520.4},{4555.3,635.5,-525.5},{4562,635.5,-530.2},{4569.6,635.5,-533.3},{4577.4,635.5,-534.7},{4585,635.5,-535.4},{4592.8,635.4,-535.9},{4600.7,635.4,-536.4},{4607.8,635.4,-536.8},{4615.9,635.4,-537.3},{4623.8,635.4,-537.8},{4631.2,635.4,-538.3},{4639,635.4,-538.5},{4646.9,635.4,-537.6},{4654.1,635.4,-534.6},{4659.8,635.4,-530.2},{4665.8,635.4,-525.1},{4670.4,635.4,-519.2},{4672.7,635.4,-511.9},{4670.9,635.4,-504.6},{4667.1,635.4,-498.3},{4663.5,635.4,-491.9},{4661.3,635.4,-484.8},{4661.9,635.4,-477.6},{4662.3,635.4,-470.6},{4661.2,635.4,-463.7},{4659.4,635.4,-456.7},{4657.3,635.4,-449.7},{4653.6,635.4,-443.3},{4650.1,635.4,-436.9},{4646.7,635.4,-430.7},{4643.2,635.4,-424.2},{4639.6,635.4,-417.7},{4636.2,635.4,-411.4},{4632.8,635.4,-405.1}},
fish = {{4647,635.4,-441},{4654.1,635.4,-442.7},{4659.6,635.4,-447.5},{4662.6,635.4,-453.9},{4665.6,635.4,-460.8},{4668.4,635.4,-467.2},{4671.3,635.4,-473.6},{4673.7,635.4,-480.2},{4673.9,635.4,-487.3},{4671.7,635.4,-494.4},{4669.3,635.4,-501.5},{4666,635.4,-508.4},{4661.2,635.4,-513.7},{4655.1,635.4,-517.3},{4648.1,635.4,-520.9},{4641.6,635.4,-523.6},{4634.4,635.4,-526.5},{4627.2,635.4,-528.6},{4620.1,635.4,-530.3},{4613.2,635.4,-531.9},{4605.5,635.4,-532.9},{4598.1,635.4,-532.2},{4590.9,635.5,-529.4},{4584.3,635.4,-526},{4578.5,635.4,-521},{4575.5,635.5,-514},{4576.2,635.5,-506.8},{4577.5,635.4,-499.5},{4578.5,635.4,-492.5},{4579.4,635.4,-485.4},{4580.5,635.4,-477.8},{4581.6,635.4,-470.2},{4582.7,635.4,-463},{4583.7,635.4,-455.2},{4584.3,635.4,-448.2},{4584.7,635.4,-440.7},{4585.1,635.4,-432.8},{4585.6,635.4,-424.5},{4586.1,635.4,-415.8},{4586.4,635.4,-408.5},{4586.5,635.4,-401},{4586.5,635.4,-393.2},{4586.4,635.4,-385.1},{4586.2,635.4,-376.8},{4586.1,635.4,-368.3},{4586,635.4,-359.8},{4585.8,635.4,-351.4},{4585.7,635.4,-343.1},{4585.6,635.4,-334.9},{4585.5,635.4,-326.7},{4585.4,635.4,-318.6},{4585.3,635.4,-310.5},{4585.1,635.4,-302.6},{4585.2,635.4,-294.7},{4585.5,635.4,-286.9},{4586.3,635.4,-279.3},{4587.8,635.5,-271.9},{4590.2,635.5,-264.8},{4593.4,635.5,-258.3},{4597.2,635.5,-252.2},{4601.5,635.5,-246.7},{4607.6,635.5,-240.7},{4614.4,635.5,-235.8},{4621.7,635.5,-232.3},{4629.1,635.5,-229.7},{4636.6,635.5,-227.6},{4644,635.4,-225.6},{4651.3,635.4,-223.8},{4658.5,635.4,-222},{4665.6,635.4,-220.2},{4672.6,635.4,-218.5},{4679.5,635.4,-216.7},{4687.6,635.4,-214.7},{4695.5,635.4,-212.7},{4703.4,635.4,-210.7},{4711,635.4,-208.9},{4718.6,635.4,-207.4},{4726.1,635.4,-206},{4733.4,635.4,-204.8},{4740.6,635.4,-203.6},{4747.9,635.4,-202.3},{4755.5,635.4,-201},{4763.5,635.4,-199.8},{4770.7,635.4,-199.1},{4778.3,635.4,-198.5},{4786.3,635.4,-198},{4794.7,635.4,-197.4},{4801.8,635.4,-196.9},{4809.1,635.4,-196.4},{4816.7,635.4,-195.9},{4824.5,635.4,-195.3},{4832.6,635.4,-194.8},{4841,635.4,-194.5},{4849.6,635.4,-194.5},{4858.4,635.4,-194.5},{4867.6,635.4,-194.6},{4874.6,635.4,-194.6},{4881.7,635.4,-194.7},{4889,635.4,-194.8},{4896.4,635.4,-194.9},{4904,635.4,-194.9},{4911.7,635.4,-195},{4919.6,635.4,-195},{4927.6,635.4,-195.1},{4935.7,635.4,-195.2},{4944,635.4,-195.3},{4952.4,635.4,-195.4},{4961,635.4,-195.6},{4969.7,635.4,-195.7},{4978.5,635.4,-195.9},{4987.5,635.4,-196.2},{4996.6,635.4,-196.4},{5005.8,635.4,-196.6},{5012.8,635.4,-196.8},{5021.5,635.4,-197.2},{5031.1,635.4,-197.5},{5040.8,635.4,-197.9},{5050.7,635.3,-198.3},{5060.6,635.3,-198.7},{5070.6,635.4,-199.1},{5080.7,635.4,-199.6},{5090.9,635.4,-200.2},{5101.1,635.4,-200.8},{5111.4,635.4,-201.5},{5121.8,635.4,-202.3},{5132.2,635.4,-203.1},{5139.2,635.4,-203.7},{5146.2,635.4,-204.2},{5153.3,635.4,-204.7},{5160.3,635.4,-205.2},{5167.4,635.4,-205.7},{5174.5,635.4,-206.1},{5181.6,635.4,-206.4},{5188.7,635.4,-206.6},{5195.9,635.4,-206.7},{5203,635.4,-206.7},{5211.1,635.4,-206.5},{5221,635.4,-206.3},{5228.2,635.4,-206},{5235.4,635.4,-205.7},{5242.6,635.4,-205.3},{5249.9,635.4,-204.9},{5257.1,635.4,-204.5},{5264.4,635.4,-204.1},{5271.6,635.4,-203.8},{5278.9,635.4,-203.4},{5286.2,635.4,-203},{5293.5,635.4,-202.6},{5300.8,635.4,-202.2},{5308.1,635.4,-201.8},{5315.4,635.4,-201.4},{5322.8,635.4,-201},{5330.1,635.4,-200.6},{5338.3,635.4,-200.2},{5348.4,635.4,-199.7},{5355.7,635.4,-199.3},{5363.1,635.4,-199.1},{5370.4,635.4,-198.9},{5377.8,635.4,-198.7},{5385.1,635.4,-198.6},{5392.4,635.4,-198.5},{5399.8,635.4,-198.5},{5407.1,635.4,-198.5},{5414.5,635.4,-198.5},{5421.8,635.4,-198.5},{5429.2,635.4,-198.5},{5436.5,635.4,-198.5},{5443.8,635.4,-198.5},{5451.2,635.4,-198.6},{5458.5,635.4,-198.6},{5465.9,635.4,-198.6},{5473.2,635.4,-198.6},{5480.6,635.4,-198.7},{5487.9,635.4,-198.7},{5495.3,635.4,-198.7},{5502.6,635.4,-198.7},{5509.9,635.4,-198.8},{5517.3,635.4,-198.8},{5524.6,635.4,-198.8},{5532,635.4,-198.8},{5539.3,635.4,-198.9},{5546.7,635.4,-198.9},{5554,635.4,-198.9},{5561.4,635.4,-198.9},{5568.7,635.4,-199},{5576,635.4,-199},{5583.4,635.4,-199},{5590.7,635.4,-199.1},{5598.1,635.4,-199.1},{5605.4,635.4,-199.1},{5612.8,635.4,-199.2},{5620.1,635.4,-199.2},{5627.4,635.4,-199.2},{5634.8,635.4,-199.3},{5642.1,635.4,-199.3},{5649.5,635.4,-199.3},{5657.7,635.4,-199.4},{5667.8,635.4,-199.4},{5675.2,635.4,-199.5},{5682.5,635.4,-199.5},{5693.5,635.4,-199.6},{5700.9,635.4,-199.6},{5708.2,635.4,-199.7},{5715.6,635.4,-199.7},{5722.9,635.4,-199.8},{5730.3,635.4,-199.9},{5737.6,635.4,-200},{5745,635.4,-200.1},{5752.3,635.4,-200.2},{5759.6,635.4,-200.3},{5767,635.4,-200.4},{5774.3,635.4,-200.5},{5781.7,635.4,-200.6},{5789,635.4,-200.7},{5796.4,635.4,-200.9},{5803.7,635.4,-201.1},{5811,635.4,-201.2},{5818.4,635.4,-201.4},{5825.7,635.4,-201.6},{5833.1,635.4,-201.8},{5844.1,635.4,-202.1},{5851.4,635.4,-202.3},{5858.7,635.4,-202.6},{5866.1,635.4,-202.8},{5873.4,635.4,-203.1},{5880.7,635.4,-203.3},{5888.1,635.4,-203.5},{5895.4,635.4,-203.7},{5906.4,635.3,-204},{5913.8,635.3,-204.1},{5921.1,635.3,-204.2},{5928.4,635.3,-204.3},{5935.8,635.3,-204.4},{5943.1,635.4,-204.5},{5950.4,635.4,-204.6},{5957.8,635.4,-204.7},{5965.1,635.4,-204.7},{5972.5,635.4,-204.8},{5979.8,635.4,-204.9},{5987.2,635.4,-205},{5994.5,635.4,-205},{6001.8,635.3,-205.1},{6009.2,635.3,-205.1},{6016.5,635.3,-205.1},{6023.9,635.3,-205.1},{6031.2,635.3,-205.1},{6038.5,635.3,-205.1},{6045.9,635.4,-205},{6053.2,635.4,-205},{6060.5,635.4,-204.9},{6067.9,635.4,-204.8},{6075.2,635.4,-204.7},{6082.6,635.4,-204.6},{6089.9,635.4,-204.5},{6097.2,635.4,-204.5},{6104.6,635.4,-204.4},{6111.9,635.4,-204.3},{6119.2,635.4,-204.2},{6126.6,635.4,-204},{6133.9,635.4,-203.9},{6141.3,635.4,-203.7},{6148.6,635.4,-203.6},{6155.9,635.4,-203.4},{6163.3,635.4,-203.3},{6170.6,635.4,-203.2},{6178,635.4,-203.1},{6185.3,635.4,-203.1},{6192.6,635.4,-203},{6200,635.4,-202.9},{6207.3,635.4,-202.8},{6214.7,635.4,-202.7},{6222,635.4,-202.6},{6229.3,635.4,-202.6},{6236.6,635.4,-202.6},{6244,635.4,-202.6},{6251.3,635.4,-202.6},{6258.6,635.4,-202.7},{6265.9,635.4,-202.8},{6273.3,635.4,-202.9},{6280.6,635.4,-202.9},{6287.9,635.4,-203},{6295.3,635.4,-203},{6302.6,635.4,-203.1},{6309.9,635.4,-203.1},{6317.3,635.4,-203.1},{6324.6,635.4,-203.2},{6331.9,635.4,-203.2},{6339.3,635.4,-203.2},{6346.6,635.4,-203.2},{6354,635.4,-203.1},{6361.3,635.4,-203.1},{6368.7,635.4,-203.1},{6376,635.4,-203},{6387,635.4,-203},{6394.4,635.4,-203},{6401.7,635.4,-203},{6410.9,635.4,-203},{6421,635.4,-202.9},{6429.2,635.4,-202.8},{6436.6,635.4,-202.7},{6443.9,635.4,-202.6},{6451.2,635.4,-202.5},{6458.6,635.4,-202.4},{6465.9,635.4,-202.2},{6473.3,635.4,-202.1},{6480.6,635.4,-201.9},{6488,635.4,-201.7},{6495.3,635.4,-201.6},{6505.4,635.4,-201.5},{6513.6,635.4,-201.4},{6523.7,635.4,-201.4},{6531.1,635.4,-201.4},{6538.4,635.4,-201.4},{6545.7,635.4,-201.3},{6554,635.4,-201.2},{6564,635.4,-201.1},{6571.4,635.4,-201},{6578.7,635.4,-200.9},{6586,635.4,-200.8},{6593.4,635.4,-200.7},{6600.7,635.4,-200.5},{6608,635.4,-200.4},{6615.4,635.4,-200.2},{6623.6,635.4,-199.9},{6631.9,635.4,-199.7},{6641,635.4,-199.4},{6648.4,635.4,-199.2},{6655.7,635.4,-199},{6663,635.4,-198.8},{6670.3,635.4,-198.7},{6677.7,635.4,-198.5},{6685.9,635.4,-198.4},{6694.1,635.4,-198.2},{6704.2,635.4,-198.1},{6714.2,635.4,-197.9},{6721.5,635.4,-197.7},{6728.8,635.4,-197.5},{6736.2,635.4,-197.4},{6744.4,635.4,-197.1},{6754.4,635.4,-196.9},{6761.7,635.4,-196.6},{6769,635.4,-196.4},{6776.3,635.4,-196.2},{6783.6,635.4,-195.9},{6790.8,635.4,-195.6},{6798.1,635.4,-195.3},{6806.2,635.4,-195},{6816.1,635.4,-194.6},{6823.2,635.4,-194.3},{6830.4,635.4,-194},{6837.5,635.4,-193.6},{6844.6,635.4,-193.3},{6854.9,635.4,-192.8},{6864.5,635.4,-192.3},{6873.6,635.4,-191.7},{6882.1,635.4,-191.1},{6890,635.4,-190.4},{6897.2,635.4,-189.8},{6905.9,635.4,-188.9},{6914.3,635.4,-187.7},{6922.4,635.4,-186},{6930.3,635.5,-183.7},{6938,635.5,-181.2},{6945.6,635.5,-178.6},{6953.1,635.5,-175.9},{6960.5,635.4,-173.2},{6967.8,635.4,-170.5},{6975.1,635.3,-167.9},{6982.3,635.2,-165.3},{6989.4,635.2,-162.7},{6996.4,635.2,-160.3},{7003.5,635.2,-158.3},{7011.1,635.2,-156.8},{7019.5,635.2,-155.7},{7027.4,635.2,-154.9},{7035.1,635.2,-154.2},{7042.8,635.2,-153.6},{7050.4,635.2,-153},{7058.3,635.2,-152.4},{7068,635.2,-151.5},{7077.6,635.2,-150.7},{7087.1,635.2,-150},{7094.8,635.2,-149.3},{7102,635.2,-148.7},{7110.9,635.2,-147.9},{7118.6,635.2,-147.2},{7126.3,635.2,-146.5}},
}

local OLD_ROUTES = {
sell = {{7130.135,635.415,-320.117},{7120.914,635.445,-324.407},{7116.926,635.381,-334.225},{7119.861,635.427,-344.277},{7123.601,635.425,-354.011},{7127.711,635.431,-364.698},{7130.994,635.424,-374.922},{7132.611,635.419,-385.285},{7132.071,635.473,-396.389},{7129.888,635.476,-406.186},{7126.759,635.445,-417.238},{7123.293,635.433,-428.382},{7119.673,635.404,-439.637},{7116.179,635.387,-450.445},{7113.014,635.392,-460.160},{7109.393,635.416,-471.072},{7105.946,635.431,-480.780},{7101.715,635.439,-491.214},{7096.878,635.439,-500.607},{7091.068,635.460,-509.201},{7084.492,635.473,-516.981},{7076.660,635.456,-525.451},{7068.033,635.435,-533.564},{7058.665,635.446,-540.429},{7048.162,635.485,-545.765},{7038.047,635.508,-548.617},{7027.454,635.499,-550.152},{7016.991,635.469,-551.310},{7006.670,635.433,-552.262},{6996.441,635.417,-552.943},{6986.100,635.426,-552.928},{6975.496,635.429,-552.519},{6964.471,635.432,-551.900},{6952.902,635.436,-551.238},{6942.823,635.438,-550.661},{6932.346,635.439,-550.055},{6921.468,635.439,-549.419},{6909.622,635.439,-548.734},{6897.931,635.439,-548.070},{6885.229,635.439,-547.354},{6873.353,635.439,-546.687},{6862.431,635.440,-546.069},{6851.895,635.440,-545.478},{6841.111,635.440,-544.878},{6830.082,635.439,-544.273},{6819.513,635.426,-543.712},{6807.999,635.427,-543.082},{6796.981,635.422,-542.513},{6784.224,635.429,-541.926},{6769.635,635.436,-541.253},{6757.078,635.439,-540.663},{6745.094,635.433,-540.086},{6734.558,635.434,-539.577},{6722.242,635.431,-538.977},{6711.442,635.432,-538.450},{6701.381,635.434,-537.960},{6690.386,635.437,-537.425},{6677.583,635.438,-536.805},{6667.263,635.438,-536.307},{6656.877,635.438,-535.803},{6645.561,635.439,-535.245},{6633.300,635.440,-534.643},{6621.855,635.439,-534.083},{6610.355,635.438,-533.521},{6598.807,635.438,-532.957},{6585.424,635.439,-532.309},{6574.680,635.432,-531.796},{6561.200,635.433,-531.258},{6548.571,635.437,-530.983},{6535.907,635.443,-531.007},{6520.495,635.430,-531.312},{6508.681,635.418,-531.634},{6496.845,635.411,-532.008},{6482.252,635.404,-532.548},{6471.289,635.405,-533.003},{6460.314,635.400,-533.473},{6449.338,635.394,-533.930},{6437.440,635.377,-534.442},{6426.452,635.374,-535.000},{6415.457,635.379,-535.619},{6403.550,635.384,-536.395},{6390.730,635.384,-537.263},{6378.830,635.378,-538.040},{6365.094,635.380,-538.855},{6353.184,635.369,-539.488},{6343.107,635.361,-539.998},{6330.279,635.363,-540.597},{6319.281,635.376,-541.108},{6308.278,635.386,-541.621},{6294.522,635.385,-542.297},{6280.769,635.389,-542.981},{6268.849,635.405,-543.625},{6255.102,635.410,-544.362},{6244.104,635.403,-544.874},{6230.354,635.410,-545.174},{6219.353,635.418,-545.104},{6208.359,635.422,-544.856},{6194.627,635.423,-544.337},{6183.650,635.421,-543.768},{6171.766,635.418,-543.029},{6160.801,635.415,-542.262},{6148.925,635.416,-541.362},{6135.204,635.424,-540.332},{6122.385,635.430,-539.380},{6108.646,635.434,-538.422},{6098.568,635.436,-537.840},{6086.652,635.439,-537.361},{6075.647,635.442,-537.080},{6062.806,635.443,-536.856},{6051.793,635.442,-536.743},{6039.860,635.441,-536.690},{6027.008,635.440,-536.684},{6014.155,635.439,-536.672},{6004.057,635.439,-536.659},{5990.287,635.440,-536.640},{5975.598,635.439,-536.625},{5965.500,635.439,-536.615},{5954.485,635.434,-536.595},{5943.472,635.433,-536.574},{5930.620,635.435,-536.576},{5917.768,635.436,-536.595},{5906.752,635.438,-536.623},{5894.818,635.438,-536.657},{5882.884,635.439,-536.697},{5871.873,635.433,-536.742},{5861.775,635.433,-536.789},{5851.676,635.434,-536.837},{5840.661,635.436,-536.894},{5825.972,635.438,-536.976},{5814.039,635.438,-537.041},{5802.104,635.438,-537.110},{5786.496,635.438,-537.202},{5776.398,635.438,-537.263},{5765.384,635.438,-537.334},{5754.369,635.437,-537.406},{5743.353,635.438,-537.479},{5732.337,635.438,-537.557},{5720.404,635.438,-537.647},{5709.389,635.438,-537.745},{5698.374,635.438,-537.847},{5687.358,635.439,-537.951},{5677.260,635.438,-538.049},{5665.333,635.426,-538.173},{5654.327,635.396,-538.305},{5639.652,635.372,-538.449},{5628.644,635.371,-538.520},{5617.630,635.388,-538.575},{5607.534,635.406,-538.648},{5595.601,635.422,-538.743},{5585.503,635.430,-538.830},{5574.488,635.436,-538.930},{5563.472,635.439,-539.035},{5552.456,635.440,-539.144},{5541.440,635.439,-539.254},{5530.425,635.439,-539.367},{5519.409,635.439,-539.485},{5507.475,635.439,-539.617},{5497.377,635.439,-539.729},{5485.443,635.439,-539.862},{5472.624,635.439,-540.019},{5461.680,635.440,-540.159},{5448.964,635.440,-540.335},{5437.207,635.439,-540.502},{5425.497,635.439,-540.664},{5412.941,635.439,-540.840},{5399.552,635.439,-541.044},{5388.002,635.439,-541.228},{5377.386,635.439,-541.400},{5366.811,635.440,-541.571},{5356.279,635.440,-541.725},{5343.173,635.439,-541.907},{5331.002,635.440,-542.073},{5320.616,635.439,-542.207},{5309.413,635.438,-542.343},{5295.694,635.439,-542.517},{5284.603,635.439,-542.661},{5273.563,635.439,-542.805},{5260.886,635.439,-542.962},{5250.794,635.436,-543.093},{5240.745,635.421,-543.269},{5229.069,635.412,-543.549},{5217.450,635.388,-543.838},{5206.709,635.374,-544.061},{5193.551,635.381,-544.356},{5181.281,635.381,-544.648},{5170.696,635.391,-544.947},{5160.158,635.397,-545.274},{5147.254,635.396,-545.705},{5134.422,635.368,-546.132},{5123.251,635.369,-546.520},{5109.758,635.369,-546.981},{5097.920,635.369,-547.381},{5084.580,635.367,-547.849},{5071.321,635.368,-548.311},{5059.677,635.368,-548.714},{5048.017,635.382,-549.138},{5035.625,635.396,-549.635},{5023.306,635.399,-550.166},{5011.814,635.399,-550.680},{4999.569,635.405,-551.276},{4986.636,635.406,-551.954},{4974.537,635.414,-552.605},{4961.759,635.395,-553.273},{4951.297,635.389,-553.847},{4938.667,635.385,-554.538},{4926.851,635.381,-555.161},{4915.106,635.388,-555.818},{4903.433,635.400,-556.488},{4891.832,635.398,-557.170},{4881.017,635.400,-557.761},{4869.876,635.402,-558.293},{4859.267,635.418,-558.792},{4848.942,635.437,-559.255},{4838.212,635.446,-559.533},{4827.012,635.439,-558.786},{4816.462,635.427,-557.112},{4806.229,635.430,-555.287},{4796.046,635.434,-553.470},{4785.545,635.432,-551.159},{4775.012,635.444,-547.262},{4766.026,635.464,-541.204},{4757.982,635.438,-534.481},{4750.469,635.418,-527.587},{4743.570,635.435,-518.630},{4738.282,635.423,-509.819},{4733.016,635.407,-500.584},{4728.057,635.410,-491.524},{4723.008,635.420,-482.111},{4718.034,635.400,-472.765},{4712.939,635.409,-463.010},{4708.139,635.402,-453.450},{4704.324,635.400,-442.912},{4701.211,635.420,-432.961},{4698.286,635.420,-423.257},{4697.535,635.439,-413.039},{4701.569,635.439,-403.250},{4707.127,635.418,-394.774},{4716.721,635.457,-390.628},{4725.911,635.451,-394.989},{4728.712,635.454,-404.781}},
fish = {{4707.727,635.386,-399.798},{4708.404,635.400,-410.311},{4709.014,635.415,-421.140},{4709.635,635.419,-431.145},{4711.019,635.410,-441.560},{4714.569,635.420,-451.226},{4720.467,635.430,-460.754},{4726.646,635.408,-469.464},{4733.886,635.402,-478.343},{4741.013,635.405,-485.968},{4748.796,635.400,-493.791},{4757.116,635.412,-501.927},{4764.620,635.420,-508.740},{4772.755,635.430,-515.396},{4781.671,635.443,-521.576},{4791.532,635.454,-526.794},{4802.081,635.474,-530.724},{4812.792,635.479,-533.538},{4823.481,635.462,-535.854},{4834.107,635.449,-537.910},{4844.633,635.414,-539.887},{4855.035,635.417,-541.935},{4865.332,635.419,-543.964},{4875.523,635.418,-545.968},{4885.703,635.415,-547.867},{4896.038,635.417,-549.407},{4906.622,635.436,-550.118},{4917.493,635.440,-550.254},{4928.726,635.435,-550.024},{4940.352,635.430,-549.576},{4952.382,635.432,-549.064},{4964.818,635.434,-548.539},{4975.054,635.436,-548.108},{4985.539,635.437,-547.664},{4996.273,635.437,-547.209},{5007.255,635.437,-546.740},{5018.484,635.437,-546.259},{5029.964,635.437,-545.763},{5041.694,635.437,-545.251},{5053.672,635.437,-544.725},{5065.897,635.437,-544.183},{5078.372,635.436,-543.625},{5091.085,635.436,-543.058},{5104.016,635.435,-542.491},{5117.140,635.435,-541.919},{5130.442,635.436,-541.345},{5140.521,635.436,-540.913},{5150.682,635.436,-540.474},{5160.919,635.436,-540.030},{5171.227,635.436,-539.583},{5182.467,635.436,-539.098},{5195.525,635.435,-538.532},{5206.032,635.435,-538.076},{5216.588,635.436,-537.612},{5227.190,635.435,-537.140},{5237.834,635.434,-536.658},{5248.517,635.434,-536.172},{5259.237,635.435,-535.673},{5269.990,635.437,-535.170},{5280.775,635.427,-534.665},{5291.589,635.420,-534.162},{5303.334,635.419,-533.599},{5316.923,635.425,-532.958},{5327.821,635.425,-532.456},{5338.741,635.429,-532.009},{5350.589,635.424,-531.527},{5360.632,635.423,-531.140},{5372.519,635.428,-530.676},{5382.589,635.431,-530.284},{5393.583,635.429,-529.828},{5406.420,635.433,-529.340},{5416.512,635.436,-529.068},{5426.600,635.424,-528.914},{5437.604,635.416,-528.803},{5447.691,635.415,-528.754},{5458.700,635.408,-528.740},{5469.709,635.405,-528.728},{5483.473,635.402,-528.749},{5493.570,635.400,-528.835},{5505.494,635.387,-529.035},{5515.580,635.379,-529.273},{5527.502,635.374,-529.569},{5539.423,635.376,-529.886},{5551.348,635.382,-530.222},{5566.950,635.395,-530.735},{5580.709,635.402,-531.244},{5592.631,635.399,-531.692},{5603.635,635.386,-532.114},{5614.636,635.382,-532.538},{5624.719,635.385,-532.951},{5635.717,635.383,-533.442},{5648.542,635.360,-534.000},{5658.619,635.355,-534.436},{5671.447,635.354,-534.973},{5682.441,635.355,-535.459},{5694.349,635.358,-536.017},{5704.425,635.362,-536.537},{5715.417,635.361,-537.140},{5725.491,635.352,-537.715},{5740.142,635.340,-538.510},{5753.879,635.350,-539.271},{5766.697,635.361,-540.050},{5778.598,635.367,-540.833},{5789.578,635.358,-541.581},{5799.640,635.356,-542.284},{5811.535,635.350,-543.097},{5823.433,635.346,-543.875},{5833.503,635.340,-544.548},{5845.403,635.347,-545.372},{5857.302,635.355,-546.225},{5871.035,635.354,-547.176},{5884.770,635.363,-548.018},{5899.427,635.387,-548.587},{5910.421,635.399,-548.797},{5924.168,635.415,-548.918},{5934.249,635.420,-548.909},{5946.167,635.410,-548.836},{5957.176,635.400,-548.762},{5967.271,635.393,-548.709},{5978.289,635.389,-548.639},{5990.223,635.382,-548.541},{6003.076,635.387,-548.369},{6015.005,635.396,-548.146},{6026.015,635.405,-547.872},{6037.027,635.417,-547.582},{6048.041,635.427,-547.281},{6059.054,635.431,-546.974},{6072.816,635.431,-546.556},{6084.742,635.434,-546.151},{6096.669,635.437,-545.722},{6108.594,635.439,-545.286},{6120.521,635.440,-544.836},{6132.447,635.434,-544.383},{6143.457,635.423,-544.003},{6156.301,635.411,-543.627},{6166.393,635.403,-543.396},{6177.407,635.409,-543.174},{6188.419,635.420,-542.944},{6200.351,635.430,-542.689},{6210.447,635.435,-542.469},{6221.462,635.439,-542.228},{6232.476,635.441,-541.983},{6243.489,635.442,-541.751},{6254.504,635.441,-541.582},{6267.349,635.441,-541.555},{6279.277,635.429,-541.673},{6292.127,635.418,-541.882},{6304.060,635.414,-542.083},{6315.072,635.412,-542.233},{6326.086,635.414,-542.323},{6337.102,635.421,-542.384},{6349.955,635.430,-542.452},{6360.053,635.435,-542.504},{6370.152,635.438,-542.551},{6384.839,635.440,-542.618},{6395.855,635.440,-542.671},{6407.790,635.441,-542.730},{6420.641,635.440,-542.798},{6433.493,635.434,-542.895},{6444.510,635.435,-542.990},{6454.607,635.433,-543.079},{6467.459,635.432,-543.178},{6480.311,635.433,-543.282},{6492.243,635.424,-543.368},{6503.259,635.426,-543.431},{6515.193,635.431,-543.491},{6527.127,635.436,-543.544},{6538.144,635.437,-543.588},{6550.078,635.439,-543.636},{6561.094,635.439,-543.681},{6573.027,635.433,-543.737},{6584.044,635.432,-543.836},{6594.142,635.428,-543.935},{6605.159,635.430,-544.033},{6616.174,635.434,-544.129},{6628.108,635.437,-544.232},{6640.041,635.431,-544.320},{6652.892,635.429,-544.342},{6663.907,635.432,-544.333},{6674.005,635.428,-544.328},{6689.608,635.429,-544.276},{6702.458,635.432,-544.225},{6716.229,635.435,-544.159},{6728.163,635.437,-544.092},{6739.178,635.438,-544.023},{6750.194,635.439,-543.952},{6763.964,635.430,-543.849},{6776.814,635.423,-543.778},{6787.832,635.420,-543.718},{6801.602,635.426,-543.656},{6813.527,635.431,-543.610},{6823.582,635.436,-543.575},{6837.238,635.439,-543.526},{6849.021,635.441,-543.483},{6861.657,635.440,-543.418},{6876.031,635.440,-543.331},{6887.656,635.441,-543.252},{6899.233,635.441,-543.169},{6911.647,635.441,-543.084},{6922.244,635.442,-543.015},{6933.678,635.443,-542.943},{6944.190,635.443,-542.881},{6954.662,635.442,-542.819},{6967.695,635.442,-542.739},{6980.666,635.443,-542.658},{6997.005,635.441,-542.584},{7007.272,635.440,-542.540},{7017.498,635.440,-542.451},{7028.524,635.439,-542.206},{7039.494,635.442,-541.744},{7049.562,635.447,-541.097},{7061.228,635.450,-540.043},{7071.927,635.450,-538.520},{7084.867,635.451,-535.862},{7097.470,635.452,-532.297},{7109.654,635.452,-527.818},{7121.330,635.453,-522.424},{7132.416,635.450,-516.144},{7142.860,635.456,-509.062},{7152.667,635.444,-501.311},{7162.315,635.461,-492.428},{7170.187,635.375,-484.087},{7177.779,635.213,-474.654},{7184.817,635.159,-464.094},{7190.152,635.178,-454.397},{7194.894,635.207,-443.744},{7198.585,635.205,-432.836},{7201.218,635.200,-421.763},{7202.869,635.218,-410.631},{7203.638,635.211,-399.524},{7203.468,635.194,-388.520},{7202.368,635.211,-377.690},{7200.376,635.228,-367.113},{7197.965,635.229,-356.724},{7195.419,635.218,-346.449},{7192.864,635.205,-336.252},{7190.309,635.193,-326.135},{7187.740,635.186,-316.123},{7185.111,635.188,-306.225},{7182.422,635.192,-296.428},{7179.058,635.186,-284.654},{7175.433,635.216,-273.919},{7171.496,635.201,-263.530},{7167.773,635.211,-253.876},{7164.133,635.218,-244.329},{7160.441,635.204,-234.644},{7156.681,635.191,-224.791},{7152.787,635.201,-215.073},{7146.389,635.239,-207.077},{7138.483,635.210,-200.054},{7130.945,635.208,-193.176},{7125.118,635.211,-185.012},{7123.906,635.227,-175.033},{7122.974,635.228,-164.834}},
}


for _, d in ipairs(DEST) do
local r = loadRoute(d.key)
if not r and EMBEDDED_ROUTES[d.key] then
local raw = EMBEDDED_ROUTES[d.key]
r = table.create(#raw)
for i, p in ipairs(raw) do r[i] = Vector3.new(p[1], p[2], p[3]) end
end
if r then savedRoutes[d.key] = r end
end
savedRoutes.old = {}
for k, raw in pairs(OLD_ROUTES) do
local r = table.create(#raw)
for i, p in ipairs(raw) do r[i] = Vector3.new(p[1], p[2], p[3]) end
savedRoutes.old[k] = r
end
do
local west = { Vector3.new(4690, 635.4, -400), Vector3.new(4660, 635.4, -398.5), Vector3.new(4630.2, 635.4, -397) }
local sell, pad = savedRoutes.old.sell, Vector3.new(4630.2, 635.4, -397)
if sell and (sell[#sell] - pad).Magnitude > 15 then
local turn = Vector3.new(4701.6, 635.4, -403.3)
for i = #sell, math.max(1, #sell - 30), -1 do
if (sell[i] - turn).Magnitude < 8 then
while #sell > i do table.remove(sell) end
break
end
end
for _, v in ipairs(west) do sell[#sell + 1] = v end
end
local back = savedRoutes.old.fish
if back and (back[1] - pad).Magnitude > 40 then
local lead = { Vector3.new(4627.5, 635.4, -456), Vector3.new(4629, 635.4, -427), pad, west[2], west[1] }
for i, v in ipairs(lead) do table.insert(back, i, v) end
end
end

function savedRoutes.pick(key, from, target)
local main, old = savedRoutes[key], savedRoutes.old[key]
if not (main and old) then return main or old end
local function near(r, v)
local best = math.huge
for _, q in ipairs(r) do best = math.min(best, (q.X - v.X) ^ 2 + (q.Z - v.Z) ^ 2) end
return math.sqrt(best)
end
if near(main, target) > 100 then return near(old, target) < near(main, target) and old or main end
local far = near(main, from)
if far <= 100 then return main end
local join = near(old, from) > 45 and savedRoutes.fromPound(from, 400) or nil
if not join then return near(old, from) < far and old or main end
for _, v in ipairs(join) do if near(main, v) <= 45 then return main end end
for _, v in ipairs(join) do if near(old, v) <= 45 then return old end end
return main
end


local function setGameWaypoint(x, z)
lp:SetAttribute("SaimaiWaypointX", x)
lp:SetAttribute("SaimaiWaypointZ", z)
end
local function clearGameWaypoint()
lp:SetAttribute("SaimaiWaypointX", nil)
lp:SetAttribute("SaimaiWaypointZ", nil)
end



local View = { says = "พร้อม", lines = {} }
function View.log(t, kind)
local list = View.lines
list[#list + 1] = { os.date("%H:%M:%S"), tostring(t), kind }
if #list > 200 then table.remove(list, 1) end
View.dirty = true
end
local setStatus
do

local LOOP = { ["เหวี่ยงเบ็ด..."] = true, ["รอปลากินเบ็ด..."] = true, ["ปลากินเบ็ด! กด..."] = true, ["ได้ปลา ✔"] = true }
local TROUBLE = { "ไม่ผ่าน", "ไม่สำเร็จ", "ไม่ได้", "ไม่ติด", "ไม่ขึ้น", "หาย", "ค้าง", "ติดปัญหา", "หลุด", "ตกน้ำ", "ตาย" }
local lastKey
function setStatus(t)
t = tostring(t)
if t == View.says then return end
View.says = t
if LOOP[t] then return end
local key = t:gsub("%d+", "#")
if key == lastKey then return end
lastKey = key
local kind
for _, w in ipairs(TROUBLE) do if t:find(w, 1, true) then kind = "warn" break end end
View.log(t, kind)
end
end

local function currentCar()
local char = lp.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local seat = hum and hum.SeatPart
if not seat then return nil end
local m = seat
while m.Parent and m.Parent ~= workspace do m = m.Parent end
return (m:IsA("Model") and m or nil), seat
end


local env = (getgenv and getgenv()) or _G
if env.SaimaiStop then
local done, t = false, os.clock()
task.spawn(function() pcall(env.SaimaiStop) done = true end)
while not done and os.clock() - t < 3 do task.wait(0.05) end
end
if env.AutoFishStop then pcall(env.AutoFishStop) end

local CFG_FILE = "Saimai_Config.json"

local CFG = { eco = true, deep = true, lowGfx = true, no3d = false, carSpeed = 180, walkSpeed = 28, eatAt = 50, spot = 1, near = 2, flip = false,
full = 100, smart = true, treasure = false, afk = true, quick = false, theme = 1, size = 2, tab = "home", wx = 0, wy = 6, px = 12, py = -40, mini = false, auto = false, ver = 2, tune = 39 }
View.defaults = { eco = true, deep = true, lowGfx = true, no3d = false, carSpeed = 180, eatAt = 50, near = 2, flip = false, full = 100, smart = true, treasure = false, afk = true, quick = false, theme = 1, size = 2 }
pcall(function()
local saved = HttpService:JSONDecode(readfile(CFG_FILE))

if saved.ver ~= CFG.ver then saved.carSpeed, saved.walkSpeed, saved.eatAt, saved.ver = nil, nil, nil, nil end
if saved.tune ~= CFG.tune then
if saved.full == 120 then saved.full = nil end
saved.tune = nil
end
for k, v in pairs(saved) do
if CFG[k] ~= nil and type(v) == type(CFG[k]) then CFG[k] = v end
end
end)
if type(Net.sw.on) == "boolean" then CFG.auto = Net.sw.on end
local function saveCfg() pcall(function() writefile(CFG_FILE, HttpService:JSONEncode(CFG)) end) end

local BAIT_TARGET, WATER_MIN, WATER_TARGET = 100, 10, 20
local STAND_POS = Vector3.new(7244.96, 636.72, -82.33)
local SELL_POS = Vector3.new(4702.5, 637.2, -320.7)
local VEND_POS = Vector3.new(4648.0, 637.2, -346.6)
local STATS = { trips = 0, earned = 0, sales = 0, marks = {}, roundFish = 0, full = math.clamp(CFG.full, 40, 140) }

STATS.total = { money = 0, fish = 0, rounds = {}, mins = {} }
do
local file = "Saimai_Total_" .. lp.UserId .. ".json"
pcall(function()
local d = HttpService:JSONDecode(readfile(file))
STATS.total.money, STATS.total.fish = tonumber(d.money) or 0, tonumber(d.fish) or 0
STATS.total.over, STATS.total.rate = tonumber(d.over), tonumber(d.rate)
for _, key in ipairs({ "rounds", "mins" }) do
for _, v in ipairs(type(d[key]) == "table" and d[key] or {}) do table.insert(STATS.total[key], tonumber(v)) end
end
end)
local money, fish = 0, 0
function STATS.addUp()
local got = STATS.caught or 0
if STATS.earned == money and got == fish then return end
STATS.total.money = STATS.total.money + STATS.earned - money
STATS.total.fish = STATS.total.fish + got - fish
money, fish = STATS.earned, got
pcall(function() writefile(file, HttpService:JSONEncode(STATS.total)) end)
end
function STATS.remember(amount, minutes, over)
if amount > 0 and minutes > 3 and minutes < 90 then
local t = STATS.total
over = math.clamp(over * 60, 45, 400)
t.over = math.floor((t.over or over) * 0.7 + over * 0.3 + 0.5)
t.rate = math.floor(((t.rate or amount / minutes / 60) * 0.7 + amount / minutes / 60 * 0.3) * 100 + 0.5) / 100
end
if amount > 0 then
table.insert(STATS.total.rounds, amount)
if #STATS.total.rounds > 24 then table.remove(STATS.total.rounds, 1) end
end
if minutes > 1 and minutes < 120 then
table.insert(STATS.total.mins, math.floor(minutes * 10 + 0.5) / 10)
if #STATS.total.mins > 10 then table.remove(STATS.total.mins, 1) end
end
STATS.addUp()
end
function STATS.roundMin()
local n, sum = 0, 0
for _, v in ipairs(STATS.total.mins) do n, sum = n + 1, sum + v end
return n > 0 and sum / n or nil
end
end

STATS.cycleFrom = os.clock()
function STATS.startRound()
if not STATS.fishFrom then STATS.fishFrom, STATS.hits, STATS.startValue = os.clock(), 0, STATS.value() end
end
function STATS.catch(n)
STATS.startRound()
STATS.lastCatch = os.clock()
STATS.caught = (STATS.caught or 0) + n
local from = STATS.roundFish
STATS.roundFish = from + n
if STATS.roundFish // 10 > from // 10 and STATS.roundFish < 150 then
table.insert(STATS.marks, { STATS.roundFish // 10 * 10, (STATS.lastCatch - STATS.fishFrom) / 60, STATS.value() - STATS.startValue })
end
end
function STATS.markText(price, over)
local out = {}
for _, m in ipairs(STATS.marks) do
local line = ("%d ตัว · %.1f นาที"):format(m[1], m[2])
if price then line = line .. (" · ~%d บ./นาที"):format(math.floor(m[3] / math.max(m[2] + over, 0.1))) end
out[#out + 1] = line
end
return table.concat(out, "\n")
end
function STATS.sale(amount, count)
local now = os.clock()
local total = (now - STATS.cycleFrom) / 60
local fishing = STATS.fishFrom and (STATS.lastCatch or now) - STATS.fishFrom or 0
fishing = fishing / 60
local over = math.max(total - fishing, 0)
STATS.sales += 1
local price = count > 0 and amount > 0 and amount / count or nil
STATS.remember(amount, total, over)
View.log(("ขายได้ ฿%s (%d ตัว) รอบนี้ %.1f นาที"):format(amount > 0 and Kit.comma(amount) or "?", count, total), "good")
if View.gui and amount > 0 then pcall(Kit.toast, View.gui, "ขายได้ ฿" .. Kit.comma(amount), "good") end
STATS.note = ("💰 ขายรอบนี้ได้ %d บาท (%d ตัว)\n⏱ ทั้งรอบ %.1f นาที = ตกปลา %.1f + เดินทาง/ขาย %.1f"):format(
amount, count, total, fishing, over)
if #STATS.marks > 0 then
STATS.note = STATS.note .. "\n\n**เวลาตกปลาสะสม** (บ./นาที = ถ้าขายที่จำนวนนั้น)\n" .. STATS.markText(price, over)
end
STATS.cycleFrom, STATS.fishFrom, STATS.lastCatch, STATS.roundFish, STATS.marks, STATS.hits = now, nil, nil, 0, {}, 0
end
function STATS.moneyLine()
if STATS.sales == 0 then return "" end
return ("\n💰 ขายได้รวม %d บาท (%d รอบ)"):format(STATS.earned, STATS.sales)
end
function STATS.roundLine()
if not STATS.fishFrom then return "" end
local t = ("\n🎣 รอบนี้ %d ตัว · %.1f นาที"):format(STATS.roundFish, (os.clock() - STATS.fishFrom) / 60)
if #STATS.marks > 0 then t = t .. "\n" .. STATS.markText() end
return t
end

local function bag(id) return tonumber(lp:GetAttribute("SaimaiBagItem_" .. id)) or 0 end
local function hunger() return tonumber(lp:GetAttribute("SaimaiHunger")) or 100 end
local function humanoid() return lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") end
local function rootPart() return lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") end
local function healthy()
local h = humanoid()
return h ~= nil and h.Health > 0 and rootPart() ~= nil and lp:GetAttribute("SaimaiDead") ~= true
end
local FISH_IDS = { "Fish", "Mackerel", "Squid", "Salmon", "Crab", "Tuna", "Shark" }
local function fishCount()
local n = 0
for _, id in ipairs(FISH_IDS) do n += bag(id) end
return n
end


STATS.price = { Fish = 34, Mackerel = 63, Squid = 92, Salmon = 143, Crab = 218, Tuna = 333, Shark = 977, Treasure = 2875 }
STATS.odds = { Fish = 27.7, Mackerel = 26, Squid = 19.1, Salmon = 13.9, Crab = 8.8, Tuna = 4.1, Shark = 0.2 }
STATS.double, STATS.hits, STATS.startValue = 15, 0, 0
STATS.cap = 30
do
local seen = {}
function STATS.learnCap(id, had, n)
if n > STATS.cap then STATS.cap = n end
if n ~= had or had < 15 then return false end
if seen[id] == had and STATS.cap ~= had then
STATS.cap = had
View.log(("ปลาชนิดนึงถือได้สุด %d ตัว ปรับจุดขายตามให้แล้ว"):format(had), "good")
end
seen[id] = had
return true
end
function STATS.learn(state)
for _, it in pairs(type(state) == "table" and type(state.items) == "table" and state.items or {}) do
local price = type(it) == "table" and STATS.price[it.id] and tonumber(it.price)
if price and price > 0 then STATS.price[it.id] = price end
end
end
function STATS.value()
local sum = 0
for _, id in ipairs(FISH_IDS) do sum = sum + bag(id) * STATS.price[id] end
return sum
end

function STATS.castsLeft(most)
local CAP = STATS.cap
if STATS.hits < 25 or not STATS.fishFrom then return nil end
local have, two = {}, 1 + STATS.double / 100
for _, id in ipairs(FISH_IDS) do have[id] = bag(id) end
local spent = math.max((STATS.hitAt or 0) - STATS.fishFrom, 1)
local each, value = spent / STATS.hits, STATS.value() - STATS.startValue
local over, usual = STATS.total.over or 100, STATS.total.rate or 0
for k = 0, most or 0 do
local gain, full = 0, false
for id, pct in pairs(STATS.odds) do
if (have[id] or 0) < CAP then gain = gain + pct / 100 * (STATS.price[id] or 0) else full = true end
end
gain = gain * two

if full and gain / each < math.max(value / (spent + over), usual) then return k end
for id, pct in pairs(STATS.odds) do have[id] = math.min(CAP, (have[id] or 0) + pct / 100 * two) end
spent, value = spent + each, value + gain
end
return nil
end
function STATS.enough() return CFG.smart and STATS.castsLeft() == 0 end
end

local function seated()
local h, r = humanoid(), rootPart()
local seat = h and h.SeatPart
if not (seat and seat:IsDescendantOf(workspace)) then return false end
return r == nil or (r.Position - seat.Position).Magnitude < 10
end
local function flat(a, b) return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude end
local function remoteAt(folder, name)
local f = RS:FindFirstChild(folder)
return f and f:FindFirstChild(name)
end

local function ask(remote, timeout, ...)
if not remote then return false, "ไม่เจอรีโมต" end
local args = table.pack(...)
local done, ok, res = false, false, nil
task.spawn(function()
ok, res = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
done = true
end)
local t = os.clock()
while not done and os.clock() - t < timeout do task.wait() end
if not done then return false, "เซิร์ฟเวอร์ไม่ตอบ" end
return ok, res
end

function STATS.bounded(seconds, fn, ...)
local args, out = table.pack(...), nil
task.spawn(function() out = table.pack(pcall(fn, table.unpack(args, 1, args.n))) end)
local t = os.clock()
while not out and os.clock() - t < seconds do task.wait(0.03) end
if not out then return false, "ไม่ตอบกลับ" end
return table.unpack(out, 1, out.n)
end

function STATS.load(pos)

local now = os.clock()
if lp:GetAttribute("SaimaiStreamBusy") == true then return end
if STATS.loadAt and now - STATS.loadAt < 30 then return end
STATS.loadAt = now
task.spawn(function() pcall(function() lp:RequestStreamAroundAsync(pos, 5) end) end)
end

function STATS.quiz() return lp:GetAttribute("SaimaiFishCheckOpen") == true or os.clock() < (genv.__FCS_ACTIVE_UNTIL or 0) end
function STATS.needHuman() return STATS.quiz() and genv.__FCS_NEED_HUMAN == true end
do
local function keypadOpen()
local pg = lp:FindFirstChild("PlayerGui")
local gui = pg and pg:FindFirstChild("RPSet2Gui")
local fc = gui and gui:FindFirstChild("FishCheck")
if not fc then return false end
if fc:IsA("GuiObject") and fc.Visible == false then return false end
local frame = fc:FindFirstChild("Frame")
if frame then
for _, k in ipairs(frame:GetChildren()) do
if k:IsA("GuiButton") and k.Visible ~= false then return true end
end
return false
end
local lbl = fc:FindFirstChildWhichIsA("TextLabel")
return lbl ~= nil and lbl.Text ~= ""
end
task.spawn(function()
while gen == genv.SaimaiGen do
local ok, open = pcall(keypadOpen)
lp:SetAttribute("SaimaiFishCheckOpen", ok and open or false)
task.wait(open and 0.2 or 0.5)
end
end)
end
function STATS.held()
if STATS.quiz() then return true end
local by = lp:GetAttribute("SaimaiDraggedBy")
return lp:GetAttribute("SaimaiFrozen") == true or lp:GetAttribute("SaimaiAdminFrozen") == true
or lp:GetAttribute("SaimaiCuffed") == true or lp:GetAttribute("SaimaiJailed") == true
or (by ~= nil and by ~= "" and by ~= 0 and by ~= false)
end
function STATS.paused()
local ok, v = pcall(function() return lp.GameplayPaused end)
return ok and v == true
end

local Guard = { at = os.clock(), strikes = 0, restarting = false, dead = false }
function Guard.touch() Guard.at = os.clock() end
local function dataReady() return lp:GetAttribute("SaimaiBagItem_Balt") ~= nil end
local function waitFor(cond, timeout, alive)
local t = os.clock()
while alive() and not cond() do
if timeout and os.clock() - t > timeout then return false end
task.wait(0.05)
end
return alive()
end


local Fish = { on = false, run = 0, got = 0, lost = 0, last = 0, kinds = {} }
do
local push, request, conn, onPush
local acked, castAt, ended = false, 0, false
local gapAt, ackAt
function Fish.link()
local p, q = remoteAt("RPSet2", "Push"), remoteAt("RPSet2", "Request")
request = q or request
if p and p ~= push then
if conn then conn:Disconnect() end
push, conn = p, p.OnClientEvent:Connect(function(data) onPush(data) end)
end
return push ~= nil and request ~= nil
end
local function readState(res)
if type(res) ~= "table" then return end
if type(res.level) == "number" then Fish.info = res end
if type(res.doubleChance) == "number" then STATS.double = res.doubleChance end
if type(res.odds) == "table" then
local seen = {}
for _, o in pairs(res.odds) do
if type(o) == "table" and STATS.price[o.id] and o.id ~= "Treasure" and tonumber(o.pct) then seen[o.id] = o.pct end
end
if next(seen) then STATS.odds = seen end
end
local rod = type(res.rods) == "table" and res.rods[1]
if type(rod) == "table" and type(rod.owned) == "boolean" then
STATS.rodIgnore = rod.owned and tonumber(lp:GetAttribute("SaimaiBagItem_RodLv1")) == 0 or nil
end
end
Fish.readState = readState

function Fish.cast()
if STATS.quiz() then return end
castAt, Fish.last, acked, ended = os.clock(), os.clock(), false, false
gapAt = nil
setStatus("เหวี่ยงเบ็ด...")
if request then
task.spawn(function()
local ok, res = pcall(function() return request:InvokeServer("fishCast") end)
if ok and type(res) == "table" and res.ok == false then Fish.why = tostring(res.msg or "เกมไม่ให้เหวี่ยง") end
if ok then readState(res) end
end)
end
end


local ARMS, score, arm = { 0, 0.08, -0.08, 0.16, 0.24, 0.34 }, {}, 1
for i in ipairs(ARMS) do score[i] = { 0, 0 } end
local function judge(win)
for _, s in ipairs(score) do s[1], s[2] = s[1] * 0.98, s[2] * 0.98 end
local used = score[arm]
if win then used[1] = used[1] + 1 else used[2] = used[2] + 1 end
local best, top = 1, -1
for i, s in ipairs(score) do
local rate = (s[1] + 1.5) / (s[1] + s[2] + 2)
if rate > top + 1e-9 then best, top = i, rate end
end
arm = best
end




local gapQuick, fast = false, { normal = {}, quick = {}, bad = 0 }
Fish.fast = fast
local function middle(list)
local s = table.clone(list)
table.sort(s)
return s[math.ceil(#s / 2)]
end
local function giveUp(why)
fast.off = true
fast.nap = math.min((fast.nap or 300) * 2, 7200)
fast.back = os.clock() + fast.nap
View.log(("เหวี่ยงไว: พัก %d นาที (%s)"):format(fast.nap // 60, why), "warn")
end
local function measure()
if not (gapAt and ackAt and ackAt > gapAt) then return end
local list = gapQuick and fast.quick or fast.normal
list[#list + 1] = ackAt - gapAt
if gapQuick then fast.bad = 0 end
if fast.now then fast.trip, fast.now = 0, nil end
if #list > 9 then table.remove(list, 1) end
gapAt = nil
if #fast.quick >= 3 and #fast.normal >= 3 and not fast.off then
local saved = middle(fast.normal) - middle(fast.quick)
if saved < 0.4 then
giveUp("ไม่ได้เร็วขึ้น")
elseif not fast.told then
fast.told, fast.saved = true, saved
View.log(("เหวี่ยงไวได้ผล เร็วขึ้น %.1f วิต่อตัว"):format(saved), "good")
end
end
end
local function recast(my)
gapAt, gapQuick = os.clock(), false
if fast.off and fast.back and os.clock() > fast.back then
fast.off, fast.back, fast.told, fast.bad = nil, nil, nil, 0
fast.normal, fast.quick, fast.trip = {}, {}, 0
end
if not CFG.quick or fast.off or STATS.quiz() then return end
if bag("Balt") < 1 or fishCount() >= STATS.full then return end
if gapAt - (fast.at or -9) < 3 then return end
if not fast.told and #fast.quick > #fast.normal then return end
gapQuick, fast.at = true, gapAt
local from = gapAt
local function live() return from == gapAt and Fish.on and my == Fish.run and request ~= nil and not STATS.quiz() end
task.delay(0.03 + math.random() * 0.05, function()
if not live() or (ackAt and ackAt > from) then return end
local function cast()
castAt, Fish.last, acked, ended = os.clock(), os.clock(), false, false
return ask(request, 3, "fishCast")
end
local function silent()
local t = os.clock()
while live() and not acked and os.clock() - t < 2.2 do task.wait(0.05) end
return live() and not acked
end
local function refused(good, r) return not good or type(r) == "table" and r.ok == false end
local ok, res
fast.now = nil
if (fast.trip or 0) < 2 then
local stopped = false
task.spawn(function() ask(request, 3, "fishStop") stopped = true end)
fast.now = true
ok, res = cast()
if refused(ok, res) then
fast.now, fast.trip = nil, (fast.trip or 0) + 1
local t = os.clock()
while not stopped and os.clock() - t < 3 do task.wait() end
if not live() then return end
if not acked then ok, res = cast() end
elseif silent() then
fast.now, fast.trip = nil, (fast.trip or 0) + 1
ok, res = cast()
end
else
ok, res = ask(request, 3, "fishStop")
if not live() then return end
if ok then ok, res = cast() end
end
if not refused(ok, res) and not silent() then return end
gapQuick, fast.bad = false, fast.bad + 1
if fast.bad >= 3 and not fast.off then giveUp("เกมไม่ให้เหวี่ยงไว") end
if refused(ok, res) then task.wait(0.8) end
if live() and not acked then Fish.cast() end
end)
end


local landed
local RARE = { Shark = "ฉลาม", Treasure = "สมบัติ" }
local function count(qty, id)
landed, Fish.dry = nil, 0
STATS.hits, STATS.hitAt = STATS.hits + 1, os.clock()
local before, had = Fish.before or 0, Fish.had and id and Fish.had[id]
task.delay(0.6, function()
local full = had ~= nil and had ~= false and STATS.learnCap(id, had, bag(id))
local gain, n = fishCount() - before, qty
if gain > 0 and gain <= 6 then n = gain
elseif full or id and bag(id) >= STATS.cap then return end
Fish.got = Fish.got + n
STATS.catch(n)
if View.pop then pcall(View.pop, n) end
end)
if RARE[id] then
View.log(("ได้%s! x%d"):format(RARE[id], qty), "good")
if id == "Treasure" and STATS.alert then
task.spawn(pcall, STATS.alert, "🎉 ได้สมบัติ", ("ได้สมบัติ %d ชิ้น ราคาราว ฿%s ต่อชิ้น"):format(qty, Kit.comma(STATS.price.Treasure)))
end
end
end
function Fish.settle() if landed and os.clock() - landed > 1.2 then count(1) end end

onPush = function(data)
if not Fish.on or type(data) ~= "table" then return end
if data.char ~= nil and data.char ~= lp.Character then return end
local kind = data.kind
if type(kind) == "string" and kind:sub(1, 4) == "fish" then
Fish.alive = os.clock()
ended = kind == "fishGameEnd" or kind == "fishCatch"
end
if kind == "fishCast" then
acked, Fish.last, Fish.ackAt, Fish.why = true, os.clock(), os.clock(), nil
ackAt, Fish.before = os.clock(), fishCount()
Fish.had = {}
for _, id in ipairs(FISH_IDS) do Fish.had[id] = bag(id) end
if tonumber(lp:GetAttribute("SaimaiBagItem_RodLv1")) == 0 then STATS.rodIgnore = true end
setStatus("รอปลากินเบ็ด...")
elseif kind == "fishAuto" then
Fish.last = os.clock()
elseif kind == "fishCatch" then
Fish.last = os.clock()
readState(data.state)
if data.missed == true then
if landed then
landed = nil
Fish.slip = (Fish.slip or 0) + 1
setStatus("ปลาหลุดเบ็ด " .. tostring(data.missReason or ""))
end
elseif landed or data.itemId then
count(math.max(1, math.floor(tonumber(data.qty) or 1)), data.itemId)
setStatus("ได้ปลา ✔")
end
recast(Fish.run)
elseif kind == "fishGame" then
local my = Fish.run
acked, Fish.last = true, os.clock()
measure()
local spec = data.spec
if not (spec and spec.id == "timing" and spec.startsAt) then setStatus("เจอมินิเกมแบบใหม่ กดเอง") return end
setStatus("ปลากินเบ็ด! กด...")
if STATS.setFps then STATS.setFps(true) end -- มินิเกมต้องกดให้ตรงจังหวะ เร่งเฟรมเฉพาะช่วงนี้

task.spawn(function()
local half = spec.periods[1] / 2
local tol = math.min(0.09, (spec.zone or 0.5) * 0.3)
local stop = os.clock() + (spec.timeLimit or 6)
local last = os.clock()
Fish.tapped = false
while Fish.on and my == Fish.run and not ended and os.clock() < stop do

local ping = STATS.rtt
if not ping then
local ok, v = pcall(function() return lp:GetNetworkPing() end)
ping = ok and tonumber(v) or 0.1
end
local lead = math.clamp(ping / 2 + ARMS[arm], -0.1, 0.6)
local now = workspace:GetServerTimeNow()
local hitch = os.clock() - last > 0.25
last = os.clock()
if not hitch and now >= spec.startsAt and request then
local u = ((now + lead - spec.startsAt + (spec.phase or 0)) / half) % 2
local pos = u <= 1 and u or 2 - u
if math.abs(pos - spec.centers[1]) <= tol then
local sent = os.clock()
Fish.tapped = true
local ok, res = pcall(function() return request:InvokeServer("fishTap", spec.token) end)
local took = os.clock() - sent
STATS.rtt = STATS.rtt and (STATS.rtt * 0.7 + took * 0.3) or took
if not (ok and type(res) == "table" and (res.miss or 0) > 0) then return end
judge(false)
tol = math.min(tol, 0.05)
task.wait(half * 0.5)
last = os.clock()
end
end
task.wait()
end
end)
elseif kind == "fishGameEnd" then
Fish.last = os.clock()
if STATS.setFps then STATS.setFps(false) end
if Fish.tapped then judge(data.success == true) end
if data.success then
landed = os.clock()
setStatus("ได้ปลา ✔")
else
Fish.lost = Fish.lost + 1
setStatus("หลุด: " .. tostring(data.reason))
end
end
end
Fish.link()

function Fish.stop()
Fish.on = false
Fish.run += 1
end
function Fish.start()
Fish.link()
Fish.on = true
Fish.run += 1
Fish.cast()
end

function Fish.stalled()
local now = os.clock()
Fish.settle()
if not acked and now - castAt > 3 then return true end
if ended and now - Fish.last > 3 then return true end
if now - Fish.last > 14 then return true end
local pg = lp:FindFirstChild("PlayerGui")
local gui = pg and pg:FindFirstChild("RPSet2Gui")
local hud = gui and gui:FindFirstChild("FishingHud")
return hud ~= nil and not hud.Visible and now - castAt > 3
end
function Fish.destroy()
Fish.stop()
if conn then conn:Disconnect() end
end
function Fish.reelIn()
local pg = lp:FindFirstChild("PlayerGui")
local gui = pg and pg:FindFirstChild("RPSet2Gui")
local hud = gui and gui:FindFirstChild("FishingHud")
local tile = hud and hud:FindFirstChild("RightTile")
local b = tile and tile:FindFirstChildOfClass("TextButton")
b = (hud and hud:FindFirstChild("StopBtn", true)) or b
if hud and not hud.Visible then return end
local ok = ask(request, 2, "fishStop")
if ok and not (hud and hud.Visible) then return end
if b and firesignal then STATS.bounded(1.5, firesignal, b.Activated) end
end
end


local FACE_FILE = "Saimai_Face.json"
local faceDir = nil
pcall(function()
local d = HttpService:JSONDecode(readfile(FACE_FILE))
faceDir = Vector3.new(d[1], 0, d[2])
end)
local function saveFacing()
local hrp = rootPart()
if not hrp then return end
local v = hrp.CFrame.LookVector
faceDir = Vector3.new(v.X, 0, v.Z).Unit
pcall(function() writefile(FACE_FILE, HttpService:JSONEncode({ faceDir.X, faceDir.Z })) end)
setStatus("จำทิศหันหน้าแล้ว")
end

local function freeBody()
local hum, hrp = humanoid(), rootPart()
if not (hum and hrp) then return end
if hum.SeatPart then
local weld = hum.SeatPart and hum.SeatPart:FindFirstChild("SeatWeld")
hum.Sit = false
hum:ChangeState(Enum.HumanoidStateType.Jumping)
task.wait(0.2)
if seated() and weld then weld:Destroy() end
end
hum.Sit = false
hum.PlatformStand = false
hrp.Anchored = false
end



function STATS.mayRun()
if STATS.noRun and os.clock() > STATS.noRun then STATS.noRun, STATS.runBad = nil, 0 end
return not (STATS.noRun or STATS.tired or os.clock() < (STATS.slowUntil or 0))
end
function STATS.go(hum, dir)
hum:Move(hum.WalkSpeed > 11 and not STATS.mayRun() and dir * (7.2 / hum.WalkSpeed) or dir, false)
end
function STATS.bindWalk(hum, state)
local stopped, mark, markAt = false, nil, 0
pcall(function() RunService:UnbindFromRenderStep("SaimaiWalk") end)
local run
RunService:BindToRenderStep("SaimaiWalk", Enum.RenderPriority.Input.Value + 1, function()
STATS.frameAt = os.clock()
local move, beat = state()
if os.clock() - beat < 0.7 then
stopped = false
STATS.go(hum, move)
local hrp = move.Magnitude > 0.1 and rootPart()
if hrp then
if not mark or (hrp.Position - mark).Magnitude > 2 or os.clock() - (STATS.moveSeen or 0) > 1 then
mark, markAt = hrp.Position, os.clock()
elseif os.clock() - markAt > 3 then
markAt = os.clock()
hum.Sit = false
hum.PlatformStand = false
hum.Jump = true
end

local now, power = os.clock(), tonumber(lp:GetAttribute("Stamina"))
if power and power < 15 then STATS.tired = true elseif not power or power > 80 then STATS.tired = false end
if hum.WalkSpeed > 15 and move.Magnitude > 0.5 and STATS.mayRun() and lp:GetAttribute("SaimaiInfStamina") ~= true then
run = run or { at = now, pos = hrp.Position, power = power or 0 }
if now - run.at > 1.2 then
if (hrp.Position - run.pos).Magnitude > 10 then
if power and power <= run.power - 4 then
STATS.runBad = 0
else
STATS.runBad = (STATS.runBad or 0) + 1
STATS.slowUntil = now + 10
if STATS.runBad >= 2 or not power then STATS.noRun = now + 1800 end
end
end
run = nil
end
else
run = nil
end
local fresh = os.clock() - (STATS.moveSeen or 0) > 1
STATS.moveSeen = os.clock()
if fresh or not STATS.moveFrom or (hrp.Position - STATS.moveFrom).Magnitude > 2 then
STATS.moveFrom, STATS.moveAt = hrp.Position, os.clock()
end
end
elseif not stopped then
stopped = true
hum:Move(Vector3.zero, false)
end
end)
end
function STATS.release()
pcall(function() RunService:UnbindFromRenderStep("SaimaiWalk") end)
STATS.moveFrom, STATS.weAnchored = nil, false
local hum, hrp = humanoid(), rootPart()
if hum then
hum:Move(Vector3.zero, false)
hum.PlatformStand = false
end
if hrp then hrp.Anchored = false end
pcall(function()
for _, part in ipairs(lp.Character:GetDescendants()) do
if part:IsA("BasePart") and part.Anchored then part.Anchored = false end
end
end)
if hum and hum.WalkSpeed < 1 then hum.WalkSpeed = 7.2 end
end
task.defer(function() pcall(STATS.release) end)


local noclipHold = false
local function noclip() end


local function hop(target, alive)
local hrp = rootPart()
if not hrp or seated() or STATS.held() or not alive() then return false end
if os.clock() - (STATS.hopAt or -99) < 20 then return false end
local off = Vector3.new(target.X - hrp.Position.X, 0, target.Z - hrp.Position.Z)
if off.Magnitude < 0.1 then return true end
STATS.hopAt = os.clock()
local look = hrp.CFrame.LookVector
local pos = hrp.Position + off.Unit * math.min(3, off.Magnitude) + Vector3.new(0, 0.5, 0)
hrp.CFrame = CFrame.lookAt(pos, pos + Vector3.new(look.X, 0, look.Z))
task.wait(0.3)
return hrp.Parent ~= nil
end

local planPath, markBad, walkable
do
local bad = {}
local function badKey(x, z) return math.floor(x / 4 + 0.5) .. ":" .. math.floor(z / 4 + 0.5) end
function markBad(v) bad[badKey(v.X, v.Z)] = os.clock() + 60 end

local rp, op
local function refresh()
for k, untilAt in pairs(bad) do
if untilAt < os.clock() then bad[k] = nil end
end
local ignore = {}
for _, pl in ipairs(Players:GetPlayers()) do
if pl.Character then ignore[#ignore + 1] = pl.Character end
end
rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = ignore
rp.RespectCanCollide = true
op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
op.FilterDescendantsInstances = ignore
op.RespectCanCollide = true
end


function walkable(a, x, z)
if not rp then refresh() end
local dx, dz = x - a.X, z - a.Z
local dist = math.sqrt(dx * dx + dz * dz)
if dist < 0.1 then return a end
local n = math.ceil(dist / 3)
local prev = a
for i = 1, n do
local px, pz = a.X + dx * i / n, a.Z + dz * i / n
local hit = workspace:Raycast(Vector3.new(px, prev.Y + 3.5, pz), Vector3.new(0, -9, 0), rp)
if not hit or hit.Material == Enum.Material.Water or math.abs(hit.Position.Y - prev.Y) > 2.6 then return nil end
local cur = Vector3.new(px, hit.Position.Y, pz)
local from = prev + Vector3.new(0, 2.8, 0)
local move = cur - prev
if workspace:Blockcast(CFrame.lookAt(from, from + move), Vector3.new(2.6, 3.2, 0.4), move, rp) then return nil end
prev = cur
end
return prev
end

local function push(heap, node)
local i = #heap + 1
while i > 1 and heap[i // 2].f > node.f do
heap[i] = heap[i // 2]
i //= 2
end
heap[i] = node
end
local function pop(heap)
local top, last = heap[1], table.remove(heap)
if #heap > 0 then
local i = 1
while i * 2 <= #heap do
local c = i * 2
if c < #heap and heap[c + 1].f < heap[c].f then c += 1 end
if heap[c].f >= last.f then break end
heap[i] = heap[c]
i = c
end
heap[i] = last
end
return top
end


local function search(start, to, radius, cell, margin, alive)
local minX, maxX = math.min(start.X, to.X) - margin, math.max(start.X, to.X) + margin
local minZ, maxZ = math.min(start.Z, to.Z) - margin, math.max(start.Z, to.Z) + margin
local function h(x, z) return math.sqrt((x - to.X) ^ 2 + (z - to.Z) ^ 2) end
local first = { ix = 0, iz = 0, pos = start, g = 0, f = h(start.X, start.Z), risk = 0 }
local open, seen = { first }, { ["0:0"] = first }
local best, bestH, count = first, first.f, 0
local goal
local began, slice = os.clock(), os.clock()
while #open > 0 and count < 9000 and alive() and os.clock() - began < 3.5 do
local n = pop(open)
if not n.closed then
n.closed = true
count += 1
if os.clock() - slice > 0.02 then
task.wait()
slice = os.clock()
Guard.touch()
end
local d = h(n.pos.X, n.pos.Z)
if d < bestH then best, bestH = n, d end
if d <= math.max(radius, cell) then goal = n break end
for dx = -1, 1 do
for dz = -1, 1 do
if dx ~= 0 or dz ~= 0 then
local ix, iz = n.ix + dx, n.iz + dz
local key = ix .. ":" .. iz
local x, z = start.X + ix * cell, start.Z + iz * cell
local m = seen[key]
local blocked = bad[badKey(x, z)]
if not (m and m.closed) and not (blocked and blocked > os.clock())
and x >= minX and x <= maxX and z >= minZ and z <= maxZ then
local step = cell * ((dx ~= 0 and dz ~= 0) and 1.414 or 1)
if not m or n.g + step < m.g then
local pos = walkable(n.pos, x, z)
if pos then
local nearStart = (pos - start).Magnitude < 6

if nearStart or #workspace:GetPartBoundsInBox(CFrame.new(pos + Vector3.new(0, 2.9, 0)), Vector3.new(2.6, 3, 2.6), op) == 0 then
local risk = #workspace:GetPartBoundsInBox(CFrame.new(pos + Vector3.new(0, 2.9, 0)), Vector3.new(6, 3, 6), op) > 0 and 0.8 or 0
local g = n.g + step * (1 + risk)
if not m or g < m.g then
local node = { ix = ix, iz = iz, pos = pos, g = g, f = g + h(x, z) * 1.15, parent = n }
seen[key] = node
push(open, node)
end
end
end
end
end
end
end
end
end
end
local n = goal or best
local raw = {}
while n do
table.insert(raw, 1, n.pos)
n = n.parent
end

local out, i = {}, 1
while i < #raw do
local k = math.min(#raw, i + 10)
while k > i + 1 and not walkable(raw[i], raw[k].X, raw[k].Z) do k -= 1 end
out[#out + 1] = { pos = raw[k], jump = raw[k].Y - raw[i].Y > 1.2 }
i = k
end
return out, goal ~= nil
end

function planPath(to, radius, alive)
local hrp, hum = rootPart(), humanoid()
if not (hrp and hum) then return { { pos = to } }, false end
refresh()
local feet = Vector3.new(hrp.Position.X, hrp.Position.Y - hum.HipHeight - hrp.Size.Y / 2, hrp.Position.Z)
local flatDist = Vector3.new(to.X - feet.X, 0, to.Z - feet.Z).Magnitude
local aim, full = to, true
if flatDist > 300 then
aim = feet + Vector3.new(to.X - feet.X, 0, to.Z - feet.Z).Unit * 300
radius, full = 8, false
end
if walkable(feet, aim.X, aim.Z) then return { { pos = aim } }, full end
setStatus("มีอะไรขวาง กำลังหาทางอ้อม...")
local list, ok = search(feet, aim, radius, 4, 60, alive)
if not ok then
local list2, ok2 = search(feet, aim, radius, flatDist < 90 and 2.5 or 4, flatDist < 90 and 70 or 150, alive)
if ok2 or #list2 > #list then list, ok = list2, ok2 end
end
if ok then list[#list + 1] = { pos = aim } end
return list, ok and full
end
end


local function backOff(alive, setMove)
local hum, hrp = humanoid(), rootPart()
if not (hum and hrp) or seated() then return end
local look = hrp.CFrame.LookVector
local away = Vector3.new(-look.X, 0, -look.Z)
away = away.Magnitude > 0.1 and away.Unit or Vector3.new(1, 0, 0)
local feet = Vector3.new(hrp.Position.X, hrp.Position.Y - hum.HipHeight - hrp.Size.Y / 2, hrp.Position.Z)
local dir, dist
for _, d in ipairs({ 9, 5 }) do
for _, deg in ipairs({ 0, 45, -45, 90, -90, 135, -135 }) do
local a = math.rad(deg)
local c, sn = math.cos(a), math.sin(a)
local v = Vector3.new(away.X * c - away.Z * sn, 0, away.X * sn + away.Z * c)
if walkable(feet, feet.X + v.X * d, feet.Z + v.Z * d) then dir, dist = v, d break end
end
if dir then break end
end
if not dir then
hum.Jump = true
hop(hrp.Position + away * 3, alive)
return
end
setStatus("ถอยออกมาก่อน แล้วไปใหม่")
local start, began = hrp.Position, os.clock()
while alive() and hrp.Parent and os.clock() - began < 1.5 do
local moved = Vector3.new(hrp.Position.X - start.X, 0, hrp.Position.Z - start.Z).Magnitude
if moved >= dist - 1 then break end
setMove(dir)
task.wait()
end
setMove(Vector3.zero)
end



function STATS.shift(down)
if (STATS.shiftDown == true) == down then return end
STATS.shiftDown = down
game:GetService("VirtualInputManager"):SendKeyEvent(down, Enum.KeyCode.LeftShift, false, game)
end
function STATS.pcRun()
local hum = humanoid()
if not hum or seated() or os.clock() - (STATS.moveSeen or 0) > 0.6 or not STATS.mayRun()
or UIS:GetFocusedTextBox() then return STATS.shift(false) end
if not STATS.shiftDown then return STATS.shift(true) end
local ok, held = pcall(function() return UIS:IsKeyDown(Enum.KeyCode.LeftShift) end)
if ok and not held then STATS.shiftDown = false STATS.shift(true) end
end
function STATS.walkMode()
pcall(function()
if PC.on then return STATS.pcRun() end
local hum, ch = humanoid(), lp.Character
if not hum or seated() then return end
if os.clock() - (STATS.moveSeen or 0) > 0.6 then return end

local on = hum.WalkSpeed > 11 or ch:GetAttribute("Saimai_LocoAnim") == "LocoSprint"
if on == STATS.mayRun() then STATS.runFails = 0 return end
if hum.WalkSpeed < 5 then return end
local fails = STATS.runFails or 0
if os.clock() - (STATS.runTried or -9) < (fails >= 6 and 10 or 1) then return end
local gui = lp.PlayerGui:FindFirstChild("SaimaiMobileControlsGui")
local layer = gui and gui:FindFirstChild("ButtonsLayer")
local btn = layer and layer:FindFirstChild("MBtn_sprint")
if not btn and gui then
for _, o in ipairs(gui:GetDescendants()) do
if o:IsA("TextLabel") and (o.Text == "วิ่งเร็ว" or o.Text == "วิ่งไว") then btn = o.Parent break end
end
end
if not (btn and btn.Visible and gui.Enabled) then return end
STATS.runTried, STATS.runFails = os.clock(), fails + 1
local input = game:GetService("VirtualInputManager")
local at = STATS.point and STATS.point(btn)
or (btn.AbsolutePosition + btn.AbsoluteSize / 2 + game:GetService("GuiService"):GetGuiInset())
local restore = STATS.uncover and STATS.uncover(btn) or function() end
if fails % 3 == 2 then
PC.mouse(input, at.X, at.Y, true)
task.wait(0.08)
PC.mouse(input, at.X, at.Y, false)
else
PC.touch(input, 8, 0, at.X, at.Y)
task.wait(0.08)
PC.touch(input, 8, 2, at.X, at.Y)
end
restore()
task.wait(0.4)
if fails + 1 == 4 then
pcall(function()
game:GetService("StarterGui"):SetCore("SendNotification", { Title = "กดปุ่มวิ่งไม่ติด", Duration = 8,
Text = ("speed %.1f | จุดกด %d,%d"):format(hum.WalkSpeed, at.X, at.Y) })
end)
end
end)
end

local function walkOnce(target, alive, radius)
freeBody()
local hum, hrp = humanoid(), rootPart()
if not (hum and hrp) then return false end

local moveDir, beat = Vector3.zero, os.clock()
STATS.bindWalk(hum, function() return moveDir, beat end)

local function flatTo(v) return Vector3.new(v.X - hrp.Position.X, 0, v.Z - hrp.Position.Z) end
STATS.phase = "หาทาง"
local list, i, stuck, wpBest, wpAt, checkAt, plannedAt
local deadline = os.clock() + flatTo(target).Magnitude / 6 + 45
local function replan()
moveDir = Vector3.zero
local began = os.clock()
local ok, found = pcall(planPath, target, radius, alive)
if not ok then warn("[Saimai] หาทางพลาด: " .. tostring(found)) end
list = (ok and found and #found > 0) and found or { { pos = target } }
i, wpBest, wpAt = 1, math.huge, os.clock()
checkAt, plannedAt = os.clock() + 0.4, os.clock()
deadline += os.clock() - began
end
stuck = 0
replan()
local done = false

while alive() and hum.Health > 0 and hrp.Parent and os.clock() < deadline do
beat = os.clock()
STATS.phase = "เดิน"
local goal = flatTo(target)
if goal.Magnitude < radius then done = true break end

if os.clock() - (STATS.frameAt or 0) > 0.5 then STATS.go(hum, moveDir) end

while i < #list and flatTo(list[i].pos).Magnitude < 2.5 do
i += 1
stuck, wpBest, wpAt = 0, math.huge, os.clock()
if list[i].jump then hum.Jump = true end
end
local off = flatTo(list[i].pos)

local last = list[i].pos - target
local atEnd = math.sqrt(last.X * last.X + last.Z * last.Z) < 1.5
if off.Magnitude < 2.5 and not atEnd then
if os.clock() - plannedAt > 1 then replan() else moveDir = goal.Unit end
else
local dir = off.Magnitude > 0.1 and off.Unit or goal.Unit
if off.Magnitude < wpBest - 0.8 then
wpBest, wpAt = off.Magnitude, os.clock()
elseif os.clock() - wpAt > 1.2 then
if radius >= 3 and goal.Magnitude < radius + 6 then done = true break end
stuck += 1
hum.Jump = true
markBad(hrp.Position + dir * 3)
backOff(alive, function(v) moveDir, beat = v, os.clock() end)
if stuck >= 3 then
moveDir = Vector3.zero
setStatus("ติดจริง วาปออกไปนิด")
hop(hrp.Position + dir * 3, alive)
end
replan()
continue
end

if os.clock() > checkAt then
checkAt = os.clock() + 0.4
local feet = Vector3.new(hrp.Position.X, hrp.Position.Y - hum.HipHeight - hrp.Size.Y / 2, hrp.Position.Z)
local ahead = hrp.Position + dir * math.min(7, off.Magnitude)
if goal.Magnitude > 6 and os.clock() - plannedAt > 2 and not walkable(feet, ahead.X, ahead.Z) then
replan()
continue
end
end
moveDir = dir * math.clamp(goal.Magnitude / 6, 0.45, 1)
end
task.wait()
end

RunService:UnbindFromRenderStep("SaimaiWalk")
hum:Move(Vector3.zero, false)
return done
end


function STATS.roadPath(from, target)
local function flatD(a, b) local x, z = a.X - b.X, a.Z - b.Z return math.sqrt(x * x + z * z) end
if flatD(from, target) < 120 then return nil end
local g = STATS.graph
if not g then
g = { pos = {}, adj = {} }
local lists = {}
local function add(r, every)
local thin = {}
for i, v in ipairs(r or {}) do if i % every == 1 or i == #r then thin[#thin + 1] = v end end
lists[#lists + 1] = thin
end
add(savedRoutes.sell, 2) add(savedRoutes.fish, 2)
add(savedRoutes.old.sell, 3) add(savedRoutes.old.fish, 3)
for _, r in ipairs(savedRoutes.pounds) do add(r, 2) end
local pos, adj = g.pos, g.adj
local function link(a, b, c)
table.insert(adj[a], { b, c })
table.insert(adj[b], { a, c })
end
for _, r in pairs(lists) do
for i, v in ipairs(r) do
pos[#pos + 1] = v
adj[#pos] = {}
if i > 1 and flatD(v, r[i - 1]) < 60 then link(#pos, #pos - 1, flatD(v, r[i - 1])) end
end
end
for i = 1, #pos do
for j = i + 2, #pos do
local d = flatD(pos[i], pos[j])
if d <= 22 and math.abs(pos[i].Y - pos[j].Y) < 6 then link(i, j, d * 1.2) end
end
end
STATS.graph = g
end
local pos, adj, n = g.pos, g.adj, #g.pos
if n == 0 then return nil end

local dist, prev, done = {}, {}, {}
for i = 1, n do dist[i] = flatD(from, pos[i]) * 4 end
local best, at = flatD(from, target) * 8, nil
for _ = 1, n do
local u, du = nil, math.huge
for i = 1, n do
if not done[i] and dist[i] < du then u, du = i, dist[i] end
end
if not u or du >= best then break end
done[u] = true
local out = du + flatD(pos[u], target) * 8
if out < best then best, at = out, u end
for _, e in ipairs(adj[u]) do
if du + e[2] < dist[e[1]] then dist[e[1]], prev[e[1]] = du + e[2], u end
end
end
if not at then return nil end
local path = {}
while at do
table.insert(path, 1, pos[at])
at = prev[at]
end
return #path >= 4 and path or nil
end

function STATS.roadWalk(target, placeName, alive)
freeBody()
local hum, hrp = humanoid(), rootPart()
if not (hum and hrp) then return end
local path = STATS.roadPath(hrp.Position, target)
if not path then return end
local function flatTo(v) return Vector3.new(v.X - hrp.Position.X, 0, v.Z - hrp.Position.Z) end
local total = flatTo(path[1]).Magnitude
for i = 2, #path do total = total + (path[i] - path[i - 1]).Magnitude end
local move, beat = Vector3.zero, os.clock()
STATS.bindWalk(hum, function() return move, beat end)
STATS.phase = "เดินถนน"
pcall(function()
local i, best, since, stuck = 1, math.huge, os.clock(), 0
local deadline = os.clock() + total / 6 + 60
while alive() and hum.Health > 0 and hrp.Parent and i <= #path and os.clock() < deadline do
beat = os.clock()
if os.clock() - (STATS.frameAt or 0) > 0.5 then STATS.go(hum, move) end
local off = flatTo(path[i])
if off.Magnitude < 4.5 then
i, best, since = i + 1, math.huge, os.clock()
else
move = off.Unit
if off.Magnitude < best - 0.8 then
best, since = off.Magnitude, os.clock()
elseif os.clock() - since > 1.5 then
stuck = stuck + 1
hum.Jump = true
if stuck == 2 then backOff(alive, function(v) move, beat = v, os.clock() end) end
if stuck >= 3 then
move = Vector3.zero
local j = math.min(i + 2, #path)
hop(path[j], alive)
break
end
best, since = math.huge, os.clock()
end
setStatus(("เดินตามถนนไป%s %d/%d"):format(placeName, i, #path))
end
task.wait()
end
end)
RunService:UnbindFromRenderStep("SaimaiWalk")
hum:Move(Vector3.zero, false)
end

local function walkFar(target, placeName, alive, radius)
radius = radius or 2
for _ = 1, 3 do
local hrp = rootPart()
if not (alive() and hrp) or not STATS.roadPath(hrp.Position, target) then break end
local from = hrp.Position
local ok, err = pcall(STATS.roadWalk, target, placeName, alive)
if not ok then warn("[Saimai] เดินตามถนนพลาด: " .. tostring(err)) end
hrp = rootPart()
if not hrp or (hrp.Position - from).Magnitude < 20 then break end
end
for try = 1, 3 do
if not alive() then return false end
if try > 1 then
backOff(alive, function(v)
local hum = humanoid()
if hum then STATS.go(hum, v) end
end)
end
setStatus("เดินไป" .. placeName .. (try > 1 and (" (ลองรอบ " .. try .. ")") or "..."))
local ok, arrived = pcall(walkOnce, target, alive, radius)
if not ok then
warn("[Saimai] เดินพลาด: " .. tostring(arrived))
pcall(function() RunService:UnbindFromRenderStep("SaimaiWalk") end)
local hum = humanoid()
if hum then hum:Move(Vector3.zero, false) end
elseif arrived then
return true
end
task.wait(0.3)
end

local hrp = rootPart()
return alive() and hrp ~= nil
and Vector3.new(target.X - hrp.Position.X, 0, target.Z - hrp.Position.Z).Magnitude < radius + (radius >= 3 and 6 or 2)
end

local function walkTo(target, placeName, alive, radius)
local hrp = rootPart()
if hrp and flat(hrp.Position, target) > 600 then STATS.onFoot = os.clock() end
local arrived = walkFar(target, placeName, alive, radius)
if STATS.onFoot then STATS.onFoot, STATS.walkedAt = nil, os.clock() end
return arrived
end

local function findWaterDir(origin)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { lp.Character }
rp.IgnoreWater = false
for dist = 6, 60, 3 do
local sum = Vector3.zero
for i = 0, 23 do
local a = i / 24 * math.pi * 2
local dir = Vector3.new(math.cos(a), 0, math.sin(a))
local hit = workspace:Raycast(origin + dir * dist + Vector3.new(0, 10, 0), Vector3.new(0, -60, 0), rp)
if hit then
local name = hit.Instance.Name:lower()
if hit.Material == Enum.Material.Water or name:find("water") or name:find("น้ำ") then sum += dir end
end
end
if sum.Magnitude > 0.1 then return sum.Unit end
end
return nil
end

local function faceWater()
local hrp = rootPart()
if not hrp then return end
local dir = faceDir or findWaterDir(hrp.Position)
if dir then hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + dir) end
end


local applyNear, nextSpot
do
local base, waterDir, shift = STAND_POS, nil, 0
local function groundY(pos)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { lp.Character }
rp.RespectCanCollide = true
local hit = workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, -9, 0), rp)
return hit and hit.Material ~= Enum.Material.Water and hit.Position.Y or nil
end
local function taken(pos, radius)
for _, pl in ipairs(Players:GetPlayers()) do
local other = pl ~= lp and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
if other and (other.Position - pos).Magnitude < (radius or 5) then return true end
end
return false
end

local depth, tried = 0, {}
local function waterAhead(pos)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { lp.Character }
rp.IgnoreWater = false
for d = 2, 16, 2 do
local hit = workspace:Raycast(pos + waterDir * d + Vector3.new(0, 10, 0), Vector3.new(0, -60, 0), rp)
local name = hit and hit.Instance.Name:lower() or ""
if hit and (hit.Material == Enum.Material.Water or name:find("water") or name:find("น้ำ")) then return true end
end
return false
end

local SPOTS = {
{ 7260.74, -72.82, -0.141, 0.990 },
{ 7273.41, -65.93, -0.210, 0.978 },
{ 7269.71, -67.73, -0.422, 0.907 },
{ 7281.24, -61.57, 0.104, 0.995 },
{ 7286.99, -57.60, 0.608, 0.794 },
{ 7284.41, -59.43, -0.617, 0.787 },
{ 7291.83, -62.69, 0.912, -0.411 },
{ 7314.61, -104.37, 0.917, 0.398 },
{ 7312.65, -97.83, 0.248, 0.969 },
{ 7307.72, -91.17, 0.447, 0.895 },
{ 7302.85, -81.82, -0.037, 0.999 },
{ 7297.60, -72.00, -0.164, 0.986 } }
local cur, used = nil, {}
local function spotPos(i) return Vector3.new(SPOTS[i][1], 636.72, SPOTS[i][2]) end
local function choose()
for _ = 1, 2 do
local pick, best = nil, math.huge
for k = 0, #SPOTS - 1 do
local i = (lp.UserId + k) % #SPOTS + 1
if not used[i] and not taken(spotPos(i), 3) then
if not cur then return i end
local d = (spotPos(i) - spotPos(cur)).Magnitude
if d < best then pick, best = i, d end
end
end
if pick then return pick end
table.clear(used)
end
return nil
end
local function useSpot()
faceDir = Vector3.new(SPOTS[cur][3], 0, SPOTS[cur][4]).Unit
waterDir = faceDir
STATS.fishBase = spotPos(cur)
STAND_POS = STATS.here or spotPos(cur)
end
function nextSpot()
STATS.here = nil
if cur then
if (Fish.dry or 0) <= 1 then table.clear(used) end
used[cur] = true
cur = choose() or cur
return true
end
if not waterDir then return false end
if (Fish.dry or 0) <= 1 then table.clear(tried) end
local side = Vector3.new(-waterDir.Z, 0, waterDir.X)
local way = lp.UserId % 2 == 0 and 1 or -1
tried[depth .. ":" .. shift] = true
for _ = 1, 4 do
local origin = STATS.fishBase + waterDir * depth
local y, best = groundY(origin), nil
local needWater = waterAhead(origin)
for o = -30, 30, 5 do
local c = origin + side * o
local gy = groundY(c)
if not tried[depth .. ":" .. o] and not taken(c) and STATS.inZone(c) ~= false
and gy and (not y or math.abs(gy - y) < 2) and (not needWater or waterAhead(c)) then
local cost = math.abs(o - shift) - (o * way > 0 and 0.5 or 0)
if not best or cost < best.cost then best = { cost = cost, o = o } end
end
end
if best then
shift = best.o
return true
end
depth = depth == 0 and -3 or depth == -3 and 2 or 0
if depth == 0 then table.clear(tried) end
end
return false
end
function applyNear()
if STATS.here and taken(STATS.here, 3) then STATS.here = nil end
if not cur or (not STATS.here and taken(spotPos(cur), 3)) then cur = choose() end
if cur then return useSpot() end
local point
pcall(function()
local d = HttpService:JSONDecode(readfile("Saimai_Warp.json"))
local v = Vector3.new(d[1], d[2], d[3])
if (v - base).Magnitude < 60 then point = v; faceDir = Vector3.new(d[4], 0, d[5]).Unit end
end)
waterDir = faceDir or waterDir or findWaterDir(point or base)
if not waterDir then return end
local near = (tonumber(CFG.near) or 2) - (point and 2 or 0)
STATS.fishBase = (point or base) + waterDir * near
local spot = STATS.fishBase + waterDir * depth
local side = Vector3.new(-waterDir.Z, 0, waterDir.X)
if STATS.here then
if not taken(STATS.here) then STAND_POS = STATS.here return end
STATS.here = nil
end
local pos = spot + side * shift
if taken(pos) then
local y = groundY(spot)
local way = lp.UserId % 2 == 0 and 1 or -1
for _, k in ipairs({ 0, 6, -6, 12, -12, 18, -18, 24, -24 }) do
k = k * way
local c = spot + side * k
local gy = groundY(c)
if not taken(c) and (k == 0 or (y and gy and math.abs(gy - y) < 1.5)) then
shift, pos = k, c
setStatus("มีคนอยู่จุดตก ย้ายไปข้าง ๆ")
break
end
end
end
STAND_POS = pos
end
end



local gpsMod
local function fetchRoad()
if not gpsMod then
local ok, mod = STATS.bounded(5, function() return require(RS.Shared.GpsRoute) end)
if not ok or type(mod) ~= "table" then return nil end
gpsMod = mod
end
if type(gpsMod.path3) ~= "function" then return nil end
local ok, list, counter = pcall(gpsMod.path3)
if not ok or type(list) ~= "table" or #list < 2 then return nil end
local pts = {}
for i, v in ipairs(list) do
if typeof(v) == "Vector3" then pts[i] = v end
end
if #pts < 2 then return nil end
return pts, counter
end

local function pathfindRoute(from, to)
local pts = {}
STATS.bounded(8, function()
local path = PathfindingService:CreatePath({ AgentRadius = 6, AgentHeight = 6, AgentCanJump = false })
path:ComputeAsync(from, to)
if path.Status == Enum.PathStatus.Success then
for _, w in ipairs(path:GetWaypoints()) do pts[#pts + 1] = w.Position end
end
end)
return #pts > 0 and pts or nil
end


local token = 0
local flipFront = CFG.flip

local Drive = { busy = false }
local Farm = { on = false, run = 0 }
function Farm.stop()
Farm.on = false
Farm.run += 1
pcall(STATS.release)
end

local function stopAll(msg)
Farm.stop()
Fish.stop()
token += 1
Drive.busy = false
clearGameWaypoint()
if msg then setStatus(msg) end
end

local function driveTo(destKey, x, y, z)
local car, seat = currentCar()


local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
if not car or seat.Name ~= "VehicleSeat"
or (car.Name ~= lp.Name .. "sVehicle" and car:GetAttribute("SaimaiVehicleOwnerId") ~= lp.UserId) then
setStatus("ขึ้นรถก่อน (นั่งที่คนขับ)")
return
end

Fish.stop()
token += 1
local my = token
Drive.busy = true
local target = Vector3.new(x, y, z)
local maxSpeed = CFG.carSpeed
local presetRoute = destKey and savedRoutes.pick(destKey, car:GetPivot().Position, target)
if not presetRoute then
setGameWaypoint(x, z)
end

task.spawn(function()
local ran, why = pcall(function()
local route, counter, kind

if presetRoute then
route, kind = table.clone(presetRoute), "เส้นที่อัดเอง"
local last, near = #route, math.huge
for i, v in ipairs(route) do
local d = flat(v, target)
if d < near - 0.01 then last, near = i, d end
end
while #route > last do table.remove(route) end
else

local t0 = os.clock()
while my == token and os.clock() - t0 < 30 do
route, counter = fetchRoad()
if route then break end
setStatus(("รอเกมคำนวณเส้นถนน... %ds"):format(os.clock() - t0))
task.wait(0.2)
end
if my ~= token then return end
kind = "เส้นถนนเกม"
if not route then
route = pathfindRoute(seat.Position, target); kind = "Pathfinding"
if not route then route = { target }; kind = "ตรง" end
end
end

local function withDest(r)
local pts = table.clone(r)
if (pts[#pts] - target).Magnitude > 6 then pts[#pts + 1] = target end
return pts
end
route = withDest(route)
local lastFetch, idx = os.clock(), 1
local slowUntil = 0
do
local p, bd = car:GetPivot().Position, math.huge
for i, v in ipairs(route) do
local d = (v - p).Magnitude
if d < bd then idx, bd = i, d end
end
if presetRoute and (bd > 40 or STATS.pounded) then
local join = savedRoutes.fromPound(p, STATS.pounded and 400 or nil)
if not join then STATS.pounded = false end
STATS.join = join and math.floor((join[1] - p).Magnitude) or nil
if join then
local cut
join, cut = savedRoutes.cutIn(join, route)
idx = cut
slowUntil = #join + 3
if STATS.join > 25 then
local lead = pathfindRoute(seat.Position, join[1])
if lead then
slowUntil += #lead
for _, v in ipairs(join) do lead[#lead + 1] = v end
join = lead
end
end
else
join = pathfindRoute(seat.Position, route[idx])
slowUntil = join and #join + 3 or 0
end
if join and my == token then
for i = idx, #route do join[#join + 1] = route[i] end
route, idx = join, 1
end
end
end

do
local filled = {}
for i, v in ipairs(route) do
local from = route[i - 1]
local gap = from and (v - from).Magnitude or 0
for k = 1, gap > 30 and math.floor(gap / 12) - 1 or 0 do
filled[#filled + 1] = from + (v - from) * (k * 12 / gap)
end
filled[#filled + 1] = v
if i == idx then idx = -#filled end
end
route, idx = filled, math.abs(idx)
end

local char = lp.Character
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local filterList = { car, char }

local spawners = workspace:FindFirstChild("Vehicle_Spawners")
if spawners then filterList[#filterList + 1] = spawners end
local storeCar = workspace:FindFirstChild("StoreCarFolder")
if storeCar then filterList[#filterList + 1] = storeCar end
rp.FilterDescendantsInstances = filterList
local PROBE_UP = 60
local function groundAt(px, pz, fromY)
local hit = workspace:Raycast(Vector3.new(px, fromY + (presetRoute and 10 or PROBE_UP), pz), Vector3.new(0, -300, 0), rp)
return hit and hit.Position.Y or nil
end



local heightAbove = 0
do
local ok, cf, size = pcall(function() return car:GetBoundingBox() end)
if ok then
local bottomY = cf.Position.Y - size.Y / 2
heightAbove = car:GetPivot().Position.Y - bottomY
end
end



local hrp = char and char:FindFirstChild("HumanoidRootPart")
local seatOffset = hrp and seat.CFrame:ToObjectSpace(hrp.CFrame)






local chassisRoot = seat.AssemblyRootPart
local wheels = {}
for _, d in ipairs(car:GetDescendants()) do
if d:IsA("BasePart") and d ~= seat and d.Transparency < 0.95 then
local nl = d.Name:lower()
local inWheels, a = false, d.Parent
while a and a ~= car do
local an = a.Name:lower()
if an == "wheels" or an == "wheel" or an == "tires" or an == "tyres" then inWheels = true; break end
a = a.Parent
end
local byName = nl:find("wheel", 1, true) or nl:find("tire", 1, true) or nl:find("tyre", 1, true)
if (byName or inWheels) and not nl:find("spring", 1, true) and nl ~= "steeringwheel" then
local okRoot, root = pcall(function() return d.AssemblyRootPart end)
local safe = okRoot and root ~= chassisRoot
local sz = d.Size
local axisLocal, rad
if sz.X <= sz.Y and sz.X <= sz.Z then axisLocal, rad = Vector3.xAxis, math.max(sz.Y, sz.Z) / 2
elseif sz.Y <= sz.Z then axisLocal, rad = Vector3.yAxis, math.max(sz.X, sz.Z) / 2
else axisLocal, rad = Vector3.zAxis, math.max(sz.X, sz.Y) / 2 end
wheels[#wheels + 1] = { part = d, axisLocal = axisLocal, r = math.max(rad, 0.5), safe = safe }
end
end
end
local function spinWheels(dirv, upv, spd, dt)
local rollAxis = upv:Cross(dirv)
for _, w in ipairs(wheels) do
if w.safe and w.part.Parent then
local axisW = w.part.CFrame:VectorToWorldSpace(w.axisLocal)
local sp = rollAxis:Dot(axisW) * spd / w.r
pcall(function() w.part.AssemblyAngularVelocity = axisW * sp end)
end
end
end
local function resetWheels()
for _, w in ipairs(wheels) do
if w.safe and w.part.Parent then pcall(function() w.part.AssemblyAngularVelocity = Vector3.zero end) end
end
end
local wheelParts = {}
for _, w in ipairs(wheels) do
if w.safe then wheelParts[w.part] = true end
end




local body = {}
for _, p in ipairs(car:GetDescendants()) do
if p:IsA("BasePart") and not wheelParts[p] then body[#body + 1] = p end
end
local function still()
for _, p in ipairs(body) do
if p.Parent then
p.AssemblyLinearVelocity = Vector3.zero
p.AssemblyAngularVelocity = Vector3.zero
end
end
end
local function brake()
resetWheels()
still()
if seat:IsA("VehicleSeat") then
pcall(function() seat.Throttle = 0; seat.Steer = 0 end)
end
end

local speed = 0
local bestLeft, bestIdx, progressAt = math.huge, idx, os.clock()
local TURN_RATE = 2.2
local lastT = os.clock()

local function flatDist(a, b)
local dx, dz = a.X - b.X, a.Z - b.Z
return math.sqrt(dx * dx + dz * dz)
end

while my == token do
if hum and hum.SeatPart ~= seat then setStatus("ลงจากรถ"); break end
if not car.Parent then break end
local now = os.clock()
local dt = math.min(now - lastT, 0.1)
lastT = now

local pivot = car:GetPivot()
local pos = pivot.Position


if kind == "เส้นถนนเกม" and now - lastFetch > 0.3 then
lastFetch = now
local fresh, c2 = fetchRoad()
if fresh and c2 ~= counter then
counter = c2
route = withDest(fresh)
idx = 1
end
end


local best, bd = idx, math.huge
for i = idx, math.min(#route, idx + 60) do
local d = flatDist(route[i], pos)
if d < bd then best, bd = i, d end
end
idx = best


local lookahead = 14 + speed * 0.12
local ti = idx
while ti < #route and flatDist(route[ti], pos) < lookahead do ti += 1 end
local wp = route[ti]

local flat = Vector3.new(wp.X - pos.X, 0, wp.Z - pos.Z)
local distToDest = flatDist(target, pos)

if distToDest < 12 then
brake()
Drive.ok = true
break
end


if distToDest < bestLeft - 5 then bestLeft, progressAt = distToDest, now end
if presetRoute and idx > bestIdx then bestIdx, progressAt = idx, now end
if now - progressAt > 15 then setStatus("รถติด") break end

local fwd = seat.CFrame.LookVector * (flipFront and -1 or 1)
fwd = Vector3.new(fwd.X, 0, fwd.Z)
fwd = fwd.Magnitude > 0.01 and fwd.Unit or Vector3.new(0, 0, -1)
local dir = flat.Magnitude > 0.01 and flat.Unit or fwd

local err = math.atan2(fwd:Cross(dir).Y, fwd:Dot(dir))
local turnLimit = TURN_RATE * (1 - math.min(speed, 300) / 700) * dt
local dyaw = math.clamp(err, -turnLimit, turnLimit)

local want = maxSpeed * math.clamp(1 - math.abs(err) / 1.1, 0.25, 1)
if STATS.pounded and idx >= slowUntil then STATS.pounded = false end
if idx < slowUntil then
want = math.min(want, 70)
setStatus(STATS.join and ("ขับตามเส้นพาว %d/%d (เริ่มห่างเส้น %d)"):format(idx, slowUntil - 3, STATS.join)
or "รถอยู่ไกลเส้นพาว หาทางออกถนนเอง")
end
if now < (STATS.roadWaitUntil or 0) then want = math.min(want, 50) end
local BRAKE_DIST = 70
if distToDest < BRAKE_DIST then
local slow = math.clamp(distToDest / BRAKE_DIST, 0, 1)
want = math.min(want, 8 + (maxSpeed - 8) * slow)
end
local accel = (want > speed) and math.max(40, maxSpeed * 0.5) or math.max(80, maxSpeed * 0.9)
speed = speed + math.clamp(want - speed, -accel * dt, accel * dt)

local rot = CFrame.Angles(0, dyaw, 0)
local newFwd = rot:VectorToWorldSpace(fwd)
local newPos = pos + newFwd * (speed * dt)

local gy = groundAt(newPos.X, newPos.Z, pos.Y)
if not gy or (presetRoute and ti > idx and not groundAt(wp.X, wp.Z, pos.Y)) then STATS.roadWaitUntil = now + 0.7 end
local targetY = gy and (gy + heightAbove) or pos.Y

if presetRoute and bd < 40 and math.abs(targetY - route[idx].Y) > 5 then targetY = route[idx].Y end
newPos = Vector3.new(newPos.X, pos.Y + (targetY - pos.Y) * math.min(1, dt * 10), newPos.Z)

car:PivotTo(CFrame.new(newPos) * rot * (pivot - pivot.Position))
still()
spinWheels(newFwd, Vector3.yAxis, speed, dt)


if hrp and hrp.Parent and seatOffset then
hrp.CFrame = seat.CFrame * seatOffset
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
end

setStatus(("%s เหลือ %d  ·  ความเร็ว %d"):format(presetRoute and "ขับรถอยู่" or "ขับรถอยู่ (" .. kind .. ")", distToDest, speed))
RunService.Heartbeat:Wait()
end

brake()
if my == token and not presetRoute then clearGameWaypoint() end
if my == token then Drive.busy = false end
end)
if not ran then
warn("[Saimai] ขับรถพลาด: " .. tostring(why))
if my == token then Drive.busy = false end
end
end)
end


local function lockToggle()
local r = remoteAt("Vehicle_LockV2", "RemoteEvent")
if r then r:FireServer(lp.Name) end
end
local carLocked = false


local function myCar()
local name = lp.Name .. "sVehicle"
local function usable(c)
return c and c:IsA("Model") and not c:GetAttribute("SaimaiReturning") and c:FindFirstChildWhichIsA("VehicleSeat", true) ~= nil
end
local first = workspace:FindFirstChild(name)
if usable(first) then return first end
if first then
for _, c in ipairs(workspace:GetChildren()) do
if c.Name == name and usable(c) then return c end
end
end
return nil
end

local function driverSeat(car)
local chassis = car and car:FindFirstChild("Chassis")
local seat = chassis and chassis:FindFirstChild("VehicleSeat")
return seat or (car and car:FindFirstChildWhichIsA("VehicleSeat", true))
end

local function driverSeated()
local hum = humanoid()
local seat = driverSeat(myCar())
return hum ~= nil and seat ~= nil and hum.SeatPart == seat
end

local function tapSeat(car)
local chassis = car:FindFirstChild("Chassis")
local seat = chassis and chassis:FindFirstChild("VehicleSeat")
local tap = seat and seat:FindFirstChild("SeatTap", true)
if tap then tap:FireServer() end
end


function STATS.exitCar()
local hum = humanoid()
local seat = hum and hum.SeatPart
local car = myCar()
local exit = car and car:FindFirstChild("Remotes") and car.Remotes:FindFirstChild("ExitSeat")
for _ = 1, 2 do
if not seated() then break end
if exit then exit:FireServer() end
local t = os.clock()
while seated() and os.clock() - t < 1.2 do task.wait(0.05) end
end
if seat then freeBody() end
return not seated()
end

local function storeVehicle(car)
local folder, remote = workspace:FindFirstChild("Vehicle_Spawners"), RS:FindFirstChild("VehicleGarageAction")
if not (folder and remote) then setStatus("ไม่เจอระบบเก็บรถ") return false end
local function gone()
return not car:IsDescendantOf(workspace) or car:GetAttribute("SaimaiReturning") ~= nil
or car:FindFirstChildWhichIsA("VehicleSeat", true) == nil
end
local function waitGone(sec)
local t = os.clock()
while not gone() and os.clock() - t < sec do task.wait(0.05) end
return gone()
end
if gone() then return true end
local best, bestDist = nil, 80
local function away() return (best:GetPivot().Position - car:GetPivot().Position).Magnitude end
local from, atPad = os.clock(), false
for i = 1, 2 do
if flat(car:GetPivot().Position, Vector3.new(DEST[i].x, 0, DEST[i].z)) < 130 then atPad = true end
end
repeat
for _, m in ipairs(folder:GetChildren()) do
if m:IsA("Model") and m.Name:match("^Store%d*$") then
local dist = (m:GetPivot().Position - car:GetPivot().Position).Magnitude
if dist < bestDist then best, bestDist = m, dist end
end
end
if not best and atPad then
setStatus(("รอจุดเก็บรถโหลด... %d วิ"):format(os.clock() - from))
task.wait(0.5)
end
until best or not atPad or os.clock() - from > 8
if not best then setStatus(atPad and "จุดเก็บรถไม่โหลดขึ้นมา จอดไว้ก่อน" or "จอดรถไว้ข้างทาง") return false end


for try = 1, 3 do
setStatus(("กำลังเก็บรถ... %d/3 (ห่างจุด %d)"):format(try, away()))
remote:FireServer("store", best)
if waitGone(1.1) then return true end
end

local hint = lp.PlayerGui:FindFirstChild("GarageDriveStoreHint")
local pill = hint and hint.Enabled and hint:FindFirstChild("StorePill", true)
if pill and firesignal then
setStatus("กำลังเก็บรถ... กดปุ่มของเกม")
STATS.bounded(1.5, firesignal, pill.Activated)
if waitGone(1.1) then return true end
end

setStatus("กำลังเก็บรถ... ลงรถแล้วเก็บ")
STATS.exitCar()
for _ = 1, 2 do
remote:FireServer("store", best)
if waitGone(1.2) then return true end
end
local hum = humanoid()
pcall(function()
writefile("Saimai_Store.txt", ("เก็บไม่ได้ จุด %s ห่าง %.1f เบาะ %s"):format(best.Name, away(), tostring(hum and hum.SeatPart)))
end)
setStatus(("เก็บรถไม่ได้ (ห่างจุด %d) จอดไว้ก่อน ไปทำขั้นต่อไป"):format(away()))
return false
end

function STATS.park()
local car = myCar()
if car then storeVehicle(car) end
if seated() then STATS.exitCar() end
carLocked = false
return not seated()
end

local function boardSteps(car, alive)
local seat = driverSeat(car)
if not seat then return false end


local me = rootPart()
if me and not seated() and flat(me.Position, seat.Position) < 14 then
if carLocked then lockToggle(); carLocked = false; task.wait(0.4) end
tapSeat(car)
if waitFor(driverSeated, 1.2, alive) and driverSeated() then return true end
end
for attempt, offset in ipairs({ -4, 4, -6 }) do
if not (alive() and car.Parent) then return false end
if driverSeated() then return true end
if seated() then freeBody(); task.wait(0.5) end
walkTo(seat.Position + seat.CFrame.RightVector * offset, "ประตูคนขับ", alive, 3)
local hrp = rootPart()
if not hrp then return false end
if flat(hrp.Position, seat.Position) < 14 then
if carLocked then lockToggle(); carLocked = false; task.wait(0.4) end
for try = 1, 4 do
if seated() and not driverSeated() then freeBody(); task.wait(0.5) end
tapSeat(car)
if waitFor(driverSeated, 1.2, alive) and driverSeated() then return true end
if try == 3 and attempt > 1 then lockToggle(); task.wait(0.4) end
end
end
setStatus(("ขึ้นเบาะคนขับไม่ติด ลองใหม่ %d/3"):format(attempt))
end
return false
end


local UI = {}
local function guiAt(path)
local o = lp:FindFirstChild("PlayerGui")
for _, name in ipairs(path) do
o = o and o:FindFirstChild(name)
end
return o
end
local function shownGui(o)
if not (o and o:IsA("GuiObject")) or o.AbsoluteSize.X < 1 then return false end
while o and not o:IsA("PlayerGui") do
if o:IsA("GuiObject") and not o.Visible then return false end
if o:IsA("ScreenGui") and not o.Enabled then return false end
o = o.Parent
end
return true
end
local function screenPoint(btn)

return btn.AbsolutePosition + btn.AbsoluteSize / 2 + game:GetService("GuiService"):GetGuiInset()
end
local function vim() return game:GetService("VirtualInputManager") end
local tapFix = Vector2.zero
local function touchAt(p)
PC.touch(vim(), 7, 0, p.X, p.Y)
task.wait(0.03)
PC.touch(vim(), 7, 2, p.X, p.Y)
end

local TAP_FILE = "Saimai_Taps.json"
local TAP_NAMES = {
DiamondPrompt_VendingPrompt = "เปิดตู้", Tab_all = "แท็บทั้งหมด", Tile_Water = "น้ำ", Tile_Balt = "เหยื่อ",
Pay_bank = "จ่ายธนาคาร", BuyBtn = "ยืนยันซื้อ", EscCloseBtn = "ปิดร้าน",
OpenGarage = "เปิดเมนูรถ", SpawnActionBtn = "เบิกรถ",
}
local points = {}
local function notify(msg)
pcall(function()
game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Saimai", Text = msg, Duration = 2 })
end)
end
pcall(function()
local data = HttpService:JSONDecode(readfile(TAP_FILE))
for name, v in pairs(data) do
if TAP_NAMES[name] and type(v) == "table" and tonumber(v.x) and tonumber(v.y) then points[name] = v end
end
end)

local function onButton(btn, at)
local pg = lp:FindFirstChild("PlayerGui")
if not pg then return false end
for _, o in ipairs(pg:GetGuiObjectsAtPosition(at.X, at.Y)) do
if o == btn or o:IsDescendantOf(btn) then return true end
end
return false
end
function UI.forget()
table.clear(points)
pcall(function() writefile(TAP_FILE, "{}") end)
notify("ล้างจุดกดแล้ว")
end
function UI.teach()
if UI.teachConn then
UI.teachConn:Disconnect()
UI.teachConn = nil
notify("หยุดจำจุดกดแล้ว")
return false
end
UI.teachConn = UIS.InputBegan:Connect(function(i)
if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
local pg = lp:FindFirstChild("PlayerGui")
if not pg or (UI.covers and UI.covers(i.Position)) then return end
for _, obj in ipairs(pg:GetGuiObjectsAtPosition(i.Position.X, i.Position.Y)) do
local o = obj
while o and o ~= pg do
if TAP_NAMES[o.Name] then
local grid = o:FindFirstAncestorWhichIsA("ScrollingFrame")
points[o.Name] = { x = i.Position.X, y = i.Position.Y, scroll = grid and grid.CanvasPosition.Y or 0 }
pcall(function() writefile(TAP_FILE, HttpService:JSONEncode(points)) end)
notify("จำแล้ว: " .. TAP_NAMES[o.Name])
return
end
o = o.Parent
end
end
end)
notify("กดซื้อ/เบิกรถเอง 1 รอบได้เลย")
return true
end

function STATS.point(btn) return screenPoint(btn) + tapFix end
local TAPS = {
function(btn)
local inset = game:GetService("GuiService"):GetGuiInset()
local want = screenPoint(btn) - inset
local saved = points[btn.Name]
if saved then
local grid = btn:FindFirstAncestorWhichIsA("ScrollingFrame")
if grid then
grid.CanvasPosition = Vector2.new(0, saved.scroll or 0)
task.wait()
end
local at = Vector2.new(saved.x, saved.y)
if onButton(btn, at) then want = at end
end
local landed
local c = UIS.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.Touch then landed = Vector2.new(i.Position.X, i.Position.Y) end
end)
touchAt(want + inset + tapFix)
task.wait(0.05)
c:Disconnect()
if landed and (landed - want).Magnitude > 6 then
tapFix += want - landed
touchAt(want + inset + tapFix)
end
end,
function(btn)
local p = screenPoint(btn)
PC.mouse(vim(), p.X, p.Y, true)
task.wait(0.03)
PC.mouse(vim(), p.X, p.Y, false)
end,
function(btn) firesignal(btn.Activated) end,
function(btn) firesignal(btn.MouseButton1Click) end,
}

function STATS.clearScreen()
pcall(function()
local typing = UIS:GetFocusedTextBox()
if typing then typing:ReleaseFocus() end
end)
pcall(function()
if game:GetService("GuiService").MenuIsOpen ~= true then return end
vim():SendKeyEvent(true, Enum.KeyCode.Escape, false, game)
task.wait(0.05)
vim():SendKeyEvent(false, Enum.KeyCode.Escape, false, game)
task.wait(0.4)
end)
end

local function pressGui(btn, done, alive, touchOnly)
if not btn then return done() end
if done() then return true end
local used
if UI.hide then UI.hide(true) end
task.wait(0.05)
for _, tap in ipairs(touchOnly and { TAPS[1], TAPS[1], TAPS[1] } or TAPS) do
if not alive() or not btn.Parent then break end
STATS.bounded(3, tap, btn)
waitFor(done, 1, alive)
if done() then used = tap break end
end
if UI.hide then UI.hide(false) end
return done(), used
end
local function pressPrompt(prompt, done, alive)
if done() then return true end
if fireproximityprompt then STATS.bounded(2, fireproximityprompt, prompt) end
if waitFor(done, 1, alive) and done() then return true end
pcall(function()
prompt:InputHoldBegin()
task.wait(prompt.HoldDuration + 0.15)
prompt:InputHoldEnd()
end)
waitFor(done, 1, alive)
return done()
end
local function reachOf(prompt) return math.clamp(prompt.MaxActivationDistance * 0.6, 3, 8) end


local getInCar
do
local POUND_FEE = 1000
local PADS = {
spawn = { name = "Spawner", prompt = "VehicleSpawnerPrompt", menu = "Vehicle Spawner", label = "จุดเบิกรถ" },
pound = { name = "Impound", prompt = "VehicleImpoundPrompt", menu = "Vehicle Impound", label = "จุดพาวรถ" },
}

local padMemo = {
Spawner4 = { 7149.5, 635.5, -274.2 }, Spawner6 = { 6449.4, 635.6, -277.4 }, Impound5 = { 6509.1, 635.6, -277.5 },
Spawner11 = { 4627.1, 635.7, -456.7 },
Impound99 = { 4874.9, 635.6, -1422.6 },
}
pcall(function()
for k, v in pairs(HttpService:JSONDecode(readfile("Saimai_Pads.json"))) do
if type(v) == "table" and tonumber(v[1]) and tonumber(v[2]) and tonumber(v[3]) then padMemo[k] = v end
end
end)
local function promptPos(prompt)
local at = prompt.Parent
if at:IsA("Attachment") then return at.WorldPosition end
while at and not at:IsA("BasePart") do at = at.Parent end
return at and at.Position
end
function UI.notePads()
local folder, changed = workspace:FindFirstChild("Vehicle_Spawners"), false
for _, m in ipairs(folder and folder:GetChildren() or {}) do
for _, pad in pairs(PADS) do
if not padMemo[m.Name] and m.Name:match("^" .. pad.name .. "%d*$") then
local prompt = m:FindFirstChild(pad.prompt, true)
local p = prompt and promptPos(prompt)
if p then padMemo[m.Name], changed = { p.X, p.Y, p.Z }, true end
end
end
end
if changed then pcall(function() writefile("Saimai_Pads.json", HttpService:JSONEncode(padMemo)) end) end
end

local function nearestPad(pad)
local hrp, folder = rootPart(), workspace:FindFirstChild("Vehicle_Spawners")
local best, at, dist = nil, nil, math.huge
if not hrp then return nil end
if pad.name == "Impound" then
local name = (hrp.Position.Z < -900 and padMemo.Impound99) and "Impound99" or "Impound5"
local v = padMemo[name]
if v then
local m = folder and folder:FindFirstChild(name)
local prompt = m and m:FindFirstChild(pad.prompt, true)
local p = prompt and promptPos(prompt)
return prompt, p or Vector3.new(v[1], v[2], v[3])
end
end
for _, m in ipairs(folder and folder:GetChildren() or {}) do
if m.Name:match("^" .. pad.name .. "%d*$") then
local prompt = m:FindFirstChild(pad.prompt, true)
local p = prompt and promptPos(prompt)
if p and (p - hrp.Position).Magnitude < dist then best, at, dist = prompt, p, (p - hrp.Position).Magnitude end
end
end
for name, v in pairs(padMemo) do
local p = Vector3.new(v[1], v[2], v[3])
if name:match("^" .. pad.name .. "%d*$") and (p - hrp.Position).Magnitude < dist - 5 then
best, at, dist = nil, p, (p - hrp.Position).Magnitude
end
end
return best, at
end

function UI.nearestPad(kind) return nearestPad(PADS[kind]) end

local function spawnCar(alive, replace, kind)
local pad = PADS[kind or "spawn"]
local old = replace and myCar() or nil
local function fresh()
local c = myCar()
return c ~= nil and c ~= old
end
if old and kind ~= "pound" then pcall(storeVehicle, old) end
local remote = RS:FindFirstChild("VehicleGarageAction")
local best, at = nearestPad(pad)
if not (remote and at) then setStatus("ไม่เจอ" .. pad.label) return false end
if not walkTo(at, pad.label, alive, best and reachOf(best) or 6) then return false end
if not best then
waitFor(function() best = nearestPad(pad) return best ~= nil end, 5, alive)
if not best then
setStatus("ถึง" .. pad.label .. "แล้วแต่ไม่เจอปุ่ม")
if kind == "pound" and padMemo.Impound99 and (at - Vector3.new(4874.9, 635.6, -1422.6)).Magnitude < 5 then
padMemo.Impound99 = nil
end
return false
end
end

STATS.clearScreen()
local report = { "open_pad " .. best.Parent:GetFullName() }


local pg = lp:FindFirstChild("PlayerGui")
local function spawnButton()
local b = guiAt({ pad.menu, "Background", "HeroStage", "DetailsArea", "BottomRow", "SpawnActionBtn" })
if not shownGui(b) then
local root = pg and pg:FindFirstChild(pad.menu)
b = root and root:FindFirstChild("SpawnActionBtn", true)
end
return shownGui(b) and b or nil
end
local function menuOpen() return spawnButton() ~= nil end

if not fresh() then
setStatus("เปิดเมนู" .. pad.label .. "...")

if not menuOpen() then remote:FireServer("open_pad", best) end
waitFor(menuOpen, 5, alive)
if not menuOpen() then
local openBtn = guiAt({ "SaimaiGarageTouch", "OpenGarage" })
setStatus("เปิดเมนู" .. pad.label .. " วิธีที่ 2 แตะปุ่ม...")
if shownGui(openBtn) then pressGui(openBtn, menuOpen, alive, true) end
end
if not menuOpen() then
setStatus("เปิดเมนู" .. pad.label .. " วิธีที่ 3 กด E...")
pressPrompt(best, menuOpen, alive)
end

carLocked = false
if menuOpen() then

local last, still = nil, 0
for _ = 1, 30 do
local b = spawnButton()
local at = b and b.AbsolutePosition
still = (at and last and (at - last).Magnitude < 1) and still + 1 or 0
last = at
if still >= 4 or not alive() then break end
task.wait(0.15)
end
task.wait(1)
for round = 1, 3 do
local button = spawnButton()
if fresh() or not button or not alive() then break end
setStatus(("%s ครั้งที่ %d/3 รอรถ..."):format(kind == "pound" and "กดพาวรถกลับ" or "กดเบิกรถ", round))
pressGui(button, fresh, alive, round == 1)
waitFor(fresh, 8, alive)
end
else
report[#report + 1] = "ไม่เจอปุ่ม SpawnActionBtn"
end
end


if not fresh() then
for _, d in ipairs(pg and pg:GetDescendants() or {}) do
if d:IsA("GuiButton") and shownGui(d) then
report[#report + 1] = "BUTTON " .. d:GetFullName()
end
end
end

if not fresh() then

UI.pound = false
local menu = kind ~= "pound" and pg and pg:FindFirstChild(pad.menu)
for _, d in ipairs(menu and menu:GetDescendants() or {}) do
if (d:IsA("TextLabel") or d:IsA("TextButton")) and shownGui(d) then
local t = d.Text:lower()
if (t:find("พาว", 1, true) or t:find("impound", 1, true)) or t:find("pound", 1, true) or t:find("ถูกยึด", 1, true) then UI.pound = true end
end
end
local out = table.concat(report, "\n")
pcall(function() writefile("Saimai_Spawn.txt", out) end)
setStatus(kind == "pound" and "พาวรถไม่ติด จะลองใหม่" or "เบิกรถไม่ติด จะลองใหม่")

local close = pg and pg:FindFirstChild(pad.menu)
close = close and close:FindFirstChild("EscCloseBtn", true)
if close and menuOpen() then pressGui(close, function() return not menuOpen() end, alive) end
task.wait(4)
return false
end
waitFor(driverSeated, 2, alive)
if not driverSeated() then
if seated() then freeBody(); task.wait(0.5) end
if myCar() then tapSeat(myCar()) end
waitFor(driverSeated, 2, alive)
end
return driverSeated()
end


local function board(car, alive)
noclipHold = true
local ok, result = pcall(boardSteps, car, alive)
noclipHold = false
noclip(false)
if not ok then warn("[Saimai] ขึ้นรถพลาด: " .. tostring(result)) end
return ok and result == true
end

local function inWater(car)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { lp.Character, car }
local hit = workspace:Raycast(car:GetPivot().Position + Vector3.new(0, 4, 0), Vector3.new(0, -20, 0), rp)
return hit ~= nil and hit.Material == Enum.Material.Water
end


local poundTimes = {}
local function canPound()
for i = #poundTimes, 1, -1 do
if os.clock() - poundTimes[i] > 3600 then table.remove(poundTimes, i) end
end
UI.poor = UI.bank ~= nil and UI.bank < POUND_FEE
return #poundTimes < 30 and not UI.poor
end


STATS.poundAt, STATS.farTries = Vector3.new(6509.1, 635.6, -277.5), STATS.farTries or 2
function getInCar(alive)
local tries, spawnFails, poundFails, boards = 0, 0, 0, 0
local began = os.clock()
if STATS.wasPoor and (UI.bank or 0) >= POUND_FEE then STATS.noCar, STATS.wasPoor = nil, nil end
while alive() and healthy() do
if driverSeated() then
STATS.noCar = nil
return true
end
if seated() then freeBody(); task.wait(0.5) end
local car, hrp = myCar(), rootPart()
local ok = false
local lost, beside = false, false
if car and hrp then
local at = car:GetPivot().Position
lost = car == UI.ghost or flat(at, hrp.Position) >= 400 or math.abs(at.Y - hrp.Position.Y) >= 60 or inWater(car)
beside = not lost and flat(at, hrp.Position) < 60
end

local noPound = poundFails >= 5 or not canPound()
if (noPound and spawnFails >= 2) or os.clock() - began > 480 then
STATS.noCar, STATS.wasPoor = os.clock() + 600, UI.poor
setStatus("หารถไม่ได้ทุกทาง เดินไปแทน")
return false
end

if car and hrp and not lost and (boards % 4 < 3 or (beside and boards < 10)) then
boards += 1
ok = board(car, alive)
elseif not noPound and (UI.pound or spawnFails >= poundFails + (hrp and flat(hrp.Position, STATS.poundAt) > 700 and STATS.farTries or 1)) then

setStatus("เบิกไม่ได้ ไปพาวรถ...")
local ran, result = pcall(spawnCar, alive, true, "pound")
ok = ran and result
local got = myCar() and myCar() ~= car
if ok or got then STATS.pounded = true end
if got then poundTimes[#poundTimes + 1] = os.clock() else poundFails += 1 end
if not ran then warn("[Saimai] พาวรถพลาด: " .. tostring(result)) end
UI.pound = false
elseif car and lost and car ~= UI.ghost and spawnFails >= 1 and tries % 2 == 1 and math.abs(car:GetPivot().Position.Y - hrp.Position.Y) < 60 then
setStatus("เบิกใหม่ไม่ได้ เดินไปหารถ...")
walkTo(car:GetPivot().Position, "รถ", alive, 8)
ok = board(car, alive)
else
boards += 1
if car then setStatus(lost and "รถหาย เบิกคันใหม่..." or "ขึ้นคันเดิมไม่ได้ เบิกใหม่...") end
local ran, result = pcall(spawnCar, alive, car ~= nil)
ok = ran and result
if ok then STATS.pounded = false end
if not (myCar() and myCar() ~= car) then spawnFails += 1 end
if not ran then warn("[Saimai] เบิกรถพลาด: " .. tostring(result)) end
end
if ok or driverSeated() then
UI.pound, UI.poor, STATS.noCar = false, false, nil
return true
end
tries += 1
local wait = math.min(tries, 4)
if UI.poor and not myCar() then
setStatus(("เงินไม่พอพาวรถ (มี %d ต้องใช้ %d)"):format(UI.bank or 0, POUND_FEE))
else
setStatus(("ขึ้นรถไม่สำเร็จ ลองครั้งที่ %d"):format(tries + 1))
end
backOff(alive, function(v)
local hum = humanoid()
if hum then STATS.go(hum, v) end
end)
task.wait(wait)
end
return false
end
end


local function readyToDrive(alive)
task.wait(0.5)
return alive() and driverSeated()
end

local function drive(i, alive)
local d = DEST[i]
local thrown = 0
for attempt = 1, 5 do
if not getInCar(alive) then return false end
if readyToDrive(alive) then
Drive.ok = false
local key, me = d.key, rootPart()
if d.vend and me then key = me.Position.X > d.x and "sell" or "fish" end
driveTo(key, d.x, d.y, d.z)
waitFor(function() return not Drive.busy end, 180, alive)
if Drive.busy then token += 1; Drive.busy = false end
if not alive() then return false end
task.wait(0.5)
local car = myCar()
local near = car and flat(car:GetPivot().Position, Vector3.new(d.x, d.y, d.z)) < 60

if (Drive.ok or near) and driverSeated() then return true end
if not driverSeated() then
thrown += 1
setStatus("หลุดจากรถ กลับไปหารถ...")
if thrown >= 4 then UI.ghost = car end
task.wait(1.5)
end
else
setStatus("โดนดีดออกจากเบาะ ขึ้นใหม่")
task.wait(1)
end
end
return false
end


function STATS.travel(i, alive)
local place, foot = "จุดตกปลา", STAND_POS
if i == 2 then place, foot = "จุดขาย", SELL_POS end
local hrp = rootPart()
if not hrp then return false end
local _, pad = UI.nearestPad("spawn")

local onFoot = not seated() and not myCar() and pad ~= nil and flat(hrp.Position, foot) < 120 and flat(hrp.Position, pad) > flat(hrp.Position, foot)
if not onFoot and getInCar(alive) then
for try = 1, 2 do
if drive(i, alive) then
if STATS.park() then return true end
break
end
if not alive() then return false end
STATS.release()
task.wait(1)
end
end
if not (alive() and healthy()) then return false end
if seated() then STATS.exitCar() end
return walkTo(foot, place, alive, i == 2 and 4 or 3)
end

local function findVending()
local hrp = rootPart()
local known = UI.vend
if known and hrp and known.prompt:IsDescendantOf(workspace) and (known.pos - hrp.Position).Magnitude < 60 then
return known.prompt, known.pos, (known.pos - hrp.Position).Magnitude
end
local prompt, part, best = nil, nil, math.huge
local list = {}
for _, m in ipairs(workspace:GetChildren()) do
if m.Name == "SaimaiVendingMachine" then list[#list + 1] = m:FindFirstChild("VendingPrompt", true) end
end
if #list == 0 and os.clock() - (STATS.scanAt or -99) > 15 then
STATS.scanAt = os.clock()
list = workspace:GetDescendants()
end
for _, d in ipairs(list) do
if d:IsA("ProximityPrompt") and d.Name == "VendingPrompt" then
local holder = d.Parent
local pos = holder:IsA("BasePart") and holder.Position or (holder:IsA("Attachment") and holder.WorldPosition)
if pos and hrp and (pos - hrp.Position).Magnitude < best then
prompt, part, best = d, pos, (pos - hrp.Position).Magnitude
end
end
end
if prompt and best < 60 then UI.vend = { prompt = prompt, pos = part } end
return prompt, part, best
end


local function openShop(alive)
UI.link()
STATS.clearScreen()
local opened = remoteAt("SaimaiVending", "Open")
if not opened then return nil, "ไม่เจอระบบร้าน" end
local info
local conn = opened.OnClientEvent:Connect(function(data)
if type(data) == "table" and data.receipt then info = data end
end)
local function got() return info ~= nil end
local prompt, pos, dist = findVending()
if prompt and dist > 80 then prompt = nil end
if prompt and dist > math.max(3, prompt.MaxActivationDistance - 1.5) then
walkTo(pos, "ตู้กด", alive, reachOf(prompt))
prompt = findVending()
end
if prompt then
pressPrompt(prompt, got, alive)
if not got() then
local tap
waitFor(function()
tap = guiAt({ "SaimaiProximityPrompts", "PromptStack", "DiamondPrompt_VendingPrompt" })
return shownGui(tap)
end, 1.5, alive)
if shownGui(tap) then pressGui(tap, got, alive) end
end
end
conn:Disconnect()
if info then return info end
return nil, prompt and "กดตู้แล้วร้านไม่เปิด" or "ตู้ซื้อของไม่ขึ้นในแมพ"
end

local PRICE = { Water = 60, Balt = 20, RodLv1 = 500 }


local function goVend(alive)
local spot = STATS.vendAt or VEND_POS
local prompt, pos = findVending()
local function inRange()
local hrp = rootPart()
if not hrp then return false end
if prompt and pos then return (pos - hrp.Position).Magnitude <= math.max(3, prompt.MaxActivationDistance - 1.5) end
return flat(hrp.Position, spot) < 3
end
if inRange() then return true end
freeBody()
local hum, hrp = humanoid(), rootPart()
if hum and hrp and flat(hrp.Position, spot) < 90 then
setStatus("เดินไปตู้กด...")
local move, beat = Vector3.zero, os.clock()
STATS.bindWalk(hum, function() return move, beat end)
local began, best, bestAt = os.clock(), math.huge, os.clock()
while alive() and hrp.Parent and os.clock() - began < 12 and not inRange() do
local off = Vector3.new(spot.X - hrp.Position.X, 0, spot.Z - hrp.Position.Z)
if off.Magnitude < 1.5 then break end
if off.Magnitude < best - 0.5 then best, bestAt = off.Magnitude, os.clock() end
if os.clock() - bestAt > 0.8 then break end
move, beat = off.Unit, os.clock()
task.wait()
end
RunService:UnbindFromRenderStep("SaimaiWalk")
hum:Move(Vector3.zero, false)
if inRange() or flat(hrp.Position, spot) < 3 then return true end
end
return walkTo(spot, "ตู้กด", alive, 3)
end

function UI.link()
local opened = remoteAt("SaimaiVending", "Open")
if opened and opened ~= UI.shopRemote then
if UI.shopConn then UI.shopConn:Disconnect() end
UI.shopRemote = opened
UI.shopConn = opened.OnClientEvent:Connect(function(data)
if type(data) == "table" and data.receipt then
UI.receipt, UI.bank, UI.bankAt = data.receipt, tonumber(data.bank), os.clock()
end
end)
end
local bankEvent = remoteAt("PhoneRemotes", "BankEvent")
if bankEvent and bankEvent ~= UI.bankRemote then
if UI.bankConn then UI.bankConn:Disconnect() end
UI.bankRemote = bankEvent
UI.bankConn = bankEvent.OnClientEvent:Connect(function(data)
local view = type(data) == "table" and data.view
if type(view) == "table" and view.account then UI.acc = tostring(view.account):gsub("%D", "") end
if type(view) == "table" and tonumber(view.bank) and not view.loading then
UI.bank, UI.bankAt = tonumber(view.bank), os.clock()
end
end)
end
end
UI.link()

local function shopPart(name)
local panel = guiAt({ "SaimaiVendingGui", "Panel" })
return panel and panel:FindFirstChild(name, true)
end

local function plain(t) return (t:gsub("<[^>]->", ""):gsub(",", "")) end
local function buttonByText(word)
local panel = guiAt({ "SaimaiVendingGui", "Panel" })
if not panel then return nil end
for _, d in ipairs(panel:GetDescendants()) do
if (d:IsA("TextLabel") or d:IsA("TextButton")) and shownGui(d) and plain(d.Text):find(word, 1, true) then
local o = d
while o and o ~= panel do
if o:IsA("GuiButton") then return o end
o = o.Parent
end
end
end
return nil
end
local function cartPieces()
local right = shopPart("RightPanel")
if not right then return nil end
for _, d in ipairs(right:GetDescendants()) do
if d:IsA("TextLabel") then
local n = plain(d.Text):match("รายการ.-(%d+)%s*ชิ้น")
if n then return tonumber(n) end
end
end
return nil
end
local ITEM_TEXT = { Water = "น้ำเปล่า", Balt = "เหยื่อ" }
local function findTile(id) return shopPart("Tile_" .. id) or buttonByText(ITEM_TEXT[id]) end

local function shopOpen() return shownGui(guiAt({ "SaimaiVendingGui", "Panel" })) end
local function inCart(id)
local cart = shopPart("CartScroll")
return cart ~= nil and cart:FindFirstChild(id) ~= nil
end
local function closeShop(alive)
if shopOpen() then
pressGui(shopPart("EscCloseBtn"), function() return not shopOpen() end, alive)
end
end
local function clearCart(alive)
local right = shopPart("RightPanel")
if not (right and (inCart("Water") or inCart("Balt"))) then return end
for _, d in ipairs(right:GetDescendants()) do
local label = d:IsA("TextButton") and d:FindFirstChildWhichIsA("TextLabel")
if label and label.Text:find("ล้างตะกร้า", 1, true) then
pressGui(d, function() return not (inCart("Water") or inCart("Balt")) end, alive)
return
end
end
end


function STATS.noRod()
local v = lp:GetAttribute("SaimaiBagItem_RodLv1")
if STATS.rodIgnore or os.clock() - (Fish.ackAt or -99) < 30 then return false end
return v ~= nil and (tonumber(v) or 0) < 1 and os.clock() > (STATS.rodWait or 0)
end
local function stock() return bag("Balt") + bag("Water") + bag("RodLv1") end

function STATS.buyByButton(alive, items)
if not (shopOpen() and firesignal) then return false end
setStatus("ซื้อด้วยปุ่มของร้านแทน...")
clearCart(alive)
for _, it in ipairs(items) do
local tile = findTile(it.id)
for _ = 1, math.min(it.qty, 50) do
if not (tile and tile.Parent and alive() and shopOpen()) then break end
STATS.bounded(1, firesignal, tile.Activated)
task.wait(0.05)
end
end
local had = stock()
local pay = shopPart("Pay_bank")
if pay then STATS.bounded(1, firesignal, pay.Activated) end
task.wait(0.2)
pressGui(shopPart("BuyBtn"), function() return stock() > had end, alive)
return stock() > had
end

local function buySupplies(alive, rounds)
local function need()
local items = {}
if STATS.noRod() then items[#items + 1] = { id = "RodLv1", qty = 1 } end
if bag("Water") < WATER_MIN then items[#items + 1] = { id = "Water", qty = WATER_TARGET - bag("Water") } end
if bag("Balt") < BAIT_TARGET then items[#items + 1] = { id = "Balt", qty = BAIT_TARGET - bag("Balt") } end
return items
end
local problem, refused, try, limit = "ไม่รู้สาเหตุ", 0, 0, rounds or 14
UI.problem = nil
UI.batch = nil
for _ = 1, limit + 12 do
if try >= limit then break end
if #need() == 0 then closeShop(alive) return true end
if not alive() then return false end

if not (shopOpen() and UI.receipt) then
closeShop(alive)
if not goVend(alive) then
problem = "เดินไปตู้ไม่ถึง"
else
UI.receipt = nil
local _, why = openShop(alive)
waitFor(function() return shopOpen() and UI.receipt ~= nil end, 3, alive)
problem = why or "หน้าต่างร้านไม่ขึ้น"
end
end

local request = remoteAt("SaimaiVending", "Request")
if request and shopOpen() and UI.receipt then
task.wait(0.2)
local items = need()
if #items == 0 then closeShop(alive) return true end

local money = UI.bank or math.huge

if not myCar() and not STATS.noRod() and money >= 1400 then money -= 1000 end
local cost = 0
for _, it in ipairs(items) do cost += it.qty * PRICE[it.id] end
if cost > money then
local first = bag("Water") < 3 and money >= 260
local rank = { RodLv1 = 1, Balt = 3, Water = first and 2 or 4 }
table.sort(items, function(x, y) return rank[x.id] < rank[y.id] end)
for _, it in ipairs(items) do
if it.id == "Water" then it.qty = math.min(it.qty, first and 1 or 3) end
end
end
local can = {}

local priming = UI.primed ~= UI.receipt and bag("Balt") < BAIT_TARGET and not STATS.shopByButton
if priming then items = { { id = "Balt", qty = 1 } } end
for _, it in ipairs(items) do
local qty = math.min(it.qty, UI.batch or 50, math.floor(money / PRICE[it.id]))
if qty > 0 then
can[#can + 1] = { id = it.id, qty = qty }
money -= qty * PRICE[it.id]
end
end
if #can == 0 then
problem = "เงินในธนาคารไม่พอ"
break
end
local had, asked = stock(), os.clock()
local ok, res, bought = false, nil, false
if not STATS.shopByButton then
setStatus("ซื้อด้วยรีโมต...")
ok, res = ask(request, 8, "buy", can, "bank", UI.receipt)
bought = ok and type(res) == "table" and res.ok
end
if not bought and (refused >= 2 or STATS.shopByButton) then
bought = STATS.buyByButton(alive, can)
STATS.shopByButton = bought
end
if bought then
refused = 0
if type(res) == "table" and res.ok then setStatus(tostring(res.msg)) end
waitFor(function() return stock() > had end, 3, alive)
if priming then UI.primed = UI.receipt end
if UI.bank and (UI.bankAt or 0) < asked then
for _, it in ipairs(can) do UI.bank -= it.qty * PRICE[it.id] end
end
if #need() == 0 then closeShop(alive) return true end
task.wait(2)
continue
end
refused += 1
if can[1].id == "RodLv1" then
STATS.rodFails = (STATS.rodFails or 0) + 1
if STATS.rodFails >= 4 then STATS.rodFails, STATS.rodWait = 0, os.clock() + 300 end
end
problem = tostring(ok and type(res) == "table" and res.msg or res)
if problem:find("เร็วเกินไป", 1, true) then
task.wait(2)
elseif (problem:find("เงิน", 1, true) or problem:find("ยอด", 1, true)) and (problem:find("พอ", 1, true)) then
local asked1 = 0
for _, it in ipairs(can) do asked1 = math.max(asked1, it.qty) end
if asked1 <= 1 then
problem = "เงินในธนาคารไม่พอ"
break
end
UI.batch = math.max(1, math.floor(asked1 / 4))
elseif problem:find("ตะกร้า", 1, true) then
UI.batch = math.max(1, math.floor((UI.batch or 50) / 2))
else
if refused >= 2 then
local asked1 = 0
for _, it in ipairs(can) do asked1 = math.max(asked1, it.qty) end
UI.batch = math.max(1, math.floor(asked1 / 2))
end
UI.receipt = nil
closeShop(alive)
end
end
try += 1
setStatus(("ซื้อรอบ %d ไม่ผ่าน: %s"):format(try, problem))
task.wait(2)
end
closeShop(alive)
if bag("Balt") > 0 and not STATS.noRod() then return true end
UI.problem = problem
pcall(function() writefile("Saimai_Buy.txt", problem) end)
return false
end

function STATS.restock(alive)
STATS.vendAt = nil
if buySupplies(alive, STATS.buyRounds or 7) then return true end
local left = { 3, 4 }
while #left > 0 do
if not alive() or UI.problem == "เงินในธนาคารไม่พอ" then return false end
local why = UI.problem
setStatus("ตู้ประจำใช้ไม่ได้ ไปตู้ข้างทาง...")
local rode, hrp = getInCar(alive), rootPart()
if not (hrp and alive() and healthy()) then return false end
if #left == 2 and flat(hrp.Position, DEST[4].vend) < flat(hrp.Position, DEST[3].vend) then left = { 4, 3 } end
local spot = DEST[table.remove(left, 1)]
local close = flat(hrp.Position, spot.vend) < 170
local there = close or (rode and drive(spot == DEST[3] and 3 or 4, alive))
if seated() then STATS.exitCar() end
if alive() and healthy() then
STATS.vendAt, UI.vend = spot.vend, nil
local ok = (there or walkTo(spot.vend, "ตู้ข้างทาง", alive, 5)) and buySupplies(alive, 5)
STATS.vendAt, UI.vend = nil, nil
if ok then return true end
end
UI.problem = UI.problem or why
end
return false
end


function STATS.sellerPos()
local shop = workspace:FindFirstChild("SaimaiGardenMarket")
local at = shop and (shop:FindFirstChild("PromptAt", true) or shop:FindFirstChild("HumanoidRootPart", true))
if at and at:IsA("Attachment") then return at.WorldPosition end
if at and at:IsA("BasePart") then return at.Position end
return Vector3.new(4703.1, 637.7, -315.5)
end
function STATS.sellerDist()
local hrp = rootPart()
return hrp and (hrp.Position - STATS.sellerPos()).Magnitude or math.huge
end

local function sellAll()
local r = RS:FindFirstChild("SaimaiFarmSell")
local hrp = rootPart()
local before, away = fishCount(), hrp and math.floor(flat(hrp.Position, SELL_POS)) or -1
local _, opened = ask(r, 6, "open")
task.wait(0.5)
if type(opened) == "table" then STATS.learn(opened.state) end
local function order(cat)
local ok, res = ask(r, 6, "sellAll", cat, nil, nil)
for _ = 1, 3 do
local quote = ok and type(res) == "table" and not res.ok and res.quote
if not (quote and quote.token) then break end
task.wait(0.6)
ok, res = ask(r, 6, "sellAll", cat, nil, quote.token)
end
return ok, res
end
local function paid(res)
local text = tostring(res.msg):gsub(",", "")
return tonumber(text:match("฿%s*(%d+)") or text:match("ได้รับเงิน%D-(%d+)")) or 0
end
local ok, res = order("fish")
local function msg(v) return type(v) == "table" and tostring(v.msg) or tostring(v) end
local done = ok and type(res) == "table" and res.ok == true
if not done and before > 0 then
task.wait(0.5)
if fishCount() == 0 then
STATS.sale(0, before)
UI.sellWhy = "ขายแล้ว"
setStatus(UI.sellWhy)
return true
end
end
if done then
local amount = paid(res)
STATS.earned += amount
STATS.sale(amount, before)
UI.sellWhy = msg(res)

local chest, ore = bag("Treasure"), 0
for _, id in ipairs({ "Rock", "Iron", "Gold", "Diamond", "Ruby" }) do ore = ore + bag(id) end
if CFG.treasure and chest > 0 and ore == 0 then
local ok2, res2 = order("ore")
if ok2 and type(res2) == "table" and res2.ok == true then
STATS.earned += paid(res2)
View.log(("ขายสมบัติ %d ชิ้น ได้ ฿%s"):format(chest, Kit.comma(paid(res2))), "good")
else
View.log("ขายสมบัติไม่ได้: " .. msg(res2), "warn")
end
elseif chest > 0 and STATS.chestTold ~= chest then
STATS.chestTold = chest
View.log(("มีสมบัติ %d ชิ้น (ราว ฿%s) %s"):format(chest, Kit.comma(chest * STATS.price.Treasure),
CFG.treasure and "แต่มีแร่อื่นปนอยู่ ขายเองที่ NPC" or "เปิดสวิตช์ขายสมบัติในตั้งค่าได้"), "good")
end
else
UI.sellWhy = ("ขายไม่ได้ (ห่าง %d ปลา %d) เปิดร้าน: %s | ขาย: %s"):format(away, before,
msg(opened), msg(res))
end
pcall(function() writefile("Saimai_Sell.txt", UI.sellWhy) end)
setStatus(UI.sellWhy)
return done
end


function STATS.sellByButton(alive)
local before = fishCount()
local function shop()
local pg = lp:FindFirstChild("PlayerGui")
return pg and pg:FindFirstChild("SaimaiFarmSellGui")
end
local function open() local g = shop() return g ~= nil and g.Enabled == true end
local function find(word, exact)
for _, d in ipairs(open() and shop():GetDescendants() or {}) do
if d:IsA("TextLabel") and (d.Text == word or not exact and d.Text:find(word, 1, true)) then
local o = d.Parent
while o and not o:IsA("GuiButton") do o = o.Parent end
if o then return o, d.Text end
end
end
return nil
end
STATS.clearScreen()
setStatus("ขายด้วยปุ่มของร้านแทน...")
if not open() then pressGui(guiAt({ "SaimaiEconomyEntry", "SellAtCounter" }), open, alive) end
if not open() then return false end
local function onFish() local _, t = find("ขายทั้งหมวด") return t ~= nil and t:find("ประมง", 1, true) ~= nil end
pressGui(find("ประมง", true), onFish, alive)
for _ = 1, 3 do
if not alive() or fishCount() < before then break end
pressGui(find("ขายทั้งหมวด"), function() return fishCount() < before end, alive)
end
local sold = fishCount() < before
pressGui(find("ปิด", true), function() return not open() end, alive)
if sold then
STATS.sale(0, before)
UI.sellWhy = "ขายแล้ว (กดปุ่ม)"
end
return sold
end


local function eatLoop(alive)
local filling = false
while alive() do
local use = remoteAt("RainbowRemotes", "UseSkinItem")
if hunger() < CFG.eatAt then filling = true end
if hunger() >= 99.5 then filling = false end
local item = bag("Water") > 0 and "Water" or (bag("Food") > 0 and "Food" or nil)
if use and filling and item and not STATS.quiz() and healthy() and dataReady() then
local ok, res = ask(use, 6, item)
task.wait((ok and type(res) == "table" and res.ok) and 10.2 or 2)
else
task.wait(1)
end
end
end

function STATS.inZone(pos)
local z = workspace:FindFirstChild("SaimaiFishingZone")
if not (z and z:IsA("BasePart")) then return nil end
local v = z.CFrame:PointToObjectSpace(pos)
return math.abs(v.X) <= z.Size.X / 2 and math.abs(v.Y) <= z.Size.Y / 2 and math.abs(v.Z) <= z.Size.Z / 2
end
local function atSpot(tolerance)
local hrp = rootPart()
return hrp ~= nil and not seated() and flat(hrp.Position, STAND_POS) <= tolerance
and math.abs(hrp.Position.Y - STAND_POS.Y) < 3
end

function STATS.wake()
STATS.weAnchored = false
if STATS.power then pcall(STATS.power) end
end


function STATS.climb(alive)
local function fallen()
local hrp = rootPart()
return hrp ~= nil and not seated() and hrp.Position.Y < STAND_POS.Y - 2.5 and flat(hrp.Position, STAND_POS) < 60
end
if not fallen() then return end
local hum, hrp = humanoid(), rootPart()
freeBody()
setStatus("ตกน้ำ กระโดดขึ้นเอง...")
local move, beat = Vector3.zero, os.clock()
STATS.bindWalk(hum, function() return move, beat end)
local t = os.clock()
while alive() and hrp.Parent and fallen() and os.clock() - t < 3 do
local off = Vector3.new(STAND_POS.X - hrp.Position.X, 0, STAND_POS.Z - hrp.Position.Z)
move, beat = off.Magnitude > 0.5 and off.Unit or Vector3.zero, os.clock()
hum.Jump = true
task.wait(0.1)
end
RunService:UnbindFromRenderStep("SaimaiWalk")
hum:Move(Vector3.zero, false)
if not (alive() and fallen()) or STATS.held() or os.clock() - (STATS.warpAt or -99) < 60 then return end
STATS.warpAt = os.clock()
setStatus("ขึ้นเองไม่ได้ วาปกลับจุดยืน")
local look = hrp.CFrame.LookVector
local to = STAND_POS + Vector3.new(0, 1, 0)
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.CFrame = CFrame.lookAt(to, to + Vector3.new(look.X, 0, look.Z))
task.wait(0.5)
end

local function goToSpot(alive)
STATS.wake()
applyNear()
local hrp = rootPart()
if not hrp then return false end
if seated() or flat(hrp.Position, STAND_POS) > 450 then
if not STATS.travel(1, alive) then return false end
hrp = rootPart()
if not hrp then return false end
end
STATS.climb(alive)
if atSpot(4) then return true end
if walkTo(STAND_POS, "จุดตกปลา", alive, 2) then return true end
if not alive() then return false end
applyNear()
if walkTo(STAND_POS, "จุดตกปลาข้าง ๆ", alive, 2) then return true end

hrp = rootPart()
if alive() and hrp and not seated() and flat(hrp.Position, STAND_POS) < (STATS.inZone(hrp.Position) and 40 or 14)
and math.abs(hrp.Position.Y - STAND_POS.Y) < 3 then
STATS.here, STAND_POS = hrp.Position, hrp.Position
return true
end
return false
end

function STATS.leaveZone(alive)
STATS.wake()
setStatus("ออกจากโซนตกปลาแล้วเข้าใหม่...")
walkTo(Vector3.new(DEST[1].x + 14, STAND_POS.Y, DEST[1].z + 6), "นอกโซนตกปลา", alive, 4)
task.wait(1)
end

local function fishSession(alive)
faceWater()
RunService.Heartbeat:Wait()

local hold = rootPart()
if hold then
hold.AssemblyLinearVelocity = Vector3.zero
hold.Anchored = true
STATS.weAnchored, STATS.holdUntil = true, os.clock() + 2
end
Fish.alive = os.clock()
local began = os.clock()
STATS.startRound()
Fish.start()
local lastBag, bagAt = fishCount() * 1000 + bag("Balt"), os.clock()
while alive() and healthy() and bag("Balt") > 0 and fishCount() < STATS.full and not STATS.enough() and not STATS.noRod() do
if STATS.quiz() then
Fish.stop()
if hold and hold.Parent then hold.Anchored = false end
STATS.wake()
return
end

local cold = (Fish.ackAt or 0) < began and os.clock() - began > 6.5
if cold or os.clock() - Fish.alive > 10 then
Fish.dry = (Fish.dry or 0) + 1
local why = Fish.why
if why and why:find("เบ็ด", 1, true) then STATS.rodWait, STATS.rodIgnore = 0, nil end
Fish.reelIn()
Fish.stop()
if hold and hold.Parent then hold.Anchored = false end
STATS.wake()
nextSpot()
applyNear()
setStatus(("ตกไม่ติด ขยับจุดที่ %d%s"):format(Fish.dry, why and " · " .. why or ""))
STATS.climb(alive)
if Fish.dry % 12 == 0 then
STATS.leaveZone(alive)
if Fish.dry >= 24 and fishCount() > 0 then UI.full = true end
return
end
walkTo(STAND_POS, ("จุดตกใหม่ (ครั้งที่ %d%s)"):format(Fish.dry, why and " · " .. why or ""), alive, 1.5)
return
end

local now = fishCount() * 1000 + bag("Balt")
if now ~= lastBag then lastBag, bagAt = now, os.clock() end
if os.clock() - bagAt > 150 and fishCount() > 0 then
UI.full = true
Fish.reelIn()
break
end
STATS.holdUntil = os.clock() + 2
if hold and not hold.Anchored then hold.Anchored, STATS.weAnchored = true, true end
if not atSpot(4) then
if hold and hold.Parent then hold.Anchored = false end
Fish.stop()
setStatus("โดนดันออกจากจุด กำลังกลับ...")
return
end
if Fish.stalled() then Fish.cast() end
task.wait(0.25)
end
if hold and hold.Parent then hold.Anchored = false end
if fishCount() >= STATS.full then Fish.reelIn() end
Fish.stop()
end

function STATS.again(alive, fn)
for try = 1, 3 do
if fn() then return true end
if not alive() or try == 3 then break end
STATS.release()
task.wait(1.5)
end
return false
end

do
local KEEP, MOST = 10000, 1000000
local FILE = "Saimai_Pay_" .. lp.UserId .. ".json"
local last, busy, done = -9, -999, {}
local function digits(v) return (tostring(v or ""):gsub("%D", "")) end
local function same(a, b) return tostring(a):lower() == tostring(b):lower() end
local function bank(seconds, ...)
local why
for _ = 1, 4 do
local rest = 1.5 - (os.clock() - last)
if rest > 0 then task.wait(rest) end
local ok, res = ask(remoteAt("PhoneRemotes", "BankRequest"), seconds, ...)
last = os.clock()
if not (ok and type(res) == "table") then return nil, ok and "เกมไม่ตอบ" or tostring(res) end
if not (res.ok == false and tostring(res.msg):find("เร็วเกินไป", 1, true)) then return res end
why = tostring(res.msg)
task.wait(1.5)
end
return { ok = false, msg = why }
end
local function balance()
local why
for _ = 1, 3 do
local v, err = bank(8, "init")
if v and v.account and v.ready == true and not v.loading and not v.memory and tonumber(v.bank) then
UI.bank, UI.bankAt, UI.acc = tonumber(v.bank), os.clock(), digits(v.account)
return v
end
why = err or "ธนาคารยังโหลดไม่เสร็จ"
task.wait(2)
end
return nil, why
end

local function lookup(acc, name, uid)
acc = digits(acc)
if #acc ~= 10 then return nil, "เลขบัญชีไม่ครบ 10 หลัก" end
local r, err = bank(8, "lookup", "account", acc, name)
if not (r and r.found and r.token and tonumber(r.userId)) then return nil, tostring(r and r.msg or err or "ไม่พบบัญชีนี้") end
if name ~= "" and not same(r.name, name) or uid ~= "" and tostring(r.userId) ~= uid then return nil, "เลขบัญชีเป็นของ @" .. tostring(r.name) .. " ไม่ใช่ตัวหลัก" end
return r
end
local function top(view) local h = type(view.history) == "table" and view.history[1] return type(h) == "table" and tostring(h.ref or "") or "" end
local function sentTo(view, st)
local sum, hit, late = 0, false, 0
for _, h in ipairs(type(view.history) == "table" and view.history or {}) do
if type(h) == "table" then
if st.ref ~= "" and tostring(h.ref) == st.ref then hit = true break end
if h.kind == "out" and digits(h.otherAccount) == st.acc then
sum = sum + (tonumber(h.amount) or 0)
if (tonumber(h.time) or 0) >= st.at - 30 then late = late + (tonumber(h.amount) or 0) end
end
end
end
return hit and sum or late
end
local function note(st) pcall(function() writefile(FILE, HttpService:JSONEncode(st)) end) end
local function recall()
local ok, st = pcall(function() return HttpService:JSONDecode(readfile(FILE)) end)
return ok and type(st) == "table" and st.n and st or nil
end
local function finish(st, s, amount, left, msg)
st.fin, st.s, st.amt, st.left, st.msg = true, s, math.floor(amount or 0), left and math.floor(left) or nil, msg
note(st)
local out = { n = st.n, s = s, amt = st.amt, left = st.left, msg = msg }
done["go" .. st.n] = out
Net.report("pay", out)
STATS.paying = nil
if st.amt > 0 then
View.log(("โอน ฿%s ให้ @%s เหลือ ฿%s"):format(Kit.comma(st.amt), st.name, st.left and Kit.comma(st.left) or "?"), "good")
Kit.toast(View.gui, ("โอน ฿%s ให้ @%s แล้ว"):format(Kit.comma(st.amt), st.name), "good")
end
if s == "fail" then View.log("โอนไม่สำเร็จ: " .. tostring(msg), "warn") end
if View.webNote then View.webNote(st.amt > 0 and ("โอน ฿%s ให้ @%s %s น."):format(Kit.comma(st.amt), st.name, os.date("%H:%M")) or "โอน: " .. tostring(msg)) end
end

local function settle(st)
if st.fin then
local out = { n = st.n, s = st.s, amt = st.amt, left = st.left, msg = st.msg }
done["go" .. st.n] = out
return Net.report("pay", out)
end
local view, why = balance()
if not view then return end
local sent = sentTo(view, st)
finish(st, sent > 0 and "done" or "fail", sent, view.bank, sent == 0 and "หลุดก่อนโอน เงินยังอยู่ครบ" or nil)
end
local function check(c)
local out = { n = c.n, s = "fail" }
local view, why = balance()
if not view then
out.msg = why
elseif UI.acc == digits(c.acc) or tostring(lp.UserId) == tostring(c.uid) then
out.s, out.msg, out.bank = "skip", "ตัวนี้คือตัวหลัก", math.floor(view.bank)
else
local r, bad = lookup(c.acc, tostring(c.name or ""), tostring(c.uid or ""))
out.bank = math.floor(view.bank)
if r then
out.s, out.amt = "ready", math.max(0, out.bank - math.max(KEEP, tonumber(c.keep) or KEEP))
else
out.msg = bad
end
end
done["check" .. c.n] = out
Net.report("pay", out)
end
local function go(c)
local old = recall()
if old and old.n == c.n then return settle(old) end
if old and not old.fin then settle(old) end
local name, uid, acc = tostring(c.name or ""), tostring(c.uid or ""), digits(c.acc)
local st = { n = c.n, acc = acc, name = name, at = os.time(), ref = "" }
if name == "" or uid == "" then return finish(st, "fail", 0, nil, "เว็บยังไม่ได้ยืนยันชื่อตัวหลัก") end
if uid == tostring(lp.UserId) then return finish(st, "skip", 0, nil, "ตัวนี้คือตัวหลัก") end
Net.report("pay", { n = c.n, s = "busy" })
local t = os.clock()
while Farm.on and (STATS.step == "ซื้อของ" or STATS.step == "ขายปลา") and os.clock() - t < 45 do task.wait(1) end
STATS.paying = os.clock()
if View.webNote then View.webNote("เว็บสั่งโอนให้ @" .. name .. " กำลังทำ") end
local keep, total = math.max(KEEP, tonumber(c.keep) or KEEP), 0
local want = tonumber(c.give) and math.floor(tonumber(c.give)) or nil
if want and want < 1 then return finish(st, "fail", 0, nil, "จำนวนโอนไม่ถูกต้อง") end
if want or c.give == "all" then keep = 0 end
for round = 1, 10 do
local view, why = balance()
if not view then return finish(st, total > 0 and "done" or "fail", total, nil, why) end
if round == 1 then
st.ref = top(view)
if UI.acc == acc then return finish(st, "skip", 0, view.bank, "ตัวนี้คือตัวหลัก") end
end
if want and round == 1 and view.bank < want then
return finish(st, "skip", 0, view.bank, ("เงินไม่ถึง ฿%s"):format(Kit.comma(want)))
end
local amount = math.min(math.floor(view.bank) - keep, MOST)
if want then amount = math.min(amount, want - total) end
if amount < 1 then
return finish(st, total > 0 and "done" or "skip", total, view.bank, total == 0 and ("มีไม่เกิน ฿%s ไม่ต้องโอน"):format(Kit.comma(keep)) or nil)
end
local r, bad = lookup(acc, name, uid)
if not r then return finish(st, total > 0 and "done" or "fail", total, view.bank, bad) end
if Net.leaving then return finish(st, total > 0 and "done" or "fail", total, view.bank, "กำลังย้ายห้อง ยังไม่ได้โอน") end
note(st)
STATS.paying = os.clock()
local res, lost = bank(20, "transfer", r.token, r.userId, amount, "")
if res and res.ok then
total = total + amount
local now = type(res.view) == "table" and tonumber(res.view.bank) or view.bank - amount
UI.bank, UI.bankAt = now, os.clock()
if amount < MOST then return finish(st, "done", total, now) end
elseif res then
return finish(st, total > 0 and "done" or "fail", total, view.bank, tostring(res.msg or "เกมไม่ให้โอน"))
else
task.wait(8)
local after = balance()
local sent = after and sentTo(after, st) or total
return finish(st, sent > total and "done" or "fail", sent, after and after.bank, sent <= total and "เกมไม่ตอบ (" .. tostring(lost) .. ") เช็กยอดก่อนกดใหม่" or nil)
end
end
finish(st, "done", total, UI.bank)
end
local function who(c)
local acc = digits(c.acc)
local out = { n = c.n, ok = false }
if not UI.acc then balance() end
if UI.acc == acc then
out.ok, out.name, out.uid = true, lp.Name, tostring(lp.UserId)
else
local r, bad = lookup(acc, tostring(c.name or ""), "")
if r then out.ok, out.name, out.uid = true, tostring(r.name), ("%d"):format(tonumber(r.userId)) else out.msg = bad end
end
done["who" .. c.n] = out
Net.report("who", out)
end
local function run(kind, report, c, fn)
c.n = tostring(c.n)
if done[kind .. c.n] then return Net.report(report, done[kind .. c.n]) end
if os.clock() - busy < 180 then return end
busy = os.clock()
local ok, err = pcall(fn, c)
busy = -999
if not ok then
STATS.paying = nil
View.log("คำสั่งจากเว็บพลาด: " .. tostring(err):sub(1, 80), "warn")
end
end
function STATS.money(cmd)
if type(cmd.who) == "table" and cmd.who.n then run("who", "who", cmd.who, who) end
if type(cmd.pay) == "table" and cmd.pay.n then
if cmd.pay.step == "check" then run("check", "pay", cmd.pay, check) elseif cmd.pay.step == "go" then run("go", "pay", cmd.pay, go) end
end
end
function STATS.moving() return STATS.paying ~= nil and os.clock() - STATS.paying < 90 end
Net.busy = STATS.moving
task.spawn(function()
for _ = 1, 6 do
task.wait(15)
if Guard.dead then return end
local st = recall()
local open = st and not st.fin and not done["go" .. tostring(st.n)]
if UI.acc and UI.bank and not open then return end
if os.clock() - busy >= 180 then
busy = os.clock()
pcall(function() if open then settle(st) else balance() end end)
busy = -999
end
end
end)
end

local function sellTrip(alive, sell)
Fish.reelIn()
STATS.wake()
task.wait(0.2)
local parked = false
local hrp = rootPart()

local nearShop = hrp and not seated() and math.min(flat(hrp.Position, SELL_POS), flat(hrp.Position, VEND_POS)) < 200
local atPad = seated() and flat(hrp.Position, Vector3.new(DEST[2].x, DEST[2].y, DEST[2].z)) < 60
if atPad then
if not STATS.park() then return false, "ลงรถไม่สำเร็จ" end
parked = true
elseif not nearShop then
if not STATS.travel(2, alive) then return false, "ไปจุดขายไม่สำเร็จ" end
parked = true
end

local car = not parked and myCar()
if car and not seated() and flat(car:GetPivot().Position, Vector3.new(DEST[2].x, DEST[2].y, DEST[2].z)) < 80 then
storeVehicle(car)
end

if sell and fishCount() > 0 then
STATS.step = "ขายปลา"
local npc = STATS.sellerPos()
if STATS.sellerDist() > 10 then
STATS.again(alive, function() return walkTo(SELL_POS, "NPC รับซื้อ", alive, 4) or STATS.sellerDist() < 16 end)
end
if STATS.sellerDist() > 17 then return false, "เดินไปขายไม่ถึง" end
if not sellAll() and fishCount() > 0 then

local sold = false
for n, p in ipairs({ Vector3.new(npc.X, SELL_POS.Y, npc.Z - 4), SELL_POS, SELL_POS + Vector3.new(-4, 0, 0),
SELL_POS + Vector3.new(4, 0, 0), Vector3.new(npc.X, SELL_POS.Y, npc.Z - 9) }) do
if not alive() then return false, "หยุด" end
setStatus(("ขายไม่ผ่าน เข้าใกล้ใหม่ %d/5"):format(n))
task.wait(1)
local hum = humanoid()
if hum then hum.Jump = true end
task.wait(0.5)
walkTo(p, "จุดขาย", alive, 1.5)
if sellAll() or fishCount() == 0 or (n % 2 == 0 and STATS.sellByButton(alive)) then
sold = true
break
end
end
if not sold then
setStatus(UI.sellWhy)
task.wait(5)

if fishCount() >= STATS.full or UI.full then return false, "ขายไม่ผ่าน" end
end
end
end
if sell then UI.full = false end
STATS.step = "ซื้อของ"
if not STATS.restock(alive) then return false, "ซื้อไม่ได้: " .. tostring(UI.problem) end
STATS.trips += 1
STATS.step = "กลับไปจุดตกปลา"
if not STATS.travel(1, alive) then return false, "กลับไปจุดตกปลาไม่สำเร็จ" end
return true
end

function Farm.start()
if Farm.on or Guard.dead then return end
Farm.on, Guard.restarting = true, false
Guard.touch()
Farm.run += 1
local my = Farm.run
local function alive() return Farm.on and Farm.run == my end
task.spawn(eatLoop, alive)
Farm.thread = task.spawn(function()
local fails = 0
local fished = UI.resume and UI.fished or false
UI.resume = false
while alive() do
UI.fished = fished
UI.error = nil
local ok, err = pcall(function()
if STATS.held() then
Fish.stop()
setStatus(STATS.quiz() and "กำลังตอบเลขในภาพ" or "เกมล็อกตัวอยู่ (แอดมิน/กุญแจมือ/คุก) รอปล่อย")
Guard.touch()
task.wait(1)
elseif not healthy() then
Fish.stop()
setStatus(Guard.deadText or "รอตัวละครเกิดใหม่...")
task.wait(2)
elseif not dataReady() then
setStatus("รอข้อมูลกระเป๋าโหลด...")
Guard.touch()
task.wait(1)
elseif fishCount() >= STATS.full or (UI.full and fishCount() > 0) or STATS.enough() then
STATS.step = UI.full and "ปลาเต็มชนิด ไปขาย" or fishCount() >= STATS.full and "ปลาครบ " .. fishCount() .. " ตัว ไปขาย" or "คุ้มสุดแล้ว " .. fishCount() .. " ตัว ไปขาย"
setStatus(STATS.step)
local done, why = sellTrip(alive, true)
if not done then error(why, 0) end
fished = false
fails = 0
elseif not fished and fishCount() >= 30 then
STATS.step = "ปลาค้าง " .. fishCount() .. " ตัว ไปขายก่อน"
setStatus(STATS.step)
local done, why = sellTrip(alive, true)
if not done then error(why, 0) end
fished = true
fails = 0
elseif hunger() < 20 and bag("Water") + bag("Food") == 0 and os.clock() - (UI.foodAt or -999) > 600 then

UI.foodAt = os.clock()
STATS.step = "ของกินหมด ไปซื้อ"
local done, why = sellTrip(alive, false)
if not done then error(why, 0) end
elseif bag("Balt") > 0 and not STATS.noRod() then
applyNear()
STATS.step = atSpot(4) and "ตกปลา" or "ไปจุดตกปลา"
if atSpot(4) then
fails = 0
fished, UI.fished = true, true
fishSession(alive)
elseif not goToSpot(alive) then
error("ไปจุดตกปลาไม่ได้", 0)
end
else
STATS.step = STATS.noRod() and "ไม่มีเบ็ด ไปขายและซื้อ" or "เหยื่อหมด ไปขายและซื้อ"
local done, why = sellTrip(alive, true)

if not done and UI.problem == "เงินในธนาคารไม่พอ" and fishCount() > 0 then
done, why = sellTrip(alive, true)
end
STATS.broke = not done and UI.problem == "เงินในธนาคารไม่พอ" and fishCount() == 0
if STATS.broke then
for left = 60, 1, -1 do
if not alive() then break end
setStatus(("เงินในธนาคารหมด ซื้อเหยื่อไม่ได้ เติมเงินก่อน (เช็กใหม่ใน %d วิ)"):format(left))
Guard.touch()
task.wait(1)
end
return
end
if not done then error(why, 0) end
fails = 0
end
end)
if not ok and alive() then
fails += 1
UI.error = tostring(err)
Fish.stop()
noclip(false)
if rootPart() then rootPart().Anchored = false end
RunService:UnbindFromRenderStep("SaimaiWalk")
warn("[Saimai] " .. tostring(err))
pcall(function()
if seated() and fails >= 2 then freeBody() end
backOff(alive, function(v)
local hum = humanoid()
if hum then STATS.go(hum, v) end
end)
end)
setStatus(("ติดปัญหา: %s (ลองใหม่ครั้งที่ %d)"):format(tostring(err), fails))
if fails >= 4 and Guard.recover then
fails = 0
task.spawn(Guard.recover, "พลาดซ้ำ: " .. tostring(err))
end
task.wait(math.min(1.5 * fails, 5))
end
task.wait(0.1)
end
end)
end


local idleConn = lp.Idled:Connect(function()
pcall(function()
local vu = game:GetService("VirtualUser")
vu:CaptureController()
vu:ClickButton2(Vector2.new())
end)
end)


;(function()
local parent = Kit.holder()
for _, name in ipairs({ "SaimaiAutoDrive", "SaimaiRest" }) do
pcall(function()
local old = parent:FindFirstChild(name)
if old then old:Destroy() end
end)
end
local c, make, text, card, button, comma = Kit.c, Kit.make, Kit.text, Kit.card, Kit.button, Kit.comma
local BOLD, BLACK, CENTER, RIGHT = Enum.Font.GothamBold, Enum.Font.GothamBlack, Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
Kit.theme(CFG.theme)

local gui = make("ScreenGui", { Name = "SaimaiAutoDrive", ResetOnSpawn = false, IgnoreGuiInset = true,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, parent)
View.gui = gui
local W, H = 456, 300
local SIZES = { 0.86, 1, 1.16 }


local shell = make("Frame", { Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, CFG.wx, 0.5, CFG.wy),
Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1, BorderSizePixel = 0 }, gui)
local scale = make("UIScale", {}, shell)
for i, pad in ipairs({ 9, 4 }) do
Kit.glow(Kit.frame(shell, -pad, -pad, W + pad * 2, H + pad * 2, c.white, i == 1 and 0.93 or 0.88, 18 + pad), 35)
end
local main = Kit.frame(shell, 0, 0, W, H, c.white, 0, 18)
main.Active = true
make("UIGradient", { Rotation = 70, Color = ColorSequence.new(c.bg2, c.bg) }, main)
Kit.glow(Kit.stroke(main, c.white, 0.25, 1.4), 35)
local haze = Kit.frame(main, 0, 0, W, 110, c.white, 0, 18)
local hazeFade = Kit.glow(haze, 90)
hazeFade.Transparency = NumberSequence.new(0.84, 1)

local header = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(W, 46) }, main)
local face = Kit.frame(header, 12, 8, 30, 30, c.white, 0.86, 15)
Kit.glow(Kit.stroke(face, c.white, 0, 1.6), 45)
text(face, lp.Name:sub(1, 1):upper(), 0, 0, 30, 30, 14, { Font = BLACK, TextXAlignment = CENTER })
Kit.round(make("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(30, 30),
Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=60&h=60"):format(lp.UserId) }, face), true)
Kit.glow(text(header, "Saimai Tide", 51, 7, 100, 17, 15, { Font = BLACK, TextColor3 = c.white }), 0)
text(header, lp.Name .. "  ·  รุ่น " .. Kit.VERSION, 51, 24, 200, 15, 12, { TextColor3 = c.dim })
local meter = Kit.frame(header, W - 196, 12, 116, 22, c.white, 0.92, 11)
local meterText = text(meter, "", 0, 0, 116, 22, 11, { TextColor3 = c.dim, TextXAlignment = CENTER })
local minBtn = button(header, "", W - 73, 10, 28, 26, "glass")
Kit.frame(minBtn, 9, 12, 10, 2, c.text, 0, 1)
local closeBtn = button(header, "", W - 39, 10, 28, 26, "danger")
for _, turn in ipairs({ 45, -45 }) do
local line = Kit.frame(closeBtn, 8, 12, 12, 2, c.bad, 0, 1)
line.Rotation = turn
end


local PX, PY, PW, PH = 64, 48, W - 74, H - 58
local pages, tabs, shownTab = {}, {}, nil
local mark = Kit.frame(main, 0, 0, 3, 24, c.white, 0, 2)
Kit.glow(mark, 90)
local function openTab(name, quick)
if not pages[name] then name = "home" end
if name ~= shownTab and not quick then
pages[name].Position = UDim2.fromOffset(PX + 14, PY)
Kit.tween(pages[name], 0.25, { Position = UDim2.fromOffset(PX, PY) })
end
shownTab = name
for key, t in pairs(tabs) do
local on = key == name
pages[key].Visible = on
t.icon(on and Kit.a or c.faint)
t.label.TextColor3 = on and c.text or c.faint
Kit.tween(t.back, quick and 0 or 0.2, { BackgroundTransparency = on and 0.9 or 1 })
end
Kit.tween(mark, quick and 0 or 0.25, { Position = UDim2.fromOffset(0, tabs[name].y + 11) })
CFG.tab = name
if View.refresh then pcall(View.refresh) end
end
View.openTab = openTab
for i, it in ipairs({ { "home", "หน้าหลัก" }, { "stats", "สถิติ" }, { "gear", "ตั้งค่า" }, { "send", "Discord" }, { "log", "บันทึก" } }) do
local y = PY + (i - 1) * 49
local b = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
Position = UDim2.fromOffset(6, y), Size = UDim2.fromOffset(52, 46) }, main)
local back = Kit.frame(b, 0, 0, 52, 46, c.white, 1, 11)
tabs[it[1]] = { y = y, back = back, icon = Kit.glyph(b, it[1], 17, 7),
label = text(b, it[2], -3, 28, 58, 14, it[1] == "send" and 10 or 12, { TextXAlignment = CENTER, TextTruncate = Enum.TextTruncate.None }) }
pages[it[1]] = make("Frame", { Name = it[1], BackgroundTransparency = 1, Position = UDim2.fromOffset(PX, PY), Size = UDim2.fromOffset(PW, PH), Visible = false }, main)
b.Activated:Connect(function() openTab(it[1]) saveCfg() end)
end
Kit.tint(function(a) if shownTab then tabs[shownTab].icon(a) end end)


local home = pages.home
local hero = card(home, 0, 0, PW, 64)
Kit.glow(Kit.frame(hero, 0, 0, PW, 64, c.white, 0, 13), 0).Transparency = NumberSequence.new(0.84, 1)
local orb = Kit.frame(hero, 12, 13, 38, 38, c.off, 0.84, 19)
local core = Kit.frame(orb, 13, 13, 12, 12, c.off, 0, 6)
local spin = Kit.spinner(orb, 0, 0, 38)
local title = text(hero, "พร้อมเริ่มงาน", 62, 7, PW - 192, 19, 17, { Font = BOLD })
local sub = text(hero, View.says, 62, 26, PW - 192, 15, 12, { TextColor3 = c.text, TextTransparency = 0.18 })
local eta = text(hero, "", 62, 42, PW - 192, 14, 11, { TextColor3 = c.dim })
local startBtn, startLabel = button(hero, "เริ่มฟาร์ม", PW - 122, 11, 112, 42, "main")
local stopBtn = button(hero, "หยุด", PW - 122, 11, 112, 42, "danger")
View.startBtn, View.stopBtn = startBtn, stopBtn


local flow = card(home, 0, 71, PW, 48)
local gapX = (PW - 64) / 4
Kit.frame(flow, 32, 16, gapX * 4, 2, c.white, 0.86, 1)
local flowFill = Kit.frame(flow, 32, 16, 0, 2, c.white, 0, 1)
Kit.glow(flowFill, 0)
local nodes = {}
for i, it in ipairs({ { "ตกปลา", "Rod" }, { "ไปร้าน", "Car" }, { "ขายปลา", "Money" }, { "ซื้อของ", "Balt" }, { "ขับกลับ", "Car" } }) do
local x = 32 + (i - 1) * gapX
local dot = Kit.frame(flow, x - 12, 5, 24, 24, c.bg2, 0, 12)
local ring = Kit.stroke(dot, c.white, 0.8, 1.2)
local lit = Kit.frame(dot, 0, 0, 24, 24, c.white, 1, 12)
Kit.glow(lit, 45)
local img, back = Kit.icon(dot, it[2], 4, 4, 16)
nodes[i] = { ring = ring, lit = lit, img = img, back = back,
label = text(flow, it[1], x - 32, 31, 64, 14, 12, { TextXAlignment = CENTER, TextColor3 = c.faint }) }
end


local tiles = {}
local tw = (PW - 21) / 4
for i, it in ipairs({ { "money", "รายได้" }, { "rate", "บาท / ชม." }, { "fish", "ตกได้" }, { "time", "เวลาฟาร์ม" } }) do
local f = card(home, (i - 1) * (tw + 7), 126, tw, 54)
text(f, it[2], 10, 5, tw - 14, 14, 12, { TextColor3 = c.dim })
local v = text(f, "-", 10, 18, tw - 14, 20, 17, { Font = BLACK })
if i == 1 then Kit.glow(v, 0) v.TextColor3 = c.white end
tiles[it[1]] = { v = v, s = text(f, "", 10, 37, tw - 14, 13, 11, { TextColor3 = c.faint }) }
end


local bagCard = card(home, 0, 187, PW, 55)
local gauges = {}
local gw = PW / 4
for i, it in ipairs({ { "fish", "ปลา", "Fish" }, { "bait", "เหยื่อ", "Balt" }, { "water", "น้ำ", "Water" }, { "food", "ความอิ่ม", "Food" } }) do
local x = (i - 1) * gw + 10
Kit.icon(bagCard, it[3], x, 8, 26)
gauges[it[1]] = { v = text(bagCard, "-", x + 31, 5, gw - 42, 16, 13, { Font = BOLD }),
set = Kit.bar(bagCard, x, 42, gw - 20, 5) }
text(bagCard, it[2], x + 31, 21, gw - 42, 14, 12, { TextColor3 = c.dim })
end


local stats = pages.stats
local chart = card(stats, 0, 0, 246, 146)
text(chart, "รายได้แต่ละรอบ", 12, 8, 120, 16, 13, { Font = BOLD })
local lastText = text(chart, "", 118, 8, 116, 16, 12, { TextXAlignment = RIGHT, TextColor3 = c.dim })
local emptyText = text(chart, "ขายรอบแรกแล้วกราฟจะขึ้นตรงนี้", 0, 64, 246, 16, 12, { TextXAlignment = CENTER, TextColor3 = c.faint })
local bars = {}
for i = 1, 14 do
local f = make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromOffset(12 + (i - 1) * 16, 122), Size = UDim2.fromOffset(12, 4),
BackgroundColor3 = c.white, BackgroundTransparency = 0.9, BorderSizePixel = 0 }, chart)
Kit.round(f, 3)
bars[i] = { f = f, g = Kit.glow(f, 90) }
end
local chartFoot = text(chart, "", 12, 126, 222, 14, 12, { TextColor3 = c.dim })
local sums = card(stats, 253, 0, PW - 253, 146)
local sumRows = {}
for i, it in ipairs({ { "total", "ขายสะสม" }, { "caught", "ตกได้สะสม" }, { "round", "เวลาต่อรอบ" }, { "level", "เลเวลตกปลา" } }) do
local y = 6 + (i - 1) * 34.5
text(sums, it[2], 12, y, 106, 14, 11, { TextColor3 = c.dim })
sumRows[it[1]] = text(sums, "-", 12, y + 13, 108, 17, 15, { Font = BLACK })
if i < 4 then Kit.frame(sums, 12, y + 32, PW - 277, 1, c.white, 0.9) end
end
local kinds = card(stats, 0, 153, PW, 89)
text(kinds, "ปลาในกระเป๋า", 12, 6, 120, 16, 13, { Font = BOLD })
local worthText = text(kinds, "", 130, 6, PW - 142, 16, 12, { TextXAlignment = RIGHT, TextColor3 = c.dim })
local species = {}
local sw = (PW - 16) / 7
for i, it in ipairs({ { "Fish", "ปลา" }, { "Mackerel", "ปลาทู" }, { "Squid", "หมึก" }, { "Salmon", "แซลมอน" }, { "Crab", "ปู" }, { "Tuna", "ทูน่า" }, { "Shark", "ฉลาม" } }) do
local x = 8 + (i - 1) * sw
Kit.icon(kinds, it[1], x + sw / 2 - 13, 25, 26)
species[i] = { id = it[1], v = text(kinds, "0", x, 52, sw, 14, 12, { Font = BOLD, TextXAlignment = CENTER }),
set = Kit.bar(kinds, x + 7, 81, sw - 14, 3) }
text(kinds, it[2], x - 2, 65, sw + 4, 13, 11, { TextXAlignment = CENTER, TextColor3 = c.dim })
end


local gear = make("ScrollingFrame", { Position = UDim2.fromOffset(-3, -2), Size = UDim2.fromOffset(PW + 11, PH + 4), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
ScrollBarImageColor3 = c.dim, ScrollBarImageTransparency = 0.4, ScrollingDirection = Enum.ScrollingDirection.Y }, pages.gear)
local gy = 0
local function heading(t)
text(gear, t, 8, gy + (gy > 0 and 6 or 1), 200, 16, 12, { Font = BOLD, TextColor3 = c.dim })
gy = gy + (gy > 0 and 27 or 22)
end
local function row(h)
local f = card(gear, 3, gy, PW, h)
gy = gy + h + 6
return f
end
local function lock(on) gear.ScrollingEnabled = not on end
local function slideRow(label, key, lo, hi, step, unit, chips, changed)
local f = row(chips and 66 or 52)
text(f, label, 12, 7, 170, 17, 13, { Font = BOLD })
local value = text(f, "", PW - 92, 7, 80, 17, 15, { Font = BLACK, TextXAlignment = RIGHT })
Kit.tint(function(a) value.TextColor3 = a end)
local paint = {}
local slide
local function show()
value.Text = CFG[key] .. (unit or "")
for _, p in ipairs(paint) do p() end
end
slide = Kit.slider(f, 12, chips and 36 or 22, PW - 24, lo, hi, step, function() return CFG[key] end, function(v, final)
CFG[key] = v
show()
if changed then changed(v) end
if final then saveCfg() end
end, lock)
for i, it in ipairs(chips or {}) do
local b, l = button(f, it[1], 118 + (i - 1) * 60, 6, 55, 21, "glass", function()
CFG[key] = it[2]
show()
slide()
if changed then changed(it[2]) end
saveCfg()
end)
l.TextSize = 11
paint[i] = function()
local on = CFG[key] == it[2]
b.BackgroundTransparency = on and 0.72 or 0.92
l.TextColor3 = on and c.text or c.dim
end
end
show()
return show
end
local function flipRow(label, note, get, set)
local f = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
Position = UDim2.fromOffset(0, 0), Size = UDim2.fromScale(1, 1) }, row(44))
text(f, label, 12, 6, PW - 80, 16, 13, { Font = BOLD })
text(f, note, 12, 23, PW - 80, 14, 12, { TextColor3 = c.dim })
local show = Kit.switch(f, PW - 54, 10, get)
show(true)
f.Activated:Connect(function() set(not get()) show() end)
return show
end
View.flipRow, View.row, View.heading, View.gear = flipRow, row, heading, gear

heading("ฟาร์ม")
slideRow("ความเร็วรถ", "carSpeed", 100, 300, 10, "", { { "นิ่ม 120", 120 }, { "กลาง 150", 150 }, { "ไว 180", 180 } })
flipRow("ขายตอนคุ้มสุดเอง", "ปลาชนิดที่ตกบ่อยเต็มแล้ว ตกต่อได้น้อยลง ก็ไปขายเลย", function() return CFG.smart end, function(on)
CFG.smart = on
saveCfg()
end)
slideRow("ขายเมื่อปลาครบ (มากสุด)", "full", 40, 140, 10, " ตัว", nil, function(v) STATS.full = v end)
flipRow("ขายสมบัติที่ตกได้ด้วย", "ชิ้นละราว ฿2,875 ขายพร้อมปลา (ถ้าไม่มีแร่อื่นในกระเป๋า)", function() return CFG.treasure end, function(on)
CFG.treasure = on
saveCfg()
end)
do
local f = row(44)
text(f, "หลุดแล้วเข้าใหม่เอง", 12, 6, PW - 24, 16, 13, { Font = BOLD })
View.moveNote = text(f, "กำลังเช็ก", 12, 23, PW - 24, 14, 12, { TextColor3 = c.dim })
end
do
local f = row(44)
text(f, "รับคำสั่งจากเว็บ: เปิด/ปิดฟาร์ม + โอนให้ตัวหลัก", 12, 6, PW - 24, 16, 13, { Font = BOLD })
local note = text(f, "โอนเฉพาะส่วนที่เกิน ฿10,000 ตอนกดยืนยันในเว็บ", 12, 23, PW - 24, 14, 12, { TextColor3 = c.dim, TextTruncate = Enum.TextTruncate.AtEnd })
function View.webNote(t) note.Text = t end
end
slideRow("กินเมื่อความอิ่มต่ำกว่า", "eatAt", 10, 95, 5, "%")
do
local f = row(40)
text(f, "จุดยืนห่างน้ำ", 12, 0, 160, 40, 13, { Font = BOLD })
local v = text(f, "", PW - 92, 0, 44, 40, 14, { Font = BLACK, TextXAlignment = CENTER })
local function show() v.Text = (CFG.near > 0 and "+" or "") .. CFG.near end
for _, it in ipairs({ { "−", PW - 122, -1 }, { "+", PW - 40, 1 } }) do
button(f, it[1], it[2], 7, 28, 26, "glass", function()
CFG.near = math.clamp((tonumber(CFG.near) or 2) + it[3], -4, 10)
show()
saveCfg()
applyNear()
end)
end
show()
end
flipRow("เหวี่ยงเบ็ดไว (ทดลอง)", "เก็บเบ็ดแล้วเหวี่ยงใหม่ทันที ได้ปลาเพิ่มราว 10% ไม่ไวขึ้นจะพักเอง", function() return CFG.quick end, function(on)
CFG.quick = on
Fish.fast.off, Fish.fast.bad = nil, 0
saveCfg()
end)
function View.finish() gear.CanvasSize = UDim2.fromOffset(0, gy + 2) end
View.pages = pages


local pill = make("TextButton", { Name = "Mini", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, CFG.px, 0.5, CFG.py),
Size = UDim2.fromOffset(152, 44), BackgroundColor3 = c.bg2, BackgroundTransparency = 0.06, BorderSizePixel = 0, Visible = false }, gui)
local pillScale = make("UIScale", {}, pill)
Kit.round(pill, true)
local pillRing = Kit.stroke(pill, c.off, 0.1, 1.8)
Kit.icon(pill, "Fish", 9, 8, 28)
local pillFish = text(pill, "", 44, 6, 88, 17, 14, { Font = BLACK })
local pillMoney = text(pill, "", 44, 23, 88, 14, 12, { TextColor3 = c.dim })
local pillDot = Kit.frame(pill, 132, 18, 8, 8, c.off, 0, 4)


local rest = make("ScreenGui", { Name = "SaimaiRest", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = -5, Enabled = false,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, parent)
View.rest = rest
pcall(function() rest.ScreenInsets = Enum.ScreenInsets.None end)
local sky = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = c.white, BorderSizePixel = 0 }, rest)
make("UIGradient", { Rotation = 80, Color = ColorSequence.new(c.bg2, c.bg) }, sky)
local dawn = make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.55), BackgroundColor3 = c.white, BorderSizePixel = 0 }, rest)
Kit.glow(dawn, 90).Transparency = NumberSequence.new(1, 0.8)
local board = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(430, 250), BackgroundTransparency = 1 }, rest)
local boardScale = make("UIScale", {}, board)
local restName = text(board, lp.Name, 0, 0, 430, 26, 20, { Font = BLACK, TextXAlignment = CENTER })
local restState = text(board, "", 0, 28, 430, 18, 13, { TextXAlignment = CENTER, TextColor3 = c.dim })
local restMoney = text(board, "฿0", 0, 54, 430, 60, 54, { Font = BLACK, TextXAlignment = CENTER, TextColor3 = c.white })
Kit.glow(restMoney, 0)
local restRate = text(board, "", 0, 116, 430, 18, 13, { TextXAlignment = CENTER, TextColor3 = c.dim })
local restBar = Kit.bar(board, 45, 150, 340, 10)
local restFish = text(board, "", 45, 164, 340, 18, 13, { Font = BOLD, TextXAlignment = CENTER })
local restBag = text(board, "", 0, 184, 430, 16, 12, { TextXAlignment = CENTER, TextColor3 = c.dim })
View.restBtn = button(board, "เปิดหน้าต่าง", 80, 212, 130, 34, "glass", function() View.mini(false) end)
button(board, "ดูเกม 30 วิ", 220, 212, 130, 34, "glass", function()
STATS.peek = os.clock() + 30
if STATS.power then STATS.power() end
end)


local hidden, resting, zoom = false, false, 1
local function visible()
local off = hidden or View.away == true
rest.Enabled = resting and CFG.afk and not off
shell.Visible = not CFG.mini and not off
pill.Visible = CFG.mini and not off and not rest.Enabled
board.Visible = CFG.mini
end
function View.mini(on)
CFG.mini = on
saveCfg()
visible()
if not on then
scale.Scale = zoom * 0.9
Kit.tween(scale, 0.3, { Scale = zoom }, Enum.EasingStyle.Back)
end
if View.refresh then pcall(View.refresh) end
end
function View.resting(on)
resting = on == true
visible()
end
function View.step(on) View.away = on visible() end
local holds, hiddenAt = 0, 0
function UI.hide(on)
holds = math.max(0, holds + (on and 1 or -1))
if on and not hidden then hiddenAt = os.clock() end
hidden = holds > 0
visible()
end
function UI.show()
holds, hidden = 0, false
visible()
end
function UI.covers(at)
for _, f in ipairs({ shell, pill }) do
local p, size = f.AbsolutePosition, f.AbsoluteSize
if f.Visible and at.X >= p.X and at.X <= p.X + size.X and at.Y >= p.Y and at.Y <= p.Y + size.Y then return true end
end
return false
end

function STATS.uncover(btn)
if not UI.covers(btn.AbsolutePosition + btn.AbsoluteSize / 2) then return function() end end
UI.hide(true)
task.wait(0.05)
return function() UI.hide(false) end
end
local function fit()
local s = gui.AbsoluteSize
if s.X < 50 or s.Y < 50 then return end
local base = math.clamp(math.min(s.X * 0.96 / W, s.Y * 0.86 / H), 0.55, PC.on and 1 or 1.9)
zoom = math.min(base * (SIZES[CFG.size] or 1), s.X * 0.99 / W, s.Y * 0.97 / H)
scale.Scale = zoom
pillScale.Scale = math.clamp(math.min(s.X, s.Y) / 390, 0.85, PC.on and 1 or 1.6)
boardScale.Scale = math.clamp(math.min(s.X / 470, s.Y / 300), 0.6, PC.on and 1.2 or 2.4)
Kit.keep(shell, W * zoom, H * zoom)
Kit.keep(pill, 152 * pillScale.Scale, 44 * pillScale.Scale)
end
View.fit = fit
Kit.on(gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
minBtn.Activated:Connect(function() View.mini(true) end)
Kit.drag(header, shell, nil, function(at) CFG.wx, CFG.wy = at.X.Offset, at.Y.Offset saveCfg() end)
Kit.drag(pill, pill, function() View.mini(false) end, function(at) CFG.px, CFG.py = at.X.Offset, at.Y.Offset saveCfg() end)
local sure = -9
closeBtn.Activated:Connect(function()
if os.clock() - sure < 3 then
CFG.auto = false
Net.power(false)
saveCfg()
Boot.quit("กดปิดสคริปต์")
View.shutdown()
else
sure = os.clock()
Kit.toast(gui, "แตะ ✕ อีกครั้งเพื่อปิดสคริปต์", "warn")
end
end)


local money, moneyRun = 0, 0
local function showMoney(v)
tiles.money.v.Text, restMoney.Text = "฿" .. Kit.short(v), "฿" .. comma(v)
end
local function setMoney(v)
if v == money then return end
local from = money
money, moneyRun = v, moneyRun + 1
local my = moneyRun
task.spawn(function()
for i = 1, 12 do
if my ~= moneyRun then return end
showMoney(from + (v - from) * (1 - (1 - i / 12) ^ 3))
task.wait(0.05)
end
end)
end
showMoney(0)
function View.pop(n)
local par, x, y = bagCard, 78, 4
if CFG.mini then
if not rest.Enabled then return end
par, x, y = board, 292, 160
elseif shownTab ~= "home" or not shell.Visible then
return
end
local l = text(par, "+" .. n, x, y, 40, 18, 15, { Font = BLACK, TextColor3 = c.good, ZIndex = 3 })
Kit.tween(l, 1, { Position = UDim2.fromOffset(x, y - 16), TextTransparency = 1 })
task.delay(1.1, function() l:Destroy() end)
end


local MOOD = { off = c.off, run = c.good, warn = c.warn, bad = c.bad }
local function stage(step)
if not step then return 0 end
if step == "ตกปลา" then return 1 elseif step == "ขายปลา" then return 3 elseif step == "ซื้อของ" then return 4 end
if step:find("กลับ", 1, true) or step:find("ไปจุดตกปลา", 1, true) then return 5 end
return 2
end
View.stage = stage
local function clock(sec) return ("%02d:%02d"):format(sec // 3600, sec % 3600 // 60) end
local at
local function flowTo(now)
if now == at then return end
at = now
Kit.tween(flowFill, 0.5, { Size = UDim2.fromOffset(math.max(now - 1, 0) * gapX, 2) })
for i, n in ipairs(nodes) do
local on, past = i == now, i < now
n.lit.BackgroundTransparency = on and 0 or 1
n.ring.Transparency = on and 0 or past and 0.35 or 0.8
n.ring.Color = (on or past) and Kit.a or c.white
n.img.ImageTransparency = (on or past) and 0 or 0.45
n.back.TextTransparency = (on or past) and 0 or 0.45
n.label.TextColor3 = on and c.text or past and c.dim or c.faint
n.label.Font = on and BOLD or Enum.Font.GothamMedium
end
end
Kit.tint(function(a) for i, n in ipairs(nodes) do if at and i <= at then n.ring.Color = a end end end)
local function pageHome(d)
local color = MOOD[d.mood]
local trouble = d.mood == "bad" or d.mood == "warn"
orb.BackgroundColor3, core.BackgroundColor3 = color, color
spin(d.mood == "run" and not d.resting)
title.Text = d.head
title.TextColor3 = trouble and color or c.text
sub.Text = trouble and d.state or d.mood == "off" and (d.seconds > 60 and "หยุดไว้ก่อน ยอดยังอยู่ครบ" or "ระบบพร้อมแล้ว") or View.says
eta.Text = d.hint
startBtn.Visible, stopBtn.Visible = not d.running, d.running
flowTo(d.running and stage(d.step) or 0)
setMoney(d.earned)
tiles.money.s.Text = d.sales > 0 and ("ขาย " .. d.sales .. " รอบ") or "ยังไม่ได้ขาย"
tiles.rate.v.Text, tiles.rate.s.Text = d.rate > 0 and Kit.short(d.rate) or "-", d.rate > 0 and "เฉลี่ยทั้งรอบรัน" or "รอขายรอบแรก"
tiles.fish.v.Text, tiles.fish.s.Text = comma(d.got), "หลุด " .. comma(d.lost)
tiles.time.v.Text, tiles.time.s.Text = clock(d.seconds), d.running and "ชั่วโมง:นาที" or "หยุดอยู่"
gauges.fish.v.Text = d.fish .. "/" .. CFG.full
gauges.fish.set(d.fish / CFG.full)
gauges.bait.v.Text = d.bait .. "/" .. BAIT_TARGET
gauges.bait.set(d.bait / BAIT_TARGET, d.bait < 10 and c.warn or nil)
gauges.water.v.Text = d.water .. "/" .. WATER_TARGET
gauges.water.set(d.water / WATER_TARGET, d.water < 3 and c.warn or nil)
gauges.food.v.Text = math.floor(d.hunger) .. "%"
gauges.food.set(d.hunger / 100, d.hunger < 25 and c.bad or nil)
end
local function pageStats(d)
local list, best, sum = d.rounds, 0, 0
for _, v in ipairs(list) do best, sum = math.max(best, v), sum + v end
emptyText.Visible = #list == 0
lastText.Text = #list > 0 and ("ล่าสุด ฿" .. comma(list[#list])) or ""
chartFoot.Text = #list > 0 and ("สูงสุด ฿%s   ·   เฉลี่ย ฿%s"):format(comma(best), comma(sum / #list)) or ""
for i, b in ipairs(bars) do
local v = list[#list - #bars + i]
local tall = v and math.floor(math.max(6, 88 * v / math.max(best, 1))) or 4
b.g.Enabled = v ~= nil
b.f.BackgroundTransparency = v == nil and 0.93 or i == #bars and 0 or 0.45
if tall ~= b.tall then
b.tall = tall
Kit.tween(b.f, 0.5, { Size = UDim2.fromOffset(12, tall) })
end
end
sumRows.total.Text = "฿" .. Kit.short(d.totalMoney)
sumRows.caught.Text = comma(d.totalFish) .. " ตัว"
sumRows.round.Text = d.roundMin and ("%.1f นาที"):format(d.roundMin) or "-"
local info = Fish.info
sumRows.level.Text = info and ("%s/%s"):format(tostring(info.level), tostring(info.maxLevel or "?")) or "-"
for _, s in ipairs(species) do
local n = bag(s.id)
s.v.Text = tostring(n)
s.v.TextColor3 = n >= STATS.cap and c.warn or n > 0 and c.text or c.faint
s.set(n / STATS.cap, n >= STATS.cap and c.warn or nil)
end
local worth, chest = STATS.value(), bag("Treasure")
worthText.Text = (chest > 0 and ("สมบัติ %d ชิ้น   ·   "):format(chest) or "") .. (worth > 0 and ("มูลค่า ฿" .. comma(worth)) or "ยังไม่มีปลา")
end
local function pageRest(d)
restState.Text = d.mood == "run" and View.says or d.head
restState.TextColor3 = d.mood == "run" and c.dim or MOOD[d.mood]
setMoney(d.earned)
restRate.Text = d.rate > 0 and ("฿%s ต่อชั่วโมง   ·   ขาย %d รอบ   ·   %s ชม."):format(comma(d.rate), d.sales, clock(d.seconds))
or ("ทำมาแล้ว %s ชม.   ·   รอขายรอบแรก"):format(clock(d.seconds))
restBar(d.fish / CFG.full)
restFish.Text = ("ปลา %d / %d ตัว"):format(d.fish, CFG.full)
restBag.Text = ("เหยื่อ %d   ·   น้ำ %d   ·   อิ่ม %d%%"):format(d.bait, d.water, math.floor(d.hunger))
end
function View.still() spin(false) end
function View.paint(d)
if hidden and os.clock() - hiddenAt > 15 then UI.show() end
if CFG.mini then
if rest.Enabled then pageRest(d) end
local color = MOOD[d.mood]
pillRing.Color, pillDot.BackgroundColor3 = color, color
pillFish.Text = d.fish .. "/" .. CFG.full .. " ตัว"
pillMoney.Text = d.sales > 0 and ("฿" .. Kit.short(d.earned)) or (d.running and "ยังไม่ได้ขาย" or "หยุดอยู่")
return
end
meterText.Text = ("%s FPS  ·  %s MB"):format(tostring(d.fps or "-"), tostring(d.ram or "-"))
if shownTab == "home" then pageHome(d) elseif shownTab == "stats" then pageStats(d) elseif shownTab == "log" and View.paintLog then View.paintLog() end
end
openTab(CFG.tab, true)
fit()
visible()
pcall(Kit.boot)
end)()

View.heading("ประหยัดเครื่อง")
;(function()
local okLight, Lighting = pcall(function() return game:GetService("Lighting") end)
if not okLight then Lighting = nil end
local function render(on) pcall(function() RunService:Set3dRenderingEnabled(on) end) end

local EFFECT = { ParticleEmitter = true, Trail = true, Beam = true, Smoke = true, Fire = true, Sparkles = true,
PointLight = true, SpotLight = true, SurfaceLight = true, BloomEffect = true, BlurEffect = true,
SunRaysEffect = true, DepthOfFieldEffect = true, Clouds = true }
-- รูปลวดลายบนของในแมพ: เอาแค่รูปออกเพื่อคืนแรม ตัววัตถุ การชน และวัสดุ (ใช้เช็กน้ำ/ถนน) อยู่ครบ
local IMAGE = { Decal = "Texture", Texture = "Texture", MeshPart = "TextureID", SpecialMesh = "TextureId" }
local function strip(o)
local key = IMAGE[o.ClassName]
if not key then o.Enabled = false return end
if not CFG.deep or o[key] == "" or lp.Character and o:IsDescendantOf(lp.Character) then return end
o[key] = ""
end
local queue, head, started = {}, 1, false
local push
local function scan()
for _, root in ipairs({ workspace, Lighting }) do
pcall(function() for _, o in ipairs(root:GetDescendants()) do push(o) end end)
end
end
local function start(again)
if started then if again then scan() end return end
started = true
pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
pcall(function() setfpscap(30) end)
pcall(function() Lighting.GlobalShadows = false; Lighting.FogEnd = 1e6 end)
pcall(function()
local t = workspace.Terrain
t.WaterWaveSize, t.WaterWaveSpeed, t.WaterReflectance = 0, 0, 0
end)
push = function(o) if EFFECT[o.ClassName] or CFG.deep and IMAGE[o.ClassName] then queue[#queue + 1] = o end end
for _, root in ipairs({ workspace, Lighting }) do
pcall(function() Kit.on(root.DescendantAdded, push) end)
end
scan()
Kit.on(RunService.Heartbeat, function()
local stop = math.min(#queue, head + 149)
while head <= stop do
local o = queue[head]
queue[head] = false
head = head + 1
pcall(strip, o)
end
if head > #queue and head > 1 then queue, head = {}, 1 end
end)
end

local applied, shown, capped
function STATS.setFps(tap) -- เฟรมต่ำสุดที่ยังทำงานครบ: รอปลา 10, มินิเกม/ขับรถ/ซื้อขาย 30
if tap ~= nil then STATS.tapAt = tap and os.clock() or nil end
if not applied then return end
local tapping = STATS.tapAt and os.clock() - STATS.tapAt < 8
local want = applied == "rest" and not tapping and (CFG.deep and 10 or 15) or (CFG.lowGfx or CFG.eco or CFG.deep) and 30 or 60
if want == capped then return end
capped = want
pcall(function() setfpscap(want) end)
end
function STATS.power()
if not (CFG.eco or CFG.deep) and not applied then return end
local peek = os.clock() < (STATS.peek or 0)
STATS.resting = CFG.eco and not STATS.quiz() and Farm.on and STATS.weAnchored == true and healthy() and not peek
local dark = STATS.resting or CFG.no3d or CFG.deep and Farm.on and Drive.busy == true and not STATS.quiz() and not peek

local state = not STATS.resting and "work" or os.clock() - (STATS.touched or -99) < 8 and "awake" or "rest"
if applied ~= state or shown ~= dark then
applied, shown = state, dark
render(not dark)
View.resting(STATS.resting or CFG.no3d)
end
STATS.setFps()
end
local function redo()
applied, capped = "", nil
STATS.power()
if not (CFG.eco or CFG.deep) then applied = nil end
end
Kit.on(UIS.InputBegan, function(i)
if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
STATS.touched = os.clock()
if STATS.resting and applied == "rest" then pcall(STATS.power) end
end)
View.flipRow("ปิดภาพตอนยืนตกปลา", "ประหยัด CPU มากสุดตอนรอปลา", function() return CFG.eco end, function(on)
CFG.eco = on
saveCfg()
redo()
end)
View.flipRow("ประหยัดสุดตลอดเวลา", "รอปลา 10 FPS ปิดภาพตอนขับ ลดรูปในแมพ", function() return CFG.deep end, function(on)
CFG.deep = on
saveCfg()
if on then start(true) end
redo()
end)
View.flipRow("จอสรุปตอนตกปลา", "ย่อหน้าต่างแล้วโชว์ยอดใหญ่ ๆ แทนจอขาว", function() return CFG.afk end, function(on)
CFG.afk = on
saveCfg()
View.resting(STATS.resting or CFG.no3d)
end)
View.flipRow("ลดเอฟเฟกต์และเงา", "ถ้าปิด ต้องเข้าเกมใหม่ภาพถึงกลับเหมือนเดิม", function() return CFG.lowGfx end, function(on)
CFG.lowGfx = on
saveCfg()
if on then start() end
end)
View.flipRow("ปิดภาพ 3D ตลอดเวลา", "เห็นแต่เมนู กินเครื่องน้อยสุด", function() return CFG.no3d end, function(on)
CFG.no3d = on
saveCfg()
redo()
end)
if CFG.lowGfx or CFG.deep then start() end
if CFG.no3d then render(false) View.resting(true) end
end)()

View.heading("หน้าตา")
;(function()
local f = View.row(44)
Kit.text(f, "ธีม", 12, 0, 40, 44, 13, { Font = Enum.Font.GothamBold })
local rings = {}
local function mark() for i, s in ipairs(rings) do s.Transparency = CFG.theme == i and 0 or 0.85 end end
for i, t in ipairs(Kit.themes) do
local b = Kit.make("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = Kit.c.white,
Position = UDim2.fromOffset(48 + (i - 1) * 36, 9), Size = UDim2.fromOffset(26, 26) }, f)
Kit.round(b, true)
Kit.make("UIGradient", { Rotation = 45, Color = ColorSequence.new(t[1], t[2]) }, b)
rings[i] = Kit.stroke(b, Kit.c.white, 0.85, 2)
b.Activated:Connect(function()
CFG.theme = i
Kit.theme(i)
mark()
saveCfg()
View.refresh()
end)
end
mark()
Kit.text(f, "ขนาด", 206, 0, 40, 44, 13, { Font = Enum.Font.GothamBold })
local chips = {}
local function show() for i, x in ipairs(chips) do x.BackgroundTransparency = CFG.size == i and 0.72 or 0.92 end end
for i, name in ipairs({ "เล็ก", "กลาง", "ใหญ่" }) do
chips[i] = Kit.button(f, name, 246 + (i - 1) * 44, 10, 40, 24, "glass", function()
CFG.size = i
saveCfg()
show()
View.fit()
end)
end
show()
end)()

View.heading("เครื่องมือ")
;(function()
local tools = {
{ "เทสขายตรงนี้", function()
Kit.toast(View.gui, "กำลังลองขาย...")
local ok = sellAll()
Kit.toast(View.gui, UI.sellWhy or (ok and "ขายแล้ว" or "ขายไม่ได้"), ok and "good" or "warn")
pcall(function() setclipboard(UI.sellWhy) end)
end },
{ "จำทิศหันหน้าตกปลา", function() saveFacing() Kit.toast(View.gui, "จำทิศหันหน้าแล้ว", "good") end },
{ "จำจุดกด (กดเอง 1 รอบ)", function(_, label)
Farm.stop()
View.teach = label
label.Text = UI.teach() and "หยุดจำจุดกด" or "จำจุดกด (กดเอง 1 รอบ)"
end },
{ "ล้างจุดกดที่จำไว้", function() UI.forget() Kit.toast(View.gui, "ล้างจุดกดแล้ว", "good") end },
{ "กลับหัวรถ (ถ้าวิ่งถอยหลัง)", function()
flipFront = not flipFront
CFG.flip = flipFront
saveCfg()
Kit.toast(View.gui, flipFront and "หัวรถ: กลับด้าน" or "หัวรถ: ปกติ", "good")
end },
{ "คืนค่าเริ่มต้นทั้งหมด", function()
for k, v in pairs(View.defaults) do CFG[k] = v end
STATS.full = CFG.full
saveCfg()
Kit.toast(View.gui, "คืนค่าแล้ว รันสคริปต์ใหม่เพื่อให้ครบทุกจุด", "good")
end },
{ "เปลี่ยนห้อง (เข้าใหม่)", function()
if os.clock() - (View.hopAt or -99) > 5 then
View.hopAt = os.clock()
return Kit.toast(View.gui, "กดอีกครั้งเพื่อออกจากห้องนี้ไปห้องใหม่", "warn")
end
View.hopAt = nil
Net.moveRoom()
Kit.toast(View.gui, "กำลังไปล็อบบี้หาห้องใหม่...", "good")
end },
}
local half = (382 - 6) / 2
for i = 1, #tools, 2 do
local f = View.row(34)
f.BackgroundTransparency = 1
f:FindFirstChildOfClass("UIStroke").Transparency = 1
for k = 0, 1 do
local it = tools[i + k]
if it then Kit.button(f, it[1], k * (half + 6), 0, half, 34, "glass", it[2]) end
end
end
end)()
View.finish()


local function refreshBig() if View.refresh then pcall(View.refresh) end end
View.startBtn.Activated:Connect(function()
if Farm.on or Guard.restarting then return end
if UI.teachConn then
UI.teach()
if View.teach then View.teach.Text = "จำจุดกด (กดเอง 1 รอบ)" end
end
CFG.auto = true
Net.power(true)
saveCfg()
View.log("กดเริ่มฟาร์ม", "act")
Farm.start()
refreshBig()
end)
View.stopBtn.Activated:Connect(function()
Guard.restarting, CFG.auto = false, false
Net.power(false)
View.log("กดหยุดฟาร์ม", "act")
stopAll("หยุดฟาร์มแล้ว")
saveCfg()
refreshBig()
end)


;(function()
local c, text = Kit.c, Kit.text
local pg = View.pages.log
local top = Kit.card(pg, 0, 0, 382, 60)
local chips = {}
for i = 1, 12 do
local x, y = 8 + (i - 1) % 6 * 61.5, i > 6 and 33 or 8
local f = Kit.frame(top, x, y, 58, 19, c.white, 0.94, 9)
chips[i] = { dot = Kit.frame(f, 7, 7, 5, 5, c.faint, 0, 3), t = text(f, "", 15, 0, 43, 19, 11, { TextColor3 = c.dim }) }
end
local list = Kit.card(pg, 0, 67, 382, 135)
local scroll = Kit.make("ScrollingFrame", { Position = UDim2.fromOffset(10, 7), Size = UDim2.fromOffset(366, 121), BackgroundTransparency = 1,
BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = c.dim, ScrollBarImageTransparency = 0.4, CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y }, list)
local body = text(scroll, "", 0, 0, 356, 0, 12, { RichText = true, TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y,
TextYAlignment = Enum.TextYAlignment.Top, LineHeight = 1.18, TextTruncate = Enum.TextTruncate.None, TextColor3 = c.dim })
local HEX = { good = "#42E49A", warn = "#FFC75C", bad = "#FF6278", act = "#F1F5FF" }
local function safe(s) return (s:gsub("[&<>]", { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;" })) end
function View.paintLog(force)
if not (View.dirty or force) then return end
View.dirty = false
for i, chip in ipairs(chips) do
local it = STATS.checks and STATS.checks[i]
chip.t.Text = it and it[1] or "-"
chip.dot.BackgroundColor3 = not it and c.faint or it[2] == true and c.good or it[2] == false and c.bad or c.warn
end
local out, lines = {}, View.lines
for i = #lines, math.max(1, #lines - 59), -1 do
local l = lines[i]
local t = safe(l[2])
out[#out + 1] = '<font color="#687598">' .. l[1] .. "</font>  " .. (HEX[l[3]] and ('<font color="%s">%s</font>'):format(HEX[l[3]], t) or t)
end
body.Text = #out > 0 and table.concat(out, "\n") or "ยังไม่มีเหตุการณ์"
end
function View.report()
local out = { ("Saimai Tide รุ่น %s | %s | แมพ %s | %s"):format(Kit.VERSION, lp.Name, tostring(game.PlaceId), os.date("%d/%m %H:%M")),
("สถานะ %s | ขั้น %s | ขายได้ %d (%d รอบ) | ตกได้ %d หลุด %d | %s FPS %s MB"):format(STATS.state or "-", tostring(STATS.step),
STATS.earned, STATS.sales, Fish.got, Fish.lost, tostring(STATS.fps), tostring(STATS.ram)) }
for _, it in ipairs(STATS.checks or {}) do
out[#out + 1] = (it[2] == true and "✓ " or it[2] == false and "✗ " or "? ") .. it[1] .. (it[3] and " - " .. it[3] or "")
end
for _, l in ipairs(View.lines) do out[#out + 1] = l[1] .. " " .. l[2] end
out[#out + 1] = "— หลุด/เข้าใหม่ —"
for i = math.max(1, #Boot.log - 40), #Boot.log do out[#out + 1] = Boot.log[i] end
return table.concat(out, "\n")
end
function View.saveLog()
if View.saved == #View.lines and View.savedLast == View.lines[#View.lines] then return end
View.saved, View.savedLast = #View.lines, View.lines[#View.lines]
pcall(function() writefile("Saimai_Log.txt", View.report()) end)
end
Kit.button(pg, "คัดลอกบันทึก", 0, 209, 188, 33, "main", function()
View.saveLog()
local copy = setclipboard or toclipboard
local ok = copy ~= nil and STATS.bounded(3, copy, View.report())
Kit.toast(View.gui, ok and "คัดลอกแล้ว วางส่งได้เลย" or "คัดลอกไม่ได้ เปิดไฟล์ Saimai_Log.txt แทน", ok and "good" or "warn")
end)
Kit.button(pg, "ตรวจระบบใหม่", 194, 209, 188, 33, "glass", function()
Kit.toast(View.gui, "กำลังตรวจทุกระบบ...")
task.spawn(function()
STATS.check()
local bad = 0
for _, it in ipairs(STATS.checks) do if it[2] == false then bad = bad + 1 end end
Kit.toast(View.gui, bad == 0 and "ทุกระบบพร้อม" or ("พบ %d จุดที่ไม่พร้อม ดูในบันทึก"):format(bad), bad == 0 and "good" or "warn")
end)
end)
end)()


function STATS.autoFile()
if Boot.auto then return true end
local ok, v = pcall(readfile, Boot.file .. "_AutoSeen.txt")
return ok and v == "1"
end
function STATS.check()
local out = {}
local function add(name, ok, note) out[#out + 1] = { name, ok, note } end
add("กดปุ่ม", firesignal ~= nil or nil, firesignal == nil and "ตัวรันไม่มี firesignal ใช้ทัชจอแทน" or nil)
local wrote = pcall(function()
writefile("Saimai_Test.txt", "1")
assert(readfile("Saimai_Test.txt") == "1")
end)
add("เขียนไฟล์", wrote, not wrote and "จำค่าไม่ได้ และโหลดต่อเองไม่ได้" or nil)
local move = " ย้ายไฟล์ " .. Boot.file .. "_AutoExec.lua จาก Workspace ไป Autoexecute"
if STATS.autoFile() then add("รันเองหลังหลุด", true, "ผ่าน Autoexecute")
elseif Net.arm() then add("รันเองหลังหลุด", nil, "ใช้คิวของตัวรัน บางรอบอาจไม่ติด" .. move)
else add("รันเองหลังหลุด", false, "ตัวรันไม่มีคิว ต้อง" .. move:sub(2)) end
local http = (syn and syn.request) or http_request or request
add("ส่งเน็ต", http ~= nil or nil, http == nil and "ส่ง Discord ไม่ได้ แต่ฟาร์มได้ปกติ" or nil)
local req = remoteAt("RPSet2", "Request")
local okFish, info = ask(req, 4, "fishState")
local good = okFish and type(info) == "table" and info.level ~= nil
if good then Fish.readState(info) end
add("ตกปลา", Fish.link() and (good or nil), not req and "ยังไม่เจอรีโมตตกปลา" or good and info.hook and ("ติดเบ็ด %s%% ได้คู่ %s%%"):format(tostring(info.hook), tostring(info.doubleChance)) or tostring(type(info) == "table" and info.msg or info))
local rod, hasRod = tonumber(lp:GetAttribute("SaimaiBagItem_RodLv1")), nil
if rod then hasRod = rod > 0 or STATS.rodIgnore == true end
add("เบ็ด", hasRod, hasRod == false and "ไม่มีเบ็ด จะไปซื้อให้ ฿500" or nil)
add("กระเป๋า", dataReady() or nil, not dataReady() and "ข้อมูลยังไม่มา" or nil)
add("ขายปลา", RS:FindFirstChild("SaimaiFarmSell") ~= nil, nil)
add("ตู้ซื้อ", remoteAt("SaimaiVending", "Request") ~= nil and remoteAt("SaimaiVending", "Open") ~= nil, nil)
add("โรงรถ", RS:FindFirstChild("VehicleGarageAction") ~= nil or nil, not RS:FindFirstChild("VehicleGarageAction") and "ใช้ปุ่ม E ที่จุดเบิกแทน" or nil)
local pad = lp.PlayerGui:FindFirstChild("SaimaiMobileControlsGui")
add("ปุ่มวิ่ง", PC.on or pad ~= nil and pad:FindFirstChild("MBtn_sprint", true) ~= nil or nil, PC.on and "คอม: ใช้ปุ่ม Shift" or not pad and "ไม่เจอ จะเดินปกติแทน" or nil)
add("อาหาร", bag("Water") + bag("Food") > 0 or nil, bag("Water") + bag("Food") == 0 and "ไม่มีของกิน จะซื้อรอบหน้า" or nil)
STATS.checks = out
local bad = {}
for _, it in ipairs(out) do
if it[2] == false then bad[#bad + 1] = it[1] .. (it[3] and " (" .. it[3] .. ")" or "") end
end
View.log(#bad == 0 and "ตรวจระบบ: พร้อมทุกอย่าง" or "ตรวจระบบ: ไม่พร้อม " .. table.concat(bad, ", "), #bad == 0 and "good" or "warn")
View.dirty = true
if View.refresh then pcall(View.refresh) end
return #bad == 0
end
task.spawn(function()
local t = os.clock()
while not dataReady() and os.clock() - t < 90 do task.wait(1) end
task.wait(1)
pcall(STATS.check)
end)

local seenText = ""
local function running() return Farm.on or Guard.restarting end


local function recover(why)
if Guard.restarting or Guard.dead then return end
Guard.strikes += 1
local hrp, car = rootPart(), myCar()
local note = ("ค้างที่: %s | %s | ขั้น: %s | นั่ง: %s คนขับ: %s | ห่างจุดตก: %d | ห่างรถ: %d | ปลา %d เหยื่อ %d | กู้ครั้งที่ %d"):format(
why, seenText, tostring(STATS.step), tostring(seated()), tostring(driverSeated()),
hrp and flat(hrp.Position, STAND_POS) or -1,
(hrp and car) and flat(hrp.Position, car:GetPivot().Position) or -1, fishCount(), bag("Balt"), Guard.strikes)
pcall(function()
local hum = humanoid()
note = note .. (" | เร็ว %.1f ตรึง %s ล้ม %s ท่า %s พลัง %s เลิกวิ่ง %s"):format(hum.WalkSpeed, tostring(hrp.Anchored),
tostring(hum.PlatformStand), tostring(hum:GetState()):gsub("Enum.HumanoidStateType.", ""),
tostring(lp:GetAttribute("Stamina")), tostring(STATS.noRun ~= nil))
note = note .. (" | รุ่น " .. Kit.VERSION .. " | ช่วง %s คุมเฟรมล่าสุด %.0f วิ รอแมพ %s"):format(tostring(STATS.phase),
os.clock() - (STATS.frameAt or 0), tostring(STATS.paused()))
for _, k in ipairs({ "SaimaiFrozen", "SaimaiAdminFrozen", "SaimaiCuffed", "SaimaiCollectionLock", "SaimaiStreamBusy",
"SaimaiBampen", "SaimaiInLobby" }) do
local v = lp:GetAttribute(k) or lp.Character:GetAttribute(k)
if v then note = note .. " " .. k .. "=" .. tostring(v) end
end
end)
pcall(function() writefile("Saimai_Stuck.txt", note) end)
View.log(note, "bad")
UI.resume = true
stopAll("ค้าง เริ่มใหม่ครั้งที่ " .. Guard.strikes)
Guard.restarting = true
if Farm.thread then pcall(task.cancel, Farm.thread) end
pcall(function() RunService:UnbindFromRenderStep("SaimaiWalk") end)
if hrp then hrp.Anchored = false end
UI.show()
UI.receipt, UI.vend = nil, nil
if Guard.strikes >= 2 then task.spawn(pcall, freeBody) end
if Guard.strikes >= 3 then UI.ghost = car; pcall(nextSpot) end
task.delay(Guard.strikes > 3 and 5 or 1.5, function()
if Guard.restarting then Farm.start() end
end)
end


local function progressMark()
return fishCount() .. ":" .. bag("Balt") .. ":" .. bag("Water") .. ":" .. STATS.earned .. ":" .. STATS.trips
end
local lastMark, markAt, lastPos = "", os.clock(), nil
STATS.limMove, STATS.limWait = STATS.limMove or 12, STATS.limWait or 25
local function guardStep()
local now = os.clock()
local mark = progressMark()
if mark ~= lastMark or not running() then
lastMark, markAt = mark, now
STATS.markAt = now
Guard.strikes = 0
end
if View.says ~= seenText or not Farm.on then
seenText = View.says
Guard.touch()
end

if STATS.paused() then
STATS.pausedAt = STATS.pausedAt or now
local at = rootPart()
if at then STATS.load(at.Position) end
if now - STATS.pausedAt < 40 then STATS.moveFrom = nil; Guard.touch() end
else
STATS.pausedAt = nil
end

local hrp = rootPart()
if hrp and (not lastPos or (hrp.Position - lastPos).Magnitude > 4) then
lastPos = hrp.Position
Guard.touch()
end
if atSpot(4) and now - (Fish.alive or 0) < 20 then Guard.touch() end

if Guard.restarting then
STATS.restartAt = STATS.restartAt or now
if now - STATS.restartAt > 90 then Guard.restarting, STATS.restartAt = false, nil end
else
STATS.restartAt = nil
end
if CFG.auto and not Farm.on and not Guard.restarting and not Guard.dead and not Guard.kicked and not Net.leaving and healthy() then
STATS.offAt = STATS.offAt or now
if now - STATS.offAt > 30 then
STATS.offAt, UI.resume = nil, true
STATS.release()
Farm.start()
end
else
STATS.offAt = nil
end
if not Farm.on then return end
Guard.recover = recover
if Farm.thread and coroutine.status(Farm.thread) == "dead" then return recover("ลูปฟาร์มหยุดเอง") end
if healthy() and STATS.moveFrom and now - (STATS.moveSeen or 0) < 1 and now - STATS.moveAt > 8 then
STATS.release()
return recover("ตัวแข็ง สั่งเดินแล้วไม่ไป")
end

local limit = STATS.limMove
if STATS.step == "ตกปลา" or STATS.step == "ขายปลา" or STATS.step == "ซื้อของ" or seenText:find("เบิก", 1, true) or seenText:find("เมนู", 1, true)
or seenText:find("พาว", 1, true) or seenText:find("เก็บรถ", 1, true) then limit = STATS.limWait end
if seenText:find("^เดิน") then limit = STATS.limMove end
if healthy() and not STATS.held() and now - Guard.at > limit then return recover("ไม่ขยับ " .. limit .. " วิ") end

local blocked = STATS.broke or UI.problem == "เงินในธนาคารไม่พอ"
if STATS.onFoot and now - STATS.onFoot < 700 then STATS.walkedAt = now end
if STATS.held() then markAt = now end
local idle = now - math.min(math.max(markAt, STATS.walkedAt or 0), markAt + 900)
if idle > 300 and not blocked and now - (Guard.deepAt or -999) > 600 then
Guard.deepAt = now
Guard.strikes = math.max(Guard.strikes, 2)
return recover("5 นาทีไม่มีอะไรคืบหน้า")
end

if idle > 600 and not blocked and CFG.auto and not STATS.moving() and now - (Guard.hopAt or -9999) > 600 then
Guard.hopAt = now
setStatus("10 นาทีไม่คืบหน้า ย้ายห้องใหม่...")
View.log("10 นาทีไม่คืบหน้า ย้ายห้อง", "warn")
if UI.alert then task.spawn(pcall, UI.alert, "⚠️ 10 นาทีไม่มีอะไรคืบหน้า กำลังย้ายห้อง") end
Net.moveRoom("10 นาทีไม่คืบหน้า")
end
end


Boot.onLost = function(t, code)
local why = Kit.cutText(t, 90)
if CFG.quick and (code == 267 or code == 268 or code == nil and (why:lower():find("kick", 1, true) or why:find("เตะ", 1, true))) then
CFG.quick = false
saveCfg()
View.log("ปิดเหวี่ยงเบ็ดไวให้แล้ว เผื่อเป็นสาเหตุที่โดนออก", "warn")
end
stopAll("หลุดจากเกม กำลังเข้าใหม่เอง: " .. why)
View.log("หลุดจากเกม " .. (code and "(" .. code .. ") " or "") .. why, "bad")
if UI.alert then UI.alert("⚠️ หลุดจากเกม กำลังเข้าใหม่เอง: " .. why) end
end
Boot.onTell = function(t) if Net.leaving then setStatus(t) end end


local function checkAvoid()
local who = Net.met()
if not who then STATS.metWho, STATS.metSince = nil, nil return end
if Net.leaving or not CFG.auto or STATS.moving() then return end
local now = os.clock()
if now - (STATS.metAt or -99) < 30 then return end

STATS.metSince = STATS.metSince or now
if Net.boots() and healthy() and (myCar() or seated()) and now - STATS.metSince < 90 then
if STATS.metTold ~= who then
STATS.metTold = who
View.log("เจอ @" .. who .. " เก็บรถก่อนแล้วจะย้าย", "warn")
end
return
end
STATS.metAt = now
if not Net.boots() then
if STATS.metWho ~= who then View.log("เจอ @" .. who .. " แต่ยังย้ายเองไม่ได้ กดเปลี่ยนห้อง 1 ครั้งก่อน", "bad") end
STATS.metWho = who
return
end
if STATS.metWho ~= who then
STATS.metWho = who
pcall(function() Net.badRooms(tonumber(readfile("Saimai_Room_" .. Net.id .. ".txt"))) end)
View.log("เจอ @" .. who .. " กำลังย้ายห้อง", "warn")
if UI.alert then task.spawn(pcall, UI.alert, "⚠️ เจอ @" .. who .. " ในห้อง กำลังย้ายห้อง") end
end
setStatus("เจอ @" .. who .. " กำลังย้ายห้อง...")
Net.moveRoom("เจอ @" .. who)
end


local function refreshState()
local label, mood, head = "หยุดอยู่", "off", "พร้อมเริ่มงาน"
local quiet = os.clock() - Guard.at
if Guard.kicked then
label, mood, head = View.says, "bad", "โดนออกจากเกม"
elseif Net.leaving then
label, mood, head = View.says, "warn", "กำลังกลับล็อบบี้"
elseif Guard.restarting then
label, mood, head = "ค้าง กำลังเริ่มใหม่", "warn", "กำลังเริ่มใหม่"
elseif Farm.on then
if not healthy() then
label, mood, head = Guard.deadText or "ตาย / รอเกิดใหม่", "bad", "รอเกิดใหม่"
elseif STATS.needHuman() then
label, mood, head = "เข้าเกมไปตอบเลขในภาพ เสร็จแล้วฟาร์มต่อเอง", "bad", "ต้องกดเลขเอง"
elseif STATS.quiz() then
label, mood, head = "กำลังตอบเลขในภาพอัตโนมัติ...", "run", "กำลังตอบเลข"
elseif STATS.held() then
label, mood, head = "เกมล็อกตัวอยู่ รอปล่อย", "warn", "เกมล็อกตัวไว้"
elseif STATS.pausedAt and os.clock() - STATS.pausedAt > 2 then
label, mood, head = ("เกมกำลังโหลดแมพ %d วิ"):format(os.clock() - STATS.pausedAt), "warn", "รอเกมโหลดแมพ"
elseif STATS.broke then
label, mood, head = "เติมเงินเข้าธนาคารแล้วจะทำต่อเอง", "bad", "เงินหมด ซื้อเหยื่อไม่ได้"
elseif UI.error then
label, mood, head = "ติดปัญหา: " .. UI.error, "bad", "ติดปัญหา กำลังแก้เอง"
elseif quiet > 8 then
label, mood, head = ("รออยู่ %d วิ: %s"):format(quiet, seenText), "warn", "รอสักครู่"
else
label, mood = "กำลังฟาร์ม: " .. (STATS.step or "เริ่มต้น"), "run"
head = STATS.step == "ตกปลา" and "กำลังตกปลา" or STATS.step or "กำลังเริ่ม"
end
elseif STATS.waiting and CFG.auto then
label, mood, head = View.says, "warn", "กำลังเตรียมตัว"
end
STATS.state, STATS.mood, STATS.head = label, mood, head
STATS.bad = mood == "bad" or (mood == "warn" and quiet > 20)
end
local elapsed, lastBeat = 0, nil
local function hint()
if Guard.kicked then return "เปิดเกมใหม่เอง แล้วสคริปต์จะเข้าห้องและฟาร์มต่อให้" end
if Net.leaving then return "ไม่ต้องกดอะไร ลองให้เรื่อย ๆ จนกว่าจะเข้าได้" end
if not running() then return STATS.waiting and CFG.auto and "กำลังรอตัวละครพร้อม" or "แตะครั้งเดียว ที่เหลือระบบทำเองทุกขั้น" end
local t = ("รอบที่ %d"):format(STATS.sales + 1)
if STATS.step ~= "ตกปลา" or not STATS.fishFrom then return t end
if STATS.roundFish < 5 or STATS.hits < 5 then return t .. "  ·  เพิ่งเริ่มตก" end
local each = (os.clock() - STATS.fishFrom) / STATS.hits
local casts = math.min((CFG.full - fishCount()) * STATS.hits / STATS.roundFish, bag("Balt"))
if CFG.smart then casts = math.min(casts, STATS.castsLeft(120) or casts) end
local left = casts * each / 60
return t .. (left > 1 and ("  ·  ไปขายในอีก ~%d นาที"):format(math.ceil(left)) or "  ·  ใกล้ไปขายแล้ว")
end
function View.refresh()
View.paint({
mood = STATS.mood or "off", head = STATS.head or "", state = STATS.state or "", running = running() or CFG.auto and STATS.waiting == true, step = STATS.step,
resting = STATS.resting, earned = STATS.earned, sales = STATS.sales,
rate = STATS.sales > 0 and elapsed >= 300 and math.floor(STATS.earned * 3600 / elapsed) or 0,
got = Fish.got, lost = Fish.lost + (Fish.slip or 0), seconds = elapsed, fish = fishCount(), bait = bag("Balt"), water = bag("Water"), hunger = hunger(),
rounds = STATS.total.rounds, totalMoney = STATS.total.money, totalFish = STATS.total.fish, roundMin = STATS.roundMin(),
fps = STATS.fps, ram = STATS.ram, hint = hint(),
})
end
STATS.guardId, STATS.guardBeat = 1, os.clock()
task.spawn(function()
while View.gui.Parent do
Boot.pulse = os.clock()
pcall(checkAvoid)
task.wait(1)
end
end)
task.spawn(function()
while View.gui.Parent do
if View.moveNote then
View.moveNote.Text = STATS.autoFile() and "เปิดตลอด · รันเองผ่าน Autoexecute แล้ว ติดทุกรอบ" or "เปิดตลอด · ยังไม่มีไฟล์ใน Autoexecute บางรอบอาจไม่รันเอง"
end
task.wait(5)
end
end)
task.spawn(function()
local silent, count, missAt, whole = 0, -1, os.clock(), false
local half = "Saimai_Half_" .. Net.id .. ".txt"
local function look()
local now, req = os.clock(), remoteAt("RPSet2", "Request")
if Boot.leaving or not CFG.auto then
silent, missAt = 0, now
elseif not req then
local n = #RS:GetChildren()
if n ~= count then count, missAt = n, now end
local ok, times = pcall(readfile, half)
times = ok and tonumber(times) or 0
if now - missAt > 90 and times < 2 then
missAt = now
pcall(writefile, half, tostring(times + 1))
Boot.leave("แมพโหลดมาไม่ครบ")
end
else
missAt = now
if not whole then
whole = true
pcall(function() if readfile(half) ~= "0" then writefile(half, "0") end end)
end

local ok, why = true, nil
if now - (STATS.markAt or now) > 180 then ok, why = ask(req, 8, "fishState") end
silent = not ok and why == "เซิร์ฟเวอร์ไม่ตอบ" and silent + 1 or 0
if silent >= 3 and not STATS.moving() then
silent = 0
if not (Boot.linked and Boot.linked() == true) then Boot.leave("เซิร์ฟเวอร์ไม่ตอบ ไม่มีกล่องขึ้น")
elseif now - (Guard.hopAt or -9999) > 600 then
Guard.hopAt = now
Net.moveRoom("เซิร์ฟเวอร์ค้าง ไม่ตอบ 3 ครั้ง")
end
end
end
end
while View.gui.Parent do
pcall(look)
task.wait(8)
end
end)
local function guardLoop(id)
local tick = 0
while View.gui.Parent and STATS.guardId == id do
local beat = os.clock()
STATS.guardBeat = beat
if running() and lastBeat then elapsed = elapsed + math.min(beat - lastBeat, 5) end
lastBeat = beat

local okGuard, guardErr = pcall(guardStep)
if not okGuard then warn("[Saimai] ตัวเฝ้าพลาด: " .. tostring(guardErr)) end
pcall(refreshState)
pcall(STATS.power)
tick = tick + 1
if tick % 4 == 0 then
local now = os.clock()
STATS.fps = STATS.fpsAt and math.floor((STATS.frames or 0) / math.max(now - STATS.fpsAt, 0.1) + 0.5) or nil
STATS.fpsAt, STATS.frames = now, 0
pcall(function() STATS.ram = math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()) end)
end
if tick % 20 == 0 then pcall(UI.notePads) end
if tick % 90 == 0 then
pcall(View.saveLog)
pcall(STATS.addUp)
end
local okPaint, paintErr = pcall(View.refresh)
if not okPaint and STATS.paintErr ~= tostring(paintErr) then
STATS.paintErr = tostring(paintErr)
warn("[Saimai] วาดหน้าจอพลาด: " .. STATS.paintErr)
end
task.wait(STATS.resting and 1 or 0.5)
end
end
task.spawn(guardLoop, 1)

Kit.on(RunService.Heartbeat, function()
local now = os.clock()
STATS.frames = (STATS.frames or 0) + 1
if now - STATS.guardBeat > 8 and View.gui.Parent then
STATS.guardId, STATS.guardBeat = STATS.guardId + 1, now
task.spawn(guardLoop, STATS.guardId)
end
if STATS.weAnchored and now > (STATS.holdUntil or 0) then
STATS.weAnchored = false
local hrp = rootPart()
if hrp then hrp.Anchored = false end
end
end)


;(function()
local FILE = "Saimai_Webhook.txt"
local url = ""
pcall(function()
local saved = readfile(FILE)
if saved ~= "" then url = saved end
end)
local share = true -- ส่งสถานะเข้าเว็บเสมอ (ใช้ตรวจคีย์) ปิดไม่ได้
local SHOWN = "✔ ตั้งลิงก์แล้ว (แตะเพื่อเปลี่ยน)"
local rawHttp = (syn and syn.request) or http_request or request
local http = rawHttp and function(o)
local ok, res = STATS.bounded(20, rawHttp, o)
return ok and res or nil
end
local afkOk, afkAt = false, 0

local function valid(u)
return u:match("^https://discord%.com/api/webhooks/%d+/[%w%-_]+$") ~= nil
or u:match("^https://discordapp%.com/api/webhooks/%d+/[%w%-_]+$") ~= nil
end
local function send(title, text, ping)
if not (share and http and valid(url)) then return false end
local red = STATS.bad
local body = HttpService:JSONEncode({
content = ping and "@here " .. lp.Name .. " ต้องเข้าไปกดเลข" or nil,
allowed_mentions = { parse = ping and { "everyone" } or {} },
embeds = { {
title = title,
color = red and 0xF45C6E or 0x4ADE80,
description = text and ("**%s** (ID %d)\n%s"):format(lp.Name, lp.UserId, text) or ("**%s** (ID %d)\n%s%s\n🐟 ได้ปลา %d  หลุด %d%s\n⏱ %02d:%02d ชม.\nเหยื่อ %d  น้ำ %d  หิว %d%%\n🏦 เงินธนาคาร %s\n🛡 Anti AFK %s · <t:%d:T>"):format(
lp.Name, lp.UserId, ("● " .. (STATS.state or "-")), STATS.moneyLine(), Fish.got, Fish.lost, STATS.roundLine(),
elapsed // 3600, elapsed % 3600 // 60, bag("Balt"), bag("Water"), hunger(),
UI.bank and tostring(UI.bank) or "ยังไม่ทราบ", afkOk and "ทำงาน" or "ใช้ไม่ได้", os.time()),
} },
})
local ok, res = pcall(http, { Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body })
return ok and type(res) == "table" and (res.StatusCode or 0) < 300
end


local BOARD_ID = ""

local total = STATS.total
local addUp = STATS.addUp

local lastCode = "ไม่มีการตอบกลับ"
local function call(method, link, data)
local ok, res = pcall(http, { Url = link, Method = method, Headers = { ["Content-Type"] = "application/json" },
Body = data and HttpService:JSONEncode(data) or nil })
lastCode = ok and type(res) == "table" and tostring(res.StatusCode) or "ไม่มีการตอบกลับ"
if not (ok and type(res) == "table" and (res.StatusCode or 0) < 300) then return nil end
local good, body = pcall(function() return HttpService:JSONDecode(res.Body) end)
return good and body or nil
end

local function boardPayload(rows)
local keys, money, fish = {}, 0, 0
for id, row in pairs(rows) do
keys[#keys + 1] = id
money += tonumber(row:match("💰 (%d+)")) or 0
fish += tonumber(row:match("🐟 (%d+)")) or 0
end
table.sort(keys)
local out = {}
local size = 0
for _, id in ipairs(keys) do
size += (utf8.len(rows[id]) or #rows[id]) + 1
if size > 4000 then break end
out[#out + 1] = rows[id]
end
return { allowed_mentions = { parse = {} }, embeds = { {
title = ("📊 ยอดรวม %d ไอดี: 💰 %d บาท · 🐟 %d ตัว"):format(#keys, money, fish),
description = table.concat(out, "\n"), color = 0x2DD4BF,
} } }
end


local function savedBoard()
local info = call("GET", url)
if not info then return nil, false end
return tostring(info.name):match("^SaimaiBoard (%d+)$"), true
end
local function newBoard(payload)
local msg = call("POST", url .. "?wait=true", payload)
if not (msg and msg.id) then return nil end
local id = tostring(msg.id)
call("PATCH", url, { name = "SaimaiBoard " .. id })
return id
end


task.spawn(function()
while View.gui.Parent do
afkOk = pcall(function()
local vu = game:GetService("VirtualUser")
vu:CaptureController()
vu:ClickButton2(Vector2.new())
end)
afkAt = os.time()
task.wait(240)
end
end)
task.spawn(function()
while View.gui.Parent do
if STATS.quiz() and Farm.on then
View.step(true)
View.log("เจอเช็คเลขในภาพ หยุดฟาร์มให้ตัวตอบเลขทำงาน", "bad")
local nextAt, times, from = os.clock() + 30, 0, os.clock()
local clearSince
local function keypadUp()
local pg = lp:FindFirstChild("PlayerGui")
local g = pg and pg:FindFirstChild("RPSet2Gui")
local fc = g and g:FindFirstChild("FishCheck")
return fc ~= nil and (not fc:IsA("GuiObject") or fc.Visible ~= false)
end
while View.gui.Parent do
if STATS.quiz() or keypadUp() then clearSince = nil else clearSince = clearSince or os.clock() end
if clearSince and os.clock() - clearSince >= 4 then break end
if times < 5 and os.clock() >= nextAt then
times, nextAt = times + 1, os.clock() + 180
pcall(STATS.power)
task.spawn(pcall, send, "🔢 ต้องกดเลขเอง", ("เกมให้ตอบเลขในภาพก่อนตกปลาต่อ รอมาแล้ว %d นาที\nตอบเสร็จแล้วสคริปต์ฟาร์มต่อเอง"):format((os.clock() - from) // 60), true)
end
task.wait(0.5)
end
View.step(false)
View.log("ตอบเลขแล้ว ฟาร์มต่อ", "good")
end
task.wait(0.5)
end
end)

local function webData(off)
if off then return { id = tostring(lp.UserId), name = lp.Name, v = Kit.VERSION, place = "farm", status = "ปิดสคริปต์", on = false, off = true } end
addUp()
local rounds = total.rounds
return {
id = tostring(lp.UserId), name = lp.Name, v = Kit.VERSION, place = "farm",
status = STATS.head or "", note = STATS.mood == "run" and hint() or STATS.state or "",
on = running() or Guard.kicked == true or Net.leaving == true or (CFG.auto and STATS.waiting == true), off = false, bad = STATS.bad == true,
total = total.money, caught = total.fish, last = rounds[#rounds] or 0, trips = STATS.sales,
fish = fishCount(), bait = bag("Balt"), water = bag("Water"), food = hunger(),
seconds = math.floor(elapsed), bank = UI.bank or -1, afk = afkOk and os.time() - afkAt < 600, fps = STATS.fps or 0, ram = STATS.ram or 0,
perHour = (Farm.on and elapsed >= 300) and math.floor(STATS.earned * 3600 / elapsed) or 0,
sw = CFG.auto == true, acc = UI.acc,
}
end

local function updateBoard()
addUp()
if not (share and http and valid(url)) then return false end
local id, reached = savedBoard()
if not reached then return false end
if not id then
task.wait(math.random() * 5)
id = savedBoard()
if not id then
local mine = newBoard(boardPayload({}))
if not mine then return false end
task.wait(2)
id = savedBoard() or mine
if id ~= mine then pcall(http, { Url = url .. "/messages/" .. mine, Method = "DELETE" }) end
end
end
BOARD_ID = id
local link = url .. "/messages/" .. BOARD_ID
local msg = call("GET", link)
if not msg then return false end
local site = Net.site(tostring(msg.content or ""):match("SaimaiWeb (%S+)"))
if site and not Net.webTyped then Net.setWeb(site) end
local rows = {}
local embed = msg.embeds and msg.embeds[1]
for row in ((embed and embed.description) or ""):gmatch("[^\n]+") do
local id = row:match("^`(%d+)`")
if id then rows[id] = row end
end
local icon = not running() and "⚪" or STATS.bad and "🔴" or "🟢"
local state = ("● " .. (STATS.state or "-")):gsub("^● ", ""):gsub("^กำลังฟาร์ม: ", ""):gsub("[\r\n]", " ")
if (utf8.len(state) or 0) > 40 then state = state:sub(1, utf8.offset(state, 41) - 1) .. "…" end
local perHour = (Farm.on and elapsed >= 300) and math.floor(STATS.earned * 3600 / elapsed) or 0
rows[tostring(lp.UserId)] = ("`%d` %s **%s** · %s · 💰 %d · 🐟 %d · 🎒%d 🪱%d 💧%d ⚡%d · ⏱%s · 🏦%s · <t:%d:R>"):format(
lp.UserId, icon, lp.Name, state, total.money, total.fish,
fishCount(), bag("Balt"), bag("Water"), perHour,
("%02d:%02d"):format(elapsed // 3600, elapsed % 3600 // 60), UI.bank and tostring(UI.bank) or "-", os.time())
local payload = boardPayload(rows)
if Net.web ~= "" and Net.web ~= site then payload.content = "SaimaiWeb " .. Net.web end
if call("PATCH", link, payload) == nil then return false end
Net.webTyped = nil
return true
end

local function createBoard()
if not (share and http and valid(url)) then Kit.toast(View.gui, "ต้องมีลิงก์ Webhook ก่อน", "warn") return end
if not newBoard(boardPayload({})) then Kit.toast(View.gui, "สร้างกระดานไม่ได้ (" .. lastCode .. ")", "warn") return end
updateBoard()
Kit.toast(View.gui, "สร้างกระดานใหม่แล้ว", "good")
end


do
local c, text, pg, W = Kit.c, Kit.text, View.pages.send, 382
local link = Kit.card(pg, 0, 0, W, 60)
text(link, "ลิงก์ Webhook (แตะช่องเพื่อเปลี่ยน)", 12, 7, 300, 15, 12, { TextColor3 = c.dim })
local box = Kit.make("TextBox", { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), BackgroundTransparency = 1, TextColor3 = c.text,
PlaceholderText = "วางลิงก์ที่นี่", PlaceholderColor3 = c.faint, Font = Enum.Font.GothamMedium, TextSize = 12, ClearTextOnFocus = false,
TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = SHOWN },
Kit.frame(link, 10, 26, W - 20, 26, c.ink, 0.35, 8))
box.Focused:Connect(function() box.Text = "" end)
box.FocusLost:Connect(function()
local new = box.Text:gsub("%s", "")
if new == "" then
box.Text = SHOWN
elseif valid(new) then
url = new
pcall(function() writefile(FILE, url) end)
box.Text = SHOWN
Kit.toast(View.gui, "เปลี่ยนลิงก์แล้ว", "good")
else
box.Text = "✘ ลิงก์ไม่ถูกต้อง"
end
end)
Kit.button(pg, "ส่งทดสอบ", 0, 67, 188, 34, "main", function()
Kit.toast(View.gui, "กำลังส่ง...")
task.spawn(function()
local sent = send("ทดสอบ")
local board = updateBoard()
Kit.toast(View.gui, sent and board and "ส่งและอัปเดตกระดานสำเร็จ"
or ("ข้อความ " .. (sent and "ได้" or "ไม่ได้") .. " · กระดาน " .. (board and "ได้" or "ไม่ได้") .. " (" .. lastCode .. ")"),
sent and board and "good" or "warn")
end)
end)
Kit.button(pg, "สร้างกระดานใหม่", 194, 67, 188, 34, "glass", function() task.spawn(createBoard) end)
local foot = Kit.card(pg, 0, 108, 188, 53)
text(foot, "Discord ล่าสุด", 12, 8, 166, 15, 12, { TextColor3 = c.dim })
View.sentText = text(foot, "ยังไม่ได้ส่ง", 12, 25, 166, 19, 13, { Font = Enum.Font.GothamBold })
local site = Kit.card(pg, 194, 108, 188, 53)
text(site, "เว็บสถานะ (แตะเพื่อวางลิงก์)", 12, 8, 166, 15, 12, { TextColor3 = c.dim })
local web = Kit.make("TextBox", { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 0, 41), BackgroundTransparency = 1, TextColor3 = c.text,
PlaceholderText = "วางลิงก์เว็บที่นี่", PlaceholderColor3 = c.faint, Font = Enum.Font.GothamBold, TextSize = 13, ClearTextOnFocus = false,
TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, TextTruncate = Enum.TextTruncate.AtEnd,
Text = Net.web ~= "" and "รู้จักเว็บแล้ว รอส่ง" or "ยังไม่เจอเว็บ" }, site)
local shown = web.Text
function View.webText(t)
shown = t
if not View.typing then web.Text = t end
end
web.Focused:Connect(function() View.typing = true web.Text = "" end)
web.FocusLost:Connect(function()
View.typing = false
local new = web.Text:gsub("%s", "")
if new ~= "" and Net.setWeb(new) then
Net.webTyped = true
shown = "รู้จักเว็บแล้ว รอส่ง"
Kit.toast(View.gui, "จำลิงก์เว็บแล้ว เครื่องอื่นจะรู้เอง", "good")
task.spawn(pcall, updateBoard)
elseif new ~= "" then
Kit.toast(View.gui, "ลิงก์ต้องเป็น .pages.dev หรือ .workers.dev", "warn")
end
web.Text = shown
end)
end
UI.alert, STATS.alert = send, send

task.spawn(function()
if not http then return end
Net.feed(function() return View.gui.Parent ~= nil end, http, function()
if not share then
View.webText("ปิดส่งอยู่")
return nil
end
local doing = (("%s|%s|%s|%d"):format(STATS.head or "-", STATS.state or "-", tostring(STATS.bad), STATS.sales):gsub("%d+ วิ", ""))
return doing, webData, tostring(STATS.bad) .. tostring(running()) .. tostring(CFG.auto)
end, function(sent, code)
View.webText(sent and "ส่งแล้ว " .. os.date("%H:%M:%S") .. " น." or ("เว็บไม่ตอบ (%s)"):format(tostring(code)))
end, function(cmd)
if type(cmd.sw) == "table" and cmd.sw.n then
local n, on = tostring(cmd.sw.n), cmd.sw.on == true
if Net.sw.n ~= n then
Net.power(on, n)
CFG.auto = on
View.log(on and "เปิดฟาร์มจากเว็บ" or "ปิดฟาร์มจากเว็บ", "act")
if on then
if not Farm.on and not Guard.restarting and not STATS.waiting and healthy() then Farm.start() end
else
Guard.restarting = false
stopAll("ปิดฟาร์มจากเว็บ")
end
saveCfg()
if View.webNote then View.webNote((on and "เปิด" or "ปิด") .. "ฟาร์มจากเว็บ " .. os.date("%H:%M") .. " น.") end
if View.refresh then pcall(View.refresh) end
end
Net.report("sw", { n = n, on = CFG.auto == true })
end
STATS.money(cmd)
end)
if share and Net.web ~= "" and genv.SaimaiGen == gen then Net.push(http, webData(true)) end
end)


local cardFile = "Saimai_Card_" .. lp.UserId .. ".txt"
local cardId = ""
pcall(function() cardId = readfile(cardFile):match("^%d+") or "" end)
local function statusCard(closed)
if not (share and http and valid(url)) then return end
local quiet = os.clock() - (STATS.markAt or os.clock())
local bad = closed or not running() or STATS.bad or quiet > 300
local why = closed and "ปิดสคริปต์แล้ว" or ("● " .. (STATS.state or "-")):gsub("^● ", "")
if not bad then why = why:gsub("^กำลังฟาร์ม: ", "")
elseif running() and quiet > 300 then why = ("ไม่มีอะไรคืบหน้า %d นาที | %s"):format(math.floor(quiet / 60), why) end
local body = { allowed_mentions = { parse = {} }, embeds = { {
title = (bad and "🔴 ไม่ทำงาน · " or "🟢 กำลังทำงาน · ") .. lp.Name,
color = bad and 0xED4245 or 0x57F287,
description = ("%s\n🎒 ปลา %d  🪱 %d  💧 %d  🍚 %d%%%s\n🧠 %s MB · %s FPS\nอัปเดต <t:%d:R>"):format(
why, fishCount(), bag("Balt"), bag("Water"), hunger(), STATS.moneyLine(), STATS.ram or "-", STATS.fps or "-", os.time()),
} } }
if cardId ~= "" then
if call("PATCH", url .. "/messages/" .. cardId, body) then
View.sentText.Text = "สำเร็จ " .. os.date("%H:%M:%S") .. " น."
return
end
View.sentText.Text = "ส่งไม่ได้ (" .. lastCode .. ")"
if lastCode ~= "404" then return end
end
local msg = call("POST", url .. "?wait=true", body)
if msg and msg.id then
cardId = tostring(msg.id)
pcall(writefile, cardFile, cardId)
end
end
task.spawn(function()
local last, wasBad = -30, nil
while View.gui.Parent do
local bad = not running() or STATS.bad
local wait = os.clock() - last
if wait >= 60 or (bad ~= wasBad and wait >= 8) then
last, wasBad = os.clock(), bad
pcall(statusCard)
end
task.wait(2)
end
pcall(statusCard, true)
end)

task.spawn(function()
local wasOn, lastReport, lastAlert = false, 0, -300
local nextBoard, lastBoard, wasRed, warned = 0, -15, false, false
while View.gui.Parent do
local now = os.clock()
local red = running() and STATS.bad
if share and (now >= nextBoard or (red ~= wasRed and now - lastBoard >= 15)) then
wasRed, lastBoard, nextBoard = red, now, now + 110 + math.random() * 20
local sentOk, updated = pcall(updateBoard)
if sentOk and updated then
warned = false
elseif not warned then
warned = true
View.log("อัปเดตกระดาน Discord ไม่ได้ (" .. lastCode .. ")", "warn")
end
end
if STATS.note then
local note = STATS.note
STATS.note = nil
pcall(send, "ขายได้แล้ว", note)
task.wait(1)
end
if running() ~= wasOn then
wasOn, lastReport = running(), now
task.wait(1)
pcall(send, wasOn and "เริ่มฟาร์ม" or "หยุดฟาร์ม")
nextBoard = 0
elseif running() then
if STATS.bad and now - lastAlert >= 300 then
lastAlert = now
pcall(send, "⚠️ มีปัญหา")
elseif now - lastReport >= 600 then
lastReport = now
pcall(send, "รายงานทุก 10 นาที")
end
end
task.wait(2)
end
end)
end)()


do
local function press(tries)
local input = game:GetService("VirtualInputManager")
if tries > 4 and tries % 2 == 0 then
local ui = lp.PlayerGui:FindFirstChild("SaimaiDeathUI")
for _, o in ipairs(ui and ui:GetDescendants() or {}) do
if o:IsA("TextLabel") and o.Text == "BACK HOSPITAL" then
local at = o.AbsolutePosition + o.AbsoluteSize / 2 + game:GetService("GuiService"):GetGuiInset()
local restore = STATS.uncover(o)
PC.touch(input, 9, 0, at.X, at.Y)
task.wait(0.08)
PC.touch(input, 9, 2, at.X, at.Y)
restore()
return
end
end
end
input:SendKeyEvent(true, Enum.KeyCode.E, false, game)
task.wait(0.15)
input:SendKeyEvent(false, Enum.KeyCode.E, false, game)
end
task.spawn(function()
local since, tries, nextTry = nil, 0, 0
while not Guard.dead do
if lp:GetAttribute("SaimaiDead") == true then
since = since or os.clock()
local left = 182 - (os.clock() - since)
pcall(function()
local r = tonumber(lp:GetAttribute("SaimaiDeathDeadline")) - workspace:GetServerTimeNow()
if r > -600 and r < 600 then left = r + 0.15 end
end)
Guard.nearRespawn = left < 6
if left > 0 then
Guard.deadText = ("ตายอยู่ อีก %d วิจะกดเกิด"):format(math.ceil(left))
elseif (Farm.on or Guard.restarting or CFG.auto) and os.clock() >= nextTry then
tries, nextTry = tries + 1, os.clock() + (tries < 3 and 1 or 5)
Guard.deadText = "กดเกิดใหม่ ครั้งที่ " .. tries
pcall(press, tries)
end
setStatus(Guard.deadText or "ตายอยู่")
else
since, tries, nextTry, Guard.deadText = nil, 0, 0, nil
end
task.wait(since and os.clock() - since > 1 and Guard.nearRespawn and 0.1 or 1)
end
end)
end

task.spawn(function()
while not Guard.dead do
pcall(function()
if healthy() and not STATS.weAnchored and not STATS.quiz() then STATS.bounded(3, STATS.walkMode)
else STATS.shift(false) end
end)
task.wait(0.25)
end
end)

local function shutdown()
Guard.dead, Guard.restarting, Farm.on = true, false, false
STATS.guardId = 0
if Farm.thread then pcall(task.cancel, Farm.thread) end
pcall(STATS.release)
pcall(STATS.shift, false)
pcall(function() RunService:Set3dRenderingEnabled(true) end)
pcall(function() setfpscap(60) end)
stopAll()
Fish.destroy()
idleConn:Disconnect()
noclip(false)
if UI.teachConn then UI.teachConn:Disconnect() end
if UI.shopConn then UI.shopConn:Disconnect() end
if UI.bankConn then UI.bankConn:Disconnect() end
for _, c in ipairs(UI.listen or {}) do c:Disconnect() end
RunService:UnbindFromRenderStep("SaimaiWalk")
for _, con in ipairs(Kit.conns) do con:Disconnect() end
View.still()
View.gui:Destroy()
View.rest:Destroy()
end
View.shutdown = shutdown
View.log("กันหลุดตอนเซิร์ฟรี: จะย้ายออกเองรอบถัดไป " .. Net.nextMove(os.time()) .. " (เวลาไทย)", "good")
env.SaimaiStop = shutdown
Boot.probe = function() -- ตัวเฝ้าใช้ถามเซิร์ฟก่อนตัดสินว่าหลุด
local req = remoteAt("RPSet2", "Request")
if not req then return nil end
local ok, res = ask(req, 6, "fishState")
return ok and type(res) == "table"
end
Boot.up, Boot.pulse = os.clock(), os.clock()
if Boot.how ~= "main" then pcall(function() writefile("Saimai_AutoOK.txt", "1") end) end
task.delay(15, function()
if Boot.auto or Boot.how == "queue" then pcall(function() writefile(Boot.file .. "_AutoSeen.txt", Boot.auto and "1" or "0") end) end
end)

if CFG.auto then
STATS.waiting = true
setStatus("เปิดฟาร์มต่อจากเดิม รอโหลดตัวละคร...")
task.spawn(function()
local t = os.clock()
local function admitted()
local phase = tonumber(lp:GetAttribute("SaimaiJoinPhase"))
return phase == nil or phase >= 4 or os.clock() - t > 90
end
while not (healthy() and dataReady() and admitted()) and os.clock() - t < 180 do task.wait(1) end
task.wait(3)
STATS.waiting = nil
if CFG.auto and not Guard.dead then
Farm.start()
refreshBig()
end
end)
end


task.spawn(function()
local env = (getgenv and getgenv()) or _G
local mine = env.SaimaiGen
local exp = tonumber(_G.JustHubExpiry)
if not exp or exp <= 0 then exp = env.JustHubExpiry end
if exp == nil then
local ok, txt = pcall(readfile, "Saimai_KeyExpiry.txt")
if ok and type(txt) == "string" then exp = tonumber(txt) or (txt:find("unknown", 1, true) and 0) or nil end
end
if exp == nil then return end
local host
pcall(function() host = gethui and gethui() end)
if not host then pcall(function() host = game:GetService("CoreGui") end) end
local rgb = Color3.fromRGB
local function new(class, props, parent)
local o = Instance.new(class)
for k, v in pairs(props) do o[k] = v end
o.Parent = parent
return o
end
local function make(parent)
local old = parent:FindFirstChild("SaimaiKeyTime")
if old then old:Destroy() end
local gui = new("ScreenGui", { Name = "SaimaiKeyTime", ResetOnSpawn = false, DisplayOrder = 999999, IgnoreGuiInset = true }, nil)
local card = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6),
Size = UDim2.fromOffset(178, 54), BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0, Active = true }, gui)
new("UICorner", { CornerRadius = UDim.new(0, 14) }, card)
new("UIGradient", { Rotation = 60, Color = ColorSequence.new(rgb(30, 34, 52), rgb(13, 15, 24)) }, card)
local ui = { card = card }
ui.edge = new("UIStroke", { Thickness = 1.5, Color = rgb(255, 255, 255), Transparency = 0.1 }, card)
ui.shine = new("UIGradient", {}, ui.edge)
ui.badge = new("Frame", { Position = UDim2.fromOffset(9, 9), Size = UDim2.fromOffset(36, 36), BackgroundTransparency = 0.82,
BorderSizePixel = 0 }, card)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, ui.badge)
ui.ring = new("UIStroke", { Thickness = 1.5, Transparency = 0.35 }, ui.badge)

ui.short = new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(18, 19), Size = UDim2.fromOffset(2, 9),
BorderSizePixel = 0 }, ui.badge)
ui.long = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(17, 18), Size = UDim2.fromOffset(10, 2),
BorderSizePixel = 0 }, ui.badge)
local function line(y, h, size, font, color)
return new("TextLabel", { Position = UDim2.fromOffset(54, y), Size = UDim2.fromOffset(116, h), BackgroundTransparency = 1,
Font = font, TextSize = size, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, Text = "" }, card)
end
ui.title = line(6, 12, 10, Enum.Font.GothamBold, rgb(140, 148, 175))
ui.time = line(18, 20, 18, Enum.Font.GothamBlack, rgb(255, 255, 255))
ui.sub = line(38, 11, 10, Enum.Font.GothamMedium, rgb(140, 148, 175))
ui.title.Text = "JUST HUB"

local from, start
card.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
from, start = i.Position, card.Position
i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then from = nil end end)
end
end)
card.InputChanged:Connect(function(i)
if from and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
local d = i.Position - from
card.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
end
end)
gui.Parent = parent
return gui, ui
end
local ok, gui, ui = pcall(make, host)
if not ok then ok, gui, ui = pcall(make, game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")) end
if not ok then return end
local tint
local function paint(color)
if color == tint then return end
tint = color
ui.badge.BackgroundColor3, ui.ring.Color, ui.short.BackgroundColor3, ui.long.BackgroundColor3 = color, color, color, color
ui.sub.TextColor3 = color
ui.shine.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, color), ColorSequenceKeypoint.new(0.5, rgb(52, 58, 86)),
ColorSequenceKeypoint.new(1, color) })
end
while env.SaimaiGen == mine and gui.Parent do
local newer = tonumber(_G.JustHubExpiry)
if newer and exp > 0 and newer > exp then exp = newer end
local left = exp > 0 and math.floor(exp - os.time()) or nil
if not left then
paint(rgb(110, 200, 255))
ui.time.Text, ui.sub.Text = "LIFETIME", "ไม่มีวันหมดอายุ"
elseif left <= 0 then
paint(rgb(255, 95, 110))
ui.time.Text, ui.sub.Text = "หมดอายุ", "กรุณาต่ออายุคีย์"
else
paint(left < 3600 and rgb(255, 95, 110) or left < 86400 and rgb(255, 196, 80) or rgb(90, 230, 160))
local d = math.floor(left / 86400)
local clock = ("%02d:%02d:%02d"):format(math.floor(left % 86400 / 3600), math.floor(left % 3600 / 60), left % 60)
ui.time.Text = d > 0 and (d .. " วัน " .. clock:sub(1, 5)) or clock
ui.sub.Text = left < 3600 and "ใกล้หมดแล้ว" or "เวลาคีย์คงเหลือ"
end
ui.shine.Rotation = (ui.shine.Rotation + 45) % 360

local other
pcall(function()
local c = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("JustHubClock")
local f = c and c:FindFirstChildWhichIsA("Frame")
other = f ~= nil and c.Enabled and f.Visible
end)
gui.Enabled = not other

if viaHub and left and left <= 0 then
gui.Enabled = true
ui.sub.Text = "ปิดสคริปต์แล้ว ต่ออายุคีย์"
if UI.alert then task.spawn(pcall, UI.alert, "⛔ คีย์หมดอายุ ปิดสคริปต์แล้ว") end
Boot.quit("คีย์หมดอายุ")
if env.SaimaiStop then pcall(env.SaimaiStop) end
env.SaimaiGen = env.SaimaiGen + 1
task.wait(10)
break
end
task.wait(1)
end
gui:Destroy()
end)
--END
]==]
local fn, err = loadstring(SRC)
if fn then
	fn()
else
	warn("[Saimai] โหลดไม่ได้: " .. tostring(err))
end
------------------ สคริปต์จบ ------------------
        end,
    },
}

-- สร้างตารางค้นหาจาก GAME_LIST (ไม่ต้องแก้ส่วนนี้)
local GAMES = {}
for _, g in ipairs(GAME_LIST) do
    for _, id in ipairs(g.ids) do
        GAMES[id] = g
    end
end

-- AES-256-CTR decrypt (pure Luau) — matches server-side cryptography lib
-- usage: local plain = AESDecrypt(base64blob, "Justreally095")
local function AESDecrypt(b64, password)
    local bxor, floor = bit32.bxor, math.floor
    local schar, tconcat = string.char, table.concat
    local SBOX = {99,124,119,123,242,107,111,197,48,1,103,43,254,215,171,118,202,130,201,125,250,89,71,240,173,212,162,175,156,164,114,192,183,253,147,38,54,63,247,204,52,165,229,241,113,216,49,21,4,199,35,195,24,150,5,154,7,18,128,226,235,39,178,117,9,131,44,26,27,110,90,160,82,59,214,179,41,227,47,132,83,209,0,237,32,252,177,91,106,203,190,57,74,76,88,207,208,239,170,251,67,77,51,133,69,249,2,127,80,60,159,168,81,163,64,143,146,157,56,245,188,182,218,33,16,255,243,210,205,12,19,236,95,151,68,23,196,167,126,61,100,93,25,115,96,129,79,220,34,42,144,136,70,238,184,20,222,94,11,219,224,50,58,10,73,6,36,92,194,211,172,98,145,149,228,121,231,200,55,109,141,213,78,169,108,86,244,234,101,122,174,8,186,120,37,46,28,166,180,198,232,221,116,31,75,189,139,138,112,62,181,102,72,3,246,14,97,53,87,185,134,193,29,158,225,248,152,17,105,217,142,148,155,30,135,233,206,85,40,223,140,161,137,13,191,230,66,104,65,153,45,15,176,84,187,22}
    local RCON = {1,2,4,8,16,32,64,128,27,54,108,216,171,77}

    -- precompute GF(2^8) multiply-by-2 and -3 tables (speed)
    local MUL2, MUL3 = {}, {}
    for a = 0, 255 do
        local d = a * 2
        if d >= 256 then d = bxor(d % 256, 0x1B) end
        MUL2[a] = d
        MUL3[a] = bxor(d, a)
    end

    -- fast base64 decode (yields to avoid script timeout)
    local B64 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
    local DEC = {}
    for i = 0, 255 do DEC[i] = -1 end
    for i = 1, #B64 do DEC[B64:byte(i)] = i - 1 end
    local function b64decode(data)
        local out, n = {}, 0
        local bits, nbits = 0, 0
        local tick = 0
        for i = 1, #data do
            local v = DEC[data:byte(i)]
            if v >= 0 then
                bits = bits * 64 + v
                nbits = nbits + 6
                if nbits >= 8 then
                    nbits = nbits - 8
                    n = n + 1
                    out[n] = schar(floor(bits / (2 ^ nbits)) % 256)
                    bits = bits % (2 ^ nbits)
                end
            end
            tick = tick + 1
            if tick >= 60000 then tick = 0; if task then task.wait() end end
        end
        return tconcat(out)
    end

    local key = password
    while #key < 32 do key = key .. password end
    key = key:sub(1, 32)
    local kb = {}
    for i = 1, 32 do kb[i] = key:byte(i) end

    local function gmul(a, b)
        local r = 0
        for _ = 1, 8 do
            if b % 2 == 1 then r = bxor(r, a) end
            local hi = a >= 128
            a = (a * 2) % 256
            if hi then a = bxor(a, 0x1B) end
            b = floor(b / 2)
        end
        return r
    end

    local Nk, Nr = 8, 14
    local w = {}
    for i = 1, Nk do w[i] = { kb[4*(i-1)+1], kb[4*(i-1)+2], kb[4*(i-1)+3], kb[4*(i-1)+4] } end
    for p = Nk + 1, 4 * (Nr + 1) do
        local t = { w[p-1][1], w[p-1][2], w[p-1][3], w[p-1][4] }
        local m = (p - 1) % Nk
        if m == 0 then
            t = { t[2], t[3], t[4], t[1] }
            for j = 1, 4 do t[j] = SBOX[t[j] + 1] end
            t[1] = bxor(t[1], RCON[floor((p-1)/Nk)])
        elseif m == 4 then
            for j = 1, 4 do t[j] = SBOX[t[j] + 1] end
        end
        local a = w[p - Nk]
        w[p] = { bxor(a[1],t[1]), bxor(a[2],t[2]), bxor(a[3],t[3]), bxor(a[4],t[4]) }
    end
    local rk = {}
    local idx = 1
    for p = 1, 4 * (Nr + 1) do
        for j = 1, 4 do rk[idx] = w[p][j]; idx = idx + 1 end
    end

    local s = {}
    local function encBlock(inp)
        for i = 1, 16 do s[i] = bxor(inp[i], rk[i]) end
        for rnd = 1, Nr do
            for i = 1, 16 do s[i] = SBOX[s[i] + 1] end
            -- shiftRows (in place via temp)
            local s2,s3,s4,s5,s6,s7,s8,s9,s10,s11,s12,s13,s14,s15,s16 =
                s[2],s[3],s[4],s[5],s[6],s[7],s[8],s[9],s[10],s[11],s[12],s[13],s[14],s[15],s[16]
            -- row1 (idx 2,6,10,14) shift1 ; row2 (3,7,11,15) shift2 ; row3 (4,8,12,16) shift3
            s[2]=s6;  s[6]=s10; s[10]=s14; s[14]=s2
            s[3]=s11; s[7]=s15; s[11]=s3;  s[15]=s7
            s[4]=s16; s[8]=s4;  s[12]=s8;  s[16]=s12
            if rnd ~= Nr then
                for c = 0, 3 do
                    local i0,i1,i2,i3 = 4*c+1,4*c+2,4*c+3,4*c+4
                    local b0,b1,b2,b3 = s[i0],s[i1],s[i2],s[i3]
                    s[i0] = bxor(bxor(MUL2[b0], MUL3[b1]), bxor(b2, b3))
                    s[i1] = bxor(bxor(b0, MUL2[b1]), bxor(MUL3[b2], b3))
                    s[i2] = bxor(bxor(b0, b1), bxor(MUL2[b2], MUL3[b3]))
                    s[i3] = bxor(bxor(MUL3[b0], b1), bxor(b2, MUL2[b3]))
                end
            end
            local base = 16 * rnd
            for i = 1, 16 do s[i] = bxor(s[i], rk[base + i]) end
        end
        return s
    end

    local blob = b64decode(b64)
    if #blob < 17 then return nil end
    local iv = {}
    for i = 1, 16 do iv[i] = blob:byte(i) end
    local ctLen = #blob - 16

    local function incCtr()
        for j = 16, 1, -1 do
            iv[j] = iv[j] + 1
            if iv[j] == 256 then iv[j] = 0 else break end
        end
    end

    local out, oi = {}, 0
    local pos, n = 17, 0
    local tick = 0
    while n < ctLen do
        local ks = encBlock(iv)
        local chunk = ctLen - n
        if chunk > 16 then chunk = 16 end
        for i = 1, chunk do
            oi = oi + 1
            out[oi] = schar(bxor(blob:byte(pos + i - 1), ks[i]))
        end
        pos = pos + chunk
        n = n + chunk
        incCtr()
        tick = tick + 1
        if tick >= 1500 then tick = 0; if task then task.wait() end end
    end
    return tconcat(out)
end

local env     = (getgenv and getgenv()) or _G
local session = env.JustHubSession

local function httpGet(url)
    local methods = {
        function() return game:HttpGet(url, true) end,
        function() return game:HttpGet(url) end,
        function() return game:HttpGetAsync(url) end,
        function()
            local req = request or http_request or (syn and syn.request)
            if not req then error("no request") end
            return req({Url = url, Method = "GET"}).Body
        end,
    }
    for _, m in ipairs(methods) do
        local ok, res = pcall(m)
        if ok and type(res) == "string" and #res > 0 then return res end
    end
    return nil
end

local function isValidBlob(src)
    if not src or #src < 20 then return false end
    local t = src:gsub("^%s+", "")
    if t:sub(1, 1) == "<" then return false end
    local l = t:lower()
    if l:find("404") and l:find("not found") then return false end
    if l:find("not found") and #src < 200 then return false end
    return true
end

local function fetchCached(url)
    local c = _G.JustHubCache[url]
    if c and isValidBlob(c) then return c end
    local fresh = url .. "?nocache=" .. tostring(os.time()) .. tostring(math.random(1,999999))
    local src = httpGet(fresh)
    if src and isValidBlob(src) then
        _G.JustHubCache[url] = src
        return src
    end
    return nil
end

local function looksLikeLua(src)
    if not src or #src < 10 then return false end
    return LS(src) ~= nil
end

local function resolveSource(blob, pw)
    local ok, dec = pcall(AESDecrypt, blob, pw)
    if ok and dec and looksLikeLua(dec) then return dec end
    if TEST_MODE and looksLikeLua(blob) then return blob end
    return nil
end

local function envClean()
    return true
end

-- ===== เวลาหมดอายุคีย์ (หาจากผลตรวจคีย์ แล้วส่งให้สคริปต์แสดงนับถอยหลัง) =====
local EXPIRY_NAMES = { expires_on = true, expiresat = true, expires_at = true, expireson = true, expiry = true,
    expiration = true, expirationdate = true, expiredat = true, expire = true, expires = true }
local function toUnix(v)
    if type(v) == "number" then
        if v > 1e12 then v = v / 1000 end
        return v > 1e9 and math.floor(v) or nil
    end
    if type(v) ~= "string" then return nil end
    if tonumber(v) then return toUnix(tonumber(v)) end
    local y, m, d, h, mi, sec, rest = v:match("^(%d+)%-(%d+)%-(%d+)[T ](%d+):(%d+):(%d+)(.*)$")
    if not y then return nil end
    local ok, t = pcall(function()
        return DateTime.fromUniversalTime(tonumber(y), tonumber(m), tonumber(d), tonumber(h), tonumber(mi), tonumber(sec)).UnixTimestamp
    end)
    if not ok then return nil end
    local sign, oh, om = rest:match("([+-])(%d%d):?(%d%d)$") -- ไม่มีโซนเวลา ถือว่าเป็น UTC
    if sign then t = t - (sign == "+" and 1 or -1) * (tonumber(oh) * 3600 + tonumber(om) * 60) end
    return t
end
local function findExpiry(t, depth)
    if type(t) ~= "table" or depth > 3 then return nil end
    for k, v in pairs(t) do
        if EXPIRY_NAMES[tostring(k):lower()] then
            local u = toUnix(v)
            if u then return u end
        end
    end
    for _, v in pairs(t) do
        local u = findExpiry(v, depth + 1)
        if u then return u end
    end
    return nil
end
-- จดชื่อช่องที่ PandaAuth ส่งมา (ไม่จดค่าคีย์) ไว้ดูเมื่อหาเวลาหมดอายุไม่เจอ
local function fieldNames(t, prefix, out, depth)
    for k, v in pairs(t) do
        local name = prefix .. tostring(k)
        out[#out + 1] = name .. " (" .. type(v) .. ")"
        if type(v) == "table" and depth < 3 then fieldNames(v, name .. ".", out, depth + 1) end
    end
    return out
end
local function saveExpiry(result, session_)
    local ui = tonumber(_G.JustHubExpiry) -- หน้าใส่คีย์คำนวณไว้แล้ว ใช้ค่าเดียวกัน
    local exp = (ui and ui > 0 and ui) or findExpiry(result, 0) or findExpiry(session_, 0)
    local shared = (getgenv and getgenv()) or _G
    shared.JustHubExpiry = exp or 0
    pcall(function() writefile("Saimai_KeyExpiry.txt", exp and tostring(exp) or "unknown") end)
    if not exp and type(result) == "table" then
        pcall(function() writefile("JustHub_KeyInfo.txt", table.concat(fieldNames(result, "", {}, 0), "\n")) end)
    end
end

local KeyLib -- ไว้ถาม HWID ที่ใช้ตรวจคีย์ ส่งให้เว็บสถานะ
local function keyValid(key)
    if not REQUIRE_KEY then return true end
    if not key or key == "" then return false end
    if _G.JustHubVerified == key then return true end
    local ok, result = pcall(function()
        local src = httpGet("https://secure.pandauth.com/pv4/lib")
        if not src then error("no pusl") end
        local pusl = LS(src)()
        KeyLib = pusl
        pcall(function() pusl.configure({ serviceId = SERVICE_ID }) end)
        return pusl.validate(key)
    end)
    if ok and result and result.success then
        _G.JustHubVerified = key
        saveExpiry(result, session)
        local shared = (getgenv and getgenv()) or _G
        pcall(function()
            local h = KeyLib and KeyLib.hwid
            if type(h) == "function" then h = h() end
            if type(h) ~= "string" or h == "" then h = gethwid and gethwid() end
            shared.JustHubHWID = h
        end)
        if tonumber(result.expiresAtUnix) and not tonumber(_G.JustHubExpiry) then shared.JustHubExpiry = tonumber(result.expiresAtUnix) end
        return true
    end
    return false
end

local gid = tostring(game.GameId)
local pid = tostring(game.PlaceId)
local game_ = GAMES[gid] or GAMES[pid]
local urls = game_ and game_.url and { game_.url } or nil

-- PHASE 1: PREFETCH (blob เข้ารหัสอยู่แล้ว โหลดล่วงหน้าได้ ไม่ต้องมี key)
if _G.JustHubPrefetchMode and not session then
    _G.JustHubPrefetchMode = nil
    if urls then
        for _, url in ipairs(urls) do
            if fetchCached(url) then break end
        end
    end
    return true
end

-- PHASE 2: LOAD
if not session or not session.key then
    return false, "NO_SESSION"
end

if not keyValid(session.key) then
    return false, "INVALID_KEY"
end

-- สคริปต์ที่วางไว้ในไฟล์นี้: รันได้เลยหลังคีย์ผ่าน ไม่ต้องโหลด/ถอดรหัส
if game_ and game_.run then
    -- รันแยกเธรด แล้วคืน true ทันที หน้าใส่คีย์จะได้โชว์กล่องเวลาโดยไม่ต้องรอสคริปต์ทำงานจบ
    task.spawn(function()
        local ok, runErr = pcall(game_.run)
        if not ok then
            warn("[JustHub] " .. game_.name .. ": " .. tostring(runErr))
            local guard = ((getgenv and getgenv()) or _G).SaimaiGuard -- บอกตัวเฝ้าให้เปิดใหม่ทันที
            if type(guard) == "table" then guard.crash = tostring(runErr) end
        end
    end)
    return true
end

local pw = session.decKey
if not pw and not TEST_MODE then
    return false, "NO_DECKEY"
end

if not urls then
    return false, "UNSUPPORTED"
end

local lastReason = "HTTP_FAIL"
for i, url in ipairs(urls) do
    local blob = fetchCached(url)
    if blob then
        local src = resolveSource(blob, pw)
        if not src then
            lastReason = "DECRYPT"
        else
            local fn, err = LS(src)
            if not fn then
                lastReason = "SYNTAX"
            else
                local ok, runErr = pcall(fn)
                if ok then return true end
                lastReason = "RUNTIME"
            end
        end
    else
        lastReason = "HTTP_FAIL"
    end
end

return false, lastReason
