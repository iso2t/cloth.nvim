-- Run from the plugin directory with nvim --clean --headless --cmd 'set rtp^=.' -l tests/highlight.lua
vim.cmd("filetype on")
vim.cmd("syntax enable")

-- Check each byte of a marked token, including multibyte characters and suffixes.
local cases = {
  { "using namespace demo;", { using = "clothImport", namespace = "clothOpenNamespace" } },
  { "namespace demo::inner {", { namespace = "clothNamespace" } },
  { "typedef<class> box<T> {", { box = "clothTypeName", T = "clothTypeName" } },
  { "  def /* field */ <Result> item;", { Result = "clothTypeName" } },
  { "  mt<Self> receiver() = self;", { Self = "clothTypeName", self = "clothSelf" } },
  { "  mt<self?> optional() = null;", { self = "clothSelf" } },
  { "  mt<box<T>> copy() = identity<self>(item);", { self = "clothSelf" } },
  { "  mt<int> read() = self.value + selfish;", { self = "clothSelf", selfish = "" } },
  { [[  mt<string> label() = #"{self.value}";]], { self = "clothSelf" } },
  { [[  mt<string> text() = "self"; // self]], { ['"self"'] = "clothString", ["// self"] = "clothComment" } },
  { "}", {} },
  { "box /* arguments */ <string> value;", { box = "clothUserType", string = "clothType" } },
  { "pub typedef<struct> pair(pub int first, int second);", {
    typedef = "clothTypedef", struct = "clothStructure", pair = "clothTypeName",
  } },
  { "fn<range<int>> café<T: operator ==>(int auto) {", {
    fn = "clothDeclaration", range = "clothTypeName", int = "clothType",
    ["café"] = "clothFunctionName", operator = "clothDeclaration", auto = "",
  } },
  { "  def namespace := intrinsic + range;", {
    def = "clothDeclaration", namespace = "", intrinsic = "", range = "", [":="] = "clothOperator",
  } },
  { "  return choose<Box<int<8>>>(true, null);", {
    ["return"] = "clothStatement", choose = "clothFunction", Box = "clothTypeName",
    ["8"] = "clothNumber", ["true"] = "clothBoolean", null = "clothNull",
  } },
  { "}", {} },
  { "operator<int<auto>> +() -> int<auto>;", { auto = "clothAuto" } },
  { 'mt<string> label() = intrinsic "text.label";', { mt = "clothDeclaration", intrinsic = "clothIntrinsic" } },
  { "fn<int> 計算(int fń) = fń + 𝟜𝟚;", {
    ["計算"] = "clothFunctionName", ["fń"] = "", ["𝟜𝟚"] = "clothNumber",
  } },
  { "int fn·name = IF + whileCount;", { ["fn·name"] = "", IF = "", whileCount = "" } },
  { "int _if = 0xDE_AD + 0o7_1 + 0b10_01 + 1_024I;", {
    _if = "", ["0xDE_AD"] = "clothNumber", ["0o7_1"] = "clothNumber",
    ["0b10_01"] = "clothNumber", ["1_024I"] = "clothNumber",
  } },
  { "for (int n <- 1..=2) add(0.F, ٣.𝟚5f, 42F);", {
    ["for"] = "clothRepeat", ["<-"] = "clothOperator", ["..="] = "clothOperator",
    ["0.F"] = "clothFloat", ["٣.𝟚5f"] = "clothFloat", ["42F"] = "clothFloat",
  } },
  { [[char c = 'λ'; string text = "\" // \n \q"; // TODO return]], {
    ["'λ'"] = "clothCharacter", ['\\"'] = "clothEscape", ["\\n"] = "clothEscape",
    ["\\q"] = "clothBadEscape", TODO = "clothTodo", ["return"] = "clothComment",
  } },
  { [[string raw = """{false}]], { ["{false}"] = "clothRawString" } },
  { [[// \n """; if (true) run();]], {
    ["// \\n"] = "clothRawString", ["if"] = "clothConditional", run = "clothFunction",
  } },
  { [[string joined = #"{{{format({42, "}"}, #"inner {false}")}}}";]], {
    ["{{"] = "clothBraceEscape", format = "clothFunction", ["42"] = "clothNumber",
    ['"}"'] = "clothString", inner = "clothInterpolatedString", ["false"] = "clothBoolean",
  } },
  { [[string lines = #"value {]], { ["value "] = "clothInterpolatedString" } },
  { [[  /* } */ 7 + 2} units" // fragment]], {
    ["/* } */"] = "clothComment", ["7"] = "clothNumber",
    units = "clothInterpolatedString", fragment = "clothAfterStringComment",
  } },
  { "", {} },
  { [[  /* across lines */ "next {read()}" """{raw}""" "{plain}";]], {
    read = "clothFunction", ["{raw}"] = "clothRawString", ["{plain}"] = "clothString",
  } },
  { "interop /* tag */ < C > // native", { interop = "clothInterop", C = "clothCLanguage" } },
  { "{", {} },
  { "#include <stdint.h>", { ["#include"] = "cInclude" } },
  { [[  if (1) <% const char *s = "}"; /* } */ return; }]], {
    ["if"] = "cConditional", char = "cType", ['"}"'] = "c%a*String", ["return"] = "cStatement",
  } },
  { [[  // continued in C \]], {} },
  { [[  } comment]], { comment = "cCommentL" } },
  { "}", {} },
  { [[fn<int> native() = interop<C>("symbol");]], {
    fn = "clothDeclaration", native = "clothFunctionName", ['"symbol"'] = "clothString",
  } },
  { 'def broken = "unfinished', { unfinished = "clothString" } },
  { "return 42;", { ["return"] = "clothStatement", ["42"] = "clothNumber" } },
  { "}", {} },
}

local function check_buffer()
  assert(vim.bo.filetype == "cloth" and vim.b.current_syntax == "cloth", vim.api.nvim_buf_get_name(0))
  assert(vim.api.nvim_get_hl(0, { name = "clothSelf", link = true }).link == "Keyword",
    "self should use the colorscheme's Keyword highlight")
  for row, case in ipairs(cases) do
    for token, expected in pairs(case[2]) do
      local first, last = assert(case[1]:find(token, 1, true))
      for col = first, last do
        local actual = vim.fn.synIDattr(vim.fn.synID(row, col, 1), "name")
        assert(actual:match("^" .. expected .. "$"),
          ("%d:%d %s expected %s, got %s"):format(row, col, token, expected, actual))
      end
    end
  end
end

local lines = {}
for _, case in ipairs(cases) do
  table.insert(lines, case[1])
end
local source = vim.fn.tempname() .. ".co"
assert(vim.fn.writefile(lines, source) == 0)
vim.cmd.edit(vim.fn.fnameescape(source))
vim.fn.delete(source)
check_buffer()

vim.cmd.edit(vim.fn.fnameescape(vim.fn.tempname() .. ".cLiB"))
vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
check_buffer()
print("Cloth file detection and highlighting passed")
