--剧情
local StoryItem = class("StoryItem")


function StoryItem:ctor(cfg)
	--基础属性
	--剧情ID
	self.id  	= tonumber(cfg.id)
	--文本ID
	self.idx 	= cfg.index
	--名字(type == 1 or "")
	self.name 	= cfg.name
	--头像
	self.cid    = cfg.pic
	--类型
	self.type   = tonumber(cfg.type)
	--效果(outself动作)
	self.eft    = cfg.effect
	--事件
	self.evt    = cfg.event
	--自定(self动作)
	self.args   = cfg.args
	--位置(左1,中2,右3)
	self.pos    = tonumber(cfg.pos)
	--标题
	self.tt     = cfg.title
	--动作
	self.act    = cfg.action
	--背景
	self.rtbg   = cfg.rtbg 
	--状态
	self.state  = tonumber(cfg.state)
	--特效
	self.effect = cfg.effect
	--音效
	self.sound  = cfg.sound
	--扩展属性
	--显示
	self.stt    = false
	--内容
	self.ctn    = string.format(Utils.GetString("juqing_"..cfg.index))
end

--打开
function StoryItem:Show()
	MainUI.SetUIVisible(false)
    ChatMgr.HideWidgetMini()
	StoryMgr.view.Show(self,callback)
	self.stt = true
end

--关闭
function StoryItem:Close()
    StoryMgr.view.Hide()
    MainUI.SetUIVisible(true)
    ChatMgr.ShowWidgetMini()
    self.stt = false
end

--是不是同一个组合
function StoryItem:isCouple(idx)
	local me = string.split(self.idx , "-")
	local ot = string.split(	 idx , "-")
	return me[1] == ot[1]
end

--剧情英雄是否死亡
function StoryItem:IsHeroDie()
	return StoryMgr.HEROSTATE.DIE == self.state
end

function StoryItem:Free()

end

return StoryItem