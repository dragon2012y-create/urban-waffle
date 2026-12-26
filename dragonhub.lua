--// DRAGON HUB - UI สไตล์เมนูมืดโค้งมน (เขียนเอง ไม่ใช้ไลบรารี)
--// มี: เมนูข้าง, หัวหน้าต่าง (Discord/ค้นหา/ซ่อน/ปิด), การ์ดพับได้, สวิตช์, ช่องพิมพ์, ปุ่ม,
--//     สลับภาษา TH/EN, ปุ่มโลโก้ลอยตอนซ่อน UI, ลากย้ายหน้าต่างได้

local DISCORD_LINK = ""   -- ใส่ลิงก์ Discord ตรงนี้ (เว้นว่างไว้ ปุ่มจะแจ้งเตือนว่ายังไม่ได้ตั้งลิงก์)
local LOGO_URL = "https://raw.githubusercontent.com/dragon2012y-create/effective-potato/refs/heads/main/file_00000000a6049211a704ea35deee5948.png"
local LOGO_FILE = "DragonHub_logo.png"

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local TeleportService = game:GetService("TeleportService")
local LP = Players.LocalPlayer

-- เก็บกวาดรอบก่อน (รันซ้ำแล้วไม่ซ้อนกัน)
local genv = (getgenv and getgenv()) or _G
if genv.DragonHubUnload then pcall(genv.DragonHubUnload) end

local conns = {}
local function connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(conns, c)
    return c
end

----------------------------------------------------------------
-- โลโก้
----------------------------------------------------------------
local function getLogo()
    local ok, asset = pcall(function()
        if not (isfile and isfile(LOGO_FILE)) then
            writefile(LOGO_FILE, game:HttpGet(LOGO_URL))
        end
        return (getcustomasset or getsynasset)(LOGO_FILE)
    end)
    if ok and asset and asset ~= "" then return asset end
    return nil
end
local logo = getLogo()

----------------------------------------------------------------
-- ข้อความ 2 ภาษา
----------------------------------------------------------------
local lang = "th"
local L = {
    home      = { th = "หน้าหลัก", en = "Home" },
    player    = { th = "ผู้เล่น", en = "Player" },
    settings  = { th = "ตั้งค่า", en = "Settings" },
    member    = { th = "สมาชิก", en = "Member" },
    c_info    = { th = "ข้อมูล", en = "Info" },
    r_game    = { th = "เกม", en = "Game" },
    r_players = { th = "ผู้เล่นในเซิร์ฟเวอร์", en = "Players in server" },
    c_tools   = { th = "เครื่องมือ", en = "Tools" },
    b_rejoin  = { th = "เข้าเซิร์ฟเวอร์ใหม่", en = "Rejoin Server" },
    c_speed   = { th = "วิ่งเร็ว", en = "Speed" },
    t_speed   = { th = "เปิดวิ่งเร็ว", en = "Enable Speed" },
    d_speed   = { th = "วิ่งตามความเร็วที่ตั้งไว้ด้านล่าง", en = "Run at the speed set below" },
    t_speedv  = { th = "ความเร็ว", en = "Speed value" },
    d_speedv  = { th = "พิมพ์ตัวเลขได้ไม่จำกัด (ปกติ 16)", en = "Type any number, no limit (default 16)" },
    c_window  = { th = "หน้าต่าง", en = "Window" },
    t_scale   = { th = "ขนาด UI", en = "UI size" },
    d_scale   = { th = "พิมพ์ 0.5 ถึง 1.5", en = "Type 0.5 to 1.5" },
    b_unload  = { th = "ปิดสคริปต์ (ลบ UI)", en = "Unload script" },
    hide      = { th = "ซ่อน UI", en = "Hide GUI" },
    search    = { th = "ค้นหา...", en = "Search..." },
    nolink    = { th = "ยังไม่ได้ตั้งลิงก์ Discord", en = "Discord link is not set" },
    copied    = { th = "คัดลอกลิงก์ Discord แล้ว", en = "Discord link copied" },
}
local i18n = {}   -- {label, key}

local function setText(lb, key)
    local t = L[key]
    lb.Text = t and t[lang] or key
end

