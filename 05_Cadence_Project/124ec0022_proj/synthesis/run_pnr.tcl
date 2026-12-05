# ==============================================================================
# Cadence Innovus Full RTL-to-GDSII Physical Design Flow for pipe_cpu (45nm)
# ==============================================================================

file mkdir db reports outputs screenshots

# Helper to capture GUI screenshots as GIF and convert to PNG
proc take_shot {name {view place}} {
    catch {setDrawView $view}
    catch {fit}
    catch {redraw}
    catch {update}
    after 600
    catch {update}
    if {[catch {dumpToGIF screenshots/${name}.gif} err]} {
        puts "WARN: dumpToGIF failed for ${name}: $err"
    } else {
        catch {exec sh -c "giftopnm screenshots/${name}.gif | pnmtopng > screenshots/${name}.png"}
    }
}

# ------------------------------------------------------------------------------
# 1. Design Import & Initialization
# ------------------------------------------------------------------------------
set init_gnd_net VSS
set init_pwr_net VDD
set init_verilog ../proj/netlist.v
set init_top_cell pipe_cpu
set init_lef_file [list ../foundary/gsclib045_tech.lef ../foundary/gsclib045_macro.lef]
set init_mmmc_file mmmc.tcl

init_design

setDesignMode -process 45
setMultiCpuUsage -localCpu 4

# Open GUI window if not already visible
catch {win}
after 1000
catch {update}

# ------------------------------------------------------------------------------
# 2. Floorplanning & IO Pin Assignment
# ------------------------------------------------------------------------------
floorPlan -site CoreSite -r 1.0 0.70 10.0 10.0 10.0 10.0

# Place input pins on Left (Metal3) and output pins on Right (Metal3)
setPinAssignMode -pinEditInBatch true
editPin -pin {clk rst gpio_in_data[*]} -side Left -layer Metal3 -spreadType center -spacing 4.0
editPin -pin {gpio_out[*] gpio_direction[*] uart_tx_out} -side Right -layer Metal3 -spreadType center -spacing 4.0
setPinAssignMode -pinEditInBatch false

saveDesign db/01_floorplan.enc
take_shot 01_floorplan fplan

# ------------------------------------------------------------------------------
# 3. Power Planning (Global Nets, Core Rings, Power Mesh, Special Route)
# ------------------------------------------------------------------------------
clearGlobalNets
globalNetConnect VDD -type pgpin -pin VDD -inst * -override
globalNetConnect VSS -type pgpin -pin VSS -inst * -override
globalNetConnect VDD -type tiehi -all -override
globalNetConnect VSS -type tielo -all -override

# Power rings on Metal8 (Vertical) & Metal9 (Horizontal)
addRing -nets {VDD VSS} -type core_rings -follow core \
    -layer {top Metal9 bottom Metal9 left Metal8 right Metal8} \
    -width {top 1.5 bottom 1.5 left 1.5 right 1.5} \
    -spacing {top 1.0 bottom 1.0 left 1.0 right 1.0} \
    -offset {top 1.5 bottom 1.5 left 1.5 right 1.5} \
    -center 1

# Vertical and Horizontal Power Stripes
addStripe -nets {VDD VSS} -layer Metal8 -direction vertical \
    -width 1.0 -spacing 1.0 -set_to_set_distance 30 \
    -start_from left -start_offset 15 \
    -switch_layer_over_obs false -max_same_layer_jog_length 2 \
    -padcore_ring_top_layer_limit Metal9 -padcore_ring_bottom_layer_limit Metal1 \
    -block_ring_top_layer_limit Metal9 -block_ring_bottom_layer_limit Metal1 \
    -use_wire_group 0 -snap_wire_center_to_grid None

addStripe -nets {VDD VSS} -layer Metal9 -direction horizontal \
    -width 1.0 -spacing 1.0 -set_to_set_distance 30 \
    -start_from bottom -start_offset 15 \
    -switch_layer_over_obs false -max_same_layer_jog_length 2 \
    -padcore_ring_top_layer_limit Metal9 -padcore_ring_bottom_layer_limit Metal1 \
    -block_ring_top_layer_limit Metal9 -block_ring_bottom_layer_limit Metal1 \
    -use_wire_group 0 -snap_wire_center_to_grid None

# Followpin standard-cell power rails + ring/stripe connections
sroute -connect { blockPin padPin padRing corePin floatingStripe } \
    -layerChangeRange { Metal1(1) Metal9(9) } \
    -blockPinTarget { nearestTarget } \
    -padPinPortConnect { allPort oneGeom } \
    -padPinTarget { nearestTarget } \
    -corePinTarget { firstAfterRowEnd } \
    -floatingStripeTarget { blockring padring ring stripe ringpin blockpin followpin } \
    -allowJogging 1 \
    -crossoverViaLayerRange { Metal1(1) Metal9(9) } \
    -nets { VDD VSS } \
    -allowLayerChange 1 \
    -blockPin useLef \
    -targetViaLayerRange { Metal1(1) Metal9(9) }

