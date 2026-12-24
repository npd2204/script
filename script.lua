local player = game:GetService("Players").LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local HttpService = game:GetService("HttpService")
local WEBHOOK = "https://discord.com/api/webhooks/1585646777489686679/g83JtjFnlt-sA4jRnTr77vlwdLw5tKqK-z5cLiPLyMkf2gwP3O5cMn1koL-yvn02FyN4"
local queue = {}
local watched = setmetatable({}, { __mode = "k" })

local function watch(obj)
 if watched[obj] or not obj:IsA("TextLabel") then return end
 if not string.find(obj:GetFullName(), "PlayerGui.Announcement.Banner.Row.Text", 1, true) then return end
 watched[obj] = true

 local last = ""
 local function capture()
  task.wait(0.1)
  local text = obj.ContentText -- chữ đã bỏ thẻ màu
  if text ~= "" and text ~= last then
   table.insert(queue, text)
  end
  last = text
 end

 obj:GetPropertyChangedSignal("Text"):Connect(capture)
 task.spawn(capture)
end

gui.DescendantAdded:Connect(watch)
for _, obj in ipairs(gui:GetDescendants()) do watch(obj) end

while task.wait(2) do
 if queue[1] then
  local ok, res = pcall(request, {
   Url = WEBHOOK,
   Method = "POST",
   Headers = { ["Content-Type"] = "application/json" },
   Body = HttpService:JSONEncode({ content = string.sub(queue[1], 1, 1900) })
  })
  if ok and res.StatusCode == 204 then
   table.remove(queue, 1)
  else
   warn("Gửi lỗi:", ok and res.StatusCode or res)
   task.wait(10)
  end
 end
end

local function getinfo()
 local lines = { "👤 " .. player.Name, "💰 Tiền:" }

 local stats = player:FindFirstChild("leaderstats")
 for _, v in ipairs(stats and stats:GetChildren() or {}) do
  if v:IsA("ValueBase") then
   table.insert(lines, v.Name .. ": " .. tostring(v.Value))
  end
 end

 local items = {}
 local function count(folder)
  if not folder then return end
  for _, t in ipairs(folder:GetChildren()) do
   if t:IsA("Tool") then
    items[t.Name] = (items[t.Name] or 0) + 1
   end
  end
 end
 count(player:FindFirstChild("Backpack"))
 count(player.Character)

 table.insert(lines, "🎒 Vật phẩm:")
 for name, n in pairs(items) do
  table.insert(lines, name .. " x" .. n)
 end

 return string.sub(table.concat(lines, "\n"), 1, 1900)
end

while false do
 local ok, res = pcall(request, {
  Url = WEBHOOK,
  Method = "POST",
  Headers = { ["Content-Type"] = "application/json" },
  Body = HttpService:JSONEncode({ content = getinfo() })
 })
 if not ok or res.StatusCode ~= 204 then
  warn("Gửi lỗi:", ok and res.StatusCode or res)
  task.wait(30)
 end
 task.wait(10)
end

local ok, res = pcall(request, {
  Url = WEBHOOK,
  Method = "POST",
  Headers = { ["Content-Type"] = "application/json" },
  Body = HttpService:JSONEncode({ content = "connet ok" })
 })
 if not ok or res.StatusCode ~= 204 then
  warn("Gửi lỗi:", ok and res.StatusCode or res)
end