local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

-- Настройки
local frameColor = Color3.fromRGB(0, 200, 255) -- Голубой цвет рамки
local textColor = Color3.white
local fontSize = 14
local cornerRadius = 5
local padding = 6

-- Создание GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "OccupantStatusGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local statusFrame = Instance.new("Frame")
statusFrame.Size = UDim2.new(0, 0, 0, 30) -- Размер будет вычислен динамически
statusFrame.Position = UDim2.new(1, -10, 0, 10) -- Правый верхний угол
statusFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
statusFrame.BorderSizePixel = 0
statusFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, cornerRadius)
corner.Parent = statusFrame

local border = Instance.new("UIStroke")
border.Color = frameColor
border.Thickness = 2
border.Parent = statusFrame

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -12, 1, -12)
label.Position = UDim2.new(0, 6, 0, 6)
label.BackgroundTransparency = 1
label.TextColor3 = textColor
label.TextSize = fontSize
label.Font = Enum.Font.GothamBold
label.Text = "Проверка..."
label.TextXAlignment = Enum.TextXAlignment.Left
label.Parent = statusFrame

-- Функция для обновления текста и размера
local function updateStatus(isInOccupant)
	local statusText = isInOccupant and "В Оккупе: Да" or "В Оккупе: Нет"
	label.Text = statusText
	
	-- Вычисляем ширину текста
	local textMetrics = TextService:GetTextSize(label.Text, label.TextSize, label.Font, Vector2.new(math.huge, 100))
	statusFrame.Size = UDim2.new(0, textMetrics.X + label.Position.X.Offset + label.Size.X.Offset, 0, 30)
end

-- Проверка на наличие в Оккупе (базовая логика, зависит от версии игры)
-- В Adopt Me статус часто хранится в Leaderstats или RemoteEvents, здесь проверяем наличие конкретного объекта
local function checkOccupant()
	local isInOccupant = false
	
	-- Пример проверки: если у игрока есть лидерстат "Occupant" или он находится в зоне, помеченной как Occupant
	-- Для точности нужно знать актуальную структуру данных Adopt Me на данный момент.
	-- Ниже приведен наиболее универсальный способ через проверку RemoteEvent или Leaderstats, если они доступны.
	
	-- Метод 1: Проверка через Leaderstats (если игра обновляет их)
	if LocalPlayer:FindFirstChild("leaderstats") then
		if LocalPlayer.leaderstats:FindFirstChild("Occupant") then
			isInOccupant = true
		end
	end
	
	-- Метод 2: Проверка через Workspace (если игрок внутри части с названием Occupant)
	-- Это менее надежно, но работает если нет лидерстатов
	if not isInOccupant then
		local character = LocalPlayer.Character
		if character and character:FindFirstChild("HumanoidRootPart") then
			local rootPart = character.HumanoidRootPart
			-- Ищем часть с названием "Occupant" или подобным в Workspace
			local workspaceOccupant = workspace:FindFirstChild("OccupantZone") or workspace:FindFirstChild("Occupant")
			if workspaceOccupant and workspaceOccupant:IsA("BasePart") then
				isInOccupant = workspaceOccupant:FindFirstChild(rootPart)
			end
		end
	end
	
	updateStatus(isInOccupant)
end

-- Запуск проверки
checkOccupant()

-- Обновление в реальном времени
RunService.Heartbeat:Connect(function()
	checkOccupant()
end)

-- Дополнительная проверка при входе в трейд (опционально, если трейд вызывает событие)
-- Здесь можно добавить слушатель RemoteEvent, если он известен (например "TradeStarted")
