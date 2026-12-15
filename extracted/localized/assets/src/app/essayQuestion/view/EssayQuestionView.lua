local EssayQuestionView = class("EssayQuestionView")

function EssayQuestionView:ctor(ui)
    self.ui = ui

    self.msgList = {}
    self.is_voice_to_cancel = false

    self.bg   = wolf.UnitUIMgr:GetUINode(self.ui, "bg")
    self.hero = wolf.UnitUIMgr:GetUINode(self.ui, "hero")
    self.info = wolf.UnitUIMgr:GetUINode(self.ui, "info")

    
    self.base_reward    = wolf.UnitUIMgr:GetUINode(self.info, "base_reward")
    self.extra_reward   = wolf.UnitUIMgr:GetUINode(self.info, "extra_reward")
    self.box_answer     = wolf.UnitUIMgr:GetUINode(self.info, "box_answer")
    self.page_question  = wolf.UnitUIMgr:GetUINode(self.info, "page_question")
    self.lbl_title      = wolf.UnitUIMgr:GetUINode(self.info, "lbl_title")
    self.lbl_cnt        = wolf.UnitUIMgr:GetUINode(self.info, "lbl_cnt")
    self.edit           = wolf.UnitUIMgr:GetUINode(self.info, "edit")
    self.btn_send       = wolf.UnitUIMgr:GetUINode(self.info, "btn_send")
    self.btn_talk       = wolf.UnitUIMgr:GetUINode(self.info, "btn_talk")
    self.btn_left       = wolf.UnitUIMgr:GetUINode(self.info, "btn_left")
    self.btn_right      = wolf.UnitUIMgr:GetUINode(self.info, "btn_right")

    self.box_answer:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:_SetBoxItems(evt) end)

    self:_RegisterEventListener()

    local function VoiceBack( voice_def,back )
        print("VoiceBack")
        Utils.Delay(function ( ... )
            EssayQuestionMgr.TryToAnswerQuestion( voice_def.recognize_results, self.qid,1, tostring(voice_def.voice_id),tostring(voice_def.voice_length))
        end,0.5)
    end

    self.voice = require("src.app.essayQuestion.view.EssayQuestionVoiceUI").new(VoiceBack)
end

--[[
28:26 [lua] -- Net Recv(User)(initDailyQuiz):
  Head:
    cmd  : initDailyQuiz
    seq  : 755
    size : 312
  Body:
28:26 [lua] --   Recv(User)  
+state [1]
+data+questionId [1]
     +intro [部队每次战败后，需要消耗什么来征兵？ ]
     +questionAmount [10]
     +exRewards [0]
     +title [基础篇]
     +rewards [0]
     +answers
     +background [庄园]
     +model [卢植]
     +prompt [金钱 美女 粮草 名声 人品]  
]]

function EssayQuestionView:Start(datas)
    self.voice:Clear()

    local qid = datas.questionId
    self.qid = qid
    print("EssayQuestionView:Start")
    print(self.qid)
    self.lbl_title:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("essay_question_num_title"),qid))
    self:UpdateQuestion(datas)
    local count = datas.questionAmount
    local text = string.format(wolf.TranslateMgr:GetInstance():GetText("essay_question_chest_cnt"),qid,count)
    self.lbl_cnt:SetTextStr(text)
    self:UpdateChest(datas)
    self.btn_left:SetUIState(true)
    self.btn_right:SetUIState(true)
    if self.qid == 1 then
        self.btn_left:SetUIState(false)
    end

    if self.qid == count then
        self.btn_right:SetUIState(false)
    end

    -- self.OFFSET = cc.p(0, 200)
    self.pic = datas.playerPic
    self.msgList = datas.answers
    self.box_answer:SetItemNum(#datas.answers)

    local cid = HeroConfig.GetHeroInfoByName(datas.model)
    UICreature.Set("EssayQuestionView", self.hero, false, cid, nil, true, self.OFFSET, true)
    -- local scale = self.hero:GetLocalScale()
    -- scale.x = scale.x * 0.8
    -- scale.y = scale.y * 0.8
    -- self.hero:SetLocalScale(scale)
    self.bg:SetImageInfo(datas.background)

    self.ui:Show()
end

function EssayQuestionView:Over()
    UICreature.Release("EssayQuestionView")
    self.voice:Destory()
    self.voice = nil
end

function EssayQuestionView:_RegisterEventListener()
    UIbtn.MakeBtn(self.btn_send, "chat_send", function() self:_SendResult() end)
    self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:_OnLeft() end)
    self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:_OnRight() end)

    self.btn_talk:AddEventLua(Evt.Evt_Core_UI_PushButton_Press, function() self:_OnPressVoiceBtn() end)
    self.btn_talk:AddEventLua(Evt.Evt_Core_UI_PushButton_Out, function() self:_OnMoveOutVoiceBtn() end)
    self.btn_talk:AddEventLua(Evt.Evt_Core_UI_PushButton_In, function() self:_OnMoveInVoiceBtn() end)
    self.btn_talk:AddEventLua(Evt.Evt_Core_UI_PushButton_Release, function() self:_OnReleaseVoiceBtn() end)
