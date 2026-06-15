cat > /mnt/user-data/outputs/SAB_Notifier_v5.lua << 'ENDOFSCRIPT'
-- ████████████████████████████████████████████████████████████████
--   STEAL A BRAINROT  |  RAID NOTIFIER + SCANNER  v5.0
--   by your autoexec bestie
--   Features:
--     ✅ PS Link prompt before every Discord send
--     ✅ Full GUI with tabs: Secrets / All Found / Players / Settings / Info
--     ✅ Anti-Lag system (render distance, particle killer, FPS display)
--     ✅ Player radar (who's in server, their brainrots if visible)
--     ✅ Auto-rejoin if kicked
--     ✅ Sound alert on secret find
--     ✅ Brainrot highlight ESP
--     ✅ Cooldown system to avoid webhook spam
--     ✅ All real mutations, traits, brainrot names from wiki
-- ████████████████████████████████████████████████████████████████

-- ================================================================
--  SERVICES
-- ================================================================
local HttpService   = game:GetService("HttpService")
local Players       = game:GetService("Players")
local TweenService  = game:GetService("TweenService")
local RunService    = game:GetService("RunService")
local UIS           = game:GetService("UserInputService")
local SoundService  = game:GetService("SoundService")
local Lighting      = game:GetService("Lighting")
local StarterGui    = game:GetService("StarterGui")
local localPlayer   = Players.LocalPlayer

-- ================================================================
--  CONFIG  (edit these)
-- ================================================================
local CFG = {
    -- Discord
    WEBHOOK_URL     = "https://discord.com/api/webhooks/1515518486577938522/f4PzUb_HldFsLZeu8Zeg4wCJK29k3acP-WuDaj1-N9uxX0bdbOc69gFQ4oo2GeDH76Lc",
    PING_ROLE_ID    = "",           -- e.g. "123456789012345678" or ""
    PING_ON_BASE    = true,
    PING_ON_CARPET  = true,
    PING_ON_WILD    = false,
    WEBHOOK_COOLDOWN = 30,          -- seconds before same brainrot can ping again

    -- Detection
    MIN_TIER        = "T2",         -- T1/T2/T3/T4/SECRET  (T2 = 50M+)
    ALWAYS_ALERT_SECRET = true,     -- always notify secrets regardless of MIN_TIER
    CHECK_INTERVAL  = 3,            -- scan loop seconds

    -- Anti-Lag
    ANTI_LAG_ON     = true,
    TARGET_FPS      = 60,
    KILL_PARTICLES  = true,         -- destroys ParticleEmitters (big fps boost)
    KILL_SHADOWS    = true,
    REDUCE_RENDER   = true,
    RENDER_DISTANCE = 512,          -- studs

    -- ESP
    ESP_ON          = true,
    ESP_SECRET_ONLY = false,        -- true = only highlight secrets

    -- Sound
    SOUND_ON        = true,
    SOUND_SECRET_ID = "rbxassetid://4612378735",
    SOUND_FOUND_ID  = "rbxassetid://9125402735",

    -- Misc
    AUTO_REJOIN     = false,        -- attempt rejoin on kick (experimental)
    KEYBIND_TOGGLE  = Enum.KeyCode.RightShift,

    -- Embed colours
    COLOR_BASE      = 0xE74C3C,
    COLOR_CARPET    = 0xF1C40F,
    COLOR_WILD      = 0x2ECC71,
    COLOR_UNKNOWN   = 0x95A5A6,
    COLOR_SECRET    = 0xA855F7,
}

-- ================================================================
--  MUTATION DATABASE
-- ================================================================
local MUTATION_DATA = {
    ["Bloodrot"]    = { mult=2,    color=0xDC2626, emoji="🩸", rarity="Event",   desc="Bloodmoon Event"       },
    ["Candy"]       = { mult=4,    color=0xF472B6, emoji="🍬", rarity="Event",   desc="Candy Aurora Event"    },
    ["Cursed"]      = { mult=9,    color=0x7C3AED, emoji="💀", rarity="Event",   desc="Cursed Event"          },
    ["Cyber"]       = { mult=11,   color=0x06B6D4, emoji="🤖", rarity="Event",   desc="Cyber Event (per-server rotation)" },
    ["Diamond"]     = { mult=1.5,  color=0x67E8F9, emoji="💎", rarity="Natural", desc="Natural Red Carpet"    },
    ["Divine"]      = { mult=10,   color=0xFBBF24, emoji="✨", rarity="Event",   desc="Divine Event"          },
    ["Galaxy"]      = { mult=7,    color=0x8B5CF6, emoji="🌌", rarity="Event",   desc="Galaxy Event"          },
    ["Gold"]        = { mult=1.25, color=0xF59E0B, emoji="🥇", rarity="Natural", desc="Natural Red Carpet"    },
    ["Lava"]        = { mult=6,    color=0xEA580C, emoji="🌋", rarity="Event",   desc="Lava (Molten) Event"   },
    ["Radioactive"] = { mult=8.5,  color=0x84CC16, emoji="☢️",  rarity="Event",   desc="Radioactive Event"     },
    ["Rainbow"]     = { mult=10,   color=0xF43F5E, emoji="🌈", rarity="Natural", desc="Natural Red Carpet (rare)" },
    ["Yin Yang"]    = { mult=7.5,  color=0x1C1917, emoji="☯️",  rarity="Event",   desc="Yin Yang Event"        },
    ["None"]        = { mult=1,    color=0x6B7280, emoji="⬜", rarity="Base",    desc="No mutation"           },
}

-- ================================================================
--  TRAITS DATABASE
-- ================================================================
local ALL_TRAITS = {
    "Strawberry","Meowl","Santa Hat","Lantern Pet","RIP Tombstone",
    "Witching Hour","Extinct","10B","Paint","Tie","Spider","Matteo Hat",
    "Galactic","Explosive","Shark Fin","Brazil","Indonesian","Sombrero",
    "Fire","Fireworks","Nyan","Lightning","Rap Concert","Glitched","Crab",
    "Tung Tung Attack","Bubblegum","UFO","Taco","Sleepy","Comet-struck",
    "Snowy","Rain","Reindeer Pet","Skibidi","26","Rose","Chocolate","Halo",
    "Granny","Bunny Ears","Lucky","Orange Balloon","Red Balloon","Orange Egg",
    "Pink Balloon","Blue Balloon","Green Balloon","John Pork","Pink Egg",
    "Green Egg","Rainbow Balloon","Blue Egg","1 Year","Aura Shades",
}

-- ================================================================
--  BRAINROT TIER DATABASE
-- ================================================================
local BRAINROT_TIERS = {
    -- T1  $20M–47M/s
    ["Cigno Fulgoro"]="T1",["Los Spooky Combinasionas"]="T1",["Los Jolly Combinasionas"]="T1",
    ["Los Hotspotsitos"]="T1",["Churrito Bunnito"]="T1",["Money Money Puggy"]="T1",
    ["Los Mobilis"]="T1",["Capitano Gullini"]="T1",["Los 67"]="T1",
    ["Celularcini Viciosini"]="T1",["Los Candies"]="T1",["La Extinct Grande"]="T1",
    ["Los Bros"]="T1",["Bacuru and Egguru"]="T1",["La Spooky Grande"]="T1",
    ["Chillin Chili"]="T1",["Chipso and Queso"]="T1",["Money Money Reindeer"]="T1",
    ["Mieteteira Bicicleteira"]="T1",["Tuff Toucan"]="T1",["Tralaledon"]="T1",
    ["Gobblino Uniciclino"]="T1",["Los Cupids"]="T1",["W or L"]="T1",
    ["Los Mariachis"]="T1",["Los Puggies"]="T1",["La Jolly Grande"]="T1",
    ["Esok Sekolah"]="T1",["Los Primos"]="T1",["Eviledon"]="T1",
    ["Los Tacoritas"]="T1",["Fragola La La La"]="T1",["Lovin Rose"]="T1",
    ["Abyssaloco"]="T1",["Tang Tang Keletang"]="T1",["Coco and Mango"]="T1",
    ["La Taco Combinasion"]="T1",["Dug dug dug"]="T1",["Ketupat Kepat"]="T1",
    ["Tictac Sahur"]="T1",["Orcaledon"]="T1",["Swaggy Bros"]="T1",
    ["La Romantic Grande"]="T1",["La Lucky Grande"]="T1",["Gym Bros"]="T1",
    ["Ketchuru and Musturu"]="T1",["Tirilikalika Tirilikalako"]="T1",["Rico Dinero"]="T1",
    ["Jolly Jolly Sahur"]="T1",["Lavadorito Spinito"]="T1",["Gold Gold Gold"]="T1",
    ["Fishino Clownino"]="T1",["Money Money Bros"]="T1",
    -- T2  $50M–90M/s
    ["Nacho Spyder"]="T2",["Garama and Madundung"]="T2",["La Anniversary Grande"]="T2",
    ["Rosetti Tualetti"]="T2",["Hopilikalika Hopilikalako"]="T2",["La Easter Grande"]="T2",
    ["Cloverat Clapat"]="T2",["Spaghetti Tualetti"]="T2",["Ventoliero Pavonero"]="T2",
    ["Quackini Snackini"]="T2",["Guest 666"]="T2",["Festive 67"]="T2",
    ["Los Spaghettis"]="T2",["Rubrikiko"]="T2",["Sammyni Fattini"]="T2",
    ["La Ginger Sekolah"]="T2",["Ginger Gerat"]="T2",["Los Chillis"]="T2",
    ["Los Hackers"]="T2",["Spooky and Pumpky"]="T2",["Sammyni Cakini"]="T2",
    ["Duggy Bros"]="T2",["La Food Combinasion"]="T2",
    -- T3  $100M–145M/s
    ["La Casa Boo"]="T3",["Fragrama and Chocrama"]="T3",["Cash or Card"]="T3",
    ["Los Sekolahs"]="T3",["Foxini Lanternini"]="T3",["Kalika Bros"]="T3",
    ["Pancake and Syrup"]="T3",["Antonio"]="T3",["La Secret Combinasion"]="T3",
    ["Los Amigos"]="T3",["Fortunu and Cashuru"]="T3",["Reinito Sleighito"]="T3",
    ["Ketupat Bros"]="T3",
    -- T4  $150M–200M/s
    ["Arcadragon"]="T4",["Burguro and Fryuro"]="T4",["Cooki and Milki"]="T4",
    ["Capitano Moby"]="T4",["Rosey and Teddy"]="T4",["Bunny and Eggy"]="T4",
    ["Popcuru and Fizzuru"]="T4",["Cerberus"]="T4",["Celestial Pegasus"]="T4",
    ["Jelly Moby"]="T4",["Hydra Bunny"]="T4",["Elefanto Frigo"]="T4",
    ["La Supreme Combinasion"]="T4",["Digi Narwhal"]="T4",
    -- SECRET  $225M–400M/s
    ["Love Love Bear"]="SECRET",["Dragon Cannelloni"]="SECRET",
    ["Signore Carapace"]="SECRET",["Hydra Dragon Cannelloni"]="SECRET",
    ["Dragon Gingerini"]="SECRET",["Dragon Aquanini"]="SECRET",["Griffin"]="SECRET",
}

local TIER_ORDER = { T1=1, T2=2, T3=3, T4=4, SECRET=5 }
local MIN_TIER_ORDER = TIER_ORDER[CFG.MIN_TIER] or 2

local TIER_META = {
    T1     = { label="$20M–47M/s",   color=Color3.fromRGB(34,197,94),  hex=0x22C55E, badge="✅", bgCol=Color3.fromRGB(15,40,20)  },
    T2     = { label="$50M–90M/s",   color=Color3.fromRGB(234,179,8),  hex=0xEAB308, badge="⭐", bgCol=Color3.fromRGB(40,35,10)  },
    T3     = { label="$100M–145M/s", color=Color3.fromRGB(249,115,22), hex=0xF97316, badge="🔥", bgCol=Color3.fromRGB(40,20,10)  },
    T4     = { label="$150M–200M/s", color=Color3.fromRGB(6,182,212),  hex=0x06B6D4, badge="💎", bgCol=Color3.fromRGB(8,30,40)   },
    SECRET = { label="$225M–400M/s", color=Color3.fromRGB(168,85,247), hex=0xA855F7, badge="👑", bgCol=Color3.fromRGB(30,12,55)  },
}

local BASE_NAMES   = {"Bases","Base","PlayerBases","Plots","Plot","Islands"}
local CARPET_NAMES = {"RedCarpet","Red Carpet","Carpet","Showcase","VIP","Stage","Display"}
local WILD_NAMES   = {"BrainrotSpawns","Spawns","Spawner","World","Map","Brainrots","Wild"}

-- ================================================================
--  STATE
-- ================================================================
local notified       = {}   -- [instance] = true
local webhookCooldown= {}   -- [name] = tick()
local foundBrainrots = {}   -- ordered list of data tables
local espBoxes       = {}   -- [instance] = highlight
local scanPaused     = false
local antiLagActive  = false
local updateGUI      -- set after buildGUI()

local function log(msg)
    print("[SAB v5.0] " .. tostring(msg))
end

-- ================================================================
--  UTILITIES
-- ================================================================
local function fmtValue(n)
    n = tonumber(n) or 0
    if n >= 1e9  then return string.format("%.2fB", n/1e9) end
    if n >= 1e6  then return string.format("%.2fM", n/1e6) end
    if n >= 1e3  then return string.format("%.1fK", n/1e3) end
    return tostring(math.floor(n))
end

local function c3(hex)
    return Color3.fromRGB(
        bit32.rshift(bit32.band(hex,0xFF0000),16),
        bit32.rshift(bit32.band(hex,0x00FF00),8),
        bit32.band(hex,0x0000FF))
end

local function getAttr(obj, names)
    for _, name in ipairs(names) do
        local ok, v = pcall(function() return obj:GetAttribute(name) end)
        if ok and v ~= nil then return v end
        local child = obj:FindFirstChild(name)
        if child and child.Value ~= nil then return child.Value end
    end
    return nil
end

local function tierPasses(tier)
    if not tier then return false end
    if CFG.ALWAYS_ALERT_SECRET and tier == "SECRET" then return true end
    return (TIER_ORDER[tier] or 0) >= MIN_TIER_ORDER
end

-- ================================================================
--  DATA EXTRACTION
-- ================================================================
local function getValue(obj)
    local v = getAttr(obj,{"Value","Worth","SellValue","CashValue","Coins","Income","Price","Amount"})
    return tonumber(v) or 0
end

local function getMutation(obj)
    local m = getAttr(obj,{"Mutation","Variant","MutationType","Rarity","MutationName"})
    if m and tostring(m) ~= "" and tostring(m) ~= "None" then return tostring(m) end
    for mutName in pairs(MUTATION_DATA) do
        if mutName ~= "None" and obj.Name:lower():find(mutName:lower()) then return mutName end
    end
    return "None"
end

local function getTraits(obj)
    local found = {}
    local raw = getAttr(obj,{"Traits","Buffs","Perks","Tags","Bonuses","Modifiers","TraitList"})
    if raw then
        for t in tostring(raw):gmatch("[^,;|]+") do
            local tr = t:match("^%s*(.-)%s*$")
            if tr ~= "" then table.insert(found, tr) end
        end
        if #found > 0 then return found end
    end
    for _, fname in ipairs({"Traits","Buffs","Perks","Attributes","Modifiers"}) do
        local f = obj:FindFirstChild(fname)
        if f then
            for _, c in ipairs(f:GetChildren()) do
                if c.Value == true or (type(c.Value)=="string" and c.Value~="") then
                    table.insert(found, c.Name)
                end
            end
            if #found > 0 then return found end
        end
    end
    for _, traitName in ipairs(ALL_TRAITS) do
        local v = obj:GetAttribute(traitName)
            or obj:GetAttribute(traitName:gsub("%s",""))
        if v == true then table.insert(found, traitName) end
    end
    return found
end

-- ================================================================
--  LOCATION DETECTION
-- ================================================================
local function ancestorMatch(obj, nameList)
    local cur = obj.Parent
    while cur and cur ~= game do
        for _, n in ipairs(nameList) do
            if cur.Name == n or cur.Name:lower():find(n:lower(),1,true) then return cur end
        end
        cur = cur.Parent
    end
    return nil
end

local function getBaseOwner(folder)
    if not folder then return nil end
    local o = folder:GetAttribute("Owner") or folder:GetAttribute("PlayerName")
    if o then return tostring(o) end
    local ov = folder:FindFirstChild("Owner") or folder:FindFirstChild("PlayerName")
    if ov then return tostring(ov.Value or ov.Name) end
    for _, plr in ipairs(Players:GetPlayers()) do
        if folder.Name:find(plr.Name,1,true) then return plr.Name end
    end
    return folder.Name
end

local function detectLocation(obj)
    local bf = ancestorMatch(obj, BASE_NAMES)
    if bf then
        local own = getBaseOwner(bf)
        return "BASE","🏠 On Base", CFG.COLOR_BASE, own or "Unknown"
    end
    local cf = ancestorMatch(obj, CARPET_NAMES)
    if cf then return "CARPET","🟥 Red Carpet", CFG.COLOR_CARPET, cf.Name end
    local wf = ancestorMatch(obj, WILD_NAMES)
    if wf then return "WILD","🌿 Wild Spawn", CFG.COLOR_WILD, wf.Name end
    return "UNKNOWN","❓ Unknown", CFG.COLOR_UNKNOWN, "N/A"
end

-- ================================================================
--  SOUND ALERTS
-- ================================================================
local function playSound(id)
    if not CFG.SOUND_ON then return end
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = id
        s.Volume  = 0.8
        s.Parent  = SoundService
        s:Play()
        game:GetService("Debris"):AddItem(s, 5)
    end)
