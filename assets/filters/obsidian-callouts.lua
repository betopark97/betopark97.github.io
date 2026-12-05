-- Convert Obsidian-style callouts into q2 callout Divs.
--
-- Obsidian syntax:
--   > [!type] Optional title         -- non-collapsible
--   > [!type]+ Optional title        -- collapsible, starts open
--   > [!type]- Optional title        -- collapsible, starts closed
--   > Body content
--
-- q2 reads `[!type]` as an empty Span holding `!type` (and warns Q-2-49 only
-- if that Span reaches the output, which this filter prevents). Unlike
-- Quarto 1, q2 builds the callout markup for Divs a filter creates, so this
-- filter only emits the Div: the title as its first heading (keeps code and
-- bold, and avoids `title=`, which q2 copies onto the element as a tooltip).
--
-- Each alias is mapped to its canonical Obsidian type, emitted verbatim as
-- `data-callout`; assets/scss/obsidian-callouts.scss keys off it to reproduce
-- Obsidian's per-type icon and colour. The set of types/aliases mirrors
-- https://help.obsidian.md/callouts exactly.

local type_map = {
  note = "note",
  abstract = "abstract", summary = "abstract", tldr = "abstract",
  info = "info",
  todo = "todo",
  tip = "tip", hint = "tip",
  important = "important",
  success = "success", check = "success", done = "success",
  question = "question", help = "question", faq = "question",
  warning = "warning", caution = "warning", attention = "warning",
  failure = "failure", fail = "failure", missing = "failure",
  danger = "danger", error = "danger",
  bug = "bug",
  example = "example",
  quote = "quote", cite = "quote",
}

-- The q2 type each canonical type renders as; q2 knows note, tip, warning,
-- caution and important. Only affects q2's own fallback styling and the
-- screen-reader label, since data-callout drives the visible look.
local quarto_type = {
  tip = "tip", important = "important",
  warning = "warning", question = "warning",
  failure = "caution", danger = "caution", bug = "caution",
}

function BlockQuote(elem)
  local first = elem.content[1]
  if not first or first.t ~= "Para" then return nil end

  local inlines = first.content
  if #inlines == 0 or inlines[1].t ~= "Span" then return nil end

  local kind = pandoc.utils.stringify(inlines[1]):match("^!([%w]+)$")
  local callout_type = kind and type_map[kind:lower()]
  if not callout_type then return nil end
  table.remove(inlines, 1)

  -- A fold marker follows the Span as its own Str.
  local collapse_marker = ""
  if #inlines > 0 and inlines[1].t == "Str" and inlines[1].text:match("^[%+%-]$") then
    collapse_marker = table.remove(inlines, 1).text
  end
  if #inlines > 0 and inlines[1].t == "Space" then
    table.remove(inlines, 1)
  end

  local title = pandoc.List()
  while #inlines > 0 and inlines[1].t ~= "SoftBreak" and inlines[1].t ~= "LineBreak" do
    title:insert(table.remove(inlines, 1))
  end
  if #inlines > 0 then
    table.remove(inlines, 1)
  end
  if #title == 0 then
    -- Obsidian's default title is the type keyword as typed, title-cased.
    title:insert(pandoc.Str(kind:sub(1, 1):upper() .. kind:sub(2):lower()))
  end

  local blocks = pandoc.List({ pandoc.Header(2, title) })
  if #inlines > 0 then
    blocks:insert(pandoc.Para(inlines))
  end
  for i = 2, #elem.content do
    blocks:insert(elem.content[i])
  end

  local attrs = { ["data-callout"] = callout_type }
  if collapse_marker ~= "" then
    attrs.collapse = collapse_marker == "-" and "true" or "false"
  end

  return pandoc.Div(blocks, pandoc.Attr("", { "callout-" .. (quarto_type[callout_type] or "note") }, attrs))
end
