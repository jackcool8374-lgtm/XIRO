-- ============================================================
-- NEXORA + CT MERGED  (full rebuild)
-- Controller: Markarenoob
-- HVH Owner ID: 3156967979
-- Grip + M1 finish kept | CT void/orbit/destroy injected
-- ============================================================

local Players            = game:GetService("Players")
local CoreGui            = game:GetService("CoreGui")
local HttpService        = game:GetService("HttpService")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")
local RunService         = game:GetService("RunService")
local StarterGui         = game:GetService("StarterGui")
local TextChatService    = game:GetService("TextChatService")
local UserInputService   = game:GetService("UserInputService")
local TeleportService    = game:GetService("TeleportService")
local VirtualUser        = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer

-- ===================== COLOURS =====================
local COLORS = {
    Panel       = Color3.fromRGB(7, 12, 24),
    PanelDeep   = Color3.fromRGB(3, 7, 16),
    Surface     = Color3.fromRGB(15, 24, 43),
    Accent      = Color3.fromRGB(34, 211, 238),
    AccentLight = Color3.fromRGB(165, 243, 252),
    Border      = Color3.fromRGB(56, 189, 248),
    Text        = Color3.fromRGB(241, 245, 249),
    Muted       = Color3.fromRGB(148, 163, 184),
    Success     = Color3.fromRGB(52, 211, 153),
    Error       = Color3.fromRGB(251, 113, 133),
    ButtonText  = Color3.fromRGB(4, 15, 25),
}

-- ===================== WEAPON SYSTEM =====================
local WEAPON_LIST = {
    { id = "Knife",        label = "Knife",              remote = "Knife" },
    { id = "ShortSword",   label = "Short Sword",        remote = "ShortSword" },
    { id = "Axe",          label = "Axe",                remote = "Axe" },
    { id = "Katana",       label = "Katana",             remote = "Katana" },
    { id = "Axe+SS",       label = "Axe + ShortSword",   remote = {"Axe", "ShortSword"} },
    { id = "Katana+Axe",   label = "Katana + Axe",       remote = {"Katana", "Axe"} },
    { id = "SS+Knife",     label = "ShortSword + Knife", remote = {"ShortSword", "Knife"} },
    { id = "Katana+Knife", label = "Katana + Knife",     remote = {"Katana", "Knife"} },
    { id = "Knife+Axe",    label = "Knife + Axe",        remote = {"Knife", "Axe"} },
}

local CURRENT_WEAPON_ID   = "Knife"
local AUTO_EQUIP_WEAPON   = true
local isEquippingWeapon   = false
local equipToken          = 0

-- ===================== GLOBAL STATE =====================
local BOT_ENABLED         = false

-- Speed
local SPEED_ENABLED       = false
local SPEED_VALUE         = 0
local speedAttachment, speedVelocity, speedRootPart

-- Hitbox
local HITBOX_ENABLED      = true
local HITBOX_SIZE         = 38
local HITBOX_RANGE        = 125
local HITBOX_RANGE_LIMITED = true
local HITBOX_SYSTEM_STARTED = false

-- Block
local autoBlockEnabled    = false
local blockBreakerEnabled = false
local blockBreakRange     = 20
local isRecoveringGuard   = false
local isBreakingBlock     = false
local lastBlockDetectTime = {}
local lastBlockBreakTime  = {}

-- M1
local autoM1Enabled       = false
local autoM1LastFire      = 0
local UNLIMITED_M1_ENABLED = true
local DOUBLE_M1_M2_ENABLED = true
local lastComboClock      = 0

-- Attack core (CT + Nexora)
local mode                = "idle"          -- idle | attack | destroy
local attackTarget        = nil
local destroyTarget       = nil
local attackAllMode       = false
local currentAllTarget    = nil
local ATTACK_ALL_SWITCH_HP = 5
local attackStyle         = "attack"        -- loop | attack | destroy | orbit

-- Multi-target
local multiTargetQueue    = {}
local multiTargetIndex    = 0
local multiTargetActive   = false

-- Void / Reset (CT)
local isVoidResetting     = false
local voidResetSession    = 0
local VOID_SINK_SPEED     = 2700
local VOID_DEPTH_LIMIT    = 500
local AUTO_RESET_ENABLED  = false
local NORMAL_AUTO_RESET_ENABLED = false
local AUTO_RESET_COOLDOWN = 10
local lastCharacterResetClock = os.clock()
local lastNormalResetClock    = os.clock()

-- Orbit (CT)
local DESTROY_RADIUS      = 7
local DESTROY_SPEED       = 800
local DESTROY_MOVE_STEP   = 65
local FLOAT_HEIGHT        = 2
local orbitPhase          = 0
local MAX_SAFE_GLIDE_SPEED = 5000
local spectateAnchorPart, savedCameraType, savedCameraSubject, isSpectatingOrbit
local savedAutoRotate

-- Aura (CT)
local AUTO_AURA_ENABLED   = true
local AURA_PROXIMITY_DISTANCE = 18
local currentLifeAuraToken = 0
local auraUsedThisLife    = false

-- Noclip / Predict
local NOCLIP_ENABLED      = true
local PREDICT_ENABLED     = false
local PREDICT_FACTOR      = 0.18

-- Nexora Grip / Finish (KEPT)
local attackGeneration    = 0
local attackTargetUserId  = nil
local attackTargetCharacter = nil
local attackIsResetting   = false
local attackIsFinishing   = false
local attackWasImmune     = false
local pendingResetUserId  = nil
local savedAutoBlockState = nil
local savedBlockBreakerState = nil

-- Immunity
local safeQueries         = {}
local safeUserIds         = {}
local permImmuneQueries   = {}
local permImmuneByQuery   = {}
local permImmuneUserIds   = {}
local originalPartProps   = setmetatable({}, {__mode = "k"})
local hitboxState         = {}
local playerConnections   = {}
local emptyTable          = {}

local combatRemoteCache   = nil

-- HVH (your settings)
local HVH = {
    ControllerName   = "Markarenoob",
    ControllerUserId = 3156967979,
    Enabled          = false,
    Radius           = 5,
    Height           = 7,
    DiscoveryRange   = 12,
    DiscoveryUntil   = 0,
    RosterLockAt     = 0,
    RosterLockDelay  = 1.5,
    StagingStarted   = false,
    FormationLocked  = false,
    LockedParticipantIds = {},
    TargetUserId     = nil,
    PreviousAutoBlock = nil,
    Participants     = {},
    ImmuneUserIds    = {},
    ProvisionalImmuneUserIds = {},
    PreAttackCharacters = {},
    LegacyConnections = {},
    LegacyPlayerAddedConnection = nil,
}

local CommandCenter = {
    Gui = nil, Frame = nil, SearchBox = nil,
    CommandBox = nil, Feedback = nil, Launcher = nil,
}

local Hunt  = {
    Queries = {}, Blacklist = {}, Started = false,
    EngagedUserId = nil, IsHopping = false, StopRequested = false,
    HopGeneration = 0, HopTimerActive = false, HopCountdownRemaining = 0,
    FoundAnnounced = false, ResumingFromHop = false,
}

local Access = {
    FileName = "Nexora_Perm_Access_" .. tostring(LocalPlayer.UserId) .. ".json",
    Temporary = {}, Permanent = {}, Loaded = false,
}

local Extras = {
    NoclipEnabled = false, AutoTrainEnabled = false,
    LocateQuery = nil, LocateHighlights = setmetatable({}, {__mode = "k"}),
    SavedSpawnCFrame = nil,
}

-- ===================== BASIC HELPERS =====================
local function notify(title, text)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title or "NEXORA",
            Text = text or "",
            Duration = 4,
        })
    end)
end

local function trimLower(s)
    return tostring(s or ""):lower():match("^%s*(.-)%s*$")
end

local function getHRP(plr)
    local p = plr or LocalPlayer
    return p.Character and p.Character:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid(plr)
    local p = plr or LocalPlayer
    return p.Character and p.Character:FindFirstChildOfClass("Humanoid")
end

local function getCombatRemote()
    if combatRemoteCache and combatRemoteCache.Parent and combatRemoteCache:IsA("RemoteEvent") then
        return combatRemoteCache
    end
    local r = ReplicatedStorage:FindFirstChild("CombatRemote")
    if r and r:IsA("RemoteEvent") then
        combatRemoteCache = r
        return r
    end
    combatRemoteCache = nil
    return nil
end

local function fireCombat(action)
    local remote = getCombatRemote()
    if not remote then return false end
    return pcall(function() remote:FireServer(action) end)
end

local function hasTagOrChild(inst, name)
    if not inst then return false end
    local ok, res = pcall(function() return inst:HasTag(name) end)
    return (ok and res == true) or inst:FindFirstChild(name) \~= nil
end

local function lookAtPosition(root, pos, lookTarget)
    local flat = Vector3.new(lookTarget.Position.X, pos.Y, lookTarget.Position.Z)
    if (flat - pos).Magnitude > 0.001 then
        root.CFrame = CFrame.lookAt(pos, flat)
    else
        root.CFrame = CFrame.new(pos)
    end
end

local function setCharacterNoclipParts(charModel, canCollide)
    if not charModel then return end
    for _, part in ipairs(charModel:GetDescendants()) do
        if part:IsA("BasePart") then
            pcall(function()
                part.Anchored = false
                part.CanCollide = canCollide
            end)
        end
    end
end

local function getPredictedPosition(targetHRP)
    if not PREDICT_ENABLED then return targetHRP.Position end
    local vel = (targetHRP.AssemblyLinearVelocity and targetHRP.AssemblyLinearVelocity.Magnitude > 0.1)
        and targetHRP.AssemblyLinearVelocity or targetHRP.Velocity
    return targetHRP.Position + (vel * PREDICT_FACTOR)
end

local function resetLifeAuraState()
    currentLifeAuraToken = currentLifeAuraToken + 1
    auraUsedThisLife = false
end

local function addStroke(parent, transparency)
    local s = Instance.new("UIStroke")
    s.Color = COLORS.Border
    s.Transparency = transparency or 0.4
    s.Thickness = 1
    s.Parent = parent
    return s
end

local function getUIParent()
    local p = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
    pcall(function()
        if type(gethui) == "function" then p = gethui()
        else p = CoreGui end
    end)
    return p
end

print("[NEXORA+CT] Part 1 loaded – foundation ready")
-- ============================================================
-- Part 2 – Weapon / Void / Reset
-- ============================================================

local function getWeaponEntry(id)
    for _, w in ipairs(WEAPON_LIST) do
        if w.id:lower() == tostring(id):lower() then return w end
    end
    -- fuzzy
    local q = tostring(id):lower()
    for _, w in ipairs(WEAPON_LIST) do
        if w.id:lower():find(q, 1, true) or w.label:lower():find(q, 1, true) then
            return w
        end
    end
    return WEAPON_LIST[1]
end

local function equipWeapon(delaySeconds, forceEquip)
    if not AUTO_EQUIP_WEAPON and not forceEquip then return end
    equipToken = equipToken + 1
    local myToken = equipToken
    isEquippingWeapon = true

    local entry = getWeaponEntry(CURRENT_WEAPON_ID)
    local names = type(entry.remote) == "table" and entry.remote or { entry.remote }

    task.spawn(function()
        if delaySeconds and delaySeconds > 0 then task.wait(delaySeconds) end
        if myToken \~= equipToken or isVoidResetting then
            isEquippingWeapon = false
            return
        end

        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum or hum.Health <= 0 then
            isEquippingWeapon = false
            return
        end

        for _, weaponName in ipairs(names) do
            if myToken \~= equipToken or isVoidResetting then break end
            pcall(function()
                local remote = ReplicatedStorage:FindFirstChild("EquippingRemote")
                    or ReplicatedStorage:WaitForChild("EquippingRemote", 3)
                if remote then remote:FireServer(weaponName) end
            end)
            task.wait(0.12)
            pcall(function()
                local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
                if bp and char and hum and hum.Health > 0 then
                    local lower = weaponName:lower()
                    for _, item in ipairs(bp:GetChildren()) do
                        if item:IsA("Tool") and item.Name:lower():find(lower, 1, true) then
                            hum:EquipTool(item)
                            break
                        end
                    end
                end
            end)
            task.wait(0.06)
        end
        if myToken == equipToken then isEquippingWeapon = false end
    end)
end

local function setWeapon(id)
    local entry = getWeaponEntry(id)
    if not entry then return false, "Unknown weapon" end
    CURRENT_WEAPON_ID = entry.id
    equipWeapon(0, true)
    return true, "Weapon: " .. entry.label
end

-- Continuous Void Sink Reset (from CT)
local function performVoidReset(waitForRespawn)
    if isVoidResetting then
        if waitForRespawn then
            local newChar = LocalPlayer.CharacterAdded:Wait()
            newChar:WaitForChild("HumanoidRootPart", 6)
            resetLifeAuraState()
            equipWeapon(0.25)
            return newChar
        end
        return nil
    end

    local startChar = LocalPlayer.Character
    local startHRP  = startChar and startChar:FindFirstChild("HumanoidRootPart")
    local startHum  = startChar and startChar:FindFirstChildOfClass("Humanoid")
    if not startChar or not startChar.Parent or not startHRP or not startHum or startHum.Health <= 0 then
        return nil
    end

    isVoidResetting = true
    isEquippingWeapon = false
    voidResetSession = voidResetSession + 1
    local sessionId = voidResetSession
    lastCharacterResetClock = os.clock()
    lastNormalResetClock = os.clock()

    setCharacterNoclipParts(startChar, false)
    pcall(function()
        startHum:ChangeState(Enum.HumanoidStateType.Physics)
        startHum.PlatformStand = false
    end)

    local respawnedEvent = Instance.new("BindableEvent")
    local finished = false
    local triggeredDeathOnce = false

    local function finishReset(spawned)
        if finished or voidResetSession \~= sessionId then return end
        finished = true
        lastCharacterResetClock = os.clock()
        lastNormalResetClock = os.clock()
        isVoidResetting = false
        resetLifeAuraState()
        equipWeapon(0.25)
        respawnedEvent:Fire(spawned)
    end

    local charAddedConn
    charAddedConn = LocalPlayer.CharacterAdded:Connect(function(newChar)
        if charAddedConn then charAddedConn:Disconnect() charAddedConn = nil end
        task.spawn(function()
            newChar:WaitForChild("HumanoidRootPart", 6)
            finishReset(newChar)
        end)
    end)

    task.spawn(function()
        local startY = startHRP.Position.Y
        local elapsed = 0
        while not finished and voidResetSession == sessionId and elapsed < 1.2 do
            local dt = RunService.Heartbeat:Wait()
            elapsed = elapsed + dt
            local curChar = LocalPlayer.Character
            if not curChar or not curChar.Parent or curChar \~= startChar then break end
            local curHRP = curChar:FindFirstChild("HumanoidRootPart")
            local curHum = curChar:FindFirstChildOfClass("Humanoid")
            if not curHRP or not curHum then break end
            pcall(function()
                curHRP.Anchored = false
                curHRP.CanCollide = false
                curHRP.AssemblyLinearVelocity = Vector3.new(0, -VOID_SINK_SPEED, 0)
                curHRP.AssemblyAngularVelocity = Vector3.zero
                curHRP.CFrame += Vector3.new(0, -VOID_SINK_SPEED * dt, 0)
            end)
            if curHum.Health <= 0 or curHRP.Position.Y < (startY - VOID_DEPTH_LIMIT) then
                if not triggeredDeathOnce and curHum.Health > 0 then
                    triggeredDeathOnce = true
                    pcall(function()
                        curHum.Health = 0
                        curChar:BreakJoints()
                    end)
                end
                break
            end
        end
        if not finished and voidResetSession == sessionId and not triggeredDeathOnce then
            local curChar = LocalPlayer.Character
            local curHum = curChar and curChar:FindFirstChildOfClass("Humanoid")
            if curChar == startChar and curHum and curHum.Health > 0 then
                triggeredDeathOnce = true
                pcall(function()
                    curHum.Health = 0
                    curChar:BreakJoints()
                end)
            end
        end
        while not finished and voidResetSession == sessionId and elapsed < 2.0 do
            if LocalPlayer.Character \~= startChar then break end
            elapsed = elapsed + RunService.Heartbeat:Wait()
        end
        if not finished and voidResetSession == sessionId then
            if charAddedConn then charAddedConn:Disconnect() charAddedConn = nil end
            finishReset(LocalPlayer.Character)
        end
    end)

    local spawnedChar = nil
    if waitForRespawn then
        if not finished then spawnedChar = respawnedEvent.Event:Wait() end
    else
        task.delay(2.0, function()
            if not finished and voidResetSession == sessionId then
                if charAddedConn then charAddedConn:Disconnect() charAddedConn = nil end
                finishReset(LocalPlayer.Character)
            end
        end)
    end
    return spawnedChar
