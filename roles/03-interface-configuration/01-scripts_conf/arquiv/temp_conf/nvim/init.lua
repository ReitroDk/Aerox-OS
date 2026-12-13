-- Ativar número de linhas
vim.o.number = true

-- Habilitar fundo transparente
vim.cmd([[
  augroup transparent
    autocmd!
    autocmd VimEnter * hi Normal guibg=NONE ctermbg=NONE
  augroup END
]])

