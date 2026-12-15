--世界内存管理
PMmMgr = PMmMgr or {}
PMmMgr.__name = "PMmMgr"

function PMmMgr.Init() 
end

function PMmMgr.Start()
    PMmMgr.idx = 0
    --内存释放游标
    PMmMgr.cursor = 0
    --内存释放回调
    PMmMgr.callback = nil
end  

function PMmMgr.Free() 
    PMmMgr.idx = 0
    PMmMgr.cursor = 0
    PMmMgr.callback = nil
end

function PMmMgr.Over()
    PMmMgr.cursor = 0
    PMmMgr.callback = nil
    PMmMgr.idx = 0
end

function PMmMgr.Log()
   print(cc.Director:getInstance():getTextureCache():getCachedTextureInfo())
end

--逐帧释放内存
function PMmMgr.Update(delta)
    if PMmMgr.cursor == 0 then
        PMmMgr.idx = PMmMgr.idx + delta
        if PMmMgr.idx > 3 then
            if PageMgr.IsInWorldPveMgr() == true and collectgarbage("count") > 15360 then
                collectgarbage("step", 1000)
                print("XP:lua内存回收")
            end
            PMmMgr.idx = 0
        end
        return
    end

    if PMmMgr.cursor == 1 then
        PMmMgr.cursor = 0
        PMapMgr.FreeNode()
        wolf.Utility:MakeMoreMemory()
        if PMmMgr.callback then
            PMmMgr.callback()
        end
        return
    end

    if PMmMgr.cursor == 50 then
        PMmMgr.cursor = 0
        wolf.Utility:MakeMoreMemory()
        
        PMapMgr.LoadRes()
        PArmyMgr.LoadRes()
        PEvtMgr.LoadRes()
        
        if PMmMgr.callback then
            PMmMgr.callback()
        end
        return
    end
end

--释放内存
function PMmMgr.ReleaseMemory(callback)
    PMmMgr.cursor = 1
    PMmMgr.callback = callback
end

--还原世界UI
function PMmMgr.RestoreWldUI(callback)
    PMmMgr.cursor = 50
    PMmMgr.callback = callback
end

return PMmMgr