----------------------------------------------------------------
-- ตัวช่วยสร้าง UI
----------------------------------------------------------------
local C = {
    win    = Color3.fromRGB(14, 14, 17),
    side   = Color3.fromRGB(10, 10, 12),
    card   = Color3.fromRGB(20, 20, 24),
    stroke = Color3.fromRGB(42, 42, 48),
    text   = Color3.fromRGB(246, 246, 248),
    sub    = Color3.fromRGB(168, 168, 176),
    btn    = Color3.fromRGB(28, 28, 33),
    sel    = Color3.fromRGB(36, 36, 42),
    on     = Color3.fromRGB(238, 238, 242),
    off    = Color3.fromRGB(60, 60, 66),
}
local BOLD, MED = Enum.Font.GothamBold, Enum.Font.GothamMedium

local function new(class, props, kids)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else o[k] = v end
    end
    for _, c in ipairs(kids or {}) do c.Parent = o end
    if parent then o.Parent = parent end
    return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function stroke(col, th) return new("UIStroke", { Color = col, Thickness = th or 1 }) end

local function text(parent, key, o)
    o = o or {}
    local lb = new("TextLabel", {
        BackgroundTransparency = 1, Parent = parent, Text = "",
        Font = o.font or MED, TextSize = o.size or 18, TextColor3 = o.color or C.text,
        TextXAlignment = o.align or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Position = o.pos or UDim2.new(), Size = o.sz or UDim2.new(1, 0, 1, 0),
        AnchorPoint = o.anchor or Vector2.new(0, 0),
    })
    setText(lb, key)
    if L[key] then table.insert(i18n, { lb, key }) end
    return lb
end

local function tween(o, t, props)
    TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function getGuiParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and cg then
        local t = Instance.new("Folder")
        local ok3 = pcall(function() t.Parent = cg end)
        t:Destroy()
        if ok3 then return cg end
    end
    return LP:WaitForChild("PlayerGui")
end

----------------------------------------------------------------
-- หน้าต่างหลัก
----------------------------------------------------------------
local Gui = new("ScreenGui", {
    Name = "DragonHubUI", ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(Gui) end end)
Gui.Parent = getGuiParent()

local W, H = 700, 390
local Win = new("Frame", {
    Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(W, H), BackgroundColor3 = C.win, BorderSizePixel = 0, Parent = Gui,
}, { corner(22), stroke(C.stroke, 1.5) })

local scaleObj = new("UIScale", { Parent = Win })
local userScale = 1
local function fitScale()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local s = math.min((vp.X - 24) / W, (vp.Y - 24) / H, 1.2)
    scaleObj.Scale = math.max(0.45, s * userScale)
end
fitScale()
if workspace.CurrentCamera then
    connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fitScale)
end

-- ลากย้าย (และแตะ ถ้าระบุ onTap)
local function makeDraggable(handle, target, onTap)
    local dragging, moved, startPos, origin = false, false, nil, nil
    connect(handle.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, startPos, origin = true, false, i.Position, target.Position
            local ch
            ch = i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if ch then ch:Disconnect() end
                    if not moved and onTap then onTap() end
                end
            end)
        end
    end)
    connect(UIS.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startPos
            if d.Magnitude > 6 then moved = true end
            if moved then
                target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
            end
        end
    end)
end

----------------------------------------------------------------
-- เมนูข้าง
----------------------------------------------------------------
local SBW = 190
local Side = new("Frame", {
    Name = "Sidebar", Size = UDim2.fromOffset(SBW, H), BackgroundColor3 = C.side, BorderSizePixel = 0, Parent = Win,
}, { corner(22) })
new("Frame", {   -- ปิดมุมโค้งด้านขวาของแถบข้าง
    Size = UDim2.fromOffset(26, H), Position = UDim2.fromOffset(SBW - 26, 0),
    BackgroundColor3 = C.side, BorderSizePixel = 0, Parent = Side,
})
new("Frame", {   -- เส้นแบ่ง
    Size = UDim2.fromOffset(1, H), Position = UDim2.fromOffset(SBW, 0),
    BackgroundColor3 = C.stroke, BorderSizePixel = 0, Parent = Win,
})

