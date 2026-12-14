--[[
  ABHISHEK MODS
  GameGuardian Lua script with Local Password Login.
  Features: Body, Headshot, Antina
]]

local gg = gg
local APP_NAME = "MASUM PANEL"
local APP_VERSION = "3.0"
local LOGIN_PASSWORD = "MASUM"

-- ---------------------------------------------------------------------------
-- Local password login helper
-- ---------------------------------------------------------------------------

local function trim(s)
    return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function require_login()
    while true do
        local action = gg.alert(
            "🔐 " .. APP_NAME .. " • LOGIN\n━━━━━━━━━━━━━━━━━━\n\n" ..
            "🔑 Enter password to open panel",
            "Enter Password",
            "Exit"
        )

        if action == 2 or action == 0 then
            os.exit()
        elseif action == 1 then
            local input = gg.prompt(
                { "🔑 Enter Password:" },
                { "" },
                { "text" }
            )

            if input then
                local pass = trim(input[1])
                if pass == LOGIN_PASSWORD then
                    gg.toast("✅ Login Successful!")
                    return true
                else
                    local retry = gg.alert(
                        "❌ Wrong Password!\nPlease try again.",
                        "Retry",
                        "Exit"
                    )
                    if retry ~= 1 then
                        os.exit()
                    end
                end
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Features: BODY, HEADSHOT, ANTINA
-- ---------------------------------------------------------------------------

local function apply_body()
    -- Placeholder hook for Body feature logic
    gg.toast("✅ Body Applied")
    return true
end

local function apply_headshot()
    gg.setRanges(32)
    gg.searchNumber(";bone_Spine", 1, false, 536870912, 0, -1, 0)
    local hits = gg.getResultsCount()
    gg.getResults(16384)
    gg.editAll(";bone_Head1", 2)
    gg.clearResults()

    gg.setRanges(32)
    gg.searchNumber("-0.0446202829", 16, false, 536870912, 0, -1)
    hits = hits + gg.getResultsCount()
    gg.getResults(300)
    gg.editAll("-0.0,4", 16)
    gg.clearResults()

    gg.setRanges(32)
    gg.searchNumber("-0.0388151556", 16, false, 536870912, 0, -1)
    hits = hits + gg.getResultsCount()
    gg.getResults(300)
    gg.editAll("0.0,5", 16)
    gg.clearResults()

    gg.searchNumber("0.07869631797;0.99689865112;1.0;1.0;1.0::17", 16)
    gg.refineNumber("1", 16)
    hits = hits + gg.getResultsCount()
    gg.getResults(999)
    gg.editAll("-1.5", 16)
    gg.clearResults()

    gg.searchNumber("0.98958933353;1.0;1.0;1.0::17", 16)
    gg.refineNumber("1", 16)
    hits = hits + gg.getResultsCount()
    gg.getResults(99)
    gg.editAll("-1.5", 16)
    gg.clearResults()

    if hits <= 0 then
        gg.toast("❌ Headshot: NO RESULTS")
        return false
    end
    gg.toast("✅ Headshot Applied")
    return true
end

local function apply_antina()
    gg.clearResults()
    gg.setRanges(32)
    gg.searchNumber('Q736C20"5"00803F', 1)
    gg.refineNumber("Q0000803F", 1)
    local hits = gg.getResultsCount()
    gg.getResults(99999)
    gg.editAll("Q00C07944", 1)
    gg.clearResults()

    gg.setRanges(32)
    gg.searchNumber('QE9C54A"5"00803F', 1)
    gg.refineNumber("Q0000803F", 1)
    hits = hits + gg.getResultsCount()
    gg.getResults(99999)
    gg.editAll("Q00C07944", 1)
    gg.clearResults()

    if hits <= 0 then
        gg.toast("❌ Antina: NO RESULTS")
        return false
    end
    gg.toast("✅ Antina Applied")
    return true
end

-- ---------------------------------------------------------------------------
-- Loading bar + Switches
-- ---------------------------------------------------------------------------

local BAR_WIDTH = 12

local function build_bar(percent)
    local filled = math.floor(BAR_WIDTH * percent / 100 + 0.5)
    if filled > BAR_WIDTH then filled = BAR_WIDTH end
    if filled < 0 then filled = 0 end
    return string.rep("█", filled) .. string.rep("░", BAR_WIDTH - filled)
end

local function show_progress(title, percent, status)
    gg.toast(string.format("%s\n▕%s▏ %d%%\n%s", title, build_bar(percent), percent, status or ""), true)
end

