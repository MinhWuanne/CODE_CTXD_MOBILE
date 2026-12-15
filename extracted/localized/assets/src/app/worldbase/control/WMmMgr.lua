--世界内存管理
WMmMgr = WMmMgr or {}
WMmMgr.__name = "WMmMgr"

function WMmMgr.Init() 
end

function WMmMgr.Start()
    --内存释放游标
    WMmMgr.cursor = 0
    --内存释放回调
    WMmMgr.callback = nil
end

function WMmMgr.Free() 
    WMmMgr.cursor = 0
    WMmMgr.callback = nil
end

function WMmMgr.Over()
    WMmMgr.cursor = 0
    WMmMgr.callback = nil
end

function WMmMgr.Log()
   print(cc.Director:getInstance():getTextureCache():getCachedTextureInfo())
end

--逐帧释放内存
function WMmMgr.Update(delta)
    if WMmMgr.cursor == 0 then
        return
    end

    if WMmMgr.cursor == 1 then
        WMmMgr.cursor = 0
        WorldMgr.RemoveTimer()
        print("XP:1-销毁世界地图")
        WMapMgr.FreeRes()
        print("XP:2-销毁世界部队")
        WArmyMgr.FreeRes()
        print("XP:3-销毁事件")
        WEvtMgr.FreeRes()
        print("XP:4-销毁池子")
        WPoolMgr.FreeTargetRes()
        MakeMoreMemory(false)
        if WMmMgr.callback then
            WMmMgr.callback()
        end
        return
    end

    if WMmMgr.cursor == 50 then
        WMmMgr.cursor = 0
        MakeMoreMemory(false)
        
        WMapMgr.RestoreRes()
        WArmyMgr.LoadRes()
        WEvtMgr.LoadRes()
        WPoolMgr.LoadTargetRes()
        
        if WMmMgr.callback then
            WMmMgr.callback()
        end
        return
    end
end

--释放内存
function WMmMgr.ReleaseMemory(callback)
    WMmMgr.cursor = 1
    WMmMgr.callback = callback
end

--还原世界UI
function WMmMgr.RestoreWldUI(callback)
    WMmMgr.cursor = 50
    WMmMgr.callback = callback
end

return WMmMgr