local function logoBox(parent, size, pos, radius)
    local b = new("Frame", {
        Size = UDim2.fromOffset(size, size), Position = pos, BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0, Parent = parent,
    }, { corner(radius), stroke(C.stroke, 1.5) })
    if logo then
        new("ImageLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = logo,
            ScaleType = Enum.ScaleType.Fit, Parent = b,
        }, { corner(radius) })
    else
        new("TextLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "D", Font = BOLD,
            TextSize = size * 0.6, TextColor3 = Color3.fromRGB(235, 30, 30), Parent = b,
        })
    end
    return b
end

logoBox(Side, 56, UDim2.fromOffset(16, 16), 14)
local sideDrag = new("Frame", { Size = UDim2.fromOffset(SBW, 80), BackgroundTransparency = 1, Parent = Side })
makeDraggable(sideDrag, Win)
new("TextLabel", {
    Text = "DRAGON HUB", Font = BOLD, TextSize = 21, TextColor3 = C.text, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(82, 14), Size = UDim2.fromOffset(104, 28), Parent = Side,
})
local verPill = new("Frame", {
    Position = UDim2.fromOffset(82, 46), Size = UDim2.fromOffset(60, 22), BackgroundColor3 = C.sel, BorderSizePixel = 0, Parent = Side,
}, { corner(11) })
new("TextLabel", {
    Text = "v1.0.0", Font = BOLD, TextSize = 14, TextColor3 = C.text, BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1), Parent = verPill,
})

----------------------------------------------------------------
-- หน้า / การ์ด / แถว
----------------------------------------------------------------
local pages, navs, currentPage = {}, {}, nil
local searchQuery = ""

local ContentTop = 76
local Scrolls = new("Frame", {
    Position = UDim2.fromOffset(SBW + 14, ContentTop), Size = UDim2.fromOffset(W - SBW - 28, H - ContentTop - 60),
    BackgroundTransparency = 1, ClipsDescendants = true, Parent = Win,
})

local function makePage(key)
    local sc = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 4, ScrollBarImageColor3 = Color3.fromRGB(90, 90, 98),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, Parent = Scrolls,
    }, {
        new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }),
    })
    pages[key] = { scroll = sc, cards = {} }
    return pages[key]
end

local function hayOf(keys)
    local s = ""
    for _, k in ipairs(keys) do
        if k then
            if L[k] then s = s .. " " .. L[k].th .. " " .. L[k].en else s = s .. " " .. k end
        end
    end
    return string.lower(s)
end

local function applySearch()
    local pg = pages[currentPage]
    if not pg then return end
    local q = string.lower(searchQuery)
    for _, cd in ipairs(pg.cards) do
        local any = false
        for _, r in ipairs(cd.rows) do
            local vis = (q == "") or (string.find(r.hay(), q, 1, true) ~= nil)
            r.frame.Visible = vis
            any = any or vis
        end
        cd.frame.Visible = (q == "") or any or (string.find(string.lower(L[cd.key] and (L[cd.key].th .. L[cd.key].en) or cd.key), q, 1, true) ~= nil)
    end
end

local function newCard(page, titleKey)
    local cd = { rows = {}, key = titleKey }
    cd.frame = new("Frame", {
        BackgroundColor3 = C.card, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0), LayoutOrder = #page.cards + 1, Parent = page.scroll,
    }, { corner(16), stroke(C.stroke, 1), new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })

    local head = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 52), LayoutOrder = 1, Parent = cd.frame })
    text(head, titleKey, { font = BOLD, size = 22, pos = UDim2.fromOffset(18, 0), sz = UDim2.new(1, -72, 1, 0) })
    cd.body = new("Frame", {
        BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
        LayoutOrder = 2, Parent = cd.frame,
    }, {
        new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18), PaddingBottom = UDim.new(0, 12) }),
    })
    local collapse = new("TextButton", {
        Text = "—", Font = BOLD, TextSize = 22, TextColor3 = C.sub, BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(40, 40), Parent = head,
    })
    connect(collapse.Activated, function()
        cd.body.Visible = not cd.body.Visible
        collapse.Text = cd.body.Visible and "—" or "+"
    end)
    table.insert(page.cards, cd)
    return cd
end

