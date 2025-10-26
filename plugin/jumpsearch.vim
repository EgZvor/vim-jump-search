if exists('g:loaded_jumpsearch')
    finish
endif

let g:loaded_jumpsearch = 1

" Search for pattern in buffers from the jumplist
function s:jump_search(pattern, create_empty_list, grep_cmd) abort
    let [jumplist, n_jumps] = getjumplist()
    if n_jumps == 0
        return
    endif
    let lines_for_buffer = s:lines_for_buffer(jumplist)
    let pattern = s:reuse_search_pattern(a:pattern)

    call a:create_empty_list()
    exe $'doautocmd QuickFixCmdPre {a:grep_cmd}'
    for [bufnr, line_numbers] in items(lines_for_buffer)
        let from = max([min(line_numbers) - 20, 1])
        let to   = max(line_numbers) + 20
        let bufpath = bufname(str2nr(bufnr))
        if !filereadable(bufpath)
            continue
        endif

        try
            exe $'noautocmd {a:grep_cmd} /\v%>{from}l%<{to}l{pattern}/j {bufpath}'
        catch
        endtry
    endfor

    exe $'doautocmd QuickFixCmdPost {a:grep_cmd}'
endfunction

function s:lines_for_buffer(jumplist)
    let lines_for_buffer = {}
    for entry in a:jumplist
        let line_numbers = lines_for_buffer->get(entry.bufnr, [])->add(entry.lnum)
        let lines_for_buffer[entry.bufnr] = line_numbers
    endfor

    return lines_for_buffer
endfunction

function s:reuse_search_pattern(pattern)
    let pattern = a:pattern
    if a:pattern == ''
        let pattern = getreg('/')
    endif

    return pattern
endfunction

command! -nargs=1 JumpSearchQuickfix call s:jump_search(<q-args>, {-> setqflist([])}, 'vimgrepadd')
command! -nargs=1 JumpSearchLoclist call s:jump_search(<q-args>, {-> setloclist(0, [])}, 'lvimgrepadd')
