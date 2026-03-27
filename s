local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local player = game.Players.LocalPlayer

local eventsFolder = ReplicatedStorage:FindFirstChild("Events")
local commandRemote = eventsFolder and eventsFolder:FindFirstChild("Command")

local TWEEN_INFO = TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

-- Standardized button styling
local function styleButton(btn, size)
    btn.Size = size
    btn.TextScaled = true
    btn.Font = Enum.Font.SourceSansBold
    btn.BackgroundTransparency = 0.65
    btn.TextTransparency = 0
    
    btn.AnchorPoint = Vector2.new(0.5, 0.5)
    
    local corner = Instance.new("UICorner", btn)
    corner.CornerRadius = UDim.new(0.2, 0)
    
    local stroke = Instance.new("UIStroke", btn)
    stroke.Thickness = 1
    stroke.Color = Color3.new(1, 1, 1)
    stroke.Transparency = 0.5
    
    -- Smooth animation scaling from center
    local originalSize = size
    local hoverSize = size + UDim2.new(0.05, 0, 0.05, 0)
    
    btn.MouseEnter:Connect(function() TweenService:Create(btn, TweenInfo.new(0.2), {Size = hoverSize}):Play() end)
    btn.MouseLeave:Connect(function() TweenService:Create(btn, TweenInfo.new(0.2), {Size = originalSize}):Play() end)
end