end

local function performNormalReset()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    resetLifeAuraState()
    lastNormalResetClock = os.clock()
    lastCharacterResetClock = os.clock()
    pcall(function()
        hum.Health = 0
        char:BreakJoints()
    end)
end

-- Force reset used by Nexora grip/finish (kept)
local function forceReset(userId, reason)
    if pendingResetUserId \~= nil then return false end
    local hum = getHumanoid(LocalPlayer)
    if not hum or hum.Health <= 0 then return false end
    pendingResetUserId = userId
    notify("NEXORA ATTACK", reason or "Resetting")
    if AUTO_RESET_ENABLED then
        task.spawn(function() performVoidReset(false) end)
    else
        hum.Health = 0
    end
    return true
end

-- Clear pending after respawn
LocalPlayer.CharacterAdded:Connect(function()
    if pendingResetUserId then
        task.delay(0.7, function() pendingResetUserId = nil end)
    end
    resetLifeAuraState()
    lastCharacterResetClock = os.clock()
    equipWeapon(0.3)
end)

print("[NEXORA+CT] Part 2 loaded – weapon + void ready")
-- ============================================================
-- Part 3 – Atom Orbit + Aura + Snap + Double M1-M2 + Modes
-- ============================================================

local ATOM_SHELL_TILTS = {
    CFrame.Angles(math.rad(60),  math.rad(0),   math.rad(25)),
    CFrame.Angles(math.rad(-60), math.rad(60),  math.rad(-25)),
    CFrame.Angles(math.rad(15),  math.rad(-60), math.rad(75)),
}

local function evalAtomOffset(t, radius)
    local shellCount = #ATOM_SHELL_TILTS
    local shellIndex = (math.floor(t / (math.pi * 2)) % shellCount) + 1
    local localPos = Vector3.new(math.cos(t) * radius, 0, math.sin(t) * radius * 0.42)
    return ATOM_SHELL_TILTS[shellIndex]:VectorToWorldSpace(localPos)
end

local function ensureSpectateAnchor()
    if spectateAnchorPart and spectateAnchorPart.Parent then return spectateAnchorPart end
    local p = Instance.new("Part")
    p.Name = "CT_OrbitSpectateAnchor"
    p.Size = Vector3.new(1, 1, 1)
    p.Transparency = 1
    p.Anchored = true
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.Parent = workspace
    spectateAnchorPart = p
    return p
end

local function updateOrbitSpectate(targetPlr)
    local cam = workspace.CurrentCamera
    if not cam or not targetPlr or not targetPlr.Character then return end
    local tHRP = getHRP(targetPlr)
    if not tHRP then return end
    if not isSpectatingOrbit then
        savedCameraType = cam.CameraType
        savedCameraSubject = cam.CameraSubject
        isSpectatingOrbit = true
    end
    local anchor = ensureSpectateAnchor()
    anchor.CFrame = CFrame.new(tHRP.Position + Vector3.new(0, 1.5, 0))
    cam.CameraType = Enum.CameraType.Custom
    cam.CameraSubject = anchor
end

local function stopOrbitSpectate()
    if not isSpectatingOrbit then return end
    isSpectatingOrbit = false
    local cam = workspace.CurrentCamera
    if cam then
        cam.CameraType = savedCameraType or Enum.CameraType.Custom
        cam.CameraSubject = getHumanoid(LocalPlayer) or savedCameraSubject
    end
    savedCameraType, savedCameraSubject = nil, nil
    if spectateAnchorPart then
        pcall(function() spectateAnchorPart:Destroy() end)
        spectateAnchorPart = nil
    end
end

local function lockAutoRotateForAim()
    local hum = getHumanoid(LocalPlayer)
    if hum then
        if savedAutoRotate == nil then savedAutoRotate = hum.AutoRotate end
        hum.PlatformStand = false
        hum.AutoRotate = false
    end
end

local function restoreAutoRotate()
    local hum = getHumanoid(LocalPlayer)
    if hum and savedAutoRotate \~= nil then hum.AutoRotate = savedAutoRotate end
    savedAutoRotate = nil
end

local function tryTriggerProximityAuraOnce(targetPlr)
    if not AUTO_AURA_ENABLED or isVoidResetting or isEquippingWeapon or auraUsedThisLife then return false end
    if not targetPlr or targetPlr.Parent \~= Players then return false end
    local myHRP = getHRP(LocalPlayer)
    local myHum = getHumanoid(LocalPlayer)
    local tHRP  = getHRP(targetPlr)
    if not myHRP or not myHum or myHum.Health <= 0 or not tHRP then return false end
    if (myHRP.Position - tHRP.Position).Magnitude > AURA_PROXIMITY_DISTANCE then return false end
    auraUsedThisLife = true
    local lifeId = currentLifeAuraToken
    task.spawn(function()
        if lifeId \~= currentLifeAuraToken then return end
        pcall(function()
            local r = ReplicatedStorage:FindFirstChild("ActionRemote")
                or ReplicatedStorage:WaitForChild("ActionRemote", 3)
            if r then r:FireServer("Aura Farm") end
        end)
    end)
    return true
end

local function snapCharacterToActiveTarget(charModel)
    if isVoidResetting then return false end
    local hrp = charModel and charModel:FindFirstChild("HumanoidRootPart")
    local hum = charModel and charModel:FindFirstChildOfClass("Humanoid")
    if not hrp then return false end

    local activeTarget, isOrbit = nil, false
    if mode == "destroy" and destroyTarget and destroyTarget.Parent == Players then
        activeTarget, isOrbit = destroyTarget, true
    elseif mode == "attack" and attackTarget and attackTarget.Parent == Players then
        activeTarget = attackTarget
    end
    if not activeTarget then return false end
    local tHRP = getHRP(activeTarget)
    if not tHRP then return false end

    if hum then
        if savedAutoRotate == nil then savedAutoRotate = hum.AutoRotate end
        hum.PlatformStand = false
        hum.AutoRotate = false
    end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero

    local centerPos = getPredictedPosition(tHRP)
    if isOrbit then
        local radius = math.max(DESTROY_RADIUS, 1)
        local orbitCenter = centerPos + Vector3.new(0, FLOAT_HEIGHT, 0)
        hrp.CFrame = CFrame.lookAt(orbitCenter + evalAtomOffset(orbitPhase, radius), orbitCenter)
        updateOrbitSpectate(activeTarget)
    else
        hrp.CFrame = CFrame.lookAt(centerPos + Vector3.new(0, FLOAT_HEIGHT, 2.5), centerPos)
    end
    tryTriggerProximityAuraOnce(activeTarget)
    return true
end

local function destroyTargetPlayer(dt)
    if isVoidResetting or not destroyTarget then return end
    local hrp = getHRP(LocalPlayer)
    local tHRP = getHRP(destroyTarget)
    if not hrp or not tHRP then return end
    updateOrbitSpectate(destroyTarget)
    lockAutoRotateForAim()
    local center = getPredictedPosition(tHRP) + Vector3.new(0, FLOAT_HEIGHT, 0)
    local radius = math.max(DESTROY_RADIUS, 1)
    orbitPhase = orbitPhase + (DESTROY_SPEED * dt) / radius
    local newPos = center + evalAtomOffset(orbitPhase, radius)
    local delta = newPos - hrp.Position
    local maxStep = math.min(delta.Magnitude, DESTROY_MOVE_STEP * math.max(dt, 0.001) * 60)
    if delta.Magnitude > 0.01 then
        newPos = hrp.Position + delta.Unit * maxStep
    end
    hrp.CFrame = CFrame.lookAt(newPos, center)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    tryTriggerProximityAuraOnce(destroyTarget)
end

local function tryDoubleM1M2()
    if not DOUBLE_M1_M2_ENABLED or isVoidResetting or isEquippingWeapon then return end
    if os.clock() - lastComboClock < 0.28 then return end
    lastComboClock = os.clock()
    task.spawn(function()
        fireCombat("M1")
        task.wait(0.05)
        fireCombat("M1")
        task.wait(0.07)
        fireCombat("M2")
    end)
end

local function fireM1()
    if not BOT_ENABLED or isVoidResetting or isEquippingWeapon then return false end
    if not (autoM1Enabled or UNLIMITED_M1_ENABLED) then return false end
    local ok = fireCombat("M1")
    if ok then autoM1LastFire = os.clock() end
    return ok
end

local function setMode(newMode)
    mode = newMode or "idle"
    if mode \~= "destroy" then
        stopOrbitSpectate()
        restoreAutoRotate()
    end
end

local function clearAttackTargets()
    attackTarget = nil
    destroyTarget = nil
    attackAllMode = false
    currentAllTarget = nil
    multiTargetActive = false
    multiTargetQueue = {}
    multiTargetIndex = 0
    attackTargetUserId = nil
    attackTargetCharacter = nil
    attackIsResetting = false
    attackIsFinishing = false
    setMode("idle")
    stopOrbitSpectate()
    restoreAutoRotate()
end

print("[NEXORA+CT] Part 3 loaded – orbit + aura + combo ready")
-- ============================================================
-- Part 4 – Grip / Finish + Multi-Target + Attack-All
-- ============================================================

local function waitForGrip(targetUserId, expectedCharacter, generation)
    local deadline = os.clock() + 1.5
    while os.clock() < deadline and attackGeneration == generation and attackTargetUserId == targetUserId do
        local plr = Players:GetPlayerByUserId(targetUserId)
        if plr and plr.Character == expectedCharacter and hasTagOrChild(expectedCharacter, "BeingGripped") then
            return true
        end
        task.wait(0.05)
    end
    return false
end

local function beginFinishSequence(targetPlayer, targetCharacter)
    if attackIsFinishing or not targetPlayer or not targetCharacter then return end
    attackIsResetting = false
    attackIsFinishing = true
    local targetUserId = targetPlayer.UserId
    local generation = attackGeneration

    task.spawn(function()
        task.wait(1)
        if attackGeneration \~= generation or attackTargetUserId \~= targetUserId then return end

        local plr = Players:GetPlayerByUserId(targetUserId)
        local char = plr and plr.Character
        local hum = char and char:FindFirstChildWhichIsA("Humanoid")
        if char == targetCharacter and hum and hum.Health > 0 then
            fireCombat("Grip")
        end

        local gripped = waitForGrip(targetUserId, targetCharacter, generation)
        notify("NEXORA ATTACK", gripped and "Grip confirmed - finishing" or "Grip fallback active")

        task.wait(5.5)
        if attackGeneration \~= generation or attackTargetUserId \~= targetUserId then return end

        local still = autoM1Enabled and (os.clock() - autoM1LastFire <= 0.25)
        local localHum = getHumanoid(LocalPlayer)
        attackIsFinishing = false

        if still and localHum and localHum.Health > 0 and pendingResetUserId == nil then
            forceReset(targetUserId, "Finished - resetting back to target")
        end
    end)
end

local function getNextAllTarget()
    local lowest, best = math.huge, nil
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr \~= LocalPlayer then
            local hum = getHumanoid(plr)
            if hum and hum.Health > 0 and hum.Health < lowest then
                lowest = hum.Health
                best = plr
            end
        end
    end
    return best
end

