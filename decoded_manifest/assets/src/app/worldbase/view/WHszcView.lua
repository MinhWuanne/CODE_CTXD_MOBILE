--护送战车View
WHszcView = class("WHszcView")

function WHszcView:ctor()
    local path = "Data/Art/DragonBones/world/jiaodiquan/jiaodiquan.xml"
    self.node = display.newNode()
    self.node:NotReleaseByParent()

    --1.标记
    self.ivmark = display.newDragonBones()
    self.ivmark:SetFileInfo(path)
    self.ivmark:SetResData("jiaodiquan/jiaodiquan")
    self.ivmark:SetAnchorPoint(cc.p(0.5, 0.5))
    self.ivmark:SetLocalPos(cc.p(0,12))
    self.ivmark:SetRenderLayer(1)
    self.node:AddChild(self.ivmark)

    --2.战车
    self.hero = display.newAction()
    self.hero:SetAnchorPoint(cc.p(0, 0))
    self.hero:SetLocalPos(cc.p(0,0))
    self.hero:SetRenderLayer(2)
    self.node:AddChild(self.hero)

    --3.tips
    self.tips = wolf.UnitUIMgr:CreateUITemplate("world_hsrw_tips")
    self.tips:SetRenderLayer(10)
    self.tips:SetLocalPos(cc.p(0,90))
    self.tips:Hide()
    self.node:AddChild(self.tips)

    self.pntip1   = wolf.UnitUIMgr:GetUINode(self.tips, "tip1")
    self.pntip2   = wolf.UnitUIMgr:GetUINode(self.tips, "tip2")
    self.pntip3   = wolf.UnitUIMgr:GetUINode(self.tips, "tip3")

    self.lbtime1  = wolf.UnitUIMgr:GetUINode(self.pntip1, "lbtime")
    self.lbtime3  = wolf.UnitUIMgr:GetUINode(self.pntip3, "lbtime")
end

function WHszcView:SetParent(parent)
    self.ivmark:Stop()
    self.ivmark:Hide()
    parent:AddChild(self.node)   
end

function WHszcView:LeaveParent()
    if self.tips then
        self.tips:Hide()
    end
    if self.ivmark then
        self.ivmark:Stop()
        self.ivmark:Hide()
        self.ivmark:RemoveAllAction()
    end
   
    if self.node then
        self.node:LeaveParent()
    end
end

--更新数据
function WHszcView:UpdateData(data)
    local state = data.state == WTag.UNIT_MOVE and WHszcModel.MOVE or WHszcModel.IDLE
    self.hero:SetFileInfo(WResMgr.GetHeroActionFile(data.pic))
    self:SetHeroAction(data.dir,state)

    if data.select then
        self:SelectHero(data.select)
    end
end

--更新部队位置(pos:本地坐标)
function WHszcView:UpdatePos(pos)
    self.node:SetLocalPos(pos)
end 

--获取部队位置
function WHszcView:GetLocalPos()
    return self.hero:GetWorldPos()
end

--选中部队
function WHszcView:SelectHero(isselect)
    self.ivmark:Stop()
    self.ivmark:SetVisible(isselect)
    if isselect == true then
        self.ivmark:Play()
    end
end

--获取部队矩形
function WHszcView:GetRect()
    local pos = self.hero:GetLocalPos()
    return {x = pos.x-30, y = pos.y-30, width = 60, height = 60}
end

--设置战车状态(移动|等待)
function WHszcView:SetHeroAction(dir, state)
    if dir == 0 then return end
    --获取战车的动作名称(方向,状态)
    local function GetHeroAct(dir, state)
        --东北
        if dir == 1 then
            self.hero:SetLocalScale(cc.p(1,1))
            return state.."_1"
        end
        --西北
        if dir == 3 then
            self.hero:SetLocalScale(cc.p(-1,1))
            return state.."_1"
        end
        --西南
        if dir == 5 then
            self.hero:SetLocalScale(cc.p(1,1))
            return state.."_5"
        end
        --西北
        if dir == 7 then
            self.hero:SetLocalScale(cc.p(-1,1))
            return state.."_5"
        end    
    end
    print("WAY ACTION: "..dir.."   "..state.."  "..GetHeroAct(dir, state))
    self.hero:SetAction(GetHeroAct(dir, state))
    self.hero:Play()
end

function WHszcView:Free()
    if self.node then
        self.node:LeaveParent()
        self.node:UnActive()
        self.node = nil
    end
end

function WHszcView:SetVisible(state)
    self.ivmark:Stop()
    self.node:SetVisible(state)
    if state then
        self.ivmark:Play()
    end
end

function WHszcView:SetHeroLight(isred)
    self.ivmark:Stop()
    if isred then
        self.ivmark:SetResData("jiaodiquan-red/jiaodiquan")
    else
        self.ivmark:SetResData("jiaodiquan/jiaodiquan")
    end
    self.ivmark:Play()
end
 
function WHszcView:UpdateTime(tp,time)
    if tp == 1 then
        self.lbtime1:SetTextStr(time)
    end
    if tp == 3 then
        self.lbtime3:SetTextStr(time)
    end
end

function WHszcView:SetIdelMsg(tp)
    if tp == 0 then
        self.tips:Hide()
        return
    end
    if tp == 1 then
        self.pntip1:Show()
        self.pntip2:Hide()
        self.pntip3:Hide()
    end
    if tp == 2 then
        self.pntip1:Hide()
        self.pntip2:Show()
        self.pntip3:Hide()
    end
    if tp == 3 then
        self.pntip1:Hide()
        self.pntip2:Hide()
        self.pntip3:Show()
    end
    self.tips:Show()
end
