-- slide-backgrounds.lua: slide backgrounds follow the slide class, so a deck
-- never writes background-color by hand.
--   .section-divider, .anchor, .question-slide  -> UZH blue
--   .exercise-slide                              -> blue tint
-- An explicit background-color on the heading wins.
local bg = {
  ["section-divider"] = "#0028a5",
  ["anchor"]          = "#0028a5",
  ["question-slide"]  = "#0028a5",
  ["exercise-slide"]  = "#eef1f8",
}

function Header(el)
  if el.level ~= 2 then return nil end
  if el.attributes["background-color"] then return nil end
  for _, c in ipairs(el.classes) do
    if bg[c] then
      el.attributes["background-color"] = bg[c]
      return el
    end
  end
  return nil
end
