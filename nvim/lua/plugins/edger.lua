return {
  "suderman/edger",
  cond = vim.env.HERDR_ENV == "1",
  keys = {
    { "<c-h>", "<cmd>EdgerLeft<cr>", desc = "Navigate left (nvim/herdr)" },
    { "<c-j>", "<cmd>EdgerDown<cr>", desc = "Navigate down (nvim/herdr)" },
    { "<c-k>", "<cmd>EdgerUp<cr>", desc = "Navigate up (nvim/herdr)" },
    { "<c-l>", "<cmd>EdgerRight<cr>", desc = "Navigate right (nvim/herdr)" },
  },
  -- Only the commands; the keys above replace edger's alt/ctrl defaults, which
  -- would also take over <c-u>, <c-w> and <c-i>
  opts = { keymaps = false },
  config = function(_, opts)
    require("edger").setup(opts)
  end,
}
