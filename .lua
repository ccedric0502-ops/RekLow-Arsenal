-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- UI Notification (La petite fenêtre que tu voulais)
local ScreenGui = Instance.new("ScreenGui")
local Frame = Instance.new("Frame")
local TextLabel = Instance.new("TextLabel")

-- Protection GUI (Essaye de le mettre dans CoreGui pour bypass, sinon PlayerGui)
pcall(function() ScreenGui.Parent = CoreGui end)
if ScreenGui.Parent ~= CoreGui then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

ScreenGui.Name = "CheatLoadedUI"
Frame.Parent = ScreenGui
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Frame.Position = UDim2.new(0.5, -100, 0, 50)
Frame.Size = UDim2.new(0, 200, 0, 50)
Frame.BorderSizePixel = 2
Frame.BorderColor3 = Color3.fromRGB(255, 0, 0)

TextLabel.Parent = Frame
TextLabel.BackgroundTransparency = 1
TextLabel.Size = UDim2.new(1, 0, 1, 0)
TextLabel.Font = Enum.Font.SourceSansBold
TextLabel.Text = "CHEAT INJECTÉ\nSolara Bypass Active"
TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TextLabel.TextSize = 18

-- Auto-close UI après 3 secondes
task.delay(3, function() ScreenGui:Destroy() end)

-- CONFIGURATION AIMBOT
local Settings = {
    AimKey = Enum.UserInputType.MouseButton2,
    FOV = 300, -- Rayon du cercle (invisible pour pas crash)
    Smoothness = 0.3, -- 0.1 à 1
    TeamCheck = true -- Mettre false pour FFA
}

local FOV_Circle_Color = Color3.fromRGB(255, 0, 0)

-- ESP HIGHLIGHT (Méthode Force)
local function CreateHighlight(model)
    if model:FindFirstChild("SolaraESP") then return end
    
    local hl = Instance.new("Highlight")
    hl.Name = "SolaraESP"
    hl.FillColor = Color3.fromRGB(255, 0, 0)
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.5
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- C'est CA qui fait voir à travers les murs
    hl.Adornee = model
    hl.Parent = model
end

-- UPDATE LOOP (ESP & AIMBOT)
RunService.RenderStepped:Connect(function()
    -- GESTION ESP
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            if not Settings.TeamCheck or player.Team ~= LocalPlayer.Team then
                CreateHighlight(player.Character)
            else
                -- Nettoyage alliés
                if player.Character:FindFirstChild("SolaraESP") then
                    player.Character.SolaraESP:Destroy()
                end
            end
        end
    end

    -- GESTION AIMBOT
    if UserInputService:IsMouseButtonPressed(Settings.AimKey) then
        local ClosestPlayer = nil
        local ShortestDistance = Settings.FOV
        local MousePos = UserInputService:GetMouseLocation()

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
                if not Settings.TeamCheck or player.Team ~= LocalPlayer.Team then
                    local Pos, OnScreen = Camera:WorldToViewportPoint(player.Character.Head.Position)
                    
                    if OnScreen then
                        local Distance = (Vector2.new(Pos.X, Pos.Y) - MousePos).Magnitude
                        if Distance < ShortestDistance then
                            ClosestPlayer = player
                            ShortestDistance = Distance
                        end
                    end
                end
            end
        end

        if ClosestPlayer then
            local TargetPos = ClosestPlayer.Character.Head.Position
            -- Interpolation fluide
            local CurrentLook = Camera.CFrame.LookVector
            local TargetLook = (TargetPos - Camera.CFrame.Position).Unit
            
            local NewLook = CurrentLook:Lerp(TargetLook, Settings.Smoothness)
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + NewLook)
        end
    end
end)

-- GESTION DES REAPPARITIONS
Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        if plr ~= LocalPlayer then CreateHighlight(char) end
    end)
end)