local function rowBase(cd, titleKey, descKey, rightW)
    local h = descKey and 64 or 50
    local r = new("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h), LayoutOrder = #cd.rows + 1, Parent = cd.body,
    })
    local tw = -(rightW + 14)
    if descKey then
        text(r, titleKey, { font = BOLD, size = 19, pos = UDim2.fromOffset(0, 6), sz = UDim2.new(1, tw, 0, 26) })
        text(r, descKey, { size = 15, color = C.sub, pos = UDim2.fromOffset(0, 34), sz = UDim2.new(1, tw, 0, 22) })
    else
        text(r, titleKey, { font = BOLD, size = 19, pos = UDim2.new(0, 0, 0.5, -13), sz = UDim2.new(1, tw, 0, 26) })
    end
    table.insert(cd.rows, { frame = r, hay = function() return hayOf({ titleKey, descKey }) end })
    return r
end

local function addToggle(cd, titleKey, descKey, cb)
    local r = rowBase(cd, titleKey, descKey, 56)
    local track = new("TextButton", {
        Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(54, 30), BackgroundColor3 = C.off, BorderSizePixel = 0, Parent = r,
    }, { corner(15) })
    local knob = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(24, 24),
        BackgroundColor3 = Color3.fromRGB(215, 215, 220), BorderSizePixel = 0, Parent = track,
    }, { corner(12) })
    local state = false
    local function set(v, silent)
        state = v
        tween(track, 0.15, { BackgroundColor3 = v and C.on or C.off })
        tween(knob, 0.15, {
            Position = v and UDim2.new(1, -27, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
            BackgroundColor3 = v and Color3.fromRGB(12, 12, 14) or Color3.fromRGB(215, 215, 220),
        })
        if not silent then cb(v) end
    end
    connect(track.Activated, function() set(not state) end)
    return set
end

local function addInput(cd, titleKey, descKey, default, cb)
    local r = rowBase(cd, titleKey, descKey, 134)
    local box = new("TextBox", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(122, 38),
        BackgroundColor3 = C.btn, BorderSizePixel = 0, Font = BOLD, TextSize = 20, TextColor3 = C.text,
        Text = tostring(default), PlaceholderText = tostring(default), ClearTextOnFocus = false, Parent = r,
    }, { corner(10), stroke(C.stroke, 1) })
    connect(box.FocusLost, function()
        local v = cb(box.Text)
        box.Text = tostring(v)
    end)
    return box
end

local function addButton(cd, key, cb)
    local r = new("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 54), LayoutOrder = #cd.rows + 1, Parent = cd.body,
    })
    local b = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundColor3 = C.btn, BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 44), Parent = r,
    }, { corner(12), stroke(C.stroke, 1) })
    text(b, key, { font = BOLD, size = 19, align = Enum.TextXAlignment.Center })
    connect(b.MouseEnter, function() tween(b, 0.12, { BackgroundColor3 = C.sel }) end)
    connect(b.MouseLeave, function() tween(b, 0.12, { BackgroundColor3 = C.btn }) end)
    connect(b.Activated, cb)
    table.insert(cd.rows, { frame = r, hay = function() return hayOf({ key }) end })
end

local function addInfo(cd, titleKey, value)
    local r = rowBase(cd, titleKey, nil, 200)
    local v = new("TextLabel", {
        BackgroundTransparency = 1, Text = value, Font = MED, TextSize = 18, TextColor3 = C.sub,
        TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(200, 26), Parent = r,
    })
    return v
end

----------------------------------------------------------------
-- หัวหน้าต่าง
----------------------------------------------------------------
local headDrag = new("Frame", { Size = UDim2.fromOffset(W - SBW, 70), Position = UDim2.fromOffset(SBW, 0), BackgroundTransparency = 1, Parent = Win })
makeDraggable(headDrag, Win)
local headIcon = new("TextLabel", {
    BackgroundTransparency = 1, Text = "", Font = MED, TextSize = 30, TextColor3 = C.text,
    Position = UDim2.fromOffset(SBW + 18, 14), Size = UDim2.fromOffset(44, 44), Parent = Win,
})
local headTitle = new("TextLabel", {
    BackgroundTransparency = 1, Text = "", Font = BOLD, TextSize = 30, TextColor3 = C.text,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    Position = UDim2.fromOffset(SBW + 66, 12), Size = UDim2.fromOffset(W - SBW - 66 - 270, 48), Parent = Win,
})

