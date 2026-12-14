-- au.lua: map AU slide classes to background colours (Adelaide University
-- revealjs format). Pure Pandoc Lua; no Quarto-specific APIs.
--
--   ## Title {.dark}         -> background-color navy (text turns white)
--   # Section {.limestone}   -> limestone divider
--   au-cover: jacaranda      -> Cover B (default: grey, Cover A)
--
-- An explicit background-color on the slide (or title-slide-attributes) wins.

local colours = {
  ["dark"] = "#140F50",            -- navy / Dark Blue
  ["limestone"] = "#F8EFE0",
  ["jacaranda-tint"] = "#ECE9FF",
  ["jacaranda"] = "#836BFF",
  ["grey"] = "#E9E6EE",            -- light grey (Cover A)
  ["acknowledgement"] = "#836BFF", -- acknowledgement implies jacaranda
}

-- Cover variants accepted by `au-cover`.
local covers = { grey = true, jacaranda = true }

local function first_colour(classes)
  for _, cls in ipairs(classes) do
    if colours[cls] then
      return colours[cls]
    end
  end
  return nil
end

function Header(el)
  if el.level > 2 or el.attributes["background-color"] then
    return nil
  end
  local colour = first_colour(el.classes)
  if colour then
    el.attributes["background-color"] = colour
    return el
  end
  return nil
end

function Meta(meta)
  local cover = meta["au-cover"] and pandoc.utils.stringify(meta["au-cover"]) or "grey"
  if not covers[cover] then
    io.stderr:write("[au] unknown au-cover '" .. cover .. "', using 'grey'\n")
    cover = "grey"
  end
  meta["au-cover"] = cover

  local attrs = meta["title-slide-attributes"] or {}
  -- A `class` here would become a second class attribute on the title slide,
  -- and only the first one is kept, dropping the au-cover classes. Move it to
  -- `au-title-class`, which title-slide.html merges into its single class.
  if attrs["class"] then
    meta["au-title-class"] = pandoc.utils.stringify(attrs["class"])
    attrs["class"] = nil
  end
  if not attrs["data-background-color"] then
    attrs["data-background-color"] = colours[cover]
  end
  meta["title-slide-attributes"] = attrs
  return meta
end

return {
  { Meta = Meta },
  { Header = Header },
}
