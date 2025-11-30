-- ReplayController.lua
local ReplayController = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

ReplayController.IsPlaying = false
ReplayController.CurrentReplay = nil
ReplayController.CurrentFrame = 1
ReplayController.PlaybackSpeed = 1
ReplayController.IsReversed = false

function ReplayController:PlayRecord(recordId, dataRecorder)
    local record = dataRecorder:GetRecord(recordId)
    if not record then
        warn("Record not found: " .. tostring(recordId))
        return
    end
    
    self:Stop()
    
    self.CurrentReplay = record
    self.CurrentFrame = 1
    self.IsPlaying = true
    self.IsReversed = false
    
    self:CreateReplayCharacter(record)
    self:StartPlayback()
    
    print("Playing record: " .. record.PlayerName)
end

function ReplayController:CreateReplayCharacter(record)
    local dummy = Instance.new("Model")
    dummy.Name = "Replay_" .. record.PlayerName
    
    for partName, partData in pairs(record.CharacterData.Appearance) do
        local part = Instance.new("Part")
        part.Name = partName
        part.Size = partData.Size
        part.Color = partData.Color
        part.Material = partData.Material
        part.Anchored = true
        part.CanCollide = false
        part.Transparency = 0.3
        part.Parent = dummy
    end
    
    dummy.Parent = workspace
    self.ReplayCharacter = dummy
end

function ReplayController:StartPlayback()
    self.PlaybackConnection = RunService.Heartbeat:Connect(function(deltaTime)
        if self.IsPlaying and self.CurrentReplay then
            self:UpdateFrame()
        end
    end)
end

function ReplayController:UpdateFrame()
    local frames = self.CurrentReplay.Frames
    if #frames == 0 then return end
    
    if self.IsReversed then
        self.CurrentFrame = self.CurrentFrame - (1 * self.PlaybackSpeed)
        if self.CurrentFrame < 1 then
            self.CurrentFrame = #frames
        end
    else
        self.CurrentFrame = self.CurrentFrame + (1 * self.PlaybackSpeed)
        if self.CurrentFrame > #frames then
            self.CurrentFrame = 1
        end
    end
    
    local frameIndex = math.floor(self.CurrentFrame)
    if frameIndex >= 1 and frameIndex <= #frames then
        self:ApplyFrameData(frames[frameIndex])
    end
end

function ReplayController:ApplyFrameData(frame)
    if not self.ReplayCharacter or not frame then return end
    
    self.ReplayCharacter:PivotTo(frame.CFrame)
    
    for partName, partData in pairs(frame.Parts) do
        local part = self.ReplayCharacter:FindFirstChild(partName)
        if part then
            part.CFrame = partData.CFrame
        end
    end
end

function ReplayController:Pause()
    self.IsPlaying = false
end

function ReplayController:Resume()
    self.IsPlaying = true
end

function ReplayController:Stop()
    self.IsPlaying = false
    self.CurrentReplay = nil
    self.CurrentFrame = 1
    
    if self.PlaybackConnection then
        self.PlaybackConnection:Disconnect()
        self.PlaybackConnection = nil
    end
    
    if self.ReplayCharacter then
        self.ReplayCharacter:Destroy()
        self.ReplayCharacter = nil
    end
end

function ReplayController:SetSpeed(speed)
    self.PlaybackSpeed = math.clamp(speed, 0.1, 5)
end

function ReplayController:Reverse()
    self.IsReversed = not self.IsReversed
end

function ReplayController:Seek(frameNumber)
    if not self.CurrentReplay then return end
    
    frameNumber = math.clamp(frameNumber, 1, #self.CurrentReplay.Frames)
    self.CurrentFrame = frameNumber
    self:ApplyFrameData(self.CurrentReplay.Frames[frameNumber])
end

function ReplayController:GetCurrentProgress()
    if not self.CurrentReplay then return 0, 0 end
    return math.floor(self.CurrentFrame), #self.CurrentReplay.Frames
end

return ReplayController