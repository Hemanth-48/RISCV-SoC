restoreDesign db/06_final.enc.dat pipe_cpu

catch {win}
after 1000
catch {update}

setExtractRCMode -engine postRoute -effortLevel medium
extractRC
rcOut -spef outputs/pipe_cpu_worst.spef -rc_corner rc_worst
rcOut -spef outputs/pipe_cpu_best.spef  -rc_corner rc_best
streamOut outputs/pipe_cpu_pnr.gds -libName DesignLib -units 2000 -mode ALL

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

take_shot 06_final_layout place
take_shot 08_final_amoeba ameba

catch {
    setDrawView place
    zoomBox 40 40 120 120
    redraw
    update
    after 500
    update
    dumpToGIF screenshots/07_final_zoom.gif
    exec sh -c "giftopnm screenshots/07_final_zoom.gif | pnmtopng > screenshots/07_final_zoom.png"
}
catch {fit}

puts "=== EXPORTS AND FINAL SCREENSHOTS COMPLETED ==="
exit
