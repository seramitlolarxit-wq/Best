-- Создаем основу интерфейса (ScreenGui)
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local LeftPanel = Instance.new("Frame")
local RightPanel = Instance.new("Frame")
local UIListLayout = Instance.new("UIListLayout")

ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

-- Главное окно
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.2, 0, 0.2, 0)
MainFrame.Size = UDim2.new(0, 520, 0, 380)
MainFrame.Active = true
MainFrame.Draggable = true 

-- КРЕСТИК ДЛЯ СВЕРТЫВАНИЯ
local CloseIcon = Instance.new("TextButton")
CloseIcon.Name = "MinimizeButton"
CloseIcon.Parent = MainFrame
CloseIcon.BackgroundTransparency = 1
CloseIcon.Position = UDim2.new(1, -30, 0, 5)
CloseIcon.Size = UDim2.new(0, 25, 0, 25)
CloseIcon.Font = Enum.Font.SourceSansBold
CloseIcon.Text = "X"
CloseIcon.TextColor3 = Color3.fromRGB(200, 60, 60)
CloseIcon.TextSize = 20
CloseIcon.ZIndex = 10

-- КНОПКА-КРУГ ДЛЯ РАЗВЕРТЫВАНИЯ
local OpenCircle = Instance.new("TextButton")
OpenCircle.Name = "OpenCircle"
OpenCircle.Parent = ScreenGui
OpenCircle.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
OpenCircle.BackgroundTransparency = 0.4
OpenCircle.Position = UDim2.new(0.05, 0, 0.1, 0)
OpenCircle.Size = UDim2.new(0, 50, 0, 50)
OpenCircle.Text = "⭐"
OpenCircle.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenCircle.TextSize = 24
OpenCircle.Visible = false
OpenCircle.Active = true
OpenCircle.Draggable = true

local UICornerCircle = Instance.new("UICorner")
UICornerCircle.CornerRadius = UDim.new(1, 0)
UICornerCircle.Parent = OpenCircle

CloseIcon.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    OpenCircle.Visible = true
end)

OpenCircle.MouseButton1Click:Connect(function()
    MainFrame.Visible = true
    OpenCircle.Visible = false
end)

-- Левая панель
LeftPanel.Name = "LeftPanel"
LeftPanel.Parent = MainFrame
LeftPanel.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
LeftPanel.BorderSizePixel = 0
LeftPanel.Size = UDim2.new(0, 140, 1, 0)

UIListLayout.Parent = LeftPanel
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)

-- Правая панель
RightPanel.Name = "RightPanel"
RightPanel.Parent = MainFrame
RightPanel.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
RightPanel.BorderSizePixel = 0
RightPanel.Position = UDim2.new(0, 140, 0, 0)
RightPanel.Size = UDim2.new(1, -140, 1, 0)

-- Глобальные настройки
local Options = {
    EspColor = Color3.fromRGB(255, 0, 0),
    EspBoxEnabled = false,
    EspNamesEnabled = false,
    EspInfiniteRange = false,
    FovCircleEnabled = false,
    FovRadius = 120,
    AimbotEnabled = false,
    AimSmoothness = 0.15,
    Mm2EspEnabled = false,
    Mm2Autofarm = false,
    Mm2GunEsp = false,
    Mm2AutoPickup = false,
    FlingMurderer = false,
    FlingSheriff = false,
    NoclipEnabled = false,
    AntiKickEnabled = true,
    BabftFarm = false
}

------------------------------------------------------------------------
-- СИСТЕМА АНТИ-КИКА И ОБХОДА
------------------------------------------------------------------------
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

