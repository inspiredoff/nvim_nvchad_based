;; extends
; SQL в Python-строках: строка, начинающаяся с SQL-ключевого слова,
; подсвечивается sql-парсером (см. lua/plugins/nvim-treesitter.lua, ensure_installed)
((string
  (string_content) @injection.content)
  ;; NB: #match? в nvim компилирует паттерн через vim.regex:match_str, где атомы \s/\_s/\n
  ;; не матчат байт \n, поэтому перевод строки ловится как [\x0a] в коллекции
  (#match? @injection.content "\\c\\v^[\\x0a \\t]*[([]?[\\x0a \\t]*(select|insert|update|delete|create|alter|drop|truncate|explain)[\\x0a \\t(]")
  (#set! injection.language "sql"))
