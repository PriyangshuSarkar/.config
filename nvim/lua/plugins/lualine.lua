---@type LazySpec
return {
  "nvim-lualine/lualine.nvim",
  opts = {
    options = {
      theme = "auto",
      section_separators = { left = "", right = "" },
      component_separators = { left = "│", right = "│" },
      icons_enabled = true,
    },
  },
}
