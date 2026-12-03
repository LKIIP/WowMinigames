local _, ns = ...

local UnoRules = {}
ns.UnoRules = UnoRules

-- Ordered list of popular UNO house rules shown in the lobby
UnoRules.LIST = {
    {
        key = "stackDraw2",
        label = "Stack +2 Cards",
        default = true,
        tooltip = "Play a +2 on top of an active +2 to pass the combined draw penalty to the next player.",
    },
    {
        key = "stackDraw4",
        label = "Stack +4 Cards",
        default = false,
        tooltip = "Stack a Wild +4 on top of a +4 (or on top of a +2 if Stack +2 is also enabled).",
    },
    {
        key = "drawUntilPlayable",
        label = "Draw Until Playable",
        default = false,
        tooltip = "When drawing on your turn, keep drawing automatically until you draw a playable card.",
    },
    {
        key = "sevenZero",
        label = "7-0 Swap & Rotate",
        default = false,
        tooltip = "Playing a 7 lets you swap hands with another player. Playing a 0 rotates everyone's hand in the direction of play.",
    },
    {
        key = "jumpIn",
        label = "Jump-In",
        default = false,
        tooltip = "If you hold the exact same card (color & value, non-wild) as the top discard, play it out of turn to steal the turn!",
    },
    {
        key = "unoPenalty",
        label = "UNO Call & Catch (+2)",
        default = true,
        tooltip = "Press UNO! when going down to 1 card. If another player catches you first, you draw 2 penalty cards.",
    },
    {
        key = "noWildFinish",
        label = "No Wild Last Card",
        default = false,
        tooltip = "You cannot win the game by playing a Wild or Wild +4 as your final card.",
    },
}

function UnoRules:GetDefaults()
    local defaults = {}
    for _, rule in ipairs(self.LIST) do
        defaults[rule.key] = rule.default
    end
    return defaults
end
