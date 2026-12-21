// Expose native speech and its border without changing image coordinates.
// The portrait mirror is independent. This layer never handles input.
let { sw, sh } = require("daRg")
let { Behaviors } = require("ui.lib")
let ui = require("game.ui")

return function(withFrame) {
  let hidden = {opacity=0.0,size=[0,0]}
  local frame = hidden
  local last = null
  let regions = []
  function note(message) {
    if (message != last) println($"RomeClassicHD advisor speech: {message}")
    last = message
  }
  function split(b) {
    if (b == null || b?.visible == false || b?.visible == 0) return false
    let l = b.screenX
    let t = b.screenY
    let w = b.screenWidth
    let h = b.screenHeight
    let r = l+w
    let bottom = t+h
    let x = frame.pos[0]
    let y = frame.pos[1]
    let endX = x+frame.size[0]
    let endY = y+frame.size[1]
    if (w<=0 || h<=0 || r<=x || bottom<=y || l>=endX || t>=endY) return false
    note($"bounds={l},{t},{w},{h}")
    function add(a,c,d,e) {
      let left = a>x ? a : x
      let top = c>y ? c : y
      let right = d<endX ? d : endX
      let low = e<endY ? e : endY
      if (right>left && low>top)
        regions.append({opacity=1.0,pos=[left,top],size=[right-left,low-top]})
    }
    function sides(a,c,inset) {
      add(x,a,l+inset,c)
      add(r-inset,a,endX,c)
    }
    add(x,y,endX,t)
    add(x,bottom,endX,endY)
    // The native speech corners are 16 UI pixels. Keep the outside
    // corners covered by HD art, including during a scroll transition.
    let sx = sw(100)/1024.0
    let sy = sh(100)/768.0
    local prev = 0
    if (w>=32*sx && h>=32*sy) {
      foreach (step in [[2,9],[5,5],[9,2]]) {
        let next = (step[0]*sy+0.5).tointeger()
        let inset = (step[1]*sx+0.5).tointeger()
        sides(t+prev,t+next,inset)
        sides(bottom-next,bottom-prev,inset)
        prev = next
      }
    }
    sides(t+prev,bottom-prev,0)
    return true
  }
  function region(i) {
    local content = hidden
    return {
      clipChildren=true, size=[0,0], behavior=Behaviors.RtPropUpdate, rtRecalcLayout=true
      update=function() {
        content = hidden
        if (i>=regions.len()) return hidden
        let box = regions[i]
        content = {opacity=1.0,image=frame.image,size=frame.size,
          pos=[frame.pos[0]-box.pos[0],frame.pos[1]-box.pos[1]]}
        return box
      }
      children = {
        rendObj=ROBJ_IMAGE, size=[0,0], behavior=Behaviors.RtPropUpdate,
        rtRecalcLayout=true, update=@() content
      }
    }
  }
  let layers = []
  for (local i=0; i<16; i++) layers.append(region(i))
  return {
    behavior=Behaviors.RtPropUpdate
    update=function() {
      regions.clear()
      frame = withFrame()
      if (frame.opacity==0) { last=null; return hidden }
      try {
        if (split(ui.element("advisor_speech_bubble"))) return {opacity=1.0}
        note("no overlap")
      } catch (e) {
        regions.clear()
        note($"lookup failed {e}")
      }
      regions.append({opacity=1.0,pos=frame.pos,size=frame.size})
      return {opacity=1.0}
    }
    children=layers
  }
}
