--世界上事件功能控制(通缉令)
WFuncMgr = WFuncMgr or {} 

function WFuncMgr.Init()
    WFuncMgr.isFinishXSL = false
end

function WFuncMgr.Start() 
end

function WFuncMgr.Free() 
end 

function WFuncMgr.Over()
    WFuncMgr.CloseTJLTimer()
    WFuncMgr.FreeGXTip()
    WFuncMgr.FreeTJL()
    WFuncMgr.tjl_lbtm = nil
    WFuncMgr.tjltime = 0
    WFuncMgr.isFinishXSL = false
end


function WFuncMgr.GetTJLTime()
    return WFuncMgr.tjltime or 0
end


--通缉令推送
function WFuncMgr.PushTJL(data)
    WLog("PushTJL",data)
    if data then
        if not data.hidden then
            if not WFuncMgr.tjl_root then
                WFuncMgr.tjl_root = wolf.UnitUIMgr:CreateUITemplate("world_event_xsl")
                WFuncMgr.tjl_btn  = wolf.UnitUIMgr:GetUINode(WFuncMgr.tjl_root, "btn")
                WFuncMgr.tjl_lbpg = wolf.UnitUIMgr:GetUINode(WFuncMgr.tjl_btn, "lbcnt")
                WFuncMgr.tjl_lbtm = wolf.UnitUIMgr:GetUINode(WFuncMgr.tjl_btn, "lbtime")
                MainUI.AddWorldEvents(WEvtMgr.TP.TJL,WFuncMgr.tjl_root)

                WFuncMgr.tjl_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
                    PageMgr.OpenMgr("WCatchMgr")
                end)
            end

            if WFuncMgr.timer then
                wolf.TimerMgr:GetInstance():RemoveTimer(WFuncMgr.timer)
                WFuncMgr.timer = nil
            end

            if data.update == nil then return end
            
            WFuncMgr.tjltime = data.update.escapeMsCd
            WFuncMgr.tjl_lbtm:Show()
            WFuncMgr.tjl_lbpg:SetTextStr(data.update.wantId.."/"..data.update.maxWantId)
            WFuncMgr.timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
                WFuncMgr.tjltime = WFuncMgr.tjltime - 1000
                if WFuncMgr.tjl_lbtm then
                    if WFuncMgr.tjltime > 0 then  
                        WFuncMgr.tjl_lbtm:SetTextStr(Utils.Time2MS(WFuncMgr.tjltime/1000))
                    else
                        WFuncMgr.CloseTJLTimer()
                        WFuncMgr.tjl_lbtm:Hide()
                    end
                end
            end, 1, false)
        else
            WFuncMgr.isFinishXSL = true
            WFuncMgr.FreeTJL()
        end
    end
end


function WFuncMgr.FreeTJL()
    if WFuncMgr.tjl_root then
        --1.隐藏入口
        MainUI.RemoveWorldEvents(WEvtMgr.TP.TJL)
        --2.小地图标记
        WMiniMgr.RemoveXsrwMarks()
        --3.大地图标记
        WEvtMgr.RemoveXSLs()
        --4.关闭计时器
        WFuncMgr.CloseTJLTimer()

        WFuncMgr.tjl_lbtm:LeaveParent()
        WFuncMgr.tjl_lbtm = nil

        WFuncMgr.tjl_root:LeaveParent()
        WFuncMgr.tjl_root = nil
    end
end

function WFuncMgr.IsXslWillFinsh()
    print("XSL: "..Tab2String(WFuncMgr.isFinishXSL))
    return WFuncMgr.isFinishXSL
end

function WFuncMgr.CloseTJLTimer()
    if WFuncMgr.timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(WFuncMgr.timer)
        WFuncMgr.timer = nil
    end
end

--释放功勛軟性提示
function WFuncMgr.FreeGXTip()
    if WFuncMgr.GXTip then
        WFuncMgr.GXTip = nil
    end
end

--功勛軟性提示
function WFuncMgr.LevelUpdate()
    MissionBar.ShowSoftGuide()
    RedPointMgr.CheckCaptialRp()
    WKfyzMgr.UpdateUnlock()
end

--当新手引导事件
function WFuncMgr.OnGuideShow()
    MissionBar.CloseSoftGuide()
    WFogMgr.CloseSoftGuide()
    WRydMgr.FreeList()
end


