--[[
  ABHISHEK MOD LUA
  Version: 3.0
  GameGuardian Lua script with Local Password Login
]]

local gg = gg
local APP_NAME = "ABHISHEK MOD"
local APP_VERSION = "3.0"
local SCRIPT_PASSWORD = "Rubelmia123" -- पासवर्ड (Abhishek)

-- ---------------------------------------------------------------------------
-- Local storage & Simple Login helpers
-- ---------------------------------------------------------------------------

local function trim(s)
    return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function get_storage_dir()
    if gg.getFile then
        local script_path = gg.getFile()
        if type(script_path) == "string" then
            local dir = script_path:match("^(.*[/\\])")
            if dir and dir ~= "" then
                return dir
            end
        end
    end
    if gg.EXT_FILES_DIR and gg.EXT_FILES_DIR ~= "" then
        return gg.EXT_FILES_DIR .. "/"
    end
    return "/sdcard/"
end

local PASS_FILE = get_storage_dir() .. ".abhishek_mod_pass"

local function read_text_file(path)
    local ok, f = pcall(io.open, path, "r")
    if not ok or not f then
        return nil
    end
    local data = f:read("*a")
    f:close()
    return trim(data)
end

local function write_text_file(path, content)
    local ok, f = pcall(io.open, path, "w")
    if not ok or not f then
        return false
    end
    f:write(tostring(content or ""))
    f:close()
    return true
end

local function remove_text_file(path)
    pcall(os.remove, path)
end

local function check_password(input_pass)
    return trim(input_pass):lower() == SCRIPT_PASSWORD:lower()
end

