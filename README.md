# 8086 Assembly Snake Game (DOSBox)

A 16-bit x86 NASM Assembly Snake game built for DOSBox as a Computer Organization and Assembly Language (COAL) semester project.

## Features
- **Direct Video Memory Rendering (`0xB800`):** Fast, flicker-free text-mode graphics.
- **Fixed Obstacles:** 6 static `#` hazards placed inside the arena.
- **Shrinking Play Area:** Every 30 points, the arena borders contract inward, increasing difficulty.
- **Full Game Loop:** Live score tracking (`+10` per `*` food) with instant restart (`R`) and clean DOS exit (`E`).

## How to Download and Run

1. **Download the Files**
   - Click the green **Code** button above and select **Download ZIP**, then extract the downloaded repository folder (or download `Assembly Programming Tools.zip` and `Snake_game.asm` individually).

2. **Extract Tools to the `D:\` Drive**
   - Extract `Assembly Programming Tools.zip` directly into your **`D:\`** drive so the folder path is:
     ```text
     D:\Assembly Programming Tools
     ```
   - Make sure `code.lnk`, `AFD.EXE`, and the `assemblytools` folder sit directly inside `D:\Assembly Programming Tools`.

3. **Place or Save the Code File**
   - Copy `Snake_game.asm` directly into `D:\Assembly Programming Tools` (the same folder where `code.lnk` and `AFD.EXE` are located).
   - *Alternative:* Open Notepad++ Portable inside `assemblytools`, create a new file, paste the code from `Snake_game.asm`, and save it as `Snake_game.asm` inside `D:\Assembly Programming Tools`.

4. **Launch DOSBox and Run the Game**
   - Double-click **`code.lnk`** inside `D:\Assembly Programming Tools` to open DOSBox mounted to your workspace.
   - Assemble and run the `.COM` executable with:
     ```bat
     nasm Snake_game.asm -o snake.com
     snake.com
     ```
   - *(Optional)* To inspect registers and memory step-by-step in the debugger, run:
     ```bat
     afd snake.com
     ```

## Controls
- **Arrow Keys (`Up`, `Down`, `Left`, `Right`):** Steer the snake
- **`R`:** Restart after Game Over
- **`E`:** Exit to DOS prompt
