-- ═══════════════════════════════════════════════════════
--  УНИВЕРСАЛЬНЫЙ NoClip с GUI и сохранением после смерти
--  Работает в любом исполнителе (Executor)
-- ═══════════════════════════════════════════════════════

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- Ожидаем появления PlayerGui
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Создаём основной GUI (ScreenGui)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NoclipController"
screenGui.ResetOnSpawn = false   -- Чтобы GUI не исчезал при смерти
screenGui.Parent = PlayerGui

-- Окно (Frame)
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 220, 0, 110)
frame.Position = UDim2.new(0.5, -110, 0.5, -55)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
frame.BackgroundTransparency = 0.15
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.Position = UDim2.new(0, 0, 0, 5)
title.BackgroundTransparency = 1
title.Text = "✈ NoClip Control"
title.TextColor3 = Color3.fromRGB(200, 220, 255)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.Parent = frame

-- Кнопка "Включить" (зелёная)
local enableBtn = Instance.new("TextButton")
enableBtn.Size = UDim2.new(0, 90, 0, 32)
enableBtn.Position = UDim2.new(0, 10, 0, 45)
enableBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
enableBtn.Text = "ВКЛЮЧИТЬ"
enableBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
enableBtn.TextSize = 14
enableBtn.Font = Enum.Font.GothamBold
enableBtn.BorderSizePixel = 0
enableBtn.Parent = frame

-- Кнопка "Выключить" (красная)
local disableBtn = Instance.new("TextButton")
disableBtn.Size = UDim2.new(0, 90, 0, 32)
disableBtn.Position = UDim2.new(1, -100, 0, 45)
disableBtn.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
disableBtn.Text = "ВЫКЛЮЧИТЬ"
disableBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
disableBtn.TextSize = 14
disableBtn.Font = Enum.Font.GothamBold
disableBtn.BorderSizePixel = 0
disableBtn.Parent = frame

-- ─── Состояние и переменные ──────────────────────────────
local noclipActive = false
local noclipConnection = nil
local currentCharacter = nil

-- ─── Функция включения NoClip ─────────────────────────────
local function enableNoclip(character)
    if not character then return end
    currentCharacter = character
    noclipActive = true

    -- Отключаем коллизию у всех частей
    local function disableCollision(part)
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end

    -- Проходим по всем потомкам
    for _, part in ipairs(character:GetDescendants()) do
        disableCollision(part)
    end

    -- Подписываемся на новые части (например, при одевании аксессуаров)
    character.DescendantAdded:Connect(disableCollision)

    -- Постоянный контроль (защита от сброса коллизии)
    noclipConnection = game:GetService("RunService").Stepped:Connect(function()
        if noclipActive and currentCharacter and currentCharacter.Parent then
            for _, part in ipairs(currentCharacter:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end)
end

-- ─── Функция выключения NoClip ────────────────────────────
local function disableNoclip()
    noclipActive = false
    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end
    -- Возвращаем коллизию (по желанию)
    if currentCharacter and currentCharacter.Parent then
        for _, part in ipairs(currentCharacter:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end
end

-- ─── Обработка появления / перерождения персонажа ─────────
local function onCharacterAdded(character)
    -- Если NoClip уже был включён – применяем к новому персонажу
    if noclipActive then
        enableNoclip(character)
    else
        currentCharacter = character
    end
end

-- Подписываемся на событие смены персонажа
LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

-- Если персонаж уже существует – применяем логику
if LocalPlayer.Character then
    onCharacterAdded(LocalPlayer.Character)
end

-- ─── Привязка кнопок ──────────────────────────────────────
enableBtn.MouseButton1Click:Connect(function()
    local character = LocalPlayer.Character
    if character then
        enableNoclip(character)
    else
        warn("Персонаж не найден")
    end
end)

disableBtn.MouseButton1Click:Connect(function()
    disableNoclip()
end)
