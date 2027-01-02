-- Plugins are cloned into ~/.config/rex/plugins, outside this repo.
local ok, err = pcall(function()
  require("plugins.rex-fzf-url").setup({ key = "cmd+u" })
end)
if not ok then
  rex.log("warn", "rex-fzf-url not loaded: " .. tostring(err))
end

-- Ctrl-h/j/k/l across Neovim splits and Rex panes. lazy.nvim installs it, so
-- open nvim once before this can load.
local data = os.getenv("XDG_DATA_HOME") or (os.getenv("HOME") .. "/.local/share")
ok, err = pcall(function()
  dofile(data .. "/nvim/lazy/rex-navigator.nvim/rex/navigator.lua").setup()
end)
if not ok then
  rex.log("warn", "rex-navigator not loaded: " .. tostring(err))
end

-- ⌘J: the ticket menu.
ok, err = pcall(require, "tickets")
if not ok then
  rex.log("warn", "tickets not loaded: " .. tostring(err))
end

-- ⌃⌥↑/↓ walk the tabs, in sidebar order.
rex.bind("ctrl+alt+up", "client.tab.previous")
rex.bind("ctrl+alt+down", "client.tab.next")

-- ⌘R: arrows resize the focused pane, ⇧ for bigger steps, = balances, Enter leaves.
rex.mode("resize", { exclusive = true })
rex.bind("cmd+r", "client.mode.enter", { name = "resize" })
for _, d in ipairs({ "left", "right", "up", "down" }) do
  rex.bind("resize/" .. d, "pane.resize", { direction = d })
  rex.bind("resize/shift+" .. d, "pane.resize", { direction = d, amount = 15 })
end
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")