local function findPlayerByName(raw)
    local q = trimLower(raw)
    if q == "" then return nil end
    local exact, partial, contains = nil, nil, nil
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr \~= LocalPlayer then
            local n, d = plr.Name:lower(), plr.DisplayName:lower()
            if n == q or d == q then return plr end
            if not partial and (n:sub(1, #q) == q or d:sub(1, #q) == q) then partial = plr end
            if not contains and (n:find(q, 1, true) or d:find(q, 1, true)) then contains = plr end
        end
    end
    return partial or contains
end

local function startSingleAttack(targetPlr, style)
    if not targetPlr or targetPlr == LocalPlayer then
        return false, "Invalid target"
    end

    clearAttackTargets()

    attackTarget = targetPlr
    attackTargetUserId = targetPlr.UserId
    attackGeneration = attackGeneration + 1
    attackIsResetting = true
    attackIsFinishing = false
    attackTargetCharacter = targetPlr.Character
    pendingResetUserId = nil

    style = style or attackStyle
    if style == "destroy" or style == "orbit" then
        destroyTarget = targetPlr
        setMode("destroy")
    else
        setMode("attack")
    end

    if not autoM1Enabled then
        autoM1Enabled = true
    end

    equipWeapon(0, true)
    forceReset(targetPlr.UserId, "Attack started: " .. targetPlr.Name)
    return true, "Attacking " .. targetPlr.Name .. " [" .. tostring(style) .. "]"
end

local function startMultiAttack(nameList, style)
    multiTargetQueue = {}
    for _, name in ipairs(nameList) do
        local plr = findPlayerByName(name)
        if plr and plr \~= LocalPlayer then
            table.insert(multiTargetQueue, plr)
        end
    end
    if #multiTargetQueue == 0 then
        return false, "No valid targets"
    end
    multiTargetIndex = 1
    multiTargetActive = true
    attackStyle = style or attackStyle
    return startSingleAttack(multiTargetQueue[1], attackStyle)
end

local function advanceMultiTarget()
    if not multiTargetActive then return end
    multiTargetIndex = multiTargetIndex + 1
    if multiTargetIndex > #multiTargetQueue then
        multiTargetActive = false
        clearAttackTargets()
        notify("NEXORA", "Multi-target finished")
        return
    end
    startSingleAttack(multiTargetQueue[multiTargetIndex], attackStyle)
end

local function startAttackAll(style)
    attackAllMode = true
    attackStyle = style or attackStyle or "orbit"
    local first = getNextAllTarget()
    if not first then
        return false, "No targets found"
    end
    currentAllTarget = first
    return startSingleAttack(first, attackStyle)
end

-- Heartbeat watchers for finish + multi + attack-all switch
RunService.Heartbeat:Connect(function(dt)
    if not BOT_ENABLED then return end

    -- Orbit step
    if mode == "destroy" then
        destroyTargetPlayer(dt)
    end

    -- Direct attack hover + M1
    if mode == "attack" and attackTarget then
        local char = LocalPlayer.Character
        if char then snapCharacterToActiveTarget(char) end
        if autoM1Enabled or UNLIMITED_M1_ENABLED then
            fireM1()
            if DOUBLE_M1_M2_ENABLED then tryDoubleM1M2() end
        end
    end

    -- Attack-all low HP switch
    if attackAllMode and attackTarget then
        local hum = getHumanoid(attackTarget)
        if not hum or hum.Health <= 0 or hum.Health <= ATTACK_ALL_SWITCH_HP then
            local nextT = getNextAllTarget()
            if nextT and nextT \~= attackTarget then
                startSingleAttack(nextT, attackStyle)
            elseif not nextT then
                clearAttackTargets()
                notify("NEXORA", "Attack All finished")
            end
        end
    end

    -- Multi-target advance when current dies
    if multiTargetActive and attackTarget then
        local hum = getHumanoid(attackTarget)
        if not hum or hum.Health <= 0 then
            if not attackIsFinishing then
                task.delay(0.9, advanceMultiTarget)
            end
        end
    end

    -- Grip / finish trigger (Nexora kept logic)
    if attackTarget and attackTargetUserId and not attackIsFinishing then
        local hum = getHumanoid(attackTarget)
        if hum and hum.Health > 0 and hum.Health <= 1 and attackIsResetting then
            if autoM1Enabled and (os.clock() - autoM1LastFire <= 0.25) then
                beginFinishSequence(attackTarget, attackTarget.Character)
            end
        end
    end
end)

print("[NEXORA+CT] Part 4 loaded – grip + multi + attack-all ready")
-- ============================================================
-- Part 5 – Hitbox / Immunity / Speed / Block
-- ============================================================

local function rebuildImmuneCaches()
    table.clear(safeUserIds)
    table.clear(permImmuneUserIds)
    for _, map in pairs(safeQueries) do
        for uid in pairs(map) do safeUserIds[uid] = true end
    end
    for _, map in pairs(permImmuneByQuery) do
        for uid in pairs(map) do permImmuneUserIds[uid] = true end
    end
end

local function isImmune(plr)
    if not plr or plr == LocalPlayer then return true end
    return safeUserIds[plr.UserId] == true
        or permImmuneUserIds[plr.UserId] == true
        or (HVH.ImmuneUserIds and HVH.ImmuneUserIds[plr.UserId] == true)
end

local function playerMatchesQuery(plr, query)
    local q = trimLower(query)
    if q == "" then return false end
    if plr.Name:lower():find(q, 1, true) or plr.DisplayName:lower():find(q, 1, true) then
        return true
    end
    for _, field in ipairs({"Clan", "ClanName", "ClanTag", "Guild", "Faction", "Group", "Tag"}) do
        local v = plr:GetAttribute(field)
        if v and tostring(v):lower():find(q, 1, true) then return true end
        local char = plr.Character
        if char then
            local attr = char:GetAttribute(field)
            if attr and tostring(attr):lower():find(q, 1, true) then return true end
            local child = char:FindFirstChild(field)
            if child and child:IsA("ValueBase") and tostring(child.Value):lower():find(q, 1, true) then
                return true
            end
        end
    end
    return false
end

local function refreshImmuneLists()
    for q, map in pairs(safeQueries) do
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr \~= LocalPlayer and playerMatchesQuery(plr, q) then
                map[plr.UserId] = true
            end
        end
    end
    for q in pairs(permImmuneQueries) do
        local map = permImmuneByQuery[q] or {}
        permImmuneByQuery[q] = map
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr \~= LocalPlayer and playerMatchesQuery(plr, q) then
                map[plr.UserId] = true
            end
        end
    end
    rebuildImmuneCaches()
end

local function savePartProps(part)
    if not part or not part:IsA("BasePart") then return end
    if originalPartProps[part] then return end
    originalPartProps[part] = {
        Size = part.Size,
        Transparency = part.Transparency,
        CanCollide = part.CanCollide,
        CanTouch = part.CanTouch,
        CanQuery = part.CanQuery,
        Color = part.Color,
        Material = part.Material,
    }
end

local function restorePart(part)
    local s = originalPartProps[part]
    if not s then return end
    if part.Parent then
        pcall(function()
            part.Size = s.Size
            part.Transparency = s.Transparency
            part.CanCollide = s.CanCollide
            part.CanTouch = s.CanTouch
            part.CanQuery = s.CanQuery
            part.Color = s.Color
            part.Material = s.Material
        end)
    end
    originalPartProps[part] = nil
end

local function clearHitboxForPlayer(plr)
    if not plr or plr == LocalPlayer then return end
    local state = hitboxState[plr]
    local char = (state and state.Character) or plr.Character
    if char then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then restorePart(p) end
        end
    end
    hitboxState[plr] = nil
end

local function expandHitbox(plr)
    local char = plr and plr.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not root or plr == LocalPlayer then return end
    local state = hitboxState[plr]
    if state and (state.Character \~= char or state.Mode \~= "expanded") then
        clearHitboxForPlayer(plr)
    end
    savePartProps(root)
    root.Size = Vector3.new(HITBOX_SIZE, HITBOX_SIZE, HITBOX_SIZE)
    root.Transparency = 1
    root.CanCollide = false
    root.CanQuery = true
    root.Color = COLORS.Error
    root.Material = Enum.Material.Neon
    hitboxState[plr] = { Character = char, Mode = "expanded" }
end

local function makeImmuneHitbox(plr)
    local char = plr and plr.Character
    if not char or plr == LocalPlayer then return end
    local state = hitboxState[plr]
    if state and (state.Character \~= char or state.Mode \~= "immune") then
        clearHitboxForPlayer(plr)
    end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            savePartProps(p)
            p.CanCollide = false
            p.CanTouch = false
            p.CanQuery = false
        end
    end
    hitboxState[plr] = { Character = char, Mode = "immune" }
end

local function updateAllHitboxes()
    refreshImmuneLists()
    if not BOT_ENABLED then
        for _, plr in ipairs(Players:GetPlayers()) do
            clearHitboxForPlayer(plr)
        end
        return
    end
    local localRoot = getHRP(LocalPlayer)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr \~= LocalPlayer then
            if isImmune(plr) then
                makeImmuneHitbox(plr)
            elseif HITBOX_ENABLED then
                local root = getHRP(plr)
                if not HITBOX_RANGE_LIMITED or not localRoot or not root
                    or (root.Position - localRoot.Position).Magnitude <= HITBOX_RANGE then
                    expandHitbox(plr)
                else
                    clearHitboxForPlayer(plr)
                end
            else
                clearHitboxForPlayer(plr)
            end
        end
    end
end

-- Speed system
local function updateSpeed()
    if not BOT_ENABLED or not SPEED_ENABLED or SPEED_VALUE <= 0 then
        if speedVelocity then speedVelocity:Destroy() speedVelocity = nil end
        if speedAttachment then speedAttachment:Destroy() speedAttachment = nil end
        speedRootPart = nil
        return
    end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then
        if speedVelocity then speedVelocity:Destroy() speedVelocity = nil end
        if speedAttachment then speedAttachment:Destroy() speedAttachment = nil end
        speedRootPart = nil
        return
    end
    if speedRootPart \~= root or not speedAttachment or not speedVelocity then
        if speedVelocity then speedVelocity:Destroy() end
        if speedAttachment then speedAttachment:Destroy() end
        speedRootPart = root
        speedAttachment = Instance.new("Attachment")
        speedAttachment.Name = "NexoraSpeedAttachment"
        speedAttachment.Parent = root
        speedVelocity = Instance.new("LinearVelocity")
        speedVelocity.Name = "NexoraSpeedVelocity"
        speedVelocity.Attachment0 = speedAttachment
        speedVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
        speedVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
        speedVelocity.PrimaryTangentAxis = Vector3.new(1, 0, 0)
        speedVelocity.SecondaryTangentAxis = Vector3.new(0, 0, 1)
        speedVelocity.ForceLimitsEnabled = false
        speedVelocity.Parent = root
    end
    local dir = hum.MoveDirection
    if dir.Magnitude > 1 then dir = dir.Unit end
    if hum.Sit or hum.PlatformStand then
        speedVelocity.PlaneVelocity = Vector2.new(0, 0)
    else
        speedVelocity.PlaneVelocity = Vector2.new(dir.X * SPEED_VALUE, dir.Z * SPEED_VALUE)
    end
end

local function setWalkSpeed(val)
    SPEED_VALUE = math.clamp(tonumber(val) or 0, 0, 500)
    SPEED_ENABLED = SPEED_VALUE > 0
    if SPEED_ENABLED then
        updateSpeed()
        notify("NEXORA SPEED", "Walk speed set to " .. SPEED_VALUE)
        return true, "Speed: " .. SPEED_VALUE
    end
    if speedVelocity then speedVelocity:Destroy() speedVelocity = nil end
    if speedAttachment then speedAttachment:Destroy() speedAttachment = nil end
    speedRootPart = nil
    notify("NEXORA SPEED", "Walk speed disabled")
    return true, "Speed: OFF"
end

-- Block detection + auto block + breaker
local function isPlayerBlocking(plr)
    local char = plr and plr.Character
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not hum or not root or hum.Health <= 0 then
        if plr then lastBlockDetectTime[plr.UserId] = nil end
        return false
    end
    local uid = plr.UserId
    local function mark()
        lastBlockDetectTime[uid] = os.clock() + 0.3
        return true
    end
    for _, name in ipairs({"Block", "Blocking", "IsBlocking", "Guard", "Guarding", "Defending"}) do
        if root:GetAttribute(name) == true or char:GetAttribute(name) == true or hum:GetAttribute(name) == true then
            return mark()
        end
        local has = false
        pcall(function()
            has = root:HasTag(name) or char:HasTag(name) or hum:HasTag(name)
        end)
        if has then return mark() end
        local v = char:FindFirstChild(name, true)
        if v and v:IsA("BoolValue") and v.Value then return mark() end
    end
    for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
        local combined = (tostring(track.Name) .. " " .. tostring(track.Animation and track.Animation.Name or "")):lower()
        if not combined:find("break", 1, true)
            and (combined:find("block", 1, true) or combined:find("guard", 1, true) or combined:find("defend", 1, true)) then
            return mark()
        end
    end
    if (lastBlockDetectTime[uid] or 0) > os.clock() then return true end
    lastBlockDetectTime[uid] = nil
    return false
end

local function setAutoBlock(on)
    if HVH.Enabled and on then
        autoBlockEnabled = false
        fireCombat("Unblock")
        return false, "AutoBlock locked OFF during HVH"
    end
    autoBlockEnabled = on == true
    if autoBlockEnabled then
        fireCombat("Block")
        return true, "AutoBlock: ON"
    end
    fireCombat("Unblock")
    return true, "AutoBlock: OFF"
end

local function tryBlockBreak()
    if not blockBreakerEnabled or isBreakingBlock then return end
    local root = getHRP(LocalPlayer)
    if not root then return end
    local closest, dist = nil, blockBreakRange
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr \~= LocalPlayer and not isImmune(plr) then
            local r = getHRP(plr)
            local h = getHumanoid(plr)
            if r and h and h.Health > 0 then
                local d = (r.Position - root.Position).Magnitude
                if d <= dist and isPlayerBlocking(plr) then
                    closest, dist = plr, d
                end
            end
        end
    end
    if not closest then return end
    if os.clock() - (lastBlockBreakTime[closest.UserId] or 0) < 0.35 then return end
    lastBlockBreakTime[closest.UserId] = os.clock()
    isBreakingBlock = true
    fireCombat("Unblock")
    fireCombat("M2")
    task.delay(0.08, function()
        if autoBlockEnabled then fireCombat("Block") end
        isBreakingBlock = false
    end)
end

-- Continuous loops
task.spawn(function()
    while true do
        if BOT_ENABLED then
            updateAllHitboxes()
        end
        task.wait(0.12)
    end
end)

RunService.Heartbeat:Connect(function()
    if not BOT_ENABLED then return end
    updateSpeed()
    if autoBlockEnabled and not isRecoveringGuard and not isBreakingBlock then
        fireCombat("Block")
    end
    tryBlockBreak()
end)

RunService.Stepped:Connect(function()
    if not BOT_ENABLED or not NOCLIP_ENABLED then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            p.CanCollide = false
        end
    end
end)

print("[NEXORA+CT] Part 5 loaded – hitbox + speed + block ready")
-- ============================================================
-- Part 6 – Command Parser
-- ============================================================

local function processCommand(raw, callerId)
    if not BOT_ENABLED then return false, "LOCKED" end
    local uid = tonumber(callerId) or LocalPlayer.UserId
    if not Access.isAuthorized or not Access.isAuthorized(uid) then
        -- fallback allow owner
        if uid \~= LocalPlayer.UserId and uid \~= HVH.ControllerUserId then
            return false, "NO ACCESS"
        end
    end

    local cleaned = tostring(raw):lower():match("^%s*(.-)%s*$")
    local cmd, arg = cleaned:match("^(%S+)%s*(.-)$")
    arg = arg or ""

    -- HVH gate
    if HVH.handleText and HVH.handleText(raw, uid) then
        return true, "HVH handled"
    end

    -- ===== WEAPON =====
    if cmd == "w" or cmd == "weapon" then
        local id = arg:gsub("%s+", "")
        if id == "" or id == "list" then
            local list = {}
            for _, w in ipairs(WEAPON_LIST) do table.insert(list, w.id) end
            return true, "Weapons: " .. table.concat(list, ", ")
        end
        local ok, msg = setWeapon(id)
        notify("NEXORA WEAPON", msg)
        return ok, msg
    end

    -- ===== STYLE =====
    if cmd == "style" then
        local s = trimLower(arg)
        if s == "loop" or s == "attack" or s == "destroy" or s == "orbit" then
            attackStyle = s
            notify("NEXORA", "Attack style → " .. s)
            return true, "Style: " .. s
        end
        return false, "Use: style loop / attack / destroy / orbit"
    end

    -- ===== SINGLE ATTACK =====
    if cmd == "a" or cmd == "a1" then
        if arg == "" then return false, "Use: a <name>" end
        local target = findPlayerByName(arg)
        if not target then return false, "Player not found" end
        local ok, msg = startSingleAttack(target, attackStyle)
        notify("NEXORA ATTACK", msg)
        return ok, msg
    end

    -- ===== MULTI a2 / a3 / a10 ... =====
    local multiNum = cmd:match("^a(%d+)$")
    if multiNum then
        local names = {}
        for part in arg:gmatch("[^,]+") do
            local n = trimLower(part)
            if n \~= "" then table.insert(names, n) end
        end
        if #names == 0 then return false, "Use: a3 name1,name2,name3" end
        local ok, msg = startMultiAttack(names, attackStyle)
        notify("NEXORA ATTACK", msg)
        return ok, msg
    end

    -- ===== ATTACK ALL =====
    if cmd == "aa" or cmd == "attackall" then
        local style = trimLower(arg)
        if style == "" then style = attackStyle end
        local ok, msg = startAttackAll(style)
        notify("NEXORA ATTACK", msg or "Attack All started")
        return ok, msg or "Attack All"
    end

    if cmd == "ua" or cmd == "stop" then
        clearAttackTargets()
        notify("NEXORA ATTACK", "Attack stopped")
        return true, "Attack: OFF"
    end

    -- ===== M1 =====
    if cmd == "m1" then
        local a = trimLower(arg)
        if a == "on" then autoM1Enabled = true
        elseif a == "off" then autoM1Enabled = false
        elseif a == "" then autoM1Enabled = not autoM1Enabled
        elseif a == "status" then
            return true, "Auto-M1: " .. (autoM1Enabled and "ON" or "OFF")
        else
            return false, "Use: m1 / m1 on / m1 off"
        end
        notify("NEXORA", "Auto-M1: " .. (autoM1Enabled and "ON" or "OFF"))
        return true, "Auto-M1: " .. (autoM1Enabled and "ON" or "OFF")
    end

    -- ===== BLOCK =====
    if cmd == "b" then
        local ok, msg = setAutoBlock(true)
        notify("NEXORA BLOCK", msg)
        return ok, msg
    end
    if cmd == "ub" then
        local ok, msg = setAutoBlock(false)
        notify("NEXORA BLOCK", msg)
        return ok, msg
    end
    if cmd == "ob" then
        local a = trimLower(arg)
        if a == "on" then blockBreakerEnabled = true
        elseif a == "off" then blockBreakerEnabled = false
        elseif a == "" then blockBreakerEnabled = not blockBreakerEnabled
        else return false, "Use: ob / ob on / ob off" end
        notify("NEXORA BLOCK", "Block breaker: " .. (blockBreakerEnabled and "ON" or "OFF"))
        return true, "Block breaker: " .. (blockBreakerEnabled and "ON" or "OFF")
    end
    if cmd == "br" then
        local n = tonumber(arg)
        if not n then return false, "Use: br 20" end
        blockBreakRange = math.clamp(n, 5, 50)
        return true, "Block-break range: " .. blockBreakRange
    end

    -- ===== SPEED =====
    if cmd == "ws" then
        if arg == "" or arg == "status" then
            return true, SPEED_ENABLED and ("Speed: " .. SPEED_VALUE) or "Speed: OFF"
        end
        if arg == "off" or arg == "0" then return setWalkSpeed(0) end
        local n = tonumber(arg)
        if not n then return false, "Use: ws 30 / ws off" end
        return setWalkSpeed(n)
    end

    -- ===== HITBOX =====
    if cmd == "hb" or cmd == "hx" then
        local a = trimLower(arg)
        if a == "" then HITBOX_ENABLED = not HITBOX_ENABLED
        elseif a == "on" then HITBOX_ENABLED = true
        elseif a == "off" then HITBOX_ENABLED = false
        elseif a == "status" then
            return true, "Hitbox: " .. (HITBOX_ENABLED and "ON" or "OFF") .. " | Size: " .. HITBOX_SIZE
        else
            local n = tonumber(a)
            if n then
                HITBOX_SIZE = math.clamp(n, 2, 500)
                HITBOX_ENABLED = true
            else
                return false, "Use: hb 38 / hb on / hb off"
            end
        end
        updateAllHitboxes()
        notify("NEXORA HITBOX", "Hitbox: " .. (HITBOX_ENABLED and "ON" or "OFF") .. " | " .. HITBOX_SIZE)
        return true, "Hitbox updated"
    end

    -- ===== SAFE / IMMUNE =====
    if cmd == "sv" then
        local list = {}
        for part in arg:gmatch("[^,]+") do
            local q = trimLower(part)
            if q \~= "" then
                safeQueries[q] = safeQueries[q] or {}
                table.insert(list, q)
            end
        end
        if #list == 0 then return false, "Use: sv name1,name2" end
        updateAllHitboxes()
        notify("NEXORA", "Safe added")
        return true, "Safe added: " .. table.concat(list, ", ")
    end
    if cmd == "usv" then
        local removed = 0
        for part in arg:gmatch("[^,]+") do
            local q = trimLower(part)
            if safeQueries[q] then safeQueries[q] = nil removed = removed + 1 end
        end
        rebuildImmuneCaches()
        updateAllHitboxes()
        return removed > 0, "Safe removed: " .. removed
    end
    if cmd == "cs" then
        table.clear(safeQueries)
        table.clear(safeUserIds)
        updateAllHitboxes()
        return true, "Safe list cleared"
    end
    if cmd == "pi" then
        local added = 0
        for part in arg:gmatch("[^,]+") do
            local q = trimLower(part)
            if q \~= "" and not permImmuneQueries[q] then
                permImmuneQueries[q] = true
                permImmuneByQuery[q] = {}
                added = added + 1
            end
        end
        updateAllHitboxes()
        return true, "Permanent immune added: " .. added
    end
    if cmd == "upi" then
        local removed = 0
        for part in arg:gmatch("[^,]+") do
            local q = trimLower(part)
            if permImmuneQueries[q] then
                permImmuneQueries[q] = nil
                permImmuneByQuery[q] = nil
                removed = removed + 1
            end
        end
        rebuildImmuneCaches()
        updateAllHitboxes()
        return removed > 0, "Permanent immune removed: " .. removed
    end
    if cmd == "pic" then
        table.clear(permImmuneQueries)
        table.clear(permImmuneByQuery)
        table.clear(permImmuneUserIds)
        updateAllHitboxes()
        return true, "Permanent immunity cleared"
    end

    -- ===== NOCLIP =====
    if cmd == "nc" then
        local a = trimLower(arg)
        if a == "on" then NOCLIP_ENABLED = true
        elseif a == "off" then NOCLIP_ENABLED = false
        elseif a == "" then NOCLIP_ENABLED = not NOCLIP_ENABLED
        else return false, "Use: nc / nc on / nc off" end
        notify("NEXORA", "Noclip: " .. (NOCLIP_ENABLED and "ON" or "OFF"))
        return true, "Noclip: " .. (NOCLIP_ENABLED and "ON" or "OFF")
    end

    -- ===== RESET =====
    if cmd == "void" or cmd == "vr" then
        task.spawn(function() performVoidReset(false) end)
        return true, "Void reset triggered"
    end
    if cmd == "reset" then
        performNormalReset()
        return true, "Normal reset"
    end

    -- ===== UI =====
    if cmd == "cl" or cmd == "c" or cmd == "cmds" then
        local vis = CommandCenter.toggle and CommandCenter.toggle()
        return true, vis and "Command Center: OPEN" or "Command Center: CLOSED"
    end

    -- ===== HVH =====
    if cmd == "hvh" then
        if not HVH.isController(uid) then
            return false, "Only @" .. HVH.ControllerName .. " can control HVH"
        end
        if arg == "" or arg == "on" then
            HVH.enable()
            return true, "HVH ON"
        elseif arg == "off" then
            HVH.disable()
            return true, "HVH OFF"
        elseif arg == "status" then
            return true, "HVH: " .. (HVH.Enabled and "ON" or "OFF")
        end
        return false, "Use: hvh on / off / status"
    end

    return false, "Unknown command"
end

-- Access helper (minimal)
Access.isAuthorized = function(uid)
    local id = tonumber(uid)
    if not id then return false end
    if id == LocalPlayer.UserId then return true end
    if id == HVH.ControllerUserId then return true end
    if Access.Temporary[id] or Access.Permanent[id] then return true end
    return false
end

print("[NEXORA+CT] Part 6 loaded – command parser ready")
-- ============================================================
-- Part 7 – Nexora Command Center GUI
-- ============================================================

CommandCenter.create = function()
    if CommandCenter.Gui and CommandCenter.Gui.Parent then return end
    local parent = getUIParent()
    local old = parent:FindFirstChild("NexoraCommandCenter")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "NexoraCommandCenter"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 1000000
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent
    CommandCenter.Gui = gui

    local launcher = Instance.new("TextButton")
    launcher.Name = "Launcher"
    launcher.Size = UDim2.fromOffset(66, 32)
    launcher.Position = UDim2.new(1, -78, 0.5, -16)
    launcher.BackgroundColor3 = COLORS.Surface
    launcher.BorderSizePixel = 0
    launcher.Text = "CMD"
    launcher.TextColor3 = COLORS.AccentLight
    launcher.Font = Enum.Font.GothamBold
    launcher.TextSize = 11
    launcher.AutoButtonColor = false
    launcher.Parent = gui
    Instance.new("UICorner", launcher).CornerRadius = UDim.new(0, 9)
    addStroke(launcher, 0.25)
    CommandCenter.Launcher = launcher

    local main = Instance.new("Frame")
    main.Name = "MainFrame"
    main.AnchorPoint = Vector2.new(0.5, 0.5)
    main.Size = UDim2.new(0.86, 0, 0.78, 0)
    main.Position = UDim2.fromScale(0.5, 0.5)
    main.BackgroundColor3 = COLORS.Panel
    main.BorderSizePixel = 0
    main.Active = true
    main.Draggable = true
    main.Visible = false
    main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
    addStroke(main, 0.18)
    CommandCenter.Frame = main

    local sc = Instance.new("UISizeConstraint")
    sc.MinSize = Vector2.new(360, 340)
    sc.MaxSize = Vector2.new(580, 480)
    sc.Parent = main

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, COLORS.Panel),
        ColorSequenceKeypoint.new(1, COLORS.PanelDeep)
    })
    grad.Rotation = 115
    grad.Parent = main

    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, -24, 0, 2)
    line.Position = UDim2.new(0, 12, 0, 52)
    line.BackgroundColor3 = COLORS.Accent
    line.BorderSizePixel = 0
    line.Parent = main
    Instance.new("UICorner", line).CornerRadius = UDim.new(1, 0)

    local logo = Instance.new("TextLabel")
    logo.Size = UDim2.fromOffset(34, 34)
    logo.Position = UDim2.fromOffset(12, 9)
    logo.BackgroundColor3 = COLORS.Accent
    logo.BorderSizePixel = 0
    logo.Text = "NX"
    logo.TextColor3 = COLORS.ButtonText
    logo.Font = Enum.Font.GothamBlack
    logo.TextSize = 12
    logo.Parent = main
    Instance.new("UICorner", logo).CornerRadius = UDim.new(0, 9)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -106, 0, 22)
    title.Position = UDim2.fromOffset(56, 7)
    title.BackgroundTransparency = 1
    title.Text = "NEXORA COMMAND CENTER"
    title.TextColor3 = COLORS.Text
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = main

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -106, 0, 16)
    sub.Position = UDim2.fromOffset(56, 27)
    sub.BackgroundTransparency = 1
    sub.Text = "Search | click | run"
    sub.TextColor3 = COLORS.Muted
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = main

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(34, 34)
    closeBtn.Position = UDim2.new(1, -44, 0, 9)
    closeBtn.BackgroundColor3 = COLORS.Surface
    closeBtn.BorderSizePixel = 0
    closeBtn.Text = "X"
    closeBtn.TextColor3 = COLORS.AccentLight
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 20
    closeBtn.AutoButtonColor = false
    closeBtn.Parent = main
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 9)

    local searchBox = Instance.new("TextBox")
    searchBox.Size = UDim2.new(1, -94, 0, 34)
    searchBox.Position = UDim2.fromOffset(12, 62)
    searchBox.BackgroundColor3 = COLORS.Surface
    searchBox.BorderSizePixel = 0
    searchBox.Text = ""
    searchBox.PlaceholderText = "  Search commands..."
    searchBox.PlaceholderColor3 = COLORS.Muted
    searchBox.TextColor3 = COLORS.Text
    searchBox.ClearTextOnFocus = false
    searchBox.Font = Enum.Font.Gotham
    searchBox.TextSize = 12
    searchBox.TextXAlignment = Enum.TextXAlignment.Left
    searchBox.Parent = main
    Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 8)
    addStroke(searchBox, 0.65)
    CommandCenter.SearchBox = searchBox

    local countLabel = Instance.new("TextLabel")
    countLabel.Size = UDim2.fromOffset(62, 34)
    countLabel.Position = UDim2.new(1, -74, 0, 62)
    countLabel.BackgroundColor3 = COLORS.Surface
    countLabel.BorderSizePixel = 0
    countLabel.TextColor3 = COLORS.AccentLight
    countLabel.Font = Enum.Font.GothamBold
    countLabel.TextSize = 10
    countLabel.Parent = main
    Instance.new("UICorner", countLabel).CornerRadius = UDim.new(0, 8)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "Commands"
    scroll.Size = UDim2.new(1, -24, 1, -180)
    scroll.Position = UDim2.fromOffset(12, 106)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = COLORS.Accent
    scroll.CanvasSize = UDim2.new()
    scroll.Parent = main

    local listLayout = Instance.new("UIListLayout")
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Padding = UDim.new(0, 6)
    listLayout.Parent = scroll

    local feedback = Instance.new("TextLabel")
    feedback.Size = UDim2.new(1, -24, 0, 18)
    feedback.Position = UDim2.new(0, 12, 1, -70)
    feedback.BackgroundTransparency = 1
    feedback.Text = "Ready"
    feedback.TextColor3 = COLORS.Muted
    feedback.Font = Enum.Font.Gotham
    feedback.TextSize = 10
    feedback.TextXAlignment = Enum.TextXAlignment.Left
    feedback.TextTruncate = Enum.TextTruncate.AtEnd
    feedback.Parent = main
    CommandCenter.Feedback = feedback

    local commandBox = Instance.new("TextBox")
    commandBox.Size = UDim2.new(1, -100, 0, 38)
    commandBox.Position = UDim2.new(0, 12, 1, -48)
    commandBox.BackgroundColor3 = COLORS.Surface
    commandBox.BorderSizePixel = 0
    commandBox.Text = ""
    commandBox.PlaceholderText = "  Type command  e.g. a player"
    commandBox.PlaceholderColor3 = COLORS.Muted
    commandBox.TextColor3 = COLORS.Text
    commandBox.ClearTextOnFocus = false
    commandBox.Font = Enum.Font.Code
    commandBox.TextSize = 13
    commandBox.TextXAlignment = Enum.TextXAlignment.Left
    commandBox.Parent = main
    Instance.new("UICorner", commandBox).CornerRadius = UDim.new(0, 8)
    addStroke(commandBox, 0.55)
    CommandCenter.CommandBox = commandBox

    local runBtn = Instance.new("TextButton")
    runBtn.Size = UDim2.fromOffset(70, 38)
    runBtn.Position = UDim2.new(1, -82, 1, -48)
    runBtn.BackgroundColor3 = COLORS.Accent
    runBtn.BorderSizePixel = 0
    runBtn.Text = "RUN"
    runBtn.TextColor3 = COLORS.ButtonText
    runBtn.Font = Enum.Font.GothamBlack
    runBtn.TextSize = 12
    runBtn.AutoButtonColor = false
    runBtn.Parent = main
    Instance.new("UICorner", runBtn).CornerRadius = UDim.new(0, 8)

    local COMMAND_LIST = {
        {"COMBAT", "a [player]", "Single target attack", "a "},
        {"COMBAT", "a3 name1,name2", "Multi target sequential", "a3 "},
        {"COMBAT", "aa [style]", "Attack all players", "aa orbit"},
        {"COMBAT", "ua", "Stop attack", "ua"},
        {"COMBAT", "style loop/attack/destroy/orbit", "Set attack style", "style "},
        {"COMBAT", "m1 / m1 on/off", "Toggle Auto-M1", "m1"},
        {"WEAPON", "w knife/ss/axe/katana", "Switch single weapon", "w "},
        {"WEAPON", "w axe+ss / katana+axe ...", "Combo weapons", "w "},
        {"BLOCK", "b / ub", "AutoBlock on/off", "b"},
        {"BLOCK", "ob", "Block breaker toggle", "ob"},
        {"MOVEMENT", "ws [0-500]", "Walk speed", "ws "},
        {"MOVEMENT", "nc", "Noclip toggle", "nc"},
        {"HITBOX", "hb [size] / on/off", "Hitbox control", "hb "},
        {"IMMUNE", "sv / usv / cs", "Temp safe list", "sv "},
        {"IMMUNE", "pi / upi / pic", "Permanent immune", "pi "},
        {"RESET", "void / vr", "Void sink reset", "void"},
        {"RESET", "reset", "Normal reset", "reset"},
        {"HVH", "hvh on/off/status", "HVH control", "hvh "},
        {"UI", "cl / c", "Toggle this panel", "cl"},
    }

    local function setFeedback(text, ok)
        feedback.Text = tostring(text or "Done")
        feedback.TextColor3 = ok and COLORS.Success or COLORS.Error
    end

    local function runCmd()
        local text = commandBox.Text:match("^%s*(.-)%s*$")
        if text == "" then setFeedback("Type a command first", false) return end
        local ok, msg = processCommand(text, LocalPlayer.UserId)
        setFeedback(msg, ok)
    end

    local function rebuildList()
        for _, c in ipairs(scroll:GetChildren()) do
            if c:IsA("GuiObject") then c:Destroy() end
        end
        local filter = searchBox.Text:lower():match("^%s*(.-)%s*$")
        local shown = 0
        for i, entry in ipairs(COMMAND_LIST) do
            local hay = (entry[1] .. " " .. entry[2] .. " " .. entry[3]):lower()
            if filter == "" or hay:find(filter, 1, true) then
                shown = shown + 1
                local row = Instance.new("TextButton")
                row.LayoutOrder = i
                row.Size = UDim2.new(1, -5, 0, 48)
                row.BackgroundColor3 = COLORS.Surface
                row.BackgroundTransparency = 0.12
                row.BorderSizePixel = 0
                row.Text = ""
                row.AutoButtonColor = false
                row.Parent = scroll
                Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

                local cat = Instance.new("TextLabel")
                cat.Size = UDim2.fromOffset(76, 18)
                cat.Position = UDim2.fromOffset(8, 6)
                cat.BackgroundColor3 = COLORS.PanelDeep
                cat.BorderSizePixel = 0
                cat.Text = entry[1]
                cat.TextColor3 = COLORS.Accent
                cat.Font = Enum.Font.GothamBold
                cat.TextSize = 8
                cat.Parent = row
                Instance.new("UICorner", cat).CornerRadius = UDim.new(1, 0)

                local syn = Instance.new("TextLabel")
                syn.Size = UDim2.new(0.42, -14, 0, 20)
                syn.Position = UDim2.fromOffset(8, 24)
                syn.BackgroundTransparency = 1
                syn.Text = entry[2]
                syn.TextColor3 = COLORS.Text
                syn.Font = Enum.Font.Code
                syn.TextSize = 11
                syn.TextXAlignment = Enum.TextXAlignment.Left
                syn.TextTruncate = Enum.TextTruncate.AtEnd
                syn.Parent = row

                local desc = Instance.new("TextLabel")
                desc.Size = UDim2.new(0.58, -12, 1, -10)
                desc.Position = UDim2.new(0.42, 4, 0, 5)
                desc.BackgroundTransparency = 1
                desc.Text = entry[3]
                desc.TextColor3 = COLORS.Muted
                desc.Font = Enum.Font.Gotham
                desc.TextSize = 10
                desc.TextWrapped = true
                desc.TextXAlignment = Enum.TextXAlignment.Left
                desc.TextYAlignment = Enum.TextYAlignment.Center
                desc.Parent = row

                row.MouseEnter:Connect(function() row.BackgroundTransparency = 0 end)
                row.MouseLeave:Connect(function() row.BackgroundTransparency = 0.12 end)
                row.MouseButton1Click:Connect(function()
                    commandBox.Text = entry[4]
                    commandBox:CaptureFocus()
                    commandBox.CursorPosition = #commandBox.Text + 1
                    feedback.Text = "Selected: " .. entry[2]
                    feedback.TextColor3 = COLORS.AccentLight
                end)
            end
        end
        countLabel.Text = tostring(shown) .. " CMD"
        task.defer(function()
            scroll.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 6)
        end)
    end

    closeBtn.MouseButton1Click:Connect(function() main.Visible = false end)
    launcher.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)
    runBtn.MouseButton1Click:Connect(runCmd)
    commandBox.FocusLost:Connect(function(enter) if enter then runCmd() end end)
    searchBox:GetPropertyChangedSignal("Text"):Connect(rebuildList)
    listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 6)
    end)
    rebuildList()
