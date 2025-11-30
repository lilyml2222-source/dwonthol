-- DataRecorder.lua
local DataRecorder = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

DataRecorder.Records = {}
DataRecorder.IsRecording = false
DataRecorder.CurrentRecord = nil
DataRecorder.RecordInterval = 0.033

function DataRecorder:StartRecording(player)
    if self.IsRecording then return end
    
    local character = player.Character
    if not character then
        player.CharacterAdded:Wait()
        character = player.Character
    end
    
    local humanoid = character:WaitForChild("Humanoid")
    
    self.CurrentRecord = {
        PlayerName = player.Name,
        UserId = player.UserId,
        StartTime = os.time(),
        Frames = {},
        CharacterData = {}
    }
    
    self.IsRecording = true
    self:SetupCharacterSnapshot(character)
    
    coroutine.wrap(function()
        while self.IsRecording and self.CurrentRecord do
            self:RecordFrame(character, humanoid)
            wait(self.RecordInterval)
        end
    end)()
    
    print("Started recording for " .. player.Name)
end

function DataRecorder:SetupCharacterSnapshot(character)
    self.CurrentRecord.CharacterData = {
        Appearance = self:GetCharacterAppearance(character)
    }
end

function DataRecorder:GetCharacterAppearance(character)
    local appearance = {}
    
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            appearance[part.Name] = {
                Size = part.Size,
                Color = part.Color,
                Material = part.Material
            }
        end
    end
    
    return appearance
end

function DataRecorder:RecordFrame(character, humanoid)
    if not character or not humanoid then return end
    
    local frame = {
        Timestamp = os.clock(),
        Position = character:GetPivot().Position,
        CFrame = character:GetPivot(),
        HumanoidState = humanoid:GetState().Value,
        MoveDirection = humanoid.MoveDirection
    }
    
    frame.Parts = {}
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            frame.Parts[part.Name] = {
                Position = part.Position,
                CFrame = part.CFrame,
                Orientation = part.Orientation
            }
        end
    end
    
    table.insert(self.CurrentRecord.Frames, frame)
end

function DataRecorder:StopRecording()
    if not self.IsRecording then return nil end
    
    self.IsRecording = false
    
    if self.CurrentRecord then
        self.CurrentRecord.EndTime = os.time()
        self.CurrentRecord.Duration = os.clock() - self.CurrentRecord.StartTime
        table.insert(self.Records, self.CurrentRecord)
        
        local recordId = #self.Records
        print("Stopped recording. Total frames: " .. #self.CurrentRecord.Frames)
        return recordId
    end
    
    return nil
end

function DataRecorder:GetRecord(recordId)
    return self.Records[recordId]
end

function DataRecorder:GetAllRecords()
    return self.Records
end

function DataRecorder:ClearRecords()
    self.Records = {}
end

return DataRecorder