-- ==========================================
-- CẤU HÌNH FAST ATTACK
-- ==========================================
_G.FastAttack = true        -- Mặc định bật
_G.AttackDistance = 250     -- Tầm xa
_G.SpamSpeed = 5            -- Tốc độ spam (2-3 là ổn định nhất)

-- ==========================================
-- PHẦN TẠO GUI (NÚT BẬT TẮT)
-- ==========================================
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Player = Players.LocalPlayer

-- Xóa GUI cũ nếu đã tồn tại (để tránh bị trùng nút khi chạy lại script)
if CoreGui:FindFirstChild("FastAttackGUI") then
    CoreGui.FastAttackGUI:Destroy()
elseif Player.PlayerGui:FindFirstChild("FastAttackGUI") then
    Player.PlayerGui.FastAttackGUI:Destroy()
end

-- Tạo ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FastAttackGUI"
-- Ưu tiên đưa vào CoreGui (để không bị reset khi chết), nếu không được thì đưa vào PlayerGui
if pcall(function() ScreenGui.Parent = CoreGui end) then
    ScreenGui.Parent = CoreGui
else
    ScreenGui.Parent = Player.PlayerGui
end

-- Tạo Nút Bấm
local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ToggleButton"
ToggleButton.Parent = ScreenGui
ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 200, 100) -- Màu xanh (ON)
ToggleButton.Position = UDim2.new(1, -120, 0, 50) -- Vị trí: Cách phải 120px, cách trên 50px
ToggleButton.Size = UDim2.new(0, 100, 0, 40) -- Kích thước nút
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.Text = "Attack: ON"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.TextSize = 16

-- Tạo bo tròn góc cho đẹp
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = ToggleButton

-- Chức năng Bật/Tắt khi bấm nút
ToggleButton.MouseButton1Click:Connect(function()
    _G.FastAttack = not _G.FastAttack
    
    if _G.FastAttack then
        ToggleButton.Text = "Attack: ON"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 200, 100) -- Xanh
    else
        ToggleButton.Text = "Attack: OFF"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 60, 60) -- Đỏ
    end
end)

-- ==========================================
-- PHẦN LOGIC ĐÁNH NHANH (SUPER FAST)
-- ==========================================
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local _ENV = (getgenv or getrenv or getfenv)()

-- Hàm hỗ trợ tìm kiếm object an toàn
local function SafeWaitForChild(parent, childName)
    local success, result = pcall(function()
        return parent:WaitForChild(childName)
    end)
    return result
end

local function WaitChilds(path, ...)
    local last = path
    for _, child in {...} do
        last = last:FindFirstChild(child) or SafeWaitForChild(last, child)
        if not last then break end
    end
    return last
end

-- Lấy Remote
local Remotes = SafeWaitForChild(ReplicatedStorage, "Modules")
local Net = SafeWaitForChild(Remotes, "Net")
local RegisterAttack = WaitChilds(Net, "RE/RegisterAttack")
local RegisterHit = WaitChilds(Net, "RE/RegisterHit")

if not RegisterAttack or not RegisterHit then
    warn("Script không tìm thấy Remote. Game có thể đã update.")
else
    local FastAttack = {
        Distance = _G.AttackDistance
    }

    local function IsAlive(character)
        return character and character:FindFirstChild("Humanoid") and character.Humanoid.Health > 0
    end

    local function ProcessEnemies(OthersEnemies, Folder)
        local BasePart = nil
        if not Folder then return end
        for _, Enemy in pairs(Folder:GetChildren()) do
            local Head = Enemy:FindFirstChild("Head")
            if Head and IsAlive(Enemy) and Player:DistanceFromCharacter(Head.Position) < FastAttack.Distance then
                if Enemy ~= Player.Character then
                    table.insert(OthersEnemies, { Enemy, Head })
                    BasePart = Head
                end
            end
        end
        return BasePart
    end

    -- Hàm tấn công
    function FastAttack:Attack(BasePart, OthersEnemies)
        if not BasePart or #OthersEnemies == 0 then return end
        
        -- Spam gói tin (Super Fast)
        for i = 1, _G.SpamSpeed do
            RegisterAttack:FireServer(0)
            RegisterHit:FireServer(BasePart, OthersEnemies)
        end
    end

    function FastAttack:AttackNearest()
        local OthersEnemies = {}
        local Enemies = workspace:FindFirstChild("Enemies")
        local Characters = workspace:FindFirstChild("Characters")
        
        local Part1 = ProcessEnemies(OthersEnemies, Enemies)
        local Part2 = ProcessEnemies(OthersEnemies, Characters)
        
        if #OthersEnemies > 0 then
            self:Attack(Part1 or Part2, OthersEnemies)
        end
    end

    -- Vòng lặp chính (Heartbeat)
    RunService.Heartbeat:Connect(function()
        if _G.FastAttack then
            local Character = Player.Character
            if IsAlive(Character) then
                local Equipped = Character:FindFirstChildOfClass("Tool")
                -- Chỉ đánh khi cầm vũ khí (không phải Súng)
                if Equipped and Equipped.ToolTip ~= "Gun" then
                    FastAttack:AttackNearest()
                end
            end
        end
    end)
end
