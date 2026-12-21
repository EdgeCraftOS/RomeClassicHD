// REX exposes a wonder on the map tile, but no landmark ID on the scroll.
// Capture the map pick on opening and never switch pictures as the mouse moves.
let { sw, sh } = require("daRg")
let { Behaviors, Picture } = require("ui.lib")
let ui = require("game.ui")

return function(_ctl) {
  let names = {
    temple = "artemis", mausoleum = "mausoleum", pyramids_and_sphinx = "pyramid",
    pharos = "pharos", colossus = "colossus", statue = "zeus", gardens = "gardens"
  }
  let titles = {
    ["Temple of Artemis at Ephesus"] = "artemis",
    ["Mausoleum at Halicarnassus"] = "mausoleum",
    ["The Great Pyramid and Sphinx of Giza"] = "pyramid",
    ["Pharos at Alexandria"] = "pharos",
    ["Colossus of Rhodes"] = "colossus",
    ["Statue of Zeus at Olympia"] = "zeus",
    ["Hanging Gardens of Babylon"] = "gardens"
  }
  let hidden = {opacity=0.0, size=[0,0]}
  local previous = null
  local opened = false
  local picture = null
  local warned = false
  local mapAvailable = true
  local reported = false

  function pick() {
    if (mapAvailable) {
      try {
        let tile = ::stratMap.hoveredTile()
        let key = tile?.landmarkName
        if (key != null && key != "") {
          let file = names?[key] ?? titles?[key]
          if (file != null) return file
        } else if (tile != null) return null
      } catch (e) {
        mapAvailable = false
        println($"RomeClassicHD wonder: using tooltip lookup {e}")
      }
    }
    if (!ui.tooltipVisible()) return null
    let text = ui.tooltipText()
    foreach (title, file in titles)
      if (text.indexof(title) != null) return file
    return null
  }

  function update() {
    try {
      let root = ui.element("landmark_info_scroll")
      if (root == null) {
        opened = false
        picture = null
        previous = pick()
        return hidden
      }
      if (!opened) {
        opened = true
        reported = false
        let file = previous ?? pick()
        previous = null
        if (file == null) {
          println("RomeClassicHD wonder: no matching map pick, retaining native picture")
          return hidden
        }
        picture = Picture($"ui_hd/romeclassichd/wonders/{file}.png")
        println($"RomeClassicHD wonder: selected {file}")
      }
      if (picture == null || root.childCount != 4) return hidden
      let pic = root.child(3)
      if (pic == null || pic.childCount != 0) return hidden
      let x = pic.screenX
      let y = pic.screenY
      let w = pic.screenWidth
      let h = pic.screenHeight
      let sx = sw(100) / 1024.0
      let sy = sh(100) / 768.0
      if (w < 358*sx || w > 362*sx || h < 158*sy || h > 162*sy ||
          x < root.screenX || y < root.screenY || x+w > root.screenX+root.screenWidth ||
          y+h > root.screenY+root.screenHeight || x < 0 || y < 0 ||
          x+w > sw(100) || y+h > sh(100)) return hidden
      if (!reported) println($"RomeClassicHD wonder: requested frame={x},{y},{w},{h}")
      reported = true
      return {image=picture, opacity=1.0, pos=[x,y], size=[w,h]}
    } catch (e) {
      previous = null
      if (!warned) println($"RomeClassicHD wonder: native fallback {e}")
      warned = true
      return hidden
    }
  }

  return {
    rendObj = ROBJ_IMAGE
    opacity = 0.0
    size = [0, 0]
    behavior = Behaviors.RtPropUpdate
    rtRecalcLayout = true
    update
  }
}
