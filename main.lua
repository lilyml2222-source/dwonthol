-- Simpan sebagai main.lua
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Load modules
local DataRecorder = loadstring(game:HttpGet("https://raw.githubusercontent.com/libym1222/dwonthol/main/DataRecorder.lua"))()
local ReplayController = loadstring(game:HttpGet("https://raw.githubusercontent.com/libym1222/dwonthol/main/ReplayController.lua"))()

-- Initialize system
local function initializeReplaySystem()
    local startRecordingEvent = Instance.new("RemoteEvent")
    startRecordingEvent.Name = "StartRecording"
    startRecordingEvent.Parent = ReplicatedStorage

    local stopRecordingEvent = Instance.new("RemoteEvent")
    stopRecordingEvent.Name = "StopRecording"
    stopRecordingEvent.Parent = ReplicatedStorage

    local playRecordingEvent = Instance.new("RemoteEvent")
    playRecordingEvent.Name = "PlayRecording"
    playRecordingEvent.Parent = ReplicatedStorage

    -- Server-side handlers
    startRecordingEvent.OnServerEvent:Connect(function(player)
        DataRecorder:StartRecording(player)
    end)

    stopRecordingEvent.OnServerEvent:Connect(function(player)
        DataRecorder:StopRecording()
    end)

    playRecordingEvent.OnServerEvent:Connect(function(player, recordId)
        ReplayController:PlayRecord(recordId, DataRecorder)
    end)

    print("Replay System Initialized!")
end

initializeReplaySystem()

return {
    DataRecorder = DataRecorder,
    ReplayController = ReplayController
}