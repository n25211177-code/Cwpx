--// Touch Fling - Phone Debug
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

-- Создаём экранный лог
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FlingDebug"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local LogLabel = Instance.new("TextLabel")
LogLabel.Size = UDim2.new(1, -20, 0, 150)
LogLabel.Position = UDim2.new(0, 10, 0, 10)
LogLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
LogLabel.BackgroundTransparency = 0.3
LogLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
LogLabel.Font = Enum.Font.Code
LogLabel.TextSize = 12
LogLabel.TextXAlignment = Enum.TextXAlignment.Left
LogLabel.TextYAlignment = Enum.TextYAlignment.Top
LogLabel.Text = "Starting..."
LogLabel.Parent = ScreenGui

Instance.new("UICorner", LogLabel).CornerRadius = UDim.new(0, 8)

local logs = {}

local function addLog(text)
    table.insert(logs, 1, text)
    if #logs > 12 then
        table.remove(logs)
    end
    LogLabel.Text = table.concat(logs, "\n")
end

-- Кнопка
local Button = Instance.new("TextButton")
Button.Size = UDim2.fromOffset(150, 50)
Button.Position = UDim2.new(1, -160, 0.8, 0)
Button.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
Button.Text = "FLING: OFF"
Button.TextColor3 = Color3.fromRGB(255, 255, 255)
Button.Font = Enum.Font.GothamBold
Button.TextSize = 16
Button.AutoButtonColor = false
Button.Parent = ScreenGui

Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 10)

local enabled = false

Button.MouseButton1Click:Connect(function()
    enabled = not enabled
    Button.Text = enabled and "FLING: ON" or "FLING: OFF"
    Button.BackgroundColor3 = enabled and Color3.fromRGB(0, 120, 255) or Color3.fromRGB(25, 25, 30)
    addLog(enabled and "Fling ENABLED" or "Fling DISABLED")
end)

-- Флинг
local lastFling = 0

local function flingTarget(target, targetRoot)
    local playerRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        or LocalPlayer.Character:FindFirstChild("Torso")

    if not playerRoot then return end

    addLog("Fling: " .. target.Name)

    -- Создаём сферу-призрак
    local ghost = Instance.new("Part")
    ghost.Size = Vector3.new(3, 3, 3)
    ghost.Shape = Enum.PartType.Ball
    ghost.Position = targetRoot.Position
    ghost.Anchored = true
    ghost.CanCollide = false
    ghost.Material = Enum.Material.Neon
    ghost.Color = Color3.fromRGB(255, 50, 50)
    ghost.Transparency = 0.3
    ghost.Parent = workspace

    local direction = (targetRoot.Position - playerRoot.Position).Unit
    if direction.Magnitude == 0 then
        direction = Vector3.new(0, 1, 0)
    end

    spawn(function()
        local startPos = ghost.Position
        for t = 0, 1, 0.04 do
            if not ghost.Parent then break end
            ghost.Position = startPos
                + direction * 300 * t
                + Vector3.new(0, workspace.Gravity * t * t * 0.5, 0)
            task.wait()
        end
        ghost:Destroy()
    end)
end

-- Проверка
RunService.RenderStepped:Connect(function()
    if not enabled then return end
    if not LocalPlayer.Character then return end

    local playerRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        or LocalPlayer.Character:FindFirstChild("Torso")
        or LocalPlayer.Character:FindFirstChild("Head")

    if not playerRoot then
        addLog("Player root not found")
        return
    end

    local now = tick()
    if now - lastFling < 1 then return end

    -- Проверяем игроков
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local char = player.Character
            if char then
                local root = char:FindFirstChild("HumanoidRootPart")
                    or char:FindFirstChild("Torso")
                    or char:FindFirstChild("Head")

                if root then
                    local dist = (root.Position - playerRoot.Position).Magnitude

                    if dist < 20 then
                        lastFling = tick()
                        flingTarget(char, root)
                        addLog("Player " .. player.Name .. " dist: " .. math.floor(dist))
                    end
                end
            end
        end
    end

    -- Проверяем NPC
    for _, model in ipairs(workspace:GetDescendants()) do
        if model:IsA("Model") and model ~= LocalPlayer.Character then
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0 then
                local root = model:FindFirstChild("HumanoidRootPart")
                    or model:FindFirstChild("Torso")
                    or model:FindFirstChild("Head")

                if root then
                    local dist = (root.Position - playerRoot.Position).Magnitude

                    if dist < 20 then
                        lastFling = tick()
                        flingTarget(model, root)
                        addLog("NPC " .. model.Name .. " dist: " .. math.floor(dist))
                    end
                end
            end
        end
    end
end)

addLog("Script loaded")
addLog("Press FLING to start")
addLog("Walk near targets")
