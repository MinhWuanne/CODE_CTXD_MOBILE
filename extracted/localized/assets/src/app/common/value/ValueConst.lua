
ValueConst = ValueConst or {}

ValueConst.type = {}
ValueConst.type.free_max_jiebing    = "maxFreeDuplicationTimes"     -- 免费借兵上限

ValueConst.values = {}

function ValueConst.Init(values)
    ValueConst.values = values
end

function ValueConst.GetValue(_key)
    return ValueConst.values[_key]
end