local function createBoard(offset, title, contentText, fullSize, buttonList)
    local character = player.Character or player.CharacterAdded:Wait()
    local rootPart = character:WaitForChild("Torso")
    
    local part = Instance.new("Part")
    part.Name = title
    part.Size = fullSize
    part.CFrame = rootPart.CFrame * offset
    part.Anchored = true
    part.Material = Enum.Material.WoodPlanks
    part.Parent = workspace

    local surfaceGui = Instance.new("SurfaceGui", part)
    surfaceGui.Face = Enum.NormalId.Back
    surfaceGui.Adornee = part
    surfaceGui.CanvasSize = Vector2.new(800, 600)

    local container = Instance.new("Frame", surfaceGui)
    container.Size = UDim2.new(1, 0, 1, 0)
    container.BackgroundTransparency = 1
    
    local padding = Instance.new("UIPadding", container)
    padding.PaddingTop = UDim.new(0.1, 0) 
    padding.PaddingLeft = UDim.new(0.05, 0)

    -- Text Area (Larger)
    local textLabel = Instance.new("TextLabel", container)
    textLabel.Size = UDim2.new(0.6, 0, 0.8, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.TextColor3 = Color3.fromRGB(250, 250, 150)
    textLabel.TextScaled = true
    textLabel.TextWrapped = true
    textLabel.TextXAlignment = Enum.TextXAlignment.Left
    textLabel.TextYAlignment = Enum.TextYAlignment.Top
    textLabel.Text = contentText

    -- Button Holder (Positioned higher, using ListLayout)
    local buttonHolder = Instance.new("Frame", container)
    buttonHolder.Position = UDim2.new(0.65, 0, 0.1, 0)
    buttonHolder.Size = UDim2.new(0.3, 0, 0.7, 0)
    buttonHolder.BackgroundTransparency = 1
    
    local listLayout = Instance.new("UIListLayout", buttonHolder)
    listLayout.Padding = UDim.new(0.03, 0)
    listLayout.VerticalAlignment = Enum.VerticalAlignment.Top

    -- Close Button
    local closeBtn = Instance.new("TextButton", container)
    closeBtn.Position = UDim2.new(0.9, 35, -0.05, 0)
    closeBtn.Text = "X"
    closeBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
    styleButton(closeBtn, UDim2.new(0.08, 0, 0.08, 0))

 -- Full Surface Expand Button
local openBtn = Instance.new("TextButton", surfaceGui)
openBtn.Size = UDim2.new(1, 0, 1, 0)
openBtn.Text = "+"
openBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
openBtn.BackgroundTransparency = 0.5
openBtn.Visible = false

-- UPDATED: Enable TextScaling and set a massive TextSize
openBtn.TextScaled = false
openBtn.TextSize = 1000 -- Change this number to make the + bigger or smaller

    -- Toggle Logic
    closeBtn.MouseButton1Click:Connect(function()
        TweenService:Create(part, TWEEN_INFO, {Size = Vector3.new(1, 1, 1)}):Play()
        container.Visible = false
        openBtn.Visible = true
    end)

    openBtn.MouseButton1Click:Connect(function()
        TweenService:Create(part, TWEEN_INFO, {Size = fullSize}):Play()
        container.Visible = true
        openBtn.Visible = false
    end)

    -- Add buttons to holder
    if buttonList then
        for _, data in pairs(buttonList) do
            local btn = Instance.new("TextButton", buttonHolder)
            btn.Text = data.Text
            btn.BackgroundColor3 = Color3.fromRGB(50, 100, 255)
            styleButton(btn, UDim2.new(1, 31, 0.08, -5))
            
            btn.MouseButton1Click:Connect(function()
                if commandRemote then 
                    for _, arg in pairs(data.Args) do commandRemote:FireServer(arg) end
                end
            end)
        end
    end

    return part
end

-- Initialization
for _, name in pairs({"WeaponList", "ChangelogBoard"}) do
    local obj = workspace:FindFirstChild(name)
    if obj then obj:Destroy() end
end

createBoard(CFrame.new(-4, 0, -6), "WeaponList", [[These are all Weapons Currently in V.10 of TeaVR's Custom OVR Guns:

1. Raging Bull - Whizzbanger
2. USP - HL2 USP
3. M1911 - M1911 Blowback
4. Python - .32 Revolver
5. MP5 - TEC-9
6. MK18 - AR-15
7. Glock 17 - Glock (idk)
8. UMP-45 - Kriss Vector
9. RPG-7 - OLD OVR RPG
10. Unmounted LMG - M249 Low Poly Mesh
11. Classic M1911 - OLD OVR M1911
12. Cobra - Plasma Revolver (CFVR)
13. Five-seven - Makarov
14. SPAS-12 - Spitfire
15. Super-Shorty - Raygun
16. AK74 - AN-94
17. M82 Barrett - SVD
18. AS VAL - VSS Vintorez
19. Saiga 12 - AA-12
20. MAC-10 - ZIP-22
21. SCAR-H - SCAR-5C]], Vector3.new(6, 5, 0.2), {
    {Text = "Crate", Args = {"Crate"}},
    {Text = "Barrel", Args = {"Barrel"}},
	{Text = "Dummy", Args = {"Dummy",}},
	{Text = "Explosive Barrel", Args = {"Explosive Barrel"}},
    {Text = "Impact Smiley", Args = {"Impact Smiley", "Smiley"}},
	{Text = "Random Item", Args = {"Random Item", "Spawn Random Item", "Random",}},
	{Text = "Invincibility", Args = {"Invincibility", "God"}},
	{Text = "Noclip", Args = {"Ghost", "Ghost Mode"}},
    {Text = "Bring All", Args = {"Bring", "Bring All", "Bring Everyone"}},
	{Text = "Pause Timer", Args = {"Pause Timer"}},
	    {Text = "Nuke", Args = {"Nuclear Fallout", "Nuke"}},
    {Text = "Reset Time", Args = {"Reset Time", "End Fallout"}},
	{Text = "Plane", Args = {"Spawn Plane"}},
	{Text = "End Round", Args = {"End Round", "Change Map", "Round",}},
	{Text = "NPC Spawns", Args = {"Toggle NPCs",}},
	
})

createBoard(CFrame.new(4, 0, -6), "ChangelogBoard", [[V.10 Changelog:

+ Added AA-12
+ Added AN-94 (SAKTKIA51)
+ Added SVD
+ Added VSS Vintorez
~ Changed Spitfire Color
~ Changed Kriss Vector Shoot Sound
~ Fixed Raygun Shoot Sound Being Really Silent
~ Fixed MP-5 Mag Overlapping on TEC-9 Mag
~ Fixed Safety Being ON for AS VAL
~ Updated Changelog Board to Include V.(num)
~ Improved Changelog Board UI
+ Added Remote Buttons to Changelog Board]], Vector3.new(4, 3, 0.2), nil)
