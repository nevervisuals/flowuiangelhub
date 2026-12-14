-- Built by Olivia — https://discord.gg/ojailbreaks
-- FlowUI Angel · Example2. Right Ctrl toggles the demo. All sample actions are local.
-- In Studio, place Source2 beside this script as a ModuleScript.
local url = "https://raw.githubusercontent.com/nevervisuals/flowuiangelhub/refs/heads/main/Source2.luau"
local function loadLibrary()
    local sibling = script and script.Parent and script.Parent:FindFirstChild("Source2")
    if sibling and sibling:IsA("ModuleScript") then return require(sibling) end
    local chunk, err = loadstring(game:HttpGet(url), "@FlowUI/Source2")
    return assert(chunk, err)()
end
local ui = loadLibrary()
assert(type(ui) == "table" and type(ui.CreateAngelWindow) == "function", "Expected FlowUI Angel Source2")
local player = game:GetService("Players").LocalPlayer
local function group(page, name, icon, right, collapsed)
    local add = right and page.AddRightGroupbox or page.AddLeftGroupbox
    return add(page, {Name = name, Icon = icon, Collapsed = collapsed})
end
local function report(key, value)
    print("[Example]", key, type(value) == "table" and table.concat(value, ", ") or value)
end
local function log(key)
    return function(value) report(key, value) end
end
local function button(box, name, callback, options)
    options = options or {}
    options.Name, options.Callback = name, callback
    return box:CreateButton(options)
end

-- Detached preview models. Replace Model and Id with your own records.
local function portrait(folder, name, color, index)
    local bot = Instance.new("Model")
    bot.Name, bot.Parent = name, folder
    local ink, hue = Color3.fromHex("101729"), Color3.fromHex(color)
    local shell = index % 2 == 0 and Color3.fromHex("E0E8F5") or hue:Lerp(ink, .46)
    local function part(id, x, y, z, width, height, depth, tint, tilt, bright)
        local p = Instance.new("Part")
        p.Name, p.Anchored, p.CanCollide, p.CastShadow = id, true, false, false
        p.Color, p.Size = tint, Vector3.new(width, height, depth)
        p.CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad(tilt or 0))
        p.Material = bright and Enum.Material.Neon or Enum.Material.SmoothPlastic
        p.Parent = bot
        return p
    end
    bot.PrimaryPart = part("Torso", 0, 0, 0, 1.58, 1.42, .94, ink)
    part("Chest", 0, .2, -.43, 1.54, .81, .29, shell)
    part("Core", 0, .18, -.65, .35, .35, .1, hue, 45, true)
    part("Head", 0, 1.54, 0, 1.86, 1.37, 1.19, shell)
    part("Visor", 0, 1.47, -.57, 1.79, .75, .28, ink)
    part("Brow", 0, 1.94, -.63, 1.91, .16, .25, hue)
    for _, side in ipairs({-1, 1}) do
        part("Eye", side*.43, 1.48, -.75, .42, .19, .08, hue:Lerp(Color3.new(1,1,1),.6), side*(index%3)*6, true)
        part("Ear", side, 1.49, 0, .25, .72, .72, hue)
        part("Arm", side*1.08, -.15, 0, .51, 1.35, .76, shell)
        part("Shoulder", side*1.08, .38, 0, .65, .62, 1.03, hue, -side*10)
        if index % 2 == 1 then part("Fin", side, 2, 0, .16, .93, .32, shell, -side*19) end
    end
    return bot
end

