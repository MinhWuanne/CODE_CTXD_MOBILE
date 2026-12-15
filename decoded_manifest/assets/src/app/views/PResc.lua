PResc = PResc or {}
PResc.__name = "PResc"

PResc.CURSOR_NUL = 0
PResc.CURSOR_ONE = 1
PResc.CURSOR_WLD = 100


function PResc.Init() 
end

function PResc.Start()
    PResc.cursor = 0
    PResc.callback = nil
end  

function PResc.Free() 
    PResc.cursor = 0
    PResc.callback = nil
end

function PResc.Over()
    PResc.cursor = 0
    PResc.callback = nil
end

function PResc.Update(delta)
    if PResc.cursor == PResc.CURSOR_NUL then 
        return 
    end

    if PResc.cursor == PResc.CURSOR_ONE then
        print("XP:PResc-WMmMgr.MakeMoreMemory")
        PResc.cursor = PResc.CURSOR_NUL
        Waiting.Show()
        MakeMoreMemory(false)
        if PResc.callback then PResc.callback() end
        Waiting.Hide()
        return
    end

    if PResc.cursor == PResc.CURSOR_WLD then 
        print("XP:PResc-WMmMgr.ReleaseMemory")
        PResc.cursor = PResc.CURSOR_NUL
        WMmMgr.ReleaseMemory(PResc.callback)
        return
    end
end

function PResc.FreeMemory(callback,pagename,force)
    if force == true then
        PResc.cursor = PResc.CURSOR_ONE
    else
        if pagename == "WorldMgr" then
            PResc.cursor = PResc.CURSOR_WLD
        else
            PResc.cursor = PResc.CURSOR_ONE
        end
    end
    PResc.callback = callback
end

return PResc
