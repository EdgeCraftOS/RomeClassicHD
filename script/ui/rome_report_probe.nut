let ui = require("game.ui")
let { Behaviors, Picture } = require("ui.lib")
let { sw, sh, gui_scene } = require("daRg")

let reportArt = require("ui.rome_report_art")
let families = ["roman","barbarian","eastern","greek","egyptian","eastern"]

function resolveReport(cid, body) {
  if (cid == null || cid < 0 || cid >= families.len() || body.len() < 40) return null
  let family = families[cid]
  if (family == "eastern" && body.indexof("This Large Temple is dedicated to Zoroastra,") == 0) {
    if (body.indexof("The Awesome Temple can be improved") != null) return "eastern/awesome_temple"
    if (body.indexof("The Large Temple can be improved") != null) return "eastern/large_temple"
    return null
  }
  return reportArt[family]?[body.slice(0,40)]
}

return function(_ctl) {
  let hidden = { opacity = 0.0, size = [0,0] }
  local content = hidden
  local picture = null
  local file = null
  local top = 121
  local current = null
  local ready = false
  local shown = false
  local serial = 0
  local failed = false
  local closing = false
  local icon = null
  local active = false
  local locateSeen = false

  // Keep the native message, artwork and animation. Only the controls on
  // the single report receive clicks while the picture is visible.
  function finish(id, dismiss) {
    if (!active || closing || id == null || id != current) return
    try {
      local report = null
      foreach (entry in ui.events.list()) {
        if (entry.id == id) {
          report = entry
          break
        }
      }
      if (report == null || !report.open || report.needsInput ||
          report.event != "building_completed") return
      let ok = dismiss ? ui.events.dismiss(id) : ui.events.close(id)
      if (ok) {
        closing = true
        active = false
        println($"RomeClassicHD report: click id={id} dismiss={dismiss}")
      }
    } catch (e) {
      failed = true
      active = false
      println($"RomeClassicHD report: controls disabled {e}")
    }
  }

  // REX stretches its 1024 x 768 campaign canvas independently on each axis.
  // Read the live size so changing video settings does not leave stale targets.
  function frame(x,y,w,h) {
    let sx = sw(100)/1024.0
    let sy = sh(100)/768.0
    return {pos=[(x*sx).tointeger(),(y*sy).tointeger()],
            size=[(w*sx).tointeger(),(h*sy).tointeger()]}
  }

  function control(kind, x, y, w, h) {
    local target = null
    return {
      size = [0,0]
      behavior = [Behaviors.RtPropUpdate, Behaviors.Button]
      rtRecalcLayout = true
      update = function() {
        target = active && !closing && !failed ? current : null
        if (target == null) return {size=[0,0], pos=[-100,-100]}
        if (kind == "icon") {
          if (icon == null) return {size=[0,0], pos=[-100,-100]}
          return {size=[icon.width,icon.height], pos=[icon.x,icon.y]}
        }
        return frame(x,y,w,h)
      }
      onClick = function(evt) {
        let button = evt?.button ?? 0
        if (button == 0) finish(target, kind == "seal")
        else if (button == 1 && kind == "icon") finish(target, true)
      }
    }
  }

  function clearReport() {
    if (current != null) {
      serial++
      current = null
      picture = null
      file = null
      ready = false
      shown = false
      locateSeen = false
      closing = false
      icon = null
    }
    return hidden
  }

  function update() {
    content = hidden
    active = false
    if (failed) return hidden
    try {
      if (!ui.events.anyOpen()) return clearReport()
      foreach (msg in ui.events.list()) {
        if (!msg.open) continue
        if (msg.id != current) {
          clearReport()
          current = msg.id
          println($"RomeClassicHD report: id={msg.id} event={msg.event} screen={sw(100)}x{sh(100)}")
          if (msg.event != "building_completed" || msg.title != "Construction Complete")
            return hidden
          let cid = ::game.localFaction()?.cultureId
          file = resolveReport(cid, msg.body ?? "")
          if (file == null) return hidden
          // The shorter English Egyptian and Eastern introductions use one fewer line.
          top = (cid == 4 || cid == 5) ? 109 : 121
          picture = Picture($"ui_hd/romeclassichd/buildings/{file}.png")
          let ticket = serial
          gui_scene.setTimeout(0.35, function() {
            if (serial == ticket && current != null) ready = true
          })
          println($"RomeClassicHD report: {file} armed id={current}")
        }
        if (!ready || sw(100) <= 0 || sh(100) <= 0) return hidden
        if (ui.buildingScroll() != null || ui.unitScroll() != null) return hidden
        if (closing || msg.needsInput) return hidden
        // The settlement request has its own zoom button. REX unregisters
        // it at roll-up start, while msg.open remains true for 250 ms.
        // Keep the native click so REX opens the correct city and can
        // reinstate this same report when the settlement scroll closes.
        let locate = ui.element("message_zoom_button")
        if (locate != null && !locateSeen) {
          locateSeen = true
          println($"RomeClassicHD report: locate registered id={current}")
        }
        if ((locateSeen && locate == null) || ui.settlementScroll() != null) {
          if (shown) {
            shown = false
            println($"RomeClassicHD report: locate hide id={current}")
          }
          return hidden
        }
        let rect = frame(331,top,361,163)
        icon = msg
        active = true
        if (!shown) {
          shown = true
          println($"RomeClassicHD report: requested {file} id={current} frame={rect.pos[0]},{rect.pos[1]},{rect.size[0]},{rect.size[1]}")
        }
        // Native art samples half a logical pixel earlier than the HD image.
        // Clip inside the bevel so the original edge stays fixed during the swap.
        let sx = sw(100)/1024.0
        let sy = sh(100)/768.0
        let ix = (sx+0.5).tointeger()
        let iy = (sy+0.5).tointeger()
        content = {image=picture, opacity=1.0, size=rect.size,
                   pos=[-ix-sx*0.5,-iy-sy*0.5]}
        return {opacity=1.0, pos=[rect.pos[0]+ix,rect.pos[1]+iy],
                size=[rect.size[0]-2*ix,rect.size[1]-2*iy]}
      }
    } catch (e) {
      failed = true
      println($"RomeClassicHD report: native fallback {e}")
    }
    return clearReport()
  }
  println("RomeClassicHD report: single construction reports ready")
  return {
    size = [sw(100),sh(100)]
    behavior = Behaviors.RtPropUpdate
    rtRecalcLayout = true
    update = @() {size=[sw(100),sh(100)]}
    children = [
      {
        clipChildren = true
        children = [{rendObj=ROBJ_IMAGE, size=[0,0], opacity=0.0,
                     behavior=Behaviors.RtPropUpdate, rtRecalcLayout=true,
                     update=@() content}]
        opacity = 0.0
        size = [0,0]
        behavior = Behaviors.RtPropUpdate
        rtRecalcLayout = true
        update
      },
      control("minimize",748,31,16,31.0*768/1440),
      control("seal",721,497,32,32),
      control("icon",0,0,0,0)
    ]
  }
}