local worlds = {"Glass Harbor", "Orchid Summit"}
local function collection(window)
    local folder = Instance.new("Folder")
    folder.Name = "PreviewModels"
    window.Gui.Destroying:Once(function() folder:Destroy() end)
    local records, byId = {}, {}
    for i, spec in ipairs({
        {"Pico", "Common", "A7B9D2", 3500, 3}, {"Fern", "Uncommon", "4EE69B", 35000, 2},
        {"Ripple", "Rare", "52A4FF", 350000, 4}, {"Nova", "Epic", "B972FF", 2100000, 1},
        {"Sol", "Legendary", "FFCA53", 14000000, 2}, {"Ember", "Mythical", "FF6F99", 45500000, 1},
        {"Opal", "Secret", "F56FE8", 75000000000, 1}, {"Tide", "Rare", "5BD0F9", 112000000000, 0},
    }) do
        local n = i <= 4 and 1 or 2
        local row = {
            Id = "bot-" .. i, Name = spec[1], Tier = spec[2], MaxHealth = spec[4], Count = spec[5],
            Category = worlds[n], Map = worlds[n], World = worlds[n], SortWorld = n, Rank = i,
            Model = portrait(folder, spec[1], spec[3], i),
        }
        records[i], byId[row.Id] = row, row
    end
    return records, byId, folder
end

