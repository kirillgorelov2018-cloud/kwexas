local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

-- Настройки
local frameColor = Color3.fromRGB(0, 200, 255) -- Голубой цвет рамки
local textColor = Color3.fromRGB(255, 255, 255)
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
statusFrame.Size = UDim2.new(0, 100, 0, 30)
statusFrame.AnchorPoint = Vector2.new(1, 0) -- Привязка к правому верхнему углу
statusFrame.Position = UDim2.new(1, -10, 0, 10)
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
label.Size = UDim2.new(1, -padding * 2, 1, -padding * 2)
label.Position = UDim2.new(0, padding, 0, padding)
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
	
	-- Вычисляем ширину текста с учётом отступов по бокам
	local textMetrics = TextService:GetTextSize(label.Text, label.TextSize, label.Font, Vector2.new(math.huge, 100))
	statusFrame.Size = UDim2.new(0, textMetrics.X + (padding * 2) + 4, 0, 30)
end

-- Проверка на наличие в Оккупе
local function checkOccupant()
	local isInOccupant = false
	
	-- Метод 1: Проверка через Leaderstats
	if LocalPlayer:FindFirstChild("leaderstats") then
		if LocalPlayer.leaderstats:FindFirstChild("Occupant") then
			isInOccupant = true
		end
	end
	
	-- Метод 2: Проверка через Workspace
	if not isInOccupant then
		local character = LocalPlayer.Character
		if character and character:FindFirstChild("HumanoidRootPart") then
			local rootPart = character.HumanoidRootPart
			local workspaceOccupant = workspace:FindFirstChild("OccupantZone") or workspace:FindFirstChild("Occupant")
			if workspaceOccupant and workspaceOccupant:IsA("BasePart") then
				isInOccupant = workspaceOccupant:FindFirstChild(rootPart.Name) ~= nil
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

