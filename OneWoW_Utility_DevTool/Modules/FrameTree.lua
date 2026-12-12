local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

local FrameTree = {}
ns.FrameTree = FrameTree

local safeGet
local MAX_DEPTH = 20

local function ensureHelpers()
    if not safeGet then
        safeGet = ns.safeGet
    end
end

local function resolveNameValue(val)
    if type(val) == "string" then return val end
    if val and type(val) == "table" then
        local ok, text = pcall(function() return val.GetText and val:GetText() end)
        if ok and type(text) == "string" then return text end
    end
    return nil
end

local function getNodeName(frame)
    ensureHelpers()
    local name
    if safeGet then
        name = resolveNameValue(safeGet(frame, "GetName"))
        if not name or name == "" then
            name = resolveNameValue(safeGet(frame, "GetDebugName"))
        end
    else
        local ok, result = pcall(frame.GetName, frame)
        name = ok and resolveNameValue(result)
        if not name or name == "" then
            ok, result = pcall(frame.GetDebugName, frame)
            name = ok and resolveNameValue(result)
        end
    end
    return name or L["LABEL_ANONYMOUS"]
end

local function getNodeType(frame)
    ensureHelpers()
    if safeGet then
        return safeGet(frame, "GetObjectType") or UNKNOWN
    end
    local ok, result = pcall(frame.GetObjectType, frame)
    return (ok and result) or UNKNOWN
end

local function makeNodeId(frame)
    return tostring(frame)
end

local function makeNode(frame, depth, isRegion)
    return {
        id = makeNodeId(frame),
        name = getNodeName(frame),
        objType = getNodeType(frame),
        data = frame,
        children = isRegion and {} or nil,
        isRegion = isRegion and true or false,
        depth = depth,
    }
end