if hookmetamethod then
    local oldIndex
    oldIndex = hookmetamethod(game, "__index", function(Self, Key)
        if Options.AntiKickEnabled and not checkcaller() then
            if Self:IsA("Humanoid") and (Key == "WalkSpeed" or Key == "JumpPower") then
                if Key == "WalkSpeed" then return 16 end
                if Key == "JumpPower" then return 50 end
            end
        end
        return oldIndex(Self, Key)
    end)

    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(Self, ...)
        local method = getnamecallmethod()
        if Options.AntiKickEnabled and method == "Kick" and Self == LocalPlayer then
            return nil
        end
        return oldNamecall(Self, ...)
    end)
end

local Pages = {}

local function CreatePage(name)
    local Page = Instance.new("Frame")
    Page.Name = name .. "Page"
    Page.Parent = RightPanel
    Page.BackgroundTransparency = 1
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.Visible = false
    
    local PageList = Instance.new("UIListLayout")
    PageList.Parent = Page
    PageList.SortOrder = Enum.SortOrder.LayoutOrder
    PageList.Padding = UDim.new(0, 10)
    
    local Padding = Instance.new("UIPadding")
    Padding.Parent = Page
    Padding.PaddingTop = UDim.new(0, 15)
    Padding.PaddingLeft = UDim.new(0, 15)
    
    Pages[name] = Page
    return Page
end

local function CreateTab(name, displayName, order)
    local TabButton = Instance.new("TextButton")
    TabButton.Name = name .. "Tab"
    TabButton.Parent = LeftPanel
    TabButton.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
    TabButton.BorderSizePixel = 0
    TabButton.Size = UDim2.new(1, 0, 0, 40)
    TabButton.Font = Enum.Font.SourceSansBold
    TabButton.Text = displayName
    TabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    TabButton.TextSize = 13
    TabButton.LayoutOrder = order

    TabButton.MouseButton1Click:Connect(function()
        for _, page in pairs(Pages) do
            page.Visible = false
        end
        for _, btn in pairs(LeftPanel:GetChildren()) do
            if btn:IsA("TextButton") then
                btn.BackgroundColor3 = Color3.fromRGB(23, 23, 26)
                btn.TextColor3 = Color3.fromRGB(200, 200, 200)
            end
        end
        Pages[name].Visible = true
        TabButton.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
        TabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    end)
end

local function CreateToggle(parent, text, default, callback)
    local Button = Instance.new("TextButton")
    Button.Parent = parent
    Button.Size = UDim2.new(0, 220, 0, 35)
    Button.Font = Enum.Font.SourceSans
    Button.TextSize = 16
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    
    local state = default
    local function updateVisual()
        if state then
            Button.Text = text .. " [ВКЛ]"
            Button.BackgroundColor3 = Color3.fromRGB(46, 117, 89)
        else
            Button.Text = text .. " [ВЫКЛ]"
            Button.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
        end
    end
    
    Button.MouseButton1Click:Connect(function()
        state = not state
        updateVisual()
        callback(state)
    end)
    
    updateVisual()
    return Button
end

local function CreateInput(parent, placeholder, callback)
    local Input = Instance.new("TextBox")
    Input.Parent = parent
    Input.Size = UDim2.new(0, 220, 0, 35)
    Input.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    Input.PlaceholderText = placeholder
    Input.Text = ""
    Input.TextColor3 = Color3.fromRGB(255, 255, 255)
    Input.Font = Enum.Font.SourceSans
    Input.TextSize = 15
    
    Input.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            local value = tonumber(Input.Text)
            if value then callback(value) end
        end
    end)
end

-- Инициализация страниц
local HumanPage = CreatePage("Human")
local SpeedPage = CreatePage("Speed")
local MM2Page = CreatePage("MM2")
local BABFTPage = CreatePage("BABFT")
local AimbotPage = CreatePage("Aimbot")
local SettingsPage = CreatePage("Settings")

CreateTab("Human", "👤 Человек", 1)
CreateTab("Speed", "⚡ Speed", 2)
CreateTab("MM2", "🔪 Мардер Мистери", 3)
CreateTab("BABFT", "⛵ Построй Корабль", 4)
CreateTab("Aimbot", "🎯 Аимбот", 5)
CreateTab("Settings", "⚙️ Настройки", 10)

