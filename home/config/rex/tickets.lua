-- ⌘J: my tickets, and what to do with one. home/bin/ticket does the work.
local function sh(script, ...)
  local r, err = rex.exec({ "/bin/zsh", "-c", script, "ticket", ... }, { timeout = 90 })
  if r == nil then error(err, 0) end
  if not r.ok then error(r.stderr ~= "" and r.stderr or r.stdout, 0) end
  return r.stdout
end

local work = 'source ~/.config/shell/functions.zsh; work "$@"'

local function pr_text(pr)
  if type(pr) ~= "table" then return nil end
  local state = pr.state:lower()
  if pr.state == "OPEN" then
    state = pr.isDraft and "draft"
      or ({ APPROVED = "approved", CHANGES_REQUESTED = "changes requested" })[pr.reviewDecision] or "in review"
  end
  return "#" .. pr.number .. " " .. state
end

local function row(t)
  local detail = {}
  if t.worker ~= "" then detail[#detail + 1] = "Claude " .. t.worker end
  if t.reviewer ~= "" then detail[#detail + 1] = "Codex " .. t.reviewer end
  if t.dirty > 0 then detail[#detail + 1] = t.dirty .. " uncommitted" end
  detail[#detail + 1] = pr_text(t.pr) or "no PR"
  return {
    id = t.name,
    title = t.name:upper(),
    subtitle = t.branch:gsub("^.*/", ""):gsub("^%a+%-%d+%-", ""):gsub("-", " "),
    icon = t.session ~= "" and "terminal" or "branch",
    detail = table.concat(detail, " · "),
  }
end

rex.action{
  name = "tickets",
  title = "Tickets…",
  description = "Open a ticket, or hand its next step to Claude",
  keywords = "ticket linear worktree pr",
  run = function()
    local tickets, rows = {}, {}
    for line in sh("ticket list"):gmatch("[^\n]+") do
      local t = rex.json.decode(line)
      tickets[t.name], rows[#rows + 1] = t, row(t)
    end
    -- The PR lookup takes seconds, so this is for the next time the menu opens.
    rex.exec.start({ "/bin/zsh", "-c", "ticket refresh" }, { detach = true })
    if #rows == 0 then error("No tickets yet: press w on one in ltui", 0) end

    local name = rex.ui.pick{ title = "Tickets", placeholder = "Filter tickets", items = rows }
    if name == nil then return end
    local t = tickets[name]
    local has_pr = type(t.pr) == "table"

    local steps = { { id = "open", title = "Open", icon = "terminal" } }
    if t.session ~= "" then
      steps[#steps + 1] = { id = "/boat-test", title = "Boat test", subtitle = "Test the changes in the ticket's sandbox", icon = "server" }
      steps[#steps + 1] = { id = "/codex-review", title = "Codex review", subtitle = "Commit, then review the branch", icon = "code" }
      steps[#steps + 1] = { id = "/pr-draft", title = has_pr and "Push to the PR" or "Draft PR", subtitle = "Push, then report the checks", icon = "branch" }
      if has_pr then
        steps[#steps + 1] = { id = "/pr-comments", title = "PR comments", subtitle = "Judge each one, change nothing", icon = "person" }
      end
    end
    if has_pr then steps[#steps + 1] = { id = "web", title = "Open the PR in the browser", icon = "globe" } end
    steps[#steps + 1] = { id = "done", title = "Done…", subtitle = "Close and clean up", icon = "star" }

    local step = rex.ui.pick{ title = name:upper(), placeholder = "What next?", items = steps }
    if step == nil then return end

    if step == "open" then
      sh(work, name)
    elseif step == "web" then
      sh('open "$1"', t.pr.url)
    elseif step == "done" then
      local state = sh('ticket pr "$1"', name):gsub("%s", "")
      local note = ({
        MERGED = "The PR is merged",
        OPEN = "The PR is still open, so its branch stays",
        CLOSED = "The PR was closed without merging, so its branch stays",
      })[state] or "There is no PR, so a branch with commits stays"
      local sure = rex.ui.pick{
        title = "Clean up " .. name:upper() .. "?",
        items = {
          { id = "yes", title = "Yes, clean up", icon = "star",
            subtitle = note .. ". Closes the session, deletes the worktree and its Boat sandbox" },
          { id = "no", title = "No, keep it" },
        },
      }
      if sure == "yes" then sh(work, "-d", name, "-y") end
    else
      sh('ticket send "$1" "$2"', name, step)
      sh(work, name)
    end
  end,
}
rex.bind("cmd+j", "tickets")
