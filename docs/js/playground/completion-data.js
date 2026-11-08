export const aplHeaders = [
  'ctype_h.apl','errno_h.apl','fcntl_h.apl','float_h.apl','http_h.apl',
  'inttypes_h.apl','io_h.apl','limits_h.apl','list_h.apl','locale_h.apl',
  'math_h.apl','platform_h.apl','poll_h.apl','queue_h.apl','signal_h.apl',
  'stack_h.apl','stdbool_h.apl','stddef_h.apl','stdint_h.apl','stdio_h.apl',
  'stdlib_h.apl','string_h.apl','sys_stat_h.apl','sys_types_h.apl',
  'sys_wait_h.apl','technoblade_h.apl','time_h.apl','town_h.apl',
  'types_h.apl','unistd_h.apl'
];

export const aplKeywords = [
  'as','asm','break','case','container','default','dref','else','exit',
  'extern','function','glob','if','lis','loop','not','ptr','ref','return',
  'ro','start','switch','syscall','while'
];

export const aplTypes = [
  'i0','i8','i16','i32','i64','u8','u16','u32','u64','f32','f64',
  'arr','ptr','FILE','http_request','http_response','http_server',
  'linked_list','queue','stack','string'
];

export const aplConstants = [
  'EOF','NULL','O_RDONLY','O_WRONLY','O_RDWR','O_CREAT','O_TRUNC',
  'O_APPEND','SEEK_SET','SEEK_CUR','SEEK_END','STDIN_FILENO',
  'STDOUT_FILENO','STDERR_FILENO','HTTP_MAX_ROUTES','HTTP_REQUEST_BUFFER_SIZE'
];

export const aplStdlibFunctions = [
  { label: 'printf', detail: 'stdio_h.apl', insertText: 'printf(ref "${1:text}\\n");', documentation: 'Formatted stdout. In the Playground, call fflush(stdout) before exit if you use stdio output.' },
  { label: 'puts', detail: 'stdio_h.apl', insertText: 'puts(ref "${1:text}");', documentation: 'Writes a string and newline through C stdio.' },
  { label: 'fflush', detail: 'stdio_h.apl', insertText: 'fflush(${1:stdout});', documentation: 'Flushes a C stdio stream.' },
  { label: 'fopen', detail: 'stdio_h.apl', insertText: 'fopen(ref "${1:path}", ref "${2:r}")', documentation: 'Open a C FILE stream.' },
  { label: 'fclose', detail: 'stdio_h.apl', insertText: 'fclose(${1:file});', documentation: 'Close a C FILE stream.' },
  { label: 'strlen', detail: 'string_h.apl', insertText: 'strlen(${1:text})', documentation: 'Length of a null-terminated string.' },
  { label: 'strcmp', detail: 'string_h.apl', insertText: 'strcmp(${1:left}, ${2:right})', documentation: 'Compare two null-terminated strings.' },
  { label: 'strcpy', detail: 'string_h.apl', insertText: 'strcpy(${1:dst}, ${2:src});', documentation: 'Copy a string.' },
  { label: 'strcat', detail: 'string_h.apl', insertText: 'strcat(${1:dst}, ${2:src});', documentation: 'Append a string.' },
  { label: 'memcpy', detail: 'string_h.apl', insertText: 'memcpy(${1:dst}, ${2:src}, ${3:n});', documentation: 'Copy bytes.' },
  { label: 'memset', detail: 'string_h.apl', insertText: 'memset(${1:dst}, ${2:value}, ${3:n});', documentation: 'Fill bytes.' },
  { label: 'malloc', detail: 'stdlib_h.apl', insertText: 'malloc(${1:size})', documentation: 'Allocate memory.' },
  { label: 'free', detail: 'stdlib_h.apl', insertText: 'free(${1:pointer});', documentation: 'Free allocated memory.' },
  { label: 'atoi', detail: 'stdlib_h.apl', insertText: 'atoi(${1:text})', documentation: 'Parse integer text.' },
  { label: 'system', detail: 'stdlib_h.apl', insertText: 'system(ref "${1:command}")', documentation: 'Run a shell command.' },
  { label: 'read', detail: 'unistd_h.apl', insertText: 'read(${1:fd}, ${2:buffer}, ${3:size})', documentation: 'Read bytes from a file descriptor.' },
  { label: 'write', detail: 'unistd_h.apl', insertText: 'write(${1:fd}, ${2:buffer}, ${3:size})', documentation: 'Write bytes to a file descriptor.' },
  { label: 'close', detail: 'unistd_h.apl', insertText: 'close(${1:fd});', documentation: 'Close a file descriptor.' },
  { label: 'sleep', detail: 'unistd_h.apl', insertText: 'sleep(${1:seconds});', documentation: 'Sleep for seconds.' },
  { label: 'getpid', detail: 'unistd_h.apl', insertText: 'getpid()', documentation: 'Return the current process id.' },
  { label: 'open', detail: 'fcntl_h.apl', insertText: 'open(ref "${1:path}", ${2:O_RDONLY})', documentation: 'Open a file descriptor.' },
  { label: 'creat', detail: 'fcntl_h.apl', insertText: 'creat(ref "${1:path}", ${2:384})', documentation: 'Create or truncate a file.' }
];