end
--@ 发送文字答案
function EssayQuestionView:_SendResult()
    local text = self.edit:GetText()
    if text and text:len() > 0 then
        EssayQuestionMgr.TryToAnswerQuestion( text, self.qid,0,0 )
    else
        MessageInfo.ShowMsgError("essay_question_send_error_tip")
    end
end

function EssayQuestionView:ClearEdit(  )
    self.edit:SetText("")
end

--@ 切换题面
function EssayQuestionView:_OnLeft()
    EssayQuestionMgr.TryToShowViewByQid(self.qid - 1)
end
--@ 切换题面
function EssayQuestionView:_OnRight()
    EssayQuestionMgr.TryToShowViewByQid(self.qid + 1)
end
--@ 长按语言按钮
function EssayQuestionView:_OnPressVoiceBtn()
    self.is_voice_to_cancel = false
    self.voice:StartVoice()
    EssayQuestionMgr.SetSendVoiceTouchInOut(true)
end
--@ 移动出语言按钮
function EssayQuestionView:_OnMoveOutVoiceBtn()
    self.is_voice_to_cancel = true
    EssayQuestionMgr.SetSendVoiceTouchInOut(false)
end
--@ 在语言按钮中移动
function EssayQuestionView:_OnMoveInVoiceBtn()
    self.is_voice_to_cancel = false
    EssayQuestionMgr.SetSendVoiceTouchInOut(true)
end
--@ 放开语言按钮
function EssayQuestionView:_OnReleaseVoiceBtn()
    if self.is_voice_to_cancel then
        self.voice:CancelVoice()
    else
        self.voice:FinishVoice()
    end
end

function EssayQuestionView:_InitVoiceBubble(bubble, chat_voice_def, max_width)

    if chat_voice_def.voiceId == "0" then
        bubble:Hide()
        return
    end


    local chatVoiceDef = (require "src.app.chat.model.ChatVoiceDef").new()
    chatVoiceDef:Init()

    chatVoiceDef.from_type = ChatTalkerType.PLAYER
    chatVoiceDef.from_id = PlayerData.id
    chatVoiceDef.from_name = PlayerData.name
    chatVoiceDef.from_official = ValueModify.GetValue(ValueModify.type.officialNick)
    chatVoiceDef.from_pic = PlayerData.playerPic
    chatVoiceDef.from_is_counsellor = false
    
    chatVoiceDef.channel_type = ChatMgr.mode.sendingChannel
    chatVoiceDef.to_name = ""
    chatVoiceDef.voice_id = chat_voice_def.voiceId
    chatVoiceDef.file_path = "Chat/" .. chatVoiceDef.voice_id .. ".mp3"
    chatVoiceDef.voice_length = chat_voice_def.voiceLength or 100000
    chatVoiceDef.voice_length = tonumber(chatVoiceDef.voice_length)
    chatVoiceDef.played = false
    chatVoiceDef.recognize_results = chat_voice_def.answerContent
    chat_voice_def = chatVoiceDef

    chat_voice_def.voice_length = chat_voice_def.voice_length or 10000
    local bubble_width = math.ceil(chat_voice_def.voice_length / 1000) * 15 + 30
    if max_width and bubble_width > max_width then
        bubble_width = max_width
    end

    local btn_bubble = wolf.UnitUIMgr:GetUINode(bubble, "btn_bubble")
    local panel_info = wolf.UnitUIMgr:GetUINode(bubble, "Panel_info")
    UIHelper.SetUISize(btn_bubble, bubble_width, nil)
    UIHelper.SetUISize(bubble, panel_info:GetSize().x + bubble_width, nil)

    panel_info:SetLocalPos(cc.p(bubble_width, panel_info:GetLocalPos().y))

    local label_voice_length = wolf.UnitUIMgr:GetUINode(panel_info, "Label_voice_length")
    label_voice_length:SetTextStr(math.ceil(chat_voice_def.voice_length / 1000) .. "''")

    btn_bubble:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self.voice:PlayRecord(chat_voice_def, true)
    end)

    local image_hint = wolf.UnitUIMgr:GetUINode(panel_info, "Image_hint")
    image_hint:SetVisible(not chat_voice_def.played)
    bubble:Show()
    self.voice:AddVoiceToMap(chat_voice_def)
