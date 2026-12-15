--精灵幻影-官员令的特效精灵
WSpriteView = class("WSpriteView")

function WSpriteView:ctor()
    self.uilist = {}
    --1.背景
    self.eft = display.newDragonBones()
    self.eft:SetFileInfo("Data/Art/DragonBones/fanghuanying/fanghuanying.xml")
    self.eft:SetResData("fanghuanying/fanghuanying")
    table.insert(self.uilist,self.eft)

    --2.背景
    self.hero = display.newAction()
    self.hero:NotReleaseByParent()
    self.hero:SetAnchorPoint(cc.p(0, 0))
    self.hero:SetLocalAlpha(0)
    table.insert(self.uilist,self.hero)

    --3.背景
    self.ivbg = display.newScale9()
    self.ivbg:NotReleaseByParent()
    self.ivbg:SetFileInfo("Data/Art/UI_new/ui_city.plist")
    self.ivbg:SetFrame("world_city_name",{x = 30, y = 0, w = 40, h = 34})
    self.ivbg:SetContentSize(cc.p(120,25))
    self.ivbg:SetAnchorPoint(cc.p(0.5,0))
    self.ivbg:SetLocalPos(cc.p(0,80))
    self.hero:AddChild(self.ivbg)

    --4.名字
    self.name = display.newText()
    self.name:NotReleaseByParent()
    self.name:SetAnchorPoint(cc.p(0.5,0))
    self.name:SetLocalPos(cc.p(0,93))
    self.hero:AddChild(self.name)
end

function WSpriteView:Play(fmpos,topos,data,id,cb)
    local pos = cc.pSub(topos, fmpos)
    local dir = Utils.GetDir(pos.x, pos.y)
    self:UpdateName(data,dir)
    self:SetHeroAction(dir,"idle",false)
    self.hero:SetLocalPos(fmpos)
    self.eft:SetLocalPos(fmpos)
    self.eft:Play("fanghuanying/fanghuanying")

    self.hero:SetLocalAlpha(100)
    local action = wolf.DoFadeTo:Create(0.6, 255)
    self.hero:RunAction(action)
    action:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        self.hero:SetFileInfo(WResMgr.GetHeroActionFile(data.mainGeneralPic))

        self:SetHeroAction(dir,"run",false)
        local action = wolf.DoMoveTo:Create(1,topos)
        self.hero:RunAction(action)
        action:AddEventLua(Evt.Evt_Core_DoAction_Over,function()
            if cb then cb(id) end
        end)
    end)
end

function WSpriteView:UpdateName(data,dir)
    local attr  = self.name:GetTextData()
    attr:SetFontSize(20)
    attr:SetFontTemplate("new_talk2")

    attr:SetText(Utils.GetString(data.playerName))
    self.name:SetText(attr)

    local scale = (dir == 3 or dir == 7) and -1 or 1
    self.name:SetLocalScale(cc.p(scale,1))
end

--设置英雄状态(移动|等待)
function WSpriteView:SetHeroAction(dir, state)
    if dir == 0 then return end
    --获取英雄的动作名称(方向,状态)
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
    self.hero:SetAction(GetHeroAct(dir, state))
    self.hero:Play()
end

function WSpriteView:SetParent(parent)
    for k,node in ipairs(self.uilist) do
        WViewMgr.EfNd:AddChild(node)
    end
end

function WSpriteView:LeaveParent()
    for k,node in ipairs(self.uilist) do
        node:LeaveParent()
        if k == 2 then
            node:RemoveAllAction()
        end
    end
end

function WSpriteView:Free()
    if self.ivbg then
        self.ivbg:LeaveParent()
        self.ivbg:UnActive()
        self.ivbg = nil
    end
    if self.name then
        self.name:LeaveParent()
        self.name:UnActive()
        self.name = nil
    end
    for k,node in ipairs(self.uilist) do
        node:LeaveParent()
        node:UnActive()
    end
    self.uilist = {}
end




--借出精灵
function WPoolMgr.BorrowSprite()
    if #WPoolMgr.spritepool > 0 then
        local spriteview = table.remove(WPoolMgr.spritepool)
        spriteview:SetParent()
        print("借出精灵,剩余:"..#WPoolMgr.spritepool)
        return spriteview
    else
        table.insert(WPoolMgr.spritepool,WSpriteView.new())
        return WPoolMgr.BorrowSprite()
    end
end

--归还精灵
function WPoolMgr.ReturnSprite(spriteview)
    if spriteview then
        spriteview:LeaveParent()
        table.insert(WPoolMgr.spritepool, spriteview)
        print("归还精灵,剩余:"..#WPoolMgr.spritepool)
    end
end