export function createSnippets(monaco) {
  return [
    {
      label: '#include <...>',
      kind: monaco.languages.CompletionItemKind.Snippet,
      insertText: '#include <${1:stdio_h.apl}>\n$0',
      documentation: 'Include a CCClib header'
    },
    {
      label: 'start',
      kind: monaco.languages.CompletionItemKind.Snippet,
      insertText: 'start() {\n\t$0\n\texit 0;\n}',
      documentation: 'Program entry point'
    },
    {
      label: 'hello syscall',
      kind: monaco.languages.CompletionItemKind.Snippet,
      insertText: 'start() {\n\tsyscall(1, 1, ref "${1:Hello, World!}\\n", ${2:14});\n\texit 0;\n}',
      documentation: 'Linux stdout example that works without stdio buffering'
    },
    {
      label: 'hello printf',
      kind: monaco.languages.CompletionItemKind.Snippet,
      insertText: '#include <stdio_h.apl>\n\nstart() {\n\tprintf(ref "${1:Hello!}\\n");\n\tfflush(stdout);\n\texit 0;\n}',
      documentation: 'stdio example with explicit fflush for Playground output'
    },
    {
      label: 'function',
      kind: monaco.languages.CompletionItemKind.Snippet,
      insertText: 'function ${1:name}(${2}) -> ${3:i0} {\n\t$0\n}',
      documentation: 'Function declaration'
    },
    {
      label: 'container',
      kind: monaco.languages.CompletionItemKind.Snippet,
      insertText: 'container ${1:name} {\n\t${2:i64 field};\n}',
      documentation: 'Container declaration'
    },
    {
      label: 'if',
      kind: monaco.languages.CompletionItemKind.Snippet,
      insertText: 'if ${1:condition}; {\n\t$0\n}',
      documentation: 'If block'
    },
    {
      label: 'if else',
      kind: monaco.languages.CompletionItemKind.Snippet,
      insertText: 'if ${1:condition}; {\n\t$2\n}\nelse {\n\t$0\n}',
      documentation: 'If/else block'
    },
    {
      label: 'while',
      kind: monaco.languages.CompletionItemKind.Snippet,
      insertText: 'while ${1:condition}; {\n\t$0\n}',
      documentation: 'While loop'
    },
    {
      label: 'loop',
      kind: monaco.languages.CompletionItemKind.Snippet,
      insertText: 'loop {\n\t$0\n}',
      documentation: 'Unconditional loop'
    },
    {
      label: 'switch',
      kind: monaco.languages.CompletionItemKind.Snippet,
      insertText: 'switch ${1:value}; {\n\tcase ${2:1}; {\n\t\t$3\n\t\tbreak;\n\t}\n\tdefault {\n\t\t$0\n\t\tbreak;\n\t}\n}',
      documentation: 'APL switch block'
    },
    {
      label: 'http server',
      kind: monaco.languages.CompletionItemKind.Snippet,
      insertText: '#include <http_h.apl>\n\n@[section(".bss")]\nglob http_server server;\n\nfunction root(ptr http_request req, ptr http_response res) -> i0 {\n\tres.text(200 as i32, ref "${1:Hello from APL}\\n");\n}\n\nstart() {\n\tserver.init(ref "127.0.0.1", ${2:8080} as i32);\n\tserver.get(ref "/", root);\n\texit server.listen() as u8;\n}',
      documentation: 'Tiny CCClib/http_h.apl server'
    }
  ];
}

export const aplAnnotations = [
  { label: '@[entry]', insertText: '@[entry("${1:main}")]', documentation: 'Mark function/start as entry symbol.' },
  { label: '@[section]', insertText: '@[section("${1:.data}")]', documentation: 'Place symbol into a section.' },
  { label: '@[align]', insertText: '@[align(${1:8})]', documentation: 'Request alignment.' },
  { label: '@[inline(always)]', insertText: '@[inline(always)]', documentation: 'Prefer always-inline.' },
  { label: '@[inline(never)]', insertText: '@[inline(never)]', documentation: 'Prevent inlining.' },
  { label: '@[abi]', insertText: '@[abi]', documentation: 'Use ABI-compatible function lowering.' },
  { label: '@[vname]', insertText: '@[vname("${1:symbol}")]', documentation: 'Set backend/linker-visible symbol name.' },
  { label: '@[like_c]', insertText: '@[like_c]', documentation: 'Use C-like container layout.' },
  { label: '@[no_fall]', insertText: '@[no_fall]', documentation: 'Make switch cases not fall through.' },
  { label: '@[select(straight)]', insertText: '@[select(straight)]', documentation: 'Use linear switch generation.' },
  { label: '@[counter]', insertText: '@[counter(${1:10})]', documentation: 'Counted loop annotation.' }
];
