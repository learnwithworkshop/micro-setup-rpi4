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