end

function EssayQuestionView:_SetBoxItems(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1

    local msgDef = self.msgList[idx]
    if not msgDef then return end

    local label_timestamp = wolf.UnitUIMgr:GetUINode(ui, "Label_timestamp")
    label_timestamp:SetTextStr(os.date("%H:%M", msgDef.answerTime / 1000))

    local ui_player_pic = wolf.UnitUIMgr:GetUINode(ui, "player_pic")
    local player_pic = UIicon.CreateItemData()
    player_pic.mode = 1
    player_pic.type = 9
    player_pic.pic = self.pic

    UIicon.SetItem(ui_player_pic, player_pic, function()
    end)
    DownloadMgr.AddDownloadPic("EssayQuestionView", self.pic, ui_player_pic, idx)

    local label_name = wolf.UnitUIMgr:GetUINode(ui, "Label_name")

    local voice_bubble = wolf.UnitUIMgr:GetUINode(ui, "voice_bubble")
    voice_bubble:SetVisible(iskindof(msgDef, "ChatVoiceDef"))

    label_name:SetTextStr(Utils.GenerateHtmlStr({PlayerData.name, "new_common", 20}))
    --iskindof(msgDef, "ChatVoiceDef")
    if true then 
        self:_InitVoiceBubble(voice_bubble, msgDef, 300 - label_name:GetRichText():GetContentSize().x)
        voice_bubble:SetLocalPos(cc.p(label_name:GetLocalPos().x + label_name:GetRichText():GetContentSize().x + 5, voice_bubble:GetLocalPos().y))
    end
    
    local label_msg = wolf.UnitUIMgr:GetUINode(ui, "Label_msg")
    label_msg:SetTextStr(Utils.GenerateHtmlStr({msgDef.answerContent, "new_talk", 20}))
    local img_correct = wolf.UnitUIMgr:GetUINode(ui, "img_correct")
    if msgDef.status == 1 then
        img_correct:SetImageInfo("answer_correct")
    else
        img_correct:SetImageInfo("answer_error")
    end
    print("self.isAnswerSucc")
    print(self.isAnswerSucc)
    print(idx == #self.msgList)

    -- local size = img_correct:GetSize()
    -- local pos = img_correct:GetLocalPos()
    -- local anchor_point = img_correct:GetAnchorPoint()
    -- if anchor_point.x ~= 0.5 then
    --     img_correct:SetAnchorPoint(cc.p(0.5,0.5))
    --     img_correct:SetLocalPos(cc.p(588 + size.x,pos.y + size.y))
    -- end

    if self.isAnswerSucc and idx == #self.msgList then
        self:ShowAnswerRightAction(img_correct,function ( ... )
            self:_OnRight()
        end)
        self.isAnswerSucc = false
    end
end

function EssayQuestionView:UpdateQuestion(datas)
    self.page_question:ClearPage()
    local text = Utils.GenerateHtmlStr({self.qid.."."..datas.intro, "new_xuanshang", 24})
    local size = UIHelper.CalcSizeRichText(text, 780)
    local question = UIHelper.CreateUIRichText(780, {self.qid.."."..datas.intro, "new_xuanshang", 24})
    UIHelper.SetUISize(question, nil, size.y)
    local tips = UIHelper.CreateUIRichText(780, {string.format(wolf.TranslateMgr:GetInstance():GetText("essay_question_prompt"),datas.prompt), "new_gaoshi2", 20})
    text = Utils.GenerateHtmlStr({string.format(wolf.TranslateMgr:GetInstance():GetText("essay_question_prompt"),datas.prompt), "new_gaoshi2", 20})
    size = UIHelper.CalcSizeRichText(text, 780)
    UIHelper.SetUISize(tips, nil, size.y)
    self.page_question:AddPage(question)
    self.page_question:AddPage(tips)
end

function EssayQuestionView:UpdateChest(datas)
    local curs = {datas.rewards,datas.exRewards}
                                                
    local geteds = {datas.receivedRewards or 0, datas.receivedExRewards or 0} ---修改1版本(receivedExReward),修改2版本(receivedExRewards)
    for _, chest in ipairs({"base", "extra"}) do
        local btn = wolf.UnitUIMgr:GetUINode(self.info, string.format("%s_reward/btn", chest))
        local lbl_cnt = wolf.UnitUIMgr:GetUINode(btn, "lbl_cnt")
        local text = string.format(wolf.TranslateMgr:GetInstance():GetText("essay_question_chest_cnt"),geteds[_],datas.questionAmount)
        lbl_cnt:SetTextStr(text)
        local num = wolf.UnitUIMgr:GetUINode(btn, "img_num/num")
        num:SetTextStr(curs[_])
        if curs[_] > 0 then
            self:PlayCompleteEffect(wolf.UnitUIMgr:GetUINode(self.info, string.format("%s_reward", chest)))
            wolf.UnitUIMgr:GetUINode(btn, "img_num"):Show()
        else
            self:HideEffects(wolf.UnitUIMgr:GetUINode(self.info, string.format("%s_reward", chest)))
            wolf.UnitUIMgr:GetUINode(btn, "img_num"):Hide()
        end

        local function GetChest()
            local chest_type = _ - 1
            EssayQuestionMgr.GetChestRewards(chest_type)
        end
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, GetChest)
    end
end

function EssayQuestionView:ShowAnswerRightAction( target,calBack )
    print("EssayQuestionView:ShowAnswerRightAction")
    if not target then
        return
    end
    print("in")
    target:Show()
    

    target:SetLocalScale(cc.p(2,2))
    local scale = wolf.DoScaleTo:Create(0.4, 1.0)
    local fuc = wolf.DoCallFunc:Create( function (  )
        if calBack then
            calBack()
        end
    end)
    local delay  = wolf.DoDelayTime:Create(0.6)
    local spawn = wolf.DoSequence:Create(scale, delay, fuc)
    target:RunAction(spawn)
end

function EssayQuestionView:PlayCompleteEffect(panel)
    local richTextSize = panel:GetSize()
    local node = wolf.UnitUIMgr:GetUINode(panel, "particle")
    local bg_node = wolf.UnitUIMgr:GetUINode(panel, "particle_bg")
    local offsetHeight = 0
    local tempHeight = 0
    local width = richTextSize.x
    local speed = 120
    local xTime = width / speed
    local yTime = richTextSize.y / speed
    local moveAction1 = wolf.DoMoveTo:Create(xTime, cc.p(-32 + width, -32))
    local mvoeActoin2 = wolf.DoMoveTo:Create(yTime, cc.p(-32 + width, richTextSize.y - 32))
    local moveAction3 = wolf.DoMoveTo:Create(xTime, cc.p(-32, richTextSize.y - 32))
    local mvoeActoin4 = wolf.DoMoveTo:Create(yTime, cc.p(-32, -32 ))
    local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4)
    local repeatForver = wolf.DoRepeatForever:Create(sequence)
    node:RemoveAllAction()
    node:SetLocalPos(cc.p(-32,-32))
    node:Show()
    node:RunAction(repeatForver)
    local moveAction1 = wolf.DoMoveTo:Create(xTime, cc.p(-32 + width, -32))
    local mvoeActoin2 = wolf.DoMoveTo:Create(yTime, cc.p(-32 + width, richTextSize.y - 32))
    local moveAction3 = wolf.DoMoveTo:Create(xTime, cc.p(-32, richTextSize.y - 32))
    local mvoeActoin4 = wolf.DoMoveTo:Create(yTime, cc.p(-32, -32 ))
    local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4)
    local repeatForver = wolf.DoRepeatForever:Create(sequence)
    bg_node:RemoveAllAction()
    bg_node:SetLocalPos(cc.p(-32,-32))
    bg_node:Show()
    bg_node:RunAction(repeatForver)
    -- return repeatForver
end

function EssayQuestionView:HideEffects( panel )
    wolf.UnitUIMgr:GetUINode(panel, "particle"):Hide()
    wolf.UnitUIMgr:GetUINode(panel, "particle_bg"):Hide()
end

return EssayQuestionView