function FrameTree:Create(parentContent, scrollFrame)
    local tree = {}
    tree.parentContent = parentContent
    tree.scrollFrame = scrollFrame
    tree.rootNodes = {}
    tree.nodeFramePool = {}
    tree.expandedNodes = {}
    tree.selectedNodeId = nil
    tree.pendingScroll = false
    tree.visibleCount = 0
    tree.rowHeight = 16

    function tree:Clear()
        for _, nf in ipairs(self.nodeFramePool) do
            nf:Hide()
        end
        self.rootNodes = {}
        self.expandedNodes = {}
        self.selectedNodeId = nil
        self.pendingScroll = false
        self.visibleCount = 0
    end

    local function buildChildNodes(frame, depth)
        if depth > MAX_DEPTH then return nil end
        local children = {}

        if frame.GetChildren then
            local ok, childList = pcall(function() return { frame:GetChildren() } end)
            if ok and childList then
                for _, child in ipairs(childList) do
                    tinsert(children, makeNode(child, depth, false))
                end
            end
        end

        if frame.GetRegions then
            local ok, regionList = pcall(function() return { frame:GetRegions() } end)
            if ok and regionList then
                for _, region in ipairs(regionList) do
                    tinsert(children, makeNode(region, depth, true))
                end
            end
        end

        return #children > 0 and children or {}
    end

    function tree:ExpandNode(node)
        if node.isRegion then return end
        if node.children == nil and node.data then
            node.children = buildChildNodes(node.data, node.depth + 1)
        end
        self.expandedNodes[node.id] = true
        self:Render()
    end

    function tree:CollapseNode(node)
        self.expandedNodes[node.id] = false
        self:Render()
    end

    function tree:ToggleNode(node)
        if self.expandedNodes[node.id] then
            self:CollapseNode(node)
        else
            self:ExpandNode(node)
        end
    end

    function tree:BuildFromFrame(frame)
        self:Clear()
        if not frame then return end

        local parentChain = {}
        local current = frame
        while current do
            tinsert(parentChain, 1, current)
            if current.GetParent then
                current = current:GetParent()
            else
                break
            end
        end

        local prevNode

        for i, pf in ipairs(parentChain) do
            local node = makeNode(pf, i - 1, false)

            if pf == frame then
                self.selectedNodeId = node.id
                self.pendingScroll = true
                node.children = buildChildNodes(pf, i)
                self.expandedNodes[node.id] = true
            else
                self.expandedNodes[node.id] = true
            end

            if i == 1 then
                tinsert(self.rootNodes, node)
            else
                if prevNode.children == nil then
                    prevNode.children = buildChildNodes(prevNode.data, prevNode.depth + 1)
                end

                for ci, child in ipairs(prevNode.children) do
                    if child.id == node.id then
                        prevNode.children[ci] = node
                        break
                    end
                end
            end
            prevNode = node
        end

        self:Render()
    end

    local function paintRow(nf)
        local selected = nf.isSelectedStyle
        if selected then
            nf.bg:Show()
            OneWoW_GUI:BindThemeColor(nf.bg, "texture", "BG_ACTIVE")
            OneWoW_GUI:BindThemeColor(nf.nameText, "text", "TEXT_ACCENT")
            OneWoW_GUI:BindThemeColor(nf.typeText, "text", "TEXT_ACCENT")
        else
            OneWoW_GUI:BindThemeColor(nf.nameText, "text", "TEXT_PRIMARY")
            OneWoW_GUI:BindThemeColor(nf.typeText, "text", "TEXT_MUTED")
            if nf:IsMouseOver() then
                nf.bg:Show()
                OneWoW_GUI:BindThemeColor(nf.bg, "texture", "BG_HOVER")
            else
                nf.bg:Hide()
            end
        end
    end

    local function getOrCreateNodeFrame(pool, index, parent)
        local nf = pool[index]
        if nf then return nf end

        nf = OneWoW_GUI:CreateChromeButton(parent, {
            chrome = false,
            clips = true,
            clicks = { "LeftButtonUp", "RightButtonUp" },
        })

        nf.bg = nf:CreateTexture(nil, "BACKGROUND")
        nf.bg:SetAllPoints()
        nf.bg:Hide()

        nf.toggle = OneWoW_GUI:CreateFS(nf, 12)
        nf.toggle:SetJustifyH("CENTER")
        OneWoW_GUI:BindThemeColor(nf.toggle, "text", "TEXT_SECONDARY")

        nf.nameText = OneWoW_GUI:CreateFS(nf, 12)
        nf.nameText:SetJustifyH("LEFT")
        nf.nameText:SetWordWrap(false)
        OneWoW_GUI:BindThemeColor(nf.nameText, "text", "TEXT_PRIMARY")

        nf.typeText = OneWoW_GUI:CreateFS(nf, 12)
        nf.typeText:SetJustifyH("LEFT")
        nf.typeText:SetWordWrap(false)
        OneWoW_GUI:BindThemeColor(nf.typeText, "text", "TEXT_MUTED")

        OneWoW_GUI:HandleButton(nf, {
            onEnter = function(myself)
                paintRow(myself)
                if myself.nodeData and myself.nodeData.data then
                    ns.FrameInspector:HighlightFrame(myself.nodeData.data)
                end
            end,
            onLeave = function(myself)
                paintRow(myself)
                ns.FrameInspector:ClearHighlight()
            end,
            onClick = function(myself, button)
                if not myself.nodeData then return end
                if button == "RightButton" then
                    ns:CopyToClipboard(getNodeName(myself.nodeData.data))
                    return
                end
                if myself.isToggleHit then
                    tree:ToggleNode(myself.nodeData)
                elseif myself.nodeData.data then
                    ns.FrameInspector:InspectFrame(myself.nodeData.data)
                end
            end,
            onMouseDown = function(myself, button)
                if button ~= "LeftButton" or not myself.nodeData then return end
                local cursorX = GetCursorPosition()
                local scale = myself:GetEffectiveScale()
                local frameLeft = myself:GetLeft() * scale
                local toggleEnd = frameLeft + (myself.nodeData.depth * myself._indent + myself._toggleW) * scale
                myself.isToggleHit = cursorX < toggleEnd
            end,
        })

        pool[index] = nf
        return nf
    end

    function tree:Render()
        local visibleNodes = {}

        local function walkNodes(nodes)
            if not nodes then return end
            for _, node in ipairs(nodes) do
                tinsert(visibleNodes, node)
                if self.expandedNodes[node.id] and node.children and #node.children > 0 then
                    walkNodes(node.children)
                end
            end
        end

        walkNodes(self.rootNodes)
        self.visibleCount = #visibleNodes

        for i = #visibleNodes + 1, #self.nodeFramePool do
            if self.nodeFramePool[i] then
                self.nodeFramePool[i]:Hide()
            end
        end

        local indent = OneWoW_GUI:GetSpacing("MD")
        local toggleW = OneWoW_GUI:GetSpacing("LG")
        local xs = OneWoW_GUI:GetSpacing("XS")
        local rowH = self.rowHeight
        if #visibleNodes > 0 then
            local probe = getOrCreateNodeFrame(self.nodeFramePool, 1, self.parentContent)
            probe.nameText:SetText("Ag")
            local measured = probe.nameText:GetStringHeight()
            if measured and measured > 1 then
                rowH = math.ceil(measured + xs)
            end
        end

        for i, node in ipairs(visibleNodes) do
            local nf = getOrCreateNodeFrame(self.nodeFramePool, i, self.parentContent)
            nf.nodeData = node
            nf._indent = indent
            nf._toggleW = toggleW

            local hasChildren = not node.isRegion and (node.children == nil or (node.children and #node.children > 0))
            if hasChildren then
                nf.toggle:SetText(self.expandedNodes[node.id] and "-" or "+")
            else
                nf.toggle:SetText(node.isRegion and "-" or " ")
            end
            nf.nameText:SetText(node.name)
            nf.typeText:SetText(" (" .. node.objType .. ")")

            nf:ClearAllPoints()
            nf:SetPoint("TOPLEFT", self.parentContent, "TOPLEFT", node.depth * indent, -(i - 1) * rowH)
            nf:SetPoint("RIGHT", self.parentContent, "RIGHT", -OneWoW_GUI.Constants.GUI.SCROLLBAR_WIDTH, 0)
            nf:SetHeight(rowH)

            nf.toggle:ClearAllPoints()
            nf.toggle:SetPoint("LEFT", nf, "LEFT", 0, 0)
            nf.toggle:SetWidth(toggleW)

            nf.nameText:ClearAllPoints()
            nf.nameText:SetPoint("LEFT", nf.toggle, "RIGHT", xs, 0)
            local nameW = nf.nameText:GetUnboundedStringWidth()
            if not nameW or nameW < 1 then
                nameW = nf.nameText:GetStringWidth() or 1
            end
            local rowW = nf:GetWidth() or 0
            local avail = rowW - toggleW - xs * 3
            if avail > 40 and nameW > avail * 0.65 then
                nameW = avail * 0.65
            end
            nf.nameText:SetWidth(math.max(1, nameW))

            nf.typeText:ClearAllPoints()
            nf.typeText:SetPoint("LEFT", nf.nameText, "RIGHT", xs, 0)
            nf.typeText:SetPoint("RIGHT", nf, "RIGHT", -xs, 0)

            nf.isSelectedStyle = node.id == self.selectedNodeId
            paintRow(nf)
            nf:Show()
        end

        self.rowHeight = rowH
        local totalHeight = math.max(#visibleNodes * rowH, 1)
        self.parentContent:SetHeight(totalHeight)

        if self.scrollFrame and self.selectedNodeId and self.pendingScroll then
            self.pendingScroll = false
            for i, node in ipairs(visibleNodes) do
                if node.id == self.selectedNodeId then
                    local selectedY = (i - 1) * rowH
                    local scrollHeight = self.scrollFrame:GetHeight()
                    local targetScroll = selectedY - (scrollHeight / 2) + (rowH / 2)
                    targetScroll = math.max(0, math.min(targetScroll, totalHeight - scrollHeight))
                    self.scrollFrame:SetVerticalScroll(targetScroll)
                    break
                end
            end
        end
    end

    function tree:SerializeToText()
        local lines = {}

        local function walkForText(nodes)
            if not nodes then return end
            for _, node in ipairs(nodes) do
                local indent = string.rep("  ", node.depth)
                local marker = node.isRegion and "- " or ""
                local name = node.name or "-"
                local objType = node.objType or "-"
                local sel = (node.id == self.selectedNodeId) and "[" or ""
                local selEnd = (node.id == self.selectedNodeId) and "]" or ""
                tinsert(lines, indent .. marker .. sel .. name .. " (" .. objType .. ")" .. selEnd)
                if self.expandedNodes[node.id] and node.children then
                    walkForText(node.children)
                end
            end
        end

        walkForText(self.rootNodes)
        return table.concat(lines, "\n")
    end

    return tree
end
