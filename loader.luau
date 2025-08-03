local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local localPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

local ESPs = {}
local ESPEnabled = false
local TARGET_NAME = "xr3qz_l"

local function createESP(player)
    if player == localPlayer then return end
    if player.Name ~= TARGET_NAME then return end
    if ESPs[player] then return end

    local Billboard = Instance.new("BillboardGui")
    Billboard.Name = "ESP_GUI"
    Billboard.Size = UDim2.new(0, 200, 0, 65)
    Billboard.StudsOffset = Vector3.new(0, 3, 0)
    Billboard.AlwaysOnTop = true

    local Text = Instance.new("TextLabel", Billboard)
    Text.Size = UDim2.new(1, 0, 1, 0)
    Text.BackgroundTransparency = 1
    Text.TextColor3 = Color3.new(0, 1, 0)
    Text.TextStrokeTransparency = 0.2
    Text.Font = Enum.Font.SourceSans
    Text.TextScaled = true

    local function update()
        if player.Character and player.Character:FindFirstChild("Head") then
            Billboard.Adornee = player.Character.Head
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            local health = humanoid and math.floor(humanoid.Health) or "???"
            local root = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
            local distance = root and (player:DistanceFromCharacter(root.Position)) or 0
            Text.Text = string.format("名前: %s\n表示名: %s\n体力: [%s]\n距離: %dm", player.Name, player.DisplayName, health, math.floor(distance))
            Billboard.Parent = player.Character.Head
        else
            Billboard.Parent = nil
        end
    end

    local conn = RunService.RenderStepped:Connect(function()
        if ESPEnabled then
            update()
        else
            Billboard.Parent = nil
        end
    end)

    ESPs[player] = {Gui = Billboard, Connection = conn}
end

local function removeESP(player)
    if ESPs[player] then
        if ESPs[player].Gui then ESPs[player].Gui:Destroy() end
        if ESPs[player].Connection then ESPs[player].Connection:Disconnect() end
        ESPs[player] = nil
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= localPlayer and player.Name == TARGET_NAME then
        player.CharacterAdded:Connect(function()
            wait(1)
            createESP(player)
        end)
        if player.Character then
            createESP(player)
        end
    end
end

Players.PlayerAdded:Connect(function(player)
    if player ~= localPlayer and player.Name == TARGET_NAME then
        player.CharacterAdded:Connect(function()
            wait(1)
            createESP(player)
        end)
    end
end)

local IconGui = Instance.new("ScreenGui", CoreGui)
IconGui.Name = "ESPIconToggle"
IconGui.ResetOnSpawn = false

local Icon = Instance.new("ImageButton", IconGui)
Icon.Size = UDim2.new(0, 50, 0, 50)
Icon.Position = UDim2.new(0, 10, 0, 10)
Icon.BackgroundTransparency = 1
Icon.Image = "rbxassetid://74521750290358"
Icon.ImageColor3 = Color3.new(1, 1, 1)

local dragging, dragInput, dragStart, startPos

Icon.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Icon.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Icon.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        Icon.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

Icon.MouseButton1Click:Connect(function()
    ESPEnabled = not ESPEnabled
    Icon.ImageColor3 = ESPEnabled and Color3.new(0.6, 0.6, 0.6) or Color3.new(1, 1, 1)
end)
