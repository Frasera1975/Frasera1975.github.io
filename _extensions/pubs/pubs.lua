-- Builds publication lists from the bibliography.
--   ::: {.pubs}                       all entries, newest first, grouped by year
--   ::: {.pubs keys="key1,key2"}      only these entries, in that order
-- The name set in `highlight-author` (family name + first initial) is shown in bold.

local stringify = pandoc.utils.stringify
local refs = {}
local hl_family, hl_initial = "Aitken", "F"

local function year_of(r)
  local ok, y = pcall(function() return r.issued["date-parts"][1][1] end)
  if ok and y then return tonumber(stringify(y)) or 0 end
  return 0
end

local function author_inlines(r)
  local out = pandoc.Inlines{}
  local list = r.author or {}
  local n = #list
  for i, a in ipairs(list) do
    local fam = a.family and stringify(a.family) or (a.literal and stringify(a.literal) or "")
    local giv = a.given and stringify(a.given) or ""
    local name
    if fam == "others" or (a.literal and stringify(a.literal) == "others") then
      name = "et al."
    else
      local initials = giv:gsub("(%a)[%a%-]*%.?", "%1.")
      name = fam .. (initials ~= "" and (", " .. initials) or "")
    end
    local inl = pandoc.Str(name)
    if fam == hl_family and giv:sub(1,1) == hl_initial then
      inl = pandoc.Strong{ pandoc.Str(name) }
    end
    if i > 1 then
      if i == n and name ~= "et al." then out:insert(pandoc.Str(", &")) else out:insert(pandoc.Str(",")) end
      out:insert(pandoc.Space())
    end
    out:insert(inl)
  end
  return out
end

local function entry(r)
  local p = pandoc.Inlines{}
  p:extend(author_inlines(r))
  p:insert(pandoc.Str(" (" .. year_of(r) .. ")."))
  p:insert(pandoc.Space())
  if r.title then p:extend(r.title) end
  p:insert(pandoc.Str("."))
  local venue = r["container-title"]
  if venue then
    p:insert(pandoc.Space())
    if r.type == "chapter" then
      p:insert(pandoc.Str("In"))
      p:insert(pandoc.Space())
    end
    p:insert(pandoc.Emph(venue))
    local bits = {}
    if r.volume then table.insert(bits, stringify(r.volume) .. (r.issue and ("(" .. stringify(r.issue) .. ")") or "")) end
    if r.page then table.insert(bits, (r.type == "chapter" and "pp. " or "") .. stringify(r.page)) end
    if r.publisher and r.type == "chapter" then table.insert(bits, stringify(r.publisher)) end
    if #bits > 0 then p:insert(pandoc.Str(", " .. table.concat(bits, ", "))) end
    p:insert(pandoc.Str("."))
  end
  local doi_field = r.DOI or r.doi
  if doi_field then
    local doi = stringify(doi_field)
    p:insert(pandoc.Space())
    p:insert(pandoc.Link(pandoc.Str("doi:" .. doi), "https://doi.org/" .. doi))
  end
  return pandoc.Div({ pandoc.Para(p) }, pandoc.Attr("", {"pub-entry"}))
end

local function build(div)
  if not div.classes:includes("pubs") then return nil end
  local blocks = pandoc.Blocks{}
  local keys = div.attributes["keys"]
  if keys then
    for k in keys:gmatch("[^,%s]+") do
      if refs[k] then blocks:insert(entry(refs[k]))
      else blocks:insert(pandoc.Para{ pandoc.Str("[missing reference: " .. k .. "]") }) end
    end
  else
    local all = {}
    for _, r in pairs(refs) do table.insert(all, r) end
    table.sort(all, function(a, b)
      if year_of(a) ~= year_of(b) then return year_of(a) > year_of(b) end
      return stringify(a.title or "") < stringify(b.title or "")
    end)
    local current
    for _, r in ipairs(all) do
      local y = year_of(r)
      if y ~= current then
        blocks:insert(pandoc.Header(2, pandoc.Str(tostring(y))))
        current = y
      end
      blocks:insert(entry(r))
    end
  end
  return pandoc.Div(blocks, pandoc.Attr("", {"pub-list"}))
end

function Pandoc(doc)
  if doc.meta["highlight-author"] then
    local h = stringify(doc.meta["highlight-author"])
    hl_family, hl_initial = h:match("^(.-),%s*(%a)")
  end
  for _, r in ipairs(pandoc.utils.references(doc)) do refs[r.id] = r end
  doc.meta.bibliography = nil   -- stop citeproc adding a second list
  doc.meta.nocite = nil
  return doc:walk({ Div = build })
end
