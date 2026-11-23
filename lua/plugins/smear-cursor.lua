-- «Смазанный» курсор: анимированный след при перемещении.
-- Терминал -- kitty (поддерживает нужные escape-коды), проблем с рендером нет.
return {
  "sphamba/smear-cursor.nvim",
  lazy = false, -- курсор нужен с первого кадра, грузим на старте
  opts = {
    -- дефолты чуть ускорены, чтобы шлейф не мешал при быстрой навигации
    stiffness = 0.8,
    trailing_stiffness = 0.5,
    distance_stop_animating = 0.5,
    smear_between_buffers = true,
    smear_between_neighbor_lines = true,
  },
}
