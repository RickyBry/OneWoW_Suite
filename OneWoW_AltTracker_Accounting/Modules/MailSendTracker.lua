local _, ns = ...

ns.MailSendTracker = {}
local MailSendTracker = ns.MailSendTracker

function MailSendTracker:Initialize()
    self:HookMailSend()
end

function MailSendTracker:HookMailSend()
    hooksecurefunc("SendMail", function(recipient, _, _)
        local money = GetSendMailMoney() or 0
        local cod = GetSendMailCOD() or 0
        local totalCost = GetSendMailPrice() or 0
        local postageCost = math.max(0, totalCost - money)

        local codItemName, codItemCount
        if cod > 0 then
            for i = 1, ATTACHMENTS_MAX_SEND do
                local name, _, count, _ = GetSendMailItem(i)
                if name then
                    codItemName = name
                    codItemCount = count
                    break
                end
            end
        end

        C_Timer.After(0.1, function()
            self:RecordMailSend(recipient, money, postageCost, cod, codItemName, codItemCount)
        end)
    end)
end

function MailSendTracker:RecordMailSend(recipient, money, postageCost, cod, codItemName, codItemCount)
    if money and money > 0 then
        ns.Transactions:RecordExpense("mail_send", money, recipient, nil, ns.Ledger.ITEM_MAIL_GOLD, nil, ns.LedgerNote(ns.Ledger.NOTE_SENT_TO, recipient))
    end

    if cod and cod > 0 and codItemName then
        ns.Transactions:RecordIncome("mail_cod_send", cod, recipient, nil, codItemName, codItemCount, ns.LedgerNote(ns.Ledger.NOTE_COD_TO, recipient))
    end

    if postageCost and postageCost > 0 then
        ns.Transactions:RecordExpense("mail_postage", postageCost, ns.Ledger.SRC_POSTMASTER, nil, ns.Ledger.ITEM_POSTAGE, nil, ns.LedgerNote(ns.Ledger.NOTE_MAIL_TO, recipient))
    end
end
