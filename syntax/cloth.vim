" Neovim syntax for Cloth source and library files.
if exists('b:current_syntax')
  finish
endif

let s:save_cpo = &cpo
set cpo&vim
syntax include @clothC syntax/c.vim
unlet! b:current_syntax
syntax case match
syntax iskeyword @,48-57,_,170,181,183,186,192-255

" The lexer discards comments between tokens. Remember which item can come
" next, even when there are several comments or blank lines in between.
function! s:allow_comments(cluster, successors) abort
  let comment = a:cluster . 'Comment'
  execute 'syntax cluster ' . a:cluster . ' contains=' . a:successors . ',' . comment
  let options = ' contained contains=clothTodo,@Spell nextgroup=@' . a:cluster . ' skipwhite skipempty'
  execute 'syntax match ' . comment . ' +//.*+' . options
  execute 'syntax region ' . comment . ' start=+/\*+ end=+\*/+' . options
  execute 'highlight default link ' . comment . ' clothComment'
endfunction

syntax keyword clothImport mod
syntax keyword clothDeclaration init
syntax keyword clothStructure class struct enum interface state
syntax keyword clothModifier pub final const default unsigned override virtual
syntax keyword clothType bool string char float void isize usize typeinfo
syntax keyword clothConditional if else
syntax keyword clothRepeat for while do
syntax keyword clothStatement return break continue
syntax keyword clothOperator is new delete
syntax keyword clothSelf self
syntax keyword clothBoolean true false
syntax keyword clothNull null
syntax keyword clothPlaceholder _

syntax match clothDelimiter /[][(){},;]/
syntax match clothOperator "[-+*/%=&|^!<>?:.~`#]"

" Match ordinary names by their use. Cloth permits lowercase type names and
" accepts names such as 'range' and 'intrinsic' for variables and functions.
let s:name = '\k\@<!\K\k*'
" Commit to the first closing */ when looking past a block comment.
let s:trivia = '\%(\_s\|//.*\n\|\%(/\*\_.\{-}\*/\)\@>\)'
let s:gap = s:trivia . '*'
let s:arguments = '<\%(\k\|[][.,:<>?]\|' . s:trivia . '\)\{-}>'
let s:maybe_args = '\%(' . s:gap . s:arguments . '\)\?'
let s:type_suffix = '\%([?*&]\|\[\s*\k*\s*]\)*'
execute 'syntax match clothUserType #' . s:name . '\ze' . s:maybe_args . s:type_suffix
      \ . s:trivia . '\+\K\k*\_s*[=:,;){]# nextgroup=@clothBeforeTypeArgs skipwhite skipempty'
execute 'syntax match clothUserType #' . s:name . '\ze' . s:maybe_args . s:gap . '::' . s:gap
      \ . 'new\># nextgroup=@clothBeforeTypeArgs skipwhite skipempty'
execute 'syntax match clothFunction #' . s:name . '\ze' . s:gap . '(#'
execute 'syntax match clothFunction #' . s:name . '\ze' . s:arguments . '(# nextgroup=clothTypeArgs'

syntax match clothTypeName /\K\k*/ contained nextgroup=@clothBeforeTypeArgs skipwhite skipempty
syntax cluster clothTypes contains=clothTypeName,clothType,clothSelf,clothModifier,clothDeclaration,clothStructure,clothTypeArgs
syntax cluster clothTypes add=clothPlaceholder,clothNumber,clothOperator,clothDelimiter,clothComment
syntax region clothTypeArgs contained transparent matchgroup=clothDelimiter start=/</ end=/>/
      \ contains=@clothTypes
call s:allow_comments('clothBeforeTypeArgs', 'clothTypeArgs')
syntax keyword clothDeclaration def nextgroup=@clothBeforeTypeArgs skipwhite skipempty

call s:allow_comments('clothAfterTypedef', 'clothTypeHeader')
call s:allow_comments('clothAfterTypeHeader', 'clothTypeName')
syntax keyword clothTypedef typedef nextgroup=@clothAfterTypedef skipwhite skipempty
syntax region clothTypeHeader contained transparent matchgroup=clothDelimiter start=/</ end=/>/
      \ contains=@clothTypes,clothIntrinsic,clothString nextgroup=@clothAfterTypeHeader skipwhite skipempty

