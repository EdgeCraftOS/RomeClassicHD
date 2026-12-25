// Loaded by the base script/main.nut module scan. Preserve other tools.
let { hud } = require("game.ui")
local tools = null
try { tools = ::uiTools }
catch (_) { ::uiTools <- {}; tools = ::uiTools }

tools.romeField <- { module = "ui.rome_field", ctl = {} }
tools.romeSummary <- { module = "ui.rome_summary", ctl = {} }
tools.romeUnits <- { module = "ui.rome_units", ctl = {} }
tools.romeWonders <- { module = "ui.rome_wonders", ctl = {} }
tools.romeBuildings <- { module = "ui.rome_buildings", ctl = {} }
tools.romePrebattle <- { module = "ui.rome_prebattle", ctl = {} }
tools.romeReportProbe <- { module = "ui.rome_report_probe", ctl = {} }
hud.keepScene(true)
println("RomeClassicHD: visual overlays registered")
