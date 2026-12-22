-- SPDX-License-Identifier: GPL-3.0-or-later
-- dwm-style master/stack tiling for Tern.
-- Chords Tern's defaults already own (alt+enter, alt+k, alt+t, alt+m, alt+f,
-- alt+h) can't be bound by a plugin; they live in settings.json "keybinds".

local MFACT_STEP = 8 -- cells per Alt+H / Alt+L; calibrate to taste

local cache = {}  -- tab -> pane order (master first), to find a closed pane's tab
local manual = {} -- tabs opted out of automatic tiling (dwm "floating" layout)
local closing -- focused pane passed to Tern's native close command

local function leaves(node, result)
    if node.pane then
        table.insert(result, node.pane)
    else
        leaves(node[1], result)
        leaves(node[2], result)
    end
    return result
end

local function order_of(cx, tab)
    local layout = cx.session:layout(tab)
    return layout and leaves(layout.root, {})
end

local function active(cx)
    local pane = cx.session:focused()
    local tab = pane and cx.session:tab_of(pane)
    local order = tab and order_of(cx, tab)
    if order then return tab, order, pane end
end

local function promote(order, pane)
    local index = table.find(order, pane)
    if index then
        table.remove(order, index)
        table.insert(order, 1, pane)
    end
    return order
end

-- Second pane right of master, each later one beneath the previous: once every
-- other pane sits in master's subtree, the old tree collapses into it.
-- Programs keep running; even() splits the stack height equally.
local function tile(cx, tab, order)
    cache[tab] = order
    for i = 2, #order do
        if not cx.layout:move(order[i], order[i - 1], i == 2 and "right" or "down", {focus = false}) then
            cx:toast("error", "DWM stack move failed")
            return false
        end
    end
    cx.layout:even(tab)
    return true
end

tern.command({id = "tile", title = "DWM: Tile layout (master and stack)", run = function(cx)
    local tab, order, pane = active(cx)
    if not tab then return end
    manual[tab] = nil
    if tile(cx, tab, promote(order, pane)) then cx.layout:focus(pane) end
end})

tern.command({id = "float", title = "DWM: Stop automatic tiling in this tab", run = function(cx)
    local tab = active(cx)
    if tab then manual[tab] = true end
end})

-- The new pane becomes master through pane_created.
tern.command({id = "new_shell", title = "DWM: New terminal as master", keys = {"alt+shift+enter"}, run = function(cx)
    local _, _, pane = active(cx)
    if pane then cx.layout:split(pane, "right") end
end})

tern.command({id = "promote", title = "DWM: Swap focused block with master", run = function(cx)
    local tab, order, pane = active(cx)
    if not tab or #order < 2 then return end
    if pane == order[1] then pane = order[2] end
    if tile(cx, tab, promote(order, pane)) then cx.layout:focus(pane) end
end})

for _, step in {{"next", "alt+j", 1}, {"previous", nil, -1}} do
    tern.command({id = step[1], title = "DWM: Focus " .. step[1] .. " block", keys = step[2] and {step[2]}, run = function(cx)
        local tab, order, pane = active(cx)
        if not tab then return end
        local index = table.find(order, pane) or 1
        cx.layout:focus(order[(index - 1 + step[3]) % #order + 1])
    end})
end

for _, step in {{"shrink_master", nil, -1}, {"grow_master", "alt+l", 1}} do
    tern.command({id = step[1], title = "DWM: " .. (step[3] > 0 and "Grow" or "Shrink") .. " master", keys = step[2] and {step[2]}, run = function(cx)
        local tab, order = active(cx)
        if tab and #order > 1 then cx.layout:resize(order[1], "right", step[3] * MFACT_STEP) end
    end})
end

-- dwm "tag": send the focused block to tab n as its master; the view stays put.
for n = 1, 9 do
    tern.command({id = "send_to_" .. n, title = "DWM: Send block to tab " .. n, keys = {"alt+shift+digit_" .. n}, run = function(cx)
        local from, _, pane = active(cx)
        if not from then return end
        local to = cx.session:find_tab(tostring(n))
        if to == from then return end
        -- Past the last tab: a new final tab, since Tern has no fixed nine tags.
        local ok, err
        if to then
            ok, err = cx.layout:move_to_tab(pane, to, {focus = false})
        else
            ok, err = cx.layout:move_to_new_tab(pane, nil, {focus = false})
        end
        if not ok then return cx:toast("error", "DWM send failed", err) end
        if to and not manual[to] then tile(cx, to, promote(order_of(cx, to), pane)) end
        local rest = order_of(cx, from)
        if not rest then
            cache[from], manual[from] = nil, nil
            return
        end
        if not manual[from] then tile(cx, from, rest) end
        cx.layout:focus(rest[1])
    end})
end

tern.on("pane_created", function(ev, cx)
    local tab = cx.session:tab_of(ev.pane)
    if not tab or manual[tab] then return end
    local order = order_of(cx, tab)
    if order and table.find(order, ev.pane) then tile(cx, tab, promote(order, ev.pane)) end
end)

-- Snapshot the order before the built-in closes the focused pane, including
-- tabs that already existed when the plugin was loaded. Keep native confirmation.
tern.override("close_pane", function(cx)
    local tab, order, pane = active(cx)
    closing = nil
    if tab and not manual[tab] and table.find(order, pane) then
        cache[tab] = order
        closing = pane
    end
end)

tern.on("pane_closed", function(ev, cx)
    local was_closing = closing == ev.pane
    if was_closing then closing = nil end
    for tab, previous in cache do
        local index = table.find(previous, ev.pane)
        if index then
            local order = order_of(cx, tab)
            if not order then
                cache[tab], manual[tab] = nil, nil
            elseif manual[tab] then
                cache[tab] = order
            else
                local focused = cx.session:focused()
                if tile(cx, tab, order) and was_closing and focused and cx.session:tab_of(focused) == tab then
                    -- The next lower-ranked pane takes the closed pane's index.
                    -- At the end of the stack, fall back to its predecessor.
                    cx.layout:focus(order[math.min(index, #order)])
                end
            end
        end
    end
end)

tern.on("tab_closed", function(ev)
    cache[ev.tab], manual[ev.tab] = nil, nil
end)
