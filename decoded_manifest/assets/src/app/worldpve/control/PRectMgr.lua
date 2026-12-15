
PRectMgr = class("PRectMgr")
PRectMgr.__name = "PRectMgr"

function PRectMgr.Init()
    PRectMgr.rectlist   = {}
end

function PRectMgr.Free()
    PRectMgr.rectlist = {}
end

function PRectMgr.Start()
end

function PRectMgr.Over()
    PRectMgr.rectlist = {}
end

function PRectMgr.GetBorrowReturnlist()
    local borrowlist,returnlist = {},{}

    for k,data in pairs(PRectMgr.rectlist) do
        data.ltmeet = data.crmeet
        data.crmeet = PViewMgr.IsRangeInScreen(data.range)
        if data.ltmeet ~= data.crmeet then
            if data.ltmeet == false and data.crmeet == true then
                table.insert(borrowlist,k)
            end
            if data.ltmeet == true and data.crmeet == false then
                table.insert(returnlist,k)
            end
        end
    end

    return borrowlist,returnlist
end


function PRectMgr.ResetRectList()
    for k,data in pairs(PRectMgr.rectlist) do
        data.ltmeet = false
        data.crmeet = false
    end
end

function PRectMgr.AddRect(id,pos,tp)
    local size = nil
    if tp == WTag.RECT_BIG then
        size = cc.p(300,300) 
    elseif tp == WTag.RECT_MID then
        size = cc.p(280,280) 
    else
        size = cc.p(230,230)
    end
    local range  = {pos.x-size.x/2,pos.x + size.x/2, pos.y-size.y/2, pos.y + size.y/2}
    PRectMgr.rectlist[id] = {state = nil,ltmeet = false,crmeet = false,range = range}
end

function PRectMgr.Display()
    -- for k,data in pairs(PRectMgr.rectlist) do
    --     local dwrect = display.newLineDraw()
    --     dwrect:NotReleaseByParent()
    --     dwrect:ClearAll()
    --     dwrect:AddRect(cc.p(data.range[1],data.range[3]),cc.p(data.range[2],data.range[4]),cc.c4b(0, 194, 255, 255))
    --     dwrect:SetRenderLayer(1)
    --     PViewMgr.MapNd:AddChild(dwrect)
    -- end
end


