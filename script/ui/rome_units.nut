// Keep the TGA at 160 x 210. The transparent detail layer follows only
// the picture leaf measured in the campaign's unit information scroll.
let { sw, sh } = require("daRg")
let { Picture } = require("ui.lib")
let withAdvice = require("ui.rome_advice")
let ui = require("game.ui")
let art = require("ui.rome_unit_art")

return function(_ctl) {
  // Stable zero-based IDs from the mod's descr_sm_factions.txt.
  let folders = [
    "romans_julii", "romans_brutii", "romans_scipii", "romans_senate",
    "macedon", "egypt", "seleucid", "carthage", "parthia", "pontus",
    "gauls", "germans", "britons", "armenia", "dacia", "greek_cities",
    "numidia", "scythia", "spain", "thrace", "slave"
  ]
  let hidden = { opacity = 0.0, size = [0, 0] }
  local last = null
  local picture = null
  local previous = null
  local resolvedKey = null
  local resolvedPath = null

  function status(message, props = null) {
    if (previous != message) {
      previous = message
      if (message != null) println($"RomeClassicHD unit art: {message}")
    }
    return props ?? hidden
  }

  function lookup(scroll) {
    let unit = scroll.unit
    // Recruitment previews have a type but no live unit. Never use a
    // selected army to identify a unit on a different open scroll.
    let record = unit != null ? (unit?.type ?? unit?.unitType) :
                                (scroll?.unitType ?? scroll?.type)
    if (record == null) return "no unit type"
    let owner = unit != null ? (unit?.army?.faction ?? unit?.faction) :
                               ::game.localFaction()
    if (owner == null) return "no owner"
    let id = owner?.id ?? owner?.factionId
    if (typeof id != "integer" || id < 0) return "no faction id"
    // Only cache strings. Live unit handles can expire between frames.
    let image = record?.infoImage
    let key = $"{id}/{image}"
    if (image != null && image != "" && resolvedKey == key) return resolvedPath
    let resolved = record.infoPath(id)
    local path = null
    if (typeof resolved == "string" && resolved != "") {
      let full = resolved.tolower().replace("\\", "/")
      let prefix = "unit_info/"
      let start = full.indexof(prefix)
      path = start == null ? full : full.slice(start + prefix.len())
    }
    // REX returned an empty path for live Roman and Greek units even
    // though infoImage contained the exact TGA basename.
    if (path == null || !(path in art)) {
      if (typeof image != "string" || image == "") return "missing filename"
      let name = image.tolower()
      let folder = folders?[id]
      if (folder == null) return $"unknown faction {id}"
      path = $"{folder}/{name}"
      if (!(path in art) && ($"merc/{name}" in art)) path = $"merc/{name}"
    }
    resolvedPath = path
    resolvedKey = key
    return resolvedPath
  }

  function update() {
    try {
      let scroll = ui.unitScroll()
      if (scroll == null) {
        resolvedKey = null
        return status(null)
      }
      let root = ui.element("unit_info_scroll")
      if (root == null || root.childCount < 3) return status("native layout")
      let body = root.child(2)
      if (body == null || body.childCount < 5) return status("native body")
      let pic = body.child(4)
      if (pic == null || pic.childCount != 0) return status("native picture")
      let x = pic.screenX
      let y = pic.screenY
      let w = pic.screenWidth
      let h = pic.screenHeight
      let sx = sw(100) / 1024.0
      let sy = sh(100) / 768.0
      if (w < 158*sx || w > 162*sx || h < 208*sy || h > 212*sy ||
          x < body.screenX || y < body.screenY || x+w > body.screenX+body.screenWidth ||
          y+h > body.screenY+body.screenHeight || x < 0 || y < 0 ||
          x+w > sw(100) || y+h > sh(100))
        return status($"native bounds {x},{y},{w},{h}")
      let path = lookup(scroll)
      let entry = art?[path]
      if (entry == null) return status($"native path={path}")
      let file = entry[0]
      if (last != file) {
        picture = Picture($"ui_hd/romeclassichd/units/{file}.png")
        last = file
      }
      let dx = w / 160.0
      let dy = h / 210.0
      return status($"requested {path} frame={x},{y},{w},{h}", {
        image = picture, opacity = 1.0,
        pos = [x + dx*entry[1], y + dy*entry[2]],
        size = [dx*entry[3], dy*entry[4]]
      })
    } catch (e) {
      return status($"native fallback {e}")
    }
  }

  return withAdvice(update)
}