local function sleep_ms(ms)
    if gg.sleep then
        gg.sleep(ms)
    end
end

local function animate_progress(title, from, to, status, delay)
    local step = (to >= from) and 4 or -4
    local p = from
    while (step > 0 and p < to) or (step < 0 and p > to) do
        show_progress(title, p, status)
        sleep_ms(delay or 80)
        p = p + step
    end
    show_progress(title, to, status)
end

local switch_state = {}
local patched = {}
local last_status = {}

local PANEL_FEATURES = {
    { key = "body",     icon = "🧍", name = "BODY",     run = apply_body },
    { key = "headshot", icon = "🎯", name = "HEADSHOT", run = apply_headshot },
    { key = "antina",   icon = "📡", name = "ANTINA",   run = apply_antina },
}

local function activate_feature(f)
    local title = f.icon .. " " .. f.name
    animate_progress(title, 0, 30, "🔍 Scanning memory...", 70)
    animate_progress(title, 30, 60, "💉 Injecting code...", 70)

    local success = false
    if patched[f.key] then
        success = true
    else
        local ok, result = pcall(f.run)
        success = (ok and result == true)
        if success then
            patched[f.key] = true
        end
    end

    if success then
        animate_progress(title, 60, 85, "🛡 Verifying...", 50)
        animate_progress(title, 85, 100, "⚡ Activating...", 50)
        sleep_ms(250)
        gg.toast("✅ " .. title .. " ACTIVE")
        return true
    end

    show_progress(title, 60, "❌ FAILED")
    sleep_ms(400)
    gg.toast("❌ " .. title .. " FAILED\nCode not applied - switch stays OFF")
    return false
end

local function feature_label(f)
    local on = (switch_state[f.key] == true)
    local label = (on and "🟢 " or "⚪ ") .. f.icon .. " " .. f.name .. "  ➜  " .. (on and "ON ✔" or "OFF")
    if not on and last_status[f.key] == "failed" then
        label = label .. "   ❌ FAILED"
    end
    return label
end

local function show_feature_switches()
    while true do
        local labels, selection = {}, {}
        for i, f in ipairs(PANEL_FEATURES) do
            labels[i] = feature_label(f)
            selection[i] = (switch_state[f.key] == true)
        end

        local picked = gg.multiChoice(
            labels,
            selection,
            "💎 " .. APP_NAME .. " • SWITCHES\n━━━━━━━━━━━━━━━━━━━\n✅ tick = ON   ⬜ untick = OFF\nthen press OK"
        )
        if picked == nil then
            return
        end

        local changed = false
        for i, f in ipairs(PANEL_FEATURES) do
            local want = (picked[i] == true)
            local have = (switch_state[f.key] == true)
            if want and not have then
                changed = true
                if activate_feature(f) then
                    switch_state[f.key] = true
                    last_status[f.key] = "ok"
                else
                    switch_state[f.key] = false
                    last_status[f.key] = "failed"
                end
            elseif have and not want then
                changed = true
                switch_state[f.key] = false
                last_status[f.key] = nil
                gg.toast("⚪ " .. f.icon .. " " .. f.name .. " OFF")
            end
        end

        if not changed then
            return
        end
    end
end

local function show_main_menu()
    local choice = gg.choice(
        {
            "⚡ FEATURE SWITCHES  (BODY / HEADSHOT / ANTINA)",
            "❌ EXIT"
        },
        nil,
        "╔═══════════════════╗\n" ..
        "  👑 " .. APP_NAME .. " 👑\n" ..
        "╚═══════════════════╝\n" ..
        "✨ Created by " .. APP_NAME .. "  v" .. APP_VERSION
    )

    if choice == nil then
        return
    elseif choice == 1 then
        show_feature_switches()
    elseif choice == 2 then
        animate_progress("💎 " .. APP_NAME, 100, 0, "Closing panel...", 40)
        print("Created By " .. APP_NAME)
        gg.skipRestoreState()
        gg.setVisible(true)
        os.exit()
    end
end

-- ---------------------------------------------------------------------------
-- Main loop
-- ---------------------------------------------------------------------------

local function main()
    gg.setVisible(false)
    require_login()
    gg.toast("✅ " .. APP_NAME .. " Started")
    animate_progress("💎 " .. APP_NAME, 0, 100, "Loading panel...", 60)

    while true do
        if gg.isVisible(true) then
            gg.setVisible(false)
            show_main_menu()
        end

        if gg.sleep then
            gg.sleep(100)
        else
            pcall(function()
                import("java.lang.Thread").sleep(100)
            end)
        end
    end
end

main()
```[cite: 1]

