CrossShot = {}

function CrossShot.Init(  )
    CrossShot.type = -1
    CrossShot.datas = {}
    CrossShot.view = require("src.app.crossShot.view.CrossShotView").new()
    CrossShot.dataMgr = require("src.app.crossShot.data.CrossShotData").new()
    CrossShot.queMgr = require "src.app.crossShot.data.CrossNetWorkQue"
    CrossShot.Hide()
end

function CrossShot.Free( )
    CrossShot.StopShot()
    if CrossShot.view then
        CrossShot.view:Over()
        CrossShot.dataMgr:Over()
        CrossShot.queMgr.Clear()
        CrossShot.networkQueue = CrossShot.queMgr.ClearNetWorkQue()
		CrossShot.queMgr = nil
        CrossShot.netId = -1
		CrossShot.view = nil
    end
    CrossShot.type = -1
    CrossShot.datas = {}
end

function CrossShot.Clear( )
    if CrossShot.view then
        CrossShot.dataMgr:Clear()
        CrossShot.view:Clear()
        CrossShot.Hide()
        CrossShot.type = -1
    end
end

function CrossShot.Activity( type, reference )
    -- if CrossShot.type == type then
    --     CrossShot.Show()
    --     return
    -- end
    CrossShot.Clear()
    CrossShot.type = type
    CrossShot.SetReferencePoint(reference or 8)
    CrossShot.Show()
    CrossShot.networkQueue,CrossShot.netId = CrossShot.queMgr.GetNetWorkQue()
    local requestDatas = {name = "getBarrageList",type = CrossShot.type}
    CrossShot.dataMgr:SetRequestParams(requestDatas)
    CrossShot.networkQueue[#CrossShot.networkQueue + 1] = function ( ... )
        local datas = CrossShot.dataMgr:GetMsgList()
        if datas then
            CrossShot.StartShot( datas )
        end
    end
    CrossShot.dataMgr:LoadMsgList(CrossShot.netId)
end

function CrossShot.Show(  )
    if CrossShot.view then
        CrossShot.view:Show()
    end
end

function CrossShot.Hide( )
    if CrossShot.view then
        CrossShot.view:Hide()
    end
end

function CrossShot.SetReferencePoint(reference)
    if CrossShot.view then
        CrossShot.view:SetReferencePoint(reference)
    end
end

function CrossShot.StartShot( datas )
    if CrossShot.view then
        CrossShot.view:StartShot(datas)
        CrossShot.Show()
    end
end

function CrossShot.StopShot( )
    if CrossShot.view then
        CrossShot.view:StopShot()
    end
end
--[[
       data forceId [1]
     +pic [http://wx.qlogo.cn/mmopen/g3MonUZtNHkdmzicIlibx6iaFqAc56vxLSUfpb6n5WKSYVY0ChQKkiaJSgQ1dZuTOgvLLrhJbERQQ4eMsv84eavHiaiceqxibJxCfHe/96]
     +contend [FUNCS]
     +id [135]
     +type [1]
     +time [1504172747131]
     +serverName [o8888]
     +playerName [凤雏巴星文]  
]]
function CrossShot.RecvPushShotMsg( msg )
    if CrossShot.view then
        local data = {}
        data.name = msg.serverName.."-"..msg.playerName
        data.content = msg.contend
        local insert = false
        if msg.playerName == PlayerData.name then
            insert = true
        end
        CrossShot.view:AddMsgItem(data)
        CrossShot.view:AddShot(data,insert)
    end
end


function CrossShot.SendShotMsg( content )
    local requestDatas = {name = "sendBarrage",type = CrossShot.type , contend = content}
    CrossShot.dataMgr:SetRequestParams(requestDatas)
    CrossShot.networkQueue[#CrossShot.networkQueue + 1] = function ( ... )
        local datas = CrossShot.dataMgr:GetNewMsg()
        if datas then
            MessageInfo.ShowMsgError("world_info_sendok")
            CrossShot.view:ClearEdit()
        end
    end
    CrossShot.dataMgr:SendShotMsg(CrossShot.netId)
end

function CrossShot.PopDetailView(  )
    if CrossShot.view then
        CrossShot.view:PopDetailView()
    end
end

function CrossShot.PushDetailView(  )
    if CrossShot.view then
        CrossShot.view:PushDetailView()
    end
end

function CrossShot.CheckNetId( net_id )
    return CrossShot.netId == net_id
end

function CrossShot.NetWorkDidEnd( net_id )
    if not CrossShot.CheckNetId(net_id) then
        return
    end

    if CrossShot.networkQueue[1] then
        local operate = CrossShot.networkQueue[1]
        table.remove(CrossShot.networkQueue,1)
        operate()
    end
end

