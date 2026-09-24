local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ARCHIVO DE GUARDADO
local FILE_NAME = "VillcaConfig.json"

local function LoadSettings()
    local default = {
        MiraHabilitada = true,
        MiraSize = 4,
        MiraPos = {0.5, 0, 0.5, 0},
        ButtonPos = {1, -50, 0.5, -20},
        FOV = 70,
        HitboxEnabled = false,
        HitboxSize = 2 -- Multiplicador por defecto
    }
    if isfile and isfile(FILE_NAME) then
        local success, content = pcall(readfile, FILE_NAME)
        if success then
            local decoded = HttpService:JSONDecode(content)
            for k, v in pairs(decoded) do default[k] = v end
        end
    end
    return default
end

local Data = LoadSettings()

local function Save()
    local currentConfig = {
        MiraHabilitada = Data.MiraHabilitada,
        MiraSize = Data.MiraSize,
        MiraPos = {Data.MiraPos.X.Scale, Data.MiraPos.X.Offset, Data.MiraPos.Y.Scale, Data.MiraPos.Y.Offset},
        ButtonPos = {Data.ButtonPos.X.Scale, Data.ButtonPos.X.Offset, Data.ButtonPos.Y.Scale, Data.ButtonPos.Y.Offset},
        FOV = Data.FOV,
        HitboxEnabled = Data.HitboxEnabled,
        HitboxSize = Data.HitboxSize
    }
    if writefile then
        writefile(FILE_NAME, HttpService:JSONEncode(currentConfig))
    end
end

-- CONVERTIR POSICIONES
Data.MiraPos = UDim2.new(Data.MiraPos[1], Data.MiraPos[2], Data.MiraPos[3], Data.MiraPos[4])
Data.ButtonPos = UDim2.new(Data.ButtonPos[1], Data.ButtonPos[2], Data.ButtonPos[3], Data.ButtonPos[4])

-- GUI
if player.PlayerGui:FindFirstChild("VillcaShiftLock") then
    player.PlayerGui.VillcaShiftLock:Destroy()
end

local ScreenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
ScreenGui.Name = "VillcaShiftLock"
ScreenGui.ResetOnSpawn = false

-- MIRA
local CenterDot = Instance.new("Frame", ScreenGui)
CenterDot.BackgroundColor3 = Color3.new(1,1,1)
CenterDot.AnchorPoint = Vector2.new(0.5, 0.5)
CenterDot.Position = Data.MiraPos
CenterDot.Size = UDim2.new(0, Data.MiraSize, 0, Data.MiraSize)
CenterDot.Visible = false
Instance.new("UICorner", CenterDot).CornerRadius = UDim.new(1, 0)

-- BOTÓN SHIFT LOCK
local LockButton = Instance.new("ImageButton", ScreenGui)
LockButton.BackgroundColor3 = Color3.new(0,0,0)
LockButton.BackgroundTransparency = 0.5
LockButton.Position = Data.ButtonPos
LockButton.Size = UDim2.new(0, 40, 0, 40)
LockButton.Image = "rbxassetid://131109915995711"
Instance.new("UICorner", LockButton).CornerRadius = UDim.new(1, 0)

-- PANEL PRINCIPAL
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.BackgroundColor3 = Color3.new(0,0,0)
MainFrame.BackgroundTransparency = 0.7
MainFrame.Position = UDim2.new(0, 50, 0.5, -75)
MainFrame.Size = UDim2.new(0, 170, 0, 190)
MainFrame.Active = true; MainFrame.Draggable = true
Instance.new("UICorner", MainFrame)

local Title = Instance.new("TextLabel", MainFrame)
Title.Text = "VILLCA CONTROL"
Title.Size = UDim2.new(1, -50, 0, 25); Title.Position = UDim2.new(0, 5, 0, 0)
Title.BackgroundTransparency = 1; Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.SourceSansBold; Title.TextSize = 10