end

CommandCenter.toggle = function()
    CommandCenter.create()
    if not CommandCenter.Frame then return false end
    CommandCenter.Frame.Visible = not CommandCenter.Frame.Visible
    return CommandCenter.Frame.Visible
end

print("[NEXORA+CT] Part 7 loaded – GUI ready")
-- ============================================================
-- Part 8 – HVH full + Chat listeners + Boot + Auth gate
-- ============================================================

-- HVH core
HVH.isController = function(userId)
    local id = tonumber(userId)
    if not id then return false end
    if id == HVH.ControllerUserId then return true end
    local plr = Players:GetPlayerByUserId(id)
    if plr and plr.Name:lower() == HVH.ControllerName:lower() then
        HVH.ControllerUserId = id
        return true
    end
    return false
end

HVH.registerParticipant = function(uid)
    local id = tonumber(uid)
    if not HVH.Enabled or not id then return false end
    if not Players:GetPlayerByUserId(id) then return false end
    local isNew = HVH.Participants[id] \~= true
    HVH.Participants[id] = true
    if id \~= LocalPlayer.UserId then
        HVH.ImmuneUserIds[id] = true
    end
    if isNew then task.defer(updateAllHitboxes) end
    return true
end

HVH.removeParticipant = function(uid)
    local id = tonumber(uid)
    if not id then return end
    HVH.Participants[id] = nil
    HVH.ImmuneUserIds[id] = nil
    HVH.ProvisionalImmuneUserIds[id] = nil
    if BOT_ENABLED then task.defer(updateAllHitboxes) end
