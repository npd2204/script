local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

Lighting.GlobalShadows = false
Lighting.ShadowSoftness = 0

local function optimize(obj)
	if obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("ParticleEmitter") then
		obj:Destroy()
	elseif obj:IsA("BasePart") then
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