local function require_simple_login()
    local saved_pass = read_text_file(PASS_FILE)
    if saved_pass and check_password(saved_pass) then
        gg.toast("✅ Login OK • " .. APP_NAME)
        return true
    end

    while true do
        local action = gg.alert(
            "💎 " .. APP_NAME .. " • LOGIN\n━━━━━━━━━━━━━━━━━━\n\n" ..
            "🔑 Enter password to continue",
            "Enter Password",
            "Exit"
        )

        if action == 2 or action == 0 then
            os.exit()
        elseif action == 1 then
            local input = gg.prompt(
                {
                    "🔑 Enter Password:",
                    "Remember Password"
                },
                { "", true },
                { "text", "checkbox" }
            )

            if input then
                local pass = trim(input[1])
                local remember = input[2] == true

                if pass == "" then
                    gg.alert("Please enter a password.")
                elseif check_password(pass) then
                    if remember then
                        write_text_file(PASS_FILE, pass)
                    else
                        remove_text_file(PASS_FILE)
                    end
                    gg.alert(
                        "✅ Login Successful!\n━━━━━━━━━━━━━━━━━━\n\n" ..
                        "Welcome to " .. APP_NAME
                    )
                    return true
                else
                    local retry = gg.alert(
                        "❌ Wrong Password!",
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
-- GameGuardian helper compatibility wrappers
-- ---------------------------------------------------------------------------

local original_get_results = gg.getResults
local original_edit_all = gg.editAll
local original_add_list_items = gg.addListItems
local original_remove_list_items = gg.removeListItems
local original_set_values = gg.setValues

local last_get_results_args = nil

function gg.getResults(...)
    last_get_results_args = { ... }
    return original_get_results(...)
end

function gg.editAll(value, flags, ...)
    if tostring(value):match("[%a;]") then
        return original_edit_all(value, flags, ...)
    end

    local results = {}
    if last_get_results_args then
        results = original_get_results(table.unpack(last_get_results_args))
    end

    local freeze_items = {}
    for index, item in ipairs(results or {}) do
        local copy = {}
        for key, field in pairs(item) do
            copy[key] = field
        end
        copy.value = value
        copy.flags = flags
        copy.freeze = true
        freeze_items[index] = copy
    end

    if #freeze_items > 0 then
        original_add_list_items(freeze_items)
        original_remove_list_items(freeze_items)
    end
end

function gg.setValues(items, ...)
    local frozen = {}
    for index, item in ipairs(items or {}) do
        local copy = {}
        for key, value in pairs(item) do
            copy[key] = value
        end
        copy.freeze = true
        frozen[index] = copy
    end

    if #frozen > 0 then
        original_add_list_items(frozen)
        original_remove_list_items(frozen)
    end
end

function gg.addListItems(items, ...)
    local frozen = {}
    local normal = {}

    for index, item in ipairs(items or {}) do
        local copy = {}
        for key, value in pairs(item) do
            copy[key] = value
        end

        if item.freeze == true then
            local frozen_copy = {}
            for key, value in pairs(copy) do
                frozen_copy[key] = value
            end
            frozen_copy.freeze = true
            frozen[#frozen + 1] = frozen_copy
        end

        copy.freeze = true
        frozen[#frozen + 1] = copy
        normal[index] = {}
        for key, value in pairs(item) do
            normal[index][key] = value
        end
        normal[index].freeze = false
    end

    if #frozen > 0 then
        original_add_list_items(frozen)
    end
    if #normal > 0 then
        original_add_list_items(normal)
    end

    local restore = {}
    for _, item in ipairs(items or {}) do
        if item.freeze == true then
            local copy = {}
            for key, value in pairs(item) do
                copy[key] = value
            end
            copy.freeze = true
            restore[#restore + 1] = copy
        end
    end
    if #restore > 0 then
        original_add_list_items(restore)
    end
end

-- ---------------------------------------------------------------------------
-- Features: AIM AWM + SNIPER FAST SWITCH + INVISIBLE GLOO
-- ---------------------------------------------------------------------------

local function search_and_edit(region, search, vtype, refine, edit_value)
    gg.clearResults()
    gg.setRanges(region)
    gg.searchNumber(search, vtype)
    if gg.getResultsCount() == 0 then
        gg.clearResults()
        return false
    end
    if refine then
        gg.refineNumber(refine, vtype)
        if gg.getResultsCount() == 0 then
            gg.clearResults()
            return false
        end
    end
    gg.getResults(gg.getResultsCount())
    gg.editAll(edit_value, vtype)
    gg.clearResults()
    return true
end

local function apply_aim_awm()
    local ok = search_and_edit(
        32,
        "0.80000001192F;0.80000001192F;1;1;1;0::165",
        gg.TYPE_DWORD,
        "1",
        "0"
    )
    if ok then
        gg.toast("✅ Aim AWM ACTIVATED")
    else
        gg.toast("❌ Aim AWM: NO RESULTS")
    end
    return ok
end

local function apply_sniper_fast()
    gg.clearResults()
    gg.setRanges(gg.REGION_ANONYMOUS | gg.REGION_CODE_APP)
    gg.searchNumber("h 3F 00 00 80 3E", gg.TYPE_BYTE)
    if gg.getResultsCount() == 0 then
        gg.clearResults()
        gg.toast("❌ Sniper Fast: NO RESULTS")
        return false
    end
    gg.getResults(gg.getResultsCount())
    gg.editAll("h1E 00 00 80 1E", gg.TYPE_BYTE)
    gg.clearResults()
    gg.toast("✅ Sniper Fast Switch ACTIVATED")
    return true
end

local function apply_invisible_gloo()
    gg.setRanges(gg.REGION_ANONYMOUS)
    gg.searchNumber(
        "7209065;6357095;6619245;6357039;7536755;7536745;" ..
        "6357108;7602286;7602281;7143525;6881327;6619235;" ..
        "6357111;7077996;6422623;7209077;6619243;114:69",
        gg.TYPE_DWORD,
        false,
        gg.SIGN_EQUAL,
        0,
        -1,
        0
    )

    local results = gg.getResults(99999)
    if not results or #results == 0 then
        gg.clearResults()
        gg.toast("❌ Invisible Gloo: NO RESULTS")
        return false
    end
    gg.editAll(";effects/vfx_pet/vfx_petskill_robot", gg.TYPE_DWORD)
    gg.clearResults()
    gg.toast("✅ Invisible Gloo Applied")
    return true
end

-- ---------------------------------------------------------------------------
-- Features: HEADSHOT + ANTINA
-- ---------------------------------------------------------------------------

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
-- Features: CAMERA LEFT 50%, GLITCH FIRE, SPEED
-- ---------------------------------------------------------------------------

local cameraLeft50Enabled = false
local glitchFireEnabled = false

local savedCamera = nil
local savedGlitch = nil

local function write_values(items)
    local ok, err = pcall(original_set_values, items)
    if not ok then
        gg.alert("Write error:\n" .. tostring(err))
        return false
    end
    return true
end

local function scan_bases(pattern, size)
    gg.clearResults()
    gg.setRanges(gg.REGION_ANONYMOUS)
    local ok = pcall(gg.searchNumber, pattern, gg.TYPE_BYTE)
    if not ok then
        gg.clearResults()
        return nil
    end
    local results = gg.getResults(99999)
    gg.clearResults()
    if not results or #results < size then
        return nil
    end
    local bases = {}
    for i = 0, math.floor(#results / size) - 1 do
        bases[#bases + 1] = results[i * size + 1].address
    end
    if #bases == 0 then
        return nil
    end
    return bases
end

local function camera_scan()
    local bases = scan_bases(
        "h 00 00 80 3F 00 00 00 00 00 00 00 00 00 00 80 BF 00 00 00 00 00 00 80 BF " ..
        "00 00 00 00 00 00 00 00 00 00 80 3F 00 00 00 00 00 00 00 00 00 00 00 00 " ..
        "00 00 00 00 00 00 80 3F 00 00 00 00 00 00 00 00 00 00 80 BF 00 00 80 7F " ..
        "00 00 80 7F 00 00 80 7F 00 00 80 FF",
        80
    )
    if not bases then
        return false
    end
    savedCamera = {}
    for _, base in ipairs(bases) do
        savedCamera[#savedCamera + 1] = { address = base + 2 }
        savedCamera[#savedCamera + 1] = { address = base + 3 }
    end
    return true
end

local function set_camera_left_50(on)
    if not savedCamera then
        gg.toast("Scanning Camera Left...")
        if not camera_scan() then
            gg.toast("❌ Camera Left: SCAN FAILED (open in-game first)")
            return
        end
    end
    local values = {}
    for i, v in ipairs(savedCamera) do
        local first = ((i - 1) % 2 == 0)
        local val
        if on then
            val = first and 239 or 63
        else
            val = first and 128 or 63
        end
        values[#values + 1] = { address = v.address, flags = gg.TYPE_BYTE, value = val }
    end
    if write_values(values) then
        cameraLeft50Enabled = on
        gg.toast(on and "✅ CAMERA LEFT 50% ON" or "❌ CAMERA LEFT 50% OFF")
    end
end

local function glitch_scan()
    local bases = scan_bases(
        "h 90 C1 00 00 70 41 01 00 00 00 00 00 C0 3F 00 00 00 3F 00 00 80 3F",
        22
    )
    if not bases then
        return false
    end
    savedGlitch = {}
    for _, base in ipairs(bases) do
        savedGlitch[#savedGlitch + 1] = base + 13
    end
    return true
end

local function set_glitch_fire(on)
    if not savedGlitch then
        gg.toast("Scanning Glitch Fire...")
        if not glitch_scan() then
            gg.toast("❌ Glitch Fire: SCAN FAILED (open in-game first)")
            return
        end
    end
    local values = {}
    for _, address in ipairs(savedGlitch) do
        values[#values + 1] = {
            address = address,
            flags = gg.TYPE_BYTE,
            value = on and 0 or 63
        }
    end
    if write_values(values) then
        glitchFireEnabled = on
        gg.toast(on and "✅ GLITCH FIRE ON" or "❌ GLITCH FIRE OFF")
    end
end

local speedEnabled = false
local speedOrig = nil
local speedNew = nil

local SPEED_STEPS = {
    { search = "0.8", new = 5000 },
    { search = "1.1", new = 5.555 },
    { search = "1e7", new = 0.0001 },
}

local function speed_scan()
    gg.setRanges(gg.REGION_CODE_APP)
    local orig, new = {}, {}
    for _, step in ipairs(SPEED_STEPS) do
        gg.clearResults()
        pcall(gg.searchNumber, step.search, gg.TYPE_FLOAT)
        if gg.getResultsCount() > 0 then
            local res = gg.getResults(1000)
            for _, r in ipairs(res or {}) do
                orig[#orig + 1] = { address = r.address, flags = gg.TYPE_FLOAT, value = r.value }
                new[#new + 1] = { address = r.address, flags = gg.TYPE_FLOAT, value = step.new }
            end
        end
        gg.clearResults()
    end
    if #orig == 0 then
        return false
    end
    speedOrig, speedNew = orig, new
    return true
end

local function toggle_speed()
    if not speedEnabled then
        if not speedOrig then
            gg.toast("🚀 SPEED • SCANNING...")
            if not speed_scan() then
                gg.toast("❌ SPEED: NOT FOUND (open in-game first)")
                return
            end
        end
        if write_values(speedNew) then
            speedEnabled = true
            gg.toast("✅ SPEED ON")
        end
    else
        if write_values(speedOrig) then
            speedEnabled = false
            gg.toast("❌ SPEED OFF")
        end
    end
end

-- ---------------------------------------------------------------------------
-- Loading bar + ON/OFF switches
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

local PREMIUM_FEATURES = {
    { key = "headshot", icon = "🎯", name = "HEADSHOT",           kind = "once", run = apply_headshot },
    { key = "antina",   icon = "📡", name = "ANTINA",             kind = "once", run = apply_antina },
    { key = "aimawm",   icon = "🔭", name = "AIM AWM",            kind = "once", run = apply_aim_awm },
    { key = "sniper",   icon = "⚡", name = "SNIPER FAST SWITCH", kind = "once", run = apply_sniper_fast },
    { key = "gloo",     icon = "👻", name = "INVISIBLE GLOO",     kind = "once", run = apply_invisible_gloo },
    { key = "camera",   icon = "📷", name = "CAMERA LEFT 50%",    kind = "state",
      apply = function(on) set_camera_left_50(on) end,
      get = function() return cameraLeft50Enabled end },
    { key = "glitch",   icon = "🔥", name = "GLITCH FIRE",        kind = "state",
      apply = function(on) set_glitch_fire(on) end,
      get = function() return glitchFireEnabled end },
    { key = "speed",    icon = "🚀", name = "SPEED",              kind = "state",
      apply = function(on)
          if on ~= speedEnabled then toggle_speed() end
      end,
      get = function() return speedEnabled end },
}

local function is_on(f)
    if f.get then
        return f.get() == true
    end
    return switch_state[f.key] == true
end

local function activate_feature(f)
    local title = f.icon .. " " .. f.name
    animate_progress(title, 0, 30, "🔍 Scanning memory...", 70)
    animate_progress(title, 30, 60, "💉 Injecting code...", 70)

    local success = false
    if f.kind == "once" then
        if patched[f.key] then
            success = true
        else
            local ok, result = pcall(f.run)
            success = (ok and result == true)
            if success then
                patched[f.key] = true
            end
        end
    else
        pcall(f.apply, true)
        success = (f.get() == true)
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

local function deactivate_feature(f)
    local title = f.icon .. " " .. f.name
    if f.kind == "state" then
        animate_progress(title, 100, 40, "Restoring...", 50)
        pcall(f.apply, false)
        if f.get() == false then
            animate_progress(title, 40, 0, "Restoring...", 50)
            gg.toast("⚪ " .. title .. " OFF")
            return true
        end
        gg.toast("❌ " .. title .. " could not be turned OFF")
        return false
    end
    gg.toast("⚪ " .. title .. " OFF\n(patch stays until game restart)")
    return true
end

local function feature_label(f)
    local on = is_on(f)
    local label = (on and "🟢 " or "⚪ ") .. f.icon .. " " .. f.name .. "  ➜  " .. (on and "ON ✔" or "OFF")
    if not on and last_status[f.key] == "failed" then
        label = label .. "   ❌ FAILED"
    end
    return label
end

local function show_feature_switches()
    while true do
        local labels, selection = {}, {}
        for i, f in ipairs(PREMIUM_FEATURES) do
            labels[i] = feature_label(f)
            selection[i] = is_on(f)
        end

        local picked = gg.multiChoice(
            labels,
            selection,
            "💎 " .. APP_NAME .. " • MENU\n━━━━━━━━━━━━━━━━━━━\n✅ tick = ON   ⬜ untick = OFF\nthen press OK"
        )
        if picked == nil then
            return
        end

        for i, f in ipairs(PREMIUM_FEATURES) do
            local want_on = picked[i] == true
            local currently_on = is_on(f)

            if want_on and not currently_on then
                if activate_feature(f) then
                    switch_state[f.key] = true
                    last_status[f.key] = "ok"
                else
                    switch_state[f.key] = false
                    last_status[f.key] = "failed"
                end
            elseif not want_on and currently_on then
                if deactivate_feature(f) then
                    switch_state[f.key] = false
                end
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Main Entry Point
-- ---------------------------------------------------------------------------

require_simple_login()

while true do
    if gg.isVisible(true) then
        gg.setVisible(false)
        local menu = gg.choice(
            {
                "🎮 Open Features Menu",
                "🚪 Exit"
            },
            nil,
            "💎 " .. APP_NAME .. " v" .. APP_VERSION
        )
        if menu == 1 then
            show_feature_switches()
        elseif menu == 2 then
            gg.toast("👋 Exiting " .. APP_NAME)
            os.exit()
        end
    end
    gg.sleep(100)
end