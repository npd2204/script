local player = game:GetService("Players").LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local HttpService = game:GetService("HttpService")
local WEBHOOK = "https://discord.com/api/webhooks/1585646777489686679/g83JtjFnlt-sA4jRnTr77vlwdLw5tKqK-z5cLiPLyMkf2gwP3O5cMn1koL-yvn02FyN4"
local watched = setmetatable({}, { __mode = "k" })
local GuiService = game:GetService("GuiService")
local WORKER_URL = "https://anhyeumyhoa.nguyenphidong220409.workers.dev/" -- Thay bằng link Worker của bạn
local SECRET_KEY = "toiyeuhtmh4914" -- Phải khớp với SECRET_KEY trên Worker
local PING_INTERVAL = 180 -- Gửi mỗi 3 phút (180 giây) để tối ưu gói miễn phí cho 150 acc
local httpRequest = (syn and syn.request) or (http and http.request) or http_request or request

local function sent_request(text)
 local ok, res = pcall(request, {
  Url = WEBHOOK,
  Method = "POST",
  Headers = { ["Content-Type"] = "application/json" },
  Body = HttpService:JSONEncode({ 
    username=player.Name,
    content = text})
 })
 if not ok or res.StatusCode ~= 204 then
  warn("Gửi lỗi:", ok and res.StatusCode or res)
end
end

local function sendPost(endpoint)
	if not httpRequest then return end
	local payload = HttpService:JSONEncode({
		username = player.Name
	})

	pcall(function()
		httpRequest({
			Url = WORKER_URL .. endpoint,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
				["Authorization"] = SECRET_KEY
			},
			Body = payload
		})
	end)
end

-- 1. Gửi nhịp sống định kỳ mỗi 3 phút
task.spawn(function()
	while true do
		sendPost("/ping")
		task.wait(PING_INTERVAL)
	end
end)

-- 2. Gửi báo lỗi ngay lập tức nếu hiện bảng Disconnected (AFK / Kick)
GuiService.ErrorMessageChanged:Connect(function()
	if GuiService:GetErrorMessage() ~= "" then
		sendPost("/fail")
	end
end)

sent_request("connected")

GuiService.ErrorMessageChanged:Connect(onDisconnectedPrompt)

local function watch(obj)
 if watched[obj] or not obj:IsA("TextLabel") then return end
 if not string.find(obj:GetFullName(), "PlayerGui.Announcement.Banner.Row.Text", 1, true) then return end
 watched[obj] = true

 local last = ""
 local function capture()
  task.wait(0.3)
  local text = obj.ContentText -- chữ đã bỏ thẻ màu
  if text ~= "" and text ~= last then
   sent_request(text)
  end
  last = text
 end

 obj:GetPropertyChangedSignal("Text"):Connect(capture)
 task.spawn(capture)
end

gui.DescendantAdded:Connect(watch)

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
 sent_request(getinfo())
end