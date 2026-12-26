local function welcome(lines)
  local text = pandoc.Inlines({})
  for index, line in ipairs(lines) do
    if index > 1 then text:insert(pandoc.LineBreak()) end
    text:extend(line)
  end
  local seat = pandoc.Span({}, pandoc.Attr("", {"seat"}, {{"aria-hidden", "true"}}))
  return pandoc.Blocks({pandoc.Plain({seat, pandoc.Span(text)})})
end

local function call(message)
  local first = table.remove(message.content, 1)
  local name, argument
  if first.t == "CodeBlock" then
    name, argument = "Bash", pandoc.Code(first.text)
  else
    name, argument = message.attributes.call, first.content[1]
    message.attributes.call = nil
  end
  local blocks = pandoc.Blocks({pandoc.Div(pandoc.Plain({pandoc.Span(name, pandoc.Attr("", {"call-name"})), pandoc.Str("("), argument,
    pandoc.Str(")")}), pandoc.Attr("", {"call"}))})
  if #message.content > 0 then
    blocks:insert(pandoc.Div(message.content, pandoc.Attr("", {"result"})))
  end
  return blocks
end

function Div(div)
  if not div.classes:includes("chat") then
    return nil
  end
  local lines = quarto.metadata.get("welcome")
  for _, message in ipairs(div.content) do
    if message.t == "Div" and message.identifier ~= "" then
      local kind = message.classes[1]
      if kind == "welcome" then
        message.content = welcome(lines)
      elseif kind == "tool" then
        message.content = call(message)
      elseif kind == "hook" then
        message.content:insert(1, pandoc.Plain({pandoc.Span("Project hook", pandoc.Attr("", {"speaker"}))}))
      end
      message.content:insert(1, pandoc.Plain({pandoc.Span({}, pandoc.Attr(message.identifier))}))
      message.identifier = "message-" .. message.identifier
    end
  end
  quarto.doc.add_html_dependency({name = "chat", version = "1.0.0", scripts = {"chat.js"}})
  div.content = {pandoc.Div(div.content, pandoc.Attr("", {"chat-track"}))}
  return div
end