call s:allow_comments('clothAfterFn', 'clothResults,clothFunctionName')
call s:allow_comments('clothAfterResults', 'clothFunctionName')
syntax keyword clothDeclaration fn mt nextgroup=@clothAfterFn skipwhite skipempty
syntax region clothResults contained transparent matchgroup=clothDelimiter start=/</ end=/>/
      \ contains=@clothTypes nextgroup=@clothAfterResults skipwhite skipempty
syntax match clothFunctionName /\K\k*/ contained nextgroup=@clothBeforeTypeArgs skipwhite skipempty

let s:namespace_path = '\K\k*\%(' . s:gap . '::' . s:gap . '\K\k*\)*'
execute 'syntax match clothNamespace #\<namespace\>\ze' . s:gap . s:namespace_path . s:gap . '{#'
call s:allow_comments('clothAfterUsing', 'clothOpenNamespace')
syntax keyword clothImport using nextgroup=@clothAfterUsing skipwhite skipempty
execute 'syntax match clothOpenNamespace #\<namespace\>\ze' . s:gap . '\K# contained'
execute 'syntax match clothIntrinsic #\<intrinsic\>\ze' . s:gap . '"#'
call s:allow_comments('clothAfterInt', 'clothInferredWidth')
syntax keyword clothType int nextgroup=@clothAfterInt skipwhite skipempty
execute 'syntax match clothInferredWidth #<' . s:gap . 'auto' . s:gap . '># contained transparent'
      \ . ' contains=clothAuto,clothOperator,clothComment'
syntax keyword clothAuto auto contained
call s:allow_comments('clothAfterOperator', 'clothForeach')
syntax keyword clothDeclaration operator nextgroup=@clothAfterOperator skipwhite skipempty
syntax keyword clothForeach foreach contained

" Cloth uses Unicode Nd for decimal literals. Each entry starts a set of ten
" digits in Unicode 18.0, the version used by the compiler's utf8proc.
let s:zeroes = [
      \ 0x0030, 0x0660, 0x06f0, 0x07c0, 0x0966, 0x09e6, 0x0a66, 0x0ae6,
      \ 0x0b66, 0x0be6, 0x0c66, 0x0ce6, 0x0d66, 0x0de6, 0x0e50, 0x0ed0,
      \ 0x0f20, 0x1040, 0x1090, 0x17e0, 0x1810, 0x1946, 0x19d0, 0x1a80,
      \ 0x1a90, 0x1b50, 0x1bb0, 0x1c40, 0x1c50, 0xa620, 0xa8d0, 0xa900,
      \ 0xa9d0, 0xa9f0, 0xaa50, 0xabf0, 0xff10, 0x104a0, 0x10d30, 0x10d40,
      \ 0x11066, 0x110f0, 0x11136, 0x111d0, 0x112f0, 0x11450, 0x114d0,
      \ 0x11650, 0x116c0, 0x116d0, 0x116da, 0x11730, 0x118e0, 0x11950,
      \ 0x11bf0, 0x11c50, 0x11d50, 0x11da0, 0x11de0, 0x11f50, 0x16130,
      \ 0x16a60, 0x16ac0, 0x16b50, 0x16d70, 0x1ccf0, 0x1d7ce, 0x1d7d8,
      \ 0x1d7e2, 0x1d7ec, 0x1d7f6, 0x1e140, 0x1e2f0, 0x1e4f0, 0x1e5f1,
      \ 0x1e950, 0x1fbf0,
      \ ]
let s:digit = '[' . join(map(s:zeroes, {_, n -> nr2char(n) . '-' . nr2char(n + 9)}), '') . ']'
let s:digits = s:digit . '\%(_\?' . s:digit . '\)*'
execute 'syntax match clothNumber /\k\@<!' . s:digits . '[iI]\?\k\@!/'
execute 'syntax match clothFloat /\k\@<!' . s:digits . '\%(\.' . s:digits . '[fF]\?\|\.\?[fF]\)\k\@!/'
syntax match clothNumber /\<0b[01]\%(_\?[01]\)*\k\@!/
syntax match clothNumber /\<0o[0-7]\%(_\?[0-7]\)*\k\@!/
syntax match clothNumber /\<0x\x\%(_\?\x\)*\k\@!/

syntax keyword clothTodo TODO FIXME XXX NOTE contained
syntax match clothComment +//.*+ contains=clothTodo,@Spell
syntax region clothComment start=+/\*+ end=+\*/+ contains=clothTodo,@Spell

