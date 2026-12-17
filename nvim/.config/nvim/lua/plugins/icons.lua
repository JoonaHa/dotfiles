return {
    "nvim-tree/nvim-web-devicons",
    lazy = false,
    config = function ()
        local web_devicons = require('nvim-web-devicons')
        web_devicons.set_icon(
          {
            deb = { icon = "", name = "Deb" },
            lock = { icon = "", name = "Lock" },
            mp3 = { icon = "", name = "Mp3" },
            mp4 = { icon = "", name = "Mp4" },
            out = { icon = "", name = "Out" },
            ["robots.txt"] = { icon = "ﮧ", name = "Robots" },
            ttf = { icon = "", name = "TrueTypeFont" },
            rpm = { icon = "", name = "Rpm" },
            woff = { icon = "", name = "WebOpenFontFormat" },
            woff2 = { icon = "", name = "WebOpenFontFormat2" },
          }
        )

        -- dir.lua lists directories with a trailing "/"
        local function geticon(line)
            if line:sub(-1) == "/" then
                return " ", "Directory"
            end
            return web_devicons.get_icon(line, vim.fn.fnamemodify(line, ":e"), { default = true })
        end
        local getlinechunk = vim.func._memoize("concat", function(line)
            local icon, icon_hl = geticon(line)
            return { { icon, icon_hl }, { " " } }
        end)

        local ns = vim.api.nvim_create_namespace("my.dir.icons")
        ---@type table<integer, table<integer, integer>> buf -> row -> extmark id
        local ids = {}
        vim.api.nvim_create_autocmd("BufDelete", {
            group = vim.api.nvim_create_augroup("my.dir.icons", { clear = true }),
            callback = function(args)
                ids[args.buf] = nil
            end,
        })
        vim.api.nvim_set_decoration_provider(ns, {
            on_win = function(_, _, buf, toprow, botrow)
                if vim.bo[buf].filetype ~= "directory" then
                    return false
                end
                ids[buf] = ids[buf] or {}
                local lines = vim.api.nvim_buf_get_lines(buf, toprow, botrow + 1, true)
                for i, line in ipairs(lines) do
                    local row = toprow + i - 1
                    ids[buf][row] = vim.api.nvim_buf_set_extmark(buf, ns, row, 0, {
                        id = ids[buf][row],
                        virt_text = getlinechunk(line),
                        virt_text_pos = "inline",
                    })
                end
                return false
            end,
        })
    end
}
