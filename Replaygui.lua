-- ReplayGUI.lua
local Players = game:GetService("Players")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Load modules
local DataRecorder = loadstring(game:HttpGet("https://raw.githubusercontent.com/libym1222/dwonthol/main/DataRecorder.lua"))()
local ReplayController = loadstring(game:HttpGet("https://raw.githubusercontent.com/libym1222/dwonthol/main/ReplayController.lua"))()

-- Create GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ReplayGUI"
screenGui.Parent = PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 350, 0, 250)
mainFrame.Position = UDim2.new(0, 10, 1, -260)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = mainFrame

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
title.Text = "🎥 Replay System"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 16
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 8)
titleCorner.Parent = title

-- Control buttons
local buttonContainer = Instance.new("Frame")
buttonContainer.Size = UDim2.new(1, -20, 0, 40)
buttonContainer.Position = UDim2.new(0, 10, 0, 40)
buttonContainer.BackgroundTransparency = 1
buttonContainer.Parent = mainFrame

local function createButton(text, x, y, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 80, 0, 30)
    button.Position = UDim2.new(0, x, 0, y)
    button.Text = text
    button.BackgroundColor3 = color or Color3.fromRGB(60, 60, 60)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 12
    button.Font = Enum.Font.Gotham
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button
    
    return button
end

local function createSmallButton(text, x, y)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 70, 0, 25)
    button.Position = UDim2.new(0, x, 0, y)
    button.Text = text
    button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 11
    button.Font = Enum.Font.Gotham
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button
    
    return button
end

local recordButton = createButton("🔴 Record", 0, 0, Color3.fromRGB(255, 50, 50))
recordButton.Parent = buttonContainer

local stopButton = createButton("⏹️ Stop", 90, 0, Color3.fromRGB(100, 100, 100))
stopButton.Parent = buttonContainer

local playButton = createButton("▶️ Play", 180, 0, Color3.fromRGB(50, 200, 50))
playButton.Parent = buttonContainer

-- Playback controls
local playbackContainer = Instance.new("Frame")
playbackContainer.Size = UDim2.new(1, -20, 0, 30)
playbackContainer.Position = UDim2.new(0, 10, 0, 90)
playbackContainer.BackgroundTransparency = 1
playbackContainer.Parent = mainFrame

local reverseButton = createSmallButton("⏪ Reverse", 0, 0)
reverseButton.Parent = playbackContainer

local speedDownButton = createSmallButton("➖ Slow", 80, 0)
speedDownButton.Parent = playbackContainer

local speedUpButton = createSmallButton("➕ Fast", 160, 0)
speedUpButton.Parent = playbackContainer

-- Progress bar
local progressContainer = Instance.new("Frame")
progressContainer.Size = UDim2.new(1, -20, 0, 40)
progressContainer.Position = UDim2.new(0, 10, 0, 130)
progressContainer.BackgroundTransparency = 1
progressContainer.Parent = mainFrame

local progressBar = Instance.new("Frame")
progressBar.Size = UDim2.new(1, 0, 0, 20)
progressBar.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
progressBar.Parent = progressContainer

local progressCorner = Instance.new("UICorner")
progressCorner.CornerRadius = UDim.new(0, 10)
progressCorner.Parent = progressBar

local progressFill = Instance.new("Frame")
progressFill.Size = UDim2.new(0, 0, 1, 0)
progressFill.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
progressFill.BorderSizePixel = 0
progressFill.Parent = progressBar

local progressFillCorner = Instance.new("UICorner")
progressFillCorner.CornerRadius = UDim.new(0, 10)
progressFillCorner.Parent = progressFill

local progressText = Instance.new("TextLabel")
progressText.Size = UDim2.new(1, 0, 0, 20)
progressText.Position = UDim2.new(0, 0, 0, 20)
progressText.BackgroundTransparency = 1
progressText.Text = "Ready to record"
progressText.TextColor3 = Color3.fromRGB(200, 200, 200)
progressText.TextSize = 12
progressText.Font = Enum.Font.Gotham
progressText.Parent = progressContainer