-- SCROLLING FRAME (Desplazamiento vertical)
local ScrollControls = Instance.new("ScrollingFrame", MainFrame)
ScrollControls.Size = UDim2.new(1, 0, 1, -25)
ScrollControls.Position = UDim2.new(0, 0, 0, 25)
ScrollControls.BackgroundTransparency = 1
ScrollControls.CanvasSize = UDim2.new(0, 0, 0, 280) -- Tamaño amplio para hacer scroll
ScrollControls.ScrollBarThickness = 4
ScrollControls.ScrollBarImageColor3 = Color3.new(1, 1, 1)

local function CreateBtn(parent, text, pos, size, color)
    local btn = Instance.new("TextButton", parent)
    btn.Text = text; btn.Position = pos; btn.Size = size
    btn.BackgroundColor3 = color or Color3.fromRGB(60, 60, 60)
    btn.TextColor3 = Color3.new(1, 1, 1); btn.Font = Enum.Font.SourceSansBold; btn.TextSize = 10
    Instance.new("UICorner", btn); return btn
end

local MinBtn = CreateBtn(MainFrame, "-", UDim2.new(1, -45, 0, 2), UDim2.new(0, 20, 0, 20), Color3.fromRGB(80, 80, 80))
local CloseBtn = CreateBtn(MainFrame, "X", UDim2.new(1, -22, 0, 2), UDim2.new(0, 20, 0, 20), Color3.fromRGB(150, 0, 0))

-- CONTROLES DENTRO DEL SCROLL
local moveLockBtn = CreateBtn(ScrollControls, "MOVER BTN", UDim2.new(0.05, 0, 0, 5), UDim2.new(0, 70, 0, 20), Color3.fromRGB(50, 80, 120))
local toggleDot = CreateBtn(ScrollControls, "MIRA: ".. (Data.MiraHabilitada and "ON" or "OFF"), UDim2.new(0.05, 0, 0, 30), UDim2.new(0, 70, 0, 20), Color3.fromRGB(40, 80, 80))

local fovTitle = Instance.new("TextLabel", ScrollControls)
fovTitle.Text = "FOV: " .. math.round(Data.FOV); fovTitle.Size = UDim2.new(0, 70, 0, 15); fovTitle.Position = UDim2.new(0.52, 0, 0, 5)
fovTitle.BackgroundTransparency = 1; fovTitle.TextColor3 = Color3.new(1, 1, 1); fovTitle.Font = Enum.Font.SourceSansBold; fovTitle.TextSize = 11

local fovPlus = CreateBtn(ScrollControls, "+10 FOV", UDim2.new(0.52, 0, 0, 22), UDim2.new(0, 70, 0, 20), Color3.fromRGB(40, 80, 40))
local fovMinus = CreateBtn(ScrollControls, "-10 FOV", UDim2.new(0.52, 0, 0, 45), UDim2.new(0, 70, 0, 20), Color3.fromRGB(80, 40, 40))

-- MIRA FLECHAS
local up = CreateBtn(ScrollControls, "▲", UDim2.new(0.18, 0, 0, 65), UDim2.new(0, 25, 0, 20))
local left = CreateBtn(ScrollControls, "◄", UDim2.new(0.05, 0, 0, 87), UDim2.new(0, 25, 0, 20))
local right = CreateBtn(ScrollControls, "►", UDim2.new(0.31, 0, 0, 87), UDim2.new(0, 25, 0, 20))
local down = CreateBtn(ScrollControls, "▼", UDim2.new(0.18, 0, 0, 109), UDim2.new(0, 25, 0, 20))
local bigger = CreateBtn(ScrollControls, "S +", UDim2.new(0.05, 0, 0, 135), UDim2.new(0, 35, 0, 20), Color3.fromRGB(40, 100, 40))
local smaller = CreateBtn(ScrollControls, "S -", UDim2.new(0.30, 0, 0, 135), UDim2.new(0, 35, 0, 20), Color3.fromRGB(100, 40, 40))

-- SECCIÓN HITBOX Y VOLUMEN TAMAÑO
local hitboxBtn = CreateBtn(ScrollControls, "HITBOX: " .. (Data.HitboxEnabled and "ON" or "OFF"), UDim2.new(0.05, 0, 0, 165), UDim2.new(0, 145, 0, 22), Color3.fromRGB(70, 40, 90))