Pages["Human"].Visible = true

------------------------------------------------------------------------
-- ЛОГИКА ММ2 И ESP
------------------------------------------------------------------------
local function GetMM2Role(player)
    if not player then return nil end
    local backpack = player:FindFirstChild("Backpack")
    local char = player.Character
    if (backpack and backpack:FindFirstChild("Knife")) or (char and char:FindFirstChild("Knife")) then
        return "Murderer"
    elseif (backpack and backpack:FindFirstChild("Gun")) or (char and char:FindFirstChild("Gun")) then
        return "Sheriff"
    end
    return "Innocent"
end

task.spawn(function()
    while true do
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = player.Character.HumanoidRootPart
                local distance = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) and (LocalPlayer.Character.HumanoidRootPart.Position - hrp.Position).Magnitude or 0
                local inRange = Options.EspInfiniteRange or (distance < 500)
                
                local currentBoxColor = Options.EspColor
                if Options.Mm2EspEnabled then
                    local role = GetMM2Role(player)
                    if role == "Murderer" then
                        currentBoxColor = Color3.fromRGB(255, 0, 0)
                    elseif role == "Sheriff" then
                        currentBoxColor = Color3.fromRGB(0, 0, 255)
                    else
                        currentBoxColor = Color3.fromRGB(0, 255, 0)
                    end
                end

                if (Options.EspBoxEnabled or Options.Mm2EspEnabled) and inRange then
                    local box = hrp:FindFirstChild("EspBox")
                    if not box then
                        box = Instance.new("BoxHandleAdornment")
                        box.Name = "EspBox"
                        box.Size = Vector3.new(4, 6, 0.5)
                        box.AlwaysOnTop = true
                        box.ZIndex = 5
                        box.Transparency = 0.6
                        box.Parent = hrp
                    end
                    box.Adornee = hrp
                    box.Color3 = currentBoxColor
                else
                    local box = hrp:FindFirstChild("EspBox")
                    if box then box:Destroy() end
                end
                
                if Options.EspNamesEnabled and inRange then
                    local bill = hrp:FindFirstChild("EspName")
                    if not bill then
                        bill = Instance.new("BillboardGui")
                        bill.Name = "EspName"
                        bill.Size = UDim2.new(0, 200, 0, 50)
                        bill.StudsOffset = Vector3.new(0, 4, 0)
                        bill.AlwaysOnTop = true
                        
                        local lbl = Instance.new("TextLabel")
                        lbl.Parent = bill
                        lbl.Size = UDim2.new(1, 0, 1, 0)
                        lbl.BackgroundTransparency = 1
                        lbl.Font = Enum.Font.SourceSansBold
                        lbl.TextSize = 14
                        lbl.TextStrokeTransparency = 0
                        bill.Parent = hrp
                    end
                    
                    if Options.Mm2EspEnabled then
                        local role = GetMM2Role(player)
                        if role == "Murderer" then
                            bill.TextLabel.Text = "[МАРДЕР] " .. player.Name
                            bill.TextLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
                        elseif role == "Sheriff" then
                            bill.TextLabel.Text = "[ШЕРИФ] " .. player.Name
                            bill.TextLabel.TextColor3 = Color3.fromRGB(0, 0, 255)
                        else
                            bill.TextLabel.Text = player.Name
                            bill.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                        end
                    else
                        bill.TextLabel.Text = player.Name
                        bill.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                    end
                else
                    local bill = hrp:FindFirstChild("EspName")
                    if bill then bill:Destroy() end
                end
            end
        end
        task.wait(0.4)
    end
end)

