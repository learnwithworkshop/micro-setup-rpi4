# micro-setup-rpi4

> **Raspberry Pi 4 (Kali Linux 64-bit) pe Micro Editor ka poora setup — ek script mein!**


## Yeh Kya Hai?

Nano se frustrated ho? Vim seekhna nahi chahte?  
**Micro editor** ek modern terminal-based text editor hai — `Ctrl+S` se save hota hai, bilkul normal editors ki tarah.

Yeh repo ek **single automation script** provide karta hai jo RPi4 Kali Linux 64-bit pe micro ka poora setup karta hai — installation se lekar F5 Python/Rust runner tak.

---

## Features

- ✅ Architecture auto-detect (`aarch64` verify karta hai)
- ✅ Micro v2.0.15 install (`linux-arm64` binary)
- ✅ Clipboard support (`xclip` + `xsel`)
- ✅ Developer config (`monokai` theme, ruler, autoindent)
- ✅ F5 se Python/Rust code directly run karo
- ✅ `filemanager` plugin (file tree inside micro)
- ✅ Final verification aur quick test

---

## System Requirements

| Requirement  |           Value               |
|--------------|-------------------------------|
| Board        | Raspberry Pi 4                |
|----------------------------------------------|
| OS           | Kali Linux 64-bit (Rolling)   |
|----------------------------------------------|
| Architecture | `aarch64`                     |
|----------------------------------------------|
| User         | Sudo access wala koi bhi user |
|----------------------------------------------|

---

## Quick Start

```bash
# 1. Script download karo
curl -O https://raw.githubusercontent.com/learnwithworkshop/micro-setup-rpi4/main/setup-micro.sh

# 2. Executable banao
chmod +x setup-micro.sh

# 3. Run karo
./setup-micro.sh
```

Bas! Script sab kuch khud kar legi. 🎉

---

## Script Kya Kya Karta Hai?

| Step    |             Kaam                             |
|-------- |----------------------------------------------|
| Step 1  | System architecture verify (`aarch64` check) |
----------------------------------------------------------
| Step 2  | Micro editor install via official script     |
----------------------------------------------------------
| Step 3  | Clipboard support — `xclip` + `xsel`         |
----------------------------------------------------------
| Step 4  | Config directory setup                       |
----------------------------------------------------------
| Step 5  | `settings.json` — dev-friendly configuration |
----------------------------------------------------------
| Step 6  | `bindings.json` — F5 key bind                |
----------------------------------------------------------
| Step 7  | `init.lua` — Python + Rust F5 runner         |
----------------------------------------------------------
| Step 8  | `filemanager` plugin install                 |
----------------------------------------------------------
| Step 9  | Final verification                           |
----------------------------------------------------------
| Step 10 | Quick Python test run                        |
----------------------------------------------------------

---

## Configs

Agar sirf config files chahiye (script nahi), yeh manually copy kar sakte ho:

### `~/.config/micro/settings.json`
```json
{
    "colorscheme": "monokai",
    "tabsize": 4,
    "tabstospaces": true,
    "autoindent": true,
    "ruler": true,
    "mouse": true,
    "hlsearch": true,
    "syntax": true
}
```

### `~/.config/micro/bindings.json`
```json
{
    "F5": "lua:initlua.runCode"
}
```

### `~/.config/micro/init.lua`
```lua
local micro = import("micro")
local shell = import("micro/shell")

function runCode()
    local buf = micro.CurPane().Buf
    local filename = buf.Path
    local ext = filename:match("^.+%.(.+)$")

    if ext == "py" then
        shell.RunInteractiveShell("python3 " .. filename, true, false)
    elseif ext == "rs" then
        shell.RunInteractiveShell("rustc " .. filename .. " -o /tmp/rs_out && /tmp/rs_out", true, false)
    else
        micro.InfoBar():Error("F5: Sirf .py aur .rs files support hain!")
    end
end
```

---

## Kaam Ki Shortcuts

|   Kaam              | Shortcut |
|---------------------|----------|
| Save                | `Ctrl+S` |
|---------------------|----------|
| Quit                | `Ctrl+Q` |
|---------------------|----------|
| Undo                | `Ctrl+Z` |
|---------------------|----------|
| Redo                | `Ctrl+Y` |
|---------------------|----------|
| Find                | `Ctrl+F` |
|---------------------|----------|
| Find & Replace      | `Ctrl+H` |
|---------------------|----------|
| Cut line            | `Ctrl+K` |
|---------------------|----------|
| Comment toggle      | `Ctrl+/` |
|---------------------|----------|
| Command mode        | `Ctrl+E` |
|---------------------|----------|---------------|
| File manager        | `Ctrl+E` → `filemanager` |
|---------------------|----------|---------------|
| **Python/Rust run** | **`F5`** |
|--------------------------------|

---

## Real Errors Jo Setup Mein Aayi

> *Yeh errors real setup ke dauran aayi — article mein bhi documented hain.*

**Error 1 — `linter` plugin unknown:**
```
$ micro -plugin install linter
Unknown plugin "linter"
```
**Fix:** Linter micro v2+ mein built-in hai — alag install karne ki zaroorat nahi!

**Error 2 — `init.lua` Lua Error:**
```
Lua Error: initlua.runCode does not exist
Press enter to continue
```
**Fix:** Yeh tab aata hai jab `bindings.json` mein F5 set ho but `init.lua` abhi empty ho. Enter dabao — file khulegi, content paste karo, save karo. Done!

---

## Article

Is setup ka poora step-by-step walkthrough yahan padho:  
📖 **[Micro Editor RPi4 pe Setup Karo — Medium](https://medium.com/@learnwithworkshop)**

---

## Author

**mangal_dev** — [@learnwithworkshop](https://github.com/learnwithworkshop)  


---

## License

MIT — freely use karo, modify karo, share karo.
