-- ===============================
-- project sessions: rad / rkd
-- ===============================
-- Each project gets a claude tab and a second tab with nvim | shell split
-- side by side plus a minimised floating dev server. `rex do rad project=ops`
-- works from a shell too; without `project` a picker asks. The session id is
-- the project name (its label), used to create, find and kill the session.
local home = os.getenv("HOME")

---@class rex.Repo
---@field dir string absolute path of the repo
---@field dev string dev-server command typed into the shell float

---@class rex.ProjectArgs
---@field project string? project name; a picker asks when nil

---@alias rex.Layout table opaque layout node from rex.layout.block

---@type table<string, rex.Repo[]>
local projects = {
  ops = {
    { dir = home .. "/Projects/ops/api", dev = "npm run start:dev" },
    { dir = home .. "/Projects/ops/web", dev = "npm run dev" },
  },
  battery = {
    { dir = home .. "/Projects/battery/back-end", dev = "npm run start:dev" },
    { dir = home .. "/Projects/battery/front-end", dev = "npm run dev" },
  },
}

---@return string[]
local function names()
  local out = {}
  for name in pairs(projects) do out[#out + 1] = name end
  table.sort(out)
  return out
end

---@param opts { cwd: string, initial_input: string? }
---@return rex.Layout
local function block(opts)
  return rex.layout.block{ flavor = "com.superlogical.terminal.shell", options = opts }
end

-- Rex assigns session ids itself, so the label is the fixed id: one project
-- name, one label. Create, open and kill all go through this.
---@param name string
---@return string
local function session_label(name) return name end

---@param name string
---@return string[] session_ids every session carrying the project's label
local function find_sessions(name)
  local out = {}
  local r = rex.call("session.list")
  for _, s in ipairs(r and r.sessions or {}) do
    if s.label == session_label(name) then out[#out + 1] = s.session_id end
  end
  return out
end

---@generic T
---@param res T
---@param err string?
---@return T
local function check(res, err)
  if err ~= nil then error(err, 0) end
  return res
end

-- a minimised floating pane on a window
---@param id string session id
---@param win string window id
---@param layout rex.Layout
local function float(id, win, layout)
  local l = check(rex.call("session.new_layer", {
    session_id = id, window_id = win, bounds = { 0, 0, 1, 1 }, layout = layout,
  }))
  check(rex.call("session.set_layer_state", { session_id = id, layer_id = l.layer_id, state = "minimized" }))
end

-- nvim | shell tab (side by side) + dev float
---@param id string session id
---@param p rex.Repo
local function setup(id, p)
  local w = check(rex.call("session.new_window", {
    session_id = id, focus = false,
    layout = rex.layout.horizontal(0.5,
      block{ cwd = p.dir, initial_input = "nvim\n" },
      block{ cwd = p.dir }),
  }))
  float(id, w.window_id, block{ cwd = p.dir, initial_input = p.dev .. "\n" })
end

---@param name string
---@return string session_id
---@return string first_window_id
local function build(name)
  local ps = projects[name]
  local created = check(rex.call("session.create", {
    label = session_label(name),
    idempotency_key = "rad:" .. name, -- blocks a rapid double-build
    initial_windows = { { layout = block{ cwd = ps[1].dir, initial_input = "claude\n" } } },
  }))
  local id, first = created.session_id, created.initial_windows[1].window_id
  -- calls on a session other than the action's own need an attachment
  check(rex.call("session.attach", { session_id = id }))
  setup(id, ps[1])
  for i = 2, #ps do
    check(rex.call("session.new_window", {
      session_id = id, focus = false, layout = block{ cwd = ps[i].dir, initial_input = "claude\n" },
    }))
    setup(id, ps[i])
  end
  return id, first
end

rex.action{
  name  = "rad",
  title = "Open Project Session",
  args  = { project = "string?" },
  ---@param ctx table
  ---@param args rex.ProjectArgs
  run   = function(ctx, args)
    local name = args.project or rex.ui.pick{ title = "Open project", items = names() }
    if name == nil then return end
    if projects[name] == nil then error("unknown project: " .. name, 0) end
    local id, win = find_sessions(name)[1], nil
    local built = id == nil
    if built then id, win = build(name) end
    rex.client.queue("session.select", { session_id = id, window_id = win })
    -- detaching inside build() dropped the targeted client, so queue first
    if built then rex.call("session.detach", { session_id = id }) end
  end,
}

rex.action{
  name  = "rkd",
  title = "Kill Project Session",
  args  = { project = "string?" },
  ---@param ctx table
  ---@param args rex.ProjectArgs
  run   = function(ctx, args)
    local name = args.project or rex.ui.pick{ title = "Kill project", items = names() }
    if name == nil then return end
    local ids = find_sessions(name)
    if #ids == 0 then return end
    local ok = args.project ~= nil or rex.ui.pick{ title = "Kill '" .. name .. "'?", items = { "Kill", "Cancel" } } == "Kill"
    if ok then
      for _, id in ipairs(ids) do
        check(rex.call("session.attach", { session_id = id }))
        check(rex.call("session.destroy", { session_id = id }))
      end
    end
  end,
}
