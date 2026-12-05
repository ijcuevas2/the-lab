-- Port of ~/.config/doom/snippets/LaTeX-mode. Expand with TAB.
local ls = require("luasnip")
local s, i = ls.snippet, ls.insert_node
local fmta = require("luasnip.extras.fmt").fmta
local line_begin = require("luasnip.extras.expand_conditions").line_begin

-- (texmathp) equivalent
local function in_math()
  return vim.fn.exists("*vimtex#syntax#in_mathzone") == 1 and vim.fn["vimtex#syntax#in_mathzone"]() == 1
end
local function not_math() return not in_math() end

-- `(if (texmathp) "" "$")`BODY`(if (texmathp) "" "$")`$0
-- Two variants with opposite conditions: wrap in $...$ only outside math.
local function math_snips(trig, name, body, nodes)
  return
    s({ trig = trig, name = name }, fmta(body .. "<>", nodes()), { condition = in_math, show_condition = in_math }),
    s({ trig = trig, name = name }, fmta("$" .. body .. "$<>", nodes()), { condition = not_math, show_condition = not_math })
end

local function env(trig, name, body, nodes, opts)
  return s({ trig = trig, name = name }, fmta(body, nodes, opts))
end

local snippets = {
  env("align", "align Environment", [[
\begin{align*}
<>
\end{align*}]], { i(0) }),

  env("bf", "boldface Environment", [[\textbf{<>}]], { i(0) }),
  env("it", "italic Environment", [[\textit{<>}]], { i(0) }),
  env("ll", "lstinline Environment", [[\lstinline|<>|]], { i(0) }),
  env("sub", "subsection Environment", [[\subsection{<>}]], { i(0) }),
  env("ssub", "subsubsection Environment", [[\subsubsection{<>}]], { i(0) }),

  env("def", "DefBox Environment", [[
\begin{defbox}{<>}
\end{defbox}]], { i(0) }),

  env("enum", "enumerate Environment", [[
\begin{enumerate}
\item
<>
\end{enumerate}]], { i(0) }),

  -- Two snippets share the key "item"; TAB expands the first (itemize).
  -- Pick "Item" from the C-n menu instead (or use the "ii" abbrev).
  env("item", "itemize Environment", [[
\begin{itemize}
\item
<>
\end{itemize}]], { i(0) }),
  env("item", "Item", [[\item <>]], { i(0) }),

  env("eq", "Equation Environment", [[
\begin{equation}
    \label{eq:<>}
    <>
\end{equation}
<>]], { i(1, "label"), i(2, "a^2 + b^2 = c^2"), i(0) }),

  env("fig", "Figure Environment", [[
\begin{figure}[H]
  \begin{center}
    \includegraphics[width=0.8\linewidth]{<>}
    \caption{}
  \end{center}
\end{figure}]], { i(0) }),

  env("lst", "lstlisting Environment", [[
\begin{lstlisting}
<>
\end{lstlisting}]], { i(0) }),

  env("table1", "Table (1 column)", [[
\begin{tabular}{|p{6cm}|}
\hline
<> \\
\hline
\end{tabular}]], { i(0) }),
  env("table2", "Table (2 columns)", [[
\begin{tabular}{|p{6cm}|p{6cm}|}
\hline
<> &  \\
\hline
\end{tabular}]], { i(0) }),
  env("table3", "Table (3 columns)", "\\begin{tabular}{|p{4cm}|p{4cm}|p{4cm}|}\n\\hline\n<> &  &  \\\\\n\\hline\n\\end{tabular}\n",
    { i(0) }, { trim_empty = false }),
  env("table4", "Table (4 columns)", [[
\begin{tabular}{|p{3.5cm}|p{3.5cm}|p{3.5cm}|p{3.5cm}|}
\hline
<> & &  & \\
\hline
\end{tabular}]], { i(0) }),
  env("table5", "Table (5 columns)", [[
\begin{tabular}{|p{3cm}|p{3cm}|p{3cm}|p{3cm}|p{3cm}|}
\hline
<> &  &  &  &  \\
\hline
\end{tabular}]], { i(0) }),
  env("table6", "Table (6 columns)", [[
\begin{tabular}{|p{2.5cm}|p{2.5cm}|p{2.5cm}|p{2.5cm}|p{2.5cm}|p{2.5cm}|}
\hline
<> &  &  &  &  &  \\
\hline
\end{tabular}]], { i(0) }),
}

local function add(...)
  for _, sn in ipairs({ ... }) do table.insert(snippets, sn) end
end
add(math_snips("frac", "Fraction", [[\frac{<>}{<>}]], function() return { i(1), i(2), i(0) } end))
add(math_snips("int", "Integral", [[\int_{<>}^{<>} <>]], function() return { i(1), i(2), i(3), i(0) } end))
add(math_snips("lim", "Limit", [[\lim_{<> \to <>} <>]], function() return { i(1), i(2), i(3), i(0) } end))
add(math_snips("sqrt", "Square Root", [[\sqrt{<>}]], function() return { i(1), i(0) } end))
add(math_snips("sum", "Summation", [[\sum_{<>}^{<>} <>]], function() return { i(1), i(2), i(3), i(0) } end))

-- Autosnippets expand as soon as the trigger is typed (no TAB).
local autosnippets = {
  -- "ii" -> "\item" + newline, cursor on the next line (same indent).
  -- Only when "ii" is the first thing on its line (+latex--item-abbrev-p),
  -- so words like "Hawaii" are left alone.
  s({ trig = "ii", name = "Item (auto)", snippetType = "autosnippet" }, fmta("\\item\n<>", { i(0) }),
    { condition = line_begin }),
}

return snippets, autosnippets
