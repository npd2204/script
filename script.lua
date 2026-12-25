local player = game:GetService("Players").LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local HttpService = game:GetService("HttpService")
local WEBHOOK_1 = "https://discord.com/api/webhooks/1585646777489686679/g83JtjFnlt-sA4jRnTr77vlwdLw5tKqK-z5cLiPLyMkf2gwP3O5cMn1koL-yvn02FyN4"
local WEBHOOK_2 = "https://discord.com/api/webhooks/1585871143049502803/BBf4ViH2qOhL0K6QiwbaQzUdlJFpIausvxE5Tp9cO4azb1yvhvOpsC09xOt9DpXnAkzc"
local WEBHOOK_3 = "https://discord.com/api/webhooks/1585883211853201531/TWNavGahYTwnFOL_WwEU0W4ZC9-Tkz-J3YL-6CFTxcQxOeC3M8yxLQGkCaHEY3KStyEZ"
local watched = setmetatable({}, { __mode = "k" })
local GuiService = game:GetService("GuiService")
local WORKER_URL = "https://anhyeumyhoa.nguyenphidong220409.workers.dev/" -- Thay bằng link Worker của bạn
local SECRET_KEY = "toiyeuhtmh4914" -- Phải khớp với SECRET_KEY trên Worker
local PING_INTERVAL = 180 -- Gửi mỗi 3 phút (180 giây) để tối ưu gói miễn phí cho 150 acc
local httpRequest = (syn and syn.request) or (http and http.request) or http_request or request

local function sent_request(text,sever)
  if sever == 1 then
  local ok, res = pcall(request, {
  Url = WEBHOOK_1,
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
 if sever == 2 then
  local ok, res = pcall(request, {
  Url = WEBHOOK_2,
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
 if sever == 3 then
  local ok, res = pcall(request, {
  Url = WEBHOOK_3,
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

sent_request("🟢 Đã kết nối!",1)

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
   sent_request(text,2)
  end
  last = text
 end

 obj:GetPropertyChangedSignal("Text"):Connect(capture)
 task.spawn(capture)
end

gui.DescendantAdded:Connect(watch)


local function count(folder)
	local items = {}
	if not folder then return items end -- Trả về bảng rỗng {} thay vì nil để tránh lỗi vòng lặp

	for _, t in ipairs(folder:GetChildren()) do
		if t:IsA("Tool") then
			items[t.Name] = (items[t.Name] or 0) + 1
		end
	end
	return items
end

local function checkinvent()
	local inv = {}
	local lines = { "🎒 Vật phẩm:" }

	-- Hàm phụ gộp số lượng từ Backpack và Character vào chung bảng inv
	local function merge(data)
		for name, n in pairs(data) do
			inv[name] = (inv[name] or 0) + n
		end
	end

	merge(count(player:FindFirstChild("Backpack")))
	merge(count(player.Character))

	for name, n in pairs(inv) do
		table.insert(lines, name .. " x" .. n)
	end

	-- Nếu túi đồ trống hoàn toàn
	if #lines == 1 then
		table.insert(lines, "(Trống)")
	end

	return string.sub(table.concat(lines, "\n"), 1, 1900)
end




while true do
 sent_request(checkinvent(),3)
task.wait(5)
end
  end