end

HVH.enable = function()
    if not HVH.Enabled then
        HVH.PreviousAutoBlock = autoBlockEnabled
    end
    HVH.Enabled = true
    HVH.DiscoveryUntil = 0
    HVH.RosterLockAt = 0
    HVH.StagingStarted = false
    HVH.FormationLocked = false
    HVH.TargetUserId = nil
    table.clear(HVH.LockedParticipantIds)
    table.clear(HVH.Participants)
    table.clear(HVH.ImmuneUserIds)
    table.clear(HVH.ProvisionalImmuneUserIds)
    HVH.registerParticipant(LocalPlayer.UserId)
    setAutoBlock(false)
    notify("NEXORA HVH", "ON")
end

HVH.disable = function()
    if not HVH.Enabled then return end
    local restore = HVH.PreviousAutoBlock == true
    HVH.Enabled = false
    HVH.TargetUserId = nil
    table.clear(HVH.Participants)
    table.clear(HVH.ImmuneUserIds)
    table.clear(HVH.ProvisionalImmuneUserIds)
    clearAttackTargets()
    setAutoBlock(restore)
    task.defer(updateAllHitboxes)
    notify("NEXORA HVH", "OFF")
end

HVH.handleText = function(text, userId)
    local cleaned = tostring(text or ""):lower():match("^%s*(.-)%s*$")
    local cmd, arg = cleaned:match("^(%S+)%s*(.-)$")
    local isCtrl = HVH.isController(userId)

    if cmd == "hvh" then
        if isCtrl then
            if arg == "" or arg == "on" then HVH.enable()
            elseif arg == "off" then HVH.disable()
            elseif arg == "status" then
                local c = 0
                for _ in pairs(HVH.Participants) do c = c + 1 end
                notify("NEXORA HVH", (HVH.Enabled and "ON" or "OFF") .. " | Clients: " .. c)
            end
        elseif tonumber(userId) == LocalPlayer.UserId then
            notify("NEXORA HVH", "Only @" .. HVH.ControllerName .. " can control HVH")
        end
        return true
    end

    if HVH.Enabled and isCtrl and (cmd == "a" or cmd == "a1" or cmd:match("^a%d+$")) then
        -- controller can force attacks – fall through to normal parser
        return false
    end

    if HVH.Enabled and not isCtrl and (cmd == "a" or cmd == "ua" or cmd == "a1" or cmd:match("^a%d+$") or cmd == "aa") then
        if tonumber(userId) == LocalPlayer.UserId then
            notify("NEXORA HVH", "Attack controlled by @" .. HVH.ControllerName)
        end
        return true
    end
    return false
end

-- Chat / input listeners
local function startListeners()
    if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
        TextChatService.MessageReceived:Connect(function(msg)
            local src = msg.TextSource
            if not src then return end
            if HVH.handleText(msg.Text, src.UserId) then return end
            if Access.isAuthorized(src.UserId) then
                processCommand(msg.Text, src.UserId)
            end
        end)
    else
        local function hook(plr)
            plr.Chatted:Connect(function(text)
                if HVH.handleText(text, plr.UserId) then return end
                if Access.isAuthorized(plr.UserId) then
                    processCommand(text, plr.UserId)
                end
            end)
        end
        for _, plr in ipairs(Players:GetPlayers()) do hook(plr) end
        Players.PlayerAdded:Connect(hook)
    end

    UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.KeyCode == Enum.KeyCode.E then
            autoM1Enabled = not autoM1Enabled
            notify("NEXORA", "Auto-M1: " .. (autoM1Enabled and "ON" or "OFF"))
        end
    end)
end

-- Anti AFK
LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- Boot
local function boot()
    startListeners()
    CommandCenter.create()
    -- lock controller id
    HVH.ControllerUserId = 3156967979
    task.spawn(function()
        pcall(function()
            local id = Players:GetUserIdFromNameAsync(HVH.ControllerName)
            if tonumber(id) then HVH.ControllerUserId = tonumber(id) end
        end)
        HVH.ControllerUserId = 3156967979 -- force your id
    end)
    notify("NEXORA", "Loaded – type cl or press CMD")
    print("[NEXORA+CT] Boot complete | Controller: Markarenoob | ID: 3156967979")
end

-- Auth gate (no credit text)
local function destroyAuthGui()
    local candidates = { LocalPlayer:FindFirstChild("PlayerGui"), CoreGui }
    pcall(function()
        if type(gethui) == "function" then
            table.insert(candidates, gethui())
        end
    end)
    for _, parent in ipairs(candidates) do
        if parent then
            local g = parent:FindFirstChild("NexoraAuth")
            if g then g:Destroy() end
        end
    end
end

destroyAuthGui()

local function showAuth()
    local ok, key = pcall(function()
        return game:HttpGet("https://pastebin.com/raw/Zzm88Btu")
    end)
    if not ok then
        LocalPlayer:Kick("Failed to connect to Password Server")
        return
    end
    local password = tostring(key):gsub("%s+", "")
    if password == "" then
        LocalPlayer:Kick("Password Server returned empty key")
        return
    end

    local attempts = 0
    local locking = false
    local parent = getUIParent()

    local authGui = Instance.new("ScreenGui")
    authGui.Name = "NexoraAuth"
    authGui.ResetOnSpawn = false
    authGui.DisplayOrder = 1000000
    authGui.IgnoreGuiInset = true
    authGui.Parent = parent

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, 160)
    frame.Position = UDim2.new(0.5, -150, 0.5, -80)
    frame.BackgroundColor3 = COLORS.Panel
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = authGui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
    addStroke(frame, 0.15)

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, COLORS.Panel),
        ColorSequenceKeypoint.new(1, COLORS.PanelDeep)
    })
    grad.Rotation = 115
    grad.Parent = frame

    local line = Instance.new("Frame")
    line.Size = UDim2.new(0.72, 0, 0, 2)
    line.Position = UDim2.new(0.14, 0, 0, 39)
    line.BackgroundColor3 = COLORS.Accent
    line.BorderSizePixel = 0
    line.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundTransparency = 1
    title.Text = "NEXORA  //  LOCKED"
    title.TextColor3 = COLORS.Text
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 20
    title.Parent = frame

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(0.8, 0, 0, 40)
    input.Position = UDim2.new(0.1, 0, 0.3, 0)
    input.BackgroundColor3 = COLORS.Surface
    input.TextColor3 = COLORS.Text
    input.PlaceholderColor3 = COLORS.Muted
    input.PlaceholderText = "Enter Key..."
    input.Text = ""
    input.ClearTextOnFocus = false
    input.Font = Enum.Font.Gotham
    input.TextSize = 14
    input.Parent = frame
    Instance.new("UICorner", input).CornerRadius = UDim.new(0, 6)
    addStroke(input, 0.55)

    local loginBtn = Instance.new("TextButton")
    loginBtn.Size = UDim2.new(0.8, 0, 0, 35)
    loginBtn.Position = UDim2.new(0.1, 0, 0.65, 0)
    loginBtn.BackgroundColor3 = COLORS.Accent
    loginBtn.Text = "LOGIN"
    loginBtn.TextColor3 = COLORS.ButtonText
    loginBtn.Font = Enum.Font.GothamBold
    loginBtn.TextSize = 14
    loginBtn.Parent = frame
    Instance.new("UICorner", loginBtn).CornerRadius = UDim.new(0, 6)
    addStroke(loginBtn, 0.4)

    local function tryLogin()
        if locking or BOT_ENABLED then return end
        locking = true
        if input.Text:gsub("%s+", "") == password then
            BOT_ENABLED = true
            loginBtn.Text = "SUCCESS"
            loginBtn.BackgroundColor3 = COLORS.Success
            task.wait(0.35)
            authGui:Destroy()
            boot()
            return
        end
        attempts = attempts + 1
        loginBtn.BackgroundColor3 = COLORS.Error
        loginBtn.Text = "WRONG (" .. attempts .. "/3)"
        if attempts >= 3 then
            LocalPlayer:Kick("Access Denied")
            return
        end
        task.wait(0.85)
        input.Text = ""
        loginBtn.Text = "LOGIN"
        loginBtn.BackgroundColor3 = COLORS.Accent
        locking = false
        input:CaptureFocus()
    end

    loginBtn.MouseButton1Click:Connect(tryLogin)
    input.FocusLost:Connect(function(enter)
        if enter then tryLogin() end
    end)
end

showAuth()

print("[NEXORA+CT] ==============================")
print("[NEXORA+CT] Full script loaded")
print("[NEXORA+CT] Controller : Markarenoob")
print("[NEXORA+CT] HVH Owner  : 3156967979")
-- ============================================================
-- Part 9 – Full Hunt System (server hop + engage)
-- ============================================================