local function headBtn(x, w)
    return new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundColor3 = C.btn, BorderSizePixel = 0,
        Position = UDim2.fromOffset(x, 16), Size = UDim2.fromOffset(w, 40), Parent = Win,
    }, { corner(12), stroke(C.stroke, 1) })
end

local closeBtn = headBtn(W - 54, 40)
for _, rot in ipairs({ 45, -45 }) do
    new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(18, 2.5),
        Rotation = rot, BackgroundColor3 = C.text, BorderSizePixel = 0, Parent = closeBtn,
    })
end
local minBtn = headBtn(W - 100, 40)
new("TextLabel", { Text = "↙", Font = BOLD, TextSize = 22, TextColor3 = C.text, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = minBtn })
local searchBtn = headBtn(W - 146, 40)
new("TextLabel", { Text = "🔍", Font = MED, TextSize = 20, TextColor3 = C.text, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = searchBtn })
local discordBtn = headBtn(W - 146 - 8 - 112, 112)
new("TextLabel", { Text = "💬", Font = MED, TextSize = 20, BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.fromOffset(28, 40), Parent = discordBtn })
new("TextLabel", {
    Text = "Discord", Font = BOLD, TextSize = 18, TextColor3 = C.text, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(42, 0), Size = UDim2.fromOffset(66, 40), Parent = discordBtn,
})

local searchBox = new("TextBox", {
    Visible = false, BackgroundColor3 = C.btn, BorderSizePixel = 0, Font = MED, TextSize = 19, TextColor3 = C.text,
    PlaceholderColor3 = C.sub, PlaceholderText = "", Text = "", ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(SBW + 16, 16),
    Size = UDim2.fromOffset(W - SBW - 16 - 270, 40), Parent = Win,
}, { corner(12), stroke(C.stroke, 1), new("UIPadding", { PaddingLeft = UDim.new(0, 12) }) })
table.insert(i18n, { searchBox, "search", true })

connect(searchBtn.Activated, function()
    local show = not searchBox.Visible
    searchBox.Visible = show
    headTitle.Visible = not show
    headIcon.Visible = not show
    if show then
        searchBox:CaptureFocus()
    else
        searchBox.Text = ""
    end
end)
connect(searchBox:GetPropertyChangedSignal("Text"), function()
    searchQuery = searchBox.Text
    applySearch()
end)

----------------------------------------------------------------
-- ส่วนล่าง: ชื่อ + ปุ่มซ่อน + ภาษา
----------------------------------------------------------------
new("TextLabel", {
    Text = "DRAGON HUB  v1.0.0", Font = MED, TextSize = 15, TextColor3 = C.sub, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(SBW + 18, H - 46), Size = UDim2.fromOffset(200, 34), Parent = Win,
})
local function footBtn(x, w)
    return new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundColor3 = C.btn, BorderSizePixel = 0,
        Position = UDim2.fromOffset(x, H - 48), Size = UDim2.fromOffset(w, 38), Parent = Win,
    }, { corner(12), stroke(C.stroke, 1) })
end
local enBtn = footBtn(W - 14 - 50, 50)
local thBtn = footBtn(W - 14 - 50 - 6 - 50, 50)
local hideBtn = footBtn(W - 14 - 50 - 6 - 50 - 8 - 122, 122)
new("TextLabel", { Text = "↙", Font = BOLD, TextSize = 20, TextColor3 = C.text, BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.fromOffset(24, 38), Parent = hideBtn })
text(hideBtn, "hide", { font = BOLD, size = 17, pos = UDim2.fromOffset(38, 0), sz = UDim2.new(1, -42, 1, 0) })
new("TextLabel", { Text = "TH", Font = BOLD, TextSize = 18, TextColor3 = C.text, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = thBtn })
new("TextLabel", { Text = "EN", Font = BOLD, TextSize = 18, TextColor3 = C.text, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = enBtn })

----------------------------------------------------------------
-- แจ้งเตือนสั้นๆ
----------------------------------------------------------------
local toastLb = new("TextLabel", {
    Visible = false, BackgroundColor3 = C.sel, BorderSizePixel = 0, Font = BOLD, TextSize = 18, TextColor3 = C.text,
    AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, SBW / 2, 1, -62), Size = UDim2.fromOffset(300, 40),
    ZIndex = 20, Parent = Win,
}, { corner(12), stroke(C.stroke, 1) })
local toastId = 0
local function toast(key)
    toastId += 1
    local my = toastId
    setText(toastLb, key)
    toastLb.Visible = true
    task.delay(2.2, function()
        if my == toastId then toastLb.Visible = false end
    end)
