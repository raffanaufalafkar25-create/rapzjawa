-- rapz fps boost v3 — flat color + no particle + halus
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

if _G.RapzFPS then pcall(function() _G.RapzFPS:Destroy() end) end

local sg = Instance.new("ScreenGui")
sg.Name = "RapzFPS"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 999
sg.Parent = LP:WaitForChild("PlayerGui")
_G.RapzFPS = sg

local cfg = {
    enabled = false,
    flat = true,
    col = Color3.fromRGB(80, 200, 255),
}

local saved = {}
local cachedParts = {}
local savedParts = {}

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 160, 0, 105)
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
tl.Text = "RAPZ FPS BOOST v3"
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

local function mkBtn(y, txt)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -12, 0, 24)
    b.Position = UDim2.new(0, 6, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    b.BorderSizePixel = 0
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.TextColor3 = Color3.fromRGB(240, 240, 240)
    b.Active = true
    b.Parent = panel
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
    return b
end

local toggleBtn = mkBtn(26, "FPS BOOST [OFF]")
local flatBtn = mkBtn(54, "FLAT COLOR [ON]")
flatBtn.BackgroundColor3 = cfg.col
flatBtn.TextColor3 = Color3.fromRGB(10, 14, 18)

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, -12, 0, 20)
info.Position = UDim2.new(0, 6, 0, 82)
info.BackgroundTransparency = 1
info.Text = "No particle + flat color"
info.Font = Enum.Font.Gotham
info.TextSize = 8
info.TextColor3 = Color3.fromRGB(140, 150, 160)
info.TextXAlignment = Enum.TextXAlignment.Left
info.TextYAlignment = Enum.TextYAlignment.Top
info.Parent = panel

-- ========== FLAT COLOR ==========
local FLAT_COLOR = Color3.fromRGB(200, 195, 185) -- warna kalem, bukan abu mati
local FLAT_MAT = Enum.Material.SmoothPlastic

local function flattenPart(p)
    if not p:IsA("BasePart") then return end
    if p:FindFirstChildOfClass("Humanoid") then return end
    if p.Name == "HumanoidRootPart" or p.Name == "Head" then return end
    if not savedParts[p] then
        savedParts[p] = {c = p.Color, m = p.Material, t = p.Transparency}
    end
    pcall(function()
        p.Color = FLAT_COLOR
        p.Material = FLAT_MAT
    end)
end

local function restoreParts()
    for p, s in pairs(savedParts) do
        if p and p.Parent then
            pcall(function()
                p.Color = s.c
                p.Material = s.m
                p.Transparency = s.t
            end)
        end
    end
    savedParts = {}
end

-- ========== APPLY ==========
local function applyBoost()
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
    Lighting.FogEnd = 500
    Lighting.FogStart = 0
    Lighting.EnvironmentDiffuseScale = 0.5
    Lighting.EnvironmentSpecularScale = 0.5
    Lighting.Brightness = 1.5
    Lighting.Ambient = Color3.fromRGB(110, 110, 110)
    Lighting.OutdoorAmbient = Color3.fromRGB(110, 110, 110)

    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level03
    end)

    if #cachedParts == 0 then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") or
               d:IsA("Trail") or d:IsA("Beam") or d:IsA("BloomEffect") or d:IsA("BlurEffect") or
               d:IsA("SunRaysEffect") or d:IsA("DepthOfFieldEffect") or d:IsA("SelectionBox") then
                table.insert(cachedParts, d)
            end
        end
    end

    for _, d in ipairs(cachedParts) do
        if d and d.Parent then
            pcall(function() d.Enabled = false end)
        end
    end

    if cfg.flat then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("BasePart") then
                flattenPart(d)
            end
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
end

local function restoreBoost()
    if saved.lighting then
        Lighting.GlobalShadows = saved.lighting.shadows
        Lighting.FogEnd = saved.lighting.fogEnd
        Lighting.FogStart = saved.lighting.fogStart
        Lighting.EnvironmentDiffuseScale = saved.lighting.diffuse
        Lighting.EnvironmentSpecularScale = saved.lighting.specular
        Lighting.Brightness = saved.lighting.brightness
        Lighting.Ambient = saved.lighting.ambient
        Lighting.OutdoorAmbient = saved.lighting.outdoorAmbient
        saved.lighting = nil
    end

    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level10
    end)

    for _, d in ipairs(cachedParts) do
        if d and d.Parent then
            pcall(function() d.Enabled = true end)
        end
    end

    restoreParts()

    pcall(function()
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 1
            terrain.WaterWaveSpeed = 1
            terrain.WaterReflectance = 0.5
            terrain.WaterTransparency = 0.5
        end
    end)
end

toggleBtn.MouseButton1Click:Connect(function()
    cfg.enabled = not cfg.enabled
    toggleBtn.Text = "FPS BOOST [" .. (cfg.enabled and "ON" or "OFF") .. "]"
    toggleBtn.BackgroundColor3 = cfg.enabled and cfg.col or Color3.fromRGB(35, 35, 42)
    toggleBtn.TextColor3 = cfg.enabled and Color3.fromRGB(10, 14, 18) or Color3.fromRGB(240, 240, 240)
    if cfg.enabled then
        applyBoost()
    else
        restoreBoost()
    end
end)

flatBtn.MouseButton1Click:Connect(function()
    cfg.flat = not cfg.flat
    flatBtn.Text = "FLAT COLOR [" .. (cfg.flat and "ON" or "OFF") .. "]"
    flatBtn.BackgroundColor3 = cfg.flat and cfg.col or Color3.fromRGB(35, 35, 42)
    flatBtn.TextColor3 = cfg.flat and Color3.fromRGB(10, 14, 18) or Color3.fromRGB(240, 240, 240)
    if cfg.enabled then
        if cfg.flat then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("BasePart") then flattenPart(d) end
            end
        else
            restoreParts()
        end
    end
end)

-- refresh particle baru tiap 15 detik
task.spawn(function()
    while true do
        task.wait(15)
        if cfg.enabled then
            cachedParts = {}
            pcall(applyBoost)
        end
    end
end)

print("[RAPZ FPS BOOST v3] loaded — flat color + no particle")