syntax match clothBadEscape /\\./ contained
syntax match clothEscape /\\[nrt0\\'"]/ contained
syntax region clothCharacter start=+'+ skip=+\\\\\|\\'+ end=+'+ end=+$+ contains=clothBadEscape,clothEscape
syntax region clothString start=+"+ skip=+\\\\\|\\"+ end=+"+ end=+$+ contains=clothBadEscape,clothEscape,@Spell
syntax region clothRawString start=+"""+ end=+"""+

" A following quoted fragment inherits interpolation through whitespace and
" comments. A raw literal or another token ends the continuation.
call s:allow_comments('clothAfterString', 'clothContinuedString')
syntax cluster clothStringParts contains=clothEscape,clothBadEscape,clothBraceEscape,clothInterpolation,@Spell
syntax region clothInterpolatedString start=+#"+ skip=+\\\\\|\\"+ end=+"+ end=+$+
      \ contains=@clothStringParts nextgroup=@clothAfterString skipwhite skipempty
syntax region clothContinuedString contained start=+"\%(""\)\@!+ skip=+\\\\\|\\"+ end=+"+ end=+$+
      \ contains=@clothStringParts nextgroup=@clothAfterString skipwhite skipempty
syntax match clothBraceEscape /{{\|}}/ contained
syntax region clothInterpolation contained matchgroup=clothInterpolationDelimiter
      \ start=+{\%({\)\@!+ end=+}+ contains=TOP
syntax region clothNestedBrace contained containedin=clothInterpolation,clothNestedBrace
      \ matchgroup=clothDelimiter start=+{+ end=+}+ contains=TOP

" Only a braced interop body switches to C. The parenthesized symbol form
" stays in Cloth. C strings, comments and nested blocks can contain braces.
call s:allow_comments('clothAfterInterop', 'clothInteropTag')
call s:allow_comments('clothAfterTag', 'clothCBlock')
syntax keyword clothInterop interop nextgroup=@clothAfterInterop skipwhite skipempty
execute 'syntax match clothInteropTag #<' . s:gap . 'C' . s:gap . '># contained transparent'
      \ . ' contains=clothCLanguage,clothOperator,clothComment nextgroup=@clothAfterTag skipwhite skipempty'
syntax keyword clothCLanguage C contained
syntax region clothCBlock contained matchgroup=clothDelimiter start=/{/ end=/}/ contains=@clothC,clothCBraces
syntax region clothCBraces contained transparent matchgroup=clothDelimiter start=/{\|<%/ end=/}\|%>/ contains=@clothC,clothCBraces

highlight default link clothImport Include
highlight default link clothDeclaration Keyword
highlight default link clothTypedef Typedef
highlight default link clothStructure Structure
highlight default link clothModifier StorageClass
highlight default link clothType Type
highlight default link clothTypeName Type
highlight default link clothUserType Type
highlight default link clothConditional Conditional
highlight default link clothRepeat Repeat
highlight default link clothStatement Statement
highlight default link clothOperator Operator
highlight default link clothSelf Keyword
highlight default link clothBoolean Boolean
highlight default link clothNull Constant
highlight default link clothPlaceholder Special
highlight default link clothDelimiter Delimiter
highlight default link clothFunction Function
highlight default link clothFunctionName Function
highlight default link clothNamespace Include
highlight default link clothOpenNamespace clothNamespace
highlight default link clothIntrinsic Keyword
highlight default link clothAuto Keyword
highlight default link clothForeach Operator
highlight default link clothNumber Number
highlight default link clothFloat Float
highlight default link clothComment Comment
highlight default link clothTodo Todo
highlight default link clothEscape SpecialChar
highlight default link clothBadEscape Error
highlight default link clothCharacter Character
highlight default link clothString String
highlight default link clothRawString String
highlight default link clothInterpolatedString String
highlight default link clothContinuedString String
highlight default link clothBraceEscape SpecialChar
highlight default link clothInterpolationDelimiter Delimiter
highlight default link clothInterpolation Normal
highlight default link clothNestedBrace Normal
highlight default link clothInterop Keyword
highlight default link clothCLanguage Type

syntax sync fromstart
let b:current_syntax = 'cloth'
let &cpo = s:save_cpo
unlet s:save_cpo
