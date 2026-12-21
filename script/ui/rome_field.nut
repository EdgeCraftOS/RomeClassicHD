// The field scroll softens both construction cards. Draw only the opaque
// detail over the native cards. Native borders, hover, selection and clicks stay live.
let { sw, sh } = require("daRg")
let { Behaviors, Picture } = require("ui.lib")
let ui = require("game.ui")

return function(_ctl) {
  // descr_cultures order. Greek and Roman share cards, as do the three desert sets.
  let pair = [0, 2, 4, 0, 4, 4]
  let pictures = []
  for (local i = 0; i < 6; i++)
    pictures.append(Picture($"ui_hd/romeclassichd/field/{i}.png"))
  let hidden = { opacity = 0.0, size = [0, 0] }
  local warned = false

  function card(row) {
    return {
      rendObj = ROBJ_IMAGE
      opacity = 0.0
      behavior = Behaviors.RtPropUpdate
      rtRecalcLayout = true
      update = function() {
        try {
          let panel = ui.element("field_construction_scroll")
          if (panel == null || ui.element("fort_info_scroll") != null) return hidden
          let cards = ui.cardManager()
          let army = cards?.selectedCharacter?.army ?? cards?.selectedArmy
          let id = army?.faction?.cultureId
          if (typeof id != "integer" || id < 0 || id >= pair.len()) return hidden
          // Measured at 2560 x 1440 on the 1024 x 768 logical canvas.
          // Wait for the full, centred 512 x 392 parchment. Skip other layouts.
          let sx = sw(100) / 1024.0
          let sy = sh(100) / 768.0
          let x = panel.screenX / sx
          let y = panel.screenY / sy
          let w = panel.screenWidth / sx
          let h = panel.screenHeight / sy
          if (x < 254 || x > 258 || y < 95 || y > 99 ||
              w < 508 || w > 516 || h < 388 || h > 396) return hidden
          return {
            image = pictures[pair[id] + row]
            opacity = 1.0
            pos = [309 * sx, (180 + row * 84) * sy]
            size = [78 * sx, 62 * sy]
          }
        } catch (e) {
          if (!warned) println($"RomeClassicHD: keeping native field cards. {e}")
          warned = true
          return hidden
        }
      }
    }
  }
  return { children = [card(0), card(1)] }
}
