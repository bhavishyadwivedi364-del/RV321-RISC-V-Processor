RV321 Assembler -> Vivado GUI bridge (Windows)

FILES
- rv321_assembler_vivado.html: updated assembler website with connection buttons
- vivado_bridge.py: local HTTP bridge; writes program.mem and asks Vivado GUI to simulate
- vivado_gui_bridge.tcl: load once in Vivado Tcl Console to receive the Run command

SETUP
1. Close nothing yet; make a backup of your Vivado project.
2. Open vivado_bridge.py in Notepad and verify PROGRAM_MEM points to the exact program.mem shown in Vivado Sources.
   The default path is inferred from your screenshot and may need changing.
3. Start the bridge:
   - Install Python 3 if needed.
   - Open Command Prompt in this folder.
   - Run: py vivado_bridge.py
   Keep the terminal open.
4. In the Vivado GUI, click inside Tcl Console and run:
   source C:/FULL/PATH/TO/THIS/FOLDER/vivado_gui_bridge.tcl
   Replace the path with the actual full path. Use forward slashes.
5. Open rv321_assembler_vivado.html in your browser.
6. Assemble your program, click Test connection, then click Update program.mem & Run Simulation.

IMPORTANT
- The bridge binds only to 127.0.0.1 and should only be used on your own PC.
- The Python bridge creates program.mem.backup before replacing an existing program.mem.
- The Tcl listener uses port 8766; the website connector uses port 8765. If blocked, check Windows Firewall.
- The Tcl script closes and relaunches the simulation so the memory file can be reread. Vivado project versions/settings can affect whether close_sim/launch_simulation work as expected.
- Your testbench ends with $finish, so run all executes until the testbench finishes.
- If the exact program.mem path differs, correct PROGRAM_MEM before sending code.
- Do not run a program with an infinite loop if your testbench uses run all without a time limit; consider adding a timeout or use run 10 us.
