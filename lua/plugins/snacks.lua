-- Плавный скролл через модуль scroll у snacks.nvim.
-- Плагин уже установлен как зависимость neogit (lazy-lock), эта спека добавляет
-- первый реальный конфиг: включаем только scroll, остальные модули (dashboard,
-- indent и пр.) не трогаем -- Nvdash и indent-blankline (ibl из NvChad) уже заняли их ниши.
return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    scroll = {
      enabled = true,
      -- плавность/скорость можно подстроить, см. :h snacks-scroll
      animate = { duration = { step = 15, total = 250 }, easing = "inOutQuad" },
    },
  },
}