local volFrame = Instance.new("Frame", ScrollControls)
volFrame.Size = UDim2.new(0, 145, 0, 45)
volFrame.Position = UDim2.new(0.05, 0, 0, 192)
volFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
volFrame.Visible = Data.HitboxEnabled
Instance.new("UICorner", volFrame)

local volLabel = Instance.new("TextLabel", volFrame)
volLabel.Text = "TAMAÑO HITBOX: " .. Data.HitboxSize
volLabel.Size = UDim2.new(1, 0, 0, 15)
volLabel.BackgroundTransparency = 1
volLabel.TextColor3 = Color3.new(1, 1, 1)
volLabel.Font = Enum.Font.SourceSansBold
volLabel.TextSize = 10

local hbMinus = CreateBtn(volFrame, "🔉 -", UDim2.new(0.05, 0, 0, 20), UDim2.new(0, 60, 0, 20), Color3.fromRGB(100, 50, 50))
local hbPlus = CreateBtn(volFrame, "🔊 +", UDim2.new(0.52, 0, 0, 20), UDim2.new(0, 60, 0, 20), Color3.fromRGB(50, 100, 50))

-- LÓGICA HITBOX EN JUEGO
local function ApplyHitbox(targetPlayer)
    if targetPlayer == player then return end
    
    local function UpdateCharacter(char)
        if not char then return end
        local hrp = char:WaitForChild("HumanoidRootPart", 5)
        if hrp then
            if Data.HitboxEnabled then
                -- Guardar tamaño original si no está guardado
                if not hrp:FindFirstChild("OriginalSize") then
                    local origSize = Instance.new("Vector3Value", hrp)
                    origSize.Name = "OriginalSize"
                    origSize.Value = hrp.Size
                end
                
                -- Cambiar apariencia (Negro Transparente + Líneas Blancas)
                hrp.Size = Vector3.new(Data.HitboxSize, Data.HitboxSize, Data.HitboxSize)
                hrp.Transparency = 0.6
                hrp.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                hrp.Material = Enum.Material.SmoothPlastic
                hrp.CanCollide = false
                hrp.Massless = true
                
                -- Borde Blanco
                local selection = hrp:FindFirstChild("HitboxOutline")
                if not selection then
                    selection = Instance.new("SelectionBox")
                    selection.Name = "HitboxOutline"
                    selection.Adornee = hrp
                    selection.Color3 = Color3.fromRGB(255, 255, 255)
                    selection.LineThickness = 0.05
                    selection.Parent = hrp
                end
            else
                -- Restaurar tamaño original
                local origSize = hrp:FindFirstChild("OriginalSize")
                if origSize then
                    hrp.Size = origSize.Value
                end
                hrp.Transparency = 1
                
                local selection = hrp:FindFirstChild("HitboxOutline")
                if selection then selection:Destroy() end
            end
        end
    end

    targetPlayer.CharacterAdded:Connect(UpdateCharacter)
    if targetPlayer.Character then UpdateCharacter(targetPlayer.Character) end
end

local function RefreshHitboxes()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player then
            ApplyHitbox(p)
        end
    end
end

Players.PlayerAdded:Connect(ApplyHitbox)

-- EVENTOS GENERALES
MinBtn.MouseButton1Click:Connect(function()
    ScrollControls.Visible = not ScrollControls.Visible
    MainFrame.Size = ScrollControls.Visible and UDim2.new(0, 170, 0, 190) or UDim2.new(0, 170, 0, 25)
end)

CloseBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false end)

hitboxBtn.MouseButton1Click:Connect(function()
    Data.HitboxEnabled = not Data.HitboxEnabled
    hitboxBtn.Text = "HITBOX: " .. (Data.HitboxEnabled and "ON" or "OFF")
    volFrame.Visible = Data.HitboxEnabled
    RefreshHitboxes()
    Save()
end)

hbPlus.MouseButton1Click:Connect(function()
    Data.HitboxSize = math.min(Data.HitboxSize + 1, 25)
    volLabel.Text = "TAMAÑO HITBOX: " .. Data.HitboxSize
    RefreshHitboxes()
    Save()
end)

