WHzdtView = class("WHzdtView")

--战报中的势力图view
local parm = {
   W = 260,H = 170,
   --1.魏 2.蜀 3.吴 4.蛮 5.黄
   Color = {"55,125,189,153","255,21,32,120","101,209,32,140","108,75,145,102","227,161,5,102"}
}

local function GetMZForce(areaId,ower)
    if areaId == 370 then
        return 2
    end
    if areaId == 270 then
        return 1
    end
    if areaId == 170 then
        return 0
    end
    return ower
end


function WHzdtView:ctor() 
    self.rtview = wolf.UnitUIMgr:CreateUITemplate("world_map_make")
    self.rtview:NotReleaseByParent()

    self.uimap  = wolf.UnitUIMgr:GetUINode(self.rtview, "map")
    self.chmap  = self.uimap:GetAreaNode()

    self.dwnode = display.newDisplayTexture()
    self.dwnode:PresetColorIndexTex(parm.W, parm.H, parm.Color, CityMapColor)
    self.chmap:AddChild(self.dwnode)

    self.scale = cc.p(0,0)

    self.color= {}
    for cityid=1,629 do
        self.color[cityid] = 0
    end
end

--citylist    --城市列表
--maxfoceId   --忽略的势力
--atkareaId   --攻击城池
--defareaId   --防守城池
--size        --地图显示尺寸
function WHzdtView:DrawNationTaskMap(citylist,maxfoceId,atkareaId,defareaId,size)
    if citylist == nil or table.nums(citylist) == 0 then
        print("XP:citylist = nil,can not draw map")
        return
    end
    if maxfoceId == nil then
        print("XP:maxfoceId = nil,can not draw map")
        return
    end

    for var, item in pairs(citylist) do
        local color = GetMZForce(item.areaId,item.forceId-1) 
        color = (color < 0 or color > 4) and 4  or color
        self.color[item.areaId] = color
    end

    for areaId = 1,629 do
        if self.color[areaId] == nil then
            self.color[areaId] = GetMZForce(areaId,maxfoceId-1) 
        end
    end
    self.dwnode:RunColorIndexTex(self.color)
    self.dwnode:SetAnchorPoint(cc.p(0, 0))
    self.dwnode:SetLocalPos(cc.p(0, 0))

    if atkareaId ~= nil then
        self:_AddTag(atkareaId,1)
    end
    if defareaId ~= nil then
        self:_AddTag(defareaId,0)
    end

    if size ~= nil then
        self.scale = cc.p(size.width/parm.W,size.height/parm.H)
        self.rtview:SetLocalScale(self.scale)
    end
end

function WHzdtView:SetLocalPos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(pos)
    end
end

function WHzdtView:_AddTag(areaId,tp)
    local wcity  = WCityMgr.GetCityById(areaId)
    local uitask = wolf.UnitUIMgr:CreateUITemplate("world_map_task", true)
    local ivtip  = wolf.UnitUIMgr:GetUINode(uitask, "ivtip")
    local lbname = wolf.UnitUIMgr:GetUINode(uitask, "name")

    local pic,name = nil,nil
    if tp == 1 then
        pic  = "shijie_map_icon_gong"
        name = Utils.GetString("world_map_gongzhan")..wcity.data.name 
    else
        pic  = "shijie_map_icon_shou"
        name = Utils.GetString("world_map_shouwei")..wcity.data.name 
    end

    ivtip:SetImageInfo(pic)
    lbname:SetTextStr(name)

    local pos = wcity.data.pos
    uitask:SetLocalPos(cc.p(pos.x/WCoe.MAP_BIG_SML.x,pos.y/WCoe.MAP_BIG_SML.y))
    uitask:SetLocalScale(cc.p(0.25,0.25))
    self.rtview:AddChild(uitask)
end

function WHzdtView:SetParent(parent)
    if self.rtview then
        self.rtview:Show()
        parent:AddChild(self.rtview)
    end
end

function WHzdtView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:SetLocalPos(cc.p(0,0))
        self.rtview:SetLocalScale(cc.p(1,1))
        self.rtview:LeaveParent()
    end
end

function WHzdtView:Free()
    if self.rtview then
        self:LeaveParent()
        self.rtview:ClearChild()
        self.rtview:UnActive()
        self.rtview = nil
    end
end


-- use instacnce:
-- Network.Send_A("getForceMap",{}, function (eventData)
-- local recvData = Network.RecvEvt(eventData)
--     if UserDefine.MsgRecvOK == recvData.state then
--         WLog("Recv",recvData)
--         local data = recvData.data.mapInfos[1]
--         local node = WPoolMgr.BorrowHzdt(WUIMgr.UILB1)
--         node:DrawNationTaskMap(nil,data.maxForceId,101,103,cc.size(1021,700))
--     end
-- end)