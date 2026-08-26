-- TSBG - Void Bringer (Smart Counter Check & Void Kill)
-- Tối ưu hóa riêng cho Delta Executor

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer

-- Cấp quyền GUI an toàn
local function GetSafeParent()
    local parent
    if gethui then pcall(function() parent = gethui() end) end
    if not parent then parent = game:GetService("CoreGui") end
    if not parent then parent = LocalPlayer:WaitForChild("PlayerGui") end
    return parent
end

local TargetParent = GetSafeParent()
if TargetParent:FindFirstChild("TSBGVoidHub") then
    TargetParent.TSBGVoidHub:Destroy()
end

-- Tạo Giao Diện Control
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TSBGVoidHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = TargetParent

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 220, 0, 140)
MainFrame.Position = UDim2.new(0.05, 0, 0.35, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 10, 20)
MainFrame.Active = true
MainFrame.Draggable = true

local FrameCorner = Instance.new("UICorner", MainFrame) FrameCorner.CornerRadius = UDim.new(0, 8)
local FrameStroke = Instance.new("UIStroke", MainFrame) FrameStroke.Color = Color3.fromRGB(255, 0, 70) FrameStroke.Thickness = 2

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Text = "☠️ TWIN FANGS VOID KILL"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 11

local KillBtn = Instance.new("TextButton", MainFrame)
KillBtn.Size = UDim2.new(0.9, 0, 0, 40)
KillBtn.Position = UDim2.new(0.05, 0, 0.28, 0)
KillBtn.BackgroundColor3 = Color3.fromRGB(180, 20, 60)
KillBtn.Text = "GOM + THẢ VOID (LỌC COUNTER)"
KillBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
KillBtn.Font = Enum.Font.GothamBold
KillBtn.TextSize = 9
Instance.new("UICorner", KillBtn).CornerRadius = UDim.new(0, 6)

local StatusLabel = Instance.new("TextLabel", MainFrame)
StatusLabel.Size = UDim2.new(0.9, 0, 0, 30)
StatusLabel.Position = UDim2.new(0.05, 0, 0.68, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Trạng thái: Sẵn sàng"
StatusLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 10

-- Kiểm tra xem đối phương có đang bật Counter (Saitama / Garou) hay không
local function IsCountering(player)
    if not player.Character then return false end
    local char = player.Character
    
    -- Kiểm tra các Folder/Value chứa trạng thái Counter trong TSBG
    if char:FindFirstChild("Counter") or char:FindFirstChild("Countering") or char:FindFirstChild("IsCountering") then
        return true
    end
    
    -- Kiểm tra Animation Counter đặc trưng của Saitama
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid:FindFirstChild("Animator") then
        for _, track in pairs(humanoid.Animator:GetPlayingAnimationTracks()) do
            local animId = track.Animation.AnimationId
            -- Bỏ qua nếu có chứa ID hoặc tên animation counter
            if string.find(string.lower(track.Name), "counter") then
                return true
            end
        end
    end
    
    return false
end

-- Logic Gom và Thả Void
local isExecuting = false

local function ExecuteVoidBring()
    local myChar = LocalPlayer.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return end

    -- Tọa độ Void (Dưới mặt đất - 500 studs)
    local voidCFrame = CFrame.new(myChar.HumanoidRootPart.Position.X, -500, myChar.HumanoidRootPart.Position.Z)
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            -- Chỉ kéo người KHÔNG bật Counter
            if not IsCountering(player) then
                pcall(function()
                    local targetRoot = player.Character.HumanoidRootPart
                    targetRoot.CFrame = voidCFrame
                    targetRoot.Velocity = Vector3.new(0, -100, 0) -- Ép văng xuống vực
                end)
            end
        end
    end
end

KillBtn.MouseButton1Click:Connect(function()
    if isExecuting then return end
    isExecuting = true
    StatusLabel.Text = "Trạng thái: Đang xả chiêu + Thả Void..."
    StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 50)

    -- Bấm phím số 2 (Kích hoạt Twin Fangs)
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Two, false, game)
    task.wait(0.05)
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Two, false, game)

    -- Gom và kéo liên tục xuống Void trong thời gian thực thi chiêu (2 giây)
    local startTime = tick()
    local connection
    connection = RunService.Heartbeat:Connect(function()
        if tick() - startTime < 2 then
            ExecuteVoidBring()
        else
            connection:Disconnect()
            isExecuting = false
            StatusLabel.Text = "Trạng thái: Sẵn sàng"
            StatusLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
        end
    end)
end)
