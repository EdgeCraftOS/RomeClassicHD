// Extra detail for the building illustration, including construction previews. The original
// TGA still defines the scroll layout. No card or button is replaced.
let { sw, sh } = require("daRg")
let { Behaviors, Picture } = require("ui.lib")
let withAdvice = require("ui.rome_advice")
let ui = require("game.ui")
let art = require("ui.rome_building_art")
// Keep completed illustrations available even on builds without this module.
let buildingDB = require_optional("game.buildings")

return function(_ctl) {
  // Carthaginian settlements use the Eastern artwork family. Greek
  // folders only contain a subset of the classical building designs.
  let cultures = ["roman", "barbarian", "eastern", "greek", "egyptian", "eastern"]

  // Same zero-based faction order as the unit art lookup. A building
  // faction can lack a culture even when the settlement provides one.
  let factionCultures = [0,0,0,0,3,4,3,2,5,5,1,1,1,5,1,3,2,1,1,3,0]
  function cultureOf(faction) {
    if (faction == null) return null
    if (typeof faction == "integer")
      return faction >= 0 ? factionCultures?[faction] : null
    let culture = faction?.cultureId
    if (typeof culture == "integer" && culture >= 0 && culture < cultures.len())
      return culture
    let id = faction?.id ?? faction?.factionId
    return typeof id == "integer" && id >= 0 ? factionCultures?[id] : null
  }

  function illustration(culture, name) {
    local level = name.tolower()
    if (level.indexof("temple_of_") == 0) {
      foreach (tier in ["awesome_temple", "large_temple", "temple", "shrine", "pantheon"]) {
        let suffix = "_" + tier
        if (level.slice(-suffix.len()) == suffix) {
          level = tier
          break
        }
      }
    }
    let file = art?[$"{culture}/{level}"]
    if (file != null) return file
    if (culture == "greek") return art?[$"roman/{level}"]
    if (culture == "eastern") return art?[$"egyptian/{level}"] ?? art?[$"roman/{level}"]
    if (culture == "egyptian" || culture == "barbarian") return art?[$"roman/{level}"]
    return null
  }

  let hidden = {opacity=0.0, size=[0,0]}
  local previous = null
  local picture = null
  local current = null

  function status(message, props=null) {
    if (previous != message) {
      previous = message
      if (message != null) println($"RomeClassicHD building art: {message}")
    }
    return props ?? hidden
  }

  // Match a single leaf against building_preview in ui_sprite_sizes.txt.
  // Store only its index path so a sliding scroll is measured every frame.
  local path = null
  local nearest = ""
  function findFrame(panel, sx, sy) {
    function matches(node) {
      return node != null && node.childCount == 0 &&
        node.screenWidth >= 359*sx && node.screenWidth <= 363*sx &&
        node.screenHeight >= 161*sy && node.screenHeight <= 165*sy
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
        let dw = node.screenWidth/sx - 361
        let dh = node.screenHeight/sy - 163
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

  // REX exposes a chain for a preview. Resolve the next tier from the
  // settlement's standing buildings without modifying the queue.
  let tiers = {
    core_building = ["governors_house", "governors_villa", "governors_palace", "proconsuls_palace", "imperial_palace"]
    defenses = ["wooden_pallisade", "wooden_wall", "stone_wall", "large_stone_wall", "epic_stone_wall"]
    barracks = ["muster_field", "militia_barracks", "city_barracks", "army_barracks", "royal_barracks"]
    equestrian = ["stables", "cavalry_barracks", "hippodrome", "circus_maximus"]
    missiles = ["practice_field", "archery_range", "catapult_range", "siege_engineer"]
    market = ["trader", "market", "forum", "great_forum", "curia"]
    smith = ["blacksmith", "smiths_workshop", "foundry"]
    port_buildings = ["port", "shipwright", "dockyard"]
    health = ["sewers", "baths", "aqueduct", "city_plumbing"]
    hinterland_farms = ["farms", "farms+1", "farms+2", "farms+3", "farms+4"]
    hinterland_roads = ["roads", "paved_roads", "highways"]
    hinterland_mines = ["mines", "mines+1"]
    academic = ["academy", "scriptorium", "ludus_magnus"]
    amphitheatres = ["stone_amphitheatre", "urban_amphitheatre", "great_amphitheatre"]
    theatres = ["odeon", "lyceum", "theatre"]
    despotic_law = ["execution_square", "secret_police_hq", "secret_police_network"]
    caravans = ["caravan", "frankincense_rd", "silk_rd"]
    taverns = ["tavern", "bardic_circle"]
    temple_of_battle = ["temple_of_battle_shrine", "temple_of_battle_temple", "temple_of_battle_large_temple", "temple_of_battle_awesome_temple", "temple_of_battle_pantheon"]
    temple_of_battleforge = ["temple_of_battleforge_shrine", "temple_of_battleforge_temple", "temple_of_battleforge_large_temple", "temple_of_battleforge_awesome_temple"]
    temple_of_farming = ["temple_of_farming_shrine", "temple_of_farming_temple", "temple_of_farming_large_temple", "temple_of_farming_awesome_temple", "temple_of_farming_pantheon"]
    temple_of_fertility = ["temple_of_fertility_shrine", "temple_of_fertility_temple", "temple_of_fertility_large_temple", "temple_of_fertility_awesome_temple", "temple_of_fertility_pantheon"]
    temple_of_forge = ["temple_of_forge_shrine", "temple_of_forge_temple", "temple_of_forge_large_temple", "temple_of_forge_awesome_temple", "temple_of_forge_pantheon"]
    temple_of_fun = ["temple_of_fun_shrine", "temple_of_fun_temple", "temple_of_fun_large_temple", "temple_of_fun_awesome_temple", "temple_of_fun_pantheon"]
    temple_of_governors = ["temple_of_governors_shrine", "temple_of_governors_temple", "temple_of_governors_large_temple", "temple_of_governors_awesome_temple", "temple_of_governors_pantheon"]
    temple_of_healing = ["temple_of_healing_shrine", "temple_of_healing_temple", "temple_of_healing_large_temple", "temple_of_healing_awesome_temple", "temple_of_healing_pantheon"]
    temple_of_horse = ["temple_of_horse_shrine", "temple_of_horse_temple", "temple_of_horse_large_temple", "temple_of_horse_awesome_temple", "temple_of_horse_pantheon"]
    temple_of_hunting = ["temple_of_hunting_shrine", "temple_of_hunting_temple", "temple_of_hunting_large_temple", "temple_of_hunting_awesome_temple", "temple_of_hunting_pantheon"]
    temple_of_justice = ["temple_of_justice_shrine", "temple_of_justice_temple", "temple_of_justice_large_temple", "temple_of_justice_awesome_temple", "temple_of_justice_pantheon"]
    temple_of_law = ["temple_of_law_shrine", "temple_of_law_temple", "temple_of_law_large_temple", "temple_of_law_awesome_temple", "temple_of_law_pantheon"]
    temple_of_leadership = ["temple_of_leadership_shrine", "temple_of_leadership_temple", "temple_of_leadership_large_temple", "temple_of_leadership_awesome_temple", "temple_of_leadership_pantheon"]
    temple_of_love = ["temple_of_love_shrine", "temple_of_love_temple", "temple_of_love_large_temple", "temple_of_love_awesome_temple", "temple_of_love_pantheon"]
    temple_of_naval = ["temple_of_naval_shrine", "temple_of_naval_temple", "temple_of_naval_large_temple", "temple_of_naval_awesome_temple", "temple_of_naval_pantheon"]
    temple_of_one_god = ["temple_of_one_god_shrine", "temple_of_one_god_temple", "temple_of_one_god_large_temple", "temple_of_one_god_awesome_temple", "temple_of_one_god_pantheon"]
    temple_of_trade = ["temple_of_trade_shrine", "temple_of_trade_temple", "temple_of_trade_large_temple", "temple_of_trade_awesome_temple", "temple_of_trade_pantheon"]
    temple_of_victory = ["temple_of_victory_shrine", "temple_of_victory_temple", "temple_of_victory_large_temple", "temple_of_victory_awesome_temple", "temple_of_victory_pantheon"]
    temple_of_violence = ["temple_of_violence_shrine", "temple_of_violence_temple", "temple_of_violence_large_temple", "temple_of_violence_awesome_temple", "temple_of_violence_pantheon"]
    temple_of_viking = ["temple_of_viking_shrine", "temple_of_viking_temple", "temple_of_viking_large_temple"]
    temple_of_horse_2 = ["temple_of_horse_2_shrine", "temple_of_horse_2_temple", "temple_of_horse_2_large_temple"]
  }
  local previewReason = ""
  function previewLevel(scroll, city) {
    let record = scroll?.buildingType
    previewReason = "no buildingType"
    if (record == null) return null
    // REX returns an opaque BuildingType. The name accessor belongs to
    // the buildings database and takes this handle as its argument.
    let db = buildingDB ?? ::game?.buildings
    local raw = null
    if (typeof db?.name == "function") raw = db.name(record)
    if (raw == null) {
      let field = record?.name
      raw = typeof field == "function" ? record.name() : field
    }
    previewReason = $"buildingType={typeof record} database={typeof db?.name} name={typeof raw}"
    if (typeof raw != "string") return null
    let chain = raw.tolower()
    let levels = tiers?[chain]
    previewReason = $"unknown chain {chain}"
    if (levels == null) return null
    previewReason = $"no settlement for {chain}"
    if (city == null) return null
    local next = 0
    for (local i = 0; i < city.buildingCount; i++) {
      let existing = city.building(i)
      if ((existing?.chainName ?? existing?.typeName) != chain) continue
      let index = levels.indexof(existing.levelName.tolower())
      previewReason = $"unknown tier {chain}/{existing.levelName}"
      if (index == null) return null
      next = index + 1
      break
    }
    previewReason = $"no upgrade {chain} tier={next}"
    return levels?[next]
  }

  function frameProps() {
    try {
      let scroll = ui.buildingScroll()
      if (scroll == null) {
        path = null
        return status(null)
      }
      let b = scroll?.building
      let city = b != null ? null : (scroll?.settlement ?? ui.cardManager()?.selectedSettlement)
      let level = b != null ? b.levelName : previewLevel(scroll, city)
      if (level == null) return status($"native preview {previewReason}")
      local source = "building"
      local id = cultureOf(b?.faction)
      if (id == null) {
        source = "settlement"
        id = cultureOf((city ?? scroll?.settlement)?.faction)
      }
      if (id == null) {
        source = "local player"
        id = cultureOf(::game.localFaction())
      }
      if (typeof id != "integer" || id < 0 || id >= cultures.len())
        return status($"native {level} culture={id}")
      if (b == null) source = $"preview {level} via {source}"
      let file = illustration(cultures[id], level)
      if (file == null) return status($"native {level} culture={id}")
      let panel = ui.element("building_info_scroll")
      if (panel == null) return status(null)
      let pic = findFrame(panel, sw(100)/1024.0, sh(100)/768.0)
      if (pic == null) return status($"native {level} no frame children={panel.childCount} nearest={nearest}")
      let x = pic.screenX
      let y = pic.screenY
      let w = pic.screenWidth
      let h = pic.screenHeight
      if (x < 0 || y < 0 || x+w > sw(100) || y+h > sh(100) ||
          x < panel.screenX || y < panel.screenY ||
          x+w > panel.screenX+panel.screenWidth || y+h > panel.screenY+panel.screenHeight)
        return status("native bounds")
      if (current != file) {
        picture = Picture($"ui_hd/romeclassichd/buildings/{file}.png")
        current = file
      }
      return status($"requested {file} via {source} frame={x},{y},{w},{h}", {
        image=picture, opacity=1.0, pos=[x,y], size=[w,h]
      })
    } catch (e) {
      return status($"native fallback {e}")
    }
  }

  // Paint the entire illustration first. Clip only the backing panel
  // to avoid covering the native face. Draw complete rings and buttons
  // in screen coordinates so the image edge cannot bisect their shading.
  local frame = hidden
  local rimCentre = null
  local origin = null
  local closePos = null
  local speechPos = null
  local previousMirror = null

  function visible(button) {
    return button != null && button?.visible != false && button?.visible != 0 &&
      button.screenWidth > 0 && button.screenHeight > 0 &&
      button.screenX + button.screenWidth > 0 && button.screenY + button.screenHeight > 0
  }

  function syncAdvisor() {
    let portrait = ui.element("advisor_portrait_button")
    let dismiss = ui.element("advisor_dismiss_button")
    if (!visible(portrait ?? dismiss)) return
    let sx = sw(100)/1024.0
    let sy = sh(100)/768.0
    let control = portrait ?? dismiss
    let dx = control.screenX + control.screenWidth*0.5
    let dy = control.screenY + control.screenHeight*0.5
    // Native button and portrait centres in the 114 x 114 panel.
    local x = dx - (portrait != null ? 40 : 97)*sx
    local y = dy - (portrait != null ? 40 : 44)*sy
    if (x > -5*sx && x < 5*sx) x = 0
    if (y > -5*sy && y < 5*sy) y = 0
    // Keep the same rim above the native glow even without a building.
    // The backing and small buttons still require an overlapping picture.
    rimCentre = [x+40*sx,y+40*sy]
    if (frame.opacity == 0) return
    if (x+114*sx <= frame.pos[0] || y+114*sy <= frame.pos[1] ||
        x >= frame.pos[0]+frame.size[0] || y >= frame.pos[1]+frame.size[1]) return
    let bubble = ui.element("advisor_hide_bubble_button")
    function centre(button, bx, by) {
      if (button == null) return [x+bx*sx,y+by*sy]
      if (!visible(button)) return null
      return [button.screenX+button.screenWidth*0.5,button.screenY+button.screenHeight*0.5]
    }
    closePos = centre(dismiss,97,44)
    speechPos = centre(bubble,82,76)
    origin = [x,y]
  }

  // No input handlers. The native portrait, zoom and show-me controls lie
  // left of the measured picture and continue to render there unchanged.
  function sprite(name, w, h, anchor, needsOverlap=true) {
    local texture = null
    return {
      rendObj = ROBJ_IMAGE
      behavior = Behaviors.RtPropUpdate
      rtRecalcLayout = true
      size = [0,0]
      update = function() {
        if (needsOverlap && origin == null) return hidden
        let point = anchor()
        if (point == null) return hidden
        if (texture == null) texture = Picture($"ui_hd/romeclassichd/advisor/{name}.png")
        let width = sw(100)*w/1024.0
        let height = sh(100)*h/768.0
        return {image=texture, opacity=1.0, size=[width,height],
          pos=[point[0]-width*0.5,point[1]-height*0.5]}
      }
    }
  }
  function panelCentre() {
    return [origin[0]+sw(100)*57/1024.0-frame.pos[0],
            origin[1]+sh(100)*57/768.0-frame.pos[1]]
  }
  return {
    behavior = Behaviors.RtPropUpdate
    update = function() {
      frame = frameProps()
      origin = null
      rimCentre = null
      try { syncAdvisor() }
      catch (e) {
        rimCentre = null
        if (frame.opacity != 0) frame = status($"native advisor fallback {e}")
      }
      if (frame.opacity != 0) {
        let active = origin != null
        if (previousMirror != active)
          println($"RomeClassicHD building art: advisor mirror={active}")
        previousMirror = active
      } else previousMirror = null
      return {opacity=rimCentre != null ? 1.0 : frame.opacity}
    }
    children = [
      withAdvice(@() frame),
      {
        clipChildren = true
        size = [0,0]
        behavior = Behaviors.RtPropUpdate
        rtRecalcLayout = true
        update = @() origin == null ? hidden : {opacity=1.0,pos=frame.pos,size=frame.size}
        children = sprite("panel",114,114,panelCentre)
      },
      sprite("frame",86,86,@() rimCentre,false),
      sprite("dismiss",32,32,@() closePos),
      sprite("ring",32,32,@() closePos),
      sprite("speech",32,32,@() speechPos),
      sprite("ring",32,32,@() speechPos)
    ]
  }
}
