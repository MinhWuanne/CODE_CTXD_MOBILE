local UIWebView = class("UIWebView")

local url_data = {}
url_data.url = "www.baidu.com"
url_data.fit = true
-- url_data.remove = true
url_data.start_cal = function ( ... )
    -- body
end

url_data.finish_cal = function ( ... )
    -- body
end

url_data.fail_cal = function ( ... )
    -- body
end


function UIWebView.GetUrlDataTemp( )
    local template = clone(url_data)
    return template
end

function UIWebView:ctor( ui ,close_cal )
    self.web_view = ui
    self.web_view:Show()
    self.close_cal = close_cal
end

function UIWebView:Start( urlData , owner )
    if owner then
        owner.web = self
    end
    print("UIWebView:Start")
    self:UpdataUrlData(urlData)
end

function UIWebView:Over( )
    self:Stop()
    self.web_view:Hide()

    if self.close_cal then
        self.close_cal()
    end
end

function UIWebView:UpdataUrlData( urlData )
    self:Stop()
    self.url_data = urlData
    self:SetFit(self.url_data.fit)
    self:SetCalBack()
    self:LoadUrl(self.url_data.url)
end

function UIWebView:SetFit( fit )
    self.web_view:SetScalesPageToFit(fit)
end

function UIWebView:LoadUrl( url )
    print("UIWebView:LoadUrl1")
    print(url)
    if type(url) ~= "string" then
        return
    end
    print("UIWebView:LoadUrl")
    self.web_view:LoadURL(url)
end

--重新加载
function UIWebView:ReLoad( )
    self.web_view:Reload()
end

function UIWebView:Stop( )
    self.web_view:StopLoading()
end

function UIWebView:GoForward( )
    if self.web_view:CanGoForward() then
        self.web_view:GoForward()
    end
end

function UIWebView:GoBack( )
    if self.web_view:CanGoBack() then
        self.web_view:GoBack()
    end
end

--设置回调
function UIWebView:SetCalBack( )
    local function StartLoading( url )
        print("StartLoading"..url)
        local result = true
        if self.url_data.start_cal then
            result = self.url_data.start_cal( url )
        end

        if type(result) ~= "boolean" then
            print("ERROR: You Need Return A Boolean Value")
            result = true
        end

        return result
    end

    local function FailLoading( url )
        print("FailLoading"..url)
        if self.url_data.fail_cal then
            local result = self.url_data.fail_cal( url )
        end
    end

    local function FinishLoading( url )
        print("FinishLoading"..url)
        if self.url_data.finish_cal then
            local result = self.url_data.finish_cal( url )
        end
    end    

    self.web_view:SetOnShouldStartLoading(StartLoading)
    self.web_view:SetOnDidFailLoading(FailLoading)
    self.web_view:SetOnDidFinishLoading(FinishLoading)
    -- if self.url_data.start_cal then
    --     self.web_view:SetOnShouldStartLoading(self.url_data.start_cal)
    -- end

    -- if self.url_data.fail_cal then
    --     self.web_view:SetOnDidFailLoading(self.url_data.fail_cal)
    -- end

    -- if self.url_data.finish_cal then
    --     self.web_view:SetOnDidFinishLoading(self.url_data.finish_cal)
    -- end
end

return UIWebView