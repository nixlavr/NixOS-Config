--!nonstrict
-- Workspace pills for one bar. Hovering a pill takes a picture of every window
-- on that workspace with grim and shows them in the "preview" layer, placed as
-- they are on the workspace. Previews need Umbriel; on niri only the pills work.

local PILL = 16 -- pill thickness, as in the built-in widget
local ACTIVE_WIDTH = 24
local GAP = 4
local FONT_SIZE = 13.75 -- the built-in 11 px times 1.25
local BAR_PADDING = 10 -- [bar.default] padding: where the first pill starts

local PREVIEW_WIDTH = 400
local CAPTURE_SCALE = "0.3"
local MAX_WINDOWS = 24
local HIDE_DELAY_MS = 120 -- lets the pointer cross the gap between pills
local IDLE_MS = 60000

local output = barWidget.outputName()
local umbriel = noctalia.compositor.name() == "umbriel"
local directory = (noctalia.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/noctalia-workspace-preview"

local workspaces = {}
local windows = {}
local hovered = nil -- workspace id
local request = 0 -- grows with every hover change; stale captures compare against it
local shown = false
local hidePending = false
local pictures = {}

local function removeAll(paths)
  for _, path in paths do
    noctalia.removeFile(path)
  end
end

-- ---------------------------------------------------------------- preview

local function hide()
  hidePending = false
  noctalia.setUpdateInterval(IDLE_MS)
  if shown then
    shown = false
    noctalia.layer.hide("preview")
  end
  removeAll(pictures)
  pictures = {}
end

function update()
  if hidePending then
    hide()
  end
end

local function pillWidth(workspace)
  return workspace.active and ACTIVE_WIDTH or PILL
end

local function outputInfo()
  for _, info in noctalia.outputs() do
    if info.name == output then
      return info
    end
  end
  return nil
end

-- Bottom to top: tiled, floating, then the window that has or last had focus.
local function windowsOf(workspace)
  local list = {}
  for _, window in windows do
    if window.workspace == workspace.id and not window.minimized and not window.tab_hidden
      and window.w > 0 and window.h > 0 and #list < MAX_WINDOWS then
      table.insert(list, window)
    end
  end
  local function rank(window)
    if window.id == workspace.focused_window then
      return 2
    end
    return window.floating and 1 or 0
  end
  local order = {}
  for index, window in list do
    order[window.id] = rank(window) * 1000 + index
  end
  table.sort(list, function(a, b) return order[a.id] < order[b.id] end)
  return list
end

local function show(workspace, taken)
  local info = outputInfo()
  if info == nil then
    return
  end
  local scale = PREVIEW_WIDTH / info.width
  local tiles = {}
  for _, window in windowsOf(workspace) do
    table.insert(tiles, {
      id = window.id,
      x = math.round((window.x - info.x) * scale),
      y = math.round((window.y - info.y) * scale),
      width = math.max(math.round(window.w * scale), 2),
      height = math.max(math.round(window.h * scale), 2),
      picture = taken[window.id],
      icon = if taken[window.id] then nil else noctalia.appIconPath(window.app_id or "", 32),
      focused = window.id == workspace.focused_window,
    })
  end

  local left = BAR_PADDING
  for _, other in workspaces do
    if other.id == workspace.id then
      break
    end
    left += pillWidth(other) + GAP
  end

  noctalia.state.set("preview", {
    width = PREVIEW_WIDTH,
    height = math.round(info.height * scale),
    wallpaper = noctalia.wallpaperPath(output),
    tiles = tiles,
  })
  noctalia.layer.configure("preview", { output = output, margins = { top = 6, left = left } })
  noctalia.layer.show("preview")
  shown = true
end

local function capture(workspace)
  local current = request
  local list = windowsOf(workspace)
  local taken, paths = {}, {}
  local left = #list

  local function finish()
    if current ~= request then
      removeAll(paths)
      return
    end
    local old = pictures
    pictures = paths
    show(workspace, taken)
    removeAll(old)
  end

  if left == 0 then
    finish()
    return
  end
  for _, window in list do
    -- A new name every time, so the shell never shows a cached picture.
    local path = `{directory}/{output}-{window.id}-{current}.png`
    noctalia.runAsync({ "grim", "-l", "1", "-s", CAPTURE_SCALE, "-T", window.id, path }, function(result)
      if result.exitCode == 0 then
        taken[window.id] = path
        table.insert(paths, path)
      end
      left -= 1
      if left == 0 then
        finish()
      end
    end, 2000)
  end
end

-- ------------------------------------------------------------------ pills

local render

local function onPillHover(workspace, state)
  if state == "true" then
    hovered = workspace.id
    request += 1
    hidePending = false
    if umbriel then
      capture(workspace)
    end
  elseif hovered == workspace.id then
    hovered = nil
    request += 1
    hidePending = true
    noctalia.setUpdateInterval(HIDE_DELAY_MS)
  end
  render()
end

local function activate(workspace)
  if umbriel then
    noctalia.runAsync({ "umbriel", "workspace-activate", workspace.id, output })
  else
    noctalia.runAsync({ "niri", "msg", "action", "focus-workspace", tostring(workspace.index) })
  end
  request += 1
  hide()
end

local function colors(workspace)
  if hovered == workspace.id then
    return "hover", "on_hover"
  elseif workspace.urgent then
    return "error", "on_error"
  elseif workspace.focused then
    return "primary", "on_primary"
  elseif workspace.occupied or workspace.active then
    return "surface_container_high", "on_surface"
  end
  return "surface", "on_surface"
end

function render()
  local pills = {}
  for _, workspace in workspaces do
    local fill, text = colors(workspace)
    table.insert(pills, ui.row({
      key = tostring(workspace.id),
      width = pillWidth(workspace),
      height = PILL,
      align = "center",
      justify = "center",
      fill = fill,
      onClick = function() activate(workspace) end,
      onHover = function(state) onPillHover(workspace, state) end,
    }, {
      ui.label({ text = tostring(workspace.index), fontSize = FONT_SIZE, color = text }),
    }))
  end
  barWidget.render(ui.row({ gap = GAP, align = "center" }, pills))
end

local function setWorkspaces(list)
  workspaces = {}
  for _, workspace in list do
    if workspace.output == output then
      table.insert(workspaces, workspace)
    end
  end
  table.sort(workspaces, function(a, b) return a.index < b.index end)
  render()
end

local function queryNiri()
  noctalia.runAsync({ "niri", "msg", "--json", "workspaces" }, function(result)
    local list = result.exitCode == 0 and noctalia.json.decode(result.stdout) or nil
    if type(list) ~= "table" then
      return
    end
    local converted = {}
    for _, workspace in list do
      table.insert(converted, {
        id = workspace.id,
        index = workspace.idx,
        output = workspace.output,
        active = workspace.is_active,
        focused = workspace.is_focused,
        urgent = workspace.is_urgent,
        occupied = workspace.active_window_id ~= nil,
      })
    end
    setWorkspaces(converted)
  end)
end

noctalia.setUpdateInterval(IDLE_MS)
noctalia.mkdirAll(directory)
render()

noctalia.compositor.subscribe({ events = { "workspaces", "windows" } }, function(event, data)
  if event == "workspaces" then
    setWorkspaces(data)
  elseif event == "windows" then
    windows = data
  elseif string.sub(event, 1, 9) == "Workspace" then
    queryNiri()
  end
end)
