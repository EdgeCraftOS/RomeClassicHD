// Display only. The original size TGAs still drive the native controls.
let { sw, sh } = require("daRg")
let { Picture } = require("ui.lib")
let ui = require("game.ui")
let battle = require("game.battle")
let withAdvice = require("ui.rome_advice")

return function(_ctl) {
  let hidden = {opacity=0.0, size=[0,0]}
  let cultures = ["roman","barbarian","eastern","greek","egyptian","eastern"]
  local previous = null
  local current = null
  local picture = null

  function status(message, props=null) {
    if (previous != message && message != null)
      println($"RomeClassicHD prebattle: {message}")
    previous = message
    return props ?? hidden
  }

  function culture() {
    local faction = null
    try { faction = ::game.localFaction() } catch (_) {}
    if (faction == null) {
      let cards = ui.cardManager()
      let army = cards?.selectedCharacter?.army ?? cards?.selectedArmy
      let owner = army?.faction ?? cards?.selectedSettlement?.faction
      if (owner?.isPlayerControlled == true || owner?.isPlayerControlled == 1) faction = owner
    }
    let id = faction?.cultureId
    return typeof id=="integer" && id>=0 && id<cultures.len() ? cultures[id] : null
  }

  function scene(label) {
    if (label == "occupation") {
      let group = culture()
      if (group == null) return null
      // Eastern and Carthaginian use the shared settlement_taken (Roman pixels).
      return "occupation/" + (group == "eastern" ? "roman" : group)
    }
    local key = "siege"
    if (label == "prebattle") {
      // recent() also covers the setup phase when current() can be null.
      let b = battle.recent()
      if (b == null) return null
      let kind = b.conflictType
      if (kind == 5) return "prebattle/naval_attack"
      if (b.isNight == true || b.isNight == 1) return "prebattle/night"
      if (kind == 2 || kind == 1) key = "attack"
      else {
        let side = b.localSide?.index
        if (side == null || side < 0 ||
            (side != b.attackingSide && side != b.defendingSide)) return null
        let attacking = side == b.attackingSide
        if (kind == 0) key = attacking ? "army_ambushes" : "army_ambushed"
        else if (kind == 3) key = attacking ? "siege_assault" : "settlement_under_siege"
        else if (kind == 4) key = attacking ? "sally_forth" : "enemy_sallies_forth"
        else return null
      }
    }
    let group = culture()
    return group == null ? null : $"prebattle/{group}_{key}"
  }

  function update() {
    try {
      // The game's registered spelling is seige_scroll.
      let loot = ui.element("loot_settlement_scroll")
      let pre = loot == null ? ui.element("prebattle_scroll") : null
      let panel = loot ?? pre ?? ui.element("seige_scroll")
      if (panel == null) {
        current = null
        picture = null
        return status(null)
      }
      if (panel?.visible == false || panel?.visible == 0) return status(null)
      let label = loot != null ? "occupation" : (pre != null ? "prebattle" : "siege")
      let sx = sw(100)/1024.0
      let sy = sh(100)/768.0
      let width = (pre == null ? 360 : 400)*sx
      let height = (pre == null ? 160 : 128)*sy
      local found = null
      local matches = 0
      local budget = 256
      local nearest = "none"
      local best = 1.0e9
      function visit(node, depth) {
        budget--
        if (node == null || node?.visible == false || node?.visible == 0) return
        let count = node.childCount
        if (count != 0) {
          if (depth>=10) { budget=0; return }
          for (local i=0; i<count && budget>0; i++) visit(node.child(i),depth+1)
          return
        }
        let dw = node.screenWidth-width
        let dh = node.screenHeight-height
        let score = dw*dw+dh*dh
        if (score<best) {
          best = score
          nearest = $"{node.screenWidth}x{node.screenHeight}"
        }
        if (dw < -2*sx || dw > 2*sx || dh < -2*sy || dh > 2*sy) return
        found = node
        matches++
      }
      visit(panel,0)
      if (matches!=1 || budget<=0)
        return status($"{label} native matches={matches} budget={budget} nearest={nearest}")
      let x = found.screenX
      let y = found.screenY
      let w = found.screenWidth
      let h = found.screenHeight
      if (x<0 || y<0 || x+w>sw(100) || y+h>sh(100) ||
          x<panel.screenX || y<panel.screenY || x+w>panel.screenX+panel.screenWidth ||
          y+h>panel.screenY+panel.screenHeight) return status($"{label} native bounds")
      let file = scene(label)
      if (file == null) return status($"{label} native unresolved scene")
      if (file != current) {
        picture = Picture($"ui_hd/romeclassichd/{file}.png")
        current = file
      }
      return status($"requested {file} frame={x},{y},{w},{h}",
        {image=picture,opacity=1.0,pos=[x,y],size=[w,h]})
    } catch (e) {
      return status($"native fallback {e}")
    }
  }
  return withAdvice(update)
}
