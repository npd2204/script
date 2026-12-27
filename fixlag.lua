local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UserSettings = UserSettings():GetService("UserGameSettings")

-- 1. Ép chất lượng đồ họa xuống mức thấp nhất (giảm độ phân giải render nội bộ)
pcall(function()
	settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	UserSettings.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
end)

-- 2. Tắt hiệu ứng ánh sáng & bóng đổ nặng
Lighting.GlobalShadows = false
Lighting.ShadowSoftness = 0
Lighting.FogEnd = 9e9

for _, v in ipairs(Lighting:GetChildren()) do
	if v:IsA("PostEffect") or v:IsA("Atmosphere") then
		v.Enabled = false
	end
end

-- 3. Đơn giản hóa vật thể & xóa texture
local function optimize(obj)
	if obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
		obj:Destroy()
	elseif obj:IsA("BasePart") then
		obj.Material = Enum.Material.SmoothPlastic
		obj.CastShadow = false
	elseif obj:IsA("MeshPart") then
		obj.TextureID = ""
		obj.Material = Enum.Material.SmoothPlastic
		obj.CastShadow = false
	end
end

for _, obj in ipairs(Workspace:GetDescendants()) do
	optimize(obj)
end

Workspace.DescendantAdded:Connect(function(obj)
	task.defer(optimize, obj)
end)
