# Load this script ONCE in the Vivado GUI Tcl Console:
# source C:/path/to/vivado_gui_bridge.tcl
# It opens a localhost-only socket listener for the Python bridge.

if {[info exists ::rv321_bridge_server]} {
    catch {close $::rv321_bridge_server}
}
proc ::rv321_bridge_accept {sock addr port} {
    fconfigure $sock -buffering line -blocking 0
    fileevent $sock readable [list ::rv321_bridge_read $sock]
}
proc ::rv321_bridge_read {sock} {
    if {[eof $sock]} {
        catch {fileevent $sock readable {}}
        catch {close $sock}
        return
    }
    if {[gets $sock command] < 0} { return }
    set command [string trim $command]
    if {$command ne "RUN_SIM"} {
        puts $sock "ERROR: unsupported command"
        catch {close $sock}
        return
    }
    puts "\n[clock format [clock seconds]] RV321 website requested a simulation."
    puts "Refreshing simulation so the updated program.mem is read..."
    set rc [catch {
        catch {close_sim}
        launch_simulation
        run all
    } result opts]
    if {$rc} {
        puts "RV321 bridge simulation error: $result"
        puts $sock "ERROR: $result"
    } else {
        puts "RV321 bridge: simulation command completed."
        puts $sock "OK: simulation launched"
    }
    catch {flush $sock}
    catch {close $sock}
}
set ::rv321_bridge_server [socket -server ::rv321_bridge_accept -myaddr 127.0.0.1 8766]
puts "RV321 Vivado bridge listening on 127.0.0.1:8766"
puts "Use the website's Update program.mem & Run Simulation button."