end

----------------------------------------------------------------
-- เมนูข้าง: รายการเมนู + การ์ดผู้ใช้
----------------------------------------------------------------
local pageMeta = { home = "🏠", player = "🏃", settings = "⚙️" }

local function showPage(key)
    currentPage = key
    for k, pg in pairs(pages) do pg.scroll.Visible = (k == key) end
    for k, n in pairs(navs) do
        tween(n.btn, 0.12, { BackgroundTransparency = (k == key) and 0 or 1 })
        n.bar.Visible = (k == key)
    end
    headIcon.Text = pageMeta[key]
    setText(headTitle, key)
    applySearch()
end

local function navItem(key, y)
    local b = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundColor3 = C.sel, BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(12, y), Size = UDim2.fromOffset(SBW - 24, 46), Parent = Side,
    }, { corner(12) })
    local bar = new("Frame", {
        Visible = false, BackgroundColor3 = C.text, BorderSizePixel = 0,
        Position = UDim2.new(0, -10, 0.5, -12), Size = UDim2.fromOffset(3, 24), Parent = b,
    }, { corner(2) })
    new("TextLabel", {
        Text = pageMeta[key], Font = MED, TextSize = 24, TextColor3 = C.text, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 0), Size = UDim2.fromOffset(34, 46), Parent = b,
    })
    text(b, key, { font = BOLD, size = 19, pos = UDim2.fromOffset(52, 0), sz = UDim2.new(1, -58, 1, 0) })
    connect(b.Activated, function() showPage(key) end)
    navs[key] = { btn = b, bar = bar }
end

navItem("home", 96)
navItem("player", 150)

