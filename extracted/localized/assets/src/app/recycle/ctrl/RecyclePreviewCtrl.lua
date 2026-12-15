local RecyclePreviewCtrl = class("RecyclePreviewCtrl")

function RecyclePreviewCtrl:ctor()
    self._tPreview_s = {}   -- 武将
    self._tPreview_t = {}   -- 宝物
    self._tPreview_t_c = {} -- 宝物碎片
    self._tPreview_deco_chip = {} -- 命格分解
    self._tPreview_deco = {} -- 命格重生
end

function RecyclePreviewCtrl:Start()
    local function Response(args)
        self:ResponseTreasureList(args[1], args[2])
    end
    DoEvent.AddListenEvent(Evt.Evt_Recycle_Preview, Response)
end

function RecyclePreviewCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Recycle_Preview)
end

function RecyclePreviewCtrl:ResponseTreasureList(vid, idx)
    local data = self:GetPreviewByVid(vid, idx)
    if data then
        DoEvent.ResponseEvent(Evt.Evt_Recycle_Preview, #data)
    else
    	local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                if RecycleMgr.SHOW_TAB.SOLIDER == idx then
                    self._tPreview_s[tonumber(vid)] = recv_data.data.itemList
                elseif RecycleMgr.SHOW_TAB.TREASURE == idx then
                    self._tPreview_t[tonumber(vid)] = recv_data.data.itemList
                elseif RecycleMgr.SHOW_TAB.CHARIOT == idx then
                    self._tPreview_t[tonumber(vid)] = recv_data.data.itemList
                elseif RecycleMgr.SHOW_TAB.Deco == idx then
                    self._tPreview_deco[tonumber(vid)] = recv_data.data.itemList
                end
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Preview, #recv_data.data.itemList)
            else
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Preview)
            end
    	end
    	
        if RecycleMgr.SHOW_TAB.TREASURE == idx then
            Network.Send_A("treasure@rebornPreview", {vid = vid}, Recv)
        elseif RecycleMgr.SHOW_TAB.SOLIDER == idx then
            Network.Send_A("hero@heroRebornPreview", {vid = vid}, Recv)
        elseif RecycleMgr.SHOW_TAB.CHARIOT == idx then
            Network.Send_A("chariot@rebornPreview", {vid = vid}, Recv)
        elseif RecycleMgr.SHOW_TAB.Deco == idx then
            Network.Send_A("set@rebornPreview", {bagVid = vid}, Recv)
        end
    end
end

function RecyclePreviewCtrl:GetPreviewByVid(vid, idx)
    print("GetPreviewByVid")
    print(idx)
    if RecycleMgr.SHOW_TAB.SOLIDER == idx then
        return self._tPreview_s[tonumber(vid)]
    elseif RecycleMgr.SHOW_TAB.TREASURE == idx then
        return self._tPreview_t[tonumber(vid)]
    elseif RecycleMgr.SHOW_TAB.TREASURECHIP == idx then
        self._tPreview_t_c[1] = RecycleMgr.treasureCtrl:GetRewards(vid)
        return self._tPreview_t_c[1]
    elseif RecycleMgr.SHOW_TAB.CHARIOTCHIP == idx then
        self._tPreview_t_c[1] = RecycleMgr.chariotListCtrl:GetRewards(vid)
        return self._tPreview_t_c[1]
    elseif RecycleMgr.SHOW_TAB.CHARIOT == idx then
        return self._tPreview_t[tonumber(vid)]
    elseif RecycleMgr.SHOW_TAB.DecoChip == idx then
        self._tPreview_deco_chip[1] = RecycleMgr.decosChipCtrl:GetReturnedItem(vid)
        return self._tPreview_deco_chip[1]
    elseif RecycleMgr.SHOW_TAB.Deco == idx then
        return self._tPreview_deco[tonumber(vid)]
    end    
end

function RecyclePreviewCtrl:RemovePreviewByVid(vid, idx)
    if RecycleMgr.SHOW_TAB.SOLIDER == idx then
        self._tPreview_s[tonumber(vid)] = nil
    elseif RecycleMgr.SHOW_TAB.TREASURE == idx then
        self._tPreview_t[tonumber(vid)] = nil
    elseif RecycleMgr.SHOW_TAB.TREASURECHIP == idx then
        self._tPreview_t_c[1] = nil
    elseif RecycleMgr.SHOW_TAB.CHARIOT == idx then
        self._tPreview_t[tonumber(vid)] = nil
    elseif RecycleMgr.SHOW_TAB.Deco == idx then
        self._tPreview_deco[tonumber(vid)] = nil
    end  
end

return RecyclePreviewCtrl