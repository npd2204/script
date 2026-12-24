local player = game:GetService("Players").LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local HttpService = game:GetService("HttpService")
local WEBHOOK = "https://discord.com/api/webhooks/1585646777489686679/g83JtjFnlt-sA4jRnTr77vlwdLw5tKqK-z5cLiPLyMkf2gwP3O5cMn1koL-yvn02FyN4"

local last = setmetatable({}, { __mode = "k" }) -- tránh in trùng
local KEYWORD = "" -- ví dụ "nhận được"; để trống là bắt tất cả

local function report(label)
 local ok, res = pcall(request, {
  Url = WEBHOOK,
  Method = "POST",
  Headers = { ["Content-Type"] = "application/json" },
  Body = HttpService:JSONEncode({ content = label.Text })})
  if not ok or res.StatusCode ~= 204 then
  warn("Gửi lỗi:", ok and res.StatusCode or res)
  end
end

local function watch(obj)
 if not obj:IsA("TextLabel") then return end
 -- Cách 2: theo dõi đổi chữ
 obj:GetPropertyChangedSignal("Text"):Connect(function()
  report(obj)
 end)
end

-- Label đã có sẵn
for _, obj in ipairs(gui:GetDescendants()) do
 watch(obj)
end

-- Cách 1: label mới được tạo
gui.DescendantAdded:Connect(function(obj)
 if obj:IsA("TextLabel") then
  watch(obj)
  task.delay(0.1, report, obj)
 end
end)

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