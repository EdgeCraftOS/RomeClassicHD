// Paint the measured council or finance picture. Never use PNG dimensions
// as layout units. Keep the native image under this non-interactive layer.
let { sw, sh } = require("daRg")
let { Behaviors, Picture } = require("ui.lib")
let ui = require("game.ui")

return function(_ctl) {
  let hidden = { opacity = 0.0, size = [0, 0] }
  let cultures = ["roman", "barbarian", "carthaginian", "greek", "egyptian", "eastern"]
  let pictures = {}
  local previous = ""
  local warned = false
  local pendingArt = null
  local framesRemaining = 0

  function status(reason, props = null) {
    if (props == null) pendingArt = null
    if (previous != reason) {
      previous = reason
      println($"RomeClassicHD summary: {reason}")
    }
    return props ?? hidden
  }

  function playerCulture() {
    // Use the local player even when no army is selected.
    try {
      let id = ::game.localFaction()?.cultureId
      if (id != null) return ::game.cultureName(id)
    } catch (e) {
      if (!warned) println($"RomeClassicHD summary: local faction lookup unavailable: {e}")
      warned = true
    }
    let cards = ui.cardManager()
    let army = cards?.selectedCharacter?.army ?? cards?.selectedArmy
    let owner = army?.faction ?? cards?.selectedSettlement?.faction
    if (owner?.isPlayerControlled != 1 && owner?.isPlayerControlled != true) return null
    return cultures?[owner.cultureId]
  }

  function update() {
    try {
      let root = ui.element("combined_overview_scroll")
      if (root == null) return status("closed")
      // The number of controls before the content differs by faction.
      // Find the picture by its measured size, starting at the end where
      // the Julii content lives. Never draw over an arbitrary tab control.
      let sx = sw(100) / 1024.0
      let sy = sh(100) / 768.0
      local body = null
      local pic = null
      local index = root.childCount - 1
      for (; index >= 0; index--) {
        let candidate = root.child(index)
        if (candidate == null || candidate.childCount < 1 ||
            candidate.screenWidth < 358*sx || candidate.screenHeight < 158*sy) continue
        let image = candidate.child(0)
        if (image == null || image.childCount != 0 ||
            image.screenWidth < 358*sx || image.screenWidth > 362*sx ||
            image.screenHeight < 158*sy || image.screenHeight > 162*sy) continue
        body = candidate
        pic = image
        break
      }
      if (pic == null) return status($"no picture children={root.childCount}")
      let x = pic.screenX
      let y = pic.screenY
      let w = pic.screenWidth
      let h = pic.screenHeight
      if (x < body.screenX || y < body.screenY || x+w > body.screenX+body.screenWidth ||
          y+h > body.screenY+body.screenHeight || x < 0 || y < 0 ||
          x+w > sw(100) || y+h > sh(100))
        return status($"unsafe bounds {x},{y},{w},{h}")
      // Keep the live Julii signatures as a fallback if the tab buttons
      // do not expose selection. Other factions can omit individual controls.
      local finance = body.childCount == 57
      if (!finance && (body.childCount != 30 || body.child(24)?.childCount != 2)) {
        let financial = ui.element("combined_scroll_finances_tab")?.selected
        let council = ui.element("combined_scroll_faction_tab")?.selected
        if (financial && !council) finance = true
        else if (!council || financial) {
          // Native finance sits flush with the body. The council starts one
          // logical pixel down. Use this only for the centred overview frame.
          let inset = (x - body.screenX) / sx
          let top = y - body.screenY
          if ((root.childCount == 9 && index == 8) || inset < 22 || inset > 24 || top > 2*sy ||
              body.screenHeight < 2*h || ui.element("diplomacy_overview_scroll") != null)
            return status($"unknown layout root={root.childCount} body={index}/{body.childCount}")
          finance = top == 0
        }
      }
      let culture = playerCulture()
      if (culture == null || !cultures.contains(culture))
        return status($"native culture={culture}")
      // Carthage and Numidia have no dedicated council. Follow the
      // Eastern portrait mapping in the mod's descr_cultures.txt.
      let councilKey = culture == "carthaginian" ? "eastern" : culture
      let key = finance ? (culture == "roman" ? "finance_roman" : "finance") : councilKey
      if (!(key in pictures))
        pictures[key] <- Picture($"ui_hd/romeclassichd/summary/{key}.png")
      // Allow two native scroll updates before revealing the new HD image.
      if (pendingArt != key) {
        pendingArt = key
        framesRemaining = 2
      }
      if (framesRemaining > 0) {
        framesRemaining -= 1
        return hidden
      }
      return status($"requested {key} px={x},{y},{w},{h} body={index}/{body.childCount}", {
        image = pictures[key], opacity = 1.0, pos = [x, y], size = [w, h]
      })
    } catch (e) {
      return status($"native fallback: {e}")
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
