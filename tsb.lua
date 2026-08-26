-- TSBG - Martial Artist (Instant Bring Dummy + Fast Ult + Void Kill)
-- Tối ưu hóa gom Dummy tức thời trong 1 frame để tích nộ cực nhanh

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
if TargetParent:FindFirstChild("InstantDummyVoidHub") then
    TargetParent.InstantDummyVoidHub:Destroy()
end

-- Tạo Giao Diện UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "InstantDummyVoidHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = TargetParent

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 240, 0, 140)
MainFrame.Position = UDim2.new(0.05, 0, 0.35, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 10, 20)
MainFrame.Active = true
MainFrame.Draggable = true

local FrameCorner = Instance.new("UICorner", MainFrame) FrameCorner.CornerRadius = UDim.new(0, 8)
local FrameStroke = Instance.new("UIStroke", MainFrame) FrameStroke.Color = Color3.fromRGB(0, 255, 170) FrameStroke.Thickness = 2

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Text = "⚡ INSTANT DUMMY BRING & VOID"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 10

local ComboBtn = Instance.new("TextButton", MainFrame)
ComboBtn.Size = UDim2.new(0.9, 0, 0, 40)
ComboBtn.Position = UDim2.new(0.05, 0, 0.28, 0)
ComboBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 120)
ComboBtn.Text = "GOM DUMMY SIÊU TỐC + FULL COMBO"
ComboBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ComboBtn.Font = Enum.Font.GothamBold
ComboBtn.TextSize = 9
Instance.new("UICorner", ComboBtn).CornerRadius = UDim.new(0, 6)

local StatusLabel = Instance.new("TextLabel", MainFrame)
StatusLabel.Size = UDim2.new(0.9, 0, 0, 30)
StatusLabel.Position = UDim2.new(0.05, 0, 0.68, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Trạng thái: Sẵn sàng"
StatusLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 9

-- 1. Lọc người chơi dùng Counter
local function IsCountering(player)
    if not player.Character then return false end
    local char = player.Character
    
    if char:FindFirstChild("Counter") or char:FindFirstChild("Countering") or char:FindFirstChild("IsCountering") then
        return true
    end
    
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid:FindFirstChild("Animator") then
        for _, track in pairs(humanoid.Animator:GetPlayingAnimationTracks()) do
            if string.find(string.lower(track.Name), "counter") then
                return true
            end
        end
    end
    return false
end

-- 2. Kiểm tra trạng thái Nộ
local function IsAwakened()
    local char = LocalPlayer.Character
    if not char then return false end
    
    if char:FindFirstChild("Awakening") or char:FindFirstChild("Mode") or char:FindFirstChild("Awakened") then
        return true
    end
    
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    if playerGui and playerGui:FindFirstChild("ScreenGui") then
        local bar = playerGui.ScreenGui:FindFirstChild("MagicHealth") or playerGui.ScreenGui:FindFirstChild("AwakeningBar")
        if bar and bar.Visible then
            return true
        end
    end
    return false
end

-- 3. GOM DUMMY TRONG CHỚP MẮT (Hút tất cả Dummy ở xa về trong 1 Frame)
local function InstantBringDummies()
    local myChar = LocalPlayer.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return end
    local targetCFrame = myChar.HumanoidRootPart.CFrame * CFrame.new(0, 0, -3.5)

    for _, obj in pairs(workspace:GetChildren()) do
        -- Lọc tất cả Model có Humanoid không phải người chơi thực (Dummy/NPC)
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and not Players:GetPlayerFromCharacter(obj) then
            local dummyRoot = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso")
            if dummyRoot then
                pcall(function()
                    dummyRoot.CFrame = targetCFrame
                    dummyRoot.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    dummyRoot.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                end)
            end
        end
    end
end

-- 4. Vòng lặp Gom Dummy liên tục + Đánh M1 tích Nộ & Bấm G
local function FastChargeAwakening()
    StatusLabel.Text = "Trạng thái: Gom Dummy tích Nộ..."
    StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    
    while not IsAwakened() do
        -- Kéo dính tất cả Dummy ở xa về đúng 1 điểm trước mặt trong chớp mắt
        InstantBringDummies()
        
        -- Bấm phím G (Kích hoạt Nộ ngay khi vừa đủ)
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.G, false, game)
        task.wait(0.01)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.G, false, game)
        
        -- Spam đòn M1 để đánh trúng cụm Dummy gom sẵn
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
        task.wait(0.01)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
        
        task.wait(0.08) -- Tốc độ nhấp đòn cực nhanh
    end
    
    StatusLabel.Text = "Trạng thái: Đã biến hình Nộ!"
    StatusLabel.TextColor3 = Color3.fromRGB(0, 255, 170)
    task.wait(0.3)
end

-- 5. Gom Người Chơi & Thả Void (Chiêu 2 Twin Fangs Nộ)
local isExecuting = false

local function ExecuteVoidCombo()
    local myChar = LocalPlayer.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return end
    local myRoot = myChar.HumanoidRootPart
    local originalCFrame = myRoot.CFrame

    -- Kích hoạt Chiêu 2 (Twin Fangs Dạng Nộ)
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Two, false, game)
    task.wait(0.03)
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Two, false, game)

    -- GOM NGƯỜI CHƠI TRONG CHỚP MẮT (0.6s đầu để Hitbox bắt trọn)
    StatusLabel.Text = "Trạng thái: Gom người chơi..."
    StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    
    local bringEndTime = tick() + 0.6
    local targetVictims = {}

    while tick() < bringEndTime do
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                if not IsCountering(player) then
                    pcall(function()
                        local victimRoot = player.Character.HumanoidRootPart
                        -- Hút người chơi về vị trí gom
                        victimRoot.CFrame = originalCFrame * CFrame.new(0, 0, -3.5)
                        victimRoot.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                        
                        if not table.find(targetVictims, player) then
                            table.insert(targetVictims, player)
                        end
                    end)
                end
            end
        end
        RunService.Heartbeat:Wait()
    end

    -- THẢ VOID TỚI HẾT CHIÊU (~1.9s)
    StatusLabel.Text = "Trạng thái: Đang thả Void..."
    StatusLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
    
    local voidCFrame = CFrame.new(originalCFrame.Position.X, -500, originalCFrame.Position.Z)
    local skillEndTime = tick() + 1.9

    while tick() < skillEndTime do
        myRoot.CFrame = voidCFrame
        for _, player in pairs(targetVictims) do
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                pcall(function()
                    local victimRoot = player.Character.HumanoidRootPart
                    victimRoot.CFrame = voidCFrame * CFrame.new(0, 0, -3.5)
                    victimRoot.AssemblyLinearVelocity = Vector3.new(0, -150, 0)
                end)
            end
        end
        RunService.Heartbeat:Wait()
    end

    -- Trở về vị trí ban đầu
    myRoot.CFrame = originalCFrame
end

ComboBtn.MouseButton1Click:Connect(function()
    if isExecuting then return end
    isExecuting = true
    
    -- Bước 1: Gom Dummy tích nộ tốc độ cao (nếu chưa Awakening)
    if not IsAwakened() then
        FastChargeAwakening()
    end
    
    -- Bước 2: Gom người chơi và thả Void
    ExecuteVoidCombo()
    
    isExecuting = false
    StatusLabel.Text = "Trạng thái: Sẵn sàng"
    StatusLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
end)
