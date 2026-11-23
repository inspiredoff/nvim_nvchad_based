-- Арты и функции для Nvdash (дашборда).
-- Header-блок (всё группой NvDashAscii): случайный пиксельный баннер,
--   приветствие по времени, дата и прогресс-бар до зарплаты.
-- Footer-блок: статистика triforce, цитата дня, git-ветка и время загрузки.
local M = {}

local NAME = "Артем"

-- Зарплатные дни: аванс 5-го, зарплата 20-го
local PAYDAYS = { 5, 20 }

local MONTHS = { "января", "февраля", "марта", "апреля", "мая", "июня", "июля", "августа", "сентября", "октября", "ноября", "декабря" }

-- wday у os.date: 1 = воскресенье ... 7 = суббота
local WDAYS = { "воскресенье", "понедельник", "вторник", "среда", "четверг", "пятница", "суббота" }

-- Цитаты дня — случайная при каждом открытии дашборда.
-- Держите их короче ~66 символов: nvdash центрует весь дашборд по самой длинной строке
local QUOTES = {
  "Хороший код понятен человеку, а не только машине. — Мартин Фаулер",
  "Сначала сделай, чтобы работало. Потом — правильно. — Кент Бек",
  "Отладка сложнее написания кода — учтите это заранее. — Брайан Керниган",
  "Программы пишут для людей, и лишь случайно — для машин. — Абельсон и Сассман",
  "99 багов в коде. Взял один, поправил — 117 багов в коде.",
  "Работает — не трогай. — народная мудрость",
  "Простота — необходимое условие надёжности. — Эдсгер Дейкстра",
  "Самая эффективная отладка — выспаться.",
  "Программирование — не про ответы, а про умение искать вопросы.",
  "Есть два способа без ошибок; работает только третий.",
  "Кофе → код → деплой в пятницу — так себе план.",
  "Лучший код — удалённый код.",
}

-- nvim не сеет math.random сам: без этого «случайный» арт был бы
-- одним и тем же при каждом запуске процесса
math.randomseed(os.time() + math.floor(os.clock() * 1e6))

-- Пиксельный шрифт 5x5 для баннеров
local FONT = {
  A = { " ███ ", "█   █", "█████", "█   █", "█   █" },
  C = { " ███ ", "█   █", "█    ", "█   █", " ███ " },
  E = { "█████", "█    ", "████ ", "█    ", "█████" },
  F = { "█████", "█    ", "████ ", "█    ", "█    " },
  G = { " ███ ", "█   █", "█ ███", "█   █", " ███ " },
  I = { "█████", "  █  ", "  █  ", "  █  ", "█████" },
  L = { "█    ", "█    ", "█    ", "█    ", "█████" },
  M = { "█   █", "██ ██", "█ █ █", "█   █", "█   █" },
  N = { "█   █", "██  █", "█ █ █", "█  ██", "█   █" },
  O = { " ███ ", "█   █", "█   █", "█   █", " ███ " },
  R = { "████ ", "█   █", "████ ", "█  █ ", "█   █" },
  T = { "█████", "  █  ", "  █  ", "  █  ", "  █  " },
  U = { "█   █", "█   █", "█   █", "█   █", " ███ " },
  V = { "█   █", "█   █", "█   █", " █ █ ", "  █  " },
}

-- Слова для баннера: случайное при каждом открытии дашборда
local WORDS = { "NVIM", "NEOVIM", "ARTEM", "TRIFORCE", "GLM", "LUA" }

local function render_word(word)
  local lines = { "", "", "", "", "" }
  for ch in word:gmatch "." do
    local glyph = FONT[ch]
    if glyph then
      for i = 1, 5 do
        lines[i] = lines[i] .. glyph[i] .. " "
      end
    end
  end
  return lines
end

-- Приветствие по времени суток
function M.greeting()
  local t = os.date "*t"
  if t.hour >= 5 and t.hour < 12 then
    return ("Доброе утро, %s"):format(NAME)
  elseif t.hour < 18 then
    return ("Добрый день, %s"):format(NAME)
  elseif t.hour < 23 then
    return ("Добрый вечер, %s"):format(NAME)
  end
  return ("Доброй ночи, %s"):format(NAME)