local function characters(window, tab, records, byId)
    local page = tab:CreateSubTab({Name = "Characters", Icon = "users"})
    local filters = group(page, "Collection", "layers")
    local paint = ui.CreatePreviewCarousel(page, window, false)
    local config = {DemoWorld = "All worlds", DemoHealth = 72, DemoCycle = false}
    local presets = ui.CreateUiPresets({Config = config})
    local selector, active, elapsed = nil, 1, 0
    local function repaint()
        if not selector or window._destroyed then return end
        local cards = {}
        for _, id in ipairs(selector:Get()) do
            if byId[id] then
                local item = table.clone(byId[id])
                item.Health = math.floor(item.MaxHealth * config.DemoHealth / 100)
                table.insert(cards, item)
            end
        end
        active = math.clamp(active, 1, math.max(#cards, 1))
        paint(cards, active)
    end
    local function filter()
        if not selector then return end
        local visible, selected = {}, {}
        for _, row in ipairs(records) do
            if config.DemoWorld == "All worlds" or config.DemoWorld == row.Map then table.insert(visible, row) end
        end
        for _, id in ipairs(selector:Get()) do
            if table.find(visible, byId[id]) then table.insert(selected, id) end
        end
        selector:Refresh(visible)
        selector:Set(#selected == 0 and visible[1] and {visible[1].Id} or selected)
    end
    presets.dropdown(filters, "DemoWorld", {Name = "World", Options = {"All worlds", table.unpack(worlds)}, Callback = filter})
    selector = filters:CreateEnemySelector({
        Name = "Characters", Enemies = records, Default = {"bot-3", "bot-4", "bot-1"}, Flag = "DemoSelection",
        WorldPages = true, ShowPriority = true, RememberPage = true, CompactRoster = true, EmptyLabel = "Choose characters",
        CurrentWorld = function() return config.DemoWorld == worlds[2] and worlds[2] or worlds[1] end,
        Callback = function() active, elapsed = 1, 0; repaint() end,
    })
    local box = group(page, "Preview controls", "sliders-horizontal")
    presets.slider(box, "DemoHealth", {Name = "Health", Min = 0, Max = 100, Suffix = "%", Callback = repaint})
    presets.toggle(box, "DemoCycle", {Name = "Cycle selected characters"})
    box:CreateButtonRow({Buttons = {
        {Name = "Select all", Callback = function()
            local ids = {}
            for _, row in ipairs(selector:GetEnemies()) do table.insert(ids, row.Id) end
            selector:Set(ids)
        end},
        {Name = "Clear", Callback = function() selector:Set({}) end},
    }})
    repaint()
    window:_listen("Render", function(dt)
        if window.CurrentTab ~= tab or not window.Open or not config.DemoCycle then return end
        elapsed += dt
        if elapsed >= 3 then
            active, elapsed = active % math.max(#selector:Get(), 1) + 1, 0
            repaint()
        end
    end)
end

local function quests(window, tab, records)
    local page = tab:CreateSubTab({Name = "Quests", Icon = "scroll-text"})
    local box = group(page, "Quest progress", "list-checks")
    local render, goals = ui.CreatePreviewCarousel(page, window, true), {}
    local function refresh()
        local current = 1
        for i, goal in ipairs(goals) do if goal.Done < goal.Total then current = i; break end end
        render(goals, current)
    end
    for i, done in ipairs({10, 4, 1}) do
        local row = table.clone(records[i+4])
        row.Done, row.Total, row.Health = done, 12, math.floor(row.MaxHealth * .8)
        goals[i] = row
        box:CreateSlider({Name = row.Name, Range = {0, row.Total}, CurrentValue = done, Flag = "DemoGoal" .. i,
            Callback = function(value) row.Done = value; refresh() end})
    end
    refresh()
end

local function priority(tab)
    local page = tab:CreateSubTab({Name = "Priority", Icon = "list-ordered"})
    local order, render
    local function refresh(items)
        if not render then return end
        local waiting = table.clone(items)
        local first = table.remove(waiting, 1)
        render(first, "Preview", waiting)
    end
    order, render = ui.CreatePriorityPanel(page, {
        Items = {"Explore", "Collect", "Research", "Build"}, Flag = "GalleryPriority", Callback = refresh,
        Icons = {Explore = "compass", Collect = "package", Research = "book-open", Build = "hammer"},
        Note = "Drag a row to change the active item and queue.",
    })
    refresh(order:Get())
end

local function items(window, tab, records, folder)
    local page = tab:CreateSubTab({Name = "Items", Icon = "backpack"})
    local world = group(page, "Star preview", "star")
    local banner = ui.CreateStarBanner(window, world:CreateLabel({Text = ""})._frame)
    local team = group(page, "Current team", "users", true)
    local label = team:CreateLabel({Text = ""})
    local roster, total = {}, 0
    for i = 1, 4 do
        local record = records[i]
        local view = Instance.new("ViewportFrame")
        view.Parent = folder
        ui._previewEnemy(view, record.Model)
        roster[i] = {name = record.Name, card = record.Id, view = view}
        total += record.MaxHealth
    end
    team:CreateStatus({Name = "Combined HP", Style = "Badge", Value = ui.FormatHealth(total)})
    local config: {[string]: any}, controls: {[string]: any} = {}, {}
    local presets = ui.CreateUiPresets({Config = config, Controls = controls})
    presets.dropdown(world, "DemoStarWorld", {Name = "World", Options = worlds, Stacked = false, AllowNone = false})
    presets.toggle(world, "DemoStarActive", {Name = "Preview active state"})
    local refresh = ui.CreateItemStyle({
        Window = window, ReadRoster = function() return roster end, Palette = {DemoStarWorld = {"Star preview", "FFC458"}},
    }, {DemoStarWorld = controls.DemoStarWorld}, label._frame)
    local function paint()
        banner({Id = table.find(worlds, config.DemoStarWorld), Name = config.DemoStarWorld}, true, config.DemoStarActive)
        refresh(config.DemoStarActive and "DemoStarWorld" or nil)
    end
    paint()
    window:_listen("Render", function()
        if window.Open and window.CurrentTab == tab then paint() end
    end)
end

local function controls(window)
    local tab = window:CreateTab({Name = "Controls", Icon = "sliders-horizontal"})
    local general = tab:CreateSubTab({Name = "General"})
    local preset = ui.CreateUiPresets({Config = {}, Changed = report})
    local tasks = {"Collect", "Upgrade", "Sell", "Claim Rewards"}
    local auto = group(general, "Automation", "repeat")
    preset.toggle(auto, "AutomationEnabled", {Name = "Enabled", Desc = "Preview a task configuration"})
    local function multi(name, options, selected)
        auto:CreateDropdown({Name = name, Flag = "Automation" .. name, Options = options,
            Multi = true, CurrentOption = selected, Callback = log(name)})
    end
    multi("Tasks", tasks, {"Collect"})
    multi("Zones", {"Spawn", "Forest", "Desert", "Volcano", "Tundra", "Ocean", "Sky Island"},
        {"Forest", "Desert", "Volcano", "Tundra", "Ocean"})
    preset.slider(auto, "AutomationInterval", {Name = "Interval", Min = 1, Max = 60, Default = 5, Suffix = "s"})
    local target = group(general, "Targeting", "crosshair", true)
    preset.dropdown(target, "TargetMode", {Name = "Mode", Options = {"Nearest", "Lowest Health", "Highest Value"}})
    preset.slider(target, "TargetRange", {Name = "Range", Max = 500, Increment = 10, Default = 150, Suffix = " studs"})
    preset.toggle(target, "IgnoreFriends", {Name = "Ignore Friends", Default = true})
    local extra = group(general, "Controls", "sliders-horizontal", true, true)
    extra:CreateStepper({Name = "Speed", Range = {1, 10}, CurrentValue = 5, Flag = "Speed", Callback = log("speed")})
    extra:CreateKeybind({Name = "Stop", CurrentKeybind = "X", Flag = "StopKey", Callback = log("stop")})

    local advanced = tab:CreateSubTab({Name = "Advanced"})
    local profile = group(advanced, "Profile", "user-cog")
    profile:CreateInput({Name = "Profile name", PlaceholderText = "Aurora", Flag = "DemoProfileName", Callback = log("profile")})
    profile:CreateColorPicker({Name = "Highlight Color", Color = Color3.fromRGB(128,160,246), Flag = "HighlightColor", Callback = log("color")})
    button(profile, "Apply", log("applied"), {Style = "Primary"})
    local order = group(advanced, "Priority", "list-ordered", true)
    order:CreateOrderList({Name = "Task Order", Items = tasks, Flag = "TaskOrder", Callback = log("order")})
    local steps = {}
    for i = 1, 12 do steps[i] = "Step " .. i end
    order:CreateOrderList({Name = "Steps", Items = steps, MaxRows = 5, Flag = "StepOrder"})
    local filters = advanced:AddLeftTabbox({Name = "Filters"})
    local include = filters:AddTab({Name = "Include", Icon = "plus"})
    local exclude = filters:AddTab({Name = "Exclude", Icon = "minus"})
    preset.toggle(include, "IncludeRare", {Name = "Rare Items", Default = true})
    preset.toggle(include, "IncludeEvent", {Name = "Event Items"})
    preset.toggle(exclude, "ExcludeCommon", {Name = "Common Items"})
    preset.slider(exclude, "ExcludeBelow", {Name = "Below Value", Max = 1000, Increment = 10, Default = 100})
end

local function statuses(window)
    local page = window:CreateTab({Name = "Status", Icon = "activity"})
    local session, cycles = group(page, "Session", "timer"), 0
    session:CreateStatuses({
        {Name = "Cycles", Pin = true, Update = function() cycles += 1; return cycles end},
        {Name = "Collected", Value = 0}, {Name = "Errors", Value = 0}, {Name = "Region", Value = "—"},
    }, {Style = "Plain"})
    group(page, "Progress", "trending-up", true):CreateStatuses({
        {Name = "Level", Value = 42, Style = "Stat"}, {Name = "Experience", Value = "6200/10000", Style = "Bar"},
        {Name = "Balance", Value = 125000, Style = "Row", Pin = true},
    })
    local states = {{"Running", "Success"}, {"Waiting", "Warning"}, {"Stopped", "Error"}}
    group(page, "Health", "heart-pulse"):CreateStatuses({
        {Name = "State", Style = "Dot", Update = function() return table.unpack(states[math.floor(os.clock()/3)%3+1]) end},
        {Name = "Service", Value = "Online", Style = "Badge", Tone = "Success"},
        {Name = "Load", Style = "Bar", Tone = "Warning", UpdateRate = .5, Update = function() return os.clock()*100%100, 100 end},
        {Name = "Ping", Style = "Row", Pin = true, Update = function()
            local ms = math.floor(player:GetNetworkPing()*1000)
            return ui.Colorize(ms .. " ms", ms < 90 and "Success" or ms < 180 and "Warning" or "Error")
        end},
        {Name = "Summary", Style = "Row", Value = "<Accent>3</Accent> active · <Muted>9 idle</Muted>"},
    })
    local jobs = group(page, "Jobs", "list-checks", true)
    local config: {[string]: any} = {}
    local preset = ui.CreateUiPresets({Config = config})
    preset.toggle(jobs, "LimitJobs", {Name = "Limit Jobs"})
    preset.slider(jobs, "MaxJobs", {Name = "Max Jobs", Min = 1, Max = 20, Default = 5, DependsOn = "LimitJobs"})
    jobs:CreateStatusList({Name = "Queue", MaxRows = 5, EmptyText = "Nothing queued", UpdateRate = .5, Update = function()
        local rows = {}
        for i = 1, config.LimitJobs and config.MaxJobs or 8 do
            local seconds = math.floor((os.clock()+i*3)%15)
            rows[i] = {Text = "Job " .. i, Value = seconds == 0 and "done" or seconds .. "s left",
                Tone = seconds == 0 and "Success" or nil}
        end
        return rows
    end})
end

local function elements(window)
    local page = window:CreateTab({Name = "Elements", Desc = "Full-width examples", Icon = "layout-grid"})
    local preset = ui.CreateUiPresets({Config = {}})
    page:CreateSection("Controls")
    button(page, "Button", log("button"), {Desc = "Hover for a hint", Icon = "mouse-pointer-click", Tooltip = "Any element accepts a tooltip."})
    preset.toggle(page, "ElementToggle", {Name = "Toggle", Tooltip = {Title = "Toggle", Text = "Saved with this profile.", Icon = "info"}})
    preset.slider(page, "ElementSlider", {Name = "Slider", Max = 100, Default = 50, Suffix = "%"})
    page:CreateProgress({Name = "Progress", CurrentValue = .65})
    page:CreateParagraph({Title = "Paragraph", Content = "Longer text wraps across as many lines as it needs."})
    page:CreateSection("Media and tables")
    page:CreateImage({Name = "Image", Image = "Deep Violet", Height = 140, Caption = "Images fade in once loaded"})
    local board = page:CreateTable({
        Name = "Leaderboard", Rank = true, SortBy = "Score", MaxRows = 6,
        Columns = {"Player", {Name = "Score", Align = "Right", Width = .2},
            {Name = "Balance", Align = "Right", Width = .25, Format = function(n) return "$" .. n end}},
        Rows = {{"Player One", 42, 12500}, {"Player Two", 57, 9800}, {player.DisplayName, 31, 15200, Highlight = true},
            {"Player Four", 12, 300}, {"Player Five", 5, 150}},
        Callback = function(row, index) report(row[1], index) end,
    })
    local nextUpdate = os.clock() + 3
    window:_listen("Render", function()
        if window.CurrentTab ~= page or not window.Open or os.clock() < nextUpdate then return end
        nextUpdate = os.clock() + 3
        local row = board.Rows[3]
        if row then board:UpdateRow(3, {row[1], row[2]+math.random(0,2), row[3]+math.random(0,400), Highlight = true}) end
    end)
    local activity = page:CreateLog({Name = "Activity", MaxEntries = 50, MaxRows = 5})
    local rules = page:CreateTable({
        Name = "Price Rules", Desc = "Edit a cell to update the log", Flag = "PriceRules",
        Columns = {
            {Name = "Item", Type = "Text", Placeholder = "Item name"},
            {Name = "Sell", Type = "Number", Min = 0, Integer = true, Align = "Right", Width = .22},
            {Name = "Buy", Type = "Toggle", Align = "Center", Width = .14},
            {Name = "Mode", Type = "Dropdown", Options = {"Market", "Auction", "Trade"}, Searchable = true, Width = .24},
        },
        Rows = {{Item = "Golden Egg", Sell = 500, Buy = false, Mode = "Market"}},
        OnChanged = function(rows) activity:Push(("%d price rule(s)"):format(#rows), "Muted") end,
    })
    activity:Push("Bought <Accent>Golden Egg</Accent> for 480", "Success")
    activity:Push("Listed Silver Egg for 1,200")
    activity:Push("Trade declined", "Warning")
    preset.dropdown(page, "PriceMode", {Name = "Price Mode", Options = {"Fixed", "Undercut"}, AllowNone = false})
    preset.slider(page, "UndercutPercent", {Name = "Undercut %", Min = 1, Max = 50, Default = 5, Suffix = "%",
        DependsOn = {Flag = "PriceMode", Value = "Undercut"}})
    preset.toggle(page, "AutoBid", {Name = "Auto Bid"})
    preset.slider(page, "MaxBid", {Name = "Max Bid", Min = 100, Max = 10000, Increment = 100, Default = 1000,
        DependsOn = "AutoBid", DependsMode = "Disable"})
    button(page, "Clear All Rules", function()
        rules:SetRows({})
        activity:Push("Cleared every price rule", "Warning")
    end, {Icon = "trash-2", Confirm = true})
    button(page, "Preview 1,000 Gold", function() activity:Push("Simulated a 1,000 gold purchase", "Accent") end,
        {Icon = "coins", HoldToConfirm = 1.5})
end

local function popups(window)
    local tab = window:CreateTab({Name = "Popups", Icon = "bell"})
    local notes = group(tab, "Notifications", "bell")
    for _, kind in ipairs({"Success", "Warning", "Error"}) do
        button(notes, kind, function()
            window:Notify({Title = kind, Content = "Sample " .. kind:lower() .. " notification.", Type = kind, Duration = 3})
        end)
    end
    local dialogs = group(tab, "Dialogs", "message-square", true)
    button(dialogs, "Confirm", function()
        window:Confirm({Title = "Reset preview?", Content = "This is a sample confirmation.",
            ConfirmText = "Reset", CancelText = "Cancel", Callback = log("confirmed")})
    end)
    button(dialogs, "Dialog", function()
        local choices = {}
        for i, name in ipairs({"Basic", "Balanced", "Full"}) do
            choices[i] = {Title = name, Variant = i == 3 and "Primary" or nil, Callback = log(name)}
        end
        window:Dialog({Title = "Choose a mode", Content = "Pick a display preset.", Buttons = choices})
    end)
end

-- AllowMultiple reuses this demo's registry key while keeping other windows intact.
return ui:CreateAngelWindow({
    Name = "FlowUI Example", Brand = "Angel Hub", LoadingSubtitle = "Component gallery",
    ToggleUIKeybind = "RightControl", AllowMultiple = true, Parent = player:WaitForChild("PlayerGui"),
    ConfigurationSaving = {Enabled = true, AutoSave = false, FolderName = "AngelHub/FlowUIExample/" .. player.UserId},
    Home = {Name = "Home", Stats = {"Players", "Friends", "Execs", "Session", "FPS", "Ping"},
        Discord = "https://discord.gg/WnXdbsrk4c", DiscordTitle = "Join the community"},
}, function(window)
    local tab = window:CreateTab({Name = "Gallery", Icon = "layout-grid"})
    local records, byId, folder = collection(window)
    characters(window, tab, records, byId)
    quests(window, tab, records)
    priority(tab)
    items(window, tab, records, folder)
    controls(window)
    statuses(window)
    elements(window)
    popups(window)
    window:CreateSettingsTab()
    window:SelectTab(tab)
end)
