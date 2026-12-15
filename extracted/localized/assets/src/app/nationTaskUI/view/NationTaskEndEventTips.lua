local NationTaskEndEventTips = class("NationTaskEndEventTips")

local function _GetTipsAttrText( data,attrs )
	local key = attrs[1]
	local values = {}
	print("_GetTipsAttrText")
    data.paramList = data.paramList or {}
	for i=1,#data.paramList do
		for k,v in pairs(data.paramList[i]) do
			values[k] = v
		end
	end
	local value = values[key] or " "
    if tonumber(value) and tonumber(value) > 0 then
        value = Utils.GetValueStr(tonumber(value))
    end
	if key == "nation" then
		attrs[2] = Utils.GetForceFontTemplate(value)
		value = Utils.GetNationName(value)
	end
	local text = Utils.GenerateHtmlStr(
                {value, attrs[2], attrs[3]}
                )
	return text
end

local function _GetEventTips( data )
	local tips = ""
	local texts = wolf.TranslateMgr:GetInstance():GetText("nation_task_event_"..data.eventId)
	local arrs = {}
	local pos_s,pos_e = string.find(texts,"%(")
    local pos_f = 0
    while pos_s do
    	local text = string.sub(texts,pos_f,pos_s - 1)
    	text = Utils.GenerateHtmlStr(
                {text, "new_common2", 24}
                )
    	local pos = string.find(texts,"%)",pos_s + 1)
    	local font_attrs = string.sub(texts,pos_s + 1,pos - 1)
    	local attrs = string.split(font_attrs,",")
    	local temp = _GetTipsAttrText(data,attrs)
    	text = text..temp
    	tips = tips..text
        pos_f = pos + 1
        pos_s,pos_e = string.find(texts,"%(",pos_f)
    end
    local text = string.sub(texts,pos_f)
    text = Utils.GenerateHtmlStr(
                {text, "new_common2", 24}
                )
    tips = tips..text
	return tips
end

function NationTaskEndEventTips:ctor( data )
	self.data = data
	self.text = _GetEventTips(self.data)
end

function NationTaskEndEventTips:GetString(  )
	return self.text
end

return NationTaskEndEventTips