-- Подсветка и автоподбор пистолета
task.spawn(function()
    while true do
        local gun = workspace:FindFirstChild("GunDrop") or workspace:FindFirstChild("Gun")
        if gun and gun:IsA("Model") and gun:FindFirstChild("MainPart") then
            local mainPart = gun.MainPart
            
            if Options.Mm2GunEsp and not mainPart:FindFirstChild("GunHighlight") then
                local box = Instance.new("BoxHandleAdornment")
                box.Name = "GunHighlight"
                box.Size = Vector3.new(3, 3, 3)
                box.AlwaysOnTop = true
                box.Color3 = Color3.fromRGB(0, 255, 255)
                box.Transparency = 0.4
                box.Adornee = mainPart
                box.Parent = mainPart
            end
            
            if Options.Mm2AutoPickup and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = LocalPlayer.Character.HumanoidRootPart
                local oldCFrame = hrp.CFrame
                
                Options.NoclipEnabled = true 
                hrp.CFrame = mainPart.CFrame + Vector3.new(0, 2, 0)
                task.wait(0.2)
                hrp.CFrame = oldCFrame
                Options.NoclipEnabled = false
                task.wait(2.5)
            end
        end
        task.wait(0.5)
    end
end)

-- РАБОЧИЙ ФЛИНГ С СЕКУНДНЫМ ТАРАНОМ И МГНОВЕННЫМ ВОЗВРАТОМ НАЗАД
task.spawn(function()
    while true do
        if (Options.FlingMurderer or Options.FlingSheriff) and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = LocalPlayer.Character.HumanoidRootPart
            
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                    local role = GetMM2Role(player)
                    local targetHrp = player.Character.HumanoidRootPart
                    
                    if (Options.FlingMurderer and role == "Murderer") or (Options.FlingSheriff and role == "Sheriff") then
                        local oldCFrame = hrp.CFrame
                        local oldNoclip = Options.NoclipEnabled
                        
                        Options.NoclipEnabled = true -- Включаем пролет сквозь стены, чтобы долететь до цели
                        
                        -- Мгновенно летим в упор к цели
                        hrp.CFrame = targetHrp.CFrame + Vector3.new(0, 0.2, 0)
                        task.wait(0.05)
                        
                        Options.NoclipEnabled = false -- Отключаем ноклип для физического удара!
                        
                        -- Наносим мощный физический импульс (выбиваем игрока)
                        for i = 1, 15 do
                            if targetHrp and hrp then
                                hrp.AssemblyLinearVelocity = Vector3.new(99999, 99999, 99999)
                                hrp.CFrame = targetHrp.CFrame * CFrame.new(0, 0, 0.1)
                                task.wait(0.01)
                            end
                        end
                        
                        -- Срочно возвращаем нас на безопасное место, где мы стояли изначально
                        if hrp then
                            hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                            hrp.CFrame = oldCFrame
                        end
                        Options.NoclipEnabled = oldNoclip
                        
                        Options.FlingMurderer = false
                        Options.FlingSheriff = false
                        break
                    end
                end
            end
        end
        task.wait(0.2)
    end
end)