saveDesign db/02_powerplan.enc
take_shot 02_powerplan fplan

# ------------------------------------------------------------------------------
# 4. Placement & Pre-CTS Optimization
# ------------------------------------------------------------------------------
setPlaceMode -fp false
place_opt_design

addTieHiLo -cell {TIEHI TIELO} -prefix LTIE
checkPlace reports/01_checkPlace.rpt
timeDesign -preCTS -outDir reports/preCTS

saveDesign db/03_placement.enc
take_shot 03_placement_physical place
take_shot 03_placement_amoeba ameba

# ------------------------------------------------------------------------------
# 5. Clock Tree Synthesis (CTS) & Post-CTS Optimization
# ------------------------------------------------------------------------------
set_ccopt_property buffer_cells {CLKBUFX2 CLKBUFX3 CLKBUFX4 CLKBUFX6 CLKBUFX8 CLKBUFX12 CLKBUFX16 CLKBUFX20}
set_ccopt_property inverter_cells {CLKINVX1 CLKINVX2 CLKINVX3 CLKINVX4 CLKINVX6 CLKINVX8 CLKINVX12 CLKINVX16 CLKINVX20}

create_ccopt_clock_tree_spec -file reports/ccopt.spec
source reports/ccopt.spec

ccopt_design

optDesign -postCTS -setup -hold

report_ccopt_clock_trees -file reports/02_cts_trees.rpt
report_ccopt_skew_groups -file reports/02_cts_skew.rpt
timeDesign -postCTS -outDir reports/postCTS
timeDesign -postCTS -hold -outDir reports/postCTS_hold

saveDesign db/04_cts.enc
take_shot 04_cts place

# ------------------------------------------------------------------------------
# 6. NanoRoute & Post-Route Optimization
# ------------------------------------------------------------------------------
setNanoRouteMode -quiet -routeTopRoutingLayer 9
setNanoRouteMode -quiet -routeBottomRoutingLayer 1
setNanoRouteMode -quiet -drouteEndIteration default
setNanoRouteMode -quiet -routeWithTimingDriven true
setNanoRouteMode -quiet -routeWithSiDriven true

routeDesign -globalDetail

setAnalysisMode -analysisType onChipVariation -cppr both
optDesign -postRoute -setup -hold

timeDesign -postRoute -outDir reports/postRoute
timeDesign -postRoute -hold -outDir reports/postRoute_hold

saveDesign db/05_routed.enc
take_shot 05_routed place

# ------------------------------------------------------------------------------
# 7. Filler Insertion & Physical/Timing Signoff
# ------------------------------------------------------------------------------
addFiller -cell {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} -prefix FILLER -fitGap

# Re-verify DRC; if minor filler/via issues arise, run ecoRoute -fix_drc
verify_drc -report reports/03_verify_drc_pre_eco.rpt
verifyConnectivity -type all -error 1000 -warning 50 -report reports/04_verify_connectivity.rpt
verifyProcessAntenna -report reports/05_verify_antenna.rpt

# Timing, Area, Power, and Summary Reports
report_area > reports/06_area.rpt
report_power > reports/07_power.rpt
report_timing -max_paths 10 -late > reports/08_timing_setup.rpt
report_timing -max_paths 10 -early > reports/09_timing_hold.rpt
summaryReport -noHtml -outfile reports/10_summary.rpt

# ------------------------------------------------------------------------------
# 8. Export Final Design & Signoff Deliverables
# ------------------------------------------------------------------------------
saveDesign db/06_final.enc
saveNetlist outputs/pipe_cpu_pnr.v
defOut -floorplan -netlist -routing outputs/pipe_cpu_pnr.def
write_sdf outputs/pipe_cpu_pnr.sdf
setExtractRCMode -engine postRoute -effortLevel medium
extractRC
rcOut -spef outputs/pipe_cpu_worst.spef -rc_corner rc_worst
rcOut -spef outputs/pipe_cpu_best.spef  -rc_corner rc_best
streamOut outputs/pipe_cpu_pnr.gds -libName DesignLib -units 2000 -mode ALL

take_shot 06_final_layout place

# Zoomed-in view of core corner/center for close-up inspection
catch {
    zoomBox 20 20 80 80
    redraw
    update
    after 500
    update
    dumpToGIF screenshots/07_final_zoom.gif
    exec sh -c "giftopnm screenshots/07_final_zoom.gif | pnmtopng > screenshots/07_final_zoom.png"
}
catch {fit}

puts "=== INNOVUS PNR FLOW COMPLETED SUCCESSFULLY ==="
exit