end

-- Дата по-русски
function M.date_line()
  local t = os.date "*t"
  return ("%s, %d %s"):format(WDAYS[t.wday], t.day, MONTHS[t.month])
end

-- Статистика triforce: уровень с прогресс-баром, XP и стрик
function M.triforce_stats()
  local ok, tl = pcall(require, "triforce.lualine")
  if not ok then
    return ""
  end

  local lvl = tl.level { show = { level = true, bar = true, xp = true }, bar = { length = 12 } }
  if lvl == "" then
    return ""
  end

  local parts = { lvl }
  local streak = tl.streak { enabled = true, show_days = true }
  if streak ~= "" then
    table.insert(parts, streak)
  end
  return table.concat(parts, " · ")
end

-- Русская плюрализация: 1 день, 2 дня, 5 дней
local function plural(n, one, few, many)
  local n10, n100 = n % 10, n % 100
  if n10 == 1 and n100 ~= 11 then
    return one
  end
  if n10 >= 2 and n10 <= 4 and (n100 < 10 or n100 >= 20) then
    return few
  end
  return many
end

local function day_diff(y1, m1, d1, y2, m2, d2)
  return math.floor((os.time { year = y2, month = m2, day = d2, hour = 12 } - os.time { year = y1, month = m1, day = d1, hour = 12 }) / 86400 + 0.5)
end

-- Прогресс-бар между зарплатными днями и сколько осталось до следующего
function M.payday()
  local t = os.date "*t"
  local y, m, d = t.year, t.month, t.day
  local bar_len = 20

  -- сегодня зарплатный день — полный бар и салют
  for _, pd_day in ipairs(PAYDAYS) do
    if d == pd_day then
      return ("💰 %s  зарплата сегодня! 🎉"):format(string.rep("█", bar_len))
    end
  end

  -- следующий и предыдущий зарплатные дни
  local ny, nm, nd, py, pm, pd
  if d < PAYDAYS[1] then
    ny, nm, nd = y, m, PAYDAYS[1]
    pm, py = m - 1, y
    if pm == 0 then
      pm, py = 12, y - 1
    end
    pd = PAYDAYS[2]
  elseif d < PAYDAYS[2] then
    ny, nm, nd = y, m, PAYDAYS[2]
    py, pm, pd = y, m, PAYDAYS[1]
  else
    nm, ny = m + 1, y
    if nm > 12 then
      nm, ny = 1, y + 1
    end
    nd = PAYDAYS[1]
    py, pm, pd = y, m, PAYDAYS[2]
  end

  local total = day_diff(py, pm, pd, ny, nm, nd)
  local passed = day_diff(py, pm, pd, y, m, d)
  local left = total - passed

  local filled = math.floor(passed / total * bar_len + 0.5)
  local bar = string.rep("█", filled) .. string.rep("░", bar_len - filled)

  return ("💰 %s  до зарплаты %d %s (%02d.%02d)"):format(bar, left, plural(left, "день", "дня", "дней"), nd, nm)
end

-- Обрезка до max по последнему пробелу, чтобы длинные цитаты не раздували
-- общую ширину дашборда (nvdash центрует всё по самой длинной строке).
-- Только strdisplaywidth/strcharpart: # и sub() считают байты и режут UTF-8 посередине
local function fit(s, max)
  if vim.fn.strdisplaywidth(s) <= max then
    return s
  end
  local cut = vim.fn.strcharpart(s, 0, max)
  cut = cut:match("(.*)%s%S-$") or cut
  return cut .. "…"
end

function M.quote()
  return "󰻾 " .. fit(QUOTES[math.random(#QUOTES)], 66)
end

-- Header-блок: баннер, затем приветствие, дата и зарплата.
-- Все строки рисуются одной группой подсветки (NvDashAscii) — единый блок сверху
function M.header()
  local out = { "" }
  vim.list_extend(out, render_word(WORDS[math.random(#WORDS)]))
  vim.list_extend(out, { "", M.greeting(), M.date_line(), M.payday(), "" })
  return out
end

return M
