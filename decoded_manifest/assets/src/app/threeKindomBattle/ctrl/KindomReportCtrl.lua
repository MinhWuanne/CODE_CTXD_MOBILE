local KindomReportCtrl = class("KindomReportCtrl")

function KindomReportCtrl:ctor()
    --个人数据
    self.page_self = {}
    self.self_meta = {page_num = 0, current_page = 0}
    --国家数据
    self.page_nation = {}
    self.nation_meta = {page_num = 0, current_page = 0}
end

function KindomReportCtrl:Start()
    --请求的是第几页的数据
    local function Response(args)
        local type = args.type
        local page_vec = nil
        local page_meta = nil
        if 0 == type then
            page_vec = self.page_self
            page_meta = self.self_meta
        elseif 1 == type then
            page_vec = self.page_nation
            page_meta = self.nation_meta
        end
        
        local function DoResponse()
            local pageNum = 0
            for _, v in ipairs(page_vec) do
                pageNum = pageNum + #v
            end
            DoEvent.ResponseEvent(Evt.Evt_Kingdom_Battle_Report, pageNum) --把数据的个数回复一下
        end

        if page_meta.current_page >= page_meta.page_num and page_meta.page_num ~= 0 then
            DoResponse()
            return
        else
            page_meta.current_page = page_meta.current_page + 1
        end

        if nil ~= page_vec[page_meta.current_page] then
            DoResponse()
        else
            local function Recv(evt_data)
                local recv_data = Network.RecvEvt(evt_data)
                if UserDefine.MsgRecvOK == recv_data.state then
                    page_meta.page_num = recv_data.data.allPage
                    page_vec[recv_data.data.pageNo] = {}
                    for _, data in pairs(recv_data.data.records) do
                        local report_data = require("src.app.threeKindomBattle.data.KindomReportData").new(data)
                        table.insert(page_vec[recv_data.data.pageNo], report_data)
                    end
                    DoResponse()
                else --如果数据错误
                    DoEvent.ResponseEvent(Evt.Evt_Kingdom_Battle_Report)
                end
            end
            local net_msg = {}
            net_msg["type"] = type
            net_msg["pageNo"] = page_meta.current_page
            Network.Send_A("contend@getRecords", net_msg, Recv)
        end
    end
    DoEvent.AddListenEvent(Evt.Evt_Kingdom_Battle_Report, Response)

    local function ItemInfo(args)
        local type = args.type
        local index = args.index
        local page_vec = nil
        if 0 == type then
            page_vec = self.page_self
        elseif 1 == type then
            page_vec = self.page_nation
        end
        local page = 1
        local lastIndex = 0
        for i, v in ipairs(page_vec) do
            lastIndex = lastIndex + #v
            if index <= lastIndex then
                page = i
                break
            end
        end

        if nil ~= page_vec[page] and nil ~= page_vec[page][index] then
            DoEvent.ResponseEvent(Evt.Evt_Kingdom_Battle_Report_Item, page_vec[page][index])
        else
            DoEvent.ResponseEvent(Evt.Evt_Kingdom_Battle_Report_Item)
        end
    end
    DoEvent.AddListenEvent(Evt.Evt_Kingdom_Battle_Report_Item, ItemInfo)
end

function KindomReportCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Kingdom_Battle_Report)
    DoEvent.RemoveListenEvent(Evt.Evt_Kingdom_Battle_Report_Item)
end

function KindomReportCtrl:IsTail()
    return self.self_meta.current_page >= self.self_meta.page_num
end

function KindomReportCtrl:IsTailNation()
    return self.nation_meta.current_page >= self.nation_meta.page_num
end

return KindomReportCtrl
