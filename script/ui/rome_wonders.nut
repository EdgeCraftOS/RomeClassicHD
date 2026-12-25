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

  // Locate the picture independently of the optional video button and wrappers.
  local path = null
  local nearest = "none"
  local fallback = null

  function findFrame(panel, sx, sy) {
    function matches(node) {
      return node != null && node.childCount == 0 &&
        node.screenWidth >= 358*sx && node.screenWidth <= 363*sx &&
        node.screenHeight >= 158*sy && node.screenHeight <= 165*sy
    }
    if (path != null) {
      local node = panel
      foreach (index in path) {
        if (node == null || index >= node.childCount) { node = null; break }
        node = node.child(index)
      }
      if (matches(node)) return node
      path = null
    }
    local found = null
    local indices = null
    local budget = 128
    local best = 1000000000.0
    nearest = "none"
    function visit(node, steps) {
      if (node == null) return
      if (matches(node)) {
        found = node
        indices = steps
        return
      }
      if (node.childCount == 0) {
        let dw = node.screenWidth/sx - 360
        let dh = node.screenHeight/sy - 160
        if (dw*dw + dh*dh < best) {
          best = dw*dw + dh*dh
          nearest = $"{node.screenX},{node.screenY},{node.screenWidth},{node.screenHeight}"
        }
        return
      }
      if (steps.len() >= 4) return
      for (local i=0; i<node.childCount && budget>0 && found==null; i++) {
        budget--
        visit(node.child(i), (clone steps).append(i))
      }
    }
    visit(panel, [])
    path = indices
    return found
  }

  function nativeFrame(reason) {
    if (fallback != reason) println($"RomeClassicHD wonder: native {reason}")
    fallback = reason
    return hidden
  }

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
        path = null
        fallback = null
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
      if (picture == null) return hidden
      let pic = findFrame(root, sw(100)/1024.0, sh(100)/768.0)
      if (pic == null)
        return nativeFrame($"no picture children={root.childCount} nearest={nearest}")
      let x = pic.screenX
      let y = pic.screenY
      let w = pic.screenWidth
      let h = pic.screenHeight
      if (x < root.screenX || y < root.screenY || x+w > root.screenX+root.screenWidth ||
          y+h > root.screenY+root.screenHeight || x < 0 || y < 0 ||
          x+w > sw(100) || y+h > sh(100))
        return nativeFrame($"bounds frame={x},{y},{w},{h}")
      fallback = null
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
