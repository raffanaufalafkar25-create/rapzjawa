-- rapz potato graphic v2 — flat color + no particle + mobile compact
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

if _G.RapzPotato then pcall(function() _G.RapzPotato:Destroy() end) end

local sg = Instance.new("ScreenGui")
sg.Name = "RapzPotato"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 999
sg.Parent = LP:WaitForChild("PlayerGui")
_G.RapzPotato = sg

local cfg = {
    enabled = false,
    col = Color3.fromRGB(255, 180, 60),
}

local saved = {}
local cachedParts = {}
local savedColors = {}
local savedMaterials = {}

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 150, 0, 82)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.new(0.5, 0, 0.5, 0)
panel.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
panel.BorderSizePixel = 0
panel.Active = true
panel.Parent = sg
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 6)
local st = Instance.new("UIStroke", panel)
st.Color = cfg.col
st.Thickness = 1.2

local hdr = Instance.new("Frame")
hdr.Size = UDim2.new(1, 0, 0, 22)
hdr.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
hdr.BorderSizePixel = 0
hdr.Active = true
hdr.Parent = panel
Instance.new("UICorner", hdr).CornerRadius = UDim.new(0, 6)

local tl = Instance.new("TextLabel")
tl.Size = UDim2.new(1, -12, 1, 0)
tl.Position = UDim2.new(0, 8, 0, 0)
tl.BackgroundTransparency = 1
tl.Text = "POTATO v2"
tl.Font = Enum.Font.GothamBold
tl.TextSize = 10
tl.TextColor3 = cfg.col
tl.TextXAlignment = Enum.TextXAlignment.Left
tl.Parent = hdr

local drag, start, startPos = false, nil, nil
hdr.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        drag = true
        start = i.Position
        startPos = panel.Position
        panel.AnchorPoint = Vector2.new(0, 0)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
end)
UIS.InputChanged:Connect(function(i)
    if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - start
        panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -12, 0, 24)
toggleBtn.Position = UDim2.new(0, 6, 0, 26)
toggleBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
toggleBtn.BorderSizePixel = 0
toggleBtn.Text = "POTATO [OFF]"
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 10
toggleBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
toggleBtn.Active = true
toggleBtn.Parent = panel
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 4)

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, -12, 0, 24)
info.Position = UDim2.new(0, 6, 0, 54)
info.BackgroundTransparency = 1
info.Text = "Flat color + no particle"
info.Font = Enum.Font.Gotham
info.TextSize = 8
info.TextColor3 = Color3.fromRGB(140, 150, 160)
info.TextXAlignment = Enum.TextXAlignment.Left
info.TextYAlignment = Enum.TextYAlignment.Top
info.TextWrapped = true
info.Parent = panel

-- ========== FLATTEN COLOR ==========
local FLAT_COLOR = Color3.fromRGB(80, 80, 85)
local FLAT_MATERIAL = Enum.Material.SmoothPlastic

local function flattenPart(p)
    if not p:IsA("BasePart") then return end
    if not savedColors[p] then
        savedColors[p] = {c = p.Color, m = p.Material}
    end
    pcall(function()
        p.Color = FLAT_COLOR
        p.Material = FLAT_MATERIAL
    end)
end

local function restorePart(p)
    local s = savedColors[p]
    if s then
        pcall(function()
            p.Color = s.c
            p.Material = s.m
        end)
    end
end