------------------------------------------------------------------------
-- ЛОГИКА ПОСТРОЙ КОРАБЛЬ (БЫСТРЫЙ ЛЕТЯЩИЙ АВТОФАРМ НА 105 ЗОЛОТА)
------------------------------------------------------------------------
task.spawn(function()
    while true do
        if Options.BabftFarm and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = LocalPlayer.Character.HumanoidRootPart
            local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            
            Options.NoclipEnabled = true
            
            -- Скоростной полет по всем 10 чекпоинтам стадий (под картой, чтобы игра выдала ровно 105 золота)
            for i = 1, 10 do
                if not Options.BabftFarm then break end
                local stage = workspace:FindFirstChild("BoatStages") and workspace.BoatStages:FindFirstChild("NormalStages") and workspace.BoatStages.NormalStages:FindFirstChild("CaveStage" .. i)
                if stage and stage:FindFirstChild("DarknessPart") then
                    -- Скользим/летим под землей от стадии к стадии на высокой скорости
                    local targetPos = stage.DarknessPart.Position + Vector3.new(0, -25, 0)
                    while (hrp.Position - targetPos).Magnitude > 10 and Options.BabftFarm do
                        hrp.Velocity = (targetPos - hrp.Position).Unit * 180 -- Оптимальная скорость левитации
                        hrp.CFrame = CFrame.new(hrp.Position, targetPos)
                        task.wait()
                    end
                end
            end
            
            -- Подлетаем к финалу и забираем сундук
            local chest = workspace:FindFirstChild("BoatStages") and workspace.BoatStages:FindFirstChild("NormalStages") and workspace.BoatStages.NormalStages:FindFirstChild("TheEnd") and workspace.BoatStages.NormalStages.TheEnd:FindFirstChild("GoldenChest")
            if chest and chest:FindFirstChild("ToTouch") and Options.BabftFarm then
                local touch = chest.ToTouch
                while (hrp.Position - touch.Position).Magnitude > 5 and Options.BabftFarm do
                    hrp.CFrame = touch.CFrame
                    task.wait(0.1)
                end
                task.wait(4) -- Ожидаем респавна на базе после получения 105 золота
            end
        end
        task.wait(0.5)
    end
end)

-- Клонирование постройки
local function CopyBABFTBuilds()
    local myPlot = workspace:FindFirstChild("Plots") and workspace.Plots:FindFirstChild(LocalPlayer.Team.Name)
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if myPlot and hrp then
        for _, plot in pairs(workspace.Plots:GetChildren()) do
            if plot.Name ~= LocalPlayer.Team.Name then
                for _, block in pairs(plot:GetChildren()) do
                    if block:IsA("BasePart") and (block.Position - hrp.Position).Magnitude < 150 then
                        local clone = block:Clone()
                        clone.Parent = myPlot
                        clone.CFrame = block.CFrame
                    end
                end
            end
        end
    end
end

-- Кнопки вкладок Построй Корабль
local CopyBtn = Instance.new("TextButton")
CopyBtn.Parent = BABFTPage
CopyBtn.Size = UDim2.new(0, 220, 0, 35)
CopyBtn.BackgroundColor3 = Color3.fromRGB(55, 90, 140)
CopyBtn.Font = Enum.Font.SourceSansBold
CopyBtn.Text = "Копировать настройки построек"
CopyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CopyBtn.TextSize = 15
CopyBtn.MouseButton1Click:Connect(function() CopyBABFTBuilds() end)

CreateToggle(BABFTPage, "Быстрый автофарм 105 золота (Летающий)", false, function(state) Options.BabftFarm = state end)

------------------------------------------------------------------------
-- ЛОГИКА SPEED & NOCLIP
------------------------------------------------------------------------
game:GetService("RunService").Stepped:Connect(function()
    if Options.NoclipEnabled and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

CreateInput(SpeedPage, "Скорость (Дефолт: 16)", function(value)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = value
    end
end)
CreateInput(SpeedPage, "Прыжок (Дефолт: 50)", function(value)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        hum.JumpPower = value
        hum.UseJumpPower = true
    end
end)
CreateToggle(SpeedPage, "Включить Ноклип (Сквозь стены)", false, function(state) Options.NoclipEnabled = state end)

------------------------------------------------------------------------
-- АВТО-АИМБОТ
------------------------------------------------------------------------
local Camera = workspace.CurrentCamera
local FovCircle = Drawing.new("Circle")
FovCircle.Color = Color3.fromRGB(255, 255, 255)
FovCircle.Thickness = 1
FovCircle.NumSides = 64
FovCircle.Radius = Options.FovRadius
FovCircle.Filled = false
FovCircle.Visible = false

game:GetService("RunService").RenderStepped:Connect(function() FovCircle.Position = Camera.ViewportSize / 2 end)

local function IsVisible(targetPart)
    if not LocalPlayer.Character then return false end
    local origin = Camera.CFrame.Position
    local destination = targetPart.Position
    local direction = destination - origin
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, targetPart.Parent}
    raycastParams.IgnoreWater = true
    local result = workspace:Raycast(origin, direction, raycastParams)
    return result == nil