-- Records list
local recordsLabel = Instance.new("TextLabel")
recordsLabel.Size = UDim2.new(1, -20, 0, 20)
recordsLabel.Position = UDim2.new(0, 10, 0, 180)
recordsLabel.BackgroundTransparency = 1
recordsLabel.Text = "Records:"
recordsLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
recordsLabel.TextXAlignment = Enum.TextXAlignment.Left
recordsLabel.Font = Enum.Font.GothamBold
recordsLabel.Parent = mainFrame

local recordsScrolling = Instance.new("ScrollingFrame")
recordsScrolling.Size = UDim2.new(1, -20, 0, 40)
recordsScrolling.Position = UDim2.new(0, 10, 0, 200)
recordsScrolling.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
recordsScrolling.BorderSizePixel = 0
recordsScrolling.Parent = mainFrame

local recordsCorner = Instance.new("UICorner")
recordsCorner.CornerRadius = UDim.new(0, 6)
recordsCorner.Parent = recordsScrolling

-- Event handlers
local isRecording = false

recordButton.MouseButton1Click:Connect(function()
    if not isRecording then
        local startEvent = ReplicatedStorage:FindFirstChild("StartRecording")
        if startEvent then
            startEvent:FireServer()
        end
        
        recordButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
        recordButton.Text = "⏺️ Recording"
        isRecording = true
        progressText.Text = "Recording..."
    end
end)

stopButton.MouseButton1Click:Connect(function()
    if isRecording then
        local stopEvent = ReplicatedStorage:FindFirstChild("StopRecording")
        if stopEvent then
            stopEvent:FireServer()
        end
        
        recordButton.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
        recordButton.Text = "🔴 Record"
        isRecording = false
        progressText.Text = "Recording stopped"
        UpdateRecordsList()
    else
        ReplayController:Stop()
        progressText.Text = "Playback stopped"
    end
end)

playButton.MouseButton1Click:Connect(function()
    local records = DataRecorder:GetAllRecords()
    if #records > 0 then
        ReplayController:PlayRecord(#records, DataRecorder)
        progressText.Text = "Playing record..."
    else
        progressText.Text = "No records available"
    end
end)

reverseButton.MouseButton1Click:Connect(function()
    ReplayController:Reverse()
    progressText.Text = "Direction: " .. (ReplayController.IsReversed and "Reverse" or "Forward")
end)

speedUpButton.MouseButton1Click:Connect(function()
    ReplayController:SetSpeed(ReplayController.PlaybackSpeed + 0.5)
end)

speedDownButton.MouseButton1Click:Connect(function()
    ReplayController:SetSpeed(ReplayController.PlaybackSpeed - 0.5)
end)

function UpdateRecordsList()
    local records = DataRecorder:GetAllRecords()
    
    recordsScrolling:ClearAllChildren()
    
    for i, record in ipairs(records) do
        local recordButton = Instance.new("TextButton")
        recordButton.Size = UDim2.new(1, -10, 0, 20)
        recordButton.Position = UDim2.new(0, 5, 0, (i-1)*25)
        recordButton.Text = record.PlayerName .. " - " .. math.floor(record.Duration) .. "s"
        recordButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        recordButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        recordButton.TextSize = 10
        recordButton.Font = Enum.Font.Gotham
        recordButton.Parent = recordsScrolling
        
        recordButton.MouseButton1Click:Connect(function()
            ReplayController:PlayRecord(i, DataRecorder)
            progressText.Text = "Playing: " .. record.PlayerName
        end)
    end
    
    recordsScrolling.CanvasSize = UDim2.new(0, 0, 0, math.max(#records * 25, 40))
end

-- Update progress bar
RunService.Heartbeat:Connect(function()
    local current, total = ReplayController:GetCurrentProgress()
    
    if total > 0 then
        local progress = current / total
        progressFill.Size = UDim2.new(progress, 0, 1, 0)
        
        if ReplayController.IsPlaying then
            progressText.Text = string.format("Playing: %d/%d (%.1fx) %s", 
                current, total, ReplayController.PlaybackSpeed,
                ReplayController.IsReversed and "⏪" or "▶️")
        end
    end
end)

-- Initial update
UpdateRecordsList()