end

-- ================================================================
--  ESP HIGHLIGHTS
-- ================================================================
local function addESP(obj, tier)
    if not CFG.ESP_ON then return end
    if CFG.ESP_SECRET_ONLY and tier ~= "SECRET" then return end
    if espBoxes[obj] then return end

    local ok, hl = pcall(function()
        local h = Instance.new("SelectionBox")
        h.Adornee       = obj
        h.Color3        = TIER_META[tier] and TIER_META[tier].color or Color3.fromRGB(255,255,255)
        h.LineThickness = tier == "SECRET" and 0.08 or 0.05
        h.SurfaceTransparency = 0.85
        h.SurfaceColor3 = TIER_META[tier] and TIER_META[tier].color or Color3.fromRGB(255,255,255)
        h.Parent        = workspace
        return h
    end)
    if ok then espBoxes[obj] = hl end
end

local function removeESP(obj)
    if espBoxes[obj] then
        pcall(function() espBoxes[obj]:Destroy() end)
        espBoxes[obj] = nil
    end
end

-- ================================================================
--  ANTI-LAG
-- ================================================================
local function applyAntiLag()
    if antiLagActive then return end
    antiLagActive = true
    log("Anti-Lag applied")

    pcall(function()
        -- FPS cap via render stepping
        if CFG.REDUCE_RENDER then
            settings().Rendering.QualityLevel = 1
        end

        -- Kill shadows
        if CFG.KILL_SHADOWS then
            Lighting.GlobalShadows    = false
            Lighting.FogEnd           = 9e9
            Lighting.Brightness       = 1
        end

        -- Kill particles across workspace
        if CFG.KILL_PARTICLES then
            for _, v in ipairs(workspace:GetDescendants()) do
                if v:IsA("ParticleEmitter") or v:IsA("Trail")
                or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
                    pcall(function() v.Enabled = false end)
                end
            end
            -- also catch future ones
            workspace.DescendantAdded:Connect(function(v)
                if v:IsA("ParticleEmitter") or v:IsA("Trail")
                or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
                    task.wait()
                    pcall(function() v.Enabled = false end)
                end
            end)
        end
    end)
end

local function removeAntiLag()
    if not antiLagActive then return end
    antiLagActive = false
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
        Lighting.GlobalShadows = true
    end)
    log("Anti-Lag removed")
end

-- ================================================================
--  PRIVATE SERVER LINK PROMPT
--  Shows a modal asking for PS link, then calls onConfirm(link)
-- ================================================================
local promptQueue = {}
local promptActive = false

local function showPSPrompt(data, onConfirm, onSkip)
    -- Queue if another prompt is already open
    if promptActive then
        table.insert(promptQueue, { data=data, onConfirm=onConfirm, onSkip=onSkip })
        return
    end
    promptActive = true

    local tier     = BRAINROT_TIERS[data.name] or "T1"
    local tierMeta = TIER_META[tier]
    local mutInfo  = MUTATION_DATA[data.mutation] or MUTATION_DATA["None"]
    local isSecret = tier == "SECRET"

    local ScreenGui = game.CoreGui:FindFirstChild("SAB_SecretScanner")
    if not ScreenGui then onSkip() return end

    -- Dim overlay
    local Overlay = Instance.new("Frame")
    Overlay.Size  = UDim2.new(1,0,1,0)
    Overlay.BackgroundColor3 = Color3.new(0,0,0)
    Overlay.BackgroundTransparency = 0.45
    Overlay.BorderSizePixel = 0
    Overlay.ZIndex = 80
    Overlay.Parent = ScreenGui

    -- Modal
    local Modal = Instance.new("Frame")
    Modal.Size = UDim2.new(0,430,0,310)
    Modal.Position = UDim2.new(0.5,-215,0.5,-155)
    Modal.BackgroundColor3 = Color3.fromRGB(10,6,20)
    Modal.BorderSizePixel = 0
    Modal.ZIndex = 81
    Modal.ClipsDescendants = true
    Modal.Parent = ScreenGui
    Instance.new("UICorner",Modal).CornerRadius = UDim.new(0,18)
    local MS = Instance.new("UIStroke",Modal)
    MS.Color = isSecret and Color3.fromRGB(168,85,247) or tierMeta.color
    MS.Thickness = 2
    MS.Transparency = 0.1

    -- Pop-in animation
    Modal.Size = UDim2.new(0,0,0,0)
    Modal.Position = UDim2.new(0.5,0,0.5,0)
    TweenService:Create(Modal, TweenInfo.new(0.35,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{
        Size=UDim2.new(0,430,0,310),
        Position=UDim2.new(0.5,-215,0.5,-155)
    }):Play()

    -- Header strip
    local Header = Instance.new("Frame",Modal)
    Header.Size = UDim2.new(1,0,0,72)
    Header.BackgroundColor3 = Color3.fromRGB(20,8,45)
    Header.BorderSizePixel = 0
    Header.ZIndex = 82
    local HG = Instance.new("UIGradient",Header)
    HG.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, isSecret and Color3.fromRGB(60,15,110) or tierMeta.bgCol),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12,6,25)),
    })
    HG.Rotation = 90
    local HC = Instance.new("UICorner",Header)
    HC.CornerRadius = UDim.new(0,18)
    -- fill bottom corners of header
    local HFix = Instance.new("Frame",Header)
    HFix.Size = UDim2.new(1,0,0,18)
    HFix.Position = UDim2.new(0,0,1,-18)
    HFix.BackgroundColor3 = Color3.fromRGB(20,8,45)
    HFix.BorderSizePixel = 0
    HFix.ZIndex = 82

    -- Tier badge in header
    local BadgeFrame = Instance.new("Frame",Header)
    BadgeFrame.Size = UDim2.new(0,80,0,24)
    BadgeFrame.Position = UDim2.new(0,12,0,10)
    BadgeFrame.BackgroundColor3 = tierMeta.color
    BadgeFrame.BorderSizePixel = 0
    BadgeFrame.ZIndex = 83
    Instance.new("UICorner",BadgeFrame).CornerRadius = UDim.new(0,6)
    local BadgeLbl = Instance.new("TextLabel",BadgeFrame)
    BadgeLbl.Size = UDim2.new(1,0,1,0)
    BadgeLbl.BackgroundTransparency = 1
    BadgeLbl.Text = tierMeta.badge.." "..tier
    BadgeLbl.TextColor3 = Color3.new(1,1,1)
    BadgeLbl.TextSize = 11
    BadgeLbl.Font = Enum.Font.GothamBold
    BadgeLbl.ZIndex = 84

    -- Brainrot name
    local NameLbl = Instance.new("TextLabel",Header)
    NameLbl.Size = UDim2.new(1,-24,0,26)
    NameLbl.Position = UDim2.new(0,12,0,36)
    NameLbl.BackgroundTransparency = 1
    NameLbl.Text = (isSecret and "👑 " or mutInfo.emoji.." ")..data.name
    NameLbl.TextColor3 = isSecret and Color3.fromRGB(230,180,255) or Color3.new(1,1,1)
    NameLbl.TextSize = 17
    NameLbl.Font = Enum.Font.GothamBold
    NameLbl.TextXAlignment = Enum.TextXAlignment.Left
    NameLbl.ZIndex = 83

    -- Info pills row
    local PillRow = Instance.new("Frame",Modal)
    PillRow.Size = UDim2.new(1,-24,0,30)
    PillRow.Position = UDim2.new(0,12,0,80)
    PillRow.BackgroundTransparency = 1
    PillRow.ZIndex = 82
    local PillLayout = Instance.new("UIListLayout",PillRow)
    PillLayout.FillDirection = Enum.FillDirection.Horizontal
    PillLayout.Padding = UDim.new(0,6)
    PillLayout.VerticalAlignment = Enum.VerticalAlignment.Center

    local function makePill(parent, text, col)
        local p = Instance.new("Frame",parent)
        p.AutomaticSize = Enum.AutomaticSize.X
        p.Size = UDim2.new(0,0,1,0)
        p.BackgroundColor3 = col or Color3.fromRGB(30,15,55)
        p.BorderSizePixel = 0
        p.ZIndex = 83
        Instance.new("UICorner",p).CornerRadius = UDim.new(0,8)
        local pl = Instance.new("UIPadding",p)
        pl.PaddingLeft = UDim.new(0,8); pl.PaddingRight = UDim.new(0,8)
        local t = Instance.new("TextLabel",p)
        t.AutomaticSize = Enum.AutomaticSize.X
        t.Size = UDim2.new(0,0,1,0)
        t.BackgroundTransparency = 1
        t.Text = text
        t.TextColor3 = Color3.new(1,1,1)
        t.TextSize = 11
        t.Font = Enum.Font.GothamBold
        t.ZIndex = 84
        return p
    end

    makePill(PillRow, mutInfo.emoji.." "..data.mutation.." ("..mutInfo.mult.."x)", c3(mutInfo.color))
    makePill(PillRow, data.locLabel)
    if #data.traits > 0 then
        makePill(PillRow, "🎯 "..#data.traits.." trait"..(#data.traits>1 and "s" or ""), Color3.fromRGB(22,80,40))
    end

    -- Instruction label
    local InstrLbl = Instance.new("TextLabel",Modal)
    InstrLbl.Size = UDim2.new(1,-24,0,18)
    InstrLbl.Position = UDim2.new(0,12,0,120)
    InstrLbl.BackgroundTransparency = 1
    InstrLbl.Text = "📋  Paste your Private Server link to send to Discord:"
    InstrLbl.TextColor3 = Color3.fromRGB(150,110,210)
    InstrLbl.TextSize = 12
    InstrLbl.Font = Enum.Font.Gotham
    InstrLbl.TextXAlignment = Enum.TextXAlignment.Left
    InstrLbl.ZIndex = 82

    -- Text box
    local BoxFrame = Instance.new("Frame",Modal)
    BoxFrame.Size = UDim2.new(1,-24,0,42)
    BoxFrame.Position = UDim2.new(0,12,0,144)
    BoxFrame.BackgroundColor3 = Color3.fromRGB(18,10,35)
    BoxFrame.BorderSizePixel = 0
    BoxFrame.ZIndex = 82
    Instance.new("UICorner",BoxFrame).CornerRadius = UDim.new(0,10)
    local BoxStroke = Instance.new("UIStroke",BoxFrame)
    BoxStroke.Color = Color3.fromRGB(80,40,130)
    BoxStroke.Thickness = 1

    local TextBox = Instance.new("TextBox",BoxFrame)
    TextBox.Size = UDim2.new(1,-16,1,0)
    TextBox.Position = UDim2.new(0,8,0,0)
    TextBox.BackgroundTransparency = 1
    TextBox.Text = ""
    TextBox.PlaceholderText = "https://www.roblox.com/games/..."
    TextBox.PlaceholderColor3 = Color3.fromRGB(80,55,110)
    TextBox.TextColor3 = Color3.fromRGB(220,200,255)
    TextBox.TextSize = 12
    TextBox.Font = Enum.Font.Gotham
    TextBox.ClearTextOnFocus = false
    TextBox.ZIndex = 83

    TextBox.Focused:Connect(function()
        TweenService:Create(BoxStroke,TweenInfo.new(0.2),{Color=Color3.fromRGB(168,85,247)}):Play()
    end)
    TextBox.FocusLost:Connect(function()
        TweenService:Create(BoxStroke,TweenInfo.new(0.2),{Color=Color3.fromRGB(80,40,130)}):Play()
    end)

    -- Note label
    local NoteLbl = Instance.new("TextLabel",Modal)
    NoteLbl.Size = UDim2.new(1,-24,0,16)
    NoteLbl.Position = UDim2.new(0,12,0,192)
    NoteLbl.BackgroundTransparency = 1
    NoteLbl.Text = "ℹ️  Leave blank to send without a link  •  Skip to not send at all"
    NoteLbl.TextColor3 = Color3.fromRGB(90,65,130)
    NoteLbl.TextSize = 10
    NoteLbl.Font = Enum.Font.Gotham
    NoteLbl.TextXAlignment = Enum.TextXAlignment.Left
    NoteLbl.ZIndex = 82

    -- Button row
    local BtnRow = Instance.new("Frame",Modal)
    BtnRow.Size = UDim2.new(1,-24,0,44)
    BtnRow.Position = UDim2.new(0,12,0,254)
    BtnRow.BackgroundTransparency = 1
    BtnRow.ZIndex = 82
    local BtnLayout = Instance.new("UIListLayout",BtnRow)
    BtnLayout.FillDirection = Enum.FillDirection.Horizontal
    BtnLayout.Padding = UDim.new(0,8)
    BtnLayout.VerticalAlignment = Enum.VerticalAlignment.Center

    local function makeBtn(parent, text, bgCol, textCol, cb)
        local b = Instance.new("TextButton",parent)
        b.Size = UDim2.new(0.5,-4,1,0)
        b.BackgroundColor3 = bgCol
        b.Text = text
        b.TextColor3 = textCol or Color3.new(1,1,1)
        b.TextSize = 13
        b.Font = Enum.Font.GothamBold
        b.BorderSizePixel = 0
        b.ZIndex = 83
        Instance.new("UICorner",b).CornerRadius = UDim.new(0,10)
        b.MouseButton1Click:Connect(cb)
        b.MouseEnter:Connect(function()
            TweenService:Create(b,TweenInfo.new(0.15),{BackgroundTransparency=0.2}):Play()
        end)
        b.MouseLeave:Connect(function()
            TweenService:Create(b,TweenInfo.new(0.15),{BackgroundTransparency=0}):Play()
        end)
        return b
    end

    local function closeModal()
        TweenService:Create(Modal,TweenInfo.new(0.2,Enum.EasingStyle.Quart,Enum.EasingDirection.In),{
            Size=UDim2.new(0,0,0,0), Position=UDim2.new(0.5,0,0.5,0)
        }):Play()
        task.delay(0.25, function()
            Modal:Destroy()
            Overlay:Destroy()
            promptActive = false
            -- Process queue
            if #promptQueue > 0 then
                local next = table.remove(promptQueue,1)
                task.wait(0.1)
                showPSPrompt(next.data, next.onConfirm, next.onSkip)
            end
        end)
    end

    makeBtn(BtnRow, "📤  Send to Discord", Color3.fromRGB(88,28,135), Color3.new(1,1,1), function()
        local link = TextBox.Text:match("^%s*(.-)%s*$")
        closeModal()
        onConfirm(link ~= "" and link or nil)
    end)

    makeBtn(BtnRow, "⏭  Skip", Color3.fromRGB(25,15,45), Color3.fromRGB(120,80,180), function()
        closeModal()
        onSkip()
    end)
end

-- ================================================================
--  DISCORD WEBHOOK
-- ================================================================
local function sendWebhook(data, psLink)
    local tier     = BRAINROT_TIERS[data.name] or "T1"
    local tierMeta = TIER_META[tier]
    local mutInfo  = MUTATION_DATA[data.mutation] or MUTATION_DATA["None"]
    local isSecret = tier == "SECRET"
    local traits   = #data.traits > 0 and table.concat(data.traits,", ") or "None"
    local doPing   = CFG.PING_ROLE_ID ~= "" and (
        (data.locType=="BASE"   and CFG.PING_ON_BASE)   or
        (data.locType=="CARPET" and CFG.PING_ON_CARPET) or
        (data.locType=="WILD"   and CFG.PING_ON_WILD)
    )

    local embedColor = isSecret and CFG.COLOR_SECRET or mutInfo.color

    local psField = psLink
        and { name="🔗 Private Server", value="[Click to Raid]("..psLink..")", inline=false }
        or  { name="🔗 Private Server", value="*Not provided*", inline=false }

    local payload = {
        content = doPing and ("<@&"..CFG.PING_ROLE_ID..">") or nil,
        embeds = {{
            title = (isSecret and "👑 SECRET BRAINROT" or tierMeta.badge.." Brainrot Detected").."  —  "..data.name,
            description = string.format(
                "> %s  **%s** mutation  •  %s\n> Located: %s — `%s`",
                mutInfo.emoji,
                data.mutation ~= "None" and data.mutation or "No",
                mutInfo.rarity,
                data.locLabel, data.locExtra
            ),
            color  = embedColor,
            fields = {
                { name="💰 Tier",       value=tierMeta.badge.." `"..tier.."` — "..tierMeta.label,               inline=true  },
                { name="✨ Mutation",   value=mutInfo.emoji.." `"..data.mutation.."` × "..mutInfo.mult,          inline=true  },
                { name="📍 Location",  value=data.locLabel.." `"..data.locExtra.."`",                            inline=true  },
                { name="🎯 Traits ("..#data.traits..")", value="`"..traits.."`",                                 inline=false },
                psField,
                { name="🌐 Server ID", value="`"..tostring(game.JobId):sub(1,18).."…`",                         inline=true  },
                { name="⏰ Found At",  value="`"..data.time.."`",                                                inline=true  },
            },
            footer    = { text="SAB Raid Notifier v5.0 • Steal a Brainrot" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }}
    }

    pcall(function()
        local reqFn = (syn and syn.request) or (http and http.request) or request
            or error("No HTTP function found")
        local res = reqFn({
            Url="https://discord.com/api/webhooks/"..CFG.WEBHOOK_URL:match("webhooks/(.+)") or CFG.WEBHOOK_URL,
            Method="POST",
            Headers={["Content-Type"]="application/json"},
            Body=HttpService:JSONEncode(payload),
        })
        if res and res.StatusCode and res.StatusCode >= 400 then
            log("Webhook HTTP "..res.StatusCode)
        end
    end)
end

-- ================================================================
--  FULL DETECTION PIPELINE
-- ================================================================
local function processObject(obj)
    if notified[obj]        then return end
    if not obj:IsA("Model") then return end
    local name = obj.Name
    local tier = BRAINROT_TIERS[name]
    if not tier then return end
    if not tierPasses(tier) then return end

    -- Cooldown check
    local now = tick()
    if webhookCooldown[name] and (now - webhookCooldown[name]) < CFG.WEBHOOK_COOLDOWN then
        return
    end

    notified[obj] = true
    webhookCooldown[name] = now

    local mutation             = getMutation(obj)
    local traits               = getTraits(obj)
    local locType,locLabel,_,locExtra = detectLocation(obj)

    local data = {
        name     = name,
        tier     = tier,
        mutation = mutation,
        traits   = traits,
        locType  = locType,
        locLabel = locLabel,
        locExtra = locExtra,
        time     = os.date("%H:%M:%S"),
    }

    log(string.format("FOUND: %s [%s] | Mut: %s | %s", name, tier, mutation, locLabel))

    -- ESP
    addESP(obj, tier)

    -- Sound
    if tier == "SECRET" then
        playSound(CFG.SOUND_SECRET_ID)
    else
        playSound(CFG.SOUND_FOUND_ID)
    end

    -- Update GUI immediately
    if updateGUI then updateGUI(data) end

    -- Show PS link prompt, then send
    showPSPrompt(data, function(psLink)
        sendWebhook(data, psLink)
    end, function()
        log("Skipped webhook for: "..name)
    end)
end

-- ================================================================
--  SCAN
-- ================================================================
local function fullScan()
    if scanPaused then return end
    for _, child in ipairs(workspace:GetChildren()) do
        pcall(processObject, child)
        for _, desc in ipairs(child:GetDescendants()) do
            pcall(processObject, desc)
        end
    end
end

workspace.DescendantAdded:Connect(function(obj)
    task.wait(0.4)
    pcall(processObject, obj)
end)

workspace.DescendantRemoving:Connect(function(obj)
    notified[obj] = nil
    removeESP(obj)
end)

-- ================================================================
--  FPS COUNTER (shown in GUI)
-- ================================================================
local fpsValue = 0
local fpsBuffer = {}
RunService.RenderStepped:Connect(function(dt)
    table.insert(fpsBuffer, 1/dt)
    if #fpsBuffer > 30 then table.remove(fpsBuffer,1) end
    local sum = 0
    for _, v in ipairs(fpsBuffer) do sum = sum + v end
    fpsValue = math.floor(sum / #fpsBuffer)
end)

-- ================================================================
--  GUI
-- ================================================================
local function buildGUI()
    local old = game.CoreGui:FindFirstChild("SAB_SecretScanner")
    if old then old:Destroy() end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "SAB_SecretScanner"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = game.CoreGui

    -- ── MAIN WINDOW ─────────────────────────────────────────────
    local Main = Instance.new("Frame")
    Main.Name = "Main"
    Main.Size = UDim2.new(0,450,0,580)
    Main.Position = UDim2.new(0.5,-225,0.5,-290)
    Main.BackgroundColor3 = Color3.fromRGB(8,5,16)
    Main.BorderSizePixel = 0
    Main.ClipsDescendants = true
    Main.Parent = ScreenGui
    Instance.new("UICorner",Main).CornerRadius = UDim.new(0,16)
    local MainStroke = Instance.new("UIStroke",Main)
    MainStroke.Color = Color3.fromRGB(168,85,247)
    MainStroke.Thickness = 1.5
    MainStroke.Transparency = 0.4

    -- Ambient bg gradient
    local BG = Instance.new("Frame",Main)
    BG.Size = UDim2.new(1,0,1,0)
    BG.BackgroundColor3 = Color3.fromRGB(8,5,16)
    BG.BorderSizePixel = 0
    BG.ZIndex = 0
    local BGG = Instance.new("UIGradient",BG)
    BGG.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(18,8,36)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(8,5,18)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(5,12,28)),
    })
    BGG.Rotation = 135

    -- ── TITLE BAR ────────────────────────────────────────────────
    local TitleBar = Instance.new("Frame",Main)
    TitleBar.Size = UDim2.new(1,0,0,56)
    TitleBar.BackgroundColor3 = Color3.fromRGB(14,6,30)
    TitleBar.BorderSizePixel = 0
    TitleBar.ZIndex = 5
    local TBG = Instance.new("UIGradient",TitleBar)
    TBG.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(70,20,120)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(14,6,30)),
    })
    TBG.Rotation = 90
    Instance.new("UICorner",TitleBar).CornerRadius = UDim.new(0,16)
    local TBFix = Instance.new("Frame",TitleBar)
    TBFix.Size = UDim2.new(1,0,0,16); TBFix.Position = UDim2.new(0,0,1,-16)
    TBFix.BackgroundColor3 = Color3.fromRGB(14,6,30); TBFix.BorderSizePixel = 0; TBFix.ZIndex = 5

    -- Live FPS badge in title
    local FPSBadge = Instance.new("Frame",TitleBar)
    FPSBadge.Size = UDim2.new(0,62,0,22)
    FPSBadge.Position = UDim2.new(0,12,0.5,-11)
    FPSBadge.BackgroundColor3 = Color3.fromRGB(22,80,22)
    FPSBadge.BorderSizePixel = 0; FPSBadge.ZIndex = 6
    Instance.new("UICorner",FPSBadge).CornerRadius = UDim.new(0,6)
    local FPSLbl = Instance.new("TextLabel",FPSBadge)
    FPSLbl.Size = UDim2.new(1,0,1,0); FPSLbl.BackgroundTransparency = 1
    FPSLbl.Text = "⚡ 60"; FPSLbl.TextColor3 = Color3.fromRGB(74,222,128)
    FPSLbl.TextSize = 11; FPSLbl.Font = Enum.Font.GothamBold; FPSLbl.ZIndex = 7
    RunService.RenderStepped:Connect(function()
        local col = fpsValue >= 55 and Color3.fromRGB(74,222,128)
            or fpsValue >= 35 and Color3.fromRGB(250,204,21)
            or Color3.fromRGB(239,68,68)
        FPSLbl.Text = "⚡ "..fpsValue
        FPSLbl.TextColor3 = col
        FPSBadge.BackgroundColor3 = fpsValue >= 55 and Color3.fromRGB(15,50,15)
            or fpsValue >= 35 and Color3.fromRGB(50,40,5)
            or Color3.fromRGB(50,10,10)
    end)

    local TitleLbl = Instance.new("TextLabel",TitleBar)
    TitleLbl.Size = UDim2.new(1,-180,1,0)
    TitleLbl.Position = UDim2.new(0,82,0,0)
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Text = "🧠  SAB Raid Notifier"
    TitleLbl.TextColor3 = Color3.new(1,1,1)
    TitleLbl.TextSize = 16; TitleLbl.Font = Enum.Font.GothamBold
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    TitleLbl.ZIndex = 6

    local SubLbl = Instance.new("TextLabel",TitleBar)
    SubLbl.Size = UDim2.new(1,-180,0,14)
    SubLbl.Position = UDim2.new(0,82,0,34)
    SubLbl.BackgroundTransparency = 1
    SubLbl.Text = "v5.0  •  Steal a Brainrot"
    SubLbl.TextColor3 = Color3.fromRGB(140,80,220)
    SubLbl.TextSize = 10; SubLbl.Font = Enum.Font.Gotham
    SubLbl.TextXAlignment = Enum.TextXAlignment.Left
    SubLbl.ZIndex = 6

    -- Window control buttons
    local function makeCtrlBtn(xOff, lbl, col, cb)
        local b = Instance.new("TextButton",TitleBar)
        b.Size = UDim2.new(0,28,0,28)
        b.Position = UDim2.new(1,xOff,0.5,-14)
        b.BackgroundColor3 = col
        b.Text = lbl; b.TextColor3 = Color3.new(1,1,1)
        b.TextSize = 12; b.Font = Enum.Font.GothamBold
        b.BorderSizePixel = 0; b.ZIndex = 7
        Instance.new("UICorner",b).CornerRadius = UDim.new(0,7)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    makeCtrlBtn(-36, "✕", Color3.fromRGB(40,15,15), function() Main.Visible = false end)
    local minimized = false
    makeCtrlBtn(-70, "—", Color3.fromRGB(30,15,55), function()
        minimized = not minimized
        TweenService:Create(Main,TweenInfo.new(0.3,Enum.EasingStyle.Quart),{
            Size = minimized and UDim2.new(0,450,0,56) or UDim2.new(0,450,0,580)
        }):Play()
    end)

    -- Draggable
    local drag, dStart, dPos = false, nil, nil
    TitleBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            drag=true; dStart=i.Position; dPos=Main.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - dStart
            Main.Position = UDim2.new(dPos.X.Scale, dPos.X.Offset+d.X, dPos.Y.Scale, dPos.Y.Offset+d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag=false end
    end)

    -- ── STATS ROW ────────────────────────────────────────────────
    local StatsRow = Instance.new("Frame",Main)
    StatsRow.Size = UDim2.new(1,-24,0,50)
    StatsRow.Position = UDim2.new(0,12,0,64)
    StatsRow.BackgroundColor3 = Color3.fromRGB(14,8,28)
    StatsRow.BorderSizePixel = 0; StatsRow.ZIndex = 4
    Instance.new("UICorner",StatsRow).CornerRadius = UDim.new(0,10)
    local SRL = Instance.new("UIListLayout",StatsRow)
    SRL.FillDirection = Enum.FillDirection.Horizontal
    SRL.VerticalAlignment = Enum.VerticalAlignment.Center

    local statLabels = {}
    local statDefs = {
        {"FOUND","0",Color3.fromRGB(168,85,247)},
        {"SECRETS","0",Color3.fromRGB(250,204,21)},
        {"PLAYERS",tostring(#Players:GetPlayers()),Color3.fromRGB(34,197,94)},
        {"STATUS","ON",Color3.fromRGB(74,222,128)},
    }
    for _, def in ipairs(statDefs) do
        local cell = Instance.new("Frame",StatsRow)
        cell.Size = UDim2.new(0.25,0,1,0)
        cell.BackgroundTransparency = 1; cell.ZIndex = 5
        local top = Instance.new("TextLabel",cell)
        top.Size = UDim2.new(1,0,0,18); top.Position = UDim2.new(0,0,0,6)
        top.BackgroundTransparency = 1; top.Text = def[1]
        top.TextColor3 = Color3.fromRGB(100,65,160); top.TextSize = 9
        top.Font = Enum.Font.GothamBold; top.ZIndex = 6
        local val = Instance.new("TextLabel",cell)
        val.Name = def[1]
        val.Size = UDim2.new(1,0,0,22); val.Position = UDim2.new(0,0,0,22)
        val.BackgroundTransparency = 1; val.Text = def[2]
        val.TextColor3 = def[3]; val.TextSize = 16
        val.Font = Enum.Font.GothamBold; val.ZIndex = 6
        statLabels[def[1]] = val
    end

    Players.PlayerAdded:Connect(function()
        statLabels["PLAYERS"].Text = tostring(#Players:GetPlayers())
    end)
    Players.PlayerRemoving:Connect(function()
        task.wait()
        statLabels["PLAYERS"].Text = tostring(#Players:GetPlayers())
    end)

    -- ── TABS ─────────────────────────────────────────────────────
    local TabBar = Instance.new("Frame",Main)
    TabBar.Size = UDim2.new(1,-24,0,32)
    TabBar.Position = UDim2.new(0,12,0,122)
    TabBar.BackgroundColor3 = Color3.fromRGB(12,6,24)
    TabBar.BorderSizePixel = 0; TabBar.ZIndex = 4
    Instance.new("UICorner",TabBar).CornerRadius = UDim.new(0,10)

    local TABS = {"👑 Secrets","⭐ All","👥 Players","⚙️ Settings","ℹ️ Info"}
    local tabBtns = {}
    local currentTab = 1

    for i, name in ipairs(TABS) do
        local b = Instance.new("TextButton",TabBar)
        b.Size = UDim2.new(1/#TABS,-2,1,-6)
        b.Position = UDim2.new((i-1)/#TABS,1,0,3)
        b.BackgroundColor3 = i==1 and Color3.fromRGB(70,20,120) or Color3.fromRGB(12,6,24)
        b.Text = name; b.TextSize = 10
        b.TextColor3 = i==1 and Color3.new(1,1,1) or Color3.fromRGB(100,65,160)
        b.Font = Enum.Font.GothamBold
        b.BorderSizePixel = 0; b.ZIndex = 5
        Instance.new("UICorner",b).CornerRadius = UDim.new(0,7)
        tabBtns[i] = b
    end

    -- ── SCROLL AREA ──────────────────────────────────────────────
    local Scroll = Instance.new("ScrollingFrame",Main)
    Scroll.Size = UDim2.new(1,-24,0,396)
    Scroll.Position = UDim2.new(0,12,0,162)
    Scroll.BackgroundTransparency = 1; Scroll.BorderSizePixel = 0
    Scroll.ScrollBarThickness = 3
    Scroll.ScrollBarImageColor3 = Color3.fromRGB(168,85,247)
    Scroll.CanvasSize = UDim2.new(0,0,0,0)
    Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Scroll.ZIndex = 4

    local ListLayout = Instance.new("UIListLayout",Scroll)
    ListLayout.Padding = UDim.new(0,6)
    ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    local LP = Instance.new("UIPadding",Scroll)
    LP.PaddingTop = UDim.new(0,4); LP.PaddingBottom = UDim.new(0,4)

    local EmptyLbl = Instance.new("TextLabel",Scroll)
    EmptyLbl.Size = UDim2.new(1,0,0,160)
    EmptyLbl.BackgroundTransparency = 1
    EmptyLbl.Text = "👑\n\nScanning the server...\nNo brainrots found yet."
    EmptyLbl.TextColor3 = Color3.fromRGB(60,35,100)
    EmptyLbl.TextSize = 13; EmptyLbl.Font = Enum.Font.Gotham
    EmptyLbl.TextWrapped = true; EmptyLbl.ZIndex = 5

    local cardPool = {}
    local function clearCards()
        for _, c in ipairs(cardPool) do pcall(function() c:Destroy() end) end
        cardPool = {}
    end

    -- ── BRAINROT CARD ────────────────────────────────────────────
    local function makeCard(data, idx)
        local tier     = BRAINROT_TIERS[data.name] or "T1"
        local tm       = TIER_META[tier]
        local mi       = MUTATION_DATA[data.mutation] or MUTATION_DATA["None"]
        local isSecret = tier == "SECRET"
        local cardH    = isSecret and 118 or 96

        local card = Instance.new("Frame",Scroll)
        card.Size = UDim2.new(1,-4,0,cardH)
        card.BackgroundColor3 = isSecret and Color3.fromRGB(22,8,44) or Color3.fromRGB(14,8,26)
        card.BorderSizePixel = 0; card.LayoutOrder = idx; card.ZIndex = 5
        table.insert(cardPool, card)
        Instance.new("UICorner",card).CornerRadius = UDim.new(0,10)
        local cs = Instance.new("UIStroke",card)
        cs.Color = isSecret and Color3.fromRGB(168,85,247) or Color3.fromRGB(40,22,65)
        cs.Thickness = isSecret and 1.2 or 0.7
        cs.Transparency = isSecret and 0.05 or 0.55

        -- Left tier bar
        local bar = Instance.new("Frame",card)
        bar.Size = UDim2.new(0,3,1,-14); bar.Position = UDim2.new(0,0,0,7)
        bar.BackgroundColor3 = tm.color; bar.BorderSizePixel = 0; bar.ZIndex = 6
        Instance.new("UICorner",bar).CornerRadius = UDim.new(0,2)

        -- Tier badge top-right
        local badge = Instance.new("Frame",card)
        badge.Size = UDim2.new(0,68,0,20); badge.Position = UDim2.new(1,-74,0,8)
        badge.BackgroundColor3 = tm.color; badge.BorderSizePixel = 0; badge.ZIndex = 6
        Instance.new("UICorner",badge).CornerRadius = UDim.new(0,6)
        local bl = Instance.new("TextLabel",badge)
        bl.Size = UDim2.new(1,0,1,0); bl.BackgroundTransparency = 1
        bl.Text = tm.badge.." "..tier; bl.TextColor3 = Color3.new(1,1,1)
        bl.TextSize = 10; bl.Font = Enum.Font.GothamBold; bl.ZIndex = 7

        -- Name
        local nl = Instance.new("TextLabel",card)
        nl.Size = UDim2.new(1,-90,0,20); nl.Position = UDim2.new(0,12,0,6)
        nl.BackgroundTransparency = 1
        nl.Text = (isSecret and "👑 " or "")..data.name
        nl.TextColor3 = isSecret and Color3.fromRGB(225,175,255) or Color3.fromRGB(215,200,240)
        nl.TextSize = 13; nl.Font = Enum.Font.GothamBold
        nl.TextXAlignment = Enum.TextXAlignment.Left
        nl.TextTruncate = Enum.TextTruncate.AtEnd; nl.ZIndex = 6

        -- Mutation
        local ml = Instance.new("TextLabel",card)
        ml.Size = UDim2.new(0.55,0,0,15); ml.Position = UDim2.new(0,12,0,28)
        ml.BackgroundTransparency = 1
        ml.Text = mi.emoji.."  "..data.mutation.."  ("..mi.mult.."x)"
        ml.TextColor3 = c3(mi.color); ml.TextSize = 11; ml.Font = Enum.Font.Gotham
        ml.TextXAlignment = Enum.TextXAlignment.Left; ml.ZIndex = 6

        -- Location
        local ll = Instance.new("TextLabel",card)
        ll.Size = UDim2.new(1,-12,0,15); ll.Position = UDim2.new(0,12,0,44)
        ll.BackgroundTransparency = 1
        ll.Text = data.locLabel.."  •  "..data.locExtra
        ll.TextColor3 = Color3.fromRGB(100,75,150); ll.TextSize = 11; ll.Font = Enum.Font.Gotham
        ll.TextXAlignment = Enum.TextXAlignment.Left; ll.ZIndex = 6

        -- Traits
        local tl = Instance.new("TextLabel",card)
        tl.Size = UDim2.new(1,-12,0,14); tl.Position = UDim2.new(0,12,0,60)
        tl.BackgroundTransparency = 1
        tl.Text = #data.traits > 0 and "🎯 "..table.concat(data.traits,", ") or "🎯 No traits"
        tl.TextColor3 = Color3.fromRGB(80,170,80); tl.TextSize = 10; tl.Font = Enum.Font.Gotham
        tl.TextXAlignment = Enum.TextXAlignment.Left
        tl.TextTruncate = Enum.TextTruncate.AtEnd; tl.ZIndex = 6

        -- Time
        local timel = Instance.new("TextLabel",card)
        timel.Size = UDim2.new(1,-12,0,13); timel.Position = UDim2.new(0,12,1,-17)
        timel.BackgroundTransparency = 1
        timel.Text = "⏰ "..data.time.."  •  "..data.locType
        timel.TextColor3 = Color3.fromRGB(55,35,85); timel.TextSize = 10; timel.Font = Enum.Font.Gotham
        timel.TextXAlignment = Enum.TextXAlignment.Left; timel.ZIndex = 6

        -- Secret shimmer
        if isSecret then
            local shim = Instance.new("Frame",card)
            shim.Size = UDim2.new(0,50,1,0); shim.Position = UDim2.new(-0.2,0,0,0)
            shim.BackgroundColor3 = Color3.new(1,1,1); shim.BackgroundTransparency = 0.9
            shim.BorderSizePixel = 0; shim.ZIndex = 7
            Instance.new("UICorner",shim).CornerRadius = UDim.new(0,4)
            task.spawn(function()
                while shim.Parent do
                    TweenService:Create(shim,TweenInfo.new(1.8,Enum.EasingStyle.Sine),{
                        Position=UDim2.new(1.2,0,0,0)
                    }):Play()
                    task.wait(3.5)
                    shim.Position = UDim2.new(-0.2,0,0,0)
                end
            end)
        end

        return card
    end

    -- ── PLAYERS TAB ──────────────────────────────────────────────
    local function makePlayersTab()
        local list = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            local pf = Instance.new("Frame",Scroll)
            pf.Size = UDim2.new(1,-4,0,56)
            pf.BackgroundColor3 = Color3.fromRGB(14,8,26)
            pf.BorderSizePixel = 0; pf.ZIndex = 5
            table.insert(cardPool, pf)
            Instance.new("UICorner",pf).CornerRadius = UDim.new(0,10)
            local ps = Instance.new("UIStroke",pf)
            ps.Color = Color3.fromRGB(40,22,65); ps.Thickness = 0.7; ps.Transparency = 0.55

            local nameLbl = Instance.new("TextLabel",pf)
            nameLbl.Size = UDim2.new(0.6,0,0,22); nameLbl.Position = UDim2.new(0,12,0,6)
            nameLbl.BackgroundTransparency = 1
            nameLbl.Text = (plr == localPlayer and "🟢 " or "👤 ")..plr.DisplayName
            nameLbl.TextColor3 = plr == localPlayer and Color3.fromRGB(74,222,128) or Color3.fromRGB(200,180,240)
            nameLbl.TextSize = 13; nameLbl.Font = Enum.Font.GothamBold
            nameLbl.TextXAlignment = Enum.TextXAlignment.Left; nameLbl.ZIndex = 6

            local usernameLbl = Instance.new("TextLabel",pf)
            usernameLbl.Size = UDim2.new(0.6,0,0,16); usernameLbl.Position = UDim2.new(0,12,0,30)
            usernameLbl.BackgroundTransparency = 1
            usernameLbl.Text = "@"..plr.Name
            usernameLbl.TextColor3 = Color3.fromRGB(80,55,120); usernameLbl.TextSize = 10
            usernameLbl.Font = Enum.Font.Gotham
            usernameLbl.TextXAlignment = Enum.TextXAlignment.Left; usernameLbl.ZIndex = 6

            local pingLbl = Instance.new("TextLabel",pf)
            pingLbl.Size = UDim2.new(0.38,0,1,0); pingLbl.Position = UDim2.new(0.62,0,0,0)
            pingLbl.BackgroundTransparency = 1
            pingLbl.Text = "Account Age: "..plr.AccountAge.."d"
            pingLbl.TextColor3 = Color3.fromRGB(100,75,150); pingLbl.TextSize = 10
            pingLbl.Font = Enum.Font.Gotham
            pingLbl.TextXAlignment = Enum.TextXAlignment.Right; pingLbl.ZIndex = 6
        end
        return list
    end

    -- ── SETTINGS TAB ─────────────────────────────────────────────
    local function makeSettingsTab()
        local function makeToggle(parent, labelText, state, onChange)
            local row = Instance.new("Frame",parent)
            row.Size = UDim2.new(1,0,0,44)
            row.BackgroundColor3 = Color3.fromRGB(14,8,26)
            row.BorderSizePixel = 0; row.ZIndex = 5
            table.insert(cardPool, row)
            Instance.new("UICorner",row).CornerRadius = UDim.new(0,10)

            local lbl = Instance.new("TextLabel",row)
            lbl.Size = UDim2.new(0.7,0,1,0); lbl.Position = UDim2.new(0,12,0,0)
            lbl.BackgroundTransparency = 1; lbl.Text = labelText
            lbl.TextColor3 = Color3.fromRGB(180,150,220); lbl.TextSize = 12
            lbl.Font = Enum.Font.Gotham; lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.ZIndex = 6

            local track = Instance.new("Frame",row)
            track.Size = UDim2.new(0,46,0,24); track.Position = UDim2.new(1,-58,0.5,-12)
            track.BackgroundColor3 = state and Color3.fromRGB(88,28,135) or Color3.fromRGB(30,18,50)
            track.BorderSizePixel = 0; track.ZIndex = 6
            Instance.new("UICorner",track).CornerRadius = UDim.new(0,12)

            local knob = Instance.new("Frame",track)
            knob.Size = UDim2.new(0,18,0,18); knob.Position = state and UDim2.new(1,-21,0.5,-9) or UDim2.new(0,3,0.5,-9)
            knob.BackgroundColor3 = Color3.new(1,1,1); knob.BorderSizePixel = 0; knob.ZIndex = 7
            Instance.new("UICorner",knob).CornerRadius = UDim.new(0,9)

            local on = state
            track.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 then
                    on = not on
                    TweenService:Create(track,TweenInfo.new(0.2),{
                        BackgroundColor3 = on and Color3.fromRGB(88,28,135) or Color3.fromRGB(30,18,50)
                    }):Play()
                    TweenService:Create(knob,TweenInfo.new(0.2),{
                        Position = on and UDim2.new(1,-21,0.5,-9) or UDim2.new(0,3,0.5,-9)
                    }):Play()
                    onChange(on)
                end
            end)
        end

        makeToggle(Scroll, "🛡️  Anti-Lag",          CFG.ANTI_LAG_ON,     function(v) CFG.ANTI_LAG_ON=v if v then applyAntiLag() else removeAntiLag() end end)
        makeToggle(Scroll, "💥  Kill Particles",      CFG.KILL_PARTICLES,  function(v) CFG.KILL_PARTICLES=v end)
        makeToggle(Scroll, "🌑  Disable Shadows",     CFG.KILL_SHADOWS,    function(v) CFG.KILL_SHADOWS=v end)
        makeToggle(Scroll, "🔭  ESP Highlights",      CFG.ESP_ON,          function(v) CFG.ESP_ON=v end)
        makeToggle(Scroll, "👑  ESP Secrets Only",    CFG.ESP_SECRET_ONLY, function(v) CFG.ESP_SECRET_ONLY=v end)
        makeToggle(Scroll, "🔔  Sound Alerts",        CFG.SOUND_ON,        function(v) CFG.SOUND_ON=v end)
        makeToggle(Scroll, "🏠  Ping on Base",        CFG.PING_ON_BASE,    function(v) CFG.PING_ON_BASE=v end)
        makeToggle(Scroll, "🟥  Ping on Red Carpet",  CFG.PING_ON_CARPET,  function(v) CFG.PING_ON_CARPET=v end)
        makeToggle(Scroll, "🌿  Ping on Wild Spawn",  CFG.PING_ON_WILD,    function(v) CFG.PING_ON_WILD=v end)
        makeToggle(Scroll, "⏸️  Pause Scanning",      scanPaused,          function(v)
            scanPaused = v
            statLabels["STATUS"].Text = v and "PAUSED" or "ON"
            statLabels["STATUS"].TextColor3 = v and Color3.fromRGB(239,68,68) or Color3.fromRGB(74,222,128)
        end)
    end

    -- ── INFO TAB ─────────────────────────────────────────────────
    local function makeInfoTab()
        local rows = {
            {"🧠","Brainrots tracked",   (function() local c=0 for _ in pairs(BRAINROT_TIERS) do c=c+1 end return c end)()},
            {"👑","Secret brainrots",    "7"},
            {"✨","Mutations tracked",   tostring(#(function() local t={} for k in pairs(MUTATION_DATA) do if k~="None" then table.insert(t,k) end end return t end)())},
            {"🎯","Traits tracked",      tostring(#ALL_TRAITS)},
            {"💰","Min tier alert",      CFG.MIN_TIER},
            {"⏱️","Scan interval",        CFG.CHECK_INTERVAL.."s"},
            {"🔁","Webhook cooldown",    CFG.WEBHOOK_COOLDOWN.."s"},
            {"🔔","Role ping",           CFG.PING_ROLE_ID~="" and "Configured" or "None"},
            {"🎮","Game PlaceId",        tostring(game.PlaceId)},
            {"🌐","Server JobId",        tostring(game.JobId):sub(1,18).."…"},
            {"👤","Your username",       localPlayer.Name},
        }
        for _, r in ipairs(rows) do
            local row = Instance.new("Frame",Scroll)
            row.Size = UDim2.new(1,0,0,36)
            row.BackgroundColor3 = Color3.fromRGB(14,8,26)
            row.BorderSizePixel = 0; row.ZIndex = 5
            table.insert(cardPool, row)
            Instance.new("UICorner",row).CornerRadius = UDim.new(0,8)

            local icon = Instance.new("TextLabel",row)
            icon.Size = UDim2.new(0,28,1,0); icon.BackgroundTransparency=1
            icon.Text=r[1]; icon.TextSize=16; icon.Font=Enum.Font.Gotham; icon.ZIndex=6

            local key = Instance.new("TextLabel",row)
            key.Size = UDim2.new(0.55,0,1,0); key.Position=UDim2.new(0,28,0,0)
            key.BackgroundTransparency=1; key.Text=r[2]
            key.TextColor3=Color3.fromRGB(120,80,180); key.TextSize=11
            key.Font=Enum.Font.Gotham; key.TextXAlignment=Enum.TextXAlignment.Left; key.ZIndex=6

            local val = Instance.new("TextLabel",row)
            val.Size = UDim2.new(0.42,-10,1,0); val.Position=UDim2.new(0.58,0,0,0)
            val.BackgroundTransparency=1; val.Text=tostring(r[3])
            val.TextColor3=Color3.fromRGB(210,185,255); val.TextSize=12
            val.Font=Enum.Font.GothamBold; val.TextXAlignment=Enum.TextXAlignment.Right; val.ZIndex=6
        end
    end

    -- ── TAB SWITCHING ────────────────────────────────────────────
    local function switchTab(idx)
        currentTab = idx
        for i, b in ipairs(tabBtns) do
            TweenService:Create(b,TweenInfo.new(0.18),{
                BackgroundColor3 = i==idx and Color3.fromRGB(70,20,120) or Color3.fromRGB(12,6,24)
            }):Play()
            b.TextColor3 = i==idx and Color3.new(1,1,1) or Color3.fromRGB(100,65,160)
        end
        clearCards()
        EmptyLbl.Visible = false

        if idx == 1 then
            local list = {}
            for _, d in ipairs(foundBrainrots) do
                if BRAINROT_TIERS[d.name] == "SECRET" then table.insert(list,d) end
            end
            EmptyLbl.Visible = #list == 0
            for i, d in ipairs(list) do makeCard(d,i) end

        elseif idx == 2 then
            EmptyLbl.Visible = #foundBrainrots == 0
            for i, d in ipairs(foundBrainrots) do makeCard(d,i) end

        elseif idx == 3 then
            makePlayersTab()

        elseif idx == 4 then
            makeSettingsTab()

        elseif idx == 5 then
            makeInfoTab()
        end
    end

    for i, b in ipairs(tabBtns) do
        b.MouseButton1Click:Connect(function() switchTab(i) end)
    end

    -- ── TOGGLE BUTTON ─────────────────────────────────────────────
    local Toggle = Instance.new("TextButton",ScreenGui)
    Toggle.Size = UDim2.new(0,44,0,44)
    Toggle.Position = UDim2.new(0,12,1,-56)
    Toggle.BackgroundColor3 = Color3.fromRGB(70,20,120)
    Toggle.Text = "🧠"; Toggle.TextSize = 22
    Toggle.Font = Enum.Font.GothamBold
    Toggle.BorderSizePixel = 0; Toggle.ZIndex = 20
    Instance.new("UICorner",Toggle).CornerRadius = UDim.new(0,12)
    local TS = Instance.new("UIStroke",Toggle)
    TS.Color = Color3.fromRGB(168,85,247); TS.Thickness = 1.5

    local notifBadge = Instance.new("Frame",Toggle)
    notifBadge.Size = UDim2.new(0,16,0,16)
    notifBadge.Position = UDim2.new(1,-10,0,-6)
    notifBadge.BackgroundColor3 = Color3.fromRGB(239,68,68)
    notifBadge.BorderSizePixel = 0; notifBadge.Visible = false; notifBadge.ZIndex = 21
    Instance.new("UICorner",notifBadge).CornerRadius = UDim.new(0,8)
    local notifNum = Instance.new("TextLabel",notifBadge)
    notifNum.Size = UDim2.new(1,0,1,0); notifNum.BackgroundTransparency = 1
    notifNum.Text = "0"; notifNum.TextColor3 = Color3.new(1,1,1)
    notifNum.TextSize = 9; notifNum.Font = Enum.Font.GothamBold; notifNum.ZIndex = 22

    local notifCount = 0
    Toggle.MouseButton1Click:Connect(function()
        Main.Visible = not Main.Visible
        if Main.Visible then
            notifCount = 0
            notifBadge.Visible = false
        end
    end)

    -- Keybind toggle
    UIS.InputBegan:Connect(function(input, gpe)
        if not gpe and input.KeyCode == CFG.KEYBIND_TOGGLE then
            Main.Visible = not Main.Visible
        end
    end)

    -- ── RETURN updateGUI ─────────────────────────────────────────
    return function(data)
        table.insert(foundBrainrots, 1, data)
        if #foundBrainrots > 200 then table.remove(foundBrainrots) end

        -- Update stats
        local secrets = 0
        for _, d in ipairs(foundBrainrots) do
            if BRAINROT_TIERS[d.name] == "SECRET" then secrets = secrets + 1 end
        end
        statLabels["FOUND"].Text   = tostring(#foundBrainrots)
        statLabels["SECRETS"].Text = tostring(secrets)

        -- Notification badge when hidden
        if not Main.Visible then
            notifCount = notifCount + 1
            notifBadge.Visible = true
            notifNum.Text = tostring(notifCount)
            TweenService:Create(Toggle,TweenInfo.new(0.15),{BackgroundColor3=Color3.fromRGB(120,30,180)}):Play()
            task.delay(0.5,function()
                TweenService:Create(Toggle,TweenInfo.new(0.3),{BackgroundColor3=Color3.fromRGB(70,20,120)}):Play()
            end)
        end

        -- Flash window border
        TweenService:Create(MainStroke,TweenInfo.new(0.15),{Transparency=0,Thickness=2.5}):Play()
        task.delay(0.6,function()
            TweenService:Create(MainStroke,TweenInfo.new(0.4),{Transparency=0.4,Thickness=1.5}):Play()
        end)

        -- Refresh current tab if showing brainrots
        if currentTab == 1 or currentTab == 2 then
            switchTab(currentTab)
        end
    end
end

-- ================================================================
--  BOOT
-- ================================================================
updateGUI = buildGUI()

-- Apply anti-lag immediately if configured
if CFG.ANTI_LAG_ON then
    applyAntiLag()
end

-- Initial scan
pcall(fullScan)

-- Print boot info
log("SAB Raid Notifier v5.0 started!")
log(string.format("Tracking %d brainrots | Min tier: %s | Interval: %ds",
    (function() local c=0 for _ in pairs(BRAINROT_TIERS) do c=c+1 end return c end)(),
    CFG.MIN_TIER, CFG.CHECK_INTERVAL))
log("Toggle GUI: "..tostring(CFG.KEYBIND_TOGGLE).." or 🧠 button")

-- ================================================================
--  MAIN LOOP
-- ================================================================
while task.wait(CFG.CHECK_INTERVAL) do
    pcall(fullScan)
end
ENDOFSCRIPT
echo "Done. Lines: $(wc -l < /mnt/user-data/outputs/SAB_Notifier_v5.lua)"
