-- OLD LIGHTING 2023 V11 (DEEPER SHADOWS + SUBTLE INDOOR GAP)
-- DELTA EXECUTOR

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

-- 0. BERSIHKAN LOOP LAMA JIKA ADA
local env = (typeof(getgenv) == "function" and getgenv()) or _G
if env.Old2023Heartbeat then
    env.Old2023Heartbeat:Disconnect()
    env.Old2023Heartbeat = nil
end
if env.Old2023ModifiedParts then
    for part, data in pairs(env.Old2023ModifiedParts) do
        if part and part.Parent then
            part.CastShadow = data.orig
        end
    end
    table.clear(env.Old2023ModifiedParts)
end

-- 1. HAPUS EFEK LAMA
for _, v in ipairs(Lighting:GetChildren()) do
    if v.Name == "Old2023Color"
    or v.Name == "Old2023Bloom"
    or v.Name == "Old2023SunRays" then
        v:Destroy()
    end
end

local oldShadow = Workspace:FindFirstChild("Old2023IndoorShadow")
if oldShadow then
    oldShadow:Destroy()
end

-- 2. SET TECHNOLOGY KE FUTURE
if typeof(sethiddenproperty) == "function" then
    pcall(function()
        sethiddenproperty(Lighting, "Technology", Enum.Technology.Future)
    end)
else
    pcall(function()
        Lighting.Technology = Enum.Technology.Future
    end)
end

-- 3. SETTING LIGHTING 2023 (SHADOW LEBIH PEKAT & TEGAS)
Lighting.GlobalShadows = true
Lighting.Brightness = 1.05
Lighting.ClockTime = 14
Lighting.ExposureCompensation = -0.08

Lighting.Ambient = Color3.fromRGB(48, 50, 56)
Lighting.OutdoorAmbient = Color3.fromRGB(85, 90, 100)

Lighting.EnvironmentDiffuseScale = 0.4
Lighting.EnvironmentSpecularScale = 0.5
Lighting.ShadowSoftness = 0.15

-- 4. COLOR CORRECTION
local color = Instance.new("ColorCorrectionEffect")
color.Name = "Old2023Color"
color.Brightness = -0.02
color.Contrast = 0.15
color.Saturation = 0.05
color.Parent = Lighting

-- 5. BLOOM
local bloom = Instance.new("BloomEffect")
bloom.Name = "Old2023Bloom"
bloom.Intensity = 0.65
bloom.Size = 24
bloom.Threshold = 1.2
bloom.Parent = Lighting

-- 6. SUNRAYS HALUS
local sunRays = Instance.new("SunRaysEffect")
sunRays.Name = "Old2023SunRays"
sunRays.Intensity = 0.04
sunRays.Spread = 0.6
sunRays.Parent = Lighting

-- 7. CEK PART KARAKTER
local function isCharacterPart(obj)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character and obj:IsDescendantOf(plr.Character) then
            return true
        end
    end
    return false
end

-- 8. DETEKSI ATAP DATAR, ATAP MIRING, & PLAFON YANG DIPUTAR
local function isRoofOrCeiling(part)
    local size = part.Size
    local minSize = math.min(size.X, size.Y, size.Z)
    local maxSize = math.max(size.X, size.Y, size.Z)

    if maxSize < 6 then
        return false
    end

    local cf = part.CFrame
    local thinAxisY = 0
    if size.Y == minSize then
        thinAxisY = math.abs(cf.UpVector.Y)
    elseif size.X == minSize then
        thinAxisY = math.abs(cf.RightVector.Y)
    else
        thinAxisY = math.abs(cf.LookVector.Y)
    end

    return thinAxisY > 0.45
end

local function processObject(obj)
    if obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
        pcall(function()
            obj.Shadows = true
        end)
    elseif obj:IsA("BasePart") and not isCharacterPart(obj) then
        if isRoofOrCeiling(obj) then
            obj.CastShadow = false
        end
    end
end

for _, obj in ipairs(Workspace:GetDescendants()) do
    processObject(obj)
end
Workspace.DescendantAdded:Connect(processObject)

-- 9. PASTIKAN KARAKTER SELALU CAST SHADOW
local function setupCharacter(char)
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.CastShadow = true
        end
    end

    char.DescendantAdded:Connect(function(obj)
        if obj:IsA("BasePart") then
            obj.CastShadow = true
        end
    end)
end

if player.Character then
    setupCharacter(player.Character)
end
player.CharacterAdded:Connect(setupCharacter)

print("OLD LIGHTING 2023 V11 (DEEPER SHADOWS) ACTIVATED")
