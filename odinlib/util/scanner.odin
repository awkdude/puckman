package util

import "core:mem"
import "core:strings"

Scanner :: struct {
    start, end, pointer: [^]u8,
    line, column: int,
}

scanner_init :: proc "contextless"(s: ^Scanner, source: string) {
    s.start = raw_data(source)
    s.end = mem.ptr_offset(s.start, len(source))
    s.pointer = s.start
    s.line = 1
    s.column = 1
}

Lexeme :: struct {
    str: string,
    line, column: int,
}

char_is_whitespace :: proc "contextless" (c: rune) -> bool {
    switch c {
    case ' ', '\t', '\n', '\r':
        return true
    }
    return false
}

scanner_next_word :: proc "contextless"(s: ^Scanner) -> (Lexeme, bool) {
    if s.pointer < s.start || s.pointer >= s.end {
        return {}, false
    }
    for c in scanner_peek_char(s) {
        if !char_is_whitespace(c) {
            break
        }
        scanner_advance_char(s)
    }
    lex_start := s.pointer
    lexeme := Lexeme{
        line=s.line,
        column=s.column,
    }
    for c in scanner_peek_char(s) {
        if char_is_whitespace(c) {
            break
        }
        scanner_advance_char(s)
    }
    lex_end := s.pointer
    s := struct {data: [^]u8, len: int} {
        data=lex_start,
        len=mem.ptr_sub(lex_end, lex_start)
    }
    lexeme.str = transmute(string)s

    return lexeme, len(lexeme.str) > 0
}

scanner_peek_char :: proc "contextless"(s: ^Scanner) -> (rune, bool) {
    if s.pointer < s.start || s.pointer >= s.end {
        return 0, false
    }
    return cast(rune)s.pointer[0], true 
}

scanner_advance_char :: proc "contextless"(s: ^Scanner) -> (rune, bool) {
    if s.pointer < s.start || s.pointer >= s.end {
        return 0, false
    }
    c := s.pointer[0]
    s.column += 1
    if c == '\n' {
        s.line += 1
        s.column = 1
    }
    s.pointer = &s.pointer[1]
    return cast(rune)c, true
}

scanner_goto_next_line :: proc "contextless" (s: ^Scanner) -> bool {
    for {
        c, ok := scanner_advance_char(s) 
        if !ok do return false
        if c == '\n' do break
    }
    return true
}

string_split_into_buf :: proc(str, sep: string, slice_buf: []string) -> []string 
{
    slice_idx := 0
    start := 0
    for pointer := 0; pointer < len(str); {
        if strings.starts_with(str[pointer:], sep) {
            slice_buf[slice_idx] = str[start:pointer]
            slice_idx += 1
            if slice_idx >= len(slice_buf) {
                break
            }
            pointer += len(sep)
            start = pointer
        } else {
            pointer += 1
        }
    }
    if slice_idx < len(slice_buf) {
        slice_buf[slice_idx] = str[start:]
    }
    return slice_buf
}