hbMinus.MouseButton1Click:Connect(function()
    Data.HitboxSize = math.max(Data.HitboxSize - 1, 1)
    volLabel.Text = "TAMAÑO HITBOX: " .. Data.HitboxSize
    RefreshHitboxes()
    Save()
end)

fovPlus.MouseButton1Click:Connect(function()
    Data.FOV = math.min(Data.FOV + 10, 120)
    camera.FieldOfView = Data.FOV; fovTitle.Text = "FOV: " .. math.round(Data.FOV); Save()
end)

fovMinus.MouseButton1Click:Connect(function()
    Data.FOV = math.max(Data.FOV - 10, 30)
    camera.FieldOfView = Data.FOV; fovTitle.Text = "FOV: " .. math.round(Data.FOV); Save()
end)

moveLockBtn.MouseButton1Click:Connect(function()
    LockButton.Active = not LockButton.Active; LockButton.Draggable = LockButton.Active
    moveLockBtn.Text = LockButton.Active and "MOVER: SI" or "MOVER: NO"
end)

LockButton.DragStopped:Connect(function() Data.ButtonPos = LockButton.Position; Save() end)

toggleDot.MouseButton1Click:Connect(function() 
    Data.MiraHabilitada = not Data.MiraHabilitada
    toggleDot.Text = Data.MiraHabilitada and "MIRA: ON" or "MIRA: OFF"
    Save()
end)

up.MouseButton1Click:Connect(function() CenterDot.Position += UDim2.new(0,0,0,-1); Data.MiraPos = CenterDot.Position; Save() end)
down.MouseButton1Click:Connect(function() CenterDot.Position += UDim2.new(0,0,0,1); Data.MiraPos = CenterDot.Position; Save() end)
left.MouseButton1Click:Connect(function() CenterDot.Position += UDim2.new(0,-1,0,0); Data.MiraPos = CenterDot.Position; Save() end)
right.MouseButton1Click:Connect(function() CenterDot.Position += UDim2.new(0,1,0,0); Data.MiraPos = CenterDot.Position; Save() end)
bigger.MouseButton1Click:Connect(function() CenterDot.Size += UDim2.new(0,1,0,1); Data.MiraSize = CenterDot.Size.X.Offset; Save() end)
smaller.MouseButton1Click:Connect(function() if CenterDot.Size.X.Offset > 1 then CenterDot.Size -= UDim2.new(0,1,0,1) Data.MiraSize = CenterDot.Size.X.Offset; Save() end end)

-- SISTEMA ANTI-SOBREESCRITURA DE FOV Y RENDER
RunService.RenderStepped:Connect(function()
    if camera.FieldOfView ~= Data.FOV then
        camera.FieldOfView = Data.FOV
    end
    
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if _G.IsVillcaLocked and root then
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
        local look = camera.CFrame.LookVector
        if root:FindFirstChild("AlignOrientation") then
            root.AlignOrientation.CFrame = CFrame.new(root.Position, root.Position + Vector3.new(look.X, 0, look.Z))
        end
    end
end)

-- SHIFT LOCK LÓGICA
_G.IsVillcaLocked = false
local AlignOrientation = Instance.new("AlignOrientation")
local Attachment0 = Instance.new("Attachment")

LockButton.MouseButton1Click:Connect(function()
    _G.IsVillcaLocked = not _G.IsVillcaLocked
    LockButton.ImageColor3 = _G.IsVillcaLocked and Color3.new(0,1,0) or Color3.new(1,1,1)
    CenterDot.Visible = _G.IsVillcaLocked and Data.MiraHabilitada
    
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChild("Humanoid")
    
    if _G.IsVillcaLocked and root and hum then
        hum.AutoRotate = false; Attachment0.Parent = root
        AlignOrientation.Attachment0 = Attachment0; AlignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
        AlignOrientation.Responsiveness = 200; AlignOrientation.MaxTorque = 10^10; AlignOrientation.Parent = root
        hum.CameraOffset = Vector3.new(1.7, 0.5, 0)
    else
        AlignOrientation.Parent = nil; Attachment0.Parent = nil
        if hum then hum.AutoRotate = true; hum.CameraOffset = Vector3.zero end
    end
end)

RefreshHitboxes()