-- การ์ดผู้ใช้
local userCard = new("Frame", {
    Position = UDim2.fromOffset(12, H - 138), Size = UDim2.fromOffset(SBW - 24, 66),
    BackgroundColor3 = C.card, BorderSizePixel = 0, Parent = Side,
}, { corner(14), stroke(C.stroke, 1) })
local avatar = new("ImageLabel", {
    Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(46, 46), BackgroundColor3 = C.btn,
    BorderSizePixel = 0, Image = "", Parent = userCard,
}, { corner(23) })
task.spawn(function()
    local ok, img = pcall(function()
        return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if ok and img then avatar.Image = img end
end)
local pill = new("Frame", {
    Position = UDim2.fromOffset(64, 8), Size = UDim2.fromOffset(82, 24), BackgroundColor3 = C.sel, BorderSizePixel = 0, Parent = userCard,
}, { corner(12), stroke(C.stroke, 1) })
text(pill, "member", { font = BOLD, size = 15, align = Enum.TextXAlignment.Center })
new("TextLabel", {
    Text = LP.DisplayName, Font = MED, TextSize = 16, TextColor3 = C.sub, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    Position = UDim2.fromOffset(64, 36), Size = UDim2.fromOffset(SBW - 24 - 72, 22), Parent = userCard,
})
new("Frame", { Position = UDim2.fromOffset(16, H - 64), Size = UDim2.fromOffset(SBW - 32, 1), BackgroundColor3 = C.stroke, BorderSizePixel = 0, Parent = Side })
navItem("settings", H - 56)

----------------------------------------------------------------
-- หน้า: หน้าหลัก
----------------------------------------------------------------
local home = makePage("home")
local cInfo = newCard(home, "c_info")
local gameLb = addInfo(cInfo, "r_game", game.Name)
local playersLb = addInfo(cInfo, "r_players", tostring(#Players:GetPlayers()))
task.spawn(function()
    local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
    if ok and info and info.Name then gameLb.Text = info.Name end
end)
local function refreshCount() playersLb.Text = tostring(#Players:GetPlayers()) end
connect(Players.PlayerAdded, refreshCount)
connect(Players.PlayerRemoving, function() task.defer(refreshCount) end)

local cTools = newCard(home, "c_tools")
addButton(cTools, "b_rejoin", function()
    pcall(function()
        if #Players:GetPlayers() <= 1 then
            LP:Kick("\nRejoining...")
            task.wait()
            TeleportService:Teleport(game.PlaceId, LP)
        else
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
        end
    end)
end)

----------------------------------------------------------------
-- หน้า: ผู้เล่น (วิ่งเร็ว)
----------------------------------------------------------------
local player = makePage("player")
local speedEnabled, speedValue, DEFAULT_SPEED = false, 50, 16
local originalSpeed = setmetatable({}, { __mode = "k" })

local function getHumanoid()
    local ch = LP.Character
    return ch and ch:FindFirstChildOfClass("Humanoid")
end
local function restoreSpeed()
    local hum = getHumanoid()
    if hum then hum.WalkSpeed = originalSpeed[hum] or DEFAULT_SPEED end
end
-- เกมมักรีเซ็ตความเร็ว จึงตั้งซ้ำทุกเฟรมขณะเปิดอยู่ (เกิดใหม่ก็ยังทำงาน)
connect(RunService.Heartbeat, function()
    if not speedEnabled then return end
    local hum = getHumanoid()
    if not hum then return end
    if originalSpeed[hum] == nil then originalSpeed[hum] = hum.WalkSpeed end
    if hum.WalkSpeed ~= speedValue then hum.WalkSpeed = speedValue end
end)

local cSpeed = newCard(player, "c_speed")
addToggle(cSpeed, "t_speed", "d_speed", function(v)
    speedEnabled = v
    if not v then restoreSpeed() end
end)
addInput(cSpeed, "t_speedv", "d_speedv", speedValue, function(txt)
    local n = tonumber(txt)
    -- รับทุกค่าไม่จำกัดเพดาน แต่ไม่รับค่าที่ไม่ใช่ตัวเลข / ติดลบ / อินฟินิตี้
    if n and n == n and n >= 0 and n ~= math.huge then speedValue = n end
    return speedValue
end)

----------------------------------------------------------------
-- หน้า: ตั้งค่า
----------------------------------------------------------------
local settings = makePage("settings")
local cWin = newCard(settings, "c_window")
addInput(cWin, "t_scale", "d_scale", 1, function(txt)
    local n = tonumber(txt)
    if n and n == n then
        userScale = math.clamp(n, 0.5, 1.5)
        fitScale()
    end
    return userScale
end)

local function unload()
    speedEnabled = false
    pcall(restoreSpeed)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() Gui:Destroy() end)
    genv.DragonHubUnload = nil
end
genv.DragonHubUnload = unload
addButton(cWin, "b_unload", unload)

----------------------------------------------------------------
-- ปุ่มโลโก้ลอย (ตอนซ่อน UI) แตะเพื่อเปิด ลากย้ายได้
----------------------------------------------------------------
local Float = new("Frame", {
    Visible = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 24),
    Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1, Parent = Gui,
})
logoBox(Float, 64, UDim2.new(), 16)
local floatHit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = Float })

local function setShown(v)
    Win.Visible = v
    Float.Visible = not v
end
makeDraggable(floatHit, Float, function() setShown(true) end)
connect(hideBtn.Activated, function() setShown(false) end)
connect(minBtn.Activated, function() setShown(false) end)
connect(closeBtn.Activated, unload)
connect(discordBtn.Activated, function()
    if DISCORD_LINK ~= "" and setclipboard then
        pcall(setclipboard, DISCORD_LINK)
        toast("copied")
    else
        toast("nolink")
    end
end)

----------------------------------------------------------------
-- สลับภาษา
----------------------------------------------------------------
local function setLang(l)
    lang = l
    for _, p in ipairs(i18n) do
        local obj, key, isPlaceholder = p[1], p[2], p[3]
        if isPlaceholder then obj.PlaceholderText = L[key][lang] else setText(obj, key) end
    end
    local on, off = Color3.fromRGB(255, 255, 255), C.stroke
    thBtn.UIStroke.Color = (l == "th") and on or off
    thBtn.UIStroke.Thickness = (l == "th") and 2 or 1
    enBtn.UIStroke.Color = (l == "en") and on or off
    enBtn.UIStroke.Thickness = (l == "en") and 2 or 1
    if currentPage then setText(headTitle, currentPage) end
end
connect(thBtn.Activated, function() setLang("th") end)
connect(enBtn.Activated, function() setLang("en") end)

setLang("th")
showPage("home")