local HUNT_LIST_FILE      = "Nexora_Hunt_List_" .. tostring(LocalPlayer.UserId) .. ".json"
local HUNT_BLACKLIST_FILE = "Nexora_Hunt_Blacklist_" .. tostring(LocalPlayer.UserId) .. ".json"
local HUNT_HOP_STATE_FILE = "Nexora_Hunt_Hopping_" .. tostring(LocalPlayer.UserId) .. ".txt"
local HUNT_VISITED_FILE   = "Nexora_Hunt_Visited_" .. tostring(LocalPlayer.UserId) .. ".json"
local HUNT_RESUME_KEY     = "NexoraHuntHopResumeAt_" .. tostring(LocalPlayer.UserId)

Hunt.QueryFile        = HUNT_LIST_FILE
Hunt.BlacklistFile    = HUNT_BLACKLIST_FILE
Hunt.HopStateFile     = HUNT_HOP_STATE_FILE
Hunt.VisitedFile      = HUNT_VISITED_FILE
Hunt.ResumeKey        = HUNT_RESUME_KEY
Hunt.InitialHopDelay  = 5
Hunt.TargetLeftHopDelay = 30
Hunt.HopStateMaxAge   = 300
Hunt.Queries          = {}
Hunt.Blacklist        = {}
Hunt.Loaded           = false
Hunt.ResumingFromHop  = false
Hunt.EngagedUserId    = nil
Hunt.Started          = false
Hunt.IsHopping        = false
Hunt.StopRequested    = false
Hunt.HopGeneration    = 0
Hunt.HopTimerActive   = false
Hunt.HopCountdownRemaining = 0
Hunt.FoundAnnounced   = false

local function loadNormalizedList(filename)
    if type(readfile) \~= "function" then return {} end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(filename))
    end)
    if not ok or type(data) \~= "table" then return {} end
    local result, seen = {}, {}
    for _, entry in ipairs(data) do
        local cleaned = tostring(entry):lower():match("^%s*(.-)%s*$")
        if cleaned \~= "" and not seen[cleaned] then
            seen[cleaned] = true
            table.insert(result, cleaned)
        end
    end
    return result
end

local function saveNormalizedList(filename, list)
    if type(writefile) \~= "function" then return false end
    return pcall(function()
        writefile(filename, HttpService:JSONEncode(list))
    end)
end

Hunt.loadState = function()
    if Hunt.Loaded then return end
    Hunt.Loaded = true
    Hunt.Blacklist = loadNormalizedList(Hunt.BlacklistFile)
    -- resume check
    local now = os.time()
    local resumed = false
    if type(readfile) == "function" then
        local ok, stamp = pcall(function() return tonumber(readfile(Hunt.HopStateFile)) end)
        if ok and stamp and math.abs(now - stamp) <= Hunt.HopStateMaxAge then
            resumed = true
        end
    end
    local env = type(getgenv) == "function" and getgenv() or _G
    if not resumed and env and tonumber(env[Hunt.ResumeKey]) then
        if math.abs(now - tonumber(env[Hunt.ResumeKey])) <= Hunt.HopStateMaxAge then
            resumed = true
        end
    end
    Hunt.ResumingFromHop = resumed
    if resumed then
        Hunt.Queries = loadNormalizedList(Hunt.QueryFile)
    else
        Hunt.Queries = {}
    end
    if #Hunt.Queries == 0 then
        Hunt.ResumingFromHop = false
    end
end

Hunt.saveQueries = function()
    return saveNormalizedList(Hunt.QueryFile, Hunt.Queries)
end

Hunt.saveBlacklist = function()
    return saveNormalizedList(Hunt.BlacklistFile, Hunt.Blacklist)
end

Hunt.writeHopState = function()
    local now = os.time()
    local env = type(getgenv) == "function" and getgenv() or _G
    if env then env[Hunt.ResumeKey] = now end
    if type(writefile) == "function" then
        pcall(function() writefile(Hunt.HopStateFile, tostring(now)) end)
    end
end

Hunt.clearHopState = function()
    local env = type(getgenv) == "function" and getgenv() or _G
    if env then env[Hunt.ResumeKey] = nil end
    if type(delfile) == "function" then
        pcall(function() delfile(Hunt.HopStateFile) end)
    end
end

Hunt.isBlacklisted = function(plr)
    for _, entry in ipairs(Hunt.Blacklist) do
        if plr.Name:lower():find(entry, 1, true) or plr.DisplayName:lower():find(entry, 1, true) then
            return true
        end
    end
    return false
end

Hunt.isTarget = function(plr)
    if not plr or plr == LocalPlayer or Hunt.isBlacklisted(plr) or isImmune(plr) then
        return false
    end
    for _, q in ipairs(Hunt.Queries) do
        if plr.Name:lower():find(q, 1, true) or plr.DisplayName:lower():find(q, 1, true) then
            return true
        end
    end
    return false
end

Hunt.findCurrentTarget = function()
    for _, plr in ipairs(Players:GetPlayers()) do
        if Hunt.isTarget(plr) then return plr end
    end
    return nil
end

Hunt.engageTarget = function(plr)
    if not BOT_ENABLED or not Hunt.isTarget(plr) then return false end
    if Hunt.EngagedUserId == plr.UserId and attackTargetUserId == plr.UserId then
        Hunt.IsHopping = false
        Hunt.clearHopState()
        return true
    end
    Hunt.StopRequested = false
    Hunt.IsHopping = false
    Hunt.clearHopState()
    if HVH.Enabled then HVH.disable() end
    Hunt.EngagedUserId = plr.UserId
    startSingleAttack(plr, attackStyle)
    if not Hunt.FoundAnnounced then
        Hunt.FoundAnnounced = true
    end
    notify("NEXORA HUNT", "Found " .. plr.Name .. " – engaging")
    return true
end

Hunt.scanAndEngage = function()
    if not BOT_ENABLED or Hunt.StopRequested or #Hunt.Queries == 0 then return nil end
    local engaged = Hunt.EngagedUserId and Players:GetPlayerByUserId(Hunt.EngagedUserId)
    if engaged and Hunt.isTarget(engaged) and attackTargetUserId == engaged.UserId then
        return engaged
    end
    local target = Hunt.findCurrentTarget()
    if target and Hunt.engageTarget(target) then return target end
    return nil
end

Hunt.cancelHopCountdown = function()
    Hunt.HopGeneration = Hunt.HopGeneration + 1
    Hunt.HopTimerActive = false
    Hunt.HopCountdownRemaining = 0
end

Hunt.scheduleHop = function(delay, message)
    if Hunt.HopTimerActive or Hunt.IsHopping or Hunt.StopRequested or #Hunt.Queries == 0 then
        return false
    end
    if Hunt.scanAndEngage() then return false end
    Hunt.HopGeneration = Hunt.HopGeneration + 1
    local gen = Hunt.HopGeneration
    Hunt.HopTimerActive = true
    Hunt.HopCountdownRemaining = math.max(0, tonumber(delay) or 0)
    notify("NEXORA HUNT", message .. " Type x to cancel.")
    task.spawn(function()
        while Hunt.HopCountdownRemaining > 0 do
            if gen \~= Hunt.HopGeneration or Hunt.StopRequested or #Hunt.Queries == 0 then return end
            if Hunt.scanAndEngage() then
                notify("NEXORA HUNT", "Target detected – hop cancelled")
                return
            end
            task.wait(1)
            Hunt.HopCountdownRemaining = Hunt.HopCountdownRemaining - 1
        end
        if gen \~= Hunt.HopGeneration or Hunt.StopRequested then return end
        Hunt.HopTimerActive = false
        Hunt.initiateServerHop(false)
    end)
    return true
end

