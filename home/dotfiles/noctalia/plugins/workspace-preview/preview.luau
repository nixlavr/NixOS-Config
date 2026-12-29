--!nonstrict
-- Draws the workspace picture that widget.luau publishes as "preview".

local BORDER = 1

-- There is no absolute layout. Tiles are stacked in a column, and each is
-- painted at its place, counted from the height of the tiles above it.
local function tile(window, above)
  local props = {
    key = window.id,
    width = window.width,
    height = window.height,
    translateX = window.x,
    translateY = window.y - above,
    border = window.focused and "primary" or "outline_variant",
    borderWidth = 1,
  }
  if window.picture then
    props.path = window.picture
    props.fit = "stretch"
    return ui.image(props)
  end
  local size = math.min(32, window.width, window.height)
  props.align = "center"
  props.justify = "center"
  props.fill = "surface_container_high"
  return ui.row(props, window.icon and { ui.image({ path = window.icon, width = size, height = size }) } or {})
end

local function render(preview)
  if preview == nil then
    return
  end
  local tiles = {}
  local above, widest = 0, preview.width
  if preview.wallpaper then
    table.insert(tiles, ui.image({
      key = "wallpaper",
      path = preview.wallpaper,
      width = preview.width,
      height = preview.height,
      fit = "cover",
    }))
    above = preview.height
  end
  for _, window in preview.tiles do
    table.insert(tiles, tile(window, above))
    above += window.height
    widest = math.max(widest, window.width)
  end
  layer.render(ui.column({
    padding = BORDER,
    fill = "surface",
    border = "primary",
    borderWidth = BORDER,
  }, {
    -- A row does not shrink its children, so windows wider than the screen
    -- keep their size and are clipped.
    ui.row({ width = preview.width, height = preview.height, align = "start", clip = true }, {
      ui.column({ width = widest, align = "start", gap = 0 }, tiles),
    }),
  }))
end

noctalia.state.watch("preview", render)
render(noctalia.state.get("preview"))