end

local function GetClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = Options.FovRadius
    local screenCenter = Camera.ViewportSize / 2

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 and player.Character:FindFirstChild("Head") then
            local head = player.Character.Head
            if IsVisible(head) then
                local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                    if distance < shortestDistance then
                        closestPlayer = player
                        shortestDistance = distance
                    end
                end
            end
        end
    end
    return closestPlayer
end

game:GetService("RunService").RenderStepped:Connect(function()
    if Options.AimbotEnabled then
        local target = GetClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            local targetCFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Options.AimSmoothness)
        end
    end
end)

CreateToggle(AimbotPage, "Авто-Аимбот", false, function(state) Options.AimbotEnabled = state end)
CreateToggle(AimbotPage, "Показать Круг FOV", false, function(state) Options.FovCircleEnabled = state; FovCircle.Visible = state end)
CreateInput(AimbotPage, "Радиус круга FOV (Дефолт: 120)", function(value) Options.FovRadius = value; FovCircle.Radius = value end)
CreateInput(AimbotPage, "Скорость наводки (От 0.05 до 1.0)", function(value) Options.AimSmoothness = math.clamp(value, 0.01, 1) end)

------------------------------------------------------------------------
-- НАСТРОЙКИ И ЧЕЛОВЕК (ОСТАЛЬНОЙ КОНТЕНТ)
------------------------------------------------------------------------
CreateToggle(HumanPage, "ESP Боксы", false, function(state) Options.EspBoxEnabled = state end)
CreateToggle(HumanPage, "ESP Ники", false, function(state) Options.EspNamesEnabled = state end)
CreateToggle(HumanPage, "ESP По всей карте", false, function(state) Options.EspInfiniteRange = state end)

CreateToggle(MM2Page, "ESP Ролей (Мардер/Шериф)", false, function(state) Options.Mm2EspEnabled = state end)
CreateToggle(MM2Page, "ESP Упавшего пистолета", false, function(state) Options.Mm2GunEsp = state end)
CreateToggle(MM2Page, "Автоподбор пистолета (ТП)", false, function(state) Options.Mm2AutoPickup = state end)
CreateToggle(MM2Page, "Автофарм монет", false, function(state) Options.Mm2Autofarm = state end)
CreateToggle(MM2Page, "Флинг Убийцы (Убить его)", false, function(state) Options.FlingMurderer = state end)
CreateToggle(MM2Page, "Флинг Шерифа (Убить его)", false, function(state) Options.FlingSheriff = state end)

CreateToggle(SettingsPage, "Анти-Кик защита (Обход)", true, function(state) Options.AntiKickEnabled = state end)

local function CreateColorBtn(color, name)
    local btn = Instance.new("TextButton")
    btn.Parent = SettingsPage
    btn.Size = UDim2.new(0, 150, 0, 30)
    btn.BackgroundColor3 = color
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.MouseButton1Click:Connect(function() Options.EspColor = color end)
end

CreateColorBtn(Color3.fromRGB(255, 0, 0), "Красный ESP")
CreateColorBtn(Color3.fromRGB(0, 255, 0), "Зеленый ESP")
CreateColorBtn(Color3.fromRGB(0, 160, 255), "Синий ESP")

local CloseButton = Instance.new("TextButton")
CloseButton.Parent = SettingsPage
CloseButton.Size = UDim2.new(0, 220, 0, 35)
CloseButton.BackgroundColor3 = Color3.fromRGB(120, 40, 40)
CloseButton.Text = "Удалить чит полностью"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.Font = Enum.Font.SourceSansBold

CloseButton.MouseButton1Click:Connect(function()
    FovCircle:Destroy()
    ScreenGui:Destroy()
end)