Hunt.initiateServerHop = function(force)
    if Hunt.IsHopping then return false end
    if Hunt.StopRequested or (#Hunt.Queries == 0 and not force) then return false end
    if #Hunt.Queries > 0 and Hunt.scanAndEngage() then
        notify("NEXORA HUNT", "Hop cancelled – target still here")
        return false
    end
    Hunt.cancelHopCountdown()
    Hunt.IsHopping = true
    Hunt.HopGeneration = Hunt.HopGeneration + 1
    local gen = Hunt.HopGeneration
    task.spawn(function()
        notify("NEXORA HUNT", "Searching for new server...")
        local cursor = ""
        local fail = 0
        while gen == Hunt.HopGeneration and Hunt.IsHopping and not Hunt.StopRequested do
            if #Hunt.Queries > 0 and Hunt.scanAndEngage() then
                notify("NEXORA HUNT", "Target found – hop cancelled")
                Hunt.IsHopping = false
                return
            end
            local data = nil
            for _, base in ipairs({
                "https://games.roproxy.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&limit=100",
                "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&limit=100",
            }) do
                local url = cursor \~= "" and (base .. "&cursor=" .. HttpService:UrlEncode(cursor)) or base
                local ok, decoded = pcall(function()
                    return HttpService:JSONDecode(game:HttpGet(url))
                end)
                if ok and type(decoded) == "table" and type(decoded.data) == "table" then
                    data = decoded
                    break
                end
            end
            if not data then
                fail = fail + 1
                cursor = ""
                if fail > 3 then
                    Hunt.writeHopState()
                    pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
                    task.wait(5)
                else
                    task.wait(2)
                end
            else
                fail = 0
                local found = false
                for _, server in ipairs(data.data) do
                    if gen \~= Hunt.HopGeneration or Hunt.StopRequested then break end
                    if type(server) == "table" and server.id
                        and tonumber(server.playing) and tonumber(server.maxPlayers)
                        and tonumber(server.playing) < tonumber(server.maxPlayers)
                        and tostring(server.id) \~= game.JobId then
                        found = true
                        Hunt.writeHopState()
                        notify("NEXORA HUNT", "Teleporting...")
                        pcall(function()
                            TeleportService:TeleportToPlaceInstance(game.PlaceId, tostring(server.id), LocalPlayer)
                        end)
                        task.wait(12)
                        if gen \~= Hunt.HopGeneration or Hunt.StopRequested then return end
                    end
                end
                if data.nextPageCursor and data.nextPageCursor \~= "null" then
                    cursor = tostring(data.nextPageCursor)
                else
                    cursor = ""
                    if not found then task.wait(1.5) end
                end
            end
        end
        if gen == Hunt.HopGeneration then Hunt.IsHopping = false end
    end)
    return true
end

Hunt.stopHuntAndAttack = function()
    Hunt.StopRequested = true
    Hunt.IsHopping = false
    Hunt.cancelHopCountdown()
    table.clear(Hunt.Queries)
    Hunt.FoundAnnounced = false
    Hunt.saveQueries()
    Hunt.clearHopState()
    Hunt.EngagedUserId = nil
    clearAttackTargets()
end

Hunt.handleCommand = function(cmd, arg)
    if cmd == "hs" then
        local state = Hunt.EngagedUserId and "ENGAGED" or (Hunt.IsHopping and "HOPPING" or (#Hunt.Queries > 0 and "SEARCHING" or "OFF"))
        return true, state .. " | Targets: " .. (#Hunt.Queries > 0 and table.concat(Hunt.Queries, ", ") or "none")
    end
    if cmd == "x" then
        Hunt.stopHuntAndAttack()
        return true, "Hunt stopped"
    end
    if cmd == "hp" then
        Hunt.StopRequested = false
        local ok = Hunt.initiateServerHop(true)
        return ok, ok and "Server hop started" or "Hop unavailable"
    end
    if cmd == "h" then
        local names = {}
        for part in tostring(arg):gmatch("[^,]+") do
            local n = trimLower(part)
            if n \~= "" and not table.find(Hunt.Queries, n) then
                table.insert(Hunt.Queries, n)
                table.insert(names, n)
            end
        end
        if #names == 0 and #Hunt.Queries == 0 then return false, "Use: h player1,player2" end
        Hunt.StopRequested = false
        Hunt.FoundAnnounced = false
        Hunt.saveQueries()
        local engaged = Hunt.scanAndEngage()
        if engaged then return true, "Hunting: " .. engaged.Name end
        Hunt.scheduleHop(Hunt.InitialHopDelay, "Target not found – hopping in 5s.")
        return true, "Hunt waiting: " .. table.concat(Hunt.Queries, ", ")
    end
    if cmd == "uh" then
        if arg == "" then
            table.clear(Hunt.Queries)
        else
            for part in arg:gmatch("[^,]+") do
                local n = trimLower(part)
                for i = #Hunt.Queries, 1, -1 do
                    if Hunt.Queries[i] == n then table.remove(Hunt.Queries, i) end
                end
            end
        end
        Hunt.saveQueries()
        if #Hunt.Queries == 0 then Hunt.stopHuntAndAttack() end
        return true, "Hunt list updated"
    end
    if cmd == "hi" then
        for part in arg:gmatch("[^,]+") do
            local n = trimLower(part)
            if n \~= "" and not table.find(Hunt.Blacklist, n) then
                table.insert(Hunt.Blacklist, n)
            end
        end
        Hunt.saveBlacklist()
        return true, "Blacklist updated"
    end
    if cmd == "uhi" or cmd == "hic" then
        if cmd == "hic" or arg == "" then
            table.clear(Hunt.Blacklist)
        else
            for part in arg:gmatch("[^,]+") do
                local n = trimLower(part)
                for i = #Hunt.Blacklist, 1, -1 do
                    if Hunt.Blacklist[i] == n then table.remove(Hunt.Blacklist, i) end
                end
            end
        end
        Hunt.saveBlacklist()
        return true, "Blacklist updated"
    end
    return false, "Unknown hunt command"
end

-- wire hunt commands into main parser
local oldProcess2 = processCommand
processCommand = function(raw, callerId)
    local cleaned = tostring(raw):lower():match("^%s*(.-)%s*$")
    local cmd, arg = cleaned:match("^(%S+)%s*(.-)$")
    if cmd == "h" or cmd == "uh" or cmd == "hi" or cmd == "uhi" or cmd == "hic" or cmd == "hs" or cmd == "hp" or cmd == "x" then
        local ok, msg = Hunt.handleCommand(cmd, arg or "")
        notify("NEXORA HUNT", msg)
        return ok, msg
    end
    return oldProcess2(raw, callerId)
end

Hunt.loadState()
print("[NEXORA+CT] Part 9 loaded – full Hunt ready")
print("[NEXORA+CT] ==============================")
-- ============================================================
-- Part 10 – Access / Locate / AutoTrain / Final wiring
-- ============================================================

-- ===== ACCESS SAVE / LOAD =====
Access.FileName = "Nexora_Perm_Access_" .. tostring(LocalPlayer.UserId) .. ".json"

Access.load = function()
    if Access.Loaded then return end
    Access.Loaded = true
    if type(readfile) \~= "function" then return end
    pcall(function()
        local data = HttpService:JSONDecode(readfile(Access.FileName))
        if type(data) == "table" then
            for _, e in ipairs(data) do
                local id = type(e) == "table" and tonumber(e.UserId or e.userId) or tonumber(e)
                if id and id \~= LocalPlayer.UserId then
                    Access.Permanent[id] = {
                        Name = type(e) == "table" and tostring(e.Name or e.name or id) or tostring(id)
                    }
                end
            end
        end
    end)
end

Access.save = function()
    if type(writefile) \~= "function" then return false end
    local list = {}
    for uid, info in pairs(Access.Permanent) do
        table.insert(list, { UserId = uid, Name = info.Name })
    end
    table.sort(list, function(a, b)
        return tostring(a.Name):lower() < tostring(b.Name):lower()
    end)
    return pcall(function()
        writefile(Access.FileName, HttpService:JSONEncode(list))
    end)
end

Access.isAuthorized = function(uid)
    local id = tonumber(uid)
    if not id then return false end
    if id == LocalPlayer.UserId then return true end
    if id == HVH.ControllerUserId then return true end
    if Access.Temporary[id] or Access.Permanent[id] then return true end
    return false
end

-- Access commands
local oldProcess3 = processCommand
processCommand = function(raw, callerId)
    local cleaned = tostring(raw):lower():match("^%s*(.-)%s*$")
    local cmd, arg = cleaned:match("^(%S+)%s*(.-)$")
    arg = arg or ""
    local uid = tonumber(callerId) or LocalPlayer.UserId

    if cmd == "ac" or cmd == "rm" or cmd == "acp" or cmd == "uacp" or cmd == "acpc" or cmd == "acl" then
        if uid \~= LocalPlayer.UserId then
            return false, "Only the owner can change access"
        end
        if cmd == "acl" then
            local temp, perm = {}, {}
            for _, info in pairs(Access.Temporary) do table.insert(temp, info.Name) end
            for _, info in pairs(Access.Permanent) do table.insert(perm, info.Name) end
            return true, "Temp: " .. (#temp > 0 and table.concat(temp, ", ") or "none")
                .. " | Permanent: " .. (#perm > 0 and table.concat(perm, ", ") or "none")
        end
        if cmd == "acpc" then
            table.clear(Access.Permanent)
            Access.save()
            return true, "Permanent access cleared"
        end
        if cmd == "rm" and (arg == "all" or arg == "clear") then
            table.clear(Access.Temporary)
            return true, "Temporary access cleared"
        end
        local target = findPlayerByName(arg)
        if cmd == "ac" then
            if not target then return false, "Player not found" end
            Access.Temporary[target.UserId] = { Name = target.Name }
            return true, target.Name .. " can now control NEXORA"
        end
        if cmd == "rm" then
            local removed = nil
            if target and Access.Temporary[target.UserId] then
                removed = Access.Temporary[target.UserId].Name
                Access.Temporary[target.UserId] = nil
            end
            return removed \~= nil, removed and ("Removed " .. removed) or "Not found"
        end
        if cmd == "acp" then
            local id, name = nil, arg
            if target then
                id = target.UserId
                name = target.Name
            else
                local ok, resolved = pcall(function()
                    return Players:GetUserIdFromNameAsync(arg)
                end)
                id = ok and tonumber(resolved) or nil
            end
            if not id or id == LocalPlayer.UserId then return false, "Username not found" end
            Access.Permanent[id] = { Name = name }
            Access.save()
            return true, name .. " has permanent access"
        end
        if cmd == "uacp" then
            local removed = nil
            if target and Access.Permanent[target.UserId] then
                removed = Access.Permanent[target.UserId].Name
                Access.Permanent[target.UserId] = nil
            else
                for id, info in pairs(Access.Permanent) do
                    if tostring(info.Name):lower():find(trimLower(arg), 1, true) then
                        removed = info.Name
                        Access.Permanent[id] = nil
                        break
                    end
                end
            end
            if removed then Access.save() end
            return removed \~= nil, removed and ("Removed " .. removed) or "Not found"
        end
    end
    return oldProcess3(raw, callerId)
end

Access.load()

-- ===== LOCATE =====
Extras.LocateQuery = nil
Extras.LocateHighlights = setmetatable({}, { __mode = "k" })

local function clearLocateHighlights()
    for model, hl in pairs(Extras.LocateHighlights) do
        if hl then pcall(function() hl:Destroy() end) end
        Extras.LocateHighlights[model] = nil
    end
end

local function refreshLocateHighlights()
    if not Extras.LocateQuery then return end
    local matched = {}
    local living = workspace:FindFirstChild("Living")
    if living then
        for _, model in ipairs(living:GetChildren()) do
            if model:IsA("Model") then
                local values = { model.Name:lower() }
                local plr = Players:GetPlayerFromCharacter(model)
                if plr then
                    table.insert(values, plr.Name:lower())
                    table.insert(values, plr.DisplayName:lower())
                end
                local hit = false
                for _, v in ipairs(values) do
                    if v:find(Extras.LocateQuery, 1, true) then hit = true break end
                end
                if hit then
                    matched[model] = true
                    local hl = Extras.LocateHighlights[model]
                    if not hl or not hl.Parent then
                        hl = Instance.new("Highlight")
                        hl.Name = "NexoraLocateHighlight"
                        hl.Parent = model
                        Extras.LocateHighlights[model] = hl
                    end
                    hl.Adornee = model
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.FillColor = COLORS.Accent
                    hl.FillTransparency = 0.35
                    hl.OutlineColor = COLORS.AccentLight
                    hl.OutlineTransparency = 0
                    hl.Enabled = true
                end
            end
        end
    end
    for model, hl in pairs(Extras.LocateHighlights) do
        if not matched[model] then
            if hl then pcall(function() hl:Destroy() end) end
            Extras.LocateHighlights[model] = nil
        end
    end
end

-- Locate command
local oldProcess4 = processCommand
processCommand = function(raw, callerId)
    local cleaned = tostring(raw):lower():match("^%s*(.-)%s*$")
    local cmd, arg = cleaned:match("^(%S+)%s*(.-)$")
    arg = arg or ""
    if cmd == "lc" or cmd == "locate" or cmd == "loc" then
        local q = trimLower(arg)
        if q == "off" or q == "clear" then
            Extras.LocateQuery = nil
            clearLocateHighlights()
            return true, "Locate cleared"
        end
        if q == "" then return false, "Use: lc name/clan  or  lc off" end
        Extras.LocateQuery = q
        refreshLocateHighlights()
        return true, "Locating: " .. q
    end
    return oldProcess4(raw, callerId)
end

task.spawn(function()
    while true do
        if BOT_ENABLED and Extras.LocateQuery then
            refreshLocateHighlights()
        end
        task.wait(0.6)
    end
end)

-- ===== AUTOTRAIN =====
Extras.AutoTrainEnabled = false
Extras.TrainMap = {
    { Stat = "Strength",  Action = "Burpee" },
    { Stat = "Stamina",   Action = "Jumping Jack" },
    { Stat = "Endurance", Action = "Situps" },
    { Stat = "Aura",      Action = "Aura Farm" },
}

local function getStatLevel(statName)
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return 0 end
    local lower = statName:lower()
    for _, label in ipairs(pg:GetDescendants()) do
        if label:IsA("TextLabel") then
            local text = tostring(label.Text)
            if text:lower():find(lower, 1, true) then
                local lvl = text:match("[Ll]evel:%s*(%d+)")
                if lvl then return tonumber(lvl) or 0 end
            end
        end
    end
    return 0
end

task.spawn(function()
    while true do
        task.wait(1.1)
        if BOT_ENABLED and Extras.AutoTrainEnabled then
            local hum = getHumanoid(LocalPlayer)
            if hum and hum.Health > 0 then
                local action = nil
                for _, entry in ipairs(Extras.TrainMap) do
                    if getStatLevel(entry.Stat) < 10 then
                        action = entry.Action
                        break
                    end
                end
                if action then
                    pcall(function()
                        local r = ReplicatedStorage:FindFirstChild("ActionRemote")
                        if r then r:FireServer(action) end
                    end)
                else
                    Extras.AutoTrainEnabled = false
                    notify("NEXORA", "All stats reached Level 10")
                end
            end
        end
    end
end)

-- AutoTrain command
local oldProcess5 = processCommand
processCommand = function(raw, callerId)
    local cleaned = tostring(raw):lower():match("^%s*(.-)%s*$")
    local cmd, arg = cleaned:match("^(%S+)%s*(.-)$")
    arg = arg or ""
    if cmd == "at" then
        local a = trimLower(arg)
        if a == "on" then Extras.AutoTrainEnabled = true
        elseif a == "off" then Extras.AutoTrainEnabled = false
        elseif a == "" then Extras.AutoTrainEnabled = not Extras.AutoTrainEnabled
        elseif a == "status" then
            return true, "Auto Train: " .. (Extras.AutoTrainEnabled and "ON" or "OFF")
        else
            return false, "Use: at / at on / at off"
        end
        notify("NEXORA", "Auto Train: " .. (Extras.AutoTrainEnabled and "ON" or "OFF"))
        return true, "Auto Train: " .. (Extras.AutoTrainEnabled and "ON" or "OFF")
    end
    return oldProcess5(raw, callerId)
end

-- ===== SPAWN POINT =====
Extras.SavedSpawnCFrame = nil

local oldProcess6 = processCommand
processCommand = function(raw, callerId)
    local cleaned = tostring(raw):lower():match("^%s*(.-)%s*$")
    local cmd, arg = cleaned:match("^(%S+)%s*(.-)$")
    arg = arg or ""
    if cmd == "sp" then
        local a = trimLower(arg)
        if a == "off" or a == "clear" then
            Extras.SavedSpawnCFrame = nil
            return true, "Spawnpoint cleared"
        end
        local root = getHRP(LocalPlayer)
        if not root then return false, "Character not ready" end
        Extras.SavedSpawnCFrame = root.CFrame
        return true, "Spawnpoint saved"
    end
    return oldProcess6(raw, callerId)
end

LocalPlayer.CharacterAdded:Connect(function(char)
    if Extras.SavedSpawnCFrame and BOT_ENABLED then
        task.spawn(function()
            local root = char:WaitForChild("HumanoidRootPart", 5)
            local hum = char:WaitForChild("Humanoid", 5)
            if not root or not hum then return end
            task.wait(0.4)
            if not Extras.SavedSpawnCFrame or hum.Health <= 0 then return end
            if attackTargetUserId or pendingResetUserId then return end
            char:PivotTo(Extras.SavedSpawnCFrame)
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.AssemblyLinearVelocity = Vector3.zero
                    p.AssemblyAngularVelocity = Vector3.zero
                end
            end
        end)
    end
end)

-- ===== REJOIN =====
local oldProcess7 = processCommand
processCommand = function(raw, callerId)
    local cleaned = tostring(raw):lower():match("^%s*(.-)%s*$")
    local cmd = cleaned:match("^(%S+)")
    if cmd == "rj" then
        notify("NEXORA", "Rejoining...")
        pcall(function()
            if #Players:GetPlayers() <= 1 then
                TeleportService:Teleport(game.PlaceId, LocalPlayer)
            else
                TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
            end
        end)
        return true, "Rejoining"
    end
    return oldProcess7(raw, callerId)
end

print("[NEXORA+CT] Part 10 loaded – Access + Locate + AutoTrain + Spawn + Rejoin ready")
print("[NEXORA+CT] ==============================")
print("[NEXORA+CT] FULL SCRIPT COMPLETE")
print("[NEXORA+CT] Controller : Markarenoob")
print("[NEXORA+CT] HVH Owner  : 3156967979")
print("[NEXORA+CT] ==============================")
-- ============================================================
-- Part 11 – M2 Loopkill (from CT) + Predict/UM1 + Deadly extras
-- ============================================================

-- ===== MISSING TOGGLES =====
local PREDICT_FACTOR_CMD = PREDICT_FACTOR or 0.18
local SILENT_AIM_ENABLED = false
local M2_LOOP_ENABLED    = false
local M2_LOOP_GEN        = 0
local M2_LOOP_TARGET     = nil
local GLOBAL_M2_ENABLED  = false
local GLOBAL_M2_GEN      = 0
local RAGE_MODE          = false

-- full permanent immune load on boot
local function loadPermanentImmune()
    if type(readfile) \~= "function" then return end
    pcall(function()
        local data = HttpService:JSONDecode(readfile("Nexora_Perm_Immune.json"))
        if type(data) == "table" then
            for _, q in ipairs(data) do
                local cleaned = tostring(q):lower():match("^%s*(.-)%s*$")
                if cleaned \~= "" then
                    permImmuneQueries[cleaned] = true
                    permImmuneByQuery[cleaned] = permImmuneByQuery[cleaned] or {}
                end
            end
            rebuildImmuneCaches()
        end
    end)
end
loadPermanentImmune()

-- Loopkill snap (from CT) – stands slightly behind/side for clean M2
local function getLoopkillSnapCFrame(targetHRP)
    local targetPos = getPredictedPosition(targetHRP)
    local lookVec = targetHRP.CFrame.LookVector
    local rightVec = targetHRP.CFrame.RightVector
    local sideOffset = math.clamp(FLOAT_HEIGHT * 0.35, -3.5, 3.5)
    local snapPos = targetPos - (lookVec * 1.45) + (rightVec * sideOffset) + Vector3.new(0, 0.15, 0)
    return CFrame.lookAt(snapPos, targetPos)
end

local function stopM2Loops()
    M2_LOOP_ENABLED = false
    M2_LOOP_GEN = M2_LOOP_GEN + 1
    M2_LOOP_TARGET = nil
    GLOBAL_M2_ENABLED = false
    GLOBAL_M2_GEN = GLOBAL_M2_GEN + 1
    RAGE_MODE = false
end

-- ===== M2 LOOPKILL (single target) =====
local function startM2Loopkill(targetPlr)
    if not targetPlr or targetPlr == LocalPlayer then return false, "Invalid target" end
    stopM2Loops()
    clearAttackTargets()

    M2_LOOP_GEN = M2_LOOP_GEN + 1
    local gen = M2_LOOP_GEN
    M2_LOOP_TARGET = targetPlr
    M2_LOOP_ENABLED = true

    task.spawn(function()
        notify("NEXORA M2", "Loopkill on " .. targetPlr.Name)
        while M2_LOOP_ENABLED and M2_LOOP_GEN == gen do
            if not targetPlr or targetPlr.Parent \~= Players then break end
            local tHRP = getHRP(targetPlr)
            local myHRP = getHRP(LocalPlayer)
            local myHum = getHumanoid(LocalPlayer)
            if tHRP and myHRP and myHum and myHum.Health > 0 and not isVoidResetting then
                lockAutoRotateForAim()
                myHRP.AssemblyLinearVelocity = Vector3.zero
                myHRP.AssemblyAngularVelocity = Vector3.zero
                myHRP.CFrame = getLoopkillSnapCFrame(tHRP)
                fireCombat("M2")
                task.wait(0.22)
                if not M2_LOOP_ENABLED or M2_LOOP_GEN \~= gen then break end
                -- void after each M2 for reset advantage
                performVoidReset(true)
            else
                task.wait(0.2)
            end
        end
        restoreAutoRotate()
        if M2_LOOP_GEN == gen then
            M2_LOOP_ENABLED = false
            M2_LOOP_TARGET = nil
            notify("NEXORA M2", "Loopkill stopped")
        end
    end)
    return true, "M2 Loopkill: " .. targetPlr.Name
end

-- ===== GLOBAL M2 ATTACK (cycles everyone) =====
local function startGlobalM2()
    stopM2Loops()
    clearAttackTargets()
    GLOBAL_M2_GEN = GLOBAL_M2_GEN + 1
    local gen = GLOBAL_M2_GEN
    GLOBAL_M2_ENABLED = true

    task.spawn(function()
        notify("NEXORA M2", "Global M2 started")
        local lastPlr = nil
        while GLOBAL_M2_ENABLED and GLOBAL_M2_GEN == gen do
            local pool = {}
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr \~= LocalPlayer and not isImmune(plr) and plr \~= lastPlr and getHRP(plr) then
                    local hum = getHumanoid(plr)
                    if hum and hum.Health > 0 then
                        table.insert(pool, plr)
                    end
                end
            end
            if #pool == 0 then
                task.wait(0.4)
            else
                local target = pool[math.random(1, #pool)]
                lastPlr = target
                local tHRP = getHRP(target)
                local myHRP = getHRP(LocalPlayer)
                if tHRP and myHRP and not isVoidResetting then
                    lockAutoRotateForAim()
                    myHRP.AssemblyLinearVelocity = Vector3.zero
                    myHRP.CFrame = getLoopkillSnapCFrame(tHRP)
                    fireCombat("M2")
                    task.wait(0.12)
                    for _ = 1, 4 do
                        if not GLOBAL_M2_ENABLED or GLOBAL_M2_GEN \~= gen then break end
                        fireCombat("M1")
                        task.wait(0.05)
                    end
                    if GLOBAL_M2_ENABLED and GLOBAL_M2_GEN == gen then
                        performVoidReset(true)
                    end
                end
            end
        end
        restoreAutoRotate()
        if GLOBAL_M2_GEN == gen then
            GLOBAL_M2_ENABLED = false
            notify("NEXORA M2", "Global M2 stopped")
        end
    end)
    return true, "Global M2 ON"
end

-- ===== RAGE MODE (ultra aggressive single target) =====
local function startRage(targetPlr)
    if not targetPlr then return false, "Need a target" end
    stopM2Loops()
    clearAttackTargets()
    RAGE_MODE = true
    attackTarget = targetPlr
    attackTargetUserId = targetPlr.UserId
    setMode("attack")
    autoM1Enabled = true
    DOUBLE_M1_M2_ENABLED = true
    UNLIMITED_M1_ENABLED = true

    task.spawn(function()
        notify("NEXORA", "RAGE on " .. targetPlr.Name)
        local gen = attackGeneration
        while RAGE_MODE and attackTarget == targetPlr and attackGeneration == gen do
            local tHRP = getHRP(targetPlr)
            local myHRP = getHRP(LocalPlayer)
            local myHum = getHumanoid(LocalPlayer)
            if not tHRP or not myHRP or not myHum or myHum.Health <= 0 then
                task.wait(0.15)
            else
                lockAutoRotateForAim()
                myHRP.AssemblyLinearVelocity = Vector3.zero
                myHRP.CFrame = getLoopkillSnapCFrame(tHRP)
                fireCombat("M2")
                task.wait(0.04)
                fireCombat("M1")
                task.wait(0.04)
                fireCombat("M1")
                task.wait(0.05)
                fireCombat("M2")
                local hum = getHumanoid(targetPlr)
                if hum and hum.Health <= 3 and not attackIsFinishing then
                    fireCombat("Grip")
                end
                if myHum.Health < 40 and not isVoidResetting then
                    performVoidReset(true)
                end
            end
            task.wait(0.02)
        end
        restoreAutoRotate()
        RAGE_MODE = false
    end)
    return true, "RAGE: " .. targetPlr.Name
end

-- ===== PANIC (instant stop everything + void) =====
local function panic()
    stopM2Loops()
    clearAttackTargets()
    autoM1Enabled = false
    RAGE_MODE = false
    setMode("idle")
    task.spawn(function()
        performVoidReset(false)
    end)
    notify("NEXORA", "PANIC – everything stopped + void")
    return true, "PANIC"
end

-- Wire new commands into parser
local oldProcess8 = processCommand
processCommand = function(raw, callerId)
    local cleaned = tostring(raw):lower():match("^%s*(.-)%s*$")
    local cmd, arg = cleaned:match("^(%S+)%s*(.-)$")
    arg = arg or ""

    -- predict
    if cmd == "predict" or cmd == "pred" then
        local a = trimLower(arg)
        if a == "on" then PREDICT_ENABLED = true
        elseif a == "off" then PREDICT_ENABLED = false
        elseif a == "" then PREDICT_ENABLED = not PREDICT_ENABLED
        elseif a == "status" then
            return true, "Predict: " .. (PREDICT_ENABLED and "ON" or "OFF") .. " | Factor: " .. PREDICT_FACTOR
        else
            local n = tonumber(a)
            if n then
                PREDICT_FACTOR = math.clamp(n, 0.01, 2)
                PREDICT_ENABLED = true
            else
                return false, "Use: predict on/off / predict 0.18"
            end
        end
        notify("NEXORA", "Predict: " .. (PREDICT_ENABLED and "ON" or "OFF"))
        return true, "Predict updated"
    end

    -- unlimited m1
    if cmd == "um1" then
        local a = trimLower(arg)
        if a == "on" then UNLIMITED_M1_ENABLED = true
        elseif a == "off" then UNLIMITED_M1_ENABLED = false
        elseif a == "" then UNLIMITED_M1_ENABLED = not UNLIMITED_M1_ENABLED
        else return false, "Use: um1 / um1 on / um1 off" end
        notify("NEXORA", "Unlimited M1: " .. (UNLIMITED_M1_ENABLED and "ON" or "OFF"))
        return true, "Unlimited M1: " .. (UNLIMITED_M1_ENABLED and "ON" or "OFF")
    end

    -- silent aim toggle (simple)
    if cmd == "silent" then
        local a = trimLower(arg)
        if a == "on" then SILENT_AIM_ENABLED = true
        elseif a == "off" then SILENT_AIM_ENABLED = false
        elseif a == "" then SILENT_AIM_ENABLED = not SILENT_AIM_ENABLED
        else return false, "Use: silent / silent on / silent off" end
        notify("NEXORA", "Silent: " .. (SILENT_AIM_ENABLED and "ON" or "OFF"))
        return true, "Silent: " .. (SILENT_AIM_ENABLED and "ON" or "OFF")
    end

    -- M2 loopkill single
    if cmd == "m2" or cmd == "kick" or cmd == "loopkill" then
        if arg == "off" or arg == "stop" then
            stopM2Loops()
            return true, "M2 loops stopped"
        end
        local target = findPlayerByName(arg)
        if not target then return false, "Use: m2 <name>  or  m2 off" end
        local ok, msg = startM2Loopkill(target)
        notify("NEXORA M2", msg)
        return ok, msg
    end

    -- Global M2
    if cmd == "gm2" or cmd == "globalm2" or cmd == "m2all" then
        if arg == "off" or arg == "stop" then
            stopM2Loops()
            return true, "Global M2 stopped"
        end
        local ok, msg = startGlobalM2()
        notify("NEXORA M2", msg)
        return ok, msg
    end

    -- Rage
    if cmd == "rage" then
        if arg == "off" or arg == "stop" then
            RAGE_MODE = false
            clearAttackTargets()
            return true, "Rage stopped"
        end
        local target = findPlayerByName(arg) or attackTarget
        if not target then return false, "Use: rage <name>" end
        local ok, msg = startRage(target)
        notify("NEXORA", msg)
        return ok, msg
    end

    -- Panic
    if cmd == "panic" or cmd == "pnc" then
        return panic()
    end

    return oldProcess8(raw, callerId)
end

-- make sure stop attack also kills m2 loops
local oldClear = clearAttackTargets
clearAttackTargets = function()
    stopM2Loops()
    oldClear()
end

print("[NEXORA+CT] Part 11 loaded")
print("  + M2 Loopkill (m2 / kick / loopkill)")
print("  + Global M2 (gm2 / m2all)")
print("  + Rage mode (rage <name>)")
print("  + Panic (panic)")
print("  + predict / um1 / silent toggles")
print("  + full permanent-immune load")
-- ============================================================
-- Part 12 – Auth / Key system (changeable + HVH lock)
-- ============================================================

-- CHANGE THIS PASTEBIN ANYTIME to change the password
local PASSWORD_URL = "https://pastebin.com/raw/Zzm88Btu"

-- Who can skip the key / who the key protects
local OWNER_USER_ID = 3156967979          -- your Roblox ID
local OWNER_NAME    = "Markarenoob"

local AUTH_PASSED   = false
local AUTH_BYPASS   = false

local function fetchPassword()
    local ok, key = pcall(function()
        return game:HttpGet(PASSWORD_URL)
    end)
    if not ok then return nil, "Failed to reach password server" end
    local password = tostring(key):gsub("%s+", "")
    if password == "" then return nil, "Password server returned empty" end
    return password, nil
end

local function isOwner(userId)
    local id = tonumber(userId)
    if not id then return false end
    if id == OWNER_USER_ID then return true end
    if id == LocalPlayer.UserId and LocalPlayer.Name:lower() == OWNER_NAME:lower() then
        return true
    end
    return false
end

-- Owner always bypasses
if isOwner(LocalPlayer.UserId) then
    AUTH_BYPASS = true
    AUTH_PASSED = true
    BOT_ENABLED = true
end

local function destroyAuthGui()
    local candidates = { LocalPlayer:FindFirstChild("PlayerGui"), CoreGui }
    pcall(function()
        if type(gethui) == "function" then
            table.insert(candidates, gethui())
        end
    end)
    for _, parent in ipairs(candidates) do
        if parent then
            local g = parent:FindFirstChild("NexoraAuth")
            if g then g:Destroy() end
        end
    end
end

local function showAuth(onSuccess)
    destroyAuthGui()

    -- Owner never sees the gate
    if AUTH_BYPASS or isOwner(LocalPlayer.UserId) then
        AUTH_PASSED = true
        BOT_ENABLED = true
        if onSuccess then onSuccess() end
        return
    end

    local password, err = fetchPassword()
    if not password then
        LocalPlayer:Kick(err or "Password server error")
        return
    end

    local attempts = 0
    local locking = false
    local parent = getUIParent()

    local authGui = Instance.new("ScreenGui")
    authGui.Name = "NexoraAuth"
    authGui.ResetOnSpawn = false
    authGui.DisplayOrder = 1000000
    authGui.IgnoreGuiInset = true
    authGui.Parent = parent

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, 170)
    frame.Position = UDim2.new(0.5, -150, 0.5, -85)
    frame.BackgroundColor3 = COLORS.Panel
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = authGui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
    addStroke(frame, 0.15)

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, COLORS.Panel),
        ColorSequenceKeypoint.new(1, COLORS.PanelDeep)
    })
    grad.Rotation = 115
    grad.Parent = frame

    local line = Instance.new("Frame")
    line.Size = UDim2.new(0.72, 0, 0, 2)
    line.Position = UDim2.new(0.14, 0, 0, 39)
    line.BackgroundColor3 = COLORS.Accent
    line.BorderSizePixel = 0
    line.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundTransparency = 1
    title.Text = "NEXORA  //  LOCKED"
    title.TextColor3 = COLORS.Text
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 18
    title.Parent = frame

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -20, 0, 16)
    sub.Position = UDim2.new(0, 10, 0, 36)
    sub.BackgroundTransparency = 1
    sub.Text = "Key required"
    sub.TextColor3 = COLORS.Muted
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 10
    sub.Parent = frame

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(0.8, 0, 0, 36)
    input.Position = UDim2.new(0.1, 0, 0.38, 0)
    input.BackgroundColor3 = COLORS.Surface
    input.TextColor3 = COLORS.Text
    input.PlaceholderColor3 = COLORS.Muted
    input.PlaceholderText = "Enter Key..."
    input.Text = ""
    input.ClearTextOnFocus = false
    input.Font = Enum.Font.Gotham
    input.TextSize = 14
    input.Parent = frame
    Instance.new("UICorner", input).CornerRadius = UDim.new(0, 6)
    addStroke(input, 0.55)

    local loginBtn = Instance.new("TextButton")
    loginBtn.Size = UDim2.new(0.8, 0, 0, 34)
    loginBtn.Position = UDim2.new(0.1, 0, 0.68, 0)
    loginBtn.BackgroundColor3 = COLORS.Accent
    loginBtn.Text = "LOGIN"
    loginBtn.TextColor3 = COLORS.ButtonText
    loginBtn.Font = Enum.Font.GothamBold
    loginBtn.TextSize = 14
    loginBtn.Parent = frame
    Instance.new("UICorner", loginBtn).CornerRadius = UDim.new(0, 6)
    addStroke(loginBtn, 0.4)

    local function tryLogin()
        if locking or AUTH_PASSED then return end
        locking = true
        -- re-fetch every attempt so you can change the paste mid-session
        local currentPass = fetchPassword()
        if not currentPass then
            loginBtn.Text = "SERVER ERROR"
            loginBtn.BackgroundColor3 = COLORS.Error
            task.wait(1)
            loginBtn.Text = "LOGIN"
            loginBtn.BackgroundColor3 = COLORS.Accent
            locking = false
            return
        end
        if input.Text:gsub("%s+", "") == currentPass then
            AUTH_PASSED = true
            BOT_ENABLED = true
            loginBtn.Text = "SUCCESS"
            loginBtn.BackgroundColor3 = COLORS.Success
            task.wait(0.3)
            authGui:Destroy()
            if onSuccess then onSuccess() end
            return
        end
        attempts = attempts + 1
        loginBtn.BackgroundColor3 = COLORS.Error
        loginBtn.Text = "WRONG (" .. attempts .. "/3)"
        if attempts >= 3 then
            LocalPlayer:Kick("Access Denied")
            return
        end
        task.wait(0.8)
        input.Text = ""
        loginBtn.Text = "LOGIN"
        loginBtn.BackgroundColor3 = COLORS.Accent
        locking = false
        input:CaptureFocus()
    end

    loginBtn.MouseButton1Click:Connect(tryLogin)
    input.FocusLost:Connect(function(enter)
        if enter then tryLogin() end
    end)
end

-- HVH commands stay locked to owner even after key
local oldHVHHandle = HVH.handleText
HVH.handleText = function(text, userId)
    local cleaned = tostring(text or ""):lower():match("^%s*(.-)%s*$")
    local cmd = cleaned:match("^(%S+)")
    if cmd == "hvh" then
        if not isOwner(userId) then
            if tonumber(userId) == LocalPlayer.UserId then
                notify("NEXORA HVH", "Only @" .. OWNER_NAME .. " can control HVH")
            end
            return true
        end
    end
    return oldHVHHandle(text, userId)
end

-- Replace the old showAuth call at the bottom of Part 8
-- (destroy the old one and use this instead)

destroyAuthGui()

if AUTH_BYPASS then
    -- owner: skip gate, boot immediately
    BOT_ENABLED = true
    AUTH_PASSED = true
    task.spawn(function()
        -- wait a tick so other systems finish defining
        task.wait(0.1)
        if boot then boot() end
    end)
else
    showAuth(function()
        if boot then boot() end
    end)
end

print("[NEXORA+CT] Part 12 loaded – Auth ready")
print("  Password URL : " .. PASSWORD_URL)
print("  Owner ID     : " .. OWNER_USER_ID)
print("  Owner Name   : " .. OWNER_NAME)
print("  Owner bypass : " .. tostring(AUTH_BYPASS))