-- ========== APPLY POTATO ==========
local function applyPotato()
    if not saved.lighting then
        saved.lighting = {
            shadows = Lighting.GlobalShadows,
            fogEnd = Lighting.FogEnd,
            fogStart = Lighting.FogStart,
            diffuse = Lighting.EnvironmentDiffuseScale,
            specular = Lighting.EnvironmentSpecularScale,
            brightness = Lighting.Brightness,
            ambient = Lighting.Ambient,
            outdoorAmbient = Lighting.OutdoorAmbient,
        }
    end

    Lighting.GlobalShadows = false
    Lighting.Brightness = 1
    Lighting.FogEnd = 200
    Lighting.FogStart = 0
    Lighting.EnvironmentDiffuseScale = 0
    Lighting.EnvironmentSpecularScale = 0
    Lighting.Ambient = Color3.fromRGB(100, 100, 100)
    Lighting.OutdoorAmbient = Color3.fromRGB(100, 100, 100)

    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)

    -- hapus particle + effect
    if #cachedParts == 0 then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") or
               d:IsA("Trail") or d:IsA("Beam") or d:IsA("Texture") or d:IsA("Decal") or
               d:IsA("BloomEffect") or d:IsA("BlurEffect") or d:IsA("SunRaysEffect") or
               d:IsA("DepthOfFieldEffect") or d:IsA("SelectionBox") then
                table.insert(cachedParts, d)
            end
        end
    end

    for _, d in ipairs(cachedParts) do
        if d and d.Parent then
            if d:IsA("ParticleEmitter") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") or
               d:IsA("Trail") or d:IsA("Beam") or d:IsA("SelectionBox") then
                pcall(function() d.Enabled = false end)
            elseif d:IsA("Texture") or d:IsA("Decal") then
                pcall(function()
                    if not d:GetAttribute("RapzSaved") then
                        d:SetAttribute("RapzSaved", d.Transparency)
                    end
                    d.Transparency = 1
                end)
            else
                pcall(function() d.Enabled = false end)
            end
        end
    end

    -- flatten semua part jadi 1 warna
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
            flattenPart(d)
        end
    end

    pcall(function()
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 1
        end
    end)

    for _, d in ipairs(Lighting:GetChildren()) do
        if d:IsA("Sky") then
            pcall(function()
                d.StarCount = 0
                d.CelestialBodiesShown = false
            end)
        end
    end
end

local function restorePotato()
    if saved.lighting then
        Lighting.GlobalShadows = saved.lighting.shadows
        Lighting.Brightness = saved.lighting.brightness
        Lighting.FogEnd = saved.lighting.fogEnd
        Lighting.FogStart = saved.lighting.fogStart
        Lighting.EnvironmentDiffuseScale = saved.lighting.diffuse
        Lighting.EnvironmentSpecularScale = saved.lighting.specular
        Lighting.Ambient = saved.lighting.ambient
        Lighting.OutdoorAmbient = saved.lighting.outdoorAmbient
        saved.lighting = nil
    end

    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level10
    end)

    for _, d in ipairs(cachedParts) do
        if d and d.Parent then
            if d:IsA("ParticleEmitter") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") or
               d:IsA("Trail") or d:IsA("Beam") or d:IsA("SelectionBox") then
                pcall(function() d.Enabled = true end)
            elseif d:IsA("Texture") or d:IsA("Decal") then
                pcall(function()
                    local s = d:GetAttribute("RapzSaved")
                    if s then d.Transparency = s end
                end)
            else
                pcall(function() d.Enabled = true end)
            end
        end
    end

    for p, s in pairs(savedColors) do
        if p and p.Parent then restorePart(p) end
    end
    savedColors = {}

    pcall(function()
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 1
            terrain.WaterWaveSpeed = 1
            terrain.WaterReflectance = 0.5
            terrain.WaterTransparency = 0.5
        end
    end)

    for _, d in ipairs(Lighting:GetChildren()) do
        if d:IsA("Sky") then
            pcall(function()
                d.StarCount = 3000
                d.CelestialBodiesShown = true
            end)
        end
    end
end

toggleBtn.MouseButton1Click:Connect(function()
    cfg.enabled = not cfg.enabled
    toggleBtn.Text = "POTATO [" .. (cfg.enabled and "ON" or "OFF") .. "]"
    toggleBtn.BackgroundColor3 = cfg.enabled and cfg.col or Color3.fromRGB(35, 35, 42)
    toggleBtn.TextColor3 = cfg.enabled and Color3.fromRGB(10, 14, 18) or Color3.fromRGB(240, 240, 240)
    if cfg.enabled then
        applyPotato()
    else
        restorePotato()
    end
end)

task.spawn(function()
    while true do
        task.wait(5)
        if cfg.enabled then
            cachedParts = {}
            pcall(applyPotato)
        end
    end
end)

print("[RAPZ POTATO v2] loaded — flat color + no